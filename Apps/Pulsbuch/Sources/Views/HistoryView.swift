import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: Zeitraum als Wörter, Tageszeit und Stichwort hinter „Filter“. Darunter das Mittel, wie oft es im Ziel war, und eine Zeile je Tag, morgens und abends.
/// Hier stehen Zahlen; ein roter Punkt davor heißt „nicht im Ziel“. Das Diagramm steht auf „Heute“ und im Bericht, in der neuen Gestaltung
/// neben der Überschrift nur eine kleine Linie (`HistoryTrend`). Antippen zeigt den Tag mit jeder einzelnen Messung, Uhrzeit und Notiz.
struct HistoryView: View {
    let readings: [Reading]
    /// Öffnet „Wert eintragen“.
    let onAdd: () -> Void
    @Environment(People.self) private var people
    @Environment(VeryHighNotes.self) private var notes
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var period: Period = .week
    @State private var daypart: Daypart?
    @State private var tag: ReadingTag?
    @State private var opened: OpenDay?

    struct OpenDay: Identifiable {
        let day: Date
        var id: Date { day }
    }

    private var target: TargetRange? { people.active.homeTarget }
    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    private var isFiltered: Bool { daypart != nil || tag != nil }

    private var selected: [ReadingValue] {
        let start = period.days.map { Insights.start(days: $0) }
        return readings.map(\.value).filter { item in
            if let start, item.date < start { return false }
            if let daypart, item.daypart != daypart { return false }
            if let tag, !item.tags.contains(tag) { return false }
            return true
        }
    }

    var body: some View {
        page
        .sheet(item: $opened) { DaySheet(day: $0.day) }
        .onAppear {
            #if DEBUG
            // Nur für automatische Bildschirmfotos: gestern geöffnet, Zeitraum und Tageszeit gewählt.
            let defaults = UserDefaults.standard
            if defaults.string(forKey: "shotOpen") == "day" { opened = OpenDay(day: Insights.start(days: 2)) }
            if let wanted = defaults.string(forKey: "shotPeriod").flatMap(Period.init(rawValue:)) { period = wanted }
            if let wanted = defaults.string(forKey: "shotPart").flatMap(Daypart.init(rawValue:)) { daypart = wanted }
            #endif
        }
    }

    /// Neue Gestaltung: dieselbe Tabelle, nur steht über den Mitteln, wie oft es im Ziel war, und die Legende gleich darunter statt am Fuß.
    private var page: some View {
        let shown = selected
        let hasFoot = !isBold && needsLegend(shown)
        let urgent: ReadingValue? = isBold ? notes.current(readings.map(\.value), person: people.activeID) : nil
        return VStack(spacing: 0) {
            PageHead(title: T("tab.history")) { filterMenu }
            .overlay(alignment: .bottom) { if isLarge { Rectangle().fill(Praxis.line).frame(height: 1) } }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    UnderlineTabs(items: Period.allCases, title: \.title, selection: $period).padding(.top, isLarge ? 12 : 0)
                    // Auch wenn ein Filter nichts findet.
                    if let urgent { notice(urgent) }
                    if shown.isEmpty {
                        emptyState
                    } else {
                        if people.active.practiceTarget != nil { PracticeReason(person: people.active).padding(.top, 16) }
                        if isBold { summary(shown, isTight: urgent != nil) }
                        list(shown, isTight: urgent != nil)
                    }
                    // Größte Schrift: Die Legende rollt mit, sonst nähme sie der Liste ein Drittel der Seite.
                    if hasFoot, isLarge { legend.padding(.top, 28) }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.bottom, 32)
            }
            if hasFoot, !isLarge {
                legend.padding(.horizontal, Praxis.gutter).padding(.vertical, 8).modifier(FootEdge())
            }
        }
        .background(Praxis.paper)
    }

    /// „10 von 12 im Ziel“, darunter, was der rote Punkt heißt. Ohne Ziel steht hier nichts, ohne Abweichung nur die Überschrift.
    /// - Parameter isTight: Darüber steht der Hinweis auf einen sehr hohen Wert: etwas weniger Luft, und keine Zeile endet halb an der Menüleiste.
    @ViewBuilder
    private func summary(_ shown: [ReadingValue], isTight: Bool) -> some View {
        if let title = HistoryDay.headline(HistoryDay.days(shown), target: target) {
            VStack(alignment: .leading, spacing: 6) {
                if !isLarge, let target, let trend = HistoryTrend.of(shown, period: period) {
                    // Nur wenn neben der Überschrift Platz frei ist. Die Tabelle rückt dafür nicht nach unten.
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .center, spacing: 14) {
                            headline(title).fixedSize()
                            TrendLine(trend: trend, target: target).frame(minWidth: 112, idealWidth: 112, maxWidth: .infinity)
                        }
                        headline(title)
                    }
                } else {
                    headline(title)
                }
                if needsLegend(shown) { legend.endsWhole(isTight && !isLarge) }
            }
            .padding(.top, isTight ? 12 : 18)
        }
    }

    private func headline(_ title: String) -> some View {
        Text(title)
            .font(Praxis.text(26, .semibold, relativeTo: .title2, max: 38)).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("history.count")
    }

    /// Derselbe Hinweis wie auf „Heute“; er steht, bis er geschlossen wird.
    private func notice(_ urgent: ReadingValue) -> some View {
        VeryHighNotice(value: "\(urgent.pressure), \(TodayView.when(urgent.date, now: AppClock.now))",
                       onClose: { notes.close(readings.map(\.value), person: people.activeID) },
                       hasButton: true)
            .padding(.top, 10)
    }

    /// Was der rote Punkt heißt, mit beiden Grenzen; nur wenn ein Mittel sie nicht einhält.
    private func needsLegend(_ shown: [ReadingValue]) -> Bool {
        guard let target else { return false }
        return HistoryDay.days(shown).contains { $0.misses(target) }
    }

    private var legend: some View {
        Group {
            if let target {
                VStack(alignment: .leading, spacing: 4) {
                    OverKey(target: target, prefersLine: isBold)
                    if Insights.hidesVeryHigh(selected, target: target) { SingleHighNote() }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Auswahl

    /// „Filter“, der Name des einen aktiven Filters oder „2 Filter“.
    static func filterTitle(daypart: Daypart?, tag: ReadingTag?) -> String {
        switch (daypart, tag) {
        case (nil, nil): return T("history.filter.none")
        case (let part?, nil): return part.title
        case (nil, let tag?): return tag.title
        default: return T("history.filter.two")
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker(T("history.filter.daypart"), selection: $daypart) {
                Text(T("history.filter.anytime")).tag(Daypart?.none)
                ForEach(Daypart.allCases, id: \.self) { Text($0.title).tag(Daypart?.some($0)) }
            }
            Picker(T("history.filter.tag"), selection: $tag) {
                Text(T("history.filter.anytag")).tag(ReadingTag?.none)
                ForEach(ReadingTag.allCases) { Text($0.title).tag(ReadingTag?.some($0)) }
            }
        } label: {
            PillLabel(text: Self.filterTitle(daypart: daypart, tag: tag))
        }
        .accessibilityLabel(T("history.filter"))
        .accessibilityValue(isFiltered ? [daypart?.title, tag?.title].compactMap { $0 }.joined(separator: ", ") : T("history.filter.all"))
        .accessibilityIdentifier("history.filter")
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            if readings.isEmpty {
                // Die sieben Tage, die hier entstehen: noch lauter leere Plätze.
                WeekTracks(days: Insights.firstWeek(), height: 56)
                    .accessibilityHidden(true)
                    .padding(.bottom, 24)
            }
            Text(readings.isEmpty ? T("today.empty.title") : T("history.empty.title"))
                .font(Praxis.text(26, .semibold, relativeTo: .title2, max: 38)).foregroundStyle(Praxis.ink)
            Text(readings.isEmpty ? T("history.none") : T("history.empty.message"))
                .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
            if readings.isEmpty {
                Button(T("entry.add"), action: onAdd).buttonStyle(ActionButtonStyle()).padding(.top, 24)
            } else if isFiltered {
                Button(T("history.filter.reset")) { daypart = nil; tag = nil }.buttonStyle(QuietButtonStyle())
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 28)
    }

    // MARK: Liste

    @ViewBuilder
    private func list(_ shown: [ReadingValue], isTight: Bool) -> some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let days = HistoryDay.days(shown)
        head(shown, isLarge: isLarge, isTight: isTight)
        ForEach(days) { item in
            Button { opened = OpenDay(day: item.day) } label: {
                HistoryRow(item: item, target: target, isFiltered: isFiltered, isLarge: isLarge, isBold: isBold, isTight: isTight)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("history.open"))
        }
    }

    /// Mittel dieser Auswahl, morgens und abends. Bei einem Filter auch die Zahl der Messungen und das Mittel aller.
    private func head(_ shown: [ReadingValue], isLarge: Bool, isTight: Bool) -> some View {
        let morning = Insights.average(shown, .morning)
        let evening = Insights.average(shown, .evening)
        return VStack(alignment: .leading, spacing: 12) {
            if isFiltered, let all = Insights.average(shown) {
                Text("\(TN("count.readings", all.count)) · \(T("history.mean", all.shown(target).text))")
                    .font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isLarge {
                headName
                headCell(.morning, morning, shown)
                headCell(.evening, evening, shown)
            } else {
                HStack(alignment: .top, spacing: 0) {
                    headName.frame(width: HistoryRow.dayWidth, alignment: .leading)
                    // Eine gemeinsame Ziffergröße, damit beide Mittel auf derselben Höhe stehen.
                    headCell(.morning, morning, shown, shared: headSize([morning, evening]))
                    headCell(.evening, evening, shown, shared: headSize([morning, evening]))
                    Color.clear.frame(width: HistoryRow.arrowWidth, height: 1)
                }
            }
            // Bei normaler Schrift steht die Zählung unter ihrem Mittel.
            if isLarge, target != nil { WeekSentences(readings: shown, target: target) }
        }
        .padding(.top, isTight ? 12 : 18)
        .padding(.bottom, isTight ? 10 : 16)
    }

    /// Breite für ein Mittel. Neue Gestaltung, schmales iPhone: etwas weniger, damit die zwei Zahlen Abstand voneinander und vom Rand haben.
    private var headWidth: CGFloat { isBold ? HistoryRow.meanWidth(room: HistoryRow.room) : 110 }

    private func headSize(_ means: [Average?]) -> CGFloat {
        let sizes: [CGFloat] = means.compactMap { $0 }.map { InkMetrics.fitting([$0.shown(target).text], size: 40, width: headWidth) }
        return sizes.min() ?? 40
    }

    /// „Im Ziel: 20 von 28“
    private static func countText(_ hits: (hits: Int, days: Int)) -> String {
        T("week.inTarget") + " " + T("week.hits", hits.hits, hits.days)
    }

    /// Eine gemeinsame Größe für die Zählung unter beiden Mitteln: etwas kleiner, wenn dann beide in ihre Zeile passen, sonst volle Größe in zwei Zeilen.
    private static func countSize(_ shown: [ReadingValue], target: TargetRange?) -> CGFloat {
        let full = Praxis.size(15, relativeTo: .footnote)
        guard let target else { return full }
        let texts: [String] = [Daypart.morning, .evening].map { countText(Insights.daysInTarget(shown, $0, target: target)) }
        let room = HistoryRow.room - 4
        let small = Praxis.size(12.5, relativeTo: .footnote)
        func fits(_ size: CGFloat) -> Bool { texts.allSatisfy { Praxis.width($0, size) <= room } }
        return !fits(full) && fits(small) ? small : full
    }

    /// Neue Gestaltung: die Zählung unter beiden Mitteln, immer in einer Zeile. Passt „Im Ziel: 5 von 7“ auch etwas kleiner nicht (lange
    /// Sprachen, schmales iPhone), steht „5 von 7“ da; „im Ziel“ sagt schon die Überschrift darüber. Vorgelesen wird immer der ganze Satz.
    static func countPlan(_ hits: [(hits: Int, days: Int)], room: CGFloat, full: CGFloat, width: (String, CGFloat) -> CGFloat) -> (size: CGFloat, isShort: Bool) {
        let texts: [String] = hits.map { countText($0) }
        for size in [full, full * 14 / 15, full * 13 / 15] {
            // Etwas Luft, sonst bricht die Zeile trotz passender Rechnung um.
            if texts.allSatisfy({ width($0, size) * 1.05 <= room }) { return (size: size, isShort: false) }
        }
        return (size: full, isShort: true)
    }

    private func countPlan(_ shown: [ReadingValue]) -> (size: CGFloat, isShort: Bool) {
        let full: CGFloat = Praxis.size(15, relativeTo: .footnote)
        guard let target else { return (size: full, isShort: false) }
        guard isBold else { return (size: Self.countSize(shown, target: target), isShort: false) }
        let hits: [(hits: Int, days: Int)] = [Daypart.morning, .evening].map { Insights.daysInTarget(shown, $0, target: target) }
        return Self.countPlan(hits, room: HistoryRow.room - 4, full: full, width: { Praxis.width($0, $1) })
    }

    /// Auf den Höhen der zwei Zeilen daneben: der Name neben „Morgens“, die Einheit neben den Zahlen.
    private var headName: some View {
        VStack(alignment: .leading, spacing: isLarge ? 4 : 14) {
            Text(T("report.avg.all")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
            Text(verbatim: "mmHg").font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        }
        .lineLimit(1).minimumScaleFactor(0.6)
        .padding(.trailing, 6)
    }

    /// Name mit Punkt, darunter das Mittel und wie oft es im Ziel war: das Mittel der Tageszeit je Tag, gezählt wie im Bericht. Die Zahlen
    /// stehen auf derselben Kante wie die in den Zeilen darunter.
    private func headCell(_ part: Daypart, _ average: Average?, _ shown: [ReadingValue], shared: CGFloat? = nil) -> some View {
        let check = average.flatMap { mean in target?.check(mean) } ?? TargetCheck()
        let size: CGFloat = shared ?? (isLarge ? 64 : 40)
        let text = average?.shown(target).text ?? "–"
        let hits: (hits: Int, days: Int)? = average == nil ? nil : target.map { Insights.daysInTarget(shown, part, target: $0) }
        let count = hits.map { Self.countText($0) } ?? ""
        let spoken = average.map { Spoken.mean($0, target: target) } ?? T("history.nothing")
        let lead = isLarge ? 0 : HistoryRow.mark
        let plan = countPlan(shown)
        let seen: String = plan.isShort ? hits.map { T("week.hits", $0.hits, $0.days) } ?? "" : count
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: isLarge ? 9 : 0) {
                DotMark(color: part.color).frame(width: isLarge ? nil : HistoryRow.mark, alignment: .leading)
                Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(minHeight: 20)
            Group {
                if let average {
                    InkNumber(average.shown(target), size: InkMetrics.fitting([text], size: size, width: isLarge ? 260 : headWidth), check: check)
                } else {
                    InkNumber(text, size: size)
                }
            }
            .frame(minHeight: 29, alignment: .bottomLeading)
            .padding(.leading, lead)
            if !count.isEmpty, !isLarge {
                // Morgens und abends gleich groß; was auch kleiner nicht passt, bekommt zwei Zeilen.
                Text(seen).font(.system(size: plan.size)).fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(Praxis.ink)
                .padding(.leading, lead)
                .padding(.trailing, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(["\(part.title), \(spoken)", count].filter { !$0.isEmpty }.joined(separator: ". "))
    }
}

/// Ein Tag im Verlauf mit seinen Messungen.
struct HistoryDay: Identifiable {
    let day: Date
    let readings: [ReadingValue]
    let parts: [(part: Daypart, readings: [ReadingValue])]
    var id: Date { day }

    init(day: Date, readings: [ReadingValue]) {
        self.day = day
        self.readings = readings.sorted { $0.date < $1.date }
        parts = Insights.dayparts(readings)
    }

    func measured(_ part: Daypart) -> [ReadingValue] { parts.first { $0.part == part }?.readings ?? [] }

    /// Ist eine Tageszeit dieses Tages nicht im Ziel?
    func misses(_ target: TargetRange) -> Bool {
        parts.contains { !Insights.isInTarget($0.readings, target: target) }
    }

    /// Steht in einer Zeile ein Mittel aus mehreren Messungen und war eine davon sehr hoch, sagt ein Satz darunter genau das:
    /// „Mittel aus 3 Messungen, davon sehr hoch: 184/100“. Sonst stünde oben im Hinweis 184/100 und hier ohne Erklärung 150/89.
    static func peak(_ sitting: [ReadingValue]) -> String? {
        let high: [String] = sitting.filter { Insights.isVeryHigh(systolic: $0.systolic, diastolic: $0.diastolic) }.map(\.pressure)
        guard sitting.count > 1, !high.isEmpty else { return nil }
        return T("history.peak", sitting.count, high.joined(separator: ", "))
    }

    /// „10 von 12 im Ziel“: jede gemessene Tageszeit zählt einmal. Ohne Ziel oder ohne Messung `nil`.
    static func headline(_ days: [HistoryDay], target: TargetRange?) -> String? {
        guard let target else { return nil }
        let parts: [[ReadingValue]] = days.flatMap { day in day.parts.map { $0.readings } }
        guard !parts.isEmpty else { return nil }
        let hits = parts.filter { Insights.isInTarget($0, target: target) }.count
        return T("history.single", hits, parts.count)
    }

    /// Neuester Tag zuerst.
    static func days(_ readings: [ReadingValue], calendar: Calendar = TextLanguage.calendar) -> [HistoryDay] {
        let grouped = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { HistoryDay(day: $0, readings: grouped[$0] ?? []) }
    }
}

/// Neue Gestaltung: je Tag das Mittel morgens und abends für die kleine Linie neben „10 von 12 im Ziel“. Nur der obere Wert und die
/// Ziellinie, keine Deutung. Die Zahlen dazu stehen in der Tabelle darunter.
struct HistoryTrend: Equatable {
    /// So viele gemessene Tage braucht eine Tageszeit mindestens. Aus zwei Punkten läse man einen Verlauf, den es nicht gibt.
    static let leastDays = 3
    static let parts: [Daypart] = [.morning, .evening]
    /// Je Tageszeit (`parts`) ein Platz pro Tag, ältester zuerst; `nil` = nicht gemessen.
    let means: [[Average?]]
    let count: Int

    /// `nil`: zu wenige Tage, eine sehr hohe Messung (ihr Mittel sähe ruhiger aus, als sie war) oder ein Zeitraum, dessen Diagramm zu
    /// Premium gehört.
    static func of(_ readings: [ReadingValue], period: Period, now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> HistoryTrend? {
        guard !period.needsPremiumForChart, !Insights.hasVeryHigh(readings) else { return nil }
        let days = Insights.chartDays(readings, period: period, now: now, calendar: calendar)
        let means: [[Average?]] = parts.map { part in
            let all = Insights.dailyMeans(readings, part, first: days.first, count: days.count, calendar: calendar)
            return all.compactMap { $0 }.count >= leastDays ? all : []
        }
        guard means.contains(where: { !$0.isEmpty }) else { return nil }
        return HistoryTrend(means: means, count: days.count)
    }
}

/// Die kleine Linie: Farben wie die Punkte vor „Morgens“ und „Abends“, Zielfläche und Grenze wie im Bericht, ohne Rahmen und ohne Zahlen:
/// Die Grenze steht in Worten gleich darunter („oben ab 135“).
private struct TrendLine: View {
    let trend: HistoryTrend
    let target: TargetRange
    private static let height: CGFloat = 44

    var body: some View {
        Canvas { context, size in
            let everything: [Average] = trend.means.flatMap { $0 }.compactMap { $0 }
            let plot: CGFloat = size.width
            let band = BandLayout(everything, target: target, count: trend.count, width: plot, height: Self.height, dot: 2.4)
            context.goalZone(from: 0, to: plot, top: band.tracks.line, bottom: Self.height + TrackLayout.tail, color: Praxis.zone)
            for (index, means) in trend.means.enumerated() {
                let color: Color = HistoryTrend.parts[index].color
                let dots: [TrackLayout.Dot?] = means.map { mean in
                    mean.map { band.tracks.dot($0, .upper, target: target, radius: band.radius) }
                }
                context.stroke(Path(band.path(dots)), with: .color(color), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                for (day, dot) in dots.enumerated() {
                    guard let dot else { continue }
                    context.fillDot(x: band.x(day), y: dot.y, radius: band.radius, color: dot.isOver ? Praxis.over : color)
                }
            }
        }
        .frame(height: Self.height + TrackLayout.tail)
        // Sie ragt in die Luft über der Überschrift; die Tabelle rückt für sie nicht nach unten.
        .padding(.top, -14)
        .padding(.bottom, -6)
        .accessibilityHidden(true)
    }
}

/// Am unteren Rand endet die Seite an einer ganzen Zeile: Was dort nur halb hineinpasst, erscheint erst, wenn es ganz da ist.
enum WholeLine {
    /// - Parameters:
    ///   - height: Höhe des Textes.
    ///   - edge: unterer Rand des sichtbaren Ausschnitts, vom oberen Rand des Textes gemessen; `nil` = nicht in einer rollenden Seite.
    ///   - page: Höhe des Ausschnitts. Ein Text, der nie ganz hineinpasst, bleibt immer sichtbar.
    nonisolated static func opacity(height: CGFloat, edge: CGFloat?, page: CGFloat) -> Double {
        guard let edge, height < page / 2 else { return 1 }
        // Zwei Punkt Luft unter der Schrift dürfen fehlen; danach blendet sie auf vier Punkten aus.
        let missing: CGFloat = height - edge - 2
        return Double(min(1, max(0, 1 - missing / 4)))
    }
}

private extension View {
    @ViewBuilder
    func endsWhole(_ isOn: Bool) -> some View {
        if isOn {
            visualEffect { content, proxy in
                let page: CGRect? = proxy.bounds(of: .scrollView)
                return content.opacity(WholeLine.opacity(height: proxy.size.height, edge: page?.maxY, page: page?.height ?? 0))
            }
        } else {
            self
        }
    }
}

struct HistoryRow: View {
    static let dayWidth: CGFloat = 66
    static let arrowWidth: CGFloat = 15
    /// Platz vor jeder Zahl: Hier steht der Punkt, wenn ein Mittel nicht im Ziel ist.
    static let mark: CGFloat = 18
    /// Breite für eine Zahl in ihrer Spalte.
    static var room: CGFloat { (UIScreen.main.bounds.width - 2 * Praxis.gutter - dayWidth - arrowWidth) / 2 - mark }
    /// Breite für ein Mittel im Kopf: mindestens 10 Punkt Abstand zur nächsten Spalte und zum Rand.
    static func meanWidth(room: CGFloat) -> CGFloat { min(110, room - 10) }
    let item: HistoryDay
    let target: TargetRange?
    /// Bei einem Filter heißt ein leerer Platz nicht „keine Messung“, er bleibt leer.
    let isFiltered: Bool
    let isLarge: Bool
    /// Neue Gestaltung: sagt unter der Zeile, wenn eine sehr hohe Messung in einem Mittel steckt.
    var isBold = false
    /// Über der Liste steht der Hinweis auf einen sehr hohen Wert.
    var isTight = false

    private var isToday: Bool { Calendar.current.isDate(item.day, inSameDayAs: AppClock.now) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Praxis.line).frame(height: 1)
            Group {
                if isLarge {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 8) { date; Spacer(minLength: 0); Chevron() }
                        ForEach([Daypart.morning, .evening], id: \.self) { cell($0, isNamed: true) }
                        others
                        peaks
                    }
                    .padding(.vertical, 14)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .center, spacing: 0) {
                            date.frame(width: Self.dayWidth, alignment: .leading)
                            cell(.morning, isNamed: false)
                            cell(.evening, isNamed: false)
                            Chevron().frame(width: Self.arrowWidth, alignment: .trailing)
                        }
                        others.padding(.leading, Self.dayWidth)
                        peaks.padding(.leading, Self.dayWidth + Self.mark).padding(.bottom, 8)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var date: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(isToday ? T("tab.today") : item.day.weekdayShort)
                .font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(item.day.dayMonth()).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .padding(.trailing, 6)
    }

    /// „Morgens · Mittel aus 3 Messungen, davon sehr hoch: 184/100“, je Tageszeit ein Satz.
    @ViewBuilder
    private var peaks: some View {
        if isBold {
            ForEach([Daypart.morning, .evening, .night, .daytime], id: \.self) { part in
                if let text = HistoryDay.peak(item.measured(part)) {
                    Text(part.title + " · " + text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .endsWhole(isTight && !isLarge)
                }
            }
        }
    }

    /// Messungen tagsüber und nachts: eine eigene Zeile im selben Tag, mit diesem Wort.
    @ViewBuilder
    private var others: some View {
        ForEach([Daypart.night, .daytime], id: \.self) { part in
            if !item.measured(part).isEmpty { cell(part, isNamed: true) }
        }
    }

    @ViewBuilder
    private func cell(_ part: Daypart, isNamed: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            let mean = Insights.average(item.measured(part))
            if isNamed, mean != nil || !isFiltered {
                Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
            if let mean {
                figure(part, mean)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(part.title), \(Spoken.mean(mean, target: target))")
            } else if !isFiltered {
                gap(part)
            }
        }
        .frame(maxWidth: .infinity, minHeight: isLarge ? 0 : 48, alignment: .leading)
    }

    /// Noch offen oder ausgelassen, in Worten.
    private func gap(_ part: Daypart) -> some View {
        let isOpen = Insights.isOpen(part, on: item.day, now: AppClock.now)
        let text = isOpen ? T("today.open") : T("history.nothing")
        return Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, isLarge ? 0 : Self.mark)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(part.title), \(text)")
    }

    private func figure(_ part: Daypart, _ mean: Average) -> some View {
        let shown = mean.shown(target)
        let check = target?.check(mean) ?? TargetCheck()
        // Der Punkt sagt dasselbe wie die Zählung darüber: Auch eine Tageszeit mit einem sehr hohen Wert ist nicht im Ziel.
        let isOver = target.map { !Insights.isInTarget(item.measured(part), target: $0) } ?? false
        return HStack(spacing: 0) {
            if !isLarge || isOver {
                Color.clear.frame(width: isLarge ? 34 : Self.mark, height: 1)
                    .overlay(alignment: .leading) { if isOver { DotMark(color: Praxis.over) } }
            }
            // Auch „184/100“ passt in voller Größe: Alle Zahlen der Liste sind gleich groß.
            InkNumber(shown, size: InkMetrics.fitting([shown.text], size: isLarge ? 46 : 25, width: isLarge ? 220 : min(Self.room, 104)), check: check)
        }
    }
}
