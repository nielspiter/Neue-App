import SwiftUI
import SwiftData
import PhotoCore

/// Start: der Wochenteller. Er zeigt, was schon drauf ist und welcher Platz leer bleibt; darunter ein Vorschlag, die Ergänzungen
/// und die zwei Wege zum nächsten Eintrag.
struct WeekView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(DayClock.self) private var clock
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @Query(sort: \SupplementLog.date, order: .reverse) private var logs: [SupplementLog]
    @Query private var shopping: [ShoppingItem]

    let onScan: () -> Void
    let onOpenShopping: () -> Void

    @State private var selected: Nutrient?
    @State private var showQuick = false
    @State private var pageEnd: CGFloat = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Sichtbare Fläche über den Knöpfen: Danach richtet sich der Teller der neuen Gestaltung.
    @State private var page = CGSize.zero
    /// Gemessene Höhe von Überschrift und Zeilen: Der Teller nimmt, was dazwischen frei ist.
    @State private var headHeight: CGFloat = 0
    @State private var rowsHeight: CGFloat = 0

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung, nur in Testversionen.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    private var targets: NutrientTargets { targetsStore.current }
    /// Unterkante für ganze Zeilen: über dem Auslauf des Knopfs. Bei größter Schrift rollen die hohen Zeilen durch.
    private var line: WholeLine {
        let end: CGFloat? = isLarge || pageEnd == 0 ? nil : pageEnd - Self.fade
        return WholeLine(limit: end)
    }
    /// Kurzer Auslauf: Der grüne Haken der letzten Zeile darüber bleibt in voller Farbe.
    private static let fade: CGFloat = 16
    private var todayPlates: [Plate] { plates.on(clock.now) }

    var body: some View {
        let plate = WeekPlate(plates: plates, logs: logs, targets: targets, weekOf: clock.now)
        let isFirst: Bool = !isLarge && isNew(plate)
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { scroller in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            if isBold { boldTop(plate, isFirst: isFirst) } else if isLarge { largeTop(plate) } else if isFirst { firstTop(plate) } else { top(plate) }
                            more(plate.week, showsToday: !isFirst)
                        }
                        .padding(.horizontal, Gruen.margin)
                        .padding(.top, 4)
                        .padding(.bottom, Gruen.tail)
                    }
                    .task {
                        // Nur für Bildschirmfotos: weiter unten beginnen.
                        guard UserDefaults.standard.string(forKey: "scrollTo") == "nutrients" else { return }
                        try? await Task.sleep(for: .milliseconds(400))
                        scroller.scrollTo("nutrients", anchor: .top)
                    }
                }
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { pageEnd = $0 }
                // „Rückgängig“ macht die Seite kurz niedriger; der Teller behält dabei seine Größe.
                .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                    page = CGSize(width: size.width, height: max(page.height, size.height))
                }
                UndoBar()
                actions
            }
            .background(Gruen.page.ignoresSafeArea())
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selected) { nutrient in
                NutrientDetailSheet(nutrient: nutrient, coverage: plate.week.coverage(for: nutrient), plate: plate,
                                    story: plate.story(nutrient, plates: plates, logs: logs, targets: targets), onScan: onScan)
            }
            .sheet(isPresented: $showQuick) {
                QuickEntryView(prefill: UserDefaults.standard.bool(forKey: "shotQuick") ? T("quick.sentence.example") : "")
            }
            .onAppear {
                if UserDefaults.standard.bool(forKey: "shotQuick") { showQuick = true }
                if let shot = UserDefaults.standard.string(forKey: "shotDetail") { selected = Nutrient(rawValue: shot) }
            }
            // Auch nach Mitternacht und beim Zurückholen der App neu planen.
            .task(id: MealReminderKey(now: clock.now, count: todayPlates.count)) {
                await MealReminder.refresh(todayDates: todayPlates.map(\.date))
            }
        }
    }

    // MARK: Oben

    @ViewBuilder
    private func top(_ plate: WeekPlate) -> some View {
        Text(T("week.range", WeekLabel.range(from: plate.week.weekStart, wide: true)))
            .font(.subheadline)
            .foregroundStyle(Gruen.mute)
        PageTitle(title(plate.week)).padding(.top, 2)
        NamedPlate(plate: plate.view(radius: 132, plus: plus(plate.week), onTap: { select($0) }), words: plate.words)
            .padding(.top, 10)
        EstimateNote().padding(.top, 2)
        VStack(spacing: 0) {
            if let food = suggestion(plate.week) {
                suggestionRow(food)
                if !targets.supplements.isEmpty { Rule() }
            }
            supplementRows
        }
        .padding(.top, 14)
        notes(plate.week)
    }

    /// Allererster Start: Beispielteller, darunter gleich der Satz, wie es losgeht. Der Knopf dazu steht fest darunter.
    @ViewBuilder
    private func firstTop(_ plate: WeekPlate) -> some View {
        Text(T("week.range", WeekLabel.range(from: plate.week.weekStart, wide: true)))
            .font(.subheadline)
            .foregroundStyle(Gruen.mute)
        PageTitle(title(plate.week)).padding(.top, 2)
        ExamplePlate(radius: Self.exampleRadius(page), words: plate.words, onTap: { select($0) }).padding(.top, 14)
        Text(T("week.today.empty"))
            .foregroundStyle(Gruen.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
        supplementRows.padding(.top, 4)
        notes(plate.week, top: 8)
    }

    /// Überschrift, Satz und Ergänzung brauchen rund 252 Punkte; den Rest des ersten Bilds füllt der Teller.
    static func exampleRadius(_ page: CGSize) -> CGFloat {
        guard page.height > 0 else { return 124 }
        let byHeight: CGFloat = (page.height - 252) / 2
        let byWidth: CGFloat = (page.width - Gruen.margin * 2) / 2
        return max(min(byHeight, byWidth, 170), 110).rounded(.down)
    }

    /// Kleines iPhone: Überschrift eine Stufe kleiner, der Zeitraum steht unter der Ergänzung. So passt deren Zeile ganz ins erste Bild.
    private var isLowPage: Bool { page.height > 0 && page.height < 560 }

    /// Neue Gestaltung: großer Teller, die Namen mit ihrem Stand waagerecht daneben, darunter Vorschlag und Ergänzungen ganz über dem Knopf.
    @ViewBuilder
    private func boldTop(_ plate: WeekPlate, isFirst: Bool) -> some View {
        let isLow: Bool = isLowPage
        let range: String = T("week.range", WeekLabel.range(from: plate.week.weekStart, wide: true))
        let radius: CGFloat = boldRadius
        let slack: CGFloat = isLarge ? 0 : PlateLabels.slack(page: page, head: headHeight, rows: rowsHeight, radius: radius, isLow: isLow)
        VStack(alignment: .leading, spacing: 2) {
            if !isLow {
                Text(range)
                    .font(.subheadline)
                    .foregroundStyle(Gruen.mute)
            }
            boldTitle(title(plate.week, isShort: true), isLow: isLow)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { headHeight = $0 }
        SetPlate(plate: plate, plus: plus(plate.week), isNew: isNew(plate), radius: radius, half: boldHalf, note: isFirst ? nil : estimate(plate.week),
                 onTap: { select($0) })
            .padding(.top, isLow ? 6 : 10)
        VStack(alignment: .leading, spacing: 0) {
            if isFirst {
                Text(T("week.today.empty"))
                    .foregroundStyle(Gruen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 8)
            }
            boldRows(plate)
            careCards(plate.week)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { rowsHeight = $0 }
        .padding(.top, (isLow ? 4 : 6) + slack)
        basis(plate.week, range: isLow ? range : nil).padding(.top, 24)
        if isLarge {
            Button(T("quick.open")) { showQuick = true }
                .buttonStyle(PlateButtonStyle(soft: true))
                .padding(.top, 20)
        }
    }

    /// Auf breiten Geräten stehen die Namen am Teller statt am Seitenrand.
    private var boldHalf: CGFloat {
        page.width > 0 ? min(page.width / 2 - Gruen.margin, boldRadius + 60) : boldRadius + 20
    }

    private var boldRadius: CGFloat {
        if isLarge { return 94 }
        return PlateLabels.radius(page: page, head: headHeight, rows: rowsHeight, isLow: isLowPage, margin: Gruen.margin)
    }

    /// Passt der Satz in eine Zeile, steht er so groß wie möglich da, sonst eine Stufe kleiner in zwei Zeilen.
    @ViewBuilder
    private func boldTitle(_ text: String, isLow: Bool) -> some View {
        if isLarge {
            PageTitle(text)
        } else {
            let large: Font = isLow ? .title : .largeTitle
            let small: Font = isLow ? .title2 : .title
            ViewThatFits(in: .horizontal) {
                Text(text).font(large.weight(.semibold)).tracking(-0.8).lineLimit(1)
                Text(text).font(small.weight(.semibold)).tracking(-0.6).fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Gruen.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
        }
    }

    /// „Schätzung aus 4 Tagen, keine Diagnose.“ Ohne gezählten Tag nur der Hinweis.
    private func estimate(_ week: WeekStatus) -> String {
        switch week.loggedDays {
        case ...0: return T("week.estimate")
        case 1: return T("week.estimate.one")
        default: return T("week.estimate.days", week.loggedDays)
        }
    }

    @ViewBuilder
    private func boldRows(_ plate: WeekPlate) -> some View {
        if let food = suggestion(plate.week) {
            boldSuggestion(food, level: plate.fields[food.nutrient]?.level ?? 0)
            if !targets.supplements.isEmpty { Rule() }
        }
        ForEach(targets.supplements) { supplement in
            boldSupplement(supplement)
                .modifier(WholeLine(limit: line.limit, slack: 6))
            if supplement != targets.supplements.last { Rule() }
        }
    }

    private func boldSuggestion(_ food: GapFoods.Food, level: Int) -> some View {
        let onList: Bool = shopping.contains { !$0.done && $0.foodID == food.id }
        // Wie viel Jod im Salz steckt, steht im Blatt zu Jod bei den Quellen.
        let isSalt: Bool = food.id == "iodsalt" && level == 0
        return PictureRow(food: food.id, nutrient: food.nutrient, level: level, title: food.title,
                          detail: isSalt ? T("food.iodsalt.week") : food.detail, isLow: isLowPage) {
            Button(T(onList ? "week.openList" : "week.addToList")) {
                if onList { onOpenShopping() } else { add(food) }
            }
            .buttonStyle(PillButtonStyle())
        }
        .modifier(WholeLine(limit: line.limit, slack: 6))
    }

    @ViewBuilder
    private func boldSupplement(_ supplement: Supplement) -> some View {
        let state = SupplementRowState.of(supplement, taken: taken(supplement).compactMap(\.taken), targets: targets, now: clock.now)
        let isWeekly: Bool = SupplementCover.isWeekly(supplement, targets: targets)
        let food: String = supplement == .iodine ? "iodtablet" : "b12tablet"
        if state.offersNew {
            // Die Dosis von neulich gilt noch: Eine neue kommt dazu, die alte bleibt stehen.
            PictureRow(food: food, nutrient: supplement.covers, level: 2, title: T("supp.weekly.title"), detail: lasts(state),
                       isLow: isLowPage, isDone: true) {
                Button(T("supp.weekly.again")) { toggle(supplement) }.buttonStyle(PillButtonStyle())
            }
        } else {
            Button { toggle(supplement) } label: {
                PictureRow(food: food, nutrient: supplement.covers, level: state.isOn ? 2 : 0,
                           title: T(isWeekly ? "supp.taken.weekly" : "supp.taken.\(supplement.rawValue)"), detail: lasts(state), isLow: isLowPage) {
                    CheckDot(on: state.isOn)
                }
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(state.isOn ? .isSelected : [])
        }
    }

    /// Noch nie etwas eingetragen: bisher ein Beispielteller, in der neuen Gestaltung ein leerer Teller mit Umrissen.
    private func isNew(_ plate: WeekPlate) -> Bool { plates.isEmpty && plate.isBlank }

    private func largePlate(_ plate: WeekPlate) -> PlateView {
        if isNew(plate) { return SamplePlate.pale(radius: 94, words: plate.words, onTap: { select($0) }) }
        return plate.view(radius: 94, plus: plus(plate.week), onTap: { select($0) })
    }

    /// Größte Schrift: kurzer Satz, Teller, Vorschlag, dann alle sechs Nährstoffe als Liste.
    @ViewBuilder
    private func largeTop(_ plate: WeekPlate) -> some View {
        PageTitle(title(plate.week))
        largePlate(plate)
            .frame(maxWidth: .infinity)
            .padding(.top, 18)
            .padding(.bottom, 16)
        if let food = suggestion(plate.week) { suggestionRow(food) }
        supplementRows
        PageTitle(T("week.nutrients")).padding(.top, 24).id("nutrients")
        NutrientList(levels: plate.levels, words: plate.words, order: plate.order, onTap: { select($0) })
        notes(plate.week)
        Button(T("quick.open")) { showQuick = true }
            .buttonStyle(PlateButtonStyle(soft: true))
            .padding(.top, 20)
    }

    private func select(_ nutrient: Nutrient) {
        Haptics.tap()
        selected = nutrient
    }

    private func title(_ week: WeekStatus, isShort: Bool = false) -> String {
        guard week.plateCount > 0 else { return T("week.title.empty") }
        guard let gap = week.gaps.first else {
            // Kein leeres Feld, aber Jod ist wegen Algen unklar: Dann sind nicht alle sechs belegt.
            return week.greenCount == 6 ? T("week.title.full") : T("journey.title.many", week.greenCount)
        }
        // Sind mehrere Felder leer, nennt die Überschrift ihre Zahl und nicht nur den leersten Nährstoff.
        let open = week.openCount
        if open > 1 { return PlateStory.openPlaces(open, first: gap.nutrient, short: isLarge) }
        return T(isLarge || isShort ? "room.for" : "week.title.gap", gap.nutrient.inSentence)
    }

    private func plus(_ week: WeekStatus) -> Set<Nutrient> {
        guard week.plateCount > 0, let gap = week.gaps.first else { return [] }
        return [gap.nutrient]
    }

    /// Einfachster Weg, den größten leeren Platz zu füllen. Was im Haus ist, wird nicht vorgeschlagen.
    private func suggestion(_ week: WeekStatus) -> GapFoods.Food? {
        guard week.plateCount > 0, let gap = week.gaps.first else { return nil }
        return GapFoods.foods(for: gap.nutrient).first { !targets.ownedFoods.contains($0.id) }
    }

    private func suggestionRow(_ food: GapFoods.Food) -> some View {
        let onList = shopping.contains { !$0.done && $0.foodID == food.id }
        return FlexRow(minHeight: 58) {
            RowText(title: food.title, detail: isLarge ? "" : food.detail)
        } trailing: {
            Button(T(onList ? "week.openList" : "week.addToList")) {
                if onList { onOpenShopping() } else { add(food) }
            }
            .buttonStyle(PillButtonStyle())
        }
    }

    private func add(_ food: GapFoods.Food) {
        context.insert(ShoppingItem(title: food.title, detail: food.detail, nutrient: food.nutrient, source: "gap", foodID: food.id))
        if context.keep() { Haptics.success() }
    }

    // MARK: Ergänzungen

    private var supplementRows: some View {
        ForEach(targets.supplements) { supplement in
            let state = SupplementRowState.of(supplement, taken: taken(supplement).compactMap(\.taken), targets: targets, now: clock.now)
            let text = RowText(title: T(SupplementCover.isWeekly(supplement, targets: targets) ? "supp.taken.weekly" : "supp.taken.\(supplement.rawValue)"),
                               detail: lasts(state))
            Group {
                if state.offersNew {
                    // Die Dosis von neulich gilt noch: Eine neue kommt dazu, die alte bleibt stehen.
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 12) {
                            text
                            Spacer(minLength: 8)
                            CheckDot(on: true)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isSelected)
                        Button(T("supp.weekly.again")) { toggle(supplement) }.buttonStyle(PillButtonStyle())
                    }
                    .padding(.vertical, 6)
                } else {
                    Button { toggle(supplement) } label: {
                        HStack(spacing: 12) {
                            text
                            Spacer(minLength: 8)
                            CheckDot(on: state.isOn)
                        }
                        .padding(.vertical, 6)
                        .frame(minHeight: 52)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(state.isOn ? .isSelected : [])
                }
            }
            // Passt die Zeile nicht ganz über den Knopf, beginnt sie erst beim Rollen. Unter dem Text sind 6 Punkte Luft.
            .modifier(WholeLine(limit: line.limit, slack: 6))
            if supplement != targets.supplements.last { Rule() }
        }
    }

    private func taken(_ supplement: Supplement) -> [SupplementLog] { logs.filter { $0.supplement == supplement } }

    /// Bei der Wochendosis: bis zu welchem Tag sie noch gilt.
    private func lasts(_ state: SupplementRowState) -> String {
        guard let dose = state.weeklyDose else { return "" }
        return T("supp.weekly.until", SupplementCover.dayText(SupplementCover.lastDay(of: dose)))
    }

    private func toggle(_ supplement: Supplement) {
        let known = taken(supplement)
        var isNew = false
        switch SupplementRowState.of(supplement, taken: known.compactMap(\.taken), targets: targets, now: clock.now).tap {
        case .add:
            context.insert(SupplementLog(date: AppClock.now, supplement: supplement, targets: targets))
            isNew = true
        case .remove(let places):
            places.forEach { context.delete(known[$0]) }
        }
        guard context.keep() else { return }
        if isNew { Haptics.success() }
        Achievements.evaluate(context: context, badges: badges, targets: targets)
    }

    // MARK: Hinweise

    @ViewBuilder
    private func notes(_ week: WeekStatus, top: CGFloat = 24) -> some View {
        careCards(week)
        basis(week).padding(.top, top)
    }

    /// Vorsicht bei Jod, Eisen und in der Schwangerschaft.
    @ViewBuilder
    private func careCards(_ week: WeekStatus) -> some View {
        let care = CareNotes.week(week, targets: targets)
        if !care.isEmpty {
            VStack(spacing: 8) { ForEach(care, id: \.self) { NoteCard($0) } }.padding(.top, 20)
        }
    }

    /// Worauf der Teller beruht. `range`: auf dem kleinen iPhone der Zeitraum, der oben keinen Platz hat.
    private func basis(_ week: WeekStatus, range: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if let range { SmallPrint(range) }
            if week.loggedDays > 0 { SmallPrint(week.loggedDays == 1 ? T("week.basis.one") : T("week.basis", week.loggedDays)) }
            if week.todayPending { SmallPrint(T("week.pending")) }
            if week.uncertainCount > 0 { SmallPrint(T("week.uncertain", week.uncertainCount, week.plateCount)) }
        }
        .modifier(line)
    }

    // MARK: Weiter unten

    private func more(_ week: WeekStatus, showsToday: Bool) -> some View {
        let plants = PlantVariety.count(names: plates.filter { week.weekStart <= $0.date }.map(\.plantNames))
        return VStack(alignment: .leading, spacing: 0) {
            // Beim allerersten Start steht der Satz schon gleich unter dem Beispielteller.
            if showsToday {
                VStack(alignment: .leading, spacing: 6) {
                    PartTitle(T("week.today"))
                    if todayPlates.isEmpty { SmallPrint(T("week.today.empty")) }
                }
                // Ohne Mahlzeit bleibt „Heute“ immer zu sehen: Der Satz sagt, was als Nächstes zu tun ist.
                .modifier(todayPlates.isEmpty ? WholeLine(limit: nil) : line)
                .padding(.top, 24)
            }
            ForEach(todayPlates) { plate in
                NavigationLink { PlateDetailView(plate: plate) } label: { PlateRow(plate: plate, day: WeekPlate.day(plate.date, without: plate.id, plates: todayPlates, logs: logs, targets: targets)) }
                    .buttonStyle(.plain)
                    .modifier(line)
                    .contextMenu {
                        Button(role: .destructive) {
                            context.remove(plate)
                        } label: {
                            Label(T("common.delete"), systemImage: "trash")
                        }
                    }
                if plate.id != todayPlates.last?.id { Rule() }
            }
            VStack(alignment: .leading, spacing: 6) {
                if plants > 0 { SmallPrint(T("week.plants", plants, PlantVariety.weeklyGoal)).modifier(line) }
                if !core.purchases.hasAccess {
                    let left = core.gate.freeScansLeft
                    SmallPrint(left == 1 ? T("week.free.one") : T("week.free", left)).modifier(line)
                }
                SmallPrint(T("week.privacy")).modifier(line)
                SmallPrint(T("disclaimer")).modifier(line)
            }
            .padding(.top, 20)
        }
    }

    private var actions: some View {
        BottomBar(fade: Self.fade) {
            HStack(spacing: 10) {
                Button(action: onScan) {
                    Label(T("week.photo"), systemImage: "camera")
                        .labelStyle(CameraLabel(showsIcon: !isLarge))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .buttonStyle(PlateButtonStyle())
                if !isLarge {
                    Button(T("quick.title")) { showQuick = true }
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .buttonStyle(PlateButtonStyle(soft: true))
                        // Feste Breite: Sonst nimmt der breite Knopf allen Platz und dieser wird zur leeren Säule.
                        .frame(width: 134)
                }
            }
        }
    }
}

/// Wann die Abend-Erinnerung neu geplant wird.
private struct MealReminderKey: Equatable {
    var now: Date
    var count: Int
}

/// Kamera-Zeichen neben dem Wort; bei sehr großer Schrift nur das Wort.
private struct CameraLabel: LabelStyle {
    let showsIcon: Bool

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) {
            if showsIcon { configuration.icon }
            configuration.title
        }
    }
}

/// Das Blatt beginnt gleich unter der Überschrift der Woche und deckt den Teller ganz ab. Sonst ragte oben nur der Verschluss
/// eines Zutatenbilds hervor.
private struct UnderTitle: CustomPresentationDetent {
    static func height(in context: Context) -> CGFloat? {
        max(context.maxDetentValue - 100, context.maxDetentValue * 0.72)
    }
}

/// Eine Zeile, die unten nicht ganz ins Blatt passt, bleibt unsichtbar, bis sie ganz da ist: Über dem Knopf stehen keine halben Wörter.
private struct WholeRow: ViewModifier {
    static let space = "gruen.sheet"
    let limit: CGFloat?

    func body(content: Content) -> some View {
        let limit = self.limit
        content.visualEffect { view, area in
            let bottom = area.frame(in: .named(WholeRow.space)).maxY
            let over = bottom - (limit ?? .infinity)
            // Nie ganz null: VoiceOver erreicht die Zeile weiterhin.
            return view.opacity(over > 1 ? 0.02 : 1)
        }
    }
}

/// Erklärung eines Nährstoffs: Stand, was das Feld füllt, warum wichtig, gute Quellen (mit einem Tipp auf die Liste).
struct NutrientDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(DayClock.self) private var clock
    @Environment(BadgeStore.self) private var badges
    @Query private var shopping: [ShoppingItem]
    @Query private var logs: [SupplementLog]
    @State private var pageHeight: CGFloat = 0
    @State private var saveFailed = false
    let nutrient: Nutrient
    let coverage: Coverage?
    let plate: WeekPlate
    let story: FieldStory?
    let onScan: () -> Void

    private var light: Light { coverage?.light ?? .empty }

    var body: some View {
        VStack(spacing: 0) {
            page
            BottomBar(fade: 0) {
                Button {
                    dismiss()
                    onScan()
                } label: {
                    Text(T("next.scan"))
                }
                .buttonStyle(PlateButtonStyle())
            }
        }
        .background(Gruen.page.ignoresSafeArea())
        .presentationDetents([.custom(UnderTitle.self), .large])
        .presentationBackground(Gruen.page)
        .saveAlert($saveFailed)
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    PageTitle(nutrient.title)
                    Button { dismiss() } label: { RoundSymbol(systemImage: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                }
                HStack(spacing: 14) {
                    plate.view(radius: 27, gap: 1.5, outlined: [nutrient]).accessibilityHidden(true)
                    RowText(title: T("detail.state", light.label), detail: nutrient.photoEstimable ? average : "")
                }
                .padding(.top, 10)
                // Nur wo schon etwas liegt. Bei einem leeren Feld stehen sofort die Quellen mit dem Listenknopf.
                if let story, light.fill > 0 {
                    Text(T("field.fills")).font(.subheadline.weight(.semibold)).foregroundStyle(Gruen.ink).padding(.top, 18)
                    FieldStoryRow(nutrient: nutrient, story: story).padding(.top, 6)
                }
                Text(explanation).foregroundStyle(Gruen.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                ForEach(care, id: \.self) { NoteCard($0).padding(.top, 14) }
                catchUp
                PartTitle(T("detail.sources")).padding(.top, 26)
                ForEach(GapFoods.foods(for: nutrient)) { food in
                    let onList = shopping.contains { !$0.done && $0.foodID == food.id }
                    VStack(spacing: 0) {
                        sourceRow(food, onList: onList)
                        Rule()
                    }
                    .modifier(WholeRow(limit: rowLimit))
                }
                if nutrient == .b12 || nutrient == .iodine || nutrient == .iron {
                    SmallPrint(T("detail.blood")).padding(.top, 14).modifier(WholeRow(limit: rowLimit))
                }
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 20)
            .padding(.bottom, Gruen.tail)
        }
        .coordinateSpace(.named(WholeRow.space))
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { pageHeight = $0 }
    }

    /// Vorsicht zu diesem Nährstoff. Bei Jod steht der Satz zu Algen immer da, bevor jemand sie sich vornimmt.
    private var care: [String] {
        switch nutrient {
        case .iodine: return [T("care.seaweed")] + (plate.week.highIodine && !plate.week.hasSeaweed ? [T("care.iodine")] : [])
        case .iron: return plate.week.highIron ? [T("care.iron")] : []
        case .omega3: return targetsStore.current.stage != nil ? [T("care.dha")] : []
        default: return []
        }
    }

    // MARK: Haken nachtragen

    /// Die Ergänzung zu diesem Nährstoff, wenn der Nutzer sie nimmt.
    private var supplement: Supplement? { targetsStore.current.supplements.first { $0.covers == nutrient } }

    /// Gestern vergessen abzuhaken? Die sechs Tage davor lassen sich hier nachtragen.
    @ViewBuilder
    private var catchUp: some View {
        if let supplement {
            PartTitle(T(CatchUp.titleKey(supplement, targets: targetsStore.current))).padding(.top, 26)
            ForEach(CatchUp.days(before: clock.now), id: \.self) { day in
                let done = logs.contains { $0.supplement == supplement && TextLanguage.calendar.isDate($0.date, inSameDayAs: day) }
                Button { toggle(supplement, on: day) } label: {
                    HStack(spacing: 12) {
                        RowText(title: day.formatted(Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide).gregorian), detail: "")
                        Spacer(minLength: 8)
                        CheckDot(on: done)
                    }
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(done ? .isSelected : [])
                Rule()
            }
        }
    }

    private func toggle(_ supplement: Supplement, on day: Date) {
        let existing = logs.filter { $0.supplement == supplement && TextLanguage.calendar.isDate($0.date, inSameDayAs: day) }
        if existing.isEmpty {
            context.insert(SupplementLog(date: CatchUp.noon(of: day), supplement: supplement, targets: targetsStore.current))
        } else {
            existing.forEach { context.delete($0) }
        }
        guard context.keep(tells: false) else { saveFailed = true; return }
        if existing.isEmpty { Haptics.success() }
        Achievements.evaluate(context: context, badges: badges, targets: targetsStore.current)
    }

    /// Bei größter Schrift ist eine Zeile fast so hoch wie das Blatt, dort rollt sie wie gewohnt durch.
    private var rowLimit: CGFloat? { typeSize.isAccessibilitySize || pageHeight == 0 ? nil : pageHeight }

    /// Wie in der Einkaufsliste: Ein Tipp auf die Zeile setzt sie auf die Liste, der Haken zeigt, dass sie dort steht.
    private func sourceRow(_ food: GapFoods.Food, onList: Bool) -> some View {
        Button { if !onList { add(food) } } label: {
            FlexRow(minHeight: 58) {
                RowText(title: food.title, detail: food.shortDetail)
            } trailing: {
                HStack(spacing: 12) {
                    FoodThumb(id: food.id)
                    Image(systemName: onList ? "checkmark" : "plus")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(onList ? Gruen.mute : Gruen.ink)
                        .frame(width: 28)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(food.title + ", " + food.detail)
        .accessibilityValue(onList ? T("result.swap.added") : "")
        .accessibilityHint(onList ? "" : T("week.addToList"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { if !onList { add(food) } }
    }

    /// Wo ein Foto keine Zahl hergibt, steht der Hinweis dazu im selben Absatz wie die Erklärung.
    private var explanation: String {
        nutrient.photoEstimable ? nutrient.why : nutrient.why + " " + T("detail.avg.words")
    }

    private var average: String {
        return T("detail.avg", nutrient.span(coverage?.averagePerDay ?? 0), nutrient.format(targetsStore.current.daily[nutrient]))
    }

    private func add(_ food: GapFoods.Food) {
        context.insert(ShoppingItem(title: food.title, detail: food.detail, nutrient: food.nutrient, source: "gap", foodID: food.id))
        guard context.keep(tells: false) else { saveFailed = true; return }
        Haptics.success()
    }
}
