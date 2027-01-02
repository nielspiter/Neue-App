import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: Zeitraum als Wörter, Tageszeit und Stichwort hinter „Filter“. Darunter das Mittel, wie oft es im Ziel war, und eine Zeile je Tag, morgens und abends.
/// Hier stehen Zahlen; ein roter Punkt davor heißt „nicht im Ziel“. Das Diagramm steht auf „Heute“ und im Bericht. In der neuen
/// Gestaltung steht über der Liste groß das Bild der Tage (`HistoryBarsView`), darunter die zwei Mittel. Antippen zeigt den Tag mit jeder einzelnen Messung, Uhrzeit und Notiz.
struct HistoryView: View {
    let readings: [Reading]
    /// Öffnet „Wert eintragen“.
    let onAdd: () -> Void
    @Environment(People.self) private var people
    @Environment(VeryHighNotes.self) private var notes
    @Environment(CoreServices.self) private var core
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
    /// iPhone SE: Alles rückt etwas zusammen, damit zwei ganze Tage in den ersten Blick passen.
    private var isSmall: Bool { UIScreen.main.bounds.height < 740 }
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

    /// Neue Gestaltung: dieselbe Liste, darüber, wie oft es im Ziel war, das Bild der Tage und die zwei Mittel. Was Himbeere heißt,
    /// steht immer direkt unter dem Bild, ohne Bild gleich unter der Überschrift.
    private var page: some View {
        let shown = selected
        let hasFoot = !isBold && needsLegend(shown)
        let bars = isBold && !isLarge ? self.bars(shown) : nil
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
                        if isBold { summary(shown, bars: bars, isTight: urgent != nil) }
                        list(shown, mark: mark(bars), isTight: urgent != nil)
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

    private func bars(_ shown: [ReadingValue]) -> HistoryBars? {
        HistoryBars.of(shown, period: period, target: target, isUnlocked: core.purchases.hasAccess)
    }

    /// Vor den zwei Mitteln steht der Strich ihrer Tageszeit, wie im Bild. Zeigt das Bild je Tag einen Strich, gibt es dort keinen solchen.
    private func mark(_ bars: HistoryBars?) -> MeanMark {
        guard let bars else { return .dot }
        return bars.isDaily ? .none : .stroke
    }

    /// „10 von 12 im Ziel“, darunter das Bild der Tage. Ohne Ziel steht nur das Bild da. Zu viele Tage für einzelne Striche: die Linie des
    /// oberen Werts. Ohne Bild (größte Schrift, 90 Tage ohne Premium) steht hier, was der rote Punkt heißt.
    /// - Parameter isTight: Darüber steht der Hinweis auf einen sehr hohen Wert: etwas weniger Luft, und keine Zeile endet halb an der Menüleiste.
    private func summary(_ shown: [ReadingValue], bars: HistoryBars?, isTight: Bool) -> some View {
        let isDaily: Bool = bars?.isDaily ?? false
        let days: [HistoryDay] = HistoryDay.days(shown)
        return VStack(alignment: .leading, spacing: 8) {
            if let title = HistoryDay.headline(days, target: target, isDaily: isDaily) {
                headline(title, number: isDaily ? HistoryDay.number(days, target: target) : nil).endsWhole(isTight && !isLarge)
            }
            if let bars {
                // Nur der Satz zu einer einzelnen sehr hohen Messung: Er erklärt die Zählung.
                if Insights.hidesVeryHigh(shown, target: target) { SingleHighNote().endsWhole(isTight) }
                HistoryBarsView(picture: bars, height: HistoryBarsView.height(screen: UIScreen.main.bounds.height, isTight: isTight)) { day in
                    opened = OpenDay(day: day)
                }
                barsKey(bars).endsWhole(true)
            } else {
                let trend: HistoryTrend? = isLarge ? nil : longTrend(shown)
                if needsLegend(shown) || trend != nil { legend.endsWhole(isTight && !isLarge) }
                if let target, let trend { TrendLine(trend: trend, target: target) }
            }
        }
        .padding(.top, isTight ? 12 : (isSmall && !isLarge ? 8 : 14))
    }

    /// Direkt unter dem Bild: im Monat, was ein Strich ist; was Himbeere heißt, auch wenn gerade nichts darin steht; welcher Strich kein Mittel ist.
    @ViewBuilder
    private func barsKey(_ bars: HistoryBars) -> some View {
        let singles: [String] = bars.singles
        if target != nil || !singles.isEmpty || bars.isDaily {
            VStack(alignment: .leading, spacing: 4) {
                if let mix = bars.mix { dailyKey(mix.text) }
                if let target {
                    if bars.isDaily { dailyOverKey(target) } else { OverKey(target: target, prefersLine: true) }
                }
                if !singles.isEmpty {
                    Text(T("history.chart.single", singles.joined(separator: ", ")))
                        .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("history.single")
                }
            }
        }
    }

    /// „Je Strich ein Tag: Mittel aus morgens und abends“, in einer Zeile wie die Farberklärung darunter, lange Sprachen etwas kleiner.
    private func dailyKey(_ text: String) -> some View {
        func line(_ size: CGFloat) -> some View {
            Text(text).font(Praxis.text(size, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        return ViewThatFits(in: .horizontal) {
            line(15)
            line(13)
            line(15)
        }
        // Das Bild selbst liest denselben Satz vor.
        .accessibilityHidden(true)
    }

    /// „Mindestens eine Messzeit nicht im Ziel (ab 135/85)“: Ein Tag ist rot, auch wenn nur der Morgen zu hoch war.
    private func dailyOverKey(_ target: TargetRange) -> some View {
        let text: String = T("history.chart.daily.over", target.systolicBelow, target.diastolicBelow)
        func line(_ size: CGFloat) -> some View {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                DotMark(color: Praxis.over)
                Text(text).font(Praxis.text(size, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        return ViewThatFits(in: .horizontal) {
            line(15)
            line(13)
            line(15)
        }
        .accessibilityElement(children: .combine)
    }

    /// Nur mit Premium, wie das Diagramm im Bericht.
    private func longTrend(_ shown: [ReadingValue]) -> HistoryTrend? {
        HistoryTrend.of(shown, period: period, isUnlocked: core.purchases.hasAccess)
    }

    /// - Parameter number: Steht ein Strich für einen ganzen Tag, ist nur „46 von 54“ groß und daneben steht, was gezählt ist:
    ///   „Messzeiten im Ziel“. So bleibt es eine Zeile.
    private func headline(_ title: String, number: String?) -> some View {
        ViewThatFits(in: .horizontal) {
            headText(title, number: number, rest: 19)
            headText(title, number: number, rest: 17)
            headText(title, number: number, rest: 15)
            headText(title, number: number, rest: 17)
        }
        .foregroundStyle(Praxis.ink)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("history.count")
    }

    private func headText(_ title: String, number: String?, rest size: CGFloat) -> Text {
        let big: Font = Praxis.text(26, .semibold, relativeTo: .title2, max: 38)
        guard let number, title.hasPrefix(number) else { return Text(verbatim: title).font(big) }
        let rest = Text(verbatim: String(title.dropFirst(number.count))).font(Praxis.text(size, .semibold, max: 28))
        return Text(verbatim: number).font(big) + rest
    }

    /// Derselbe Inhalt wie auf „Heute“; er steht, bis er geschlossen wird.
    private func notice(_ urgent: ReadingValue) -> some View {
        BoldVeryHighCard(reading: urgent, target: target, now: AppClock.now,
                         onClose: { notes.close(readings.map(\.value), person: people.activeID) })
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
    private func list(_ shown: [ReadingValue], mark: MeanMark, isTight: Bool) -> some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let days = HistoryDay.days(shown)
        if isBold, !isLarge {
            means(shown, mark: mark, isTight: isTight)
        } else {
            head(shown, isLarge: isLarge, isTight: isTight)
        }
        ForEach(days) { item in
            Button { opened = OpenDay(day: item.day) } label: {
                HistoryRow(item: item, target: target, isFiltered: isFiltered, isLarge: isLarge, isBold: isBold)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("history.open"))
            // Kein Tag steht halb über der Menüleiste.
            .endsWhole(isBold && !isLarge)
        }
    }

    /// „5 Messungen · im Mittel 130/82“
    @ViewBuilder
    private func overall(_ shown: [ReadingValue]) -> some View {
        if let all = Insights.average(shown) {
            Text("\(TN("count.readings", all.count)) · \(T("history.mean", all.shown(target).text))")
                .font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Mittel, neue Gestaltung

    /// Zeichen vor dem Namen eines Mittels.
    private enum MeanMark { case stroke, dot, none }

    /// Was beide Mittel gemeinsam haben, damit sie Zeile für Zeile auf einer Höhe stehen.
    private struct MeanPlan {
        let name: CGFloat
        /// „im Mittel“ steht neben dem Namen, sonst darunter.
        let isOneLine: Bool
        let number: CGFloat
        let count: (size: CGFloat, isShort: Bool)
    }

    /// Die zwei Mittel groß unter dem Bild, der Abend auf der Kante der Abendwerte in der Liste. Eine Tageszeit ohne Messung fehlt.
    private func means(_ shown: [ReadingValue], mark: MeanMark, isTight: Bool) -> some View {
        let found: [Daypart] = [Daypart.morning, .evening].filter { part in shown.contains { $0.daypart == part } }
        let plan = meanPlan(shown, found)
        let edge: CGFloat = HistoryRow.dayWidth + 2 * HistoryRow.mark + HistoryRow.room
        return VStack(alignment: .leading, spacing: 12) {
            // Nur tagsüber oder nachts gemessen: Dann gilt das Mittel aller Messungen.
            if isFiltered || found.isEmpty { overall(shown) }
            if !found.isEmpty {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(found, id: \.self) { part in
                        meanCell(part, shown, plan: plan, mark: mark, hasUnit: part == found.first)
                            .frame(width: part == found.first && found.count > 1 ? edge : nil, alignment: .leading)
                    }
                }
            }
        }
        .padding(.top, isSmall ? 8 : 12)
        .padding(.bottom, isTight || isSmall ? 10 : 14)
    }

    /// Breite der rechten Spalte, vom Abendwert bis zum Rand.
    private var meanRoom: CGFloat { HistoryRow.room + HistoryRow.arrowWidth }

    private func meanPlan(_ shown: [ReadingValue], _ parts: [Daypart]) -> MeanPlan {
        let room: CGFloat = meanRoom
        let full: CGFloat = Praxis.size(15, relativeTo: .footnote)
        let lead: CGFloat = Praxis.size(11, relativeTo: .footnote) + 7
        let longest: CGFloat = parts.map { Praxis.width($0.title + " " + T("history.mean.word"), full) }.max() ?? 0
        let wide: CGFloat = longest * 1.08 + lead
        let share: CGFloat = min(room / max(wide, 1), 1)
        let isOneLine: Bool = share >= 0.87
        let hits: [(hits: Int, days: Int)] = target.map { goal in parts.map { Insights.daysInTarget(shown, $0, target: goal) } } ?? []
        let count = Self.countPlan(hits, room: room, full: full, width: { Praxis.width($0, $1) })
        return MeanPlan(name: isOneLine ? full * share : full, isOneLine: isOneLine, number: meanSize(shown, parts), count: count)
    }

    private func meanSize(_ shown: [ReadingValue], _ parts: [Daypart]) -> CGFloat {
        let texts: [String] = parts.compactMap { Insights.average(shown, $0)?.shown(target).text }
        return InkMetrics.fitting(texts, size: 40, width: min(meanRoom - 4, 130))
    }

    /// „Morgens im Mittel“, „134/84 mmHg“, „5 von 7 im Ziel“.
    @ViewBuilder
    private func meanCell(_ part: Daypart, _ shown: [ReadingValue], plan: MeanPlan, mark: MeanMark, hasUnit: Bool) -> some View {
        if let mean = Insights.average(shown, part) {
            let hits: (hits: Int, days: Int)? = target.map { Insights.daysInTarget(shown, part, target: $0) }
            let count: String = hits.map { T("history.single", $0.hits, $0.days) } ?? ""
            let short: String = hits.map { T("week.hits", $0.hits, $0.days) } ?? ""
            let spoken: String = "\(part.title), \(T("history.mean.word")), \(Spoken.mean(mean, target: target))"
            VStack(alignment: .leading, spacing: 8) {
                meanName(part, plan: plan, mark: mark)
                HStack(alignment: .bottom, spacing: 6) {
                    InkNumber(mean.shown(target), size: plan.number, check: target?.check(mean) ?? TargetCheck())
                    if hasUnit {
                        InkNumber("mmHg", size: Praxis.size(15, relativeTo: .footnote, max: 20), color: Praxis.mute)
                    }
                }
                if !count.isEmpty {
                    Text(plan.count.isShort ? short : count).font(.system(size: plan.count.size)).foregroundStyle(Praxis.ink)
                        .lineLimit(1).minimumScaleFactor(0.8)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([spoken, count].filter { !$0.isEmpty }.joined(separator: ". "))
        }
    }

    private func meanName(_ part: Daypart, plan: MeanPlan, mark: MeanMark) -> some View {
        let name = Text(part.title).font(.system(size: plan.name, weight: .semibold)).foregroundColor(Praxis.ink)
        let word = Text(T("history.mean.word")).font(.system(size: plan.name)).foregroundColor(Praxis.mute)
        return VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 7) {
                switch mark {
                case .stroke: StrokeMark(part: part)
                case .dot: DotMark(color: part.color)
                case .none: EmptyView()
                }
                if plan.isOneLine { name + Text(verbatim: " ") + word } else { name }
            }
            if !plan.isOneLine { word }
        }
        .lineLimit(1).minimumScaleFactor(0.7)
    }

    /// Mittel dieser Auswahl, morgens und abends, bisherige Gestaltung und größte Schrift. Bei einem Filter auch die Zahl der Messungen und das Mittel aller.
    private func head(_ shown: [ReadingValue], isLarge: Bool, isTight: Bool) -> some View {
        let morning = Insights.average(shown, .morning)
        let evening = Insights.average(shown, .evening)
        return VStack(alignment: .leading, spacing: 12) {
            if isFiltered { overall(shown) }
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

    /// Breite für ein Mittel.
    private static let headWidth: CGFloat = 110

    private func headSize(_ means: [Average?]) -> CGFloat {
        let sizes: [CGFloat] = means.compactMap { $0 }.map { InkMetrics.fitting([$0.shown(target).text], size: 40, width: Self.headWidth) }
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

    /// Neue Gestaltung: die Zählung unter beiden Mitteln, immer in einer Zeile. Passt „5 von 7 im Ziel“ auch etwas kleiner nicht (lange
    /// Sprachen, schmales iPhone), steht „5 von 7“ da; „im Ziel“ sagt schon die Überschrift darüber. Vorgelesen wird immer der ganze Satz.
    static func countPlan(_ hits: [(hits: Int, days: Int)], room: CGFloat, full: CGFloat, width: (String, CGFloat) -> CGFloat) -> (size: CGFloat, isShort: Bool) {
        let texts: [String] = hits.map { T("history.single", $0.hits, $0.days) }
        for size in [full, full * 14 / 15, full * 13 / 15] {
            // Etwas Luft, sonst bricht die Zeile trotz passender Rechnung um.
            if texts.allSatisfy({ width($0, size) * 1.05 <= room }) { return (size: size, isShort: false) }
        }
        return (size: full, isShort: true)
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
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: isLarge ? 9 : 0) {
                DotMark(color: part.color).frame(width: isLarge ? nil : HistoryRow.mark, alignment: .leading)
                Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(minHeight: 20)
            Group {
                if let average {
                    InkNumber(average.shown(target), size: InkMetrics.fitting([text], size: size, width: isLarge ? 260 : Self.headWidth), check: check)
                } else {
                    InkNumber(text, size: size)
                }
            }
            .frame(minHeight: 29, alignment: .bottomLeading)
            .padding(.leading, lead)
            if !count.isEmpty, !isLarge {
                // Morgens und abends gleich groß; was auch kleiner nicht passt, bekommt zwei Zeilen.
                Text(count).font(.system(size: Self.countSize(shown, target: target))).fixedSize(horizontal: false, vertical: true)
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
    /// - Parameter isDaily: Im Bild steht ein Strich für einen ganzen Tag; dann steht dabei, was gezählt ist: „46 von 54 Messzeiten im Ziel“.
    static func headline(_ days: [HistoryDay], target: TargetRange?, isDaily: Bool = false) -> String? {
        guard let found = hits(days, target: target) else { return nil }
        return T(isDaily ? "history.single.times" : "history.single", found.hits, found.all)
    }

    /// „46 von 54“, der Anfang derselben Überschrift.
    static func number(_ days: [HistoryDay], target: TargetRange?) -> String? {
        hits(days, target: target).map { T("week.hits", $0.hits, $0.all) }
    }

    private static func hits(_ days: [HistoryDay], target: TargetRange?) -> (hits: Int, all: Int)? {
        guard let target else { return nil }
        let parts: [[ReadingValue]] = days.flatMap { day in day.parts.map { $0.readings } }
        guard !parts.isEmpty else { return nil }
        let hits = parts.filter { Insights.isInTarget($0, target: target) }.count
        return (hits: hits, all: parts.count)
    }

    /// Neuester Tag zuerst.
    static func days(_ readings: [ReadingValue], calendar: Calendar = TextLanguage.calendar) -> [HistoryDay] {
        let grouped = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { HistoryDay(day: $0, readings: grouped[$0] ?? []) }
    }
}

/// Neue Gestaltung, mehr Tage als einzelne Striche fassen (90 Tage, Alles): je Tag das Mittel morgens und abends für eine Linie. Nur der
/// obere Wert und die Ziellinie, keine Deutung. Die Zahlen dazu stehen in der Liste darunter.
struct HistoryTrend: Equatable {
    /// So viele gemessene Tage braucht eine Tageszeit mindestens. Aus zwei Punkten läse man einen Verlauf, den es nicht gibt.
    static let leastDays = 3
    static let parts: [Daypart] = [.morning, .evening]
    /// Je Tageszeit (`parts`) ein Platz pro Tag, ältester zuerst; `nil` = nicht gemessen.
    let means: [[Average?]]
    let count: Int

    /// `nil`: zu wenige Tage, eine sehr hohe Messung (ihr Mittel sähe ruhiger aus, als sie war) oder ein Zeitraum, dessen Diagramm zu
    /// Premium gehört.
    static func of(_ readings: [ReadingValue], period: Period, isUnlocked: Bool = false, now: Date = AppClock.now,
                   calendar: Calendar = TextLanguage.calendar) -> HistoryTrend? {
        guard isUnlocked || !period.needsPremiumForChart, !Insights.hasVeryHigh(readings) else { return nil }
        let days = Insights.chartDays(readings, period: period, now: now, calendar: calendar)
        let means: [[Average?]] = parts.map { part in
            let all = Insights.dailyMeans(readings, part, first: days.first, count: days.count, calendar: calendar)
            return all.compactMap { $0 }.count >= leastDays ? all : []
        }
        guard means.contains(where: { !$0.isEmpty }) else { return nil }
        return HistoryTrend(means: means, count: days.count)
    }
}

/// Die Linie: Farben wie die Punkte vor „Morgens“ und „Abends“, Zielfläche und Grenze wie im Bericht, rechts „Ziel“, die Zahl und „Oben“.
private struct TrendLine: View {
    let trend: HistoryTrend
    let target: TargetRange
    private static let height: CGFloat = 104
    private static let head: CGFloat = 12
    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 19) }

    private var side: CGFloat {
        let name: CGFloat = Praxis.width(Track.upper.name, HistoryGoalSide.wordSize(Self.textSize)) * 1.06
        return max(HistoryGoalSide.width(target, size: Self.textSize), name + HistoryGoalSide.gap)
    }

    var body: some View {
        Canvas { context, size in
            var field = context
            field.translateBy(x: 0, y: Self.head)
            draw(in: field, width: size.width)
        }
        .frame(height: Self.head + Self.height + TrackLayout.tail)
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, width: CGFloat) {
        let everything: [Average] = trend.means.flatMap { $0 }.compactMap { $0 }
        let plot: CGFloat = max(width - side, 1)
        let band = BandLayout(everything, target: target, count: trend.count, width: plot, height: Self.height, dot: 2.4)
        let line: CGFloat = band.tracks.line
        context.goalZone(from: 0, to: plot, top: line, bottom: Self.height + TrackLayout.tail, color: Praxis.zone)
        context.goalSide(target.systolicBelow, y: line, width: width, size: Self.textSize)
        let name = Text(verbatim: Track.upper.name).font(.system(size: HistoryGoalSide.wordSize(Self.textSize))).foregroundColor(Praxis.mute)
        context.draw(name, at: CGPoint(x: width, y: line + Self.textSize * 1.08), anchor: .trailing)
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
    let item: HistoryDay
    let target: TargetRange?
    /// Bei einem Filter heißt ein leerer Platz nicht „keine Messung“, er bleibt leer.
    let isFiltered: Bool
    let isLarge: Bool
    /// Neue Gestaltung: sagt unter der Zeile, wenn eine sehr hohe Messung in einem Mittel steckt.
    var isBold = false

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
