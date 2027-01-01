import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Reiter „Ich“: in einem Satz, was insgesamt bewegt wurde, groß die drei Bestwerte auf ihrer Stange und der Weg zu allen Übungen,
/// darunter die Woche (Ziel und bewegtes Gewicht), drei Bilder für Kalender, Körpermaße und Technik und die Einstellungen. Premium steht als letzte Zeile.
struct MeScreen: View {
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(TechniqueLauncher.self) private var launcher
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @Query(sort: \BodyMeasure.date, order: .reverse) private var measures: [BodyMeasure]
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]
    @AppStorage(WeeklyGoal.storageKey) private var storedGoal = 3
    /// Gewichts-Einheit; die Daten bleiben in kg gespeichert. Hier beobachtet, damit ein Wechsel sofort alles neu zeichnet.
    @AppStorage(WeightUnit.storageKey) private var unitRaw = WeightUnit.defaultUnit.rawValue

    enum Sheet: String, Identifiable {
        case faults, techniqueProgress, settings
        var id: String { rawValue }
    }
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var sheet: Sheet?
    @State private var pendingCheck: Exercise??

    private var goal: Int { WeeklyGoal.value(plan: planStore.plan, stored: storedGoal) }

    var body: some View {
        NavigationStack {
            Group {
                if let stack = boldStack {
                    boldPage(stack)
                } else {
                    classicPage
                }
            }
            .tabPage()
            .navigationDestination(for: LiftRoute.self) { LiftDetailView(liftID: $0.id) }
            .sheet(item: $sheet, onDismiss: {
                if let pending = pendingCheck {
                    pendingCheck = nil
                    launcher.check(pending)
                }
            }) { which in
                switch which {
                case .faults:
                    FaultsView(onCheck: closeAndCheck)
                case .techniqueProgress:
                    ProgressScreen(onCheck: closeAndCheck)
                case .settings:
                    ProfileScreen()
                }
            }
        }
    }

    private var classicPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TabHead(T("tab.me"))
                if let total = Self.total(workouts, unit: WeightUnit(rawValue: unitRaw) ?? .current) {
                    Text(total)
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                }
                bests.padding(.top, 20)
                lifts.padding(.top, 10)
                results.padding(.top, 28)
                Hairline()
                options
                Text(Features.aiPhotoCheck ? T("me.footer") : T("me.footer.video"))
                    .font(Brand.font(.footnote))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }

    private func closeAndCheck(_ exercise: Exercise?) {
        pendingCheck = .some(exercise)
        sheet = nil
    }

    private func setGoal(_ value: Int) {
        storedGoal = value
        if planStore.plan != nil {
            planStore.plan?.sessionsPerWeek = value
        }
    }

    // MARK: Neue Gestaltung

    /// Ohne bewegtes Gewicht gibt es keinen Stapel; dann bleibt die bisherige Seite.
    private var boldStack: BoldStack? {
        guard LookVariant.shown(lookRaw) == .bold else { return nil }
        return BoldStack.of((WeightUnit(rawValue: unitRaw) ?? .current).moved(workouts))
    }

    private func boldPage(_ stack: BoldStack) -> some View {
        let unit = WeightUnit(rawValue: unitRaw) ?? .current
        let isLarge = typeSize.isAccessibilitySize
        return GeometryReader { geo in
            let look = BoldMeLook.of(width: geo.size.width, height: geo.size.height + geo.safeAreaInsets.top, isLargeType: isLarge)
            let room = geo.size.width - 48
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabHead(T("tab.me"))
                    boldTotal(unit, look: look, room: room)
                    BoldStackPicture(stack: stack, radius: look.radius, unit: unit)
                        .padding(.horizontal, -24)
                        .padding(.top, 4)
                        // Der Schein liegt hinter der Zahl darüber.
                        .zIndex(-1)
                    boldBests(look: look, room: room)
                        .padding(.top, look.isSmall ? 16 : 22)
                    boldRows
                        .padding(.top, look.isSmall ? 6 : 12)
                    Text(Features.aiPhotoCheck ? T("me.footer") : T("me.footer.video"))
                        .font(Brand.font(.footnote))
                        .foregroundStyle(Brand.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 20)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }

    private func boldTotal(_ unit: WeightUnit, look: BoldMeLook, room: CGFloat) -> some View {
        let value = unit.moved(workouts).whole
        let size = BoldNumber.fit(value, unit: unit.symbol, room: room, largest: look.number, unitShare: 0.395)
        return VStack(alignment: .leading, spacing: 0) {
            BoldNumber(value: value, unit: unit.symbol, size: size, unitShare: 0.395)
                .padding(.vertical, -size * 0.06)
            Text(workouts.count == 1 ? T("me.moved.one") : T("me.moved", workouts.count))
                .font(Brand.sized(look.isSmall ? 16 : 18))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.total(workouts, unit: unit) ?? "")
    }

    @ViewBuilder
    private func boldBests(look: BoldMeLook, room: CGFloat) -> some View {
        let shown = top
        if !shown.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(T("me.bests"))
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(shown) { BoldBest(item: $0, custom: custom, size: 52) }
                    }
                } else {
                    let size = BoldBest.size(shown, room: (room - 24) / 3, largest: look.best)
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(shown) { BoldBest(item: $0, custom: custom, size: size) }
                    }
                }
            }
        }
    }

    /// Jede Zeile mit ihrem Wert und einer kleinen Vorschau wie auf der bisherigen Seite; der Stapel darüber bleibt das große Bild.
    private var boldRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            Menu { goalChoices } label: {
                goalRow(note: goalText)
            }
            Hairline()
            NavigationLink { StatsScreen() } label: {
                BoldRow(title: T("me.stats"), note: weekText) { MiniWeeks(values: weekValues) }
            }
            Hairline()
            NavigationLink { CalendarScreen() } label: {
                BoldRow(title: T("me.calendar"), note: monthText) { MonthDots(trained: Set(workouts.map(\.start)), month: today) }
            }
            Hairline()
            Menu { techniqueChoices } label: {
                BoldRow(title: T("me.technique"), note: hintsText) { BodyFigureView(figure: .standard(.squat), showsFloor: false) }
            }
            Hairline()
            NavigationLink { MeasuresScreen() } label: {
                BoldRow(title: T("me.measures.short"), note: weightText) {
                    Image("figur-stand").resizable().interpolation(.high).scaledToFit()
                }
            }
            Hairline()
            lifts
            Hairline()
            options
        }
        .buttonStyle(.plain)
    }

    /// Bewegtes Gewicht der letzten vier Wochen, diese zuletzt, wie in der Vorschau der bisherigen Seite.
    private var weekValues: [Double] {
        let unit = WeightUnit(rawValue: unitRaw) ?? .current
        return LogMath.weeklyMetric(workouts, metric: .volume, custom: custom, weeks: 4, now: today, unit: unit).map(\.value)
    }

    /// „5.120 kg diese Woche bewegt“.
    private var weekText: String {
        let metric = LogMath.WeeklyMetric.volume
        return metric.text(weekValues.last ?? 0) + " " + metric.thisWeek
    }

    private var goalText: String {
        Self.goalText(left: goal - WeeklyGoal.doneThisWeek(workouts, now: today))
    }

    /// „Noch 2 Trainings“ bis zum Wochenziel, danach „Geschafft“.
    static func goalText(left: Int) -> String {
        if left <= 0 { return T("me.goal.short.done") }
        return left == 1 ? T("me.goal.short.one") : T("me.goal.short", left)
    }

    // MARK: Insgesamt und Bestwerte

    /// „25.658 kg in 7 Trainings bewegt“; ohne Gewicht nur die Zahl der Trainings, ohne Training nichts.
    static func total(_ workouts: [Workout], unit: WeightUnit) -> String? {
        guard !workouts.isEmpty else { return nil }
        let moved = unit.moved(workouts)
        if workouts.count == 1 {
            return moved > 0 ? T("me.total.kg.one", unit.movedText(moved)) : T("me.count.one")
        }
        return moved > 0 ? T("me.total.kg", unit.movedText(moved), workouts.count) : T("me.count", workouts.count)
    }

    /// Drei Bestgewichte, Übungen mit der Langhantel zuerst.
    private var top: [LiftLoad.Lifted] {
        let all = LiftLoad.bests(workouts)
        func isBarbell(_ item: LiftLoad.Lifted) -> Bool { LiftLibrary.lift(item.liftID, custom: custom).equipment == .barbell }
        return Array((all.filter(isBarbell) + all.filter { !isBarbell($0) }).prefix(3))
    }

    @ViewBuilder
    private var bests: some View {
        let shown = top
        if shown.isEmpty {
            EmptyBar()
                .frame(height: 90)
                .padding(.horizontal, -20)
        } else {
            VStack(alignment: .leading, spacing: 14) {
                // Sagt, was die drei Zahlen sind.
                SectionTitle(T("me.bests"))
                if typeSize.isAccessibilitySize {
                    // Der Name gehört sichtbar zu seiner Zahl darüber: innen eng, zwischen den Übungen weit.
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(shown) { LiftTile(item: $0, custom: custom, size: 44, alignment: .leading) }
                    }
                } else {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(shown) { LiftTile(item: $0, custom: custom, size: 44) }
                    }
                }
            }
        }
    }

    // MARK: Zeilen

    /// Gehört zu den Bestwerten darüber: dieselben Übungen, nur alle.
    private var lifts: some View {
        let used = Set(workouts.flatMap { $0.entries.map(\.liftID) }).count
        let isLarge = typeSize.isAccessibilitySize
        return NavigationLink { LiftsListScreen() } label: {
            // Sehr große Schrift: ohne die Zahl, damit die Zeile samt Pfeil ganz über der Menüleiste steht.
            RegisterRow(title: T("me.lifts.all"), value: used > 0 && !isLarge ? T("me.lifts.used", used) : "")
        }
        .buttonStyle(.plain)
        // Etwas Abstand, sonst liest sich die Zeile wie eine weitere Übung.
        .padding(.top, isLarge ? 6 : 0)
    }

    private var hintsText: String {
        let open = ProgressMath.openFaults(checks).count
        return open == 0 ? "" : open == 1 ? T("me.tech.open.one") : T("me.tech.open", open)
    }

    private var weightText: String {
        measures.first(where: { $0.measureKind == .weight }).map { WeightUnit.current.format($0.weightKg) } ?? ""
    }

    private var monthText: String { today.formatted(.appDateTime.month(.wide).locale(AppLanguage.locale)).firstUppercased }

    private var goalChoices: some View {
        Picker(T("me.goal.change"), selection: Binding(get: { goal }, set: { setGoal($0) })) {
            ForEach(1...7, id: \.self) { value in
                Text(T("me.goal.option", value)).tag(value)
            }
        }
    }

    private var results: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("me.group.progress"))
            Menu {
                goalChoices
            } label: {
                goalRow()
            }
            Hairline()
            NavigationLink { StatsScreen() } label: {
                if workouts.isEmpty {
                    RegisterRow(title: T("me.stats"))
                } else {
                    StatsPreview(workouts: workouts, custom: custom, unit: WeightUnit(rawValue: unitRaw) ?? .current)
                }
            }
            Hairline()
            if typeSize.isAccessibilitySize {
                NavigationLink { CalendarScreen() } label: { RegisterRow(title: T("me.calendar"), value: monthText) }
                Hairline()
                NavigationLink { MeasuresScreen() } label: { RegisterRow(title: T("me.measures.short"), value: weightText) }
                Hairline()
                Menu { techniqueChoices } label: { RegisterRow(title: T("me.technique"), value: hintsText) }
            } else {
                // Drei Bilder nebeneinander wie die Bestwerte oben, groß genug zum Erkennen: die Trainingstage des Monats, der Körper, die Haltung.
                HStack(alignment: .top, spacing: 12) {
                    NavigationLink { CalendarScreen() } label: {
                        PictureTile(title: T("me.calendar"), value: monthText) { MonthDots(trained: Set(workouts.map(\.start)), month: today) }
                    }
                    NavigationLink { MeasuresScreen() } label: {
                        PictureTile(title: T("me.measures.short"), value: weightText) {
                            Image("figur-stand").resizable().interpolation(.high).scaledToFit()
                        }
                    }
                    Menu { techniqueChoices } label: {
                        PictureTile(title: T("me.technique"), value: hintsText) { BodyFigureView(figure: .standard(.squat), showsFloor: false) }
                    }
                }
                .padding(.top, 14)
                .padding(.bottom, 16)
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var techniqueChoices: some View {
        Button(T("me.faults")) { sheet = .faults }
        Button(T("me.techprogress")) { sheet = .techniqueProgress }
    }

    private var options: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { sheet = .settings } label: { RegisterRow(title: T("me.settings")) }
            if !core.purchases.hasAccess {
                Hairline()
                premium
            }
        }
        .buttonStyle(.plain)
    }

    /// Das Wochenziel als Kreise wie im Verlauf: so viele, wie geplant sind, ein Haken je Training dieser Woche. `note`: was noch fehlt.
    private func goalRow(note: String? = nil) -> some View {
        let done = WeeklyGoal.doneThisWeek(workouts, now: today)
        return HStack(spacing: 12) {
            AdaptiveStack(spacing: 6) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("me.goal"))
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.ink)
                    if let note {
                        Text(note)
                            .font(Brand.font(.subheadline))
                            .foregroundStyle(Brand.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                HStack(spacing: 5) {
                    ForEach(0..<goal, id: \.self) { index in
                        ZStack {
                            Circle().fill(index < done ? Brand.ink : Brand.surface2)
                            if index < done {
                                Image(systemName: "checkmark").font(.system(size: 10, weight: .bold)).foregroundStyle(Brand.onInk)
                            }
                        }
                        .frame(width: 22, height: 22)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            RowArrow()
        }
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("me.goal.a11y", done, goal))
    }

    private var premium: some View {
        Button { core.isPaywallPresented = true } label: { RegisterRow(title: T("me.premium"), strong: true) }
            .buttonStyle(.plain)
            .accessibilityHint(T("me.plus"))
    }
}

/// Zeile der neuen Gestaltung: Name, darunter der Wert, rechts eine kleine Vorschau. In größter Schrift ohne sie.
struct BoldRow<Preview: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let note: String
    @ViewBuilder let preview: () -> Preview

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.ink)
                if !note.isEmpty {
                    Text(note)
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.muted)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize {
                preview()
                    .frame(width: 60, height: 44)
                    .accessibilityHidden(true)
            }
            RowArrow()
        }
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityElement(children: .combine)
    }
}

/// Die letzten vier Wochen als kleine Stapel, frühere blass; orange nur, was diese Woche mehr ist als letzte.
struct MiniWeeks: View {
    let values: [Double]

    var body: some View {
        let top = max(values.max() ?? 0, 1)
        let step = WeekStack.step(top)
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                let isNow = index == values.count - 1
                WeekStack(value: value, before: isNow && index > 0 ? values[index - 1] : 0, step: step, top: top, tallest: 38, width: 12)
                    .opacity(isNow ? 1 : 0.4)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

/// Statistik als Vorschau: was diese Woche bewegt wurde und die letzten vier Wochen als Balken, wie auf der eigenen Seite.
struct StatsPreview: View {
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    let workouts: [Workout]
    let custom: [CustomLift]
    /// Von außen, damit ein Wechsel der Einheit die Vorschau neu zeichnet.
    let unit: WeightUnit

    private static let tallest: CGFloat = 60

    var body: some View {
        let metric = LogMath.WeeklyMetric.volume
        let values = LogMath.weeklyMetric(workouts, metric: metric, custom: custom, weeks: 4, now: today, unit: unit).map(\.value)
        let number = metric.number(values.last ?? 0)
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("me.stats"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
                NumberUnit(value: number.value, unit: number.unit, size: 36, cap: 60)
                Text(metric.thisWeek)
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize { bars(values) }
            RowArrow()
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("me.stats"))
        .accessibilityValue(metric.text(values.last ?? 0) + " " + metric.thisWeek)
    }

    /// Dieselben Stapel wie in der Statistik, frühere Wochen blass. Orange ist wieder nur, was diese Woche mehr ist als letzte.
    private func bars(_ values: [Double]) -> some View {
        let top = max(values.max() ?? 0, 1)
        let step = WeekStack.step(top)
        return HStack(alignment: .bottom, spacing: 8) {
            ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                let isNow = index == values.count - 1
                WeekStack(value: value, before: isNow && index > 0 ? values[index - 1] : 0, step: step, top: top, tallest: Self.tallest - 6, width: 22)
                    .opacity(isNow ? 1 : 0.4)
            }
        }
        .frame(width: 124, height: Self.tallest)
        .accessibilityHidden(true)
    }
}

/// Ein Bestgewicht („Ich“): das Gewicht groß, darunter das Bild seiner Übung und der Name.
struct LiftTile: View {
    let item: LiftLoad.Lifted
    let custom: [CustomLift]
    let size: CGFloat
    var alignment: HorizontalAlignment = .center

    var body: some View {
        let lift = LiftLibrary.lift(item.liftID, custom: custom)
        let unit = WeightUnit.current
        let number = NumberUnit(value: unit.number(item.kg ?? 0), unit: unit.symbol, size: size, cap: 72)
        let image = LiftImage(lift: lift, kg: item.kg, previous: item.before, place: .best)
        VStack(alignment: alignment, spacing: 0) {
            if alignment == .leading {
                // Größte Schrift: Zahl und Bild nebeneinander, sonst füllt eine Übung die halbe Seite.
                HStack(spacing: 8) { number; Spacer(minLength: 0); image.frame(width: 104, height: 80) }
            } else {
                number
                image.frame(height: 80)
            }
            Text(lift.name.softHyphens)
                .font(alignment == .leading ? Brand.font(.body, weight: .medium) : Brand.font(.subheadline))
                .foregroundStyle(Brand.ink)
                .multilineTextAlignment(alignment == .center ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, alignment == .center ? 1 : 0)
        }
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .top))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Bild, darunter Name und Wert; drei davon stehen auf „Ich“ nebeneinander.
struct PictureTile<Picture: View>: View {
    let title: String
    let value: String
    @ViewBuilder let picture: () -> Picture

    var body: some View {
        VStack(spacing: 0) {
            picture()
                .frame(height: 92)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            Text(title.softHyphens)
                .font(Brand.font(.body))
                .foregroundStyle(Brand.ink)
                .padding(.top, 8)
            if !value.isEmpty {
                Text(value).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, alignment: .top)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Der laufende Monat als Punkte, eine Woche je Reihe; voll sind die Tage mit Training.
struct MonthDots: View {
    let trained: Set<Date>
    var month: Date = .now

    /// Ein Eintrag je Tag: Spalte, Reihe und ob an ihm trainiert wurde.
    static func days(_ month: Date, trained: Set<Date>, calendar: Calendar = TextLanguage.calendar) -> [(column: Int, row: Int, trained: Bool)] {
        guard let start = calendar.dateInterval(of: .month, for: month)?.start,
              let count = calendar.range(of: .day, in: .month, for: month)?.count else { return [] }
        let leading = (calendar.component(.weekday, from: start) - calendar.firstWeekday + 7) % 7
        let active = Set(trained.filter { calendar.isDate($0, equalTo: month, toGranularity: .month) }.map { calendar.component(.day, from: $0) })
        return (1...count).map { day in
            let cell = leading + day - 1
            return (column: cell % 7, row: cell / 7, trained: active.contains(day))
        }
    }

    var body: some View {
        let days = Self.days(month, trained: trained)
        Canvas { context, size in
            let step = min(size.width / 7, size.height / 6)
            let left = (size.width - 7 * step) / 2
            let rows = CGFloat((days.last?.row ?? 0) + 1)
            let top = (size.height - rows * step) / 2
            for day in days {
                let dot = CGRect(x: left + (CGFloat(day.column) + 0.14) * step, y: top + (CGFloat(day.row) + 0.14) * step, width: 0.72 * step, height: 0.72 * step)
                context.fill(Path(ellipseIn: dot), with: .color(day.trained ? Brand.ink : Brand.surface2))
            }
        }
    }
}

/// Zeile: Name links, Wert rechts in Grau, Pfeil.
struct RegisterRow: View {
    let title: String
    var value: String = ""
    var strong = false

    var body: some View {
        HStack(spacing: 12) {
            AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                Text(title)
                    .font(Brand.font(.body, weight: strong ? .medium : .regular))
                    .foregroundStyle(Brand.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if !value.isEmpty {
                    Text(value)
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.muted)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            RowArrow()
        }
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityElement(children: .combine)
    }
}

/// Monatskalender mit Trainingstagen und Liste darunter.
struct CalendarScreen: View {
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @State private var month = TextLanguage.calendar.dateInterval(of: .month, for: .now)?.start ?? .now

    var body: some View {
        let calendar = TextLanguage.calendar
        let inMonth = workouts.filter { calendar.isDate($0.start, equalTo: month, toGranularity: .month) }
        let lifted = LiftLoad.byWorkout(workouts)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PageTitle(T("me.calendar"))
                HStack {
                    Button { shift(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                        .accessibilityLabel(T("calendar.prev"))
                    Spacer()
                    Text(month.formatted(.appDateTime.month(.wide).year().locale(AppLanguage.locale)).firstUppercased)
                        .font(Brand.heading(.title3))
                        .foregroundStyle(Brand.ink)
                    Spacer()
                    Button { shift(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                        .accessibilityLabel(T("calendar.next"))
                }
                MonthGrid(month: month, trainedDays: Set(inMonth.map { calendar.startOfDay(for: $0.start) }))
                Text(inMonth.count == 1 ? T("calendar.count.one") : T("calendar.count", inMonth.count)).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                ForEach(inMonth) { workout in
                    NavigationLink {
                        WorkoutDetailView(workout: workout)
                    } label: {
                        TimelineRow(workout: workout, lifted: lifted[workout.id] ?? [], custom: custom)
                    }
                    .buttonStyle(.plain)
                    Hairline()
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage()
    }

    private func shift(_ months: Int) {
        if let next = TextLanguage.calendar.date(byAdding: .month, value: months, to: month) { month = next }
    }
}

struct MonthGrid: View {
    let month: Date
    let trainedDays: Set<Date>

    /// Kürzel der Wochentage in der App-Sprache, beginnend mit dem ersten Tag der Woche.
    static func weekdays(_ calendar: Calendar = TextLanguage.calendar) -> [String] {
        let names = AppLanguage.calendar.veryShortStandaloneWeekdaySymbols
        return Array(names[(calendar.firstWeekday - 1)...]) + Array(names[..<(calendar.firstWeekday - 1)])
    }

    var body: some View {
        let calendar = TextLanguage.calendar
        let days = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let weekday = calendar.component(.weekday, from: month)
        let leading = (weekday - calendar.firstWeekday + 7) % 7
        let symbols = Self.weekdays(calendar)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(symbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
            }
            ForEach(0..<(leading + days), id: \.self) { cell in
                if cell < leading {
                    Color.clear.frame(height: 32)
                } else {
                    let date = calendar.date(byAdding: .day, value: cell - leading, to: month) ?? month
                    let trained = trainedDays.contains(calendar.startOfDay(for: date))
                    Text("\(cell - leading + 1)")
                        .font(Brand.font(.subheadline, weight: trained ? .medium : .regular))
                        .foregroundStyle(trained ? Brand.page : Brand.ink)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(trained ? Brand.ink : Color.clear, in: Circle())
                        .accessibilityLabel(date.text(date: .long, time: .omitted) + (trained ? ", " + T("streak.day.yes") : ""))
                }
            }
        }
    }
}

/// Körpermaße eintragen (nur auf dem iPhone): Körpergewicht wie bisher, dazu freiwillig Körperfett und Umfänge (Soll 6b).
/// Liste je Art mit kleinem Verlaufs-Diagramm. Gewicht in kg/lb, Umfänge in cm bzw. bei lb in Zoll; gespeichert in kg, %, cm.
struct MeasuresScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \BodyMeasure.date, order: .reverse) private var measures: [BodyMeasure]
    @State private var input = ""
    @State private var kind: BodyMeasureKind = .weight
    @State private var day = Date.now
    /// Gerade gelöscht; ein paar Sekunden lang zurückzuholen.
    @State private var removed: Removed?
    @State private var saveFailed = false

    private struct Removed: Equatable {
        struct Entry: Equatable {
            let date: Date
            let kind: BodyMeasureKind
            let value: Double
        }
        let id = UUID()
        let entries: [Entry]
    }

    private var unit: WeightUnit { WeightUnit.current }
    /// Geprüfter Wert zum Speichern, `nil` bei leerer oder unplausibler Eingabe.
    private var parsed: Double? { kind.parse(NumberCell.parse(input), unit: unit) }

    var body: some View {
        List {
            Section {
                Picker(T("measures.kind"), selection: $kind) {
                    ForEach(BodyMeasureKind.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                DatePicker(T("detail.date"), selection: $day, in: ...Date.now, displayedComponents: .date)
                HStack {
                    TextField(T("measures.field", kind.title, kind.symbol(unit: unit)), text: $input)
                        .keyboardType(.decimalPad)
                    Button(T("measures.add")) { add() }
                        .disabled(parsed == nil)
                }
            } footer: {
                Text(T("measures.footer") + " " + T("measures.footer.units"))
            }
            ForEach(BodyMeasureKind.allCases) { item in
                let entries = measures.filter { $0.measureKind == item }
                if !entries.isEmpty {
                    section(item, entries: entries)
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if removed != nil {
                UndoPanel(text: T("measures.removed")) { undo() }
            }
        }
        .task(id: removed) {
            guard removed != nil else { return }
            try? await Task.sleep(for: .seconds(UndoPanel.seconds))
            guard !Task.isCancelled else { return }
            ListMotion.run { removed = nil }
        }
        .saveFailedAlert($saveFailed)
        .navigationTitle(T("me.measures"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Heute gilt die aktuelle Uhrzeit, ein nachgetragener Tag zählt ab Mittag.
    static func stamp(_ day: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        if calendar.isDate(day, inSameDayAs: now) { return now }
        return calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
    }

    private func add() {
        // Eingabe in der gewählten Einheit, gespeichert in kg, % oder cm.
        guard let value = parsed else { return }
        context.insert(BodyMeasure(date: Self.stamp(day), kind: kind, value: value))
        // Der getippte Wert bleibt stehen, bis er wirklich gesichert ist.
        guard context.saveOrRestore() else {
            saveFailed = true
            return
        }
        input = ""
    }

    private func remove(_ gone: [BodyMeasure], of kind: BodyMeasureKind) {
        guard !gone.isEmpty else { return }
        let copy = Removed(entries: gone.map { Removed.Entry(date: $0.date, kind: kind, value: $0.weightKg) })
        for entry in gone { context.delete(entry) }
        guard context.saveOrRestore() else {
            saveFailed = true
            return
        }
        ListMotion.run { removed = copy }
    }

    private func undo() {
        guard let back = removed else { return }
        ListMotion.run {
            for entry in back.entries {
                context.insert(BodyMeasure(date: entry.date, kind: entry.kind, value: entry.value))
            }
            if context.saveOrRestore() { removed = nil } else { saveFailed = true }
        }
    }

    private func section(_ item: BodyMeasureKind, entries: [BodyMeasure]) -> some View {
        Section {
            if entries.count > 1 {
                Chart(entries) { m in
                    LineMark(x: .value(T("detail.date"), m.date),
                             y: .value(item.title, item.value(m.weightKg, unit: unit)))
                        .foregroundStyle(Brand.ink)
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .frame(height: 140)
                .accessibilityLabel(T("measures.chart.a11y", item.title))
            }
            ForEach(entries) { m in
                HStack(spacing: 4) {
                    LabeledContent(m.date.text(date: .abbreviated, time: .omitted), value: item.format(m.weightKg, unit: unit))
                        .accessibilityElement(children: .combine)
                    // Wischen geht auch; die Taste zeigt, dass es geht.
                    Button { remove([m], of: item) } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(Brand.muted)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel(T("common.delete") + ", " + m.date.text(date: .abbreviated, time: .omitted))
                }
            }
            .onDelete { offsets in
                remove(offsets.filter { $0 < entries.count }.map { entries[$0] }, of: item)
            }
        } header: {
            Text(item.title)
        }
    }
}
