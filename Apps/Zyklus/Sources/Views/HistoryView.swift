import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf (Entwurf Verlauf-A1): drei Kennzahlen, je Zyklus ein Balken (Periode, fruchtbar geschätzt) mit häufigsten
/// Merkmalen, darunter „Bericht für die Frauenärztin“. Muster über alle Zyklen mit Abo.
struct HistoryView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var showReport = false

    private var values: [DayValue] { logs.map(\.value) }
    private var spans: [PeriodSpan] { Diary.periodSpans(logs) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PremiumMetrics.section) {
                    VStack(spacing: 2) {
                        Text(T("tab.history")).textRole(.title)
                        Text(T("hist.sub")).textRole(.note).foregroundStyle(Color.readableSecondary)
                    }
                    .padding(.top, PremiumMetrics.tight)
                    if spans.count < 2 {
                        EmptyStateView(systemImage: "chart.bar", title: T("hist.empty.title"), message: T("hist.empty.body"))
                    } else {
                        stats
                        cycles
                        if core.purchases.hasAccess { patterns } else { patternsLocked }
                    }
                    Button { showReport = true } label: { Label(T("hist.report"), systemImage: "doc.text") }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(spans.isEmpty)
                }
                .padding(.horizontal, PremiumMetrics.outer)
                .padding(.bottom, PremiumMetrics.section)
            }
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showReport) { ReportSheet(values: values) }
        }
    }

    private var stats: some View {
        let s = CycleMath.stats(spans)
        return HStack(spacing: 10) {
            statTile(s.averageCycle.map { $0.oneDecimal } ?? "–", T("hist.avgCycle"))
            statTile(s.averagePeriod.map { $0.oneDecimal } ?? "–", T("hist.avgPeriod"))
            statTile(s.spread.map { "± \(($0 + 1) / 2)" } ?? "–", T("hist.spread"))
        }
    }

    private func statTile(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).textRole(.figure)
            Text(label).textRole(.note).foregroundStyle(Color.readableSecondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 84)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.secondary.opacity(0.22)))
        .accessibilityElement(children: .combine)
    }

    private var cycles: some View {
        let rows = CycleReport.rows(logs: values, limit: 12)
        let maxLen = max(32, rows.compactMap(\.cycleLength).max() ?? 32)
        return Card(padding: 0) {
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                    if i > 0 { Divider().padding(.leading, 16) }
                    CycleRow(row: r, scale: maxLen)
                }
            }
        }
    }

    private var patterns: some View {
        let counts = Dictionary(grouping: values.filter(\.isPeriod).flatMap(\.symptoms), by: { $0 }).mapValues(\.count)
        let periodDays = max(1, values.filter(\.isPeriod).count)
        let top = counts.sorted { $0.value > $1.value }.prefix(5)
        return Card {
            VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                Text(T("hist.patterns")).textRole(.bodyStrong)
                if top.isEmpty { Text(T("hist.patterns.none")).textRole(.note).foregroundStyle(Color.readableSecondary) }
                ForEach(Array(top), id: \.key) { item in
                    let s = item.key
                    let share = Double(item.value) / Double(periodDays)
                    HStack {
                        Text(s.title).textRole(.body)
                        Spacer()
                        Capsule().fill(Palette.quiet).frame(width: 110, height: 8)
                            .overlay(alignment: .leading) { Capsule().fill(Palette.garnet).frame(width: 110 * min(1, share), height: 8) }
                        Text("\(Int((share * 100).rounded())) %").textRole(.note).foregroundStyle(Color.readableSecondary).frame(width: 48, alignment: .trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var patternsLocked: some View {
        Button { core.isPaywallPresented = true } label: {
            Card {
                HStack(spacing: PremiumMetrics.row) {
                    Image(systemName: "chart.bar.xaxis").foregroundStyle(Palette.garnet)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("hist.patterns")).textRole(.bodyStrong).foregroundStyle(.primary)
                        Text(T("hist.patterns.locked")).textRole(.note).foregroundStyle(Color.readableSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(Color.readableSecondary)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

/// Eine Zeile je Zyklus: Beginn, Länge, Balken (Periode Granat, fruchtbar geschätzt Salbei), häufigste Merkmale.
struct CycleRow: View {
    let row: CycleReport.Row
    let scale: Int

    var body: some View {
        HStack(alignment: .top, spacing: PremiumMetrics.row) {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.start.dayMonth).textRole(.bodyStrong)
                Text(row.cycleLength.map { T("hist.days", $0) } ?? T("hist.running")).textRole(.note).foregroundStyle(Color.readableSecondary)
            }
            .frame(width: 86, alignment: .leading)
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { g in
                    let unit = g.size.width / CGFloat(scale)
                    let len = row.cycleLength ?? scale / 2
                    ZStack(alignment: .leading) {
                        Capsule().fill(Palette.quiet).frame(width: unit * CGFloat(len), height: 8)
                        if CycleSettings.load().showFertile && FertileWindow.enabled, let l = row.cycleLength {
                            Capsule().fill(Palette.sage.opacity(0.7))
                                .frame(width: unit * CGFloat(CycleMath.fertileBefore + CycleMath.fertileAfter + 1), height: 8)
                                .offset(x: unit * CGFloat(l - CycleMath.lutealDays - CycleMath.fertileBefore - 1))
                        }
                        Capsule().fill(Palette.garnet).frame(width: unit * CGFloat(row.periodLength), height: 8)
                    }
                }
                .frame(height: 8)
                Text(row.topSymptoms.isEmpty ? T("hist.noSymptoms") : row.topSymptoms.map(\.title).joined(separator: ", "))
                    .textRole(.note).foregroundStyle(Color.readableSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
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
                } footer: { Text(T("report.footer")).textRole(.note) }
                Section {
                    ShareLink(item: CycleReport.file(CycleReport.pdf(logs: values, limit: all ? nil : 3), name: T("report.file.pdf"))) {
                        Label(T("report.share.pdf"), systemImage: "doc.richtext")
                    }
                    .simultaneousGesture(TapGesture().onEnded { badges.evaluate("report", when: true) })
                    ShareLink(item: CycleReport.file(Data(CycleReport.csv(logs: values).utf8), name: T("report.file.csv"))) {
                        Label(T("report.share.csv"), systemImage: "tablecells")
                    }
                } footer: { Text(T("report.private")).textRole(.note) }
            }
            .navigationTitle(T("hist.report"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }
}
