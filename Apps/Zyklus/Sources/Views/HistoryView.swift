import SwiftUI
import SwiftData
import PhotoCore
#if DEBUG
import PDFKit
#endif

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
    #if DEBUG
    @State private var showPDF = false
    #endif
    @State private var chosen: Date?
    /// Offene Unterseiten. `-shotPage patterns` öffnet die Muster für Bildschirmfotos.
    @State private var path: [HistoryPage] = HistoryView.shotPath

    /// Zahl der abgeschlossenen Zyklen in der Übersicht (dazu der laufende), ohne Abo.
    static let shownCycles = HistoryText.shownRows - 1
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
        let facts = store.facts
        let spans = store.spans(logs)
        let allRows = CycleReport.rows(logs: values, limit: nil, facts: facts)
        let rows = Array(allRows.prefix(HistoryText.shownRows))
        let bars = Array(CycleBar.make(rows: rows, today: store.today).reversed())
        let hasCycle = bars.contains { !$0.isRunning }
        return NavigationStack(path: $path) {
            FootPage {
                if hasCycle {
                    summary(rows)
                    bed(bars, rows)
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
                case .table: TablePage(rows: allRows, today: store.today)
                }
            }
            .sheet(isPresented: $showReport) { ReportSheet(values: values, facts: facts) }
            .sheet(isPresented: $pickFirst) { FirstPeriodPicker() }
            #if DEBUG
            .fullScreenCover(isPresented: $showPDF) { ShotPDF(data: CycleReport.pdf(logs: values, limit: nil, facts: facts)) }
            #endif
        }
        .tint(Palette.ink)
        .onAppear {
            #if DEBUG
            // Bildschirmfotos: der Bericht mit seiner Vorschau oder das fertige PDF.
            if DemoData.isRequested, UserDefaults.standard.string(forKey: "shotOpen") == "pdf" { showPDF = true }
            if DemoData.isRequested, UserDefaults.standard.string(forKey: "shotOpen") == "report" { showReport = true }
            #endif
        }
        .onChange(of: path, initial: true) { _, path in
            if path.isEmpty { store.deepTabs.remove("history") } else { store.deepTabs.insert("history") }
        }
    }

    // MARK: Kopf

    @ViewBuilder private func summary(_ rows: [CycleReport.Row]) -> some View {
        let lengths = CycleReport.countedLengths(rows)
        if let s = CycleSummary.make(completed: lengths) {
            VStack(alignment: .leading, spacing: 0) {
                NoteText(s.count == 1 ? T("hist.head.label.one") : T("hist.head.label"), font: Typo.body)
                BigNumber(TodayHead.range(s.shortest, s.longest), unit: T("unit.days"), size: 60)
                    .accessibilityLabel(s.shortest == s.longest ? T("hist.days", s.longest) : T("report.rangeDays", s.shortest, s.longest))
                NoteText(HistoryText.detail(s, running: runningDays(rows)), font: Typo.body)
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

    /// Unter dem Bild steht genau ein Absatz: der angetippte Zyklus, sonst der Hinweis, sonst was die Zahlen heißen.
    @ViewBuilder private func bed(_ bars: [CycleBar], _ rows: [CycleReport.Row]) -> some View {
        BedView(bars: bars, average: CycleBar.mean(CycleReport.countedLengths(rows)), chosen: $chosen)
            .padding(.top, 10)
        VStack(alignment: .leading, spacing: 10) {
            if let bar = bars.first(where: { $0.start == chosen }) {
                hintText(HistoryText.bar(bar))
                if let gap = HistoryText.openGaps(bars, chosen: chosen).first { answers(gap) }
                if bar.isConfirmed, let next = bar.next {
                    LinkButton(title: T("hist.gap.undo")) { store.confirmCycle(from: bar.start, to: next, false) }
                }
            } else if let hint = HistoryText.hint(rows, bars: bars) {
                hintText(hint.text)
                if let gap = hint.gap { answers(gap) }
            } else {
                NoteText(T("hist.caption"), font: Typo.note)
            }
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 6)
        .padding(.bottom, 18)
    }

    private func hintText(_ text: String) -> some View {
        Text(text)
            .font(Typo.label)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Vielleicht fehlt hier eine Periode: im Kalender nachtragen (er öffnet sich dort zum Ändern) oder sagen, dass es stimmt.
    @ViewBuilder private func answers(_ bar: CycleBar) -> some View {
        if let next = bar.next {
            AnswerPair(first: T("hist.hint.add"), second: T("hist.hint.right")) {
                store.calendarMonth = CycleMath.add(bar.length / 2, to: bar.start)
                store.tab = "calendar"
            } onSecond: {
                store.confirmCycle(from: bar.start, to: next)
                Haptics.success()
            }
        }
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
    /// Sechs abgeschlossene Zyklen und der laufende.
    static let shownRows = 7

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

    /// Rat zur Ärztin, unabhängig vom Schwanken: zwei Zyklen unter 21 oder über 35 Tagen, oder eine der letzten drei
    /// Blutungen über 7 Tagen. `periods`: neueste zuerst.
    /// `suspected`: weitere Längen, die nicht im Durchschnitt zählen; sie rechnen hier mit. `isUnsure`: Darunter kann eine
    /// Länge sein, in der ein Eintrag fehlt.
    static func advice(lengths: [Int], suspected: [Int] = [], isUnsure: Bool = false, periods: [Int]) -> [String] {
        var result: [String] = []
        // Bei schwankenden Zyklen steht der Rat schon im Satz dazu (`note`), aber nur aus den gezählten Längen.
        let varies = (lengths.max() ?? 0) - (lengths.min() ?? 0) > 7
        if isUnsure || !varies, (lengths + suspected).filter({ $0 < 21 || $0 > 35 }).count >= 2 {
            result.append(T(isUnsure ? "hist.length.note.unsure" : "hist.length.note"))
        }
        if periods.prefix(3).contains(where: { $0 > 7 }) { result.append(T("hist.bleeding.note")) }
        return result
    }

    /// Rat aus allen abgeschlossenen Zyklen ohne positiven Test. Was die App nur vermutet, darf ihn nicht verschweigen.
    /// Bei der Blutung zählen alle eingetragenen Tage, auch ohne bekanntes Ende: Kürzer war sie nicht.
    static func advice(_ rows: [CycleReport.Row]) -> [String] {
        let done = rows.filter { $0.cycleLength != nil && $0.judged != .positiveTest }
        return advice(lengths: CycleReport.countedLengths(rows), suspected: done.filter { !$0.isCounted }.compactMap(\.cycleLength),
                      isUnsure: done.contains { !$0.isConfirmed && ($0.cycleLength ?? 0) > CycleMath.gapThreshold },
                      periods: rows.map(\.periodLength))
    }

    /// Abstände, zu denen „Periode nachtragen“ und „Der Abstand stimmt“ stehen: der angetippte, sonst jede Lücke und die
    /// letzten beiden langen, die unbestätigt mitzählen (mehr davon erst beim Antippen).
    static func openGaps(_ bars: [CycleBar], chosen: Date?) -> [CycleBar] {
        if let chosen { return bars.filter { $0.start == chosen && ($0.isGap || $0.isUnconfirmedLong) } }
        let long = Set(bars.filter(\.isUnconfirmedLong).suffix(2).map(\.start))
        return bars.filter { $0.isGap || long.contains($0.start) }
    }

    /// „Ø 40“ an der Linie im Bild, gerundet wie im Kopf der Seite.
    static func averageLabel(_ average: Double) -> String { "Ø\u{00A0}\(Int(average.rounded()))" }

    /// Der eine Hinweis unter dem Bild. `gap`: der Zyklus, um den es geht, mit „Nachtragen“ und „Stimmt so“.
    struct Hint: Equatable {
        var text: String
        var gap: CycleBar?
    }

    /// Fehlt vielleicht eine Periode, fragt der Hinweis danach (der jüngste Zyklus zuerst, nach der Antwort der nächste) und
    /// nennt den Rat zur Ärztin genau einmal. Sonst steht hier, was zu den Zyklen zu sagen ist; nil, wenn nichts auffällt.
    static func hint(_ rows: [CycleReport.Row], bars: [CycleBar]) -> Hint? {
        let advice = self.advice(rows)
        if let gap = openGaps(bars, chosen: nil).max(by: { $0.start < $1.start }) {
            var parts = [T(gap.isGap ? "hist.hint.gap" : "hist.hint.long", NoBreak.all(gap.start.dayMonth), gap.length)]
            let lengths = rows.filter { $0.judged != .positiveTest }.compactMap(\.cycleLength)
            if lengths.filter({ $0 < 21 || $0 > 35 }).count >= 2 { parts.append(T("hist.hint.doctor")) }
            parts += advice.filter { $0 == T("hist.bleeding.note") }
            return Hint(text: parts.joined(separator: " "), gap: gap)
        }
        let note = CycleSummary.make(completed: CycleReport.countedLengths(rows)).flatMap { self.note($0) }
        let parts = [note].compactMap { $0 } + advice
        return parts.isEmpty ? nil : Hint(text: parts.joined(separator: " "))
    }

    static func bar(_ bar: CycleBar) -> String {
        if bar.isRunning {
            return bar.isLengthUnknown ? T("hist.bar.start.running", bar.start.dayMonth, bar.length)
                                   : T("hist.bar.a11y.running", bar.start.dayMonth, bar.length, bar.periodLength)
        }
        let text = bar.isLengthUnknown ? T("hist.bar.start", bar.start.dayMonth, bar.length)
                                   : T("hist.bar.a11y", bar.start.dayMonth, bar.length, bar.periodLength)
        switch bar.verdict {
        case .looksMissing: return text + ". " + T("hist.gap")
        case .tooShort, .positiveTest: return text + ". " + T("hist.notCounted")
        case .counts:
            if bar.isUnconfirmedLong { return text + ". " + T("hist.gap.counted") }
            return bar.isConfirmed ? text + ". " + T("hist.gap.confirmed") : text
        }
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
    /// Rechts neben den Stielen steht der Durchschnitt an seiner Linie; so trifft er nie eine Zahl.
    private static let averageRoom: CGFloat = 40

    private var room: CGFloat { average == nil ? 0 : Self.averageRoom }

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
            .padding(.trailing, room)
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
        let column = (size.width - 2 * Metrics.gutter - room) / CGFloat(max(1, stems.count))
        if let average {
            var line = Path()
            let y = base - scale.height(average)
            line.move(to: CGPoint(x: Metrics.gutter, y: y))
            line.addLine(to: CGPoint(x: size.width - Metrics.gutter - room + 2, y: y))
            c.stroke(line, with: .color(Palette.stem), style: StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [1, 6]))
            c.draw(Text(verbatim: HistoryText.averageLabel(average)).font(Typo.note).foregroundColor(Palette.mute),
                   at: CGPoint(x: size.width - Metrics.gutter, y: y), anchor: .trailing)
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
            let number = c.resolve(Text(verbatim: "\(stem.days)")
                .font(isStrong ? Typo.section : .system(.title3, design: .default, weight: .regular))
                .foregroundColor(stem.isExample ? Palette.mute : Palette.ink))
            let place = CGPoint(x: x, y: y - (stem.isRunning ? 25 : radius + 17))
            // Die Linie des Durchschnitts bleibt von der Zahl weg.
            let box = number.measure(in: CGSize(width: 200, height: 60))
            c.fill(Path(CGRect(x: place.x - box.width / 2 - 4, y: place.y - box.height / 2, width: box.width + 8, height: box.height)),
                   with: .color(Palette.bg))
            c.draw(number, at: place, anchor: .center)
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
                NoteText(T(model.wellbeing.isEmpty ? "hist.tally.none" : "hist.tally.noComplaints"), font: Typo.body).padding(.vertical, 18)
            }
            if !model.wellbeing.isEmpty {
                SectionTitle(T("report.col.wellbeing")).padding(.top, 18).padding(.bottom, 8)
                ForEach(model.wellbeing) { row in patternRow(row, model) }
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
                ForEach(tally.items) { item in row(item, tally.base) }
                if !tally.wellbeing.isEmpty {
                    SectionTitle(T("report.col.wellbeing")).padding(.top, 18).padding(.bottom, 8)
                    ForEach(tally.wellbeing) { item in row(item, tally.base) }
                }
            }
            .padding(.top, 18)
            NoteText(tally.items.isEmpty && tally.wellbeing.isEmpty ? T("hist.patterns.none") : T("hist.tally.missing")).padding(.top, 14).ruled()
        }
    }

    private func row(_ item: SymptomTally.Item, _ base: Int) -> some View {
        RowLabel(title: item.symptom.standaloneTitle.sentenceStart, value: T("hist.patterns.of", item.count, base), chevron: false)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(item.symptom.standaloneTitle + ", " + T("hist.patterns.in", item.count, base))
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

/// Zyklen als Tabelle (neueste oben): Beginn, Zyklus, Periode, Beschwerden; Summenzeile „Ø“ aus den abgeschlossenen Zyklen.
/// Bei großer Schrift steht jede Zeile auf zwei Zeilen (ohne Spaltenkopf), damit nichts abgeschnitten wird.
struct HistoryLedger: View {
    let rows: [CycleReport.Row]
    let today: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var startColumn: CGFloat = 66
    @ScaledMetric(relativeTo: .body) private var cycleColumn: CGFloat = 80
    @ScaledMetric(relativeTo: .body) private var periodColumn: CGFloat = 66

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
                .accessibilityLabel(row.isLengthUnknown
                    ? T("hist.row.a11y.start", row.start.dayMonth, cycleText(row), row.symptomText)
                    : T("hist.row.a11y", row.start.dayMonth, cycleText(row), row.periodLength, row.symptomText))
            }
            if let sum = sumLine {
                sumRow(sum)
            }
            ForEach(CycleReport.notes(rows), id: \.self) { NoteText($0).padding(.top, 14) }
            // Sagen, wo sich die Dauer nennen oder ändern lässt.
            if rows.contains(where: { $0.isLengthUnknown || $0.isOldEnd }) { NoteText(T("hist.length.change")).padding(.top, 14) }
        }
    }

    private var columnHeader: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            headerText(T("report.col.start")).frame(width: startColumn, alignment: .leading)
            headerText(T("report.col.cycle")).frame(width: cycleColumn, alignment: .leading)
            headerText(T("report.col.period")).frame(width: periodColumn, alignment: .leading)
            headerText(T("hist.col.symptoms")).frame(maxWidth: .infinity, alignment: .leading)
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
            Text(periodText(row))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .frame(width: periodColumn, alignment: .leading)
            Text(row.symptomText)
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
            Text(T("report.col.period") + " " + periodText(row) + NoBreak.dot + row.symptomText)
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Ø Zyklus und Ø Periode der abgeschlossenen Zyklen.
    private var sumLine: CycleReport.Sum? { CycleReport.sum(rows) }

    private func sumRow(_ sum: CycleReport.Sum) -> some View {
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
            Text(sum.period.map { "\($0)" } ?? "–")
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .frame(width: stacked ? nil : periodColumn, alignment: .leading)
            Spacer(minLength: 0)
        }
        .padding(.top, 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sum.period.map { T("hist.sum.a11y", sum.cycle, $0) } ?? T("hist.sum.a11y.start", sum.cycle))
    }

    private func periodText(_ row: CycleReport.Row) -> String { row.periodText }

    /// „28“, „56 *“ (zählt nicht im Durchschnitt) oder „läuft · 24“.
    private func cycleText(_ row: CycleReport.Row) -> String {
        if let text = row.cycleText { return text }
        return T("hist.running.days", CycleMath.days(from: row.start, to: today) + 1)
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
    let facts: CycleFacts
    @State private var all = false
    @State private var csv = false
    @State private var shared: SharedFile?
    @State private var shareFailed = false
    @State private var showsPaywall = false

    /// Gratis: drei abgeschlossene Zyklen und der laufende.
    private var limit: Int? { all ? nil : CycleReport.freeRows }
    /// Dieselben Angaben, aus denen das PDF entsteht.
    private var content: CycleReport.Content { CycleReport.content(logs: values, limit: limit, facts: facts) }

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
                .padding(.top, 20)
            } foot: {
                if shareFailed { NoteText(T("file.failed"), font: Typo.note) }
                shareButton
            }
            .coversTitleBar()
            .navigationTitle(T("hist.report"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { SheetTitle(text: T("hist.report")).padding(.leading, 4) }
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
        let content = self.content
        return VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("report.preview"))
            NoteText(csv ? csvSummary(rangeValues.count) : T("report.preview.noNotes"))
                .padding(.vertical, 10)
            if !csv {
                if let span = content.span { PreviewRow(title: T("report.range"), value: span) }
                ForEach(content.figures, id: \.label) { pair in
                    PreviewRow(title: pair.label, value: pair.value)
                }
                if !content.common.isEmpty {
                    SectionTitle(T("report.col.symptoms")).padding(.top, 22).padding(.bottom, 10)
                    ForEach(content.common, id: \.label) { pair in
                        PreviewRow(title: pair.label, value: pair.value)
                    }
                }
                SectionTitle(T("report.cycles")).padding(.top, 22).padding(.bottom, 10)
                ForEach(Array(content.lines.prefix(Self.previewLines).enumerated()), id: \.offset) { _, line in
                    PreviewRow(title: line.start, value: line.lengths, detail: line.noted, isStrong: true)
                }
                more(content.lines.count, "report.preview.more", "report.preview.more.one")
                ForEach(content.notes, id: \.self) { NoteText($0, font: Typo.note).padding(.vertical, 8).ruled() }
                if !content.temperatures.isEmpty {
                    SectionTitle(T("report.temps")).padding(.top, 18).padding(.bottom, 10)
                    ForEach(content.temperatures.prefix(Self.previewLines), id: \.label) { pair in
                        PreviewRow(title: pair.label, value: pair.value)
                    }
                    more(content.temperatures.count, "report.preview.moreDays", "report.preview.moreDays.one")
                }
            }
        }
    }

    private static let previewLines = 12

    /// „… und 5 weitere Zyklen“.
    @ViewBuilder private func more(_ count: Int, _ many: String, _ one: String) -> some View {
        let rest = count - Self.previewLines
        if rest > 0 {
            NoteText(rest == 1 ? T(one) : T(many, rest), font: Typo.note)
                .padding(.vertical, 8)
                .ruled()
        }
    }

    /// Was die Tabelle enthält, mit Einzahl für genau einen Tag.
    private func csvSummary(_ days: Int) -> String {
        days == 1 ? T("report.preview.csv.one") : T("report.preview.csv", days)
    }

    // MARK: Teilen

    /// Die Datei entsteht erst beim Tippen und wird nach dem Teilen gelöscht.
    private var shareButton: some View {
        Button {
            if csv {
                shared = SharedFile.make(Data(TableRegion.adapted(CycleReport.csv(logs: rangeValues, facts: facts)).utf8), name: T("report.file.csv"))
            } else {
                shared = SharedFile.make(CycleReport.pdf(content), name: T("report.file.pdf"))
            }
            shareFailed = shared == nil
        } label: {
            Text(csv ? T("report.share.csv") : T("report.share.pdf"))
        }
        .buttonStyle(PillStyle())
    }
}

/// Zeile der Vorschau: links der Name, rechts der Wert, darunter über die volle Breite, was notiert war. Passt beides nicht
/// nebeneinander, steht der Wert unter dem Namen. Kein Wort wird getrennt.
private struct PreviewRow: View {
    let title: String
    let value: String
    var detail: [String] = []
    var isStrong = false

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    name.lineLimit(1)
                    Spacer(minLength: 0)
                    figure.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    name
                    figure
                }
            }
            if !detail.isEmpty {
                // Jede Angabe bleibt ganz: Als ein Text trennte das iPhone lange Wörter am Zeilenende.
                FlowRows(spacing: 4, lineSpacing: 2) {
                    ForEach(Array(detail.enumerated()), id: \.offset) { _, part in
                        Text(part).font(Typo.label).foregroundStyle(Palette.mute).lineLimit(1).minimumScaleFactor(0.6)
                    }
                }
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .ruled()
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text(CycleReport.plain(title))
            .font(isStrong ? Typo.bodyStrong : Typo.label)
            .foregroundStyle(isStrong ? Palette.ink : Palette.mute)
    }

    private var figure: some View { Text(value).font(Typo.body).foregroundStyle(Palette.ink) }
}

#if DEBUG
/// Nur für Bildschirmfotos (`-shotOpen pdf`): die erste Seite des Berichts, wie sie geteilt wird.
private struct ShotPDF: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.document = PDFDocument(data: data)
        view.displayMode = .singlePage
        view.autoScales = true
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {}
}
#endif
