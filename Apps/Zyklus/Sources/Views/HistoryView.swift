import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf (Entwurfssatz 2, Verlauf-4 „Kontobuch-Tabelle“, Abstimmung Einbau Nr. 4): oben ein Satz mit Schnitt und
/// Spanne nur aus abgeschlossenen Zyklen, darunter die Zyklen als Tabelle wie in einem Kontobuch (Beginn, Zyklus,
/// Periode, Notiz) mit Summenzeile, darunter die aufklappbare Strichliste (Muster mit Abo). Der Bericht steht als
/// Textknopf oben rechts und zeigt vor dem Teilen eine Vorschau mit Auswahl.
struct HistoryView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var showReport = false
    @State private var showTally = false

    private var values: [DayValue] { logs.map(\.value) }
    private var spans: [PeriodSpan] { Diary.periodSpans(logs) }
    /// Zahl der abgeschlossenen Zyklen in der Tabelle (dazu der laufende), wie bisher ohne Abo.
    static let shownCycles = 6
    static let daysBefore = 5

    var body: some View {
        let rows = CycleReport.rows(logs: values, limit: Self.shownCycles + 1)
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    header
                    if spans.isEmpty {
                        emptyBlock
                    } else {
                        HistorySummaryLine(rows: rows)
                        HistoryLedger(rows: rows)
                        if core.purchases.hasAccess { tallyBlock } else { patternsLocked }
                    }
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

    // MARK: Kopf mit Bericht-Knopf

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                title
                Spacer(minLength: 8)
                reportButton
            }
            VStack(alignment: .leading, spacing: 4) {
                title
                reportButton
            }
        }
        .padding(.bottom, 4)
        .overlay(alignment: .bottom) { Rule(weight: 2) }
    }

    private var title: some View {
        Text(T("tab.history"))
            .font(Typo.title)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityAddTraits(.isHeader)
    }

    private var reportButton: some View {
        Button { showReport = true } label: {
            Text(verbatim: T("hist.report.short") + " ↗")
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.pencil)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(spans.isEmpty)
        .opacity(spans.isEmpty ? 0.45 : 1)
        .accessibilityLabel(T("hist.report"))
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("hist.empty.title"))
                .font(Typo.figure)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("hist.empty.body"))
                .font(Typo.lead)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Strichliste (aufklappbar)

    private var tallyBlock: some View {
        let shown = Array(spans.suffix(Self.shownCycles))
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(Motion.selectAnimation) { showTally.toggle() }
            } label: {
                HStack(spacing: 8) {
                    Text(T("hist.tally.title"))
                        .font(Typo.bodyStrong)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(verbatim: showTally ? "▾" : "▸")
                        .font(Typo.bodyStrong)
                        .foregroundStyle(Palette.mute)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .overlay(alignment: .top) { Rule(weight: 2) }
            .overlay(alignment: .bottom) { Rule() }
            .accessibilityValue(showTally ? T("hist.tally.open") : T("hist.tally.closed"))
            if showTally {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    HistoryTallyList(title: T("hist.tally.before", Self.daysBefore), empty: T("hist.tally.none"),
                              tally: SymptomTally.make(values: values, periods: shown, before: true, days: Self.daysBefore))
                    HistoryTallyList(title: T("hist.tally.during"), empty: T("hist.patterns.none"),
                              tally: SymptomTally.make(values: values, periods: shown, before: false, days: Self.daysBefore))
                }
                .padding(.top, PremiumMetrics.row)
                .transition(.opacity)
            }
        }
    }

    private var patternsLocked: some View {
        Button { core.isPaywallPresented = true } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("hist.tally.title")).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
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
}

// MARK: Kopfzeile

/// „Ø 28 Tage · Spanne 27–30 Tage · 6 abgeschlossene Zyklen“ – nur abgeschlossene Zyklen; ehrliche Sätze für 0, 1 und
/// wenige Zyklen.
struct HistorySummaryLine: View {
    let rows: [CycleReport.Row]

    var body: some View {
        let summary = CycleSummary.make(completed: rows.compactMap(\.cycleLength))
        return VStack(alignment: .leading, spacing: 6) {
            Text(headline(summary))
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let note = note(summary) {
                Text(note)
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func headline(_ s: CycleSummary?) -> String {
        guard let s else { return T("hist.summary.none") }
        if s.count == 1 { return T("hist.summary.one", s.average) }
        return T("hist.summary.line", s.average, s.shortest, s.longest, s.count)
    }

    private func note(_ s: CycleSummary?) -> String? {
        guard let s else { return nil }
        var parts: [String] = [T("hist.summary.base")]
        if s.count < 3 { parts.append(T("hist.summary.few")) }
        if s.longest - s.shortest > 7 { parts.append(T("hist.varying.note")) }
        return parts.joined(separator: " ")
    }
}

// MARK: Kontobuch-Tabelle

/// Zyklen als Tabelle (neueste oben): Beginn, Zyklus, Periode, Notiz; Summenzeile „Ø“ aus den abgeschlossenen Zyklen.
/// Bei großer Schrift steht jede Zeile auf zwei Zeilen (ohne Spaltenkopf), damit nichts abgeschnitten wird.
struct HistoryLedger: View {
    let rows: [CycleReport.Row]
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var startColumn: CGFloat = 72
    @ScaledMetric(relativeTo: .body) private var cycleColumn: CGFloat = 76
    @ScaledMetric(relativeTo: .body) private var periodColumn: CGFloat = 52

    private var stacked: Bool { typeSize >= .xxLarge }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HistoryDoubleRule()
            if !stacked {
                columnHeader
                Rule()
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                Group {
                    if stacked { stackedRow(row) } else { tableRow(row) }
                }
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .overlay(alignment: .bottom) { Rule() }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("hist.row.a11y", row.start.dayMonth, cycleText(row), row.periodLength, noteText(row)))
            }
            if let sum = sumLine {
                HistoryDoubleRule().padding(.top, 2)
                sumRow(sum)
            }
        }
    }

    private var columnHeader: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Kicker(text: T("report.col.start"), color: Palette.ink).frame(width: startColumn, alignment: .leading)
            Kicker(text: T("report.col.cycle"), color: Palette.ink).frame(width: cycleColumn, alignment: .leading)
            Kicker(text: T("report.col.period"), color: Palette.ink).frame(width: periodColumn, alignment: .leading)
            Kicker(text: T("entry.note"), color: Palette.ink).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
        .accessibilityHidden(true)
    }

    private func tableRow(_ row: CycleReport.Row) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(row.start.dayMonth)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: startColumn, alignment: .leading)
            Text(cycleText(row))
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: cycleColumn, alignment: .leading)
            Text("\(row.periodLength)")
                .font(Typo.bodyStrong)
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
            Text(row.start.dayMonth + " · " + T("report.col.cycle") + " " + cycleText(row))
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("report.col.period") + " " + "\(row.periodLength)" + " · " + noteText(row))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Ø Zyklus und Ø Periode der abgeschlossenen Zyklen.
    private var sumLine: (cycle: Int, period: Int)? {
        let done = rows.filter { $0.cycleLength != nil }
        guard let summary = CycleSummary.make(completed: done.compactMap(\.cycleLength)) else { return nil }
        let periods = done.map(\.periodLength)
        let avgPeriod = periods.isEmpty ? 0 : Int((Double(periods.reduce(0, +)) / Double(periods.count)).rounded())
        return (summary.average, avgPeriod)
    }

    private func sumRow(_ sum: (cycle: Int, period: Int)) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(verbatim: "Ø")
                .font(Typo.figure)
                .foregroundStyle(Palette.ink)
                .frame(width: stacked ? nil : startColumn, alignment: .leading)
            Text("\(sum.cycle)")
                .font(Typo.figure)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .frame(width: stacked ? nil : cycleColumn, alignment: .leading)
            Text("\(sum.period)")
                .font(Typo.figure)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .frame(width: stacked ? nil : periodColumn, alignment: .leading)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("hist.sum.a11y", sum.cycle, sum.period))
    }

    /// „28“ oder „läuft · 24“.
    private func cycleText(_ row: CycleReport.Row) -> String {
        if let l = row.cycleLength { return "\(l)" }
        return T("hist.running.days", CycleMath.days(from: row.start, to: .now) + 1)
    }

    /// Erste Notiz im Zyklus, sonst die häufigsten Merkmale, sonst „–“.
    private func noteText(_ row: CycleReport.Row) -> String {
        if !row.note.isEmpty { return row.note }
        let top = row.topSymptoms.prefix(2).map(\.title)
        return top.isEmpty ? "–" : top.joined(separator: ", ")
    }
}

/// Doppelte Linie wie unter dem Kopf und über der Summe im Kontobuch.
struct HistoryDoubleRule: View {
    var body: some View {
        VStack(spacing: 2) {
            Rule()
            Rule()
        }
        .accessibilityHidden(true)
    }
}

// MARK: Strichliste

/// Merkmale mit Strichen und ausdrücklicher Basis („in 4 von 6 Zyklen“) unter einer Überschrift mit dem Zeitfenster.
struct HistoryTallyList: View {
    let title: String
    let empty: String
    let tally: SymptomTally

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(text: title).padding(.bottom, 6)
            Rule(weight: 2)
            if tally.items.isEmpty || tally.base == 0 {
                Text(empty)
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            } else {
                ForEach(tally.items) { item in
                    row(item)
                }
            }
        }
    }

    private func row(_ item: SymptomTally.Item) -> some View {
        let countText = T("hist.tally.in", item.count, tally.base)
        return HStack(spacing: 12) {
            Text(item.symptom.title)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            TallyMarks(count: item.count)
            Text(countText)
                .font(Typo.label)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 44)
        .overlay(alignment: .bottom) { Rule() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.symptom.title + ", " + countText)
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

    private var rows: [CycleReport.Row] { CycleReport.rows(logs: values, limit: all ? nil : 3) }

    /// Tage im gewählten Zeitraum (für die Tabelle).
    private var rangeValues: [DayValue] {
        guard !all, let oldest = rows.last?.start else { return values }
        return values.filter { $0.day >= oldest }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    choices
                    preview
                    shareButton
                    Text(T("report.private"))
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("report.footer"))
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, PremiumMetrics.tight)
            }
            .paperBackground()
            .navigationTitle(T("hist.report"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }

    // MARK: Auswahl

    private var choices: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rule(weight: 2)
            RuledRow(T("report.range")) {
                FlowRows(spacing: 8) {
                    TickBox(title: T("report.range.3"), isOn: !all) { all = false }
                    TickBox(title: T("report.range.all"), isOn: all) {
                        if core.purchases.hasAccess { all = true } else { core.isPaywallPresented = true }
                    }
                }
            }
            RuledRow(T("report.format")) {
                FlowRows(spacing: 8) {
                    TickBox(title: T("report.format.pdf"), isOn: !csv) { csv = false }
                    TickBox(title: T("report.format.csv"), isOn: csv) { csv = true }
                }
            }
        }
    }

    // MARK: Vorschau

    private var preview: some View {
        let shown = rows
        return VStack(alignment: .leading, spacing: 0) {
            Kicker(text: T("report.preview")).padding(.bottom, 6)
            Rule(weight: 2)
            Text(csv ? T("report.preview.csv", rangeValues.count) : T("report.preview.pdf", shown.count))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottom) { Rule() }
            ForEach(Array(shown.prefix(12).enumerated()), id: \.offset) { _, row in
                RuledRow(yearDay(row.start)) {
                    Text(rowText(row))
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if shown.count > 12 {
                Text(T("report.preview.more", shown.count - 12))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .padding(.vertical, 8)
            }
        }
    }

    private func yearDay(_ d: Date) -> String {
        "\(d.dayMonth) \(CycleMath.calendar.component(.year, from: d))"
    }

    private func rowText(_ row: CycleReport.Row) -> String {
        let cycle = row.cycleLength.map { T("hist.days", $0) } ?? T("report.running")
        return T("report.preview.row", cycle, row.periodLength)
    }

    // MARK: Teilen

    @ViewBuilder private var shareButton: some View {
        if csv {
            ShareLink(item: CycleReport.file(Data(CycleReport.csv(logs: rangeValues).utf8), name: T("report.file.csv"))) {
                Text(T("report.share.csv"))
            }
            .buttonStyle(BarButtonStyle(filled: true))
        } else {
            ShareLink(item: CycleReport.file(CycleReport.pdf(logs: values, limit: all ? nil : 3), name: T("report.file.pdf"))) {
                Text(T("report.share.pdf"))
            }
            .buttonStyle(BarButtonStyle(filled: true))
            .simultaneousGesture(TapGesture().onEnded { badges.evaluate("report", when: true) })
        }
    }
}
