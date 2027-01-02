import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: jeder Tag eine kleine Dose im selben Maßstab, darunter Etappen, Zahlen der Woche und das Tagebuch.
struct WeekView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]
    @State private var path: [HistoryPage] = []
    @State private var editMeal: KetoMeal?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    let onScan: () -> Void
    let onNoPhoto: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var limits: BudgetHistory { planStore.shownLimits }
    private var showsRewards: Bool { planStore.showsRewards }
    private var week: [DaySummary] { KetoStats.days(meals, limits: limits, count: 7, now: max(DayClock.shared.now, .now)) }
    private var logged: [DaySummary] { week.filter(\.hasMeals) }

    var body: some View {
        NavigationStack(path: $path) {
            page
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: HistoryPage.self) { page in
                    switch page {
                    case .journey: JourneyView(onScan: onScan)
                    case .month: MonthView()
                    }
                }
        }
        .sheet(item: $editMeal) { ManualAddSheet(editing: $0) }
        .onChange(of: showsRewards) { _, shows in path = HistoryPage.open(path, showsRewards: shows) }
        .onAppear {
            path = HistoryPage.open(path, showsRewards: showsRewards)
            // Nur für Bildschirmfotos: `-shotPage journey|month` öffnet die Unterseite.
            switch UserDefaults.standard.string(forKey: "shotPage") {
            case "journey": if path.isEmpty, showsRewards { path = [.journey] }
            case "month": if path.isEmpty { path = [.month] }
            default: break
            }
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                if meals.isEmpty { empty } else { filled }
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() }
        .bottomActions(isFixed: !isLarge) { AddButtons(onScan: onScan, onNoPhoto: onNoPhoto) }
        .pageGround()
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                PageTitle(title)
                if let subtitle { Text(subtitle).font(.body).foregroundStyle(Tone.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            if !meals.isEmpty {
                ShareLink(item: KetoTable(csv: KetoExport.csv(meals: meals, plan: planStore.plan, doseText: T("care.dose"))), preview: SharePreview(T("export.title"))) {
                    RoundGlyph(systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("export.title"))
            }
        }
    }

    private var result: (fitting: Int, finished: Int) { KetoStats.weekResult(meals, limits: limits) }

    /// Bei Essstörung und ohne Grenze steht hier kein Ergebnis.
    private var title: String {
        guard showsRewards else { return T("tab.week") }
        let result = self.result
        switch result.finished {
        case 0: return T("tab.week")
        case 1: return T("week.fit.one", result.fitting)
        default: return T("week.fit", result.fitting, result.finished)
        }
    }

    /// Der laufende Tag zählt noch nicht.
    private var subtitle: String? {
        if meals.isEmpty || !showsRewards { return nil }
        let result = self.result
        let isRunning = week.last?.hasMeals ?? false
        if result.finished == 0 { return isRunning ? T("week.running") : nil }
        let text = result.fitting == 1 ? T("week.fit.sub.one") : T("week.fit.sub")
        return isRunning ? text + ", " + T("week.running.short") : text
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            LunchBox(tiles: [], budget: 1, style: .light)
                .frame(height: 170)
                .accessibilityHidden(true)
            SectionTitle(T("week.empty.title"))
            Text(T("week.empty.body")).font(.body).foregroundStyle(Tone.mute).fixedSize(horizontal: false, vertical: true)
            if isLarge { AddButtons(onScan: onScan, onNoPhoto: onNoPhoto) }
        }
        .padding(.top, 20)
    }

    @ViewBuilder
    private var filled: some View {
        // Links steht, was gegessen wurde, nicht was noch frei ist. Bei sehr großer Schrift folgen die Dosen gleich auf den Kopf.
        // In der neuen Gestaltung steht es in den Balken selbst; ohne Tagesgrenze (Schutz) gibt es dort nur Gegessenes.
        let isBold: Bool = LookVariant.shown(lookRaw) == .bold
        let namesParts: Bool = isBold && WeekRules(plan: planStore.plan).showsLine && week.contains { $0.limit != nil }
        if !isLarge, namesParts {
            Text(T("box.net").firstUppercase).font(.subheadline).foregroundStyle(Tone.quiet).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        } else if !isLarge {
            Text(T("week.eaten")).font(.footnote).foregroundStyle(Tone.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
        }
        if isBold {
            WeekBars(days: week, rules: WeekRules(plan: planStore.plan), showsLevel: showsRewards).padding(.top, isLarge ? 16 : 4)
        } else {
            WeekBoxes(days: week, meals: meals, showsLevel: showsRewards).padding(.top, isLarge ? 16 : 4)
        }
        links.padding(.top, 14)
        if isLarge { AddButtons(onScan: onScan, onNoPhoto: onNoPhoto).padding(.top, 20) }
        if planStore.showsDoseWarning { DoseWarning().padding(.top, 20) }
        numbers.padding(.top, 28)
        diary.padding(.top, 28)
    }

    // MARK: Etappen, fünf Wochen, Zahlen

    private var links: some View {
        let done = KetoStats.greenDays(meals, limits: limits)
        return VStack(spacing: 0) {
            if showsRewards {
                Button { path.append(.journey) } label: {
                    ValueRow(stageTitle(done), detail: stageDetail(done)) { Chevron() }
                }
                Hairline()
            }
            Button { path.append(.month) } label: {
                ValueRow(T("month.title")) { Chevron() }
            }
        }
        .buttonStyle(.plain)
    }

    private func stageTitle(_ done: Int) -> String {
        guard let index = Journey.currentIndex(greenDays: done) else { return T("journey.all") }
        let goal = Journey.milestones[index]
        return goal == 1 ? T("journey.next.one") : T("journey.next", goal)
    }

    private func stageDetail(_ done: Int) -> String {
        guard let index = Journey.currentIndex(greenDays: done) else { return T("journey.count", done) }
        let left = Journey.milestones[index] - done
        return left == 1 ? T("journey.left.one") : T("journey.left", left)
    }

    private var numbers: some View {
        let average = logged.isEmpty ? 0 : logged.reduce(0.0) { $0 + $1.netCarbs } / Double(logged.count)
        let saved = meals.reduce(0.0) { $0 + $1.carbsSaved }
        let streak = KetoStats.greenStreak(meals, limits: limits)
        let isEstimate = logged.contains { $0.hasEstimate }
        return VStack(alignment: .leading, spacing: 0) {
            number(T("week.average"), isEstimate ? T("unit.g.approx", average.whole) : T("unit.g", average.whole))
            if showsRewards {
                Hairline()
                number(T("week.streak"), streak == 1 ? T("unit.day.one") : T("unit.days", streak))
                Hairline()
                number(T("week.saved"), T("unit.g", saved.whole))
            }
            if meals.containsEstimate {
                Text(T("week.estimateNote"))
                    .font(.footnote)
                    .foregroundStyle(Tone.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
    }

    private func number(_ title: String, _ value: String) -> some View {
        ValueRow(title) { Text(value).font(.body.monospacedDigit()).foregroundStyle(Tone.text) }
    }

    // MARK: Tagebuch der letzten zwei Wochen

    private var diary: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionTitle(T("week.diary"))
            ForEach(diaryDays, id: \.day) { entry in
                VStack(alignment: .leading, spacing: 0) {
                    diaryHead(entry.day, entry.meals)
                    MealList(meals: entry.meals) { editMeal = $0 }
                }
            }
            Text(T("today.longpress")).font(.footnote).foregroundStyle(Tone.mute)
        }
    }

    private var diaryDays: [(day: Date, meals: [KetoMeal])] {
        let calendar = TextLanguage.calendar
        let cutoff = DayKey.key(calendar.date(byAdding: .day, value: -13, to: .now) ?? .distantPast)
        let groups = Dictionary(grouping: meals.filter { $0.dayKey() >= cutoff }) { $0.dayKey() }
        return groups.keys.sorted(by: >).compactMap { key in
            DayKey.date(key).map { day in (day: day, meals: (groups[key] ?? []).sorted { $0.date < $1.date }) }
        }
    }

    private func diaryHead(_ day: Date, _ list: [KetoMeal]) -> some View {
        let net = list.totals.netCarbs
        let limit = showsRewards ? limits.limit(on: DayKey.key(day)) : nil
        let sum: String
        if let limit {
            let part = list.containsEstimate ? T("unit.of.approx", net.whole, limit.whole) : T("unit.of", net.whole, limit.whole)
            sum = part + ", " + CarbLight.forDay(netCarbs: net, budget: limit).title
        } else {
            sum = list.containsEstimate ? T("unit.g.approx", net.whole) : T("unit.g", net.whole)
        }
        return ViewThatFits(in: .horizontal) {
            HStack {
                diaryDay(day)
                Spacer(minLength: 12)
                Text(sum).monospacedDigit()
            }
            VStack(alignment: .leading, spacing: 2) {
                diaryDay(day)
                Text(sum).monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.subheadline)
        .foregroundStyle(Tone.mute)
        .accessibilityElement(children: .combine)
    }

    private func diaryDay(_ day: Date) -> some View {
        Text(day.formatted(Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide).gregorian)).fontWeight(.semibold).foregroundStyle(Tone.text)
    }
}

extension CarbLight {
    /// Stufe als Wort: „passt“, „mehr als geplant“, „deutlich mehr“.
    var title: String { T("light.\(rawValue)") }
}

/// Sieben kleine Dosen untereinander, alle im selben Maßstab: Jede ist so breit wie die Grenze, die an ihrem Tag galt;
/// ein Tag darüber ragt rechts heraus.
struct WeekBoxes: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let days: [DaySummary]
    let meals: [KetoMeal]
    /// Stufe („passt“, „mehr als geplant“) mit vorlesen.
    let showsLevel: Bool

    private static let rim: CGFloat = 3
    private static let labelWidth: CGFloat = 62

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Größe einer Dose ohne Grenze.
    private var open: Double { BoxScale.open(days.filter { $0.limit == nil }.map(\.netCarbs).max() ?? 0) }
    private func budget(_ day: DaySummary) -> Double { day.limit ?? open }
    private var widest: Double { max(days.map { budget($0) }.max() ?? 1, 1) }

    var body: some View {
        GeometryReader { geo in
            let room = isLarge ? geo.size.width : geo.size.width - Self.labelWidth
            let inner = BoxLayout.innerWidth(total: days.map(\.netCarbs).max() ?? 0, budget: widest, available: room, rim: Self.rim, minimum: 100)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(days) { day in
                    row(day, inner: inner)
                }
            }
        }
        .frame(height: CGFloat(days.count) * rowHeight)
    }

    @ScaledMetric(relativeTo: .footnote) private var largeLabel: CGFloat = 18
    private var rowHeight: CGFloat { isLarge ? 52 + largeLabel * 1.7 + 14 : 60 }

    @ViewBuilder
    private func row(_ day: DaySummary, inner: CGFloat) -> some View {
        let list = meals.on(day.day)
        Group {
            if isLarge {
                VStack(alignment: .leading, spacing: 4) {
                    (weekday(day) + Text("  ") + Text(sum(day)).foregroundColor(Tone.mute))
                        .font(.footnote)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    box(list, day: day, inner: inner)
                }
            } else {
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        (weekday(day) + Text(" ") + Text(day.day.formatted(Date.FormatStyle.dateTime.day().gregorian)).foregroundColor(Tone.mute)).font(.body)
                        Text(sum(day)).font(.footnote).foregroundStyle(Tone.mute).monospacedDigit()
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: Self.labelWidth - 4, alignment: .leading)
                    .padding(.trailing, 4)
                    box(list, day: day, inner: inner)
                }
            }
        }
        .foregroundStyle(Tone.text)
        .frame(height: rowHeight, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(day))
    }

    private func weekday(_ day: DaySummary) -> Text {
        Text(day.day.formatted(Date.FormatStyle.dateTime.weekday(.abbreviated).gregorian).replacingOccurrences(of: ".", with: "")).fontWeight(.semibold)
    }

    private func box(_ list: [KetoMeal], day: DaySummary, inner: CGFloat) -> some View {
        LunchBox(tiles: list.tiles, budget: budget(day),
                 style: BoxStyle(rim: Self.rim, radius: 16, gap: 1.5, tileRadius: 8, isMini: true,
                                 inner: inner * CGFloat(budget(day) / widest)))
            .frame(height: 52)
    }

    private func sum(_ day: DaySummary) -> String {
        guard day.hasMeals else { return "–" }
        return day.hasEstimate ? T("unit.g.approx", day.netCarbs.whole) : T("unit.g", day.netCarbs.whole)
    }

    private func spoken(_ day: DaySummary) -> String {
        let date = day.day.formatted(Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide).gregorian)
        return day.spoken(date, showsLevel: showsLevel)
    }
}

extension DaySummary {
    func spoken(_ date: String, showsLevel: Bool) -> String {
        guard hasMeals else { return T("month.empty.a11y", date) }
        guard showsLevel, isJudged else { return date + ": " + T("unit.net", netCarbs.whole) }
        return T("month.day.a11y", date, netCarbs.whole, light.title)
    }
}

/// Letzte fünf Wochen als Kalender: ein Feld je Tag. Gefüllt = passte, dunkel = mehr als geplant, nur umrandet = nichts eingetragen,
/// kräftig umrandet = heute, noch nicht gezählt.
struct MonthView: View {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]

    private static let monthWidth: CGFloat = 38
    private static let spacing: CGFloat = 6

    private var weeks: [[Date]] { KetoStats.calendarWeeks() }
    /// Bei Essstörung und ohne Grenze zeigt der Kalender nur, ob etwas eingetragen ist.
    private var showsRewards: Bool { planStore.showsRewards }

    var body: some View {
        let days = summaries
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 2) {
                    PageTitle(T("month.title"))
                    if let line = resultLine(days) {
                        Text(line).font(.body).foregroundStyle(Tone.mute).fixedSize(horizontal: false, vertical: true)
                    }
                }
                if planStore.showsDoseWarning { DoseWarning() }
                calendar(days)
                VStack(alignment: .leading, spacing: 10) {
                    if showsRewards {
                        legend(T("month.fits"), fill: Tone.plain, isRing: false)
                        legend(T("month.over"), fill: Tone.accent, isRing: false)
                    }
                    if days.dropLast().contains(where: { $0.hasMeals && !isRated($0) }) {
                        legend(T("month.logged"), fill: Tone.soft, isRing: false)
                    }
                    if days.last?.hasMeals ?? false { legend(T("month.today"), fill: .clear, isRing: true, ring: Tone.ink) }
                    legend(T("month.none"), fill: .clear, isRing: true)
                }
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .bottomGround()
        .background(Tone.ground.ignoresSafeArea())
        .subpage(T("month.title"))
    }

    /// Tage vom Beginn der ersten Woche bis heute.
    private var summaries: [DaySummary] {
        let today = TextLanguage.calendar.startOfDay(for: .now)
        let count = weeks.joined().filter { $0 <= today }.count
        return KetoStats.days(meals, limits: planStore.shownLimits, count: count)
    }

    /// „5 von 6 Tagen passten in die Dose“; der laufende Tag zählt noch nicht.
    private func resultLine(_ days: [DaySummary]) -> String? {
        let finished = days.dropLast().filter(\.isJudged)
        guard showsRewards, !finished.isEmpty else { return nil }
        let fitting = finished.filter { $0.light == .green }.count
        let start = finished.count == 1 ? T("week.fit.one", fitting) : T("week.fit", fitting, finished.count)
        return start + " " + (fitting == 1 ? T("week.fit.sub.one") : T("week.fit.sub"))
    }

    // MARK: Kalender

    private func calendar(_ days: [DaySummary]) -> some View {
        let rows = weeks
        return VStack(spacing: Self.spacing) {
            weekdays(rows.first ?? [])
            ForEach(rows.indices, id: \.self) { index in
                HStack(spacing: Self.spacing) {
                    Text(monthName(index, in: rows))
                        .fontWeight(.semibold)
                        .frame(width: Self.monthWidth, alignment: .leading)
                        .accessibilityHidden(true)
                    ForEach(rows[index], id: \.self) { day in
                        if let summary = days.first(where: { $0.day == day }) { cell(summary) } else { upcoming(day) }
                    }
                }
            }
        }
        .font(.footnote)
        .foregroundStyle(Tone.text)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        // Sieben Spalten: Die Schrift bleibt so groß, wie ein Feld es zulässt; vorgelesen wird jeder Tag ganz.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func weekdays(_ week: [Date]) -> some View {
        HStack(spacing: Self.spacing) {
            Color.clear.frame(width: Self.monthWidth, height: 1)
            ForEach(week, id: \.self) { day in
                Text(Self.plain(day.formatted(Date.FormatStyle.dateTime.weekday(.abbreviated).gregorian)))
                    .foregroundStyle(Tone.mute)
                    .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }

    /// Monat am Rand der ersten Woche und jeder Woche, in der ein neuer Monat beginnt.
    private func monthName(_ index: Int, in rows: [[Date]]) -> String {
        guard let last = rows[index].last else { return "" }
        if index > 0, let before = rows[index - 1].last, TextLanguage.calendar.isDate(before, equalTo: last, toGranularity: .month) { return "" }
        return Self.plain(last.formatted(Date.FormatStyle.dateTime.month(.abbreviated).gregorian))
    }

    private static func plain(_ text: String) -> String { text.replacingOccurrences(of: ".", with: "") }

    private func upcoming(_ day: Date) -> some View {
        Text(day.formatted(Date.FormatStyle.dateTime.day().gregorian))
            .foregroundStyle(Tone.ring)
            .frame(maxWidth: .infinity, minHeight: 44)
            .accessibilityHidden(true)
    }

    private func isRated(_ day: DaySummary) -> Bool { showsRewards && day.isJudged }

    private func cell(_ day: DaySummary) -> some View {
        let isOver = isRated(day) && day.light != .green
        // Heute zählt noch nicht: nur umrandet, damit die gefüllten Felder zur Zahl oben passen.
        let isRunning = day.hasMeals && TextLanguage.calendar.isDateInToday(day.day)
        let isFilled = day.hasMeals && !isRunning
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        return Text(day.day.formatted(Date.FormatStyle.dateTime.day().gregorian))
            .fontWeight(.medium)
            .foregroundStyle(!day.hasMeals ? Tone.mute : isFilled && isOver ? Color.white : Tone.text)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(!isFilled ? Color.clear : !isRated(day) ? Tone.soft : isOver ? Tone.accent : Tone.plain, in: shape)
            .overlay { if !isFilled { shape.strokeBorder(isRunning ? Tone.ink : Tone.line, lineWidth: 1.5) } }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken(day))
    }

    private func spoken(_ day: DaySummary) -> String {
        let date = day.day.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).gregorian)
        return day.spoken(date, showsLevel: showsRewards)
    }

    private func legend(_ text: String, fill: Color, isRing: Bool, ring: Color = Tone.line) -> some View {
        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        return HStack(spacing: 10) {
            shape.fill(fill)
                .overlay { if isRing { shape.strokeBorder(ring, lineWidth: 1.5) } }
                .frame(width: 22, height: 22)
            Text(text).font(.body).foregroundStyle(Tone.text).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
