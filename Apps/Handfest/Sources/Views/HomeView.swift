import SwiftUI
import SwiftData
import PhotoCore

/// Start: was gerade am dringendsten ist, der nächste Schritt und Wartungs-Tipps zur Jahreszeit.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \RepairCase.createdAt, order: .reverse) private var cases: [RepairCase]
    let onScan: () -> Void

    private var open: [RepairCase] { Ledger.sortedOpen(cases) }
    private var summary: Ledger.Summary { Ledger.summary(of: cases) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let top = open.first {
                        nextStep(top)
                    } else {
                        emptyHero
                    }
                    if !cases.isEmpty {
                        HStack(spacing: 10) {
                            StatTile(value: "\(summary.openCount)", label: T("home.open"), systemImage: "wrench.and.screwdriver.fill")
                            StatTile(value: "\(summary.doneCount)", label: T("home.done"), systemImage: "checkmark.seal.fill")
                            StatTile(value: Euro.approx(summary.saved), label: T("home.saved"), systemImage: "eurosign.circle.fill")
                        }
                    }
                    if open.count > 1 {
                        SectionHeader(T("home.alsoOpen"))
                        ForEach(open.dropFirst().prefix(3)) { item in
                            NavigationLink { CaseDetailView(item: item) } label: { CaseRow(item: item) }
                                .buttonStyle(.plain)
                        }
                    }
                    SeasonCard()
                    if !core.purchases.hasAccess {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "camera.viewfinder", tint: theme.accent)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            // Platz für den schwebenden Foto-Knopf der Menüleiste, damit er keinen Inhalt verdeckt.
            .contentMargins(.bottom, 72, for: .scrollContent)
            .screenBackground()
            .navigationTitle(T("home.title"))
        }
    }

    private var emptyHero: some View {
        Card(padding: 22) {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: "wrench.and.screwdriver.fill")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(theme.gradient)
                Text(T("home.empty.title")).font(theme.heading(.title2))
                Text(T("home.empty.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                FlowLayout(spacing: 6) {
                    Chip(T("home.example.1"), systemImage: "drop.fill")
                    Chip(T("home.example.2"), systemImage: "square.grid.3x3.fill")
                    Chip(T("home.example.3"), systemImage: "door.left.hand.closed")
                    Chip(T("home.example.4"), systemImage: "humidity.fill")
                }
                Label(T("home.empty.hint"), systemImage: "arrow.down.circle.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accent)
            }
        }
    }

    private func nextStep(_ item: RepairCase) -> some View {
        let step = item.analysis.flatMap { analysis -> Planner.Step? in
            let steps = Planner.steps(path: item.path, analysis: analysis, isTenant: AppRecipe.isTenant)
            let done = Planner.completed(steps, done: item.doneSteps, quotes: item.quotes, checkedDIY: item.checkedDIY,
                                         diyStepCount: analysis.diy.steps.count, isFinished: item.isDone)
            return Planner.current(steps, completed: done)
        }
        return Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(item.severity.isPressing ? T("home.urgent") : T("next.label"))
                        .font(theme.font(.caption, weight: .bold))
                        .foregroundStyle(item.severity.isPressing ? .red : theme.accent)
                    Spacer()
                    SeverityPill(severity: item.severity)
                }
                HStack(spacing: 14) {
                    CaseThumb(photo: item.photo, category: item.category, size: 60)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title).font(theme.heading(.headline)).fixedSize(horizontal: false, vertical: true)
                        if let step {
                            Text(step.title).font(theme.font(.subheadline, weight: .semibold))
                            Text(step.detail).font(theme.font(.footnote)).foregroundStyle(.secondary).lineLimit(2)
                        }
                    }
                }
                NavigationLink { CaseDetailView(item: item) } label: {
                    Label(T("next.open"), systemImage: "arrow.right")
                }
                .buttonStyle(.primary)
                Button(action: onScan) { Label(T("next.newScan"), systemImage: "camera") }
                    .buttonStyle(.secondary)
            }
        }
    }
}

/// Zeile eines Schadens in Listen.
struct CaseRow: View {
    @Environment(\.theme) private var theme
    let item: RepairCase

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                CaseThumb(photo: item.photo, category: item.category)
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title).font(theme.font(.headline, weight: .semibold)).lineLimit(2)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if item.isDone {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(theme.accent).font(.title3)
                        .accessibilityLabel(T("case.done"))
                } else {
                    Image(systemName: item.severity.symbol).foregroundStyle(item.severity.tint)
                        .accessibilityLabel(item.severity.title)
                }
            }
        }
    }

    private var subtitle: String {
        let way = item.path == .diy ? T("case.path.diy") : item.path == .pro ? T("case.path.pro") : T("case.path.open")
        if item.isDone { return T("row.done", way, Euro.amount(item.finalCost)) }
        if let analysis = item.analysis { return "\(way) · \(Money.range(analysis.proCost))" }
        return way
    }
}

/// Wartung zur Jahreszeit: drei kleine Dinge, die teure Schäden verhindern.
struct SeasonCard: View {
    @Environment(\.theme) private var theme

    static func season(month: Int) -> String {
        switch month {
        case 3...5: return "spring"
        case 6...8: return "summer"
        case 9...11: return "autumn"
        default: return "winter"
        }
    }

    private var season: String { SeasonCard.season(month: Calendar.current.component(.month, from: .now)) }

    var body: some View {
        TitledCard(title: T("season.\(season)"), systemImage: "calendar.badge.clock") {
            Text(T("season.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            BulletList(items: [T("season.\(season).1"), T("season.\(season).2"), T("season.\(season).3")], symbol: "checkmark.circle")
        }
    }
}
