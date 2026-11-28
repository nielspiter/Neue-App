import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Verlauf: Kurve der Farbstufe mit Spanne, Vorher/Nachher nebeneinander, Bilanz der Aufhellung, alle Fotos.
struct HistoryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]

    let onScan: () -> Void

    @State private var compareFirst = true

    var body: some View {
        NavigationStack {
            Group {
                if checks.isEmpty {
                    EmptyStateView(systemImage: "chart.line.uptrend.xyaxis", title: T("history.empty.title"),
                                   message: T("history.empty.body"), actionTitle: T("today.first.action"), action: onScan)
                } else {
                    content
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.history"))
        }
    }

    private var oldestFirst: [SmileCheck] { checks.sorted { $0.date < $1.date } }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                chartCard
                if checks.count >= 2 { compareCard }
                if let balance = WhiteningPlan.balance(checks: checks, since: WhiteningPlan.start) {
                    balanceCard(balance)
                }
                SmileCard(title: T("history.all"), systemImage: "photo.stack") {
                    ForEach(checks) { check in
                        HStack(spacing: 12) {
                            CheckPhoto(data: check.photo, height: 52).frame(width: 52)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("result.stage", check.stage, ShadeScale.count)).font(theme.font(.subheadline, weight: .bold))
                                Text(check.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                            }
                            Spacer()
                            ComparabilityMeter(value: check.comparability)
                        }
                        .contextMenu {
                            Button(role: .destructive) { delete(check) } label: { Label(T("history.delete"), systemImage: "trash") }
                        }
                    }
                    Text(T("history.delete.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }

    /// Oben = heller. Die Spanne je Foto als senkrechter Strich, gut vergleichbare Fotos als volle Punkte.
    private var chartCard: some View {
        SmileCard(title: T("history.chart"), systemImage: "chart.xyaxis.line") {
            Chart {
                ForEach(oldestFirst) { check in
                    RuleMark(
                        x: .value(T("history.axis.date"), check.date),
                        yStart: .value(T("history.axis.brightness"), 17 - check.highStage),
                        yEnd: .value(T("history.axis.brightness"), 17 - check.lowStage)
                    )
                    .foregroundStyle(theme.accentSecondary.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 8, lineCap: .round))
                    LineMark(x: .value(T("history.axis.date"), check.date),
                             y: .value(T("history.axis.brightness"), 17 - check.stage))
                        .foregroundStyle(theme.accent)
                        .interpolationMethod(.monotone)
                    PointMark(x: .value(T("history.axis.date"), check.date),
                              y: .value(T("history.axis.brightness"), 17 - check.stage))
                        .foregroundStyle(check.comparability == .poor ? Color.secondary : theme.accent)
                        .symbolSize(check.comparability == .good ? 90 : 45)
                }
            }
            .chartYScale(domain: 1...16)
            .chartYAxis {
                AxisMarks(values: [1, 8, 16]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let v = value.as(Int.self) { Text(v >= 16 ? T("ladder.light") : (v <= 1 ? T("ladder.dark") : "")) }
                    }
                }
            }
            .frame(height: 200)
            .accessibilityLabel(T("history.chart.a11y", checks.count))
            Text(T("history.chart.footer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var compareCard: some View {
        let newest = checks[0]
        let other = compareFirst ? oldestFirst[0] : checks[1]
        let trend = ShadeTrend.between(previous: other.stage, previousQuality: other.comparability,
                                       current: newest.stage, currentQuality: newest.comparability)
        return SmileCard(title: T("history.compare"), systemImage: "rectangle.split.2x1") {
            Picker(T("history.compare"), selection: $compareFirst) {
                Text(T("history.compare.first")).tag(true)
                Text(T("history.compare.previous")).tag(false)
            }
            .pickerStyle(.segmented)
            // Ergebnis vor den Fotos, damit es nicht unter dem schwebenden Kamera-Knopf liegt.
            ReasonRow(trend.title, because: trend.detail, systemImage: trend.symbol)
            HStack(spacing: 10) {
                comparePhoto(other)
                comparePhoto(newest)
            }
            SourceNote(.calculated, source: T("source.trend"))
        }
    }

    private func comparePhoto(_ check: SmileCheck) -> some View {
        VStack(spacing: 4) {
            CheckPhoto(data: check.photo, height: 150)
            Text(check.date.formatted(date: .abbreviated, time: .omitted)).font(theme.font(.caption, weight: .semibold))
            Text(T("result.stage", check.stage, ShadeScale.count)).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func balanceCard(_ trend: ShadeTrend) -> some View {
        SmileCard(title: T("history.balance"), systemImage: WhiteningPlan.method.symbol) {
            Text(T("history.balance.since", WhiteningPlan.method.title,
                   (WhiteningPlan.start ?? .now).formatted(date: .abbreviated, time: .omitted)))
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
            ReasonRow(trend.title, because: trend.detail, systemImage: trend.symbol)
            Text(WhiteningPlan.method.expectation).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func delete(_ check: SmileCheck) {
        context.delete(check)
        try? context.save()
    }
}
