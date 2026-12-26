import SwiftUI
import SwiftData
import PhotoCore

/// Unterseiten des Verlaufs.
enum HistoryPage: String, Hashable {
    case patterns, during, table
}

/// Verlauf: groß, wie lang deine Zyklen dauerten, darunter ein Stiel je Zyklus im gleichen Maßstab, je länger der Zyklus,
/// desto höher die Blüte. Dann ruhige Zeilen zu dem, was vor der Periode wiederkehrt, zum Bericht und zur Tabelle.
struct HistoryView: View {
    @Environment(CoreServices.self) private var core
    @Environment(CycleStore.self) private var store
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var showReport = false
    @State private var pickFirst = false
    @State private var chosen: Date?
    /// Offene Unterseiten. `-shotPage patterns` öffnet die Muster für Bildschirmfotos.
    @State private var path: [HistoryPage] = HistoryView.shotPath

    /// Zahl der abgeschlossenen Zyklen in der Übersicht (dazu der laufende), ohne Abo.
    static let shownCycles = 6
    static let daysBefore = 5
    static let patternCycles = 5

    private static var shotPath: [HistoryPage] {
        #if DEBUG
        return HistoryPage(rawValue: UserDefaults.standard.string(forKey: "shotPage") ?? "").map { [$0] } ?? []
        #else
        return []
        #endif
    }

    private var values: [DayValue] { logs.map(\.value) }

    var body: some View {
        let values = self.values
        let spans = Diary.periodSpans(logs)
        let rows = CycleReport.rows(logs: values, limit: Self.shownCycles + 1)
        let bars = Array(CycleBar.make(rows: rows, today: store.today).reversed())
        let hasCycle = bars.contains { !$0.isRunning }
        return NavigationStack(path: $path) {
            FootPage {
                if hasCycle {
                    summary(rows)
                    bed(bars, average: CycleBar.mean(CycleMath.counted(rows.compactMap(\.cycleLength))))
                } else {
                    example(running: bars.first)
                }
                if !spans.isEmpty { links(rows) }
            } foot: {
                if spans.isEmpty {
                    Button { pickFirst = true } label: { Text(T("today.first.button")) }
                        .buttonStyle(PillStyle())
                }
            }
            .clearsTabBar()
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HistoryPage.self) { page in
                switch page {
                case .patterns: PatternPage(values: values, spans: spans)
                case .during: DuringPage(values: values, spans: spans)
                case .table: TablePage(rows: rows, today: store.today)
                }
            }
            .sheet(isPresented: $showReport) { ReportSheet(values: values) }
            .sheet(isPresented: $pickFirst) { FirstPeriodPicker() }
        }
        .tint(Palette.ink)
        .onChange(of: path, initial: true) { _, path in
            if path.isEmpty { store.deepTabs.remove("history") } else { store.deepTabs.insert("history") }
        }
    }

    // MARK: Kopf

    @ViewBuilder private func summary(_ rows: [CycleReport.Row]) -> some View {
        if let s = CycleSummary.make(completed: CycleMath.counted(rows.compactMap(\.cycleLength))) {
            VStack(alignment: .leading, spacing: 0) {
                NoteText(s.count == 1 ? T("hist.head.label.one") : T("hist.head.label"), font: Typo.body)
                BigNumber(TodayHead.range(s.shortest, s.longest), unit: T("unit.days"), size: 60)
                    .accessibilityLabel(s.shortest == s.longest ? T("hist.days", s.longest) : T("report.rangeDays", s.shortest, s.longest))
                NoteText(HistoryText.detail(s, running: runningDays(rows)), font: Typo.body)
                if let note = HistoryText.note(s) { NoteText(note).padding(.top, 8) }
            }
            .padding(.horizontal, Metrics.gutter)
            .padding(.top, 8)
        } else {
            AppTitle(T("tab.history"))
                .padding(.horizontal, Metrics.gutter)
                .padding(.top, 8)
        }
    }

    private func runningDays(_ rows: [CycleReport.Row]) -> Int? {
        guard let first = rows.first, first.cycleLength == nil else { return nil }
        return max(1, CycleMath.days(from: first.start, to: store.today) + 1)
    }

    // MARK: Beet

    @ViewBuilder private func bed(_ bars: [CycleBar], average: Double?) -> some View {
        BedView(bars: bars, average: average, chosen: $chosen)
            .padding(.top, 10)
        VStack(alignment: .leading, spacing: 4) {
            if let bar = bars.first(where: { $0.start == chosen }) {
                Text(HistoryText.bar(bar)).font(Typo.note).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                NoteText(T("hist.caption"), font: Typo.note)
                ForEach(bars.filter(\.isGap)) { bar in
                    NoteText(NoBreak.all(bar.start.dayMonth) + ": " + T("hist.gap"), font: Typo.note)
                }
            }
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 6)
        .padding(.bottom, 14)
    }

    /// Vor dem ersten ganzen Zyklus: drei graue Stiele als Beispiel, daneben der eigene laufende.
    @ViewBuilder private func example(running: CycleBar?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            AppTitle(T("hist.empty.title"))
            NoteText(T("hist.empty.body"), font: Typo.body)
            Text(T("pay.example"))
                .font(Typo.labelStrong)
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Palette.soft, in: Capsule())
                .padding(.top, 14)
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 8)
        BedView(examples: [28, 31, 29], running: running)
            .padding(.top, 14)
            .padding(.bottom, 14)
    }

    // MARK: Zeilen

    private func links(_ rows: [CycleReport.Row]) -> some View {
        let hasAccess = core.purchases.hasAccess
        return VStack(spacing: 0) {
            Button { if hasAccess { path = [.patterns] } else { store.showsPaywall = true } } label: {
                RowLabel(title: T("pay.title"), value: hasAccess ? nil : T("me.premium"))
            }
            .buttonStyle(.plain)
            Button { showReport = true } label: { RowLabel(title: T("hist.report"), detail: T("hist.report.free")) }
                .buttonStyle(.plain)
            Button { path = [.table] } label: { RowLabel(title: T("hist.table.show")) }
                .buttonStyle(.plain)
        }
        .padding(.horizontal, Metrics.gutter)
    }
}

/// Sätze zum Verlauf, nur aus abgeschlossenen Zyklen und ehrlich bei wenigen oder stark schwankenden.
enum HistoryText {
    /// „im Schnitt 29, der jetzige läuft seit 24 Tagen“.
    static func detail(_ s: CycleSummary, running: Int?) -> String {
        var parts: [String] = []
        if s.shortest != s.longest { parts.append(NoBreak.numbers(T("hist.head.average", s.average))) }
        if let running {
            parts.append(running == 1 ? T("hist.head.running.today") : NoBreak.numbers(T("hist.head.running", running)))
        }
        return parts.joined(separator: ", ")
    }

    static func note(_ s: CycleSummary) -> String? {
        var parts: [String] = []
        if s.count < 3 { parts.append(T("hist.summary.few")) }
        if s.longest - s.shortest > 7 { parts.append(T("hist.varying.note")) }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    static func bar(_ bar: CycleBar) -> String {
        if bar.isRunning { return T("hist.bar.a11y.running", bar.start.dayMonth, bar.length, bar.periodLength) }
        let text = T("hist.bar.a11y", bar.start.dayMonth, bar.length, bar.periodLength)
        return bar.isGap ? text + ". " + T("hist.gap") : text
    }
}

// MARK: Beet

/// Ein Stiel je Zyklus auf gemeinsamem Boden, ab null gemessen. Oben die Länge, unten der Beginn; die gepunktete Linie ist
/// der genaue Durchschnitt. Der laufende Zyklus endet am Punkt für heute.
struct BedView: View {
    private struct Stem: Identifiable {
        var id: Int
        var days: Int
        var label: String
        var isExample = false
        var isRunning = false
        var bar: CycleBar?
    }

    private let stems: [Stem]
    private let average: Double?
    @Binding private var chosen: Date?
    private static let head: CGFloat = 46
    private static let foot: CGFloat = 32

    init(bars: [CycleBar], average: Double?, chosen: Binding<Date?>) {
        stems = bars.enumerated().map { index, bar in
            Stem(id: index, days: bar.length, label: bar.start.dayMonthNumbers, isRunning: bar.isRunning, bar: bar)
        }
        self.average = average
        _chosen = chosen
    }

    init(examples: [Int], running: CycleBar?) {
        var stems = examples.enumerated().map { index, days in
            Stem(id: index, days: days, label: T("hist.example", index + 1), isExample: true)
        }
        if let running {
            stems.append(Stem(id: stems.count, days: running.length, label: running.start.dayMonthNumbers, isRunning: true, bar: running))
        }
        self.stems = stems
        average = nil
        _chosen = .constant(nil)
    }

    var body: some View {
        let scale = BedScale(stems.map(\.days))
        let height = Self.head + scale.tallest + Self.foot
        ZStack {
            Canvas { context, size in draw(context, size, scale) }
                .accessibilityHidden(true)
            HStack(spacing: 0) {
                ForEach(stems) { stem in column(stem) }
            }
            .padding(.horizontal, Metrics.gutter)
        }
        .frame(height: height)
        // Bis zu sieben Spalten nebeneinander: Größere Zahlen stehen in der Tabelle.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    @ViewBuilder private func column(_ stem: Stem) -> some View {
        if let bar = stem.bar {
            Button {
                chosen = chosen == bar.start ? nil : bar.start
                Haptics.tick()
            } label: {
                Color.clear.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(HistoryText.bar(bar))
            .accessibilityAddTraits(chosen == bar.start ? [.isSelected] : [])
        } else {
            Color.clear.accessibilityHidden(true)
        }
    }

    private func draw(_ c: GraphicsContext, _ size: CGSize, _ scale: BedScale) {
        let base = size.height - Self.foot
        let column = (size.width - 2 * Metrics.gutter) / CGFloat(max(1, stems.count))
        if let average {
            var line = Path()
            let y = base - scale.height(average)
            line.move(to: CGPoint(x: Metrics.gutter, y: y))
            line.addLine(to: CGPoint(x: size.width - Metrics.gutter, y: y))
            c.stroke(line, with: .color(Palette.stem), style: StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [1, 6]))
        }
        for stem in stems {
            let x = Metrics.gutter + column * (CGFloat(stem.id) + 0.5)
            let y = base - scale.height(Double(stem.days))
            let radius = min(21, column / 2 - 3)
            let isChosen = stem.bar != nil && stem.bar?.start == chosen
            c.stem(from: CGPoint(x: x, y: base), to: CGPoint(x: x, y: min(base, stem.isRunning ? y : y + radius + 6)))
            if stem.isRunning {
                c.dot(CGPoint(x: x, y: y), 9, color: Palette.ink)
            } else {
                c.fill(BloomShape.circle(CGPoint(x: x, y: y), radius + 3), with: .color(Palette.bg))
                c.bloom(CGPoint(x: x, y: y), radius, color: stem.isExample ? Palette.passed : Palette.coral, outline: stem.isExample,
                        seed: stem.bar.map { BloomShape.seed($0.start) } ?? stem.id)
            }
            let isStrong = stem.isRunning || isChosen
            let number = Text(verbatim: "\(stem.days)")
                .font(isStrong ? Typo.section : .system(.title3, design: .default, weight: .regular))
                .foregroundColor(stem.isExample ? Palette.mute : Palette.ink)
            c.draw(number, at: CGPoint(x: x, y: y - (stem.isRunning ? 25 : radius + 17)), anchor: .center)
            let label = c.resolve(Text(stem.label).font(Typo.note).foregroundColor(isChosen ? Palette.ink : Palette.mute))
            let width = label.measure(in: CGSize(width: 200, height: 40)).width
            // Lange Beispielwörter in schmalen Spalten: kleiner statt ineinander.
            if width > column - 2 {
                let small = Text(stem.label).font(.system(size: max(8, 13 * (column - 2) / width))).foregroundColor(Palette.mute)
                c.draw(small, at: CGPoint(x: x, y: base + 19), anchor: .center)
            } else {
                c.draw(label, at: CGPoint(x: x, y: base + 19), anchor: .center)
            }
        }
    }
}

// MARK: Unterseiten

/// Rahmen jeder Unterseite in Verlauf und „Ich“: Zurück-Knopf des Systems, großer Titel im Inhalt.
struct SubPage<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                AppTitle(title)
                content
            }
            .padding(.horizontal, Metrics.gutter)
            .padding(.bottom, Metrics.pageBottom)
        }
        .scrollBounceBehavior(.basedOnSize)
        .shotScroll()
        .coversHomeBar()
        .appBackground()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) } }
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Palette.bg, for: .navigationBar)
        .toolbarRole(.editor)
    }
}

/// „Was vor der Periode wiederkehrt“ (Premium): die häufigste Beschwerde groß, je Zyklus ein Blatt an dem Tag, an dem sie
/// notiert war, darunter die nächsten.
private struct PatternPage: View {
    let values: [DayValue]
    let spans: [PeriodSpan]
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var nameSize: CGFloat = 44

    var body: some View {
        let model = PatternModel.make(values: values, periods: spans, days: HistoryView.daysBefore, limit: HistoryView.patternCycles)
        let during = SymptomTally.make(values: values, periods: Array(spans.suffix(HistoryView.shownCycles)), before: false,
                                       days: HistoryView.daysBefore)
        SubPage(T("pay.title")) {
            NoteText(T("hist.tally.before", HistoryView.daysBefore)).padding(.top, 8)
            if let top = model.rows.first {
                NoteText(count(top, model, capital: true), font: Typo.body).padding(.top, 14)
                Text(top.symptom.standaloneTitle.sentenceStart)
                    .font(.system(size: nameSize, weight: .light))
                    .tracking(-1)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                PatternPicture(days: top.days, labels: model.starts.map(\.dayMonthNumbers), seeds: model.starts.map(BloomShape.seed), pitch: 22)
                    .padding(.horizontal, -Metrics.gutter)
                    .padding(.top, 10)
                NoteText(T("hist.patterns.caption"), font: Typo.note).padding(.vertical, 8)
                ForEach(model.rows.dropFirst()) { row in patternRow(row, model) }
            } else {
                NoteText(T("hist.tally.none"), font: Typo.body).padding(.vertical, 18)
            }
            NavigationLink(value: HistoryPage.during) {
                RowLabel(title: T("hist.tally.during"), value: during.items.first?.symptom.standaloneTitle)
            }
            .buttonStyle(.plain)
            NoteText(T("hist.tally.missing")).padding(.top, 14).ruled()
        }
    }

    private func count(_ row: PatternModel.Row, _ model: PatternModel, capital: Bool = false) -> String {
        capital ? T("hist.patterns.in", row.count, model.starts.count) : T("hist.patterns.of", row.count, model.starts.count)
    }

    private func patternRow(_ row: PatternModel.Row, _ model: PatternModel) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                  : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            Text(row.symptom.standaloneTitle.sentenceStart)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(count(row, model)).font(Typo.body).foregroundStyle(Palette.mute)
            PatternMarks(marks: row.days.map { $0 != nil })
        }
        .padding(.vertical, 8)
        .frame(minHeight: 54)
        .ruled()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.symptom.standaloneTitle + ", " + count(row, model, capital: true))
    }
}

/// Beschwerden an den Periodentagen (Premium).
private struct DuringPage: View {
    let values: [DayValue]
    let spans: [PeriodSpan]

    var body: some View {
        let tally = SymptomTally.make(values: values, periods: Array(spans.suffix(HistoryView.shownCycles)), before: false,
                                      days: HistoryView.daysBefore)
        SubPage(T("hist.tally.during")) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(tally.items) { item in
                    RowLabel(title: item.symptom.standaloneTitle.sentenceStart, value: T("hist.patterns.of", item.count, tally.base), chevron: false)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(item.symptom.standaloneTitle + ", " + T("hist.patterns.in", item.count, tally.base))
                }
            }
            .padding(.top, 18)
            NoteText(tally.items.isEmpty ? T("hist.patterns.none") : T("hist.tally.missing")).padding(.top, 14).ruled()
        }
    }
}

private struct TablePage: View {
    let rows: [CycleReport.Row]
    let today: Date

    var body: some View {
        SubPage(T("report.cycles")) {
            HistoryLedger(rows: rows, today: today).padding(.top, 18)
        }
    }
}

/// Fünf Zeichen in einer Zeile: Blatt = notiert, Punkt = nicht notiert.
private struct PatternMarks: View {
    let marks: [Bool]

    var body: some View {
        Canvas { context, _ in
            for (index, isNoted) in marks.enumerated() {
                let x = CGFloat(index) * 21
                if isNoted {
                    context.leaf(CGPoint(x: x + 1, y: 14), degrees: -32, length: 19)
                } else {
                    context.dot(CGPoint(x: x + 9, y: 10), 2.5, color: Palette.stemSoft)
                }
            }
        }
        .frame(width: CGFloat(max(1, marks.count)) * 21, height: 20)
        .accessibilityHidden(true)
    }
}

/// Die Spitzen der letzten Stiele: oben die Blüte der Periode, am Stiel ein Blatt an dem Tag davor, an dem die Beschwerde
/// notiert war (nil = nicht notiert).
struct PatternPicture: View {
    let days: [Int?]
    var labels: [String] = []
    /// Eigene Form jeder Blüte; ohne Angabe nach der Stelle in der Reihe.
    var seeds: [Int] = []
    /// Punkte je Tag.
    var pitch: CGFloat = 23
    var radius: CGFloat = 24

    var body: some View {
        Canvas { context, size in draw(context, size) }
            .frame(height: radius + 4 + pitch * 6 + (labels.isEmpty ? 4 : 28))
            .frame(maxWidth: .infinity)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityHidden(true)
    }

    private func draw(_ c: GraphicsContext, _ size: CGSize) {
        let column = (size.width - 2 * Metrics.gutter) / CGFloat(max(1, days.count))
        let top = radius + 2, base = top + pitch * 6
        for (index, before) in days.enumerated() {
            let x = Metrics.gutter + column * (CGFloat(index) + 0.5) - 6
            c.stem(from: CGPoint(x: x, y: base), to: CGPoint(x: x, y: top + radius + 6))
            c.bloom(CGPoint(x: x, y: top), radius, seed: index < seeds.count ? seeds[index] : index)
            if let before {
                let y = top + radius + (CGFloat(before) - 0.2) * pitch * 0.88
                c.leaf(CGPoint(x: x, y: min(y, base - 4)), degrees: -28, length: min(40, column - 26))
            }
            if index < labels.count {
                let label = Text(labels[index]).font(Typo.note).foregroundColor(Palette.mute)
                c.draw(label, at: CGPoint(x: x, y: base + 17), anchor: .center)
            }
        }
    }
}

// MARK: Tabelle

/// Zyklen als Tabelle (neueste oben): Beginn, Zyklus, Periode, Notiz; Summenzeile „Ø“ aus den abgeschlossenen Zyklen.
/// Bei großer Schrift steht jede Zeile auf zwei Zeilen (ohne Spaltenkopf), damit nichts abgeschnitten wird.
struct HistoryLedger: View {
    let rows: [CycleReport.Row]
    let today: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var startColumn: CGFloat = 72
    @ScaledMetric(relativeTo: .body) private var cycleColumn: CGFloat = 76
    @ScaledMetric(relativeTo: .body) private var periodColumn: CGFloat = 52

    private var stacked: Bool { typeSize >= .xxLarge }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !stacked {
                columnHeader
                Hairline()
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                Group {
                    if stacked { stackedRow(row) } else { tableRow(row) }
                }
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .overlay(alignment: .bottom) { if index < rows.count - 1 || sumLine != nil { Hairline() } }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("hist.row.a11y", row.start.dayMonth, cycleText(row), row.periodLength, noteText(row)))
            }
            if let sum = sumLine {
                sumRow(sum)
            }
        }
    }

    private var columnHeader: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            headerText(T("report.col.start")).frame(width: startColumn, alignment: .leading)
            headerText(T("report.col.cycle")).frame(width: cycleColumn, alignment: .leading)
            headerText(T("report.col.period")).frame(width: periodColumn, alignment: .leading)
            headerText(T("entry.note")).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.bottom, 10)
        .accessibilityHidden(true)
    }

    private func headerText(_ s: String) -> some View {
        Text(s).font(Typo.label).foregroundStyle(Palette.mute).lineLimit(1).minimumScaleFactor(0.7)
    }

    private func tableRow(_ row: CycleReport.Row) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(row.start.dayMonthColumn)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: startColumn, alignment: .leading)
            Text(cycleText(row))
                .font(Typo.body)
                .foregroundStyle(row.cycleLength == nil ? Palette.mute : Palette.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: cycleColumn, alignment: .leading)
            Text("\(row.periodLength)")
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .frame(width: periodColumn, alignment: .leading)
            Text(noteText(row))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func stackedRow(_ row: CycleReport.Row) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(row.start.dayMonthColumn + NoBreak.dot + T("report.col.cycle") + " " + cycleText(row))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("report.col.period") + " " + "\(row.periodLength)" + NoBreak.dot + noteText(row))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Ø Zyklus und Ø Periode der abgeschlossenen Zyklen.
    private var sumLine: (cycle: Int, period: Int)? {
        let done = rows.filter { $0.cycleLength != nil }
        guard let summary = CycleSummary.make(completed: CycleMath.counted(done.compactMap(\.cycleLength))) else { return nil }
        let periods = done.map(\.periodLength)
        let avgPeriod = periods.isEmpty ? 0 : Int((Double(periods.reduce(0, +)) / Double(periods.count)).rounded())
        return (summary.average, avgPeriod)
    }

    private func sumRow(_ sum: (cycle: Int, period: Int)) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(verbatim: "Ø")
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.mute)
                .frame(width: stacked ? nil : startColumn, alignment: .leading)
            Text("\(sum.cycle)")
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .frame(width: stacked ? nil : cycleColumn, alignment: .leading)
            Text("\(sum.period)")
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .frame(width: stacked ? nil : periodColumn, alignment: .leading)
            Spacer(minLength: 0)
        }
        .padding(.top, 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("hist.sum.a11y", sum.cycle, sum.period))
    }

    /// „28“ oder „läuft · 24“.
    private func cycleText(_ row: CycleReport.Row) -> String {
        if let l = row.cycleLength { return "\(l)" }
        return T("hist.running.days", CycleMath.days(from: row.start, to: today) + 1)
    }

    /// Erste Notiz im Zyklus, sonst die häufigsten Merkmale, sonst „–“.
    private func noteText(_ row: CycleReport.Row) -> String {
        if !row.note.isEmpty { return row.note }
        let top = row.topSymptoms.prefix(2).map(\.standaloneTitle)
        return top.isEmpty ? "–" : top.joined(separator: ", ")
    }
}

// MARK: Bericht mit Vorschau

/// Bericht teilen (Abstimmung Einbau Nr. 4): erst Zeitraum und Form wählen, dann die Vorschau sehen, was enthalten ist,
/// dann teilen. Letzte 3 Zyklen gratis, alle mit Abo (wie bisher).
struct ReportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    let values: [DayValue]
    @State private var all = false
    @State private var csv = false
    @State private var shared: SharedFile?
    @State private var showsPaywall = false

    /// Gratis: drei abgeschlossene Zyklen und der laufende.
    private var limit: Int? { all ? nil : CycleReport.freeRows }
    private var rows: [CycleReport.Row] { CycleReport.rows(logs: values, limit: limit) }

    /// Tage im gewählten Zeitraum (für die Tabelle).
    private var rangeValues: [DayValue] { CycleReport.values(values, limit: limit) }

    var body: some View {
        NavigationStack {
            FootPage {
                VStack(alignment: .leading, spacing: 28) {
                    choices
                    preview
                    VStack(alignment: .leading, spacing: 10) {
                        NoteText(T("report.private"), font: Typo.note)
                        NoteText(T("report.footer"), font: Typo.note)
                    }
                }
                .padding(.horizontal, Metrics.gutter)
                .padding(.top, 8)
            } foot: {
                shareButton
            }
            .navigationTitle(T("hist.report"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { SheetTitle(text: T("hist.report")) }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .sheet(item: $shared, onDismiss: { SharedFile.removeAll() }) { file in
                ShareSheet(items: [file.url]) { completed in
                    if completed { badges.evaluate("report", when: true) }
                }
                .ignoresSafeArea()
                .presentationDetents([.medium, .large])
            }
            // Über dem offenen Blatt kann nur das Blatt selbst etwas zeigen, nicht die Seite darunter.
            .fullScreenCover(isPresented: $showsPaywall) {
                CyclePaywall { showsPaywall = false }
            }
        }
        .limitsLargestType()
    }

    // MARK: Auswahl

    private var choices: some View {
        VStack(alignment: .leading, spacing: 20) {
            choice(T("report.range")) {
                Chip(title: T("report.range.3"), isOn: !all) { all = false }
                Chip(title: T("report.range.all"), isOn: all) {
                    if core.purchases.hasAccess { all = true } else { showsPaywall = true }
                }
            }
            choice(T("report.format")) {
                Chip(title: T("report.format.pdf"), isOn: !csv) { csv = false }
                Chip(title: T("report.format.csv"), isOn: csv) { csv = true }
            }
        }
    }

    private func choice<Chips: View>(_ title: String, @ViewBuilder chips: () -> Chips) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title)
            FlowRows(spacing: 8) { chips() }
        }
    }

    // MARK: Vorschau

    private var preview: some View {
        let shown = rows
        return VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("report.preview"))
            NoteText(previewSummary(csv: csv, days: rangeValues.count, cycles: shown.filter { $0.cycleLength != nil }.count))
                .padding(.vertical, 10)
            ForEach(Array(shown.prefix(12).enumerated()), id: \.offset) { _, row in
                RuledRow(yearDay(row.start)) { Text(rowText(row)) }
            }
            if shown.count > 12 {
                NoteText(shown.count - 12 == 1 ? T("report.preview.more.one") : T("report.preview.more", shown.count - 12), font: Typo.note)
                    .padding(.vertical, 8)
                    .ruled()
            }
        }
    }

    /// Satz über dem Vorschau-Inhalt, mit Einzahl für genau einen Tag oder Zyklus (Prüfung Zugang 2: „1 Zyklen“).
    private func previewSummary(csv: Bool, days: Int, cycles: Int) -> String {
        if csv { return days == 1 ? T("report.preview.csv.one") : T("report.preview.csv", days) }
        if cycles == 0 { return T("report.preview.pdf.none") }
        return cycles == 1 ? T("report.preview.pdf.one") : T("report.preview.pdf", cycles)
    }

    private func yearDay(_ d: Date) -> String {
        CycleReport.fullDate(d)
    }

    private func rowText(_ row: CycleReport.Row) -> String {
        let cycle = row.cycleLength.map { T("hist.days", $0) } ?? T("report.running")
        return T("report.preview.row", cycle, row.periodLength)
    }

    // MARK: Teilen

    /// Die Datei entsteht erst beim Tippen und wird nach dem Teilen gelöscht.
    private var shareButton: some View {
        Button {
            if csv {
                shared = SharedFile.make(Data(CycleReport.csv(logs: rangeValues).utf8), name: T("report.file.csv"))
            } else {
                shared = SharedFile.make(CycleReport.pdf(logs: values, limit: limit), name: T("report.file.pdf"))
            }
        } label: {
            Text(csv ? T("report.share.csv") : T("report.share.pdf"))
        }
        .buttonStyle(PillStyle())
    }
}
