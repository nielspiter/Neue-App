import SwiftUI
import SwiftData
import PhotoCore

/// Start: Verkaufsbrett (fertig, online, verkauft) und die Aufgaben, die jetzt dran sind.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \SaleItem.createdAt, order: .reverse) private var items: [SaleItem]
    let onScan: () -> Void
    let onShowItems: () -> Void

    private var summary: Planner.Summary { Planner.summary(of: items) }
    private var actions: [Planner.Action] { Planner.actions(for: items) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    board
                    if items.isEmpty {
                        firstCard
                    } else {
                        SectionHeader(T("home.todo"), trailing: actions.isEmpty ? nil : "\(actions.count)")
                        if actions.isEmpty {
                            Card {
                                VStack(alignment: .leading, spacing: 10) {
                                    Label(T("home.todo.none"), systemImage: "checkmark.circle.fill")
                                        .font(theme.font(.headline, weight: .bold)).foregroundStyle(.green)
                                    Text(T("home.todo.none.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                    Button(action: onScan) { Label(T("scan.button"), systemImage: theme.scanSymbol) }
                                        .buttonStyle(.secondary)
                                }
                            }
                        }
                        ForEach(actions.prefix(5)) { action in
                            NavigationLink { ItemDetailView(item: action.item) } label: { ActionRow(action: action) }
                                .buttonStyle(.plain)
                        }
                        if actions.count > 5 {
                            Button(T("home.all"), action: onShowItems)
                                .font(theme.font(.subheadline, weight: .semibold))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    tipCard
                    SectionHeader(T("home.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 96)
            }
            .screenBackground()
            .navigationTitle("Verkaufsklar")
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "text.below.photo", tint: theme.accent)
                    }
                }
            }
        }
    }

    /// Verkaufsbrett: drei Spalten wie an einer Pinnwand, darunter das Geld.
    private var board: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                column(value: summary.ready, label: T("home.col.ready"), icon: "doc.text.fill", tint: .orange)
                Divider()
                column(value: summary.listed, label: T("home.col.listed"), icon: "antenna.radiowaves.left.and.right", tint: theme.accent)
                Divider()
                column(value: summary.sold, label: T("home.col.sold"), icon: "checkmark.seal.fill", tint: .green)
            }
            .frame(height: 104)
            Divider()
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.earned")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Text(Money.format(summary.earned)).font(theme.heading(.title2)).monospacedDigit()
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(T("home.open")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Text(Money.format(summary.openValue)).font(theme.heading(.title2)).monospacedDigit()
                        .foregroundStyle(theme.accent)
                }
            }
            .padding(16)
        }
        .cardSurface()
        .accessibilityElement(children: .combine)
    }

    private func column(value: Int, label: String, icon: String, tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.subheadline.weight(.semibold)).foregroundStyle(tint)
            Text("\(value)").font(.system(size: 30, weight: .bold, design: theme.fontDesign)).monospacedDigit()
            Text(label).font(theme.font(.caption)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private var firstCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("home.first.title")).font(theme.heading(.title3))
                ForEach([T("home.first.1"), T("home.first.2"), T("home.first.3")], id: \.self) { line in
                    Label(line, systemImage: "checkmark")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                }
                Button(action: onScan) { Label(T("scan.button"), systemImage: theme.scanSymbol) }
                    .buttonStyle(.primary)
                    .padding(.top, 4)
            }
        }
    }

    /// Ein Verkaufstipp, der jeden Tag wechselt.
    private var tipCard: some View {
        let tips = (1...8).map { T("tip.\($0)") }
        let index = (Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 0) % tips.count
        return Card {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("home.tip"), systemImage: "lightbulb.fill")
                    .font(theme.font(.caption, weight: .bold))
                    .foregroundStyle(theme.accent)
                Text(tips[index]).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Eine Aufgabe: was zu tun ist, bei welchem Gegenstand.
struct ActionRow: View {
    @Environment(\.theme) private var theme
    let action: Planner.Action

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 12) {
                ItemThumb(data: action.item.thumbnail, symbol: action.item.analysis?.item.symbol ?? "shippingbox.fill", size: 50)
                VStack(alignment: .leading, spacing: 3) {
                    Label(title, systemImage: icon)
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(tint)
                    Text(action.item.title).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var currency: String { action.item.analysis?.currency ?? "EUR" }

    private var title: String {
        switch action.kind {
        case .post(let platform): return T("action.post", Platforms.name(platform))
        case .lowerPrice(let price): return T("action.lower", Money.format(price, currency: currency))
        case .handOver: return action.item.analysis?.shipping.isPickupOnly == true ? T("action.pickup") : T("action.ship")
        case .remove(let platform): return T("action.remove", Platforms.name(platform))
        }
    }

    private var icon: String {
        switch action.kind {
        case .post: return "arrow.up.circle.fill"
        case .lowerPrice: return "arrow.down.circle.fill"
        case .handOver: return "shippingbox.fill"
        case .remove: return "trash.circle.fill"
        }
    }

    private var tint: Color {
        switch action.kind {
        case .post: return theme.accent
        case .lowerPrice: return .orange
        case .handOver: return .purple
        case .remove: return .red
        }
    }
}
