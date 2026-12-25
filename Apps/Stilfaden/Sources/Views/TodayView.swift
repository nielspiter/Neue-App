import SwiftUI
import SwiftData
import PhotoCore

/// Heute: eine Kombi aus dem eigenen Schrank, groß, durch den roten Faden verbunden. Wischen zeigt die nächste,
/// Tippen auf ein Teil tauscht nur dieses.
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
    @State private var today = Calendar.current.startOfDay(for: .now)
    @State private var list: [OutfitSuggestion] = []
    @State private var page = 0
    @State private var tick = 0
    @State private var sheet: Panel?
    @State private var note: String?

    let start: (StartAction) -> Void
    let openCloset: () -> Void

    private enum Panel: Identifiable {
        case day, week, trip, build
        case swap(UUID)

        var id: String {
            switch self {
            case .day: return "day"
            case .week: return "week"
            case .trip: return "trip"
            case .build: return "build"
            case .swap(let id): return id.uuidString
            }
        }
    }

    private var occasion: Occasion { DayChoice.occasion(occasionRaw) }
    private var weather: Weather { Weather(rawValue: weatherRaw) ?? .mild }
    private var big: Bool { typeSize.isAccessibilitySize }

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
                        head.padding(.horizontal, 24)
                        if list.isEmpty {
                            empty(height: geo.size.height).padding(.horizontal, 24)
                        } else {
                            stage(height: max(geo.size.height - 232, 400))
                            buttons.padding(.horizontal, 24)
                            caption.padding(.horizontal, 24).padding(.top, 14)
                        }
                        more.padding(.horizontal, 24).padding(.top, 28)
                    }
                    .padding(.top, 6).padding(.bottom, 28)
                }
            }
            .page()
            .underClock()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear(perform: openForShot)
        .onChange(of: key, initial: true) { _, _ in rebuild() }
        .onChange(of: phase) { _, now in
            guard now == .active else { return }
            today = Calendar.current.startOfDay(for: .now)
        }
        .sheet(item: $sheet) { panel in
            switch panel {
            case .day: DayChoiceSheet()
            case .week: WeekPlanView().onDisappear { tick += 1 }
            case .trip: TripView()
            case .build: BuildOutfitView().onDisappear { tick += 1 }
            case .swap(let id): swapSheet(id)
            }
        }
    }

    // MARK: Liste

    /// Alles, was die Vorschläge verändert. Tragen gehört absichtlich nicht dazu, damit die Kombi danach stehen bleibt.
    private struct Key: Equatable {
        let garments: [String]
        let occasion: Occasion
        let weather: Weather
        let day: Date
        let tick: Int
    }

    private var key: Key {
        Key(garments: garments.map { "\($0.uid)\($0.categoryRaw)\($0.colorHex)\($0.formality)\($0.warmthRaw)\($0.occasionsRaw)" },
            occasion: occasion, weather: weather, day: today, tick: tick)
    }

    private func rebuild() {
        let shown = list.indices.contains(page) ? Set(list[page].pieces.map(\.id)) : []
        list = TodayList.make(from: garments.map(\.piece), worn: wornToday.first { $0.garmentIDs.count >= 2 }?.garmentIDs ?? [], planned: planned,
                              own: OwnOutfits.all().map(\.pieceIDs), occasion: occasion, weather: weather)
        page = list.firstIndex { Set($0.pieces.map(\.id)) == shown } ?? 0
    }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 2) {
            PageHead(title: today.formatted(.dateTime.weekday(.wide).locale(AppLang.locale)).capitalizedFirst) { PlusMenu(start: start) }
            Button { sheet = .day } label: {
                HStack(spacing: 6) {
                    Text(weather.title + " · " + occasion.title).font(Face.body)
                    Image(systemName: "chevron.down").font(.caption.weight(.semibold)).accessibilityHidden(true)
                }
                .foregroundStyle(Tone.muted)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("day.title"))
        }
    }

    // MARK: Kombi

    @ViewBuilder
    private func stage(height: CGFloat) -> some View {
        if big {
            if list.indices.contains(page) {
                OutfitList(pieces: pieces(list[page])) { sheet = .swap($0.uid) }.padding(.horizontal, 24).padding(.bottom, 20)
            }
        } else {
            TabView(selection: $page) {
                ForEach(Array(list.enumerated()), id: \.offset) { index, item in
                    OutfitStage(pieces: pieces(item), active: page == index) { sheet = .swap($0.uid) }.tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: height)
        }
    }

    private func pieces(_ item: OutfitSuggestion) -> [Garment] {
        item.pieces.compactMap { piece in garments.first { $0.uid == piece.id } }
    }

    private var buttons: some View {
        let layout = big ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            if list.count > 1 {
                Button(action: next) { SquareSymbol(systemImage: "shuffle") }
                    .buttonStyle(.plain).accessibilityLabel(T("today.next"))
            }
            if list.indices.contains(page) {
                wearButton(list[page])
                menu(list[page])
            }
        }
    }

    @ViewBuilder
    private func wearButton(_ item: OutfitSuggestion) -> some View {
        if let event = wornEvent(item) {
            Button { Wardrobe.undo(event, context: context) } label: {
                VStack(spacing: 1) {
                    Text(T("today.worn"))
                    Text(T("common.undo")).font(Face.small).foregroundStyle(Tone.muted)
                }
            }
            .buttonStyle(.quietInk)
        } else {
            Button(T("today.wear")) { wear(item) }.buttonStyle(.ink)
        }
    }

    private func menu(_ item: OutfitSuggestion) -> some View {
        let parts = pieces(item)
        let isPlanned = Set(planned) == Set(item.pieces.map(\.id))
        return Menu {
            Button {
                PlanStore.set(parts.map(\.uid), for: PlanStore.tomorrow)
                Haptics.success()
                note = T("today.planned.tomorrow")
            } label: { Label(T("today.plan.tomorrow"), systemImage: "calendar.badge.plus") }
            if isPlanned {
                Button {
                    PlanStore.set([], for: today)
                    tick += 1
                } label: { Label(T("today.plan.drop"), systemImage: "calendar.badge.minus") }
            }
            if !item.isOwn {
                Button {
                    OwnOutfits.add(parts.map(\.uid))
                    Haptics.success()
                    note = T("today.kept")
                } label: { Label(T("today.keep"), systemImage: "bookmark") }
            }
            ShareLink(item: OutfitPicture(pieces: parts), preview: SharePreview(T("today.share.title"))) {
                Label(T("today.share"), systemImage: "square.and.arrow.up")
            }
        } label: {
            SquareSymbol(systemImage: "ellipsis")
        }
        .accessibilityLabel(T("today.more"))
    }

    /// Ein Satz, warum diese Kombi hier steht, oder was gerade passiert ist.
    @ViewBuilder
    private var caption: some View {
        if list.indices.contains(page) {
            Text(note ?? captionText(list[page])).font(Face.small).foregroundStyle(Tone.muted)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .onChange(of: page) { _, _ in note = nil }
        }
    }

    private func captionText(_ item: OutfitSuggestion) -> String {
        let kinds = item.pieces.map(\.category)
        if let open = pieces(item).first(where: \.needsCheck) { return T("today.check.piece", open.name) }
        if weather == .cold && !kinds.contains(.outerwear) { return T("today.gap.coat") }
        if !kinds.contains(.shoes) { return T("today.gap.shoes") }
        if !planned.isEmpty, Set(planned) == Set(item.pieces.map(\.id)) { return T("today.plan.today") }
        if let sleeper = pieces(item).first(where: { OutfitPlanner.restedDays($0.piece, now: .now) != nil }) {
            return sleeper.lastWorn == nil ? T("reason.never", sleeper.name) : T("reason.rested", sleeper.name)
        }
        return item.reasons.first.map(reasonText) ?? ""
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
        let isPlanned = Set(planned) == Set(item.pieces.map(\.id))
        let reason = isPlanned ? WeekOccasions.occasion(on: today) ?? occasion : occasion
        Wardrobe.wear(pieces(item), occasion: reason, context: context, badges: badges)
        core.notePositiveMoment()
    }

    private func swapSheet(_ id: UUID) -> some View {
        SwapSheet(
            garment: garments.first { $0.uid == id },
            options: list.indices.contains(page)
                ? OutfitPlanner.swapOptions(in: list[page], replacing: id, from: garments.map(\.piece), occasion: occasion, weather: weather, limit: 30)
                : [],
            garments: garments,
            current: list.indices.contains(page) ? Set(list[page].pieces.map(\.id)) : []
        ) { option in
            guard list.indices.contains(page) else { return }
            var changed = option
            changed.isOwn = false
            list[page] = changed
        }
    }

    // MARK: Darunter

    private var more: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { start(.checkOutfit) } label: { TapRow(title: T("add.check"), detail: checkDetail) }
            Button { start(.buyCheck) } label: { TapRow(title: T("add.buy"), detail: T("today.buy.sub")) }
            if garments.count >= 3 {
                Button { sheet = .week } label: { TapRow(title: T("week.title"), detail: T("today.week.sub")) }
                Button { sheet = .trip } label: { TapRow(title: T("trip.title"), detail: T("today.trip.sub")) }
                Button { sheet = .build } label: { TapRow(title: T("build.title"), detail: T("today.build.sub")) }
            }
            if !looks.isEmpty { recentLooks.padding(.top, 28) }
        }
        .buttonStyle(.plain)
    }

    private var checkDetail: String {
        core.purchases.hasAccess ? T("today.check.sub") : T("today.check.free", core.gate.freeScansLeft)
    }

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

    private func empty(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ThreadBanner(height: min(height * 0.34, 230)).padding(.vertical, 20)
            Text(T("today.empty.title")).font(Face.title).foregroundStyle(Tone.ink)
            Text(garments.isEmpty ? T("today.empty.body") : T("today.empty.missing")).font(Face.body).foregroundStyle(Tone.muted)
            Button(T("today.empty.pick"), action: openCloset).buttonStyle(.ink).padding(.top, 8)
            Button(T("add.photo")) { start(.addPiece) }.buttonStyle(.quietInk)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Nur für automatische Bildschirmfotos (`-shotOpen swap|week|trip|day`).
    private func openForShot() {
        switch UserDefaults.standard.string(forKey: "shotOpen") {
        case "week": sheet = .week
        case "trip": sheet = .trip
        case "day": sheet = .day
        case "swap":
            Task {
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                if let id = list.first?.pieces.first(where: { $0.category == .bottom })?.id { sheet = .swap(id) }
            }
        default: break
        }
    }
}

extension String {
    /// „donnerstag“ → „Donnerstag“ (viele Sprachen schreiben Wochentage klein).
    var capitalizedFirst: String { self.prefix(1).uppercased() + String(self.dropFirst()) }
}

// MARK: - Kombi auf dem Faden

/// Wo jedes Teil liegt und wie der Faden läuft (Anteile der Fläche).
enum StagePlan {
    struct Slot: Equatable {
        let frame: CGRect
        let label: CGRect
        let tilt: Double
        var trailing = false
    }

    static let maxPieces = 6

    /// Plätze von oben nach unten. `wide`: das erste Teil ist breit (Oberteil, Jacke), sonst schmal (Kleid).
    static func slots(_ count: Int) -> [Slot] {
        func slot(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ lx: Double, _ ly: Double, _ lw: Double,
                  tilt: Double = 0, trailing: Bool = false) -> Slot {
            Slot(frame: CGRect(x: x, y: y, width: w, height: h), label: CGRect(x: lx, y: ly, width: lw, height: 0.08),
                 tilt: tilt, trailing: trailing)
        }
        switch count {
        case ...1: return [slot(0.17, 0.03, 0.66, 0.76, 0.3, 0.8, 0.4)]
        case 2: return [slot(0.06, 0.01, 0.56, 0.5, 0.66, 0.1, 0.3, tilt: -4),
                        slot(0.5, 0.43, 0.42, 0.44, 0.1, 0.6, 0.36, tilt: 3, trailing: true)]
        case 3: return [slot(0.07, 0.01, 0.54, 0.4, 0.65, 0.06, 0.31, tilt: -4),
                        slot(0.54, 0.24, 0.38, 0.47, 0.17, 0.46, 0.33, tilt: 3, trailing: true),
                        slot(0.08, 0.62, 0.4, 0.25, 0.53, 0.76, 0.43, tilt: 0)]
        case 4: return [slot(0.05, 0, 0.42, 0.4, 0.07, 0.4, 0.38, tilt: -4),
                        slot(0.53, 0.02, 0.41, 0.3, 0.55, 0.32, 0.4, tilt: 3),
                        slot(0.55, 0.42, 0.34, 0.4, 0.53, 0.82, 0.4, tilt: 2),
                        slot(0.08, 0.55, 0.38, 0.22, 0.08, 0.77, 0.38, tilt: 0)]
        case 5: return [slot(0.05, 0, 0.4, 0.34, 0.06, 0.34, 0.38, tilt: -4),
                        slot(0.54, 0.01, 0.4, 0.26, 0.55, 0.27, 0.4, tilt: 3),
                        slot(0.58, 0.37, 0.32, 0.3, 0.54, 0.67, 0.4, tilt: 2),
                        slot(0.08, 0.45, 0.36, 0.17, 0.07, 0.62, 0.38, tilt: 0),
                        slot(0.12, 0.72, 0.26, 0.14, 0.42, 0.78, 0.36, tilt: -3)]
        default: return [slot(0.05, 0, 0.38, 0.3, 0.06, 0.3, 0.38, tilt: -4),
                         slot(0.55, 0.01, 0.38, 0.23, 0.55, 0.24, 0.4, tilt: 3),
                         slot(0.58, 0.34, 0.32, 0.26, 0.54, 0.6, 0.4, tilt: 2),
                         slot(0.08, 0.4, 0.36, 0.16, 0.07, 0.56, 0.38, tilt: 0),
                         slot(0.12, 0.67, 0.26, 0.14, 0.07, 0.81, 0.36, tilt: -3),
                         slot(0.6, 0.7, 0.26, 0.13, 0.54, 0.83, 0.38, tilt: 3)]
        }
    }

    /// Der Faden kommt links ins Bild, geht durch jedes Teil und endet unten, genau über der Haupttaste.
    static func thread(_ slots: [Slot]) -> [CGPoint] {
        guard let first = slots.first else { return [] }
        let middles = slots.map { CGPoint(x: $0.frame.midX, y: $0.frame.midY) }
        return [CGPoint(x: -0.02, y: min(first.frame.midY + 0.02, 0.3))] + middles + [CGPoint(x: 0.5, y: 1)]
    }
}

/// Eine Kombi: Teile ohne Kasten, verbunden durch den Faden, der in die Taste darunter läuft.
struct OutfitStage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let pieces: [Garment]
    /// Nur die sichtbare Seite näht.
    var active = true
    let onTap: (Garment) -> Void
    @State private var drawn: CGFloat = 1

    private struct Placed: Identifiable {
        let garment: Garment
        let slot: StagePlan.Slot
        var id: UUID { garment.uid }
    }

    private var placed: [Placed] {
        let shown = Array(BodyOrder.sorted(pieces) { $0.category }.prefix(StagePlan.maxPieces))
        return zip(shown, StagePlan.slots(shown.count)).map { Placed(garment: $0, slot: $1) }
    }

    var body: some View {
        let items = placed
        let ids = items.map(\.id)
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack(alignment: .topLeading) {
                ThreadLine(points: StagePlan.thread(items.map(\.slot)), drawn: drawn)
                ForEach(items) { item in
                    let slot = item.slot
                    label(item.garment, slot: slot)
                        .frame(width: slot.label.width * w, alignment: slot.trailing ? .trailing : .leading)
                        .offset(x: slot.label.minX * w, y: slot.label.minY * h)
                        .accessibilityHidden(true)
                    Button { onTap(item.garment) } label: {
                        GarmentPiece(garment: item.garment)
                            .rotationEffect(.degrees(slot.tilt))
                            .frame(width: slot.frame.width * w, height: slot.frame.height * h)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .offset(x: slot.frame.minX * w, y: slot.frame.minY * h)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.85).combined(with: .opacity))
                    .accessibilityLabel(item.garment.name)
                    .accessibilityHint(T("today.swap.hint"))
                }
            }
            .animation(reduceMotion ? nil : .snappy(duration: 0.35), value: ids)
        }
        .onChange(of: ids) { _, _ in sew() }
        .onChange(of: active) { _, now in if now { sew() } }
    }

    private func label(_ garment: Garment, slot: StagePlan.Slot) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(garment.name).lineLimit(2).minimumScaleFactor(0.85)
                .multilineTextAlignment(slot.trailing ? .trailing : .leading)
            if garment.needsCheck { Image(systemName: "questionmark.circle").foregroundStyle(Tone.warn) }
        }
        .font(Face.small).foregroundStyle(Tone.muted)
        .padding(.horizontal, 4).padding(.vertical, 2)
        .background(Tone.page)
    }

    /// Der Faden wird neu durch die Teile gezogen.
    private func sew() {
        guard !reduceMotion else { return }
        drawn = 0
        withAnimation(.easeInOut(duration: 0.55)) { drawn = 1 }
    }
}

/// Dieselbe Kombi als Liste, wenn sehr große Schrift keinen Platz neben den Teilen lässt.
struct OutfitList: View {
    let pieces: [Garment]
    let onTap: (Garment) -> Void

    var body: some View {
        VStack(spacing: 14) {
            ForEach(BodyOrder.sorted(pieces) { $0.category }, id: \.uid) { garment in
                Button { onTap(garment) } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        GarmentTile(garment: garment).frame(height: 190)
                        Text(garment.name).font(Face.body).foregroundStyle(Tone.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("today.swap.hint"))
            }
        }
    }
}

/// Wetter und Anlass für die Vorschläge.
struct DayChoiceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(DayChoice.occasionKey) private var occasionRaw = ""
    @AppStorage(DayChoice.weatherKey) private var weatherRaw = Weather.mild.rawValue

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SectionTitle(T("day.weather")).padding(.top, 28)
                FlowLayout(spacing: 8) {
                    ForEach(Weather.allCases) { item in
                        let on = item.rawValue == weatherRaw
                        Button { Haptics.tick(); weatherRaw = item.rawValue } label: { WordChoice(text: item.title, selected: on) }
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
                Button(T("day.done")) { dismiss() }.buttonStyle(.ink).padding(.top, 20)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24).padding(.bottom, 24)
        }
        .page()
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
    let onPick: (OutfitSuggestion) -> Void

    private func replacement(_ option: OutfitSuggestion) -> Garment? {
        guard let piece = option.pieces.first(where: { !current.contains($0.id) }) else { return nil }
        return garments.first { $0.uid == piece.id }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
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
            .page()
            .navigationTitle(garment?.name ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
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
                    Tone.soft.overlay { GarmentFigure(cut: .shirt, hex: "#C9CCD1").padding(24) }
                }
            }
            .frame(width: 108, height: 144)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            Text(look.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale))).font(Face.small).foregroundStyle(Tone.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(look.verdict)
    }
}
