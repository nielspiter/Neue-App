import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf (Entwurfssatz 2, Verlauf-2 „Rapport mit Strichliste“): ein Satz in Worten statt Kacheln, alle Zyklen bündig
/// ab Tag 1 mit eingezeichneter üblicher Spanne, Strichliste der Beschwerden (Muster mit Abo), Bericht als Abrisszettel.
struct HistoryView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var showReport = false

    private var values: [DayValue] { logs.map(\.value) }
    private var spans: [PeriodSpan] { Diary.periodSpans(logs) }
    /// Zahl der Zyklen im Raster.
    static let shownCycles = 6

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    if spans.count < 2 {
                        headline(kicker: T("tab.history"), title: T("hist.empty.title"), body: T("hist.empty.body"))
                    } else {
                        summary
                        CycleMatrix(rows: CycleReport.rows(logs: values, limit: Self.shownCycles),
                                    usual: usualRange, showFertile: CycleSettings.load().showFertile && FertileWindow.enabled)
                        if core.purchases.hasAccess { patterns } else { patternsLocked }
                    }
                    reportTicket
                }
                .padding(.horizontal, 18)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
            }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showReport) { ReportSheet(values: values) }
        }
    }

    // MARK: Satz in Worten

    private func headline(kicker: String, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Kicker(text: kicker)
            Text(title)
                .font(Typo.title)
                .foregroundStyle(Palette.ink)
                .lineLimit(3)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            Text(body)
                .font(Typo.lead)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Übliche Spanne der abgeschlossenen Zyklen (kürzester bis längster der gezeigten).
    private var usualRange: ClosedRange<Int>? {
        let lengths = Array(CycleMath.cycleLengths(spans).suffix(Self.shownCycles))
        guard let lo = lengths.min(), let hi = lengths.max() else { return nil }
        return lo...hi
    }

    /// „Regelmäßig.“ nur, wenn die Zyklen um höchstens 7 Tage schwanken (wie `CycleStats.isIrregular`); sonst ehrlich
    /// „Schwankend.“ mit beruhigendem Hinweis. Ein einziger Zyklus ergibt noch kein Urteil.
    private var summary: some View {
        let recent = Array(spans.suffix(Self.shownCycles + 1))
        let s = CycleMath.stats(recent)
        let count = s.cycleLengths.count
        let avgPeriod = s.averagePeriod.map { $0.oneDecimal } ?? "–"
        let title: String
        var text: String
        if count == 0 {
            title = T("hist.empty.title")
            text = T("hist.empty.body")
        } else if count == 1, let only = s.cycleLengths.first {
            title = T("hist.headline.first")
            text = T("hist.summary.first", only, s.periodLengths.first ?? 0)
        } else {
            let lo = s.cycleLengths.min() ?? 0, hi = s.cycleLengths.max() ?? 0
            let avg = s.averageCycle.map { $0.oneDecimal } ?? "–"
            title = s.isIrregular ? T("hist.headline.varying") : T("hist.headline.regular")
            text = T("hist.summary", lo, hi, avg, avgPeriod)
            if s.isIrregular { text += " " + T("hist.varying.note") }
        }
        return headline(kicker: T("hist.kicker", max(count, 1)), title: title, body: text)
    }

    // MARK: Strichliste

    /// Wie oft ein Merkmal in den Tagen vor bzw. während der Periode notiert wurde, gezählt je Zyklus.
    struct TallyItem: Identifiable {
        let symptom: Symptom
        let count: Int
        var id: String { symptom.rawValue }
    }

    private func tally(before: Bool) -> (items: [TallyItem], cycles: Int) {
        let shown = Array(spans.suffix(Self.shownCycles))
        var counts: [Symptom: Int] = [:]
        for span in shown {
            let from = before ? CycleMath.add(-Self.daysBefore, to: span.start) : span.start
            let to = before ? CycleMath.add(-1, to: span.start) : span.end
            var seen = Set<Symptom>()
            for v in values where v.day >= from && v.day <= to { seen.formUnion(v.symptoms) }
            for sym in seen { counts[sym, default: 0] += 1 }
        }
        let sorted = counts.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rawValue < $1.key.rawValue }
        let items = sorted.prefix(4).map { TallyItem(symptom: $0.key, count: $0.value) }
        return (Array(items), shown.count)
    }

    static let daysBefore = 5

    private var patterns: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.section) {
            tallyList(title: T("hist.tally", Self.daysBefore), empty: T("hist.tally.none"), data: tally(before: true))
            tallyList(title: T("hist.patterns"), empty: T("hist.patterns.none"), data: tally(before: false))
        }
    }

    private func tallyList(title: String, empty: String, data: (items: [TallyItem], cycles: Int)) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(text: title).padding(.bottom, 6)
            Rule(weight: 2)
            if data.items.isEmpty {
                Text(empty)
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .padding(.vertical, 10)
            }
            ForEach(data.items) { item in
                HStack(spacing: 12) {
                    Text(item.symptom.title)
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    TallyMarks(count: item.count)
                    Text(T("hist.tally.count", item.count, data.cycles))
                        .font(Typo.bodyStrong)
                        .foregroundStyle(Palette.ink)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(minHeight: 44)
                .overlay(alignment: .bottom) { Rule() }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(item.symptom.title + ", " + T("hist.tally.count", item.count, data.cycles))
            }
        }
    }

    private var patternsLocked: some View {
        Button { core.isPaywallPresented = true } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("hist.patterns")).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
                Text(T("hist.patterns.locked")).font(Typo.note).foregroundStyle(Palette.mute)
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .overlay(alignment: .trailing) {
                Text(verbatim: "›").font(Typo.bodyStrong).foregroundStyle(Palette.mute)
            }
            .overlay(alignment: .top) { Rule(weight: 2) }
            .overlay(alignment: .bottom) { Rule() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Bericht als Abrisszettel

    private var reportTicket: some View {
        Button { showReport = true } label: {
            HStack(spacing: 8) {
                Text(T("hist.report"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Text(verbatim: "PDF →").font(Typo.label).foregroundStyle(Palette.mute)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(TearOffBackground())
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(spans.isEmpty)
        .opacity(spans.isEmpty ? 0.45 : 1)
    }
}

/// Alle Zyklen bündig ab Tag 1 (neueste oben): Periode gefüllt, fruchtbar (geschätzt) blau, Eisprung senf,
/// laufender Zyklus gestrichelt bis zur üblichen Länge; dazu die übliche Spanne als gestrichelte Linien.
struct CycleMatrix: View {
    let rows: [CycleReport.Row]
    let usual: ClosedRange<Int>?
    let showFertile: Bool
    @ScaledMetric(relativeTo: .footnote) private var rowHeight: CGFloat = 30
    @ScaledMetric(relativeTo: .footnote) private var dateColumn: CGFloat = 66
    @ScaledMetric(relativeTo: .title2) private var numberColumn: CGFloat = 52
    let headroom: CGFloat = 22

    private var scale: Int {
        let longest: Int = rows.compactMap(\.cycleLength).max() ?? 32
        let usualEnd: Int = (usual?.upperBound ?? 0) + 2
        let running: Int = rows.map { runningDays($0) }.max() ?? 0
        return min(70, max(32, longest, usualEnd, running))
    }

    private func runningDays(_ r: CycleReport.Row) -> Int {
        r.cycleLength == nil ? CycleMath.days(from: r.start, to: .now) + 1 : 0
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, r in
                    Text(r.start.dayMonth)
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: dateColumn, height: rowHeight, alignment: .leading)
                }
            }
            .padding(.top, headroom)
            Canvas { context, size in
                draw(context, size: size)
            }
            .frame(height: headroom + rowHeight * CGFloat(rows.count))
            VStack(alignment: .trailing, spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, r in
                    numberCell(r)
                        .frame(width: numberColumn, height: rowHeight, alignment: .trailing)
                }
            }
            .padding(.top, headroom)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    @ViewBuilder private func numberCell(_ r: CycleReport.Row) -> some View {
        if let l = r.cycleLength {
            Text("\(l)")
                .font(Typo.figure)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        } else {
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(runningDays(r))")
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.mute)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(T("hist.running"))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
    }

    private var accessibilityText: String {
        var parts: [String] = []
        if let usual { parts.append(T("hist.usual", usual.lowerBound, usual.upperBound)) }
        for r in rows {
            parts.append(r.start.dayMonth + ": " + (r.cycleLength.map { T("hist.days", $0) } ?? T("hist.running")))
        }
        return parts.joined(separator: "; ")
    }

    private func draw(_ context: GraphicsContext, size: CGSize) {
        let n = scale
        let unit = size.width / CGFloat(n)
        let cell = max(1, unit - 1)
        let barHeight = min(16, rowHeight * 0.55)
        for (i, r) in rows.enumerated() {
            let y = headroom + CGFloat(i) * rowHeight + (rowHeight - barHeight) / 2
            let done = r.cycleLength
            let length = done ?? runningDays(r)
            let ovulation = done.map { $0 - CycleMath.lutealDays }
            for d in 1...n {
                let rect = CGRect(x: CGFloat(d - 1) * unit, y: y, width: cell, height: barHeight)
                if d <= r.periodLength {
                    context.fill(Path(rect), with: .color(Palette.stamp))
                } else if d <= length {
                    if showFertile, let o = ovulation, d == o {
                        context.fill(Path(rect), with: .color(Palette.mustard))
                    } else if showFertile, let o = ovulation, d >= o - CycleMath.fertileBefore, d <= o + CycleMath.fertileAfter {
                        context.fill(Path(rect), with: .color(Palette.pencil))
                    } else {
                        context.fill(Path(rect), with: .color(Palette.quiet))
                    }
                } else if done == nil, let usual, d <= usual.upperBound {
                    context.stroke(Path(rect.insetBy(dx: 0.5, dy: 0.5)), with: .color(Palette.mute),
                                   style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                }
            }
        }
        if let usual {
            let x1 = CGFloat(usual.lowerBound - 1) * unit
            let x2 = CGFloat(usual.upperBound) * unit
            var lines = Path()
            lines.move(to: CGPoint(x: x1, y: headroom - 4))
            lines.addLine(to: CGPoint(x: x1, y: size.height))
            lines.move(to: CGPoint(x: x2, y: headroom - 4))
            lines.addLine(to: CGPoint(x: x2, y: size.height))
            context.stroke(lines, with: .color(Palette.ink), style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
            context.draw(Text(T("hist.usual", usual.lowerBound, usual.upperBound)).font(Typo.kicker).foregroundColor(Palette.ink),
                         at: CGPoint(x: min(x2, size.width), y: 0), anchor: .topTrailing)
        }
    }
}

/// Bericht teilen: letzte 3 Zyklen gratis, alle mit Abo; PDF oder CSV.
struct ReportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    let values: [DayValue]
    @State private var all = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("report.range"), selection: $all) {
                        Text(T("report.range.3")).tag(false)
                        Text(T("report.range.all")).tag(true)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: all) { _, wantsAll in
                        if wantsAll, !core.purchases.hasAccess { all = false; core.isPaywallPresented = true }
                    }
                } footer: { Text(T("report.footer")).font(Typo.note) }
                Section {
                    ShareLink(item: CycleReport.file(CycleReport.pdf(logs: values, limit: all ? nil : 3), name: T("report.file.pdf"))) {
                        Label(T("report.share.pdf"), systemImage: "doc.richtext")
                    }
                    .simultaneousGesture(TapGesture().onEnded { badges.evaluate("report", when: true) })
                    ShareLink(item: CycleReport.file(Data(CycleReport.csv(logs: values).utf8), name: T("report.file.csv"))) {
                        Label(T("report.share.csv"), systemImage: "tablecells")
                    }
                } footer: { Text(T("report.private")).font(Typo.note) }
            }
            .navigationTitle(T("hist.report"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }
}
