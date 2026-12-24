import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: oben die Zusammenfassung („Ø 28 Tage“, Spanne, Ø Periode, nur abgeschlossene Zyklen), darunter jeder Zyklus
/// als waagrechter Balken auf gemeinsamer Achse, aufklappbar als Tabelle, dann Beschwerden und der Bericht.
struct HistoryView: View {
    @Environment(CoreServices.self) private var core
    @Environment(CycleStore.self) private var store
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var showReport = false
    @State private var showTally = false
    @State private var showTable = false

    private var values: [DayValue] { logs.map(\.value) }
    private var spans: [PeriodSpan] { Diary.periodSpans(logs) }
    /// Zahl der abgeschlossenen Zyklen in der Übersicht (dazu der laufende), wie bisher ohne Abo.
    static let shownCycles = 6
    static let daysBefore = 5

    var body: some View {
        let rows = CycleReport.rows(logs: values, limit: Self.shownCycles + 1)
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if spans.isEmpty {
                        emptyBlock
                    } else {
                        HistorySummaryLine(rows: rows)
                        cyclesCard(rows)
                        tableToggle(rows)
                        if core.purchases.hasAccess { tallyBlock } else { patternsLocked }
                    }
                    reportRow
                }
                .padding(.horizontal, 16)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, Leicht.pageBottom)
            }
            .appBackground()
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showReport) { ReportSheet(values: values) }
        }
    }

    // MARK: Kopf

    private var header: some View {
        Text(T("tab.history"))
            .font(Typo.title)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, 4)
            .padding(.bottom, 8)
    }

    // MARK: Zyklen als Balken

    private func cyclesCard(_ rows: [CycleReport.Row]) -> some View {
        let bars = CycleBar.make(rows: rows, today: store.today)
        let axis = CycleBar.axis(bars)
        // Genauer Durchschnitt (28,8), nicht der gerundete (29): Die Ø-Linie steht dort, wo sie rechnerisch liegt, damit
        // der Punkt für 29 Tage rechts von ihr sitzt (Blindtest v9).
        let average = CycleBar.mean(CycleMath.counted(rows.compactMap(\.cycleLength)))
        return Card(padding: 16) {
            CardHeader(T("hist.cycles")) {
                Text(T("hist.cycles.legend"))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, 8)
            if let average { CycleAverageRow(axis: axis, average: average) }
            ForEach(Array(bars.enumerated()), id: \.offset) { index, bar in
                CycleBarRow(bar: bar, axis: axis, average: average)
                    .overlay(alignment: .bottom) { if index < bars.count - 1 { Hairline() } }
            }
            CycleAxisRow(axis: axis)
            if bars.count == 1 {
                Text(T("hist.cycles.oneOnly"))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
    }

    /// Dieselben Zahlen als Tabelle (aufklappbar): Beginn, Zyklus, Periode, Notiz, Durchschnitt.
    @ViewBuilder private func tableToggle(_ rows: [CycleReport.Row]) -> some View {
        Button {
            withAnimation(Motion.selectAnimation) { showTable.toggle() }
        } label: {
            HStack(spacing: 8) {
                Text(showTable ? T("hist.table.hide") : T("hist.table.show"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.coralText)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: showTable ? "chevron.up" : "chevron.down")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Palette.coralText)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 4)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        if showTable {
            HistoryLedger(rows: rows, today: store.today)
                .transition(.opacity)
        }
    }

    /// Bericht als ruhige Zeile (Vorschau vor dem Teilen), nicht als großer Knopf (Astra M5).
    private var reportRow: some View {
        Button { showReport = true } label: {
            MeRowLabel(title: T("hist.report"), value: "PDF", systemImage: "doc.text", iconColor: Palette.ink)
        }
        .buttonStyle(.plain)
        .cardStyle(padding: 16)
        .disabled(spans.isEmpty)
        .opacity(spans.isEmpty ? 0.45 : 1)
    }

    private var emptyBlock: some View {
        Card(spacing: 10) {
            Text(T("hist.empty.title"))
                .font(Typo.sheetTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("hist.empty.body"))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Beschwerden (aufklappbar)

    private var tallyBlock: some View {
        let shown = Array(spans.suffix(Self.shownCycles))
        let before = SymptomTally.make(values: values, periods: shown, before: true, days: Self.daysBefore)
        let during = SymptomTally.make(values: values, periods: shown, before: false, days: Self.daysBefore)
        let top: String? = before.items.first.flatMap { item in
            before.base > 0 ? T("hist.tally.top", item.symptom.standaloneTitle, item.count, before.base) : nil
        }
        return Card(padding: 0) {
            Button {
                withAnimation(Motion.selectAnimation) { showTally.toggle() }
            } label: {
                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("hist.tally.title"))
                            .font(Typo.sheetTitle)
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if let top, !showTally {
                            Text(T("hist.tally.beforeShort") + ": " + top)
                                .font(Typo.label)
                                .foregroundStyle(Palette.mute)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: showTally ? "chevron.up" : "chevron.down")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(Palette.mute)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, Leicht.padding)
                .padding(.vertical, 14)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(showTally ? T("hist.tally.open") : T("hist.tally.closed"))
            if showTally {
                VStack(alignment: .leading, spacing: 20) {
                    HistoryTallyList(title: T("hist.tally.before", Self.daysBefore), empty: T("hist.tally.none"), tally: before)
                    HistoryTallyList(title: T("hist.tally.during"), empty: T("hist.patterns.none"), tally: during)
                    Text(T("hist.tally.missing"))
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Leicht.padding)
                .padding(.bottom, Leicht.padding)
                .transition(.opacity)
            }
        }
    }

    private var patternsLocked: some View {
        Button { core.isPaywallPresented = true } label: {
            MeRowLabel(title: T("hist.tally.title"), value: nil, detail: T("hist.patterns.locked"))
        }
        .buttonStyle(.plain)
        .cardStyle(padding: 16)
    }
}

// MARK: Zusammenfassung

/// Ein Block (Blindtest 15.12.2026): links „Ø 29 Tage“ groß, rechts „Spanne 28–30“, darunter Zahl der Zyklen und
/// Ø Periode in einer kurzen Zeile. Nur abgeschlossene Zyklen; ehrliche Sätze für 0, 1 und wenige Zyklen und bei großen
/// Schwankungen. Dass der laufende Zyklus nicht mitzählt, zeigt die Zeile „läuft · 24“ darunter.
struct HistorySummaryLine: View {
    let rows: [CycleReport.Row]

    var body: some View {
        let done = rows.filter { $0.cycleLength != nil }
        let summary = CycleSummary.make(completed: CycleMath.counted(done.compactMap(\.cycleLength)))
        let periods = done.map(\.periodLength)
        let avgPeriod = periods.isEmpty ? nil : Int((Double(periods.reduce(0, +)) / Double(periods.count)).rounded())
        return Card(spacing: 8) {
            if let summary {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .lastTextBaseline, spacing: 16) {
                        average(summary)
                        Spacer(minLength: 8)
                        if summary.count > 1 { range(summary, alignment: .trailing) }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        average(summary)
                        if summary.count > 1 { range(summary, alignment: .leading) }
                    }
                }
                Text(line(summary, avgPeriod: avgPeriod))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("hist.summary.none"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let note = note(summary) {
                Text(note)
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func average(_ s: CycleSummary) -> some View {
        // „Ø“, Zahl und „Tage“ in derselben Schrift SF Pro (Blindtest v9: eine Schrift-Linie; seit 19.12. ohne Serife).
        (Text(verbatim: "Ø ").font(Typo.figureUnit).foregroundColor(Palette.mute)
         + Text(verbatim: "\(s.average)").font(Typo.stampNumber).foregroundColor(Palette.ink)
         + Text(verbatim: " " + T("unit.days")).font(Typo.figureUnit).foregroundColor(Palette.ink))
            .lineLimit(1)
            // Kein minimumScaleFactor: in ViewThatFits blieb „Verlauf“ damit im Fotolauf 26 leer (Layout-Schleife);
            // passt die Zeile nicht, wählt ViewThatFits die gestapelte Fassung.
            .fixedSize(horizontal: true, vertical: false)
    }

    private func range(_ s: CycleSummary, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(T("hist.range.label"))
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
            Text(verbatim: "\(s.shortest)–\(s.longest)")
                .font(Typo.figure)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
        }
    }

    private func line(_ s: CycleSummary, avgPeriod: Int?) -> String {
        let base = s.count == 1 ? T("hist.summary.one", s.average) : T("hist.summary.count", s.count)
        guard let avgPeriod else { return base }
        return base + NoBreak.dot + T("hist.summary.period", avgPeriod)
    }

    private func note(_ s: CycleSummary?) -> String? {
        guard let s else { return nil }
        var parts: [String] = []
        if s.count < 3 { parts.append(T("hist.summary.few")) }
        if s.longest - s.shortest > 7 { parts.append(T("hist.varying.note")) }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
}

// MARK: Ein Zyklus als Balken

/// „27. Okt. ━━━━━━━━━● 29“: Balkenlänge = Zykluslänge auf einer Achse ab 20 Tagen (Blindtest v7), der Punkt am Ende =
/// hier begann die nächste Periode, feiner Strich = genauer Durchschnitt, blasse Spur = ganze Achse. Punkt und Strich
/// sitzen mit ihrer Mitte genau auf dem Wert (`CycleBar.position`, Blindtest v9: vorher endete der Punkt am Wert und
/// stand dadurch einen halben Punkt, etwa 0,3 Tage, zu weit links).
/// Alle Zeilen haben dieselbe Spaltenbreite, also dieselbe Achse; der laufende Zyklus („läuft“ unter dem Datum) ist
/// blasser und ohne Endpunkt (Blindtest v7: vorher stand „läuft · 24“ in der Zahlenspalte und verkürzte seine Achse).
/// Bei sehr großer Schrift steht der Balken unter Datum und Länge.
struct CycleBarRow: View {
    let bar: CycleBar
    let axis: ClosedRange<Int>
    let average: Double?
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var dateColumn: CGFloat = 70
    @ScaledMetric(relativeTo: .body) private var valueColumn: CGFloat = 32

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if typeSize.isAccessibilitySize {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    dateText
                    Spacer(minLength: 8)
                    valueText
                }
                track
            } else {
                HStack(alignment: .center, spacing: 12) {
                    dateText.frame(width: dateColumn, alignment: .leading)
                    track
                    valueText.frame(width: valueColumn, alignment: .trailing)
                }
            }
            if bar.isGap {
                Text(T("hist.gap"))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    /// Datum in Tinte auch beim laufenden Zyklus (Blindtest v13: grau mit grauer Zahl war deutlich schwächer als die
    /// anderen Zeilen); „läuft“ darunter in Nebentext-Grau (4,8:1), die Zahl in Text-Koralle (5,7:1, dunkel 7,8:1)
    /// statt fett: gleich lesbar, aber als „noch nicht fertig“ erkennbar.
    private var dateText: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(bar.start.dayMonthColumn)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
            if bar.isRunning {
                Text(T("hist.running"))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private var valueText: some View {
        Text(verbatim: "\(bar.length)")
            .font(bar.isRunning ? Typo.body : Typo.bodyStrong)
            .foregroundStyle(bar.isRunning ? Palette.coralText : Palette.ink)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    private var track: some View {
        let running = bar.isRunning
        let length = bar.length
        let scale = axis
        let avg = average
        return Canvas { context, size in
            let h: CGFloat = 10
            let y = (size.height - h) / 2
            // Blasse Spur über die ganze Achse: zeigt, dass alle Zeilen denselben Maßstab haben.
            context.fill(Path(roundedRect: CGRect(x: 0, y: y + 3, width: size.width, height: h - 6), cornerRadius: (h - 6) / 2),
                         with: .color(Palette.track))
            // Achse von h/2 bis Breite − h/2: Der Punkt passt am Achsenende ganz hinein, seine Mitte liegt auf dem Wert.
            let width = Double(size.width), inset = Double(h / 2)
            if CycleBar.fraction(length, axis: scale) > 0 {
                let x = CGFloat(CycleBar.position(Double(length), axis: scale, width: width, inset: inset))
                let body = CGRect(x: 0, y: y, width: max(x + h / 2, h), height: h)
                context.fill(Path(roundedRect: body, cornerRadius: h / 2),
                             with: .color(running ? Palette.barRest.opacity(0.6) : Palette.barRest))
                if !running {
                    // Punkt am Ende, Mitte genau auf dem Wert: Hier begann die nächste (eingetragene) Periode.
                    context.fill(Path(ellipseIn: CGRect(x: x - h / 2, y: y, width: h, height: h)), with: .color(Palette.coral))
                }
            }
            if let avg {
                let x = CGFloat(CycleBar.position(avg, axis: scale, width: width, inset: inset))
                var guide = Path()
                guide.move(to: CGPoint(x: x, y: y - 4))
                guide.addLine(to: CGPoint(x: x, y: y + h + 4))
                context.stroke(guide, with: .color(Palette.ink.opacity(0.35)), lineWidth: 1)
            }
        }
        .frame(height: 22)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    private var accessibilityText: String {
        if bar.isRunning { return T("hist.bar.a11y.running", bar.start.dayMonth, bar.length, bar.periodLength) }
        var text = T("hist.bar.a11y", bar.start.dayMonth, bar.length, bar.periodLength)
        if bar.isGap { text += ". " + T("hist.gap") }
        return text
    }
}

/// Beschriftung „Ø 29“ über der Ø-Linie, klein in Nebentext-Grau (Blindtest v12: der senkrechte Strich war
/// unbeschriftet). Steht über der ersten Zeile in denselben Spalten wie die Balken; die Zahl ist der gerundete genaue
/// Durchschnitt (28,8 → 29), die Mitte liegt genau über der Linie (`CycleBar.position`, `CycleBar.labelCenter`).
/// Ein kurzer Strich darunter führt zur Linie. Gezeichnet im Canvas, ohne Messen über Präferenzen.
struct CycleAverageRow: View {
    let axis: ClosedRange<Int>
    let average: Double
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var dateColumn: CGFloat = 70
    @ScaledMetric(relativeTo: .body) private var valueColumn: CGFloat = 32
    @ScaledMetric(relativeTo: .footnote) private var labelLine: CGFloat = 18

    var body: some View {
        HStack(spacing: 12) {
            if !typeSize.isAccessibilitySize { Color.clear.frame(width: dateColumn, height: 1) }
            label
            if !typeSize.isAccessibilitySize { Color.clear.frame(width: valueColumn, height: 1) }
        }
        .accessibilityHidden(true)
    }

    private var label: some View {
        let scale = axis
        let avg = average
        let line = labelLine
        return Canvas { context, size in
            let text = context.resolve(Text(verbatim: "Ø \(Int(avg.rounded()))")
                .font(Typo.note)
                .foregroundColor(Palette.mute))
            let measured = text.measure(in: CGSize(width: size.width, height: line * 2))
            // Gleiche Achse wie die Balken: Punkt-Durchmesser 10 pt, also 5 pt Rand (siehe `CycleBarRow.track`).
            let x = CycleBar.position(avg, axis: scale, width: Double(size.width), inset: 5)
            let center = CycleBar.labelCenter(x, labelWidth: Double(measured.width), width: Double(size.width))
            context.draw(text, at: CGPoint(x: CGFloat(center), y: 0), anchor: .top)
            var tick = Path()
            tick.move(to: CGPoint(x: CGFloat(x), y: measured.height + 2))
            tick.addLine(to: CGPoint(x: CGFloat(x), y: size.height))
            context.stroke(tick, with: .color(Palette.ink.opacity(0.35)), lineWidth: 1)
        }
        .frame(height: labelLine + 6)
        .frame(maxWidth: .infinity)
    }
}

/// Beschriftung der Achse unter den Balken: „20“ links, „33“ rechts, in denselben Spalten wie die Balken (Blindtest v9:
/// vorher „ab 20“ … „33“, ungleich formuliert). Blindtest v21 (F5): Bei „33 Tage“ stand die Zahl gut 45 pt vor dem
/// Balkenende, die Skala war rechts nicht ablesbar. Jetzt steht nur die Zahl, rechtsbündig am Ende der Balkenfläche;
/// die Einheit „Tage“ steht schon im Kopf der Karte über der Zahlenspalte. Die Bedienungshilfe nennt beides.
struct CycleAxisRow: View {
    let axis: ClosedRange<Int>
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var dateColumn: CGFloat = 70
    @ScaledMetric(relativeTo: .body) private var valueColumn: CGFloat = 32

    var body: some View {
        HStack(spacing: 12) {
            if !typeSize.isAccessibilitySize { Color.clear.frame(width: dateColumn, height: 1) }
            HStack {
                Text(verbatim: "\(axis.lowerBound)")
                Spacer(minLength: 8)
                Text(verbatim: "\(axis.upperBound)")
            }
            .font(Typo.note)
            .foregroundStyle(Palette.mute)
            .monospacedDigit()
            .frame(maxWidth: .infinity)
            if !typeSize.isAccessibilitySize { Color.clear.frame(width: valueColumn, height: 1) }
        }
        .padding(.top, 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("hist.axis.a11y", axis.lowerBound, axis.upperBound))
    }
}

// MARK: Kontobuch-Tabelle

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
        Card(padding: 16) {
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

// MARK: Beschwerden mit Punkten

/// Merkmale mit Punkten und ausdrücklicher Basis („in 4 von 6 Zyklen“) unter einer Überschrift mit dem Zeitfenster.
struct HistoryTallyList: View {
    let title: String
    let empty: String
    let tally: SymptomTally
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(Typo.kicker)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 4)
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
        let countText = T("hist.tally.noted", item.count, tally.base)
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                  : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(item.symptom.standaloneTitle)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(countText)
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
            DotMeter(count: item.count, total: tally.base)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.symptom.standaloneTitle + ", " + countText)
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

    /// Gratis: drei abgeschlossene Zyklen und der laufende.
    private var limit: Int? { all ? nil : CycleReport.freeRows }
    private var rows: [CycleReport.Row] { CycleReport.rows(logs: values, limit: limit) }

    /// Tage im gewählten Zeitraum (für die Tabelle).
    private var rangeValues: [DayValue] { CycleReport.values(values, limit: limit) }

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
                .padding(.horizontal, 16)
                .padding(.vertical, PremiumMetrics.tight)
            }
            .appBackground()
            .navigationTitle(T("hist.report"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Titel in der App-Titelschrift (SF Pro halbfett) wie alle Seitentitel (Blindtest v9: eine Schrift-Linie).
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
        }
        .limitsLargestType()
    }

    // MARK: Auswahl

    private var choices: some View {
        Card(padding: 16) {
            RuledRow(T("report.range")) {
                FlowRows(spacing: 8) {
                    ChoiceChip(title: T("report.range.3"), isOn: !all) { all = false }
                    ChoiceChip(title: T("report.range.all"), isOn: all) {
                        if core.purchases.hasAccess { all = true } else { core.isPaywallPresented = true }
                    }
                }
            }
            RuledRow(T("report.format"), showsLine: false) {
                FlowRows(spacing: 8) {
                    ChoiceChip(title: T("report.format.pdf"), isOn: !csv) { csv = false }
                    ChoiceChip(title: T("report.format.csv"), isOn: csv) { csv = true }
                }
            }
        }
    }

    // MARK: Vorschau

    private var preview: some View {
        let shown = rows
        return Card(padding: 16) {
            CardHeader(T("report.preview"))
            Text(previewSummary(csv: csv, days: rangeValues.count, cycles: shown.filter { $0.cycleLength != nil }.count))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottom) { Hairline() }
            ForEach(Array(shown.prefix(12).enumerated()), id: \.offset) { _, row in
                RuledRow(yearDay(row.start)) {
                    Text(rowText(row))
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if shown.count > 12 {
                Text(shown.count - 12 == 1 ? T("report.preview.more.one") : T("report.preview.more", shown.count - 12))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .padding(.vertical, 8)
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
        .buttonStyle(PillButtonStyle())
    }
}
