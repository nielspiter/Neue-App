import SwiftUI
import SwiftData
import Charts
import PhotoCore
import PDFKit

/// Bericht: Mittel morgens und abends als Strich mit Zahlen, darunter jede Messung als Strich, das eigene Ziel als zwei gestrichelte
/// Linien mit der Zahl am rechten Rand, Vergleich mit dem Zeitraum davor (Premium), dann das PDF mit Vorschau und die Tabelle.
struct ReportView: View {
    let readings: [Reading]
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var period: Period = .week
    @State private var preview: SharedFile?
    @State private var table: SharedFile?
    @State private var fileFailed = false
    @State private var showsOffer = false

    private var target: TargetRange? { people.active.target }

    var body: some View {
        let everything = readings.map(\.value)
        let values = Insights.within(everything, days: period.days)
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    UnderlineTabs(items: Period.allCases, title: \.title, selection: $period)
                    if values.isEmpty {
                        VStack(alignment: .leading, spacing: 18) {
                            if everything.isEmpty { WeekStrokes(days: Insights.weekColumns([])).accessibilityHidden(true) }
                            Text(everything.isEmpty ? T("report.none") : T("history.empty.message"))
                                .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    } else {
                        averages(values)
                        if period.needsPremiumForChart && !core.purchases.hasAccess {
                            locked(T("report.locked"))
                        } else {
                            chart(values)
                        }
                        comparison(everything)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("report.name.field")).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
                        TextField(T("report.name"), text: name)
                            .font(Praxis.text(17))
                            .textContentType(.name)
                            .padding(12)
                            .background(Praxis.card, in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Praxis.line, lineWidth: Praxis.border))
                    }
                    Button(T("report.csv"), action: shareTable)
                        .buttonStyle(QuietButtonStyle())
                        .disabled(values.isEmpty)
                        .opacity(values.isEmpty ? 0.5 : 1)
                    NotADoctorLine()
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 6)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
            .softEdges()
            Button(action: openPreview) { Text(T("report.preview")) }
                .buttonStyle(ActionButtonStyle())
                .disabled(values.isEmpty)
                .padding(.horizontal, Praxis.gutter)
                .padding(.bottom, 10)
        }
        .background(Praxis.paper)
        .offerCover($showsOffer)
        .sheet(item: $preview, onDismiss: ShareFiles.clear) { file in
            ReportPreview(url: file.url, onShared: noteShared)
        }
        .sheet(item: $table, onDismiss: ShareFiles.clear) { file in
            ShareSheet(url: file.url) { completed in
                if completed { noteShared() }
                table = nil
            }
            .presentationDetents([.medium, .large])
        }
        .alert(T("report.failed"), isPresented: $fileFailed) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    /// Name auf dem Bericht = Name der angezeigten Person.
    private var name: Binding<String> {
        Binding(get: { people.active.name }, set: { people.rename(people.activeID, to: $0) })
    }

    // MARK: Diagramm

    private func color(_ part: Daypart) -> Color {
        switch part {
        case .morning: return Praxis.data
        case .evening: return Praxis.dusk
        case .daytime, .night: return Praxis.faint
        }
    }

    private var barWidth: CGFloat {
        switch period {
        case .week: return 6
        case .month: return 4
        case .quarter, .all: return 2
        }
    }

    /// Von heute zurück über den ganzen Zeitraum, damit auch Lücken zu sehen sind.
    private func span(_ values: [ReadingValue]) -> ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let end = calendar.date(byAdding: .day, value: 1, to: today) ?? .now
        let first = period.days.map { Insights.start(days: $0) } ?? calendar.startOfDay(for: values.map(\.date).min() ?? today)
        let last = max(end, values.map(\.date).max() ?? end)
        return min(first, today)...last
    }

    /// Vier Tage gleichmäßig über den Zeitraum. Der letzte liegt mit Abstand vor dem Rand, damit kein Datum abgeschnitten wird.
    private func labelDays(_ values: [ReadingValue]) -> [Date] {
        let range = span(values)
        let step = range.upperBound.timeIntervalSince(range.lowerBound) / 4
        let days = (0..<4).map { Calendar.current.startOfDay(for: range.lowerBound.addingTimeInterval(step * Double($0))) }
        return Array(Set(days.filter { range.contains($0) })).sorted()
    }

    /// Eine Woche in derselben Zeichnung wie auf „Heute“, nur größer; längere Zeiträume als Diagramm auf der Zeitachse.
    private func chart(_ values: [ReadingValue]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if period == .week {
                WeekStrokes(days: Insights.weekColumns(values), height: 200, target: target, marksNewest: false)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("report.chart.title"))
                    .accessibilityValue(spokenAverages(values))
            } else {
                timeline(values)
            }
            Text(target.map { T("report.chart.goal", $0.text) } ?? T("report.chart.span"))
                .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func timeline(_ values: [ReadingValue]) -> some View {
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        let scale = MeasureColumn.scale(values.map { .init(systolic: $0.systolic, diastolic: $0.diastolic) })
        return VStack(alignment: .leading, spacing: 0) {
            Chart {
                ForEach(Array(values.enumerated()), id: \.offset) { _, item in
                    BarMark(x: .value(T("report.col.date"), item.date),
                            yStart: .value("mmHg", item.diastolic), yEnd: .value("mmHg", item.systolic),
                            width: .fixed(barWidth))
                        .foregroundStyle(color(item.daypart))
                        .cornerRadius(barWidth / 2)
                }
                ForEach(goals, id: \.self) { goal in
                    RuleMark(y: .value("mmHg", goal))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .foregroundStyle(Praxis.ink)
                }
            }
            .chartXScale(domain: span(values))
            .chartYScale(domain: scale)
            .chartXAxis {
                AxisMarks(values: labelDays(values)) { _ in
                    AxisGridLine().foregroundStyle(Praxis.line)
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated).locale(LanguageChoice.locale))
                        .font(Praxis.text(12, relativeTo: .caption, max: 16))
                        .foregroundStyle(Praxis.mute)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .stride(by: 20)) { _ in
                    AxisGridLine().foregroundStyle(Praxis.line)
                    AxisValueLabel().font(Praxis.number(12, .regular, relativeTo: .caption, max: 16)).foregroundStyle(Praxis.mute)
                }
                // Das eigene Ziel steht nur als Zahl am rechten Rand, nie auf den Balken.
                AxisMarks(position: .trailing, values: goals) { _ in
                    AxisValueLabel().font(Praxis.number(13, .semibold, relativeTo: .caption, max: 17)).foregroundStyle(Praxis.ink)
                }
            }
            .frame(height: 250)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("report.chart.title"))
            .accessibilityValue(spokenAverages(values))
        }
    }

    private func spokenAverages(_ values: [ReadingValue]) -> String {
        [Daypart.morning, .evening].compactMap { part in
            Insights.average(values, part).map { "\(part.title) \($0.text)" }
        }.joined(separator: ", ")
    }

    // MARK: Mittel

    @ViewBuilder
    private func averages(_ values: [ReadingValue]) -> some View {
        let morning = Insights.average(values, .morning)
        let evening = Insights.average(values, .evening)
        VStack(alignment: .leading, spacing: 10) {
            if dynamicTypeSize.isAccessibilitySize {
                averageColumn(.morning, morning)
                averageColumn(.evening, evening)
            } else {
                HStack(alignment: .top, spacing: 16) {
                    averageColumn(.morning, morning)
                    averageColumn(.evening, evening)
                }
            }
            if values.contains(where: { $0.daypart == .daytime || $0.daypart == .night }) {
                HStack(spacing: 8) {
                    Capsule().fill(Praxis.faint).frame(width: 7, height: 18)
                    Text(T("daypart.other")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                }
                .accessibilityHidden(true)
            }
        }
    }

    /// Strich mit Zahlen, zugleich die Legende: morgens dunkel, abends hell.
    private func averageColumn(_ part: Daypart, _ average: Average?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T(part == .morning ? "report.avg.morning" : "report.avg.evening"))
                .font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let average {
                SpanFigure(systolic: average.systolic, diastolic: average.diastolic, size: 48, largest: 64,
                           unit: dynamicTypeSize.isAccessibilitySize ? 2.6 : 2, color: color(part))
            } else {
                Text(verbatim: "–").font(Praxis.number(48, .regular, max: 64)).foregroundStyle(Praxis.faint)
            }
            Text(caption(average)).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func caption(_ average: Average?) -> String {
        let count = TN("count.readings", average?.count ?? 0)
        guard let average, average.pulse > 0 else { return count }
        return count + "\n" + T("today.pulse", average.pulse)
    }

    // MARK: Vergleich (Premium)

    @ViewBuilder
    private func comparison(_ everything: [ReadingValue]) -> some View {
        // Ist schon das Diagramm gesperrt, steht der Hinweis auf Premium nur einmal da.
        if period != .all, core.purchases.hasAccess || !period.needsPremiumForChart {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("compare.title")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                    .accessibilityAddTraits(.isHeader)
                if core.purchases.hasAccess {
                    let rows = [Daypart.morning, .evening].compactMap { part in
                        Insights.comparison(everything, days: period.days, daypart: part).map { ComparisonRow(part: part, result: $0) }
                    }
                    if rows.isEmpty {
                        Text(T("compare.empty")).font(Praxis.text(16)).foregroundStyle(Praxis.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        ForEach(rows) { comparisonRow($0) }
                        Text(T("compare.note")).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    locked(T("compare.locked"))
                }
            }
        }
    }

    private struct ComparisonRow: Identifiable {
        let part: Daypart
        let result: PeriodComparison
        var id: String { part.rawValue }
    }

    private func comparisonRow(_ row: ComparisonRow) -> some View {
        let upper = Insights.signed(row.result.systolicChange)
        let lower = Insights.signed(row.result.diastolicChange)
        return LedgerRow(label: row.part.title) {
            VStack(alignment: .trailing, spacing: 2) {
                Text(verbatim: "\(upper) / \(lower) mmHg").font(Praxis.number(18, max: 36)).foregroundStyle(Praxis.ink)
                Text(T("compare.values", row.result.previous.text, row.result.current.text))
                    .font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
            .padding(.vertical, 6)
        }
    }

    private func locked(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(text).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("report.unlock")) { showsOffer = true }.buttonStyle(QuietButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Teilen

    private func openPreview() {
        let data = DoctorReport.pdf(readings: readings.map(\.value), period: period, target: target, name: people.active.name)
        do {
            preview = SharedFile(url: try ShareFiles.write(data, name: T("report.file.pdf")))
        } catch {
            fileFailed = true
        }
    }

    private func shareTable() {
        let values = Insights.within(readings.map(\.value), days: period.days)
        let text = Insights.csv([Insights.ExportGroup(name: people.active.name, readings: values)])
        do {
            table = SharedFile(url: try ShareFiles.write(Data(text.utf8), name: T("report.file.csv")))
        } catch {
            fileFailed = true
        }
    }

    private func noteShared() {
        Achievements.evaluate(readings: readings.map(\.value), badges: badges, sharedReport: true)
    }
}

/// Das PDF so, wie die Praxis es bekommt, mit „Teilen“ oben rechts.
struct ReportPreview: View {
    let url: URL
    let onShared: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var sharing: SharedFile?

    var body: some View {
        NavigationStack {
            PDFPreview(url: url)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(T("report.pdf"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("report.share")) { sharing = SharedFile(url: url) }
                    }
                }
                .sheet(item: $sharing) { file in
                    ShareSheet(url: file.url) { completed in
                        if completed { onShared() }
                        sharing = nil
                    }
                    .presentationDetents([.medium, .large])
                }
        }
    }
}

struct PDFPreview: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.document = PDFDocument(url: url)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {}
}
