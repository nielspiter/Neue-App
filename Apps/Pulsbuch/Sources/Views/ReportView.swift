import SwiftUI
import SwiftData
import Charts
import PhotoCore
import PDFKit

/// Bericht nach Design-Abstimmung (Astra Runde 1/2): je Messung eine Spanne vom unteren bis zum oberen Wert (voll = morgens,
/// hell = abends), zwei beschriftete Ziellinien (oberer und unterer Wert getrennt, nur wenn ein Ziel eingetragen ist), Achse in
/// mmHg, Durchschnitte je Tageszeit mit Anzahl, dann „PDF für die Praxis“ mit Vorschau vor dem Teilen; CSV gratis.
struct ReportView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Reading.date) private var readings: [Reading]
    @State private var period: Period = .week
    @State private var target = TargetRange.load()
    @State private var showPreview = false
    @AppStorage("pulsbuch.reportName") private var name = ""

    private var values: [ReadingValue] { Insights.within(readings.map(\.value), days: period.days) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PraxisTitle(text: T("tab.report"), sub: T("report.count", values.count))
                    HStack(spacing: 8) {
                        ForEach([Period.week, .month, .quarter]) { p in
                            Button { period = p } label: {
                                Text(p.title).font(Praxis.text(16, .semibold))
                                    .padding(.horizontal, 12).frame(minHeight: 44)
                                    .foregroundStyle(period == p ? Color.white : Praxis.ink)
                                    .background(period == p ? Praxis.accent : Praxis.paper, in: RoundedRectangle(cornerRadius: Praxis.radius))
                                    .overlay(RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(period == p ? Praxis.accent : Praxis.line, lineWidth: Praxis.border))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(period == p ? .isSelected : [])
                        }
                    }
                    if period.needsPremiumForChart && !core.purchases.hasAccess {
                        lockedChart
                    } else {
                        chart
                    }
                    averages
                    ShareLink(item: csvURL) {
                        Text(T("report.csv")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.accent)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .disabled(values.isEmpty)
                    TextField(T("report.name.field"), text: $name)
                        .font(Praxis.text(17))
                        .padding(12)
                        .overlay(RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(Praxis.line, lineWidth: Praxis.border))
                    NotADoctorLine()
                }
                .padding(.bottom, 16)
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 8)
            }
            Button { showPreview = true } label: { Text(T("report.preview")) }
                .buttonStyle(ActionButtonStyle())
                .disabled(values.isEmpty)
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 10)
        }
        .background(Praxis.paper)
        .onAppear { target = TargetRange.load() }
        .sheet(isPresented: $showPreview) { preview }
    }

    // MARK: Diagramm

    private var chart: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 14) {
                legendSwatch(filled: true)
                Text(T("daypart.morning")).font(Praxis.text(15))
                legendSwatch(filled: false)
                Text(T("daypart.evening")).font(Praxis.text(15))
            }
            .foregroundStyle(Praxis.ink)
            Text(T("report.chart.span")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            if values.isEmpty {
                Text(T("history.empty.message")).font(Praxis.text(17)).foregroundStyle(Praxis.mute).frame(height: 160)
            } else {
                Chart {
                    ForEach(Array(values.enumerated()), id: \.offset) { _, r in
                        BarMark(x: .value(T("report.col.date"), r.date, unit: .hour),
                                yStart: .value("mmHg", r.diastolic), yEnd: .value("mmHg", r.systolic), width: .fixed(period == .week ? 10 : 4))
                            .foregroundStyle(r.daypart == .evening ? Praxis.data.opacity(0.3) : Praxis.data)
                    }
                    if let target {
                        RuleMark(y: .value("mmHg", target.systolicBelow))
                            .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 4])).foregroundStyle(Praxis.ink)
                            .annotation(position: .top, alignment: .leading) {
                                Text(T("report.target.top", target.systolicBelow)).font(Praxis.text(15, .semibold)).foregroundStyle(Praxis.ink)
                            }
                        RuleMark(y: .value("mmHg", target.diastolicBelow))
                            .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 4])).foregroundStyle(Praxis.ink)
                            .annotation(position: .bottom, alignment: .leading) {
                                Text(T("report.target.bottom", target.diastolicBelow)).font(Praxis.text(15, .semibold)).foregroundStyle(Praxis.ink)
                            }
                    }
                }
                .chartYScale(domain: 50...max(170, (values.map(\.systolic).max() ?? 160) + 10))
                .chartYAxis {
                    AxisMarks(position: .leading, values: .stride(by: 20)) { _ in
                        AxisGridLine().foregroundStyle(Praxis.soft)
                        AxisValueLabel().font(Praxis.number(14, .regular, relativeTo: .footnote))
                    }
                }
                .chartYAxisLabel("mmHg", position: .topLeading)
                .frame(height: 260)
                .accessibilityLabel(T("report.chart.title"))
            }
        }
    }

    private func legendSwatch(filled: Bool) -> some View {
        Rectangle().fill(filled ? Praxis.data : Praxis.data.opacity(0.3)).frame(width: 12, height: 16)
            .accessibilityHidden(true)
    }

    private var averages: some View {
        let me = Insights.morningEvening(values, days: period.days ?? 100_000)
        return VStack(spacing: 0) {
            Rectangle().fill(Praxis.line).frame(height: 1)
            averageRow(T("daypart.morning"), me.morning)
            averageRow(T("daypart.evening"), me.evening)
        }
    }

    private func averageRow(_ title: String, _ avg: Average?) -> some View {
        LedgerRow(label: T("report.avg.row", title, avg?.count ?? 0)) {
            Text(avg?.text ?? "–").font(Praxis.number(22)).foregroundStyle(Praxis.ink)
        }
    }

    private var lockedChart: some View {
        PraxisSheet {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("report.locked")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                Button(T("report.unlock")) { core.isPaywallPresented = true }
                    .font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.accent).frame(minHeight: 44)
            }
        }
    }

    // MARK: Vorschau vor dem Teilen

    private var preview: some View {
        let url = pdfURL
        return NavigationStack {
            PDFPreview(url: url)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(T("report.pdf"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { showPreview = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        ShareLink(item: url, preview: SharePreview(T("report.title"), image: Image(systemName: "doc.text"))) {
                            Text(T("report.share"))
                        }
                        .simultaneousGesture(TapGesture().onEnded { noteShared() })
                    }
                }
        }
    }

    private var pdfURL: URL {
        DoctorReport.file(DoctorReport.pdf(readings: readings.map(\.value), period: period, target: target, name: name),
                          name: T("report.file.pdf"))
    }

    private var csvURL: URL {
        DoctorReport.file(Data(Insights.csv(values).utf8), name: T("report.file.csv"))
    }

    private func noteShared() {
        Achievements.evaluate(readings: readings.map(\.value), badges: badges, sharedReport: true)
    }
}

/// Zeigt das PDF so, wie die Praxis es bekommt.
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
