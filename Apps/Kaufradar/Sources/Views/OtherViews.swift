import SwiftUI
import SwiftData
import PhotoCore

/// Merkliste: offene, gekaufte und vorbeigelassene Funde.
struct WatchlistView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @State private var filter: Filter = .open
    let onScan: () -> Void

    enum Filter: String, CaseIterable, Identifiable {
        case open, bought, passed
        var id: String { rawValue }
        var title: String { T("watch.\(rawValue)") }
        var systemImage: String {
            switch self {
            case .open: return "scope"
            case .bought: return "bag.fill"
            case .passed: return "xmark.circle"
            }
        }
        func matches(_ find: Find) -> Bool {
            switch self {
            case .open: return find.status.isOpen
            case .bought: return find.status.isBought
            case .passed: return find.status == .passed
            }
        }
    }

    private var shown: [Find] { finds.filter(filter.matches) }

    var body: some View {
        NavigationStack {
            Group {
                if finds.isEmpty {
                    EmptyStateView(systemImage: "bookmark", title: T("watch.empty.title"), message: T("watch.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    VStack(spacing: 0) {
                        filterBar
                        if shown.isEmpty {
                            EmptyStateView(systemImage: filter.systemImage, title: T("watch.none.\(filter.rawValue)"),
                                           message: T("watch.none.body"))
                                .frame(maxHeight: .infinity)
                        } else {
                            List {
                                ForEach(shown) { find in
                                    NavigationLink { FindDetailView(find: find) } label: { FindRow(find: find) }
                                        .listRowSeparator(.hidden)
                                        .listRowBackground(Color.clear)
                                        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 12))
                                }
                                .onDelete { offsets in
                                    offsets.map { shown[$0] }.forEach { context.delete($0) }
                                    try? context.save()
                                }
                            }
                            .listStyle(.plain)
                            .scrollContentBackground(.hidden)
                        }
                    }
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.watch"))
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Filter.allCases) { option in
                    let count = finds.filter(option.matches).count
                    let selected = option == filter
                    Button {
                        Haptics.tick()
                        withAnimation(.snappy) { filter = option }
                    } label: {
                        Label("\(option.title) · \(count)", systemImage: option.systemImage)
                            .font(theme.font(.subheadline, weight: .semibold))
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .foregroundStyle(selected ? theme.onAccent : .primary)
                            .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.1)), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
    }
}

/// Bilanz: gespart gegenüber Marktwert, Gewinn aus Weiterverkäufen, beste Käufe, Abzeichen.
struct BalanceView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Find.createdAt) private var finds: [Find]
    let onScan: () -> Void

    private var summary: Deal.Summary { Deal.summary(of: finds) }

    /// Käufe mit der größten Ersparnis.
    private var best: [(find: Find, saved: Double)] {
        finds.filter { $0.status.isBought }
            .compactMap { (find: Find) -> (find: Find, saved: Double)? in
                guard let analysis = find.analysis else { return nil }
                return (find: find, saved: Deal.savings(price: find.paidPrice, market: analysis.market))
            }
            .sorted { $0.saved > $1.saved }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Card(padding: 20) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(T("balance.saved")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                CountUp(max(summary.saved, 0), font: .system(size: 48, weight: .heavy, design: theme.fontDesign))
                                Text("€").font(theme.font(.title2, weight: .bold))
                            }
                            .foregroundStyle(Verdict.steal.color)
                            Text(T("balance.saved.sub", Money.format(summary.spent))).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    HStack(spacing: 10) {
                        StatTile(value: "\(summary.boughtCount)", label: T("balance.bought"), systemImage: "bag.fill")
                        StatTile(value: summary.averageDiscount.formatted(.percent.precision(.fractionLength(0))), label: T("balance.discount"), systemImage: "percent")
                        StatTile(value: Money.format(summary.flipProfit), label: T("balance.flip"), systemImage: "arrow.triangle.2.circlepath")
                    }
                    if best.isEmpty {
                        Card {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(T("balance.empty.title")).font(theme.font(.headline, weight: .bold))
                                Text(T("balance.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                Button(action: onScan) { Label(T("scan.button"), systemImage: "scope") }
                                    .buttonStyle(.secondary)
                            }
                        }
                    } else {
                        SectionHeader(T("balance.best"))
                        Card {
                            VStack(spacing: 12) {
                                ForEach(Array(best.prefix(3).enumerated()), id: \.offset) { index, entry in
                                    HStack(spacing: 12) {
                                        Text("\(index + 1)")
                                            .font(theme.font(.headline, weight: .heavy))
                                            .frame(width: 30, height: 30)
                                            .background(theme.accent.opacity(0.14), in: Circle())
                                            .foregroundStyle(theme.accent)
                                        Text(entry.find.title).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                                        Spacer()
                                        Text((entry.saved >= 0 ? "−" : "+") + Money.format(abs(entry.saved), currency: entry.find.currency))
                                            .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                                            .foregroundStyle(entry.saved >= 0 ? Verdict.steal.color : Verdict.pricey.color)
                                    }
                                    .accessibilityElement(children: .combine)
                                }
                            }
                        }
                    }
                    SectionHeader(T("balance.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                    Text(T("balance.note")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.balance"))
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var purpose = AppRecipe.purpose(OnboardingStore.load())

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.purpose"), selection: $purpose) {
                        ForEach(Purpose.allCases) { Label($0.title, systemImage: $0.systemImage).tag($0) }
                    }
                    .onChange(of: purpose) { _, value in
                        var answers = OnboardingStore.load()
                        answers.values["purpose"] = value.rawValue
                        OnboardingStore.save(answers)
                    }
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.buying"))
                } footer: {
                    Text(T("profile.independent"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: Find.self)
        try? context.save()
        badges.reset()
    }
}
