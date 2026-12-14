import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Bericht (Entwurf Bericht-A1): Diagramm vor dem eigenen Zielbereich, Mittel morgens/abends/Puls, PDF und CSV für den Arzt (gratis).
struct ReportView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Reading.date) private var readings: [Reading]
    @State private var period: Period = .month
    @State private var target = TargetRange.load()
    @AppStorage("pulsbuch.reportName") private var name = ""

    private var values: [ReadingValue] { Insights.within(readings.map(\.value), days: period.days) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    Picker(T("history.period"), selection: $period) {
                        ForEach([Period.week, .month, .quarter]) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    if period.needsPremiumForChart && !core.purchases.hasAccess {
                        lockedChart
                    } else {
                        chartCard
                    }
                    let me = Insights.morningEvening(values, days: period.days ?? 100_000)
                    let all = Insights.average(values)
                    HStack(spacing: PremiumMetrics.tight) {
                        tile(T("daypart.morning"), me.morning?.text)
                        tile(T("daypart.evening"), me.evening?.text)
                        tile(T("entry.pulse"), all.map { "\($0.pulse)" })
                    }
                    if let all {
                        Text(T("report.pp", all.systolic - all.diastolic)).textRole(.note).foregroundStyle(Color.readableSecondary)
                    }

                    ShareLink(item: pdfURL, preview: SharePreview(T("report.title"), image: Image(systemName: "doc.text"))) {
                        Label(T("report.pdf"), systemImage: "doc.text")
                    }
                    .buttonStyle(.primary)
                    .disabled(values.isEmpty)
                    .simultaneousGesture(TapGesture().onEnded { noteShared() })

                    ShareLink(item: csvURL) {
                        Label(T("report.csv"), systemImage: "tablecells")
                    }
                    .buttonStyle(.secondary)
                    .disabled(values.isEmpty)

                    TextField(T("report.name.field"), text: $name)
                        .textRole(.body)
                        .padding(12)
                        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    NotADoctorLine()
                }
                .padding(PremiumMetrics.outer)
            }
            .screenBackground()
            .navigationTitle(T("tab.report"))
            .onAppear { target = TargetRange.load() }
        }
    }

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
                Text(T("report.chart.title")).textRole(.note).foregroundStyle(Color.readableSecondary)
                if values.isEmpty {
                    Text(T("history.empty.message")).textRole(.body).frame(height: 180)
                } else {
                    Chart {
                        if let target, let first = values.first?.date, let last = values.last?.date {
                            RectangleMark(xStart: .value("von", first), xEnd: .value("bis", last),
                                          yStart: .value("min", 50), yEnd: .value("max", target.systolicBelow))
                                .foregroundStyle(Color(hex: 0xDDEFE9).opacity(0.6))
                        }
                        ForEach(Array(values.enumerated()), id: \.offset) { _, r in
                            LineMark(x: .value(T("report.col.date"), r.date), y: .value("mmHg", r.systolic), series: .value("s", "sys"))
                                .foregroundStyle(AppRecipe.theme.accent)
                            PointMark(x: .value(T("report.col.date"), r.date), y: .value("mmHg", r.systolic))
                                .foregroundStyle(AppRecipe.theme.accent).symbolSize(20)
                            LineMark(x: .value(T("report.col.date"), r.date), y: .value("mmHg", r.diastolic), series: .value("s", "dia"))
                                .foregroundStyle(AppRecipe.apricot)
                            PointMark(x: .value(T("report.col.date"), r.date), y: .value("mmHg", r.diastolic))
                                .foregroundStyle(AppRecipe.apricot).symbolSize(20)
                        }
                    }
                    .chartYScale(domain: 50...max(170, (values.map(\.systolic).max() ?? 160) + 10))
                    .frame(height: 200)
                    .accessibilityLabel(T("report.chart.title"))
                    HStack(spacing: PremiumMetrics.row) {
                        Label(T("entry.sys"), systemImage: "circle.fill").foregroundStyle(AppRecipe.theme.accent)
                        Label(T("entry.dia"), systemImage: "circle.fill").foregroundStyle(AppRecipe.apricot)
                        if target != nil { Label(T("report.legend.target"), systemImage: "square.fill").foregroundStyle(Color(hex: 0x9FCDBF)) }
                    }
                    .textRole(.note)
                }
            }
        }
    }

    private var lockedChart: some View {
        Card {
            VStack(spacing: PremiumMetrics.tight) {
                Image(systemName: "lock").font(.title2).foregroundStyle(AppRecipe.theme.accent)
                Text(T("report.locked")).textRole(.body).multilineTextAlignment(.center)
                Button(T("report.unlock")) { core.isPaywallPresented = true }.buttonStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 180)
        }
    }

    private func tile(_ title: String, _ value: String?) -> some View {
        Card(padding: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).textRole(.note).foregroundStyle(Color.readableSecondary)
                Text(value ?? "–").textRole(.bodyStrong)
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
