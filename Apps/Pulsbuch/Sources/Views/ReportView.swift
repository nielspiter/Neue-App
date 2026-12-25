import SwiftUI
import SwiftData
import Charts
import PhotoCore
import PDFKit

/// Bericht: Mittel morgens und abends als Strich mit Zahlen, darunter jede Messung als Strich mit dem eigenen Ziel, eine Zeile zur
/// Anzahl, eine zum Vergleich mit dem Zeitraum davor (Premium). Der eine Knopf öffnet das PDF; Name, Tabelle und Teilen stehen dort.
struct ReportView: View {
    let readings: [Reading]
    @Environment(CoreServices.self) private var core
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var period: Period = .week
    @State private var showsPreview = false
    @State private var showsComparison = false
    @State private var showsOffer = false

    private var target: TargetRange? { people.active.target }
    private var isLocked: Bool { period.needsPremiumForChart && !core.purchases.hasAccess }

    var body: some View {
        let everything = readings.map(\.value)
        let values = Insights.within(everything, days: period.days)
        return VStack(spacing: 0) {
            PageHead(title: T("tab.report")) { EmptyView() }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    UnderlineTabs(items: Period.allCases, title: \.title, selection: $period)
                    if values.isEmpty {
                        empty(isFirst: everything.isEmpty)
                    } else {
                        averages(values)
                        if isLocked { locked } else { chart(values) }
                        if let target { count(values, target: target) }
                        if period != .all, !isLocked { comparison(everything) }
                    }
                    NotADoctorLine()
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 6)
                .padding(.bottom, 32)
            }
            .softEdges()
            Button { showsPreview = true } label: { Text(T("report.preview")) }
                .buttonStyle(ActionButtonStyle())
                .disabled(values.isEmpty)
                .accessibilityIdentifier("report.preview")
                .padding(.horizontal, Praxis.gutter)
                .padding(.bottom, 12)
        }
        .background(Praxis.paper)
        .offerCover($showsOffer)
        .fullScreenCover(isPresented: $showsPreview) { ReportPreview(readings: everything, period: period) }
        .sheet(isPresented: $showsComparison) { ComparisonSheet(readings: everything, period: period) }
        .onAppear {
            #if DEBUG
            if UserDefaults.standard.string(forKey: "shotOpen") == "pdf", !readings.isEmpty { showsPreview = true }
            #endif
        }
    }

    private func empty(isFirst: Bool) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            if isFirst { WeekStrokes(days: Insights.firstWeek(), height: 8, today: AppClock.now).accessibilityHidden(true) }
            Text(isFirst ? T("report.none") : T("history.empty.message"))
                .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
    }

    // MARK: Mittel

    private static let meanHeight: CGFloat = 116

    @ViewBuilder
    private func averages(_ values: [ReadingValue]) -> some View {
        let morning = Insights.average(values, .morning)
        let evening = Insights.average(values, .evening)
        // Beide Striche auf derselben Skala.
        let span = [morning, evening].compactMap { $0 }.map { $0.systolic - $0.diastolic }.max() ?? 48
        let unit = Self.meanHeight / CGFloat(max(span, 48))
        VStack(alignment: .leading, spacing: 10) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 24) {
                    averageColumn(.morning, morning, unit: unit)
                    averageColumn(.evening, evening, unit: unit)
                }
            } else {
                HStack(alignment: .top, spacing: 16) {
                    averageColumn(.morning, morning, unit: unit)
                    averageColumn(.evening, evening, unit: unit)
                }
            }
            if values.contains(where: { $0.daypart == .daytime || $0.daypart == .night }) {
                HStack(spacing: 8) {
                    Capsule().fill(Praxis.faint).frame(width: 5, height: 18)
                    Text(T("daypart.other")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                }
                .accessibilityHidden(true)
            }
        }
    }

    /// Strich mit Zahlen, zugleich die Legende: morgens dunkel, abends blaugrau.
    private func averageColumn(_ part: Daypart, _ average: Average?, unit: CGFloat) -> some View {
        let count = TN("count.readings", average?.count ?? 0)
        let pulse = average?.pulse ?? 0
        return VStack(alignment: .leading, spacing: 12) {
            Text(T(part == .morning ? "report.avg.morning" : "report.avg.evening"))
                .font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let average {
                SpanNumbers(systolic: average.systolic, diastolic: average.diastolic, size: 58, height: Self.meanHeight,
                            width: 12, gap: 16, unit: unit, color: part.color)
            } else {
                GhostBar(width: 12, height: Self.meanHeight)
            }
            Text(pulse > 0 ? count + "\n" + T("today.pulse", pulse) : count)
                .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Diagramm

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
        let today = calendar.startOfDay(for: AppClock.now)
        let end = calendar.date(byAdding: .day, value: 1, to: today) ?? AppClock.now
        let first = period.days.map { Insights.start(days: $0) } ?? calendar.startOfDay(for: values.map(\.date).min() ?? today)
        let last = max(end, values.map(\.date).max() ?? end)
        return min(first, today)...last
    }

    /// Drei Tage gleichmäßig über den Zeitraum. Der letzte liegt mit Abstand vor dem Rand, damit kein Datum abgeschnitten wird.
    private func labelDays(_ values: [ReadingValue]) -> [Date] {
        let range = span(values)
        let step = range.upperBound.timeIntervalSince(range.lowerBound) / 3
        let days = (0..<3).map { Calendar.current.startOfDay(for: range.lowerBound.addingTimeInterval(step * Double($0))) }
        return Array(Set(days.filter { range.contains($0) })).sorted()
    }

    /// Eine Woche in derselben Zeichnung wie auf „Heute“, nur größer; längere Zeiträume als Diagramm auf der Zeitachse.
    @ViewBuilder
    private func chart(_ values: [ReadingValue]) -> some View {
        Group {
            if period == .week {
                WeekStrokes(days: Insights.weekColumns(values), height: 112, target: target, showsNumbers: true, today: AppClock.now)
                    .padding(.top, 8)
            } else {
                timeline(values)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("report.chart.title"))
        .accessibilityValue(spokenAverages(values))
    }

    private func timeline(_ values: [ReadingValue]) -> some View {
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        let scale = MeasureColumn.scale(values.map { .init(systolic: $0.systolic, diastolic: $0.diastolic) })
        let axisFont = Praxis.text(15, relativeTo: .footnote, max: 19)
        return Chart {
            ForEach(Array(values.enumerated()), id: \.offset) { _, item in
                BarMark(x: .value(T("report.col.date"), item.date),
                        yStart: .value("mmHg", item.diastolic), yEnd: .value("mmHg", item.systolic),
                        width: .fixed(barWidth))
                    .foregroundStyle(item.daypart.color)
                    .cornerRadius(barWidth / 2)
            }
            ForEach(goals, id: \.self) { goal in
                RuleMark(y: .value("mmHg", goal))
                    .lineStyle(Praxis.dots)
                    .foregroundStyle(Praxis.ink)
            }
        }
        .chartXScale(domain: span(values))
        .chartYScale(domain: scale)
        .chartXAxis {
            AxisMarks(values: labelDays(values)) { _ in
                AxisGridLine().foregroundStyle(Praxis.line)
                AxisValueLabel(format: .dateTime.day().month(.abbreviated).locale(LanguageChoice.locale))
                    .font(axisFont)
                    .foregroundStyle(Praxis.mute)
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .stride(by: 40)) { _ in
                AxisGridLine().foregroundStyle(Praxis.line)
                AxisValueLabel().font(axisFont).foregroundStyle(Praxis.mute)
            }
            // Das eigene Ziel steht nur als Zahl am rechten Rand, nie auf den Strichen.
            AxisMarks(position: .trailing, values: goals) { _ in
                AxisValueLabel().font(axisFont.weight(.medium)).foregroundStyle(Praxis.ink)
            }
        }
        .frame(height: 220)
    }

    private func spokenAverages(_ values: [ReadingValue]) -> String {
        [Daypart.morning, .evening].compactMap { part in
            Insights.average(values, part).map { "\(part.title) \($0.text)" }
        }.joined(separator: ", ")
    }

    /// „17 von 23 Messungen unter Ihrem Ziel“: nur gezählt, keine Wertung. Ohne Treffer auch kein Haken.
    private func count(_ values: [ReadingValue], target: TargetRange) -> some View {
        let hits = Insights.countInTarget(values, target: target)
        return HStack(alignment: .firstTextBaseline, spacing: 9) {
            if hits > 0 { StatusMark(isUnder: true, size: 20).alignmentGuide(.firstTextBaseline) { $0[.bottom] - 3 } }
            Text(T("report.count", hits, values.count)).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Vergleich und Premium

    private func comparison(_ everything: [ReadingValue]) -> some View {
        let change = Insights.comparison(everything, days: period.days)
        let hasAccess = core.purchases.hasAccess
        let value = hasAccess ? (change.map { ComparisonSheet.text($0) } ?? "–") : T("premium.name")
        return Button { if hasAccess { showsComparison = true } else { showsOffer = true } } label: {
            HStack(spacing: 12) {
                Text(period.comparisonTitle).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text(value).font(Praxis.text(17)).foregroundStyle(hasAccess ? Praxis.ink : Praxis.mute)
                    .lineLimit(1).fixedSize()
                Chevron()
            }
            .padding(.vertical, 8)
            .frame(minHeight: 54)
            .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("report.compare")
    }

    private var locked: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("report.locked")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("report.unlock")) { showsOffer = true }.buttonStyle(QuietButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension Period {
    /// „Vergleich zur Vorwoche“, „Vergleich zu den 30 Tagen davor“
    var comparisonTitle: String { self == .week ? T("compare.week") : T("compare.days", days ?? 0) }
}

/// Mittel dieses Zeitraums neben dem gleich langen davor, getrennt nach morgens und abends (Premium).
struct ComparisonSheet: View {
    let readings: [ReadingValue]
    let period: Period
    @Environment(\.dismiss) private var dismiss

    private struct Row: Identifiable {
        let part: Daypart
        let result: PeriodComparison
        var id: String { part.rawValue }
    }

    private var rows: [Row] {
        [Daypart.morning, .evening].compactMap { part in
            Insights.comparison(readings, days: period.days, daypart: part).map { Row(part: part, result: $0) }
        }
    }

    /// „−3 / −1“
    static func text(_ change: PeriodComparison) -> String {
        "\(Insights.signed(change.systolicChange))\u{00A0}/\u{00A0}\(Insights.signed(change.diastolicChange))"
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(title: T("compare.title")) { CloseButton { dismiss() } } trailing: { EmptyView() }
                .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(period.comparisonTitle).font(Praxis.text(22, .semibold, relativeTo: .title2)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    if rows.isEmpty {
                        Text(T("compare.empty")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        ForEach(rows) { row($0) }
                        Text(T("compare.note")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 12)
            }
        }
        .background(Praxis.paper.ignoresSafeArea())
        .presentationDetents([.medium, .large])
    }

    private func row(_ row: Row) -> some View {
        LedgerRow(label: row.part.title) {
            VStack(alignment: .trailing, spacing: 2) {
                Text(Self.text(row.result) + "\u{00A0}mmHg").font(Praxis.text(20, max: 36)).foregroundStyle(Praxis.ink)
                Text(T("compare.values", row.result.previous.text, row.result.current.text))
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
            .padding(.vertical, 6)
        }
    }
}

/// Das PDF so, wie die Praxis es bekommt. Darunter: Name auf dem Bericht, die Tabelle und das Teilen.
struct ReportPreview: View {
    let readings: [ReadingValue]
    let period: Period
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(People.self) private var people
    @State private var data = Data()
    @State private var sharing: SharedFile?
    @State private var fileFailed = false
    @State private var asksName = false
    @State private var name = ""

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(title: T("report.pdf")) { CloseButton { dismiss() } } trailing: { EmptyView() }
            PDFPreview(data: data).accessibilityIdentifier("report.pdf")
            footer
        }
        .background(Praxis.paper.ignoresSafeArea())
        .tint(Praxis.ink)
        .onAppear(perform: draw)
        .sheet(item: $sharing, onDismiss: ShareFiles.clear) { file in
            ShareSheet(url: file.url) { completed in
                if completed { Achievements.evaluate(readings: readings, badges: badges, sharedReport: true) }
                sharing = nil
            }
            .presentationDetents([.medium, .large])
        }
        .alert(T("report.name.field"), isPresented: $asksName) {
            TextField(T("report.name"), text: $name).textContentType(.name)
            Button(T("common.cancel"), role: .cancel) {}
            Button(T("common.ok")) {
                people.rename(people.activeID, to: name.trimmingCharacters(in: .whitespacesAndNewlines))
                draw()
            }
        }
        .alert(T("report.failed"), isPresented: $fileFailed) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    private var footer: some View {
        VStack(spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { nameButton; Spacer(minLength: 0); tableButton }
                VStack(alignment: .leading, spacing: 0) { nameButton; tableButton }.frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: sharePDF) { Text(T("report.share")) }
                .buttonStyle(ActionButtonStyle())
                .accessibilityIdentifier("report.share")
            if !dynamicTypeSize.isAccessibilitySize {
                Text(T("report.share.note")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .readableWidth()
        .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
    }

    private var nameButton: some View {
        Button(people.active.name.isEmpty ? T("report.name.add") : T("report.name.change")) {
            name = people.active.name
            asksName = true
        }
        .buttonStyle(QuietButtonStyle())
        .accessibilityIdentifier("report.name")
    }

    private var tableButton: some View {
        Button(T("report.csv"), action: shareTable).buttonStyle(QuietButtonStyle()).accessibilityIdentifier("report.csv")
    }

    private func draw() {
        data = DoctorReport.pdf(readings: readings, period: period, target: people.active.target, name: people.active.name)
    }

    /// Die Datei entsteht erst beim Teilen und wird danach gelöscht.
    private func sharePDF() { share(data, name: T("report.file.pdf")) }

    private func shareTable() {
        let values = Insights.within(readings, days: period.days)
        let text = Insights.csv([Insights.ExportGroup(name: people.active.name, readings: values)])
        share(Data(text.utf8), name: T("report.file.csv"))
    }

    private func share(_ data: Data, name: String) {
        do {
            sharing = SharedFile(url: try ShareFiles.write(data, name: name))
        } catch {
            fileFailed = true
        }
    }
}

struct PDFPreview: UIViewRepresentable {
    let data: Data

    final class Coordinator { var shown: Data? }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.pageBreakMargins = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)
        view.backgroundColor = UIColor(Praxis.paper)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {
        guard !data.isEmpty, context.coordinator.shown != data else { return }
        context.coordinator.shown = data
        view.document = PDFDocument(data: data)
    }
}
