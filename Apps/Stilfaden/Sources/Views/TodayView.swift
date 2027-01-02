import SwiftUI
import SwiftData
import PhotoCore

/// Heute: eine Kombi aus dem eigenen Schrank, groß wie angezogen, dahinter der rote Faden. Wischen zeigt die nächste,
/// „Tauschen“ neben einem Teil wechselt nur dieses.
struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]
    @Query(sort: \Look.date, order: .reverse) private var looks: [Look]
    @Query(sort: \WearEvent.date, order: .reverse) private var events: [WearEvent]
    @AppStorage(DayChoice.occasionKey) private var occasionRaw = ""
    @AppStorage(DayChoice.weatherKey) private var weatherRaw = Weather.mild.rawValue
    @AppStorage(DayChoice.weatherDayKey) private var weatherDay = 0.0
    @AppStorage(StarterChoice.key) private var starterRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var today = Calendar.current.startOfDay(for: .now)
    @State private var list: [OutfitSuggestion] = []
    @State private var page = 0
    @State private var tick = 0
    @State private var sheet: Panel?
    @State private var note: String?
    /// Bei nur einem Vorschlag: das eine Teil, das am meisten neue Kombis ergäbe.
    @State private var idea: OneMorePiece.Idea?
    @State private var hasOwn = false
    /// Für welchen Tag die Liste gebaut ist: Am neuen Tag steht wieder die erste Kombi vorn.
    @State private var builtFor: Date?
    /// Gerade eingetragen: die Seite „Heute getragen“ mit den neuen Stichen.
    @State private var justWorn: WearEvent?
    /// Festgehaltenes Teil: Jeder Vorschlag enthält es. Gilt nur für heute.
    @State private var held: UUID?

    let start: (StartAction) -> Void
    let openCloset: () -> Void

    private enum Panel: Identifiable {
        case day, week, trip, build, own
        case swap(UUID)

        var id: String {
            switch self {
            case .day: return "day"
            case .week: return "week"
            case .trip: return "trip"
            case .build: return "build"
            case .own: return "own"
            case .swap(let id): return id.uuidString
            }
        }
    }

    private var occasion: Occasion { DayChoice.occasion(occasionRaw) }
    private var weather: Weather { Weather(rawValue: weatherRaw) ?? .mild }
    private var big: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung, nur in Testversionen.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    private var dayText: String { weather.title + ", " + occasion.title }

    /// Eintrag „heute getragen“, zu dem die gezeigte Kombi gehört.
    private var wornToday: [WearEvent] { events.filter { Calendar.current.isDate($0.date, inSameDayAs: today) } }
    private var planned: [UUID] { PlanStore.ids(for: today) }

    private func wornEvent(_ item: OutfitSuggestion) -> WearEvent? {
        let ids = Set(item.pieces.map(\.id))
        return wornToday.first { Set($0.garmentIDs) == ids }
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if isBold {
                            calmPage(geo.size)
                        } else if list.isEmpty {
                            head.padding(.horizontal, 24)
                            empty.padding(.horizontal, 24)
                        } else if big {
                            // Bis zum ersten „Tauschen“ genau ein Bildschirm: Über dem Knopf stehen keine Reste der nächsten Zeile.
                            VStack(alignment: .leading, spacing: 0) {
                                head.padding(.horizontal, 24)
                                bigOutfit(first: true)
                            }
                            .frame(minHeight: geo.size.height, alignment: .top)
                            bigOutfit(first: false)
                        } else {
                            // Kopf und Figur füllen genau den Platz über den beiden Knöpfen.
                            VStack(alignment: .leading, spacing: 0) {
                                head.padding(.horizontal, 24)
                                stage.padding(.bottom, StagePlan.bottomRoom(visible: geo.size.height, isLargeType: typeSize > .large))
                            }
                            .frame(height: max(geo.size.height, StagePlan.leastPage))
                        }
                        if !looks.isEmpty { recentLooks.padding(.horizontal, 24).padding(.top, 28) }
                    }
                    .padding(.bottom, looks.isEmpty && !big ? 0 : 28)
                    .onChange(of: page) { _, _ in note = nil }
                    .task(id: note) {
                        // Wartet hinter der Meldung noch die Wetterfrage, macht die Meldung nach kurzer Zeit Platz.
                        guard note != nil, DayChoice.weatherIsOld(weatherDay, now: max(today, .now)) else { return }
                        try? await Task.sleep(nanoseconds: 4_000_000_000)
                        if !Task.isCancelled { note = nil }
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !list.isEmpty { buttons } else if missing != nil { photoButton }
            }
            .pageGround()
            .underClock()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear(perform: openForShot)
        .onChange(of: key, initial: true) { _, _ in rebuild() }
        .onChange(of: phase) { _, now in
            guard now == .active else { return }
            today = Calendar.current.startOfDay(for: .now)
        }
        // Über Mitternacht offen geblieben oder in einer anderen Zeitzone: Es gilt der neue Tag.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            today = Calendar.current.startOfDay(for: .now)
        }
        .sheet(item: $sheet) { panel in
            switch panel {
            case .day: DayChoiceSheet()
            case .week: WeekPlanView().onDisappear { tick += 1 }
            case .trip: TripView()
            case .build: BuildOutfitView().onDisappear { tick += 1 }
            case .own: OwnOutfitsView().onDisappear { tick += 1 }
            case .swap(let id): swapSheet(id)
            }
        }
        .fullScreenCover(item: $justWorn) { event in
            WornView(event: event, garments: garments)
        }
    }

    /// Neue Gestaltung: Es liegt etwas im Schrank, aber eine Art fehlt noch zur Kombi.
    private var missing: MissingPiece? {
        guard isBold, list.isEmpty else { return nil }
        return MissingPiece.find(in: garments.map(\.piece), weather: weather)
    }

    private var photoButton: some View {
        Button(T("add.photo")) { start(.addPiece) }.buttonStyle(.ink)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 16)
            .background(Tone.page)
            .softEdge()
    }

    // MARK: Liste

    /// Alles, was die Vorschläge verändert. Tragen gehört absichtlich nicht dazu, damit die Kombi danach stehen bleibt.
    private struct Key: Equatable {
        let garments: [String]
        let occasion: Occasion
        let weather: Weather
        let day: Date
        let tick: Int
        /// Antworten aus dem Fragebogen: Ändert sie jemand unter „Ich“, ändern sich die Vorschläge.
        let taste: Taste
    }

    private var key: Key {
        Key(garments: garments.map { "\($0.uid)\($0.categoryRaw)\($0.colorHex)\($0.formality)\($0.warmthRaw)\($0.occasionsRaw)" },
            occasion: occasion, weather: weather, day: today, tick: tick + UndoCenter.shared.restored, taste: Taste(OnboardingStore.load()))
    }

    private func rebuild() {
        let shown = list.indices.contains(page) ? Set(list[page].pieces.map(\.id)) : []
        let sameDay = builtFor == today
        builtFor = today
        if !sameDay { held = nil }
        let pieces = garments.map(\.piece)
        let taste = Taste(OnboardingStore.load())
        let mixed = held.map { OutfitPlanner.remix(from: pieces, keeping: $0, occasion: occasion, weather: weather, taste: taste) } ?? []
        if mixed.isEmpty {
            held = nil
            list = TodayList.make(from: pieces, worn: wornToday.first { $0.garmentIDs.count >= 2 }?.garmentIDs ?? [], planned: planned,
                                  own: OwnOutfits.all().map(\.pieceIDs), occasion: occasion, weather: weather, taste: taste)
        } else {
            list = mixed
        }
        page = TodayList.page(showing: shown, in: list, sameDay: sameDay)
        MorningReminder.note(ready: !list.isEmpty)
        idea = held == nil ? OneMorePiece.idea(for: pieces, occasion: occasion, weather: weather) : nil
        hasOwn = !OwnOutfits.all().isEmpty
    }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 0) {
            if big {
                // Bei größter Schrift stehen die Knöpfe über dem Wochentag, damit er nicht bricht.
                HStack(spacing: 8) { Spacer(); headButtons }.padding(.bottom, 8)
                weekday
            } else {
                HStack(alignment: .top, spacing: 8) {
                    weekday
                    Spacer(minLength: 0)
                    headButtons
                }
            }
            Button { sheet = .day } label: {
                HStack(spacing: 6) {
                    Text(dayText).font(Face.body)
                    Image(systemName: "chevron.down").font(.caption.weight(.semibold)).accessibilityHidden(true)
                }
                .foregroundStyle(Tone.muted)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("day.title"))
            .padding(.vertical, big ? 0 : -9)
            if let garment = garments.first(where: { $0.uid == held }) { heldLine(garment) }
            // Bei größter Schrift steht der Grund unter den Teilen, sonst wäre von der Kombi kaum etwas zu sehen.
            if list.indices.contains(page) { under(list[page]) }
        }
        .padding(.top, 3)
    }

    /// „Hemd bleibt fest.“ mit dem Weg zurück zu allen Vorschlägen.
    private func heldLine(_ garment: Garment) -> some View {
        FlowLayout(spacing: 16) {
            Label(T("today.held", garment.name), systemImage: "pin.fill").font(.subheadline).foregroundStyle(Tone.ink)
                .frame(minHeight: 44)
            Button(T("today.hold.stop")) { hold(nil) }.buttonStyle(TextButtonStyle())
        }
    }

    /// Teil festhalten oder lösen. Passt nichts dazu, bleibt alles beim Alten, mit einem Satz dazu.
    private func hold(_ id: UUID?) {
        Haptics.tick()
        held = id
        rebuild()
        note = id != nil && held == nil ? T("today.hold.none") : nil
    }

    private var nextTitle: String { held == nil ? T("today.next") : T("today.remix") }

    private var headLine: TodayHead {
        let isOld = DayChoice.weatherIsOld(weatherDay, now: max(today, .now))
        let head = TodayHead.choose(note: note, weatherStamp: weatherDay, isOld: isOld)
        return isBold ? TodayHead.quiet(head) : head
    }

    /// Unter Wetter und Anlass: Meldung, Wetterfrage oder der Satz zur Kombi. „Jacke dazu“ fehlt auch bei der Wetterfrage nicht.
    @ViewBuilder
    private func under(_ item: OutfitSuggestion) -> some View {
        switch headLine {
        case .note(let text): line(text)
        case .firstWeather:
            firstWeatherQuestion
            if !big { gapButton(item) }
        case .weather:
            weatherQuestion
            if !big { gapButton(item) }
        case .caption:
            if !big {
                line(captionText(item))
                gapButton(item)
                ideaLine(item)
            }
        }
    }

    private func line(_ text: String) -> some View {
        Text(text).font(.subheadline).foregroundStyle(Tone.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nur ein Vorschlag und sonst nichts zu sagen: welches eine Teil am meisten ergäbe. Eine Auskunft, kein Kauf-Rat.
    @ViewBuilder
    private func ideaLine(_ item: OutfitSuggestion) -> some View {
        if let idea, gap(item) == nil, wornEvent(item) == nil {
            line(T("today.idea", idea.outfits, T(idea.key))).padding(.top, 4)
        }
    }

    private var weekday: some View {
        Text(today.formatted(.appDateTime.weekday(.wide).locale(AppLang.locale)).capitalizedFirst)
            .font(Face.hero).tracking(-0.7).foregroundStyle(Tone.ink)
            .lineLimit(1).minimumScaleFactor(0.5)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var headButtons: some View {
        menu
        PlusMenu(start: start)
    }

    // MARK: Kombi

    private var stage: some View {
        TabView(selection: $page) {
            ForEach(Array(list.enumerated()), id: \.offset) { index, item in
                OutfitStage(pieces: pieces(item), owned: owned, active: page == index) { sheet = .swap($0.uid) }
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .padding(.top, 10)
    }

    /// Wie viele Teile jeder Art im Schrank sind: Ist es das einzige, gibt es nichts zu tauschen.
    private var owned: [GarmentCategory: Int] {
        garments.reduce(into: [:]) { counts, garment in counts[garment.category, default: 0] += 1 }
    }

    /// Größte Schrift: die Teile nebeneinander, darunter jeder Name mit „Tauschen“.
    @ViewBuilder
    private func bigOutfit(first: Bool) -> some View {
        if list.indices.contains(page) {
            OutfitRow(pieces: pieces(list[page]), owned: owned, first: first) { sheet = .swap($0.uid) }
        }
        if !first, list.indices.contains(page) {
            if list.count > 1 {
                Button(nextTitle, action: next).buttonStyle(.quietInk).padding(.horizontal, 24).padding(.top, 12)
            }
            if note == nil {
                Text(captionText(list[page])).font(.subheadline).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24).padding(.top, 20)
                gapButton(list[page]).padding(.horizontal, 24)
                ideaLine(list[page]).padding(.horizontal, 24)
            }
        }
    }

    private func pieces(_ item: OutfitSuggestion) -> [Garment] {
        item.pieces.compactMap { piece in garments.first { $0.uid == piece.id } }
    }

    private var buttons: some View {
        HStack(spacing: 8) {
            if isBold, showsWorn {
                // Erledigt: „Andere Kombi“ steht dann im Plus.
                EmptyView()
            } else if isBold, list.count > 1, !big {
                calmNext
            } else if list.count > 1 && !big {
                Button(action: next) { Text(nextTitle).lineLimit(2).minimumScaleFactor(0.75) }
                    .buttonStyle(.quietInk).frame(width: 150)
            }
            if list.indices.contains(page) { wearButton(list[page]) }
        }
        // Eine Stufe unter der größten Schrift: Der Knopf bleibt einzeilig, darüber passt „Tauschen“ ganz ins Bild.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .padding(.horizontal, 24).padding(.top, isBold ? 4 : 8).padding(.bottom, isBold ? 12 : 16)
        .background(Tone.page)
        .softEdge(isBold ? Self.calmEdge : StagePlan.softEdge)
    }

    @ViewBuilder
    private func wearButton(_ item: OutfitSuggestion) -> some View {
        if isBold, let event = wornEvent(item), headLine == .caption, !hasOpen(item) {
            // „Heute getragen“ steht schon mit Haken als Überschrift da; hier bleibt nur leise der Weg zurück.
            Button { Wardrobe.undo(event, context: context) } label: {
                Text(T("common.undo")).frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
            }
            .buttonStyle(TextButtonStyle())
        } else if let event = wornEvent(item) {
            Button { Wardrobe.undo(event, context: context) } label: {
                VStack(spacing: 1) {
                    Text(T("today.worn"))
                    Text(T("common.undo")).font(Face.small).foregroundStyle(Tone.muted)
                }
            }
            .buttonStyle(.quietInk)
        } else if isBold, !big {
            Button { wear(item) } label: { Text(T("today.wear")).lineLimit(typeSize > .xLarge ? 2 : 1).minimumScaleFactor(0.75) }
                .buttonStyle(.ink)
        } else {
            Button(T("today.wear")) { wear(item) }.buttonStyle(.ink)
        }
    }

    /// Alles zur gezeigten Kombi und die Planung.
    private var menu: some View {
        Menu {
            if list.indices.contains(page) { comboActions(list[page]) }
            if hasOwn {
                Button { sheet = .own } label: { Label(T("build.saved"), systemImage: "bookmark") }
            }
            planActions
        } label: {
            RoundSymbol(systemImage: "ellipsis")
        }
        .accessibilityLabel(T("today.more"))
        .opacity(list.isEmpty && garments.count < 3 && !hasOwn ? 0 : 1)
        .disabled(list.isEmpty && garments.count < 3 && !hasOwn)
    }

    @ViewBuilder
    private var planActions: some View {
        if garments.count >= 3 {
            Section {
                Button { sheet = .week } label: { Label(T("week.title"), systemImage: "calendar") }
                Button { sheet = .trip } label: { Label(T("trip.title"), systemImage: "suitcase") }
                Button { sheet = .build } label: { Label(T("build.title"), systemImage: "square.on.square") }
            }
        }
    }

    @ViewBuilder
    private func comboActions(_ item: OutfitSuggestion) -> some View {
        let parts = pieces(item)
        Section {
            Button {
                PlanStore.set(parts.map(\.uid), for: PlanStore.tomorrow)
                Haptics.success()
                note = T("today.planned.tomorrow")
            } label: { Label(T("today.plan.tomorrow"), systemImage: "calendar.badge.plus") }
            if isPlanned(item) {
                Button {
                    PlanStore.set([], for: today)
                    tick += 1
                } label: { Label(T("today.plan.drop"), systemImage: "calendar.badge.minus") }
            }
            if !item.isOwn {
                Button {
                    OwnOutfits.add(parts.map(\.uid))
                    hasOwn = true
                    Haptics.success()
                    note = T("today.kept")
                } label: { Label(T("today.keep"), systemImage: "bookmark") }
            }
            ShareLink(item: OutfitPicture(pieces: parts), preview: SharePreview(T("today.share.title"))) {
                Label(T("today.share"), systemImage: "square.and.arrow.up")
            }
        }
    }

    /// Ein kurzer Satz, warum diese Kombi hier steht. Offenes geht vor.
    private func captionText(_ item: OutfitSuggestion) -> String {
        if let open = pieces(item).first(where: \.needsCheck) { return T("today.check.piece", open.name) }
        if let missing = gap(item) { return Self.gapText(missing) }
        if isPlanned(item) { return T("today.plan.today") }
        // Selbst gebaut bleibt tragbar, auch wenn nicht alles passt: ein Hinweis, kein Verstecken.
        if item.isOwn, wornEvent(item) == nil, let hint = OwnFit.hint(item.pieces, occasion: occasion, weather: weather) { return hint.text }
        // Passt nicht ganz, und es fehlt nichts Bestimmtes (selbst getauscht): keine Behauptung über den Anlass.
        if OutfitPlanner.misses(item) > 0, !item.isOwn, wornEvent(item) == nil { return T("reason.closest") }
        if let sleeper = pieces(item).first(where: { OutfitPlanner.restedDays($0.piece, now: .now) != nil }) {
            return sleeper.lastWorn == nil ? T("reason.never", sleeper.name) : T("reason.rested", sleeper.name)
        }
        return item.reasons.first.map(reasonText) ?? ""
    }

    private func isPlanned(_ item: OutfitSuggestion) -> Bool { !planned.isEmpty && Set(planned) == Set(item.pieces.map(\.id)) }

    /// Selbst vorgemerkt: Das war Absicht, dann mahnt hier nichts mehr zu Schuhen. Schon getragen: gar nichts.
    private func gap(_ item: OutfitSuggestion) -> OutfitGap? {
        guard wornEvent(item) == nil else { return nil }
        return OutfitGap.find(item, closet: garments.map(\.piece), occasion: occasion, weather: weather, chosen: isPlanned(item))
    }

    static func gapText(_ gap: OutfitGap) -> String {
        switch gap {
        case .noCoat: return T("today.gap.coat")
        case .addCoat: return T("today.take.coat")
        case .noShoes: return T("today.gap.shoes")
        case .addShoes: return T("today.take.shoes")
        case .occasion(let kinds):
            guard kinds.count == 1, let kind = kinds.first else { return T("today.miss.several") }
            switch kind {
            case .top: return T("today.miss.top")
            case .bottom: return T("today.miss.bottom")
            case .shoes: return T("today.miss.shoes")
            case .outerwear: return T("today.miss.outerwear")
            case .dress, .bag, .accessory: return T("today.miss.several")
            }
        }
    }

    /// „Jacke dazu“ oder „Schuhe dazu“, wenn im Schrank etwas liegt.
    @ViewBuilder
    private func gapButton(_ item: OutfitSuggestion) -> some View {
        switch gap(item) {
        case .addCoat: Button(T("today.add.coat")) { add(.outerwear, to: item) }.buttonStyle(TextButtonStyle())
        case .addShoes: Button(T("today.add.shoes")) { add(.shoes, to: item) }.buttonStyle(TextButtonStyle())
        default: EmptyView()
        }
    }

    private func add(_ category: GarmentCategory, to item: OutfitSuggestion) {
        guard list.indices.contains(page), var next = OutfitPlanner.adding(category, to: item, from: garments.map(\.piece),
                                                                           occasion: occasion, weather: weather) else { return }
        Haptics.tick()
        next.isOwn = false
        // Für heute vorgemerkt: Das dazugelegte Teil gehört dann zum Plan.
        if isPlanned(item) { PlanStore.set(next.pieces.map(\.id), for: today) }
        list[page] = next
    }

    // MARK: Neue Gestaltung

    /// Weicher Rand über den Knöpfen; die Figur endet darüber.
    private static let calmEdge: CGFloat = 14
    /// Zwischen Überschrift und Figur.
    private static let calmTop: CGFloat = 6

    /// Eine Aussage als Überschrift, darunter die Kombi groß. Alles Weitere steht im Plus.
    @ViewBuilder
    private func calmPage(_ size: CGSize) -> some View {
        if list.isEmpty {
            calmHead
            if let missing {
                MissingPieceView(missing: missing, garments: garments, weather: weather, isTall: size.height > 600) { sheet = .day }
                    .padding(.horizontal, 24)
            } else {
                empty.padding(.horizontal, 24).padding(.top, 8)
            }
        } else if big {
            // Bis zum ersten „Tauschen“ mindestens ein Bildschirm: Über dem Knopf stehen keine Reste der nächsten Zeile.
            VStack(alignment: .leading, spacing: 0) {
                calmHead
                calmRow(first: true)
            }
            .frame(minHeight: size.height, alignment: .top)
            calmRow(first: false)
            VStack(alignment: .leading, spacing: 8) {
                if list.count > 1, !showsWorn { Button(nextTitle, action: next).buttonStyle(.quietInk) }
                if list.indices.contains(page) { ideaLine(list[page]) }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 24).padding(.top, 20)
        } else {
            HeadOverStage(page: size.height, least: calmLeast(size.width)) {
                calmHead
                calmStage
            }
        }
    }

    /// Alle Kombis bekommen dieselbe Höhe, damit beim Wischen nichts springt.
    private func calmLeast(_ width: CGFloat) -> CGFloat {
        let kinds: [GarmentCategory: Int] = owned
        let needs: [CGFloat] = list.map { CalmStage.least(pieces($0), owned: kinds, width: width, typeSize: typeSize) }
        return (needs.max() ?? 0) + Self.calmTop + Self.calmEdge
    }

    private var calmStage: some View {
        TabView(selection: $page) {
            ForEach(Array(list.enumerated()), id: \.offset) { index, item in
                CalmStage(pieces: pieces(item), owned: owned, isWorn: wornEvent(item) != nil, onShoes: { addShoes(to: item) }) { sheet = .swap($0.uid) }
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .padding(.top, Self.calmTop).padding(.bottom, Self.calmEdge)
    }

    @ViewBuilder
    private func calmRow(first: Bool) -> some View {
        if list.indices.contains(page) {
            OutfitRow(pieces: pieces(list[page]), owned: owned, first: first, isCalm: true, isWorn: wornEvent(list[page]) != nil) { sheet = .swap($0.uid) }
        }
    }

    private var calmHead: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                calmDay
                Spacer(minLength: 0)
                calmMenu
            }
            .padding(.bottom, 8)
            if list.indices.contains(page) {
                calmUnder(list[page])
            } else if missing == nil {
                Headline(text: T("today.empty.title"))
            }
            if let garment = garments.first(where: { $0.uid == held }) { heldLine(garment).dynamicTypeSize(...DynamicTypeSize.accessibility2) }
        }
        .padding(.horizontal, 24).padding(.top, 3)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „Freitag, mild, Alltag“ als Kapsel wie die anderen Tasten: Ein Tipp ändert Wetter und Anlass.
    private var calmDay: some View {
        Button { sheet = .day } label: {
            HStack(spacing: 6) {
                Text(calmDayText).font(Face.body).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(Tone.ink)
            .padding(.horizontal, 16)
            .frame(minHeight: 44, alignment: .leading)
            .background(Tone.soft, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityHint(T("day.title"))
    }

    /// Solange das Wetter noch nie gewählt wurde, steht keines da.
    private var calmDayText: String {
        let day: String = today.formatted(.appDateTime.weekday(.wide).locale(AppLang.locale)).capitalizedFirst
        let isUnset: Bool = weatherDay <= 0 && !list.isEmpty
        return DayLine.text(day: day, weather: isUnset ? nil : weather.title, occasion: occasion.title, language: AppLang.current)
    }

    /// Ein Knopf statt zwei: Neues, dann alles zur gezeigten Kombi und die Planung.
    private var calmMenu: some View {
        PlusMenu(start: start) {
            Section {
                if showsWorn, list.count > 1 {
                    Button(action: next) { Label(nextTitle, systemImage: "arrow.right") }
                }
                if list.indices.contains(page) {
                    Menu { comboActions(list[page]) } label: { Label(T("today.more"), systemImage: "ellipsis.circle") }
                }
                if hasOwn {
                    Button { sheet = .own } label: { Label(T("build.saved"), systemImage: "bookmark") }
                }
            }
            planActions
        }
        .accessibilityLabel(list.isEmpty ? T("add.title") : T("add.title") + ", " + T("today.more"))
    }

    @ViewBuilder
    private func calmUnder(_ item: OutfitSuggestion) -> some View {
        switch headLine {
        case .note(let text):
            Headline(text: text)
        case .firstWeather:
            Headline(text: T("weather.ask.first"))
            // Auswahl sieht aus wie Tasten, nicht wie Text.
            FlowLayout(spacing: 8) {
                ForEach(Weather.allCases) { item in
                    Button { choose(item) } label: { WordChoice(text: item.title, selected: false) }
                }
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 10)
            calmGap(item)
        case .weather, .caption:
            if wornEvent(item) != nil, !hasOpen(item) {
                DoneHeadline(text: calmTitle(item), note: T("today.worn.note"))
            } else {
                Headline(text: calmTitle(item))
            }
            calmGap(item)
            if !big { ideaLine(item) }
        }
    }

    @ViewBuilder
    private func calmGap(_ item: OutfitSuggestion) -> some View {
        // „Schuhe dazu“ steht schon neben der Figur; nur in der größten Schrift gibt es diesen Platz nicht.
        if big || gap(item) != .addShoes {
            gapButton(item).dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    /// Aus dem Schrank, wenn dort passende liegen; sonst ein Foto von neuen.
    private func addShoes(to item: OutfitSuggestion) {
        if OutfitPlanner.adding(.shoes, to: item, from: garments.map(\.piece), occasion: occasion, weather: weather) != nil {
            add(.shoes, to: item)
        } else {
            start(.addPiece)
        }
    }

    /// Die gezeigte Kombi ist heute schon eingetragen.
    private var showsWorn: Bool { list.indices.contains(page) && wornEvent(list[page]) != nil }

    private func hasOpen(_ item: OutfitSuggestion) -> Bool { pieces(item).contains { $0.needsCheck } }

    private func calmTitle(_ item: OutfitSuggestion) -> String {
        if wornEvent(item) != nil, !hasOpen(item) { return T("today.worn") }
        // Als Frage, auf die „Trage ich heute“ die Antwort ist: Vorgemerkt ist noch nicht getragen.
        if isPlanned(item), !hasOpen(item), gap(item) == nil { return T("today.plan.ask") }
        let text: String = captionText(item)
        return text.isEmpty ? T("today.share.title") : text
    }

    /// Ruhige zweite Taste neben dem Hauptknopf.
    private var calmNext: some View {
        let isLarge: Bool = typeSize > .xLarge
        return Button(action: next) {
            Text(nextTitle).lineLimit(isLarge ? 2 : 1).minimumScaleFactor(0.75)
        }
        .buttonStyle(InkButtonStyle(quiet: true, wide: isLarge))
        .frame(width: isLarge ? 148 : nil)
        .fixedSize(horizontal: !isLarge, vertical: false)
    }

    // MARK: Wetter nachfragen

    /// Noch nie gewählt: offen fragen, ohne eine Wahl zu unterstellen.
    private var firstWeatherQuestion: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("weather.ask.first")).font(.subheadline).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
            FlowLayout(spacing: 24) {
                ForEach(Weather.allCases) { item in
                    Button(item.title) { choose(item) }
                }
            }
            .buttonStyle(TextButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func choose(_ item: Weather) {
        Haptics.tick()
        weatherRaw = item.rawValue
        weatherDay = Date.now.timeIntervalSince1970
    }

    /// Das Wetter wählt man von Hand. Ist die Wahl älter als ein Tag, fragt die Seite einmal nach.
    private var weatherQuestion: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("weather.ask", weather.title)).font(.subheadline).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
            FlowLayout(spacing: 24) {
                Button(T("weather.ask.yes")) {
                    Haptics.tick()
                    weatherDay = Date.now.timeIntervalSince1970
                }
                Button(T("weather.ask.change")) { sheet = .day }
            }
            .buttonStyle(TextButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func reasonText(_ reason: OutfitSuggestion.Reason) -> String {
        switch reason {
        case .own: return T("reason.own")
        case .colors: return T("reason.colors")
        case .occasion: return T("reason.occasion", occasion.title)
        case .weather: return T("reason.weather")
        case .formality: return T("reason.formality")
        case .fresh, .rested, .sleeper: return T("reason.fresh")
        case .closest: return T("reason.closest")
        }
    }

    // MARK: Handlungen

    private func next() {
        Haptics.tick()
        let target = (page + 1) % max(list.count, 1)
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { page = target }
    }

    private func wear(_ item: OutfitSuggestion) {
        // Eine vorgemerkte Kombi gehört zum Anlass, der im Wochenplan steht.
        let reason = isPlanned(item) ? WeekOccasions.occasion(on: today) ?? occasion : occasion
        Wardrobe.wear(pieces(item), occasion: reason, context: context, badges: badges)
        core.notePositiveMoment()
        let ids = Set(item.pieces.map(\.id))
        let all = (try? context.fetch(FetchDescriptor<WearEvent>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        justWorn = all.first { Set($0.garmentIDs) == ids && Calendar.current.isDate($0.date, inSameDayAs: today) }
    }

    private func swapSheet(_ id: UUID) -> some View {
        SwapSheet(
            garment: garments.first { $0.uid == id },
            options: list.indices.contains(page)
                ? OutfitPlanner.swapOptions(in: list[page], replacing: id, from: garments.map(\.piece), occasion: occasion, weather: weather, limit: 30)
                : [],
            garments: garments,
            current: list.indices.contains(page) ? Set(list[page].pieces.map(\.id)) : [],
            isHeld: held == id,
            onHold: { hold(held == id ? nil : id) }
        ) { option in
            guard list.indices.contains(page) else { return }
            var changed = option
            changed.isOwn = false
            // Das feste Teil selbst wurde getauscht: Damit ist es nicht mehr fest.
            if !changed.pieces.contains(where: { $0.id == held }) { held = nil }
            list[page] = changed
        }
    }

    // MARK: Darunter

    private var recentLooks: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(T("today.looks"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(looks.prefix(12)) { look in
                        NavigationLink { LookDetailView(look: look) } label: { LookTile(look: look) }
                    }
                }
            }
            .scrollClipDisabled()
        }
    }

    private var starters: [StarterPiece] { StarterChoice.pieces(starterRaw) }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !garments.isEmpty { WaitingThread() }
            // Der Wochentag ist die eine Überschrift der Seite, darunter steht nur noch Text.
            if !isBold { Text(T("today.empty.title")).font(Face.strong).foregroundStyle(Tone.ink) }
            Text(garments.isEmpty ? T("today.empty.body") : T("today.empty.missing")).font(Face.body).foregroundStyle(Tone.muted)
            // Noch nichts da: Jedes angetippte Teil verlängert den Faden, daraus wird gleich die erste Kombi.
            if garments.isEmpty { GrowingThread().padding(.top, 8) }
            if garments.isEmpty, !starters.isEmpty {
                Button(T("starter.add", starters.count)) {
                    if StarterChoice.add(starters, context: context, badges: badges) { starterRaw = "" }
                }
                .buttonStyle(.ink).padding(.top, 8)
            } else {
                Button(T("today.empty.pick"), action: openCloset).buttonStyle(.ink).padding(.top, 8)
            }
            ForEach(EmptyToday.actions(garments: garments.count)) { action in
                Button { start(action) } label: { Text(EmptyToday.title(action)).frame(maxWidth: .infinity) }
                    .buttonStyle(PillButtonStyle(fill: Tone.soft))
                    .accessibilityIdentifier("today.empty.\(action.rawValue)")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Nur für automatische Bildschirmfotos (`-shotOpen swap|week|trip|day|worn|own|planned`).
    private func openForShot() {
        switch UserDefaults.standard.string(forKey: "shotOpen") {
        case "week": sheet = .week
        case "trip": sheet = .trip
        case "day": sheet = .day
        case "own": sheet = .own
        case "planned":
            Task {
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                note = T("today.planned.tomorrow")
            }
        case "worn":
            Task {
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                if list.indices.contains(page) { wear(list[page]) }
            }
        case "swap":
            Task {
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                if let id = list.first?.pieces.first(where: { $0.category == .top })?.id { sheet = .swap(id) }
            }
        default: break
        }
    }
}

/// Knöpfe der Heute-Seite ohne Kombi, unter dem Weg in den Schrank.
enum EmptyToday {
    /// Bei leerem Schrank steht die Prüfung direkt hier: Sie braucht keine eigenen Teile und ist sonst nur über das Plus zu finden.
    static func actions(garments: Int) -> [StartAction] { garments == 0 ? [.checkOutfit, .addPiece] : [.addPiece] }

    static func title(_ action: StartAction) -> String { action == .checkOutfit ? T("add.check") : T("add.photo") }
}

/// Die graue Zeile über der Überschrift, mitten im Satz klein geschrieben. Im Deutschen bleibt der Anlass groß, er ist ein Hauptwort.
enum DayLine {
    static func text(day: String, weather: String?, occasion: String, language: String) -> String {
        let quiet: String? = weather.map { lowered($0) }
        let reason: String = language == "de" ? occasion : lowered(occasion)
        return [day, quiet, reason].compactMap { $0 }.joined(separator: ", ")
    }

    private static func lowered(_ text: String) -> String { text.prefix(1).lowercased() + String(text.dropFirst()) }
}

extension String {
    /// „donnerstag“ → „Donnerstag“ (viele Sprachen schreiben Wochentage klein).
    var capitalizedFirst: String { self.prefix(1).uppercased() + String(self.dropFirst()) }
}

// MARK: - Kombi am Faden

/// Name eines Teils mit „Tauschen“; beim einzigen seiner Art steht stattdessen, warum es nichts zu tauschen gibt.
enum OnlyOne {
    static func text(_ category: GarmentCategory) -> String {
        switch category {
        case .top: return T("only.top")
        case .bottom: return T("only.bottom")
        case .dress: return T("only.dress")
        case .outerwear: return T("only.outerwear")
        case .shoes: return T("only.shoes")
        case .bag: return T("only.bag")
        case .accessory: return T("only.accessory")
        }
    }
}

/// Eine Kombi wie angezogen: links die Figur aus den eigenen Fotos, durch sie der Faden, rechts die Namen.
struct OutfitStage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let pieces: [Garment]
    /// Teile je Art im Schrank; `nil` = nur Namen, ohne „Tauschen“ (geteiltes Bild, Kombi bauen).
    var owned: [GarmentCategory: Int]?
    /// Nur die sichtbare Seite näht.
    var active = true
    let onTap: (Garment) -> Void
    @State private var drawn: CGFloat = 1

    private var shown: [Garment] { Array(BodyOrder.sorted(pieces) { $0.category }.prefix(StagePlan.maxPieces)) }

    /// Umrechnung der Figur in die Fläche.
    private struct Scale {
        let factor: CGFloat
        let x: CGFloat
        let labelX: CGFloat
        let labelWidth: CGFloat

        init(_ size: CGSize, tall: CGFloat) {
            // Rechts bleiben mindestens 118 Punkte für die Namen.
            factor = max(min((size.height - 10) / tall, (size.width - 201) / StagePlan.size.width), 0.3)
            x = 28
            labelX = x + StagePlan.size.width * factor + StagePlan.labelGap
            labelWidth = max(size.width - labelX - 12, 60)
        }
    }

    var body: some View {
        let items = shown
        let kinds = items.map(\.category)
        let ids = items.map(\.uid)
        GeometryReader { geo in
            let hem = StagePlan.hemLine(of: items.filter { $0.category == .bottom || $0.category == .dress }.map { FigurePiece($0) })
            let tall = StagePlan.tall(kinds, hem: hem)
            let scale = Scale(geo.size, tall: tall)
            let tops = StagePlan.labels(kinds, height: tall * scale.factor, hem: hem)
            let pictures = StagePlan.showsBesidePicture(kinds, height: tall * scale.factor)
            // Mit größerer Schrift werden die Namen höher als gerechnet: Dann steht die Nadel immer neben ihnen.
            let isAside: Bool = typeSize > .large
                || StagePlan.needleDodges(kinds, height: tall * scale.factor, hem: hem)
            let needle: CGPoint = StagePlan.needle(kinds, hem: hem, aside: isAside)
            let needleLength: CGFloat = StagePlan.needleLength(kinds, hem: hem, scale: scale.factor, aside: isAside)
            ZStack(alignment: .topLeading) {
                Color.clear
                Twine(line: ThreadPath(line: StagePlan.arcs(kinds, hem: hem).fitted(scale.factor, x: scale.x)), width: 3.4, drawn: drawn, ends: .both)
                    // Vor der Kombi: Man sieht, wo der Faden in den Stoff geht und wieder herauskommt.
                    .zIndex(19)
                ForEach(items, id: \.uid) { garment in
                    if let place = StagePlan.frame(garment.category, among: kinds, hem: hem) {
                        // Zwei Oberteile: leicht versetzt, damit beide Lagen zu sehen sind.
                        let frame = place.offsetBy(dx: Self.layerShift(garment, among: items), dy: 0)
                        let lift = garment.category == .shoes ? StagePlan.shoeLift(kinds, hem: hem, drawn: garment.photo == nil) : 0
                        figure(garment, frame: frame.offsetBy(dx: 0, dy: -lift).scaled(scale.factor), x: scale.x, opens: StagePlan.opens(kinds))
                            .zIndex(Double(1 + StagePlan.layer(garment.category, drawn: garment.photo == nil)))
                    }
                }
                Twine(line: ThreadPath(line: StagePlan.tail(kinds, hem: hem, aside: isAside).fitted(scale.factor, x: scale.x)), width: 3.4, drawn: drawn, ends: .start).zIndex(20)
                Needle(x: scale.x + needle.x * scale.factor, y: needle.y * scale.factor, angle: StagePlan.needleAngle(aside: isAside), length: needleLength)
                    .zIndex(20)
                ForEach(Array(items.enumerated()), id: \.element.uid) { index, garment in
                    PieceLabel(garment: garment, owned: owned, compact: StagePlan.isCompact(kinds), showsPicture: pictures) { onTap(garment) }
                        .frame(width: scale.labelWidth, alignment: .leading)
                        .offset(x: scale.labelX, y: tops[index])
                        .zIndex(30)
                }
            }
            .animation(reduceMotion ? nil : .snappy(duration: 0.35), value: ids)
        }
        .onChange(of: ids) { _, _ in sew() }
        .onChange(of: active) { _, now in if now { sew() } }
    }

    static func layerShift(_ garment: Garment, among items: [Garment]) -> CGFloat {
        let tops = items.filter { $0.category == .top }
        guard tops.count > 1, garment.category == .top else { return 0 }
        return garment.uid == tops.first?.uid ? -24 : 24
    }

    private func figure(_ garment: Garment, frame: CGRect, x: CGFloat, opens: Bool) -> some View {
        Button { onTap(garment) } label: {
            GarmentPiece(garment: garment, open: opens)
                .frame(width: frame.width, height: frame.height, alignment: StagePlan.anchor(garment.category))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Der offene Mantel liegt über allem; Tippen trifft das Teil darunter, getauscht wird er an seinem Namen.
        .allowsHitTesting(garment.category != .outerwear || garment.photo != nil)
        .offset(x: x + frame.minX, y: frame.minY)
        .transition(.opacity)
        // Der Name rechts trägt dieselbe Handlung, darum liest VoiceOver das Bild nicht noch einmal vor.
        .accessibilityHidden(true)
    }

    /// Der Faden wird neu gezogen.
    private func sew() {
        guard !reduceMotion else { return }
        drawn = 0
        withAnimation(.easeInOut(duration: 0.55)) { drawn = 1 }
    }
}

extension Path {
    /// Weg der Figur (207 × 612) in die Fläche gerechnet.
    func fitted(_ factor: CGFloat, x: CGFloat) -> Path {
        applying(CGAffineTransform(a: factor, b: 0, c: 0, d: factor, tx: x, ty: 0))
    }
}

/// Name neben der Figur, bei Tasche und Zubehör mit dem Bild darüber.
struct PieceLabel: View {
    let garment: Garment
    let owned: [GarmentCategory: Int]?
    let compact: Bool
    var showsPicture = true
    let onSwap: () -> Void

    private var isOnly: Bool { (owned?[garment.category] ?? 0) <= 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsPicture && StagePlan.isBeside(garment.category) {
                GarmentPiece(garment: garment).frame(maxWidth: 90, alignment: .leading).frame(height: compact ? 40 : 70).padding(.bottom, 4)
            }
            if compact && owned != nil && !isOnly {
                // Eng: Name und „Tauschen“ sind eine gemeinsame Taste, so bleibt Platz für zwei Zeilen Name.
                Button(action: onSwap) {
                    VStack(alignment: .leading, spacing: 0) {
                        name
                        Text(T("today.swap")).font(Face.small).underline().foregroundStyle(Tone.muted).lineLimit(1).minimumScaleFactor(0.85)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(spokenName + ", " + T("today.swap"))
            } else {
                name
                rest
            }
        }
    }

    private var spokenName: String { garment.needsCheck ? garment.name + ", " + T("unsure.badge") : garment.name }

    private var name: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(garment.name).font(compact ? Face.smallStrong : .subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
                .lineLimit(2).minimumScaleFactor(0.85).multilineTextAlignment(.leading)
            if garment.needsCheck {
                Image(systemName: "questionmark.circle").font(.subheadline).foregroundStyle(Tone.warn)
                    .accessibilityLabel(T("unsure.badge"))
            }
        }
    }

    @ViewBuilder
    private var rest: some View {
        if owned != nil {
            if isOnly {
                Text(OnlyOne.text(garment.category)).font(compact ? Face.small : .subheadline).foregroundStyle(Tone.muted)
                    .lineLimit(compact ? 2 : 3).minimumScaleFactor(0.85)
            } else {
                Button(action: onSwap) {
                    Text(T("today.swap")).font(.subheadline.weight(.medium)).foregroundStyle(Tone.ink)
                        .lineLimit(1).minimumScaleFactor(0.75)
                        .padding(.horizontal, 16).frame(minHeight: 44)
                        .background(Tone.soft, in: Capsule()).contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
                .accessibilityLabel(T("today.swap") + ", " + garment.name)
                .accessibilityHint(T("today.swap.hint"))
            }
        }
    }
}

/// Dieselbe Kombi, wenn sehr große Schrift neben der Figur keinen Platz lässt.
struct OutfitRow: View {
    let pieces: [Garment]
    let owned: [GarmentCategory: Int]
    /// Das Bild mit dem ersten Teil, sonst die übrigen Namen: Sie beginnen erst unter dem ersten Bildschirm.
    let first: Bool
    /// Neue Gestaltung: kein Faden über der Kleidung, „Tauschen“ mit Zeichen, Schrift etwas begrenzt.
    var isCalm = false
    /// Heute schon getragen: statt „Tauschen“ steht da, wie oft das Teil schon dran war.
    var isWorn = false
    let onSwap: (Garment) -> Void

    private var shown: [Garment] { BodyOrder.sorted(pieces) { $0.category } }
    private var named: [Garment] { first ? Array(shown.prefix(1)) : Array(shown.dropFirst()) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if first { picture }
            ForEach(named, id: \.uid) { garment in
                if isCalm { calmLabel(garment) } else { label(garment) }
            }
        }
        .padding(.top, 12)
    }

    /// Dieselben Verhältnisse wie an der Figur, damit die Hose nicht doppelt so groß wirkt wie das Oberteil.
    private var picture: some View {
        GeometryReader { geo in
            let items = Array(shown.prefix(StagePlan.maxPieces))
            let sizes = items.map { StagePlan.frame($0.category, among: [])?.size ?? CGSize(width: 110, height: 110) }
            let wide = max(sizes.reduce(0) { $0 + $1.width }, 1), high = max(sizes.map(\.height).max() ?? 1, 1)
            let factor = min(geo.size.width / wide, geo.size.height / high)
            ZStack {
                HStack(alignment: .center, spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.uid) { index, garment in
                        GarmentPiece(garment: garment).frame(width: sizes[index].width * factor, height: sizes[index].height * factor)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                if !isCalm {
                    Twine(line: ThreadPath(line: Self.thread(sizes.map { $0.width * factor }, in: geo.size)), width: 3.6, ends: .both)
                }
            }
        }
        .frame(height: 190)
        .padding(.horizontal, 12)
        .accessibilityHidden(true)
    }

    /// Von Rand zu Rand durch jedes Teil, wie an der Figur mit sichtbaren Einstichen.
    private static func thread(_ widths: [CGFloat], in size: CGSize) -> Path {
        var left = (size.width - widths.reduce(0, +)) / 2
        var spots: [CGPoint] = []
        for width in widths {
            spots.append(CGPoint(x: left + width / 2, y: size.height * 0.5))
            left += width
        }
        return ThreadRow.path(spots, reach: widths.map { $0 * 0.18 }, left: -24, right: size.width + 24)
    }

    private func calmLabel(_ garment: Garment) -> some View {
        let isOnly: Bool = (owned[garment.category] ?? 0) <= 1
        return VStack(alignment: .leading, spacing: 4) {
            Text(garment.name).font(Face.strong).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
            if garment.needsCheck { Text(T("unsure.badge")).font(Face.body).foregroundStyle(Tone.warn) }
            if isWorn || isOnly {
                Text(isWorn ? T("worn.times", garment.wearCount) : OnlyOne.text(garment.category)).font(Face.body).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Button { onSwap(garment) } label: {
                    SwapWord(font: Face.body, icon: .system(.subheadline, weight: .medium))
                        .padding(.horizontal, 20).frame(minHeight: 48)
                        .background(Tone.soft, in: Capsule()).contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("today.swap") + ", " + garment.name)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, 24)
    }

    private func label(_ garment: Garment) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(garment.name).font(Face.body).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
            if garment.needsCheck { Text(T("unsure.badge")).font(Face.body).foregroundStyle(Tone.warn) }
            if (owned[garment.category] ?? 0) <= 1 {
                Text(OnlyOne.text(garment.category)).font(Face.body).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Button { onSwap(garment) } label: {
                    Text(T("today.swap")).font(Face.body).foregroundStyle(Tone.ink).lineLimit(1).minimumScaleFactor(0.65)
                        .padding(.horizontal, 24).frame(minHeight: 56)
                        .background(Tone.soft, in: Capsule()).contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("today.swap") + ", " + garment.name)
            }
        }
        .padding(.horizontal, 24)
    }
}

/// Wetter und Anlass für die Vorschläge.
struct DayChoiceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(DayChoice.occasionKey) private var occasionRaw = ""
    @AppStorage(DayChoice.weatherKey) private var weatherRaw = Weather.mild.rawValue
    @AppStorage(DayChoice.weatherDayKey) private var weatherDay = 0.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SectionTitle(T("day.weather")).padding(.top, 28)
                FlowLayout(spacing: 8) {
                    ForEach(Weather.allCases) { item in
                        let on = item.rawValue == weatherRaw
                        Button {
                            Haptics.tick()
                            weatherRaw = item.rawValue
                            weatherDay = Date.now.timeIntervalSince1970
                        } label: { WordChoice(text: item.title, selected: on) }
                            .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                SectionTitle(T("day.occasion")).padding(.top, 14)
                FlowLayout(spacing: 8) {
                    ForEach(Occasion.allCases) { item in
                        let on = item == DayChoice.occasion(occasionRaw)
                        Button { Haptics.tick(); occasionRaw = item.rawValue } label: { WordChoice(text: item.title, selected: on) }
                            .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                Button(T("day.done")) {
                    // Gesehen und gelassen: Das Wetter gilt als bestätigt.
                    weatherDay = Date.now.timeIntervalSince1970
                    dismiss()
                }
                .buttonStyle(.ink).padding(.top, 20)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24).padding(.bottom, 24)
        }
        .pageGround()
        .presentationDetents([.fraction(0.62), .large])
        .presentationBackground(Tone.page)
    }
}

/// Ein Teil der Kombi tauschen: andere Teile derselben Art, das passendste zuerst.
struct SwapSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let garment: Garment?
    let options: [OutfitSuggestion]
    let garments: [Garment]
    /// Teile, die schon in der Kombi sind.
    let current: Set<UUID>
    let isHeld: Bool
    let onHold: () -> Void
    let onPick: (OutfitSuggestion) -> Void

    private func replacement(_ option: OutfitSuggestion) -> Garment? {
        guard let piece = option.pieces.first(where: { !current.contains($0.id) }) else { return nil }
        return garments.first { $0.uid == piece.id }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Button { onHold(); dismiss() } label: {
                        Label(isHeld ? T("today.hold.stop") : T("today.hold"), systemImage: isHeld ? "pin.slash" : "pin")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(PillButtonStyle(fill: Tone.soft))
                    Text(options.isEmpty ? T("today.swap.none") : T("today.swap.sub")).font(Face.body).foregroundStyle(Tone.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    LazyVGrid(columns: ClosetGrid.columns(typeSize), spacing: 14) {
                        ForEach(options) { option in
                            if let other = replacement(option) {
                                Button { Haptics.tick(); onPick(option); dismiss() } label: { ClosetCell(garment: other) }.buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24).padding(.vertical, 12)
            }
            .pageGround()
            .navigationTitle(garment?.name ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { CloseMark { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Tone.page)
    }
}

/// Kachel eines geprüften Outfits.
struct LookTile: View {
    let look: Look

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Group {
                if let data = look.photo, let image = UIImage(data: data) {
                    Color.clear.overlay { Image(uiImage: image).resizable().scaledToFill() }
                } else {
                    Tone.page.overlay { GarmentFigure(cut: .shirt).padding(24) }
                }
            }
            .frame(width: 108, height: 144)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            Text(look.date.formatted(.appDateTime.day().month(.abbreviated).locale(AppLang.locale))).font(Face.small).foregroundStyle(Tone.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(look.verdict)
    }
}
