import SwiftUI
import SwiftData
import PhotoCore

/// „Wache“ (SOLL.md P5): Abstand zum Wunschpreis ist die Hauptinfo, der Preis steht groß rechts.
struct WatchListView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Query(sort: \Watch.createdAt, order: .reverse) private var all: [Watch]

    private var watches: [Watch] {
        all.filter { !$0.archived && !$0.isPurchased }.sorted {
            (PriceRules.fill(current: $0.current, target: $0.targetPrice)) > (PriceRules.fill(current: $1.current, target: $1.targetPrice))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    if watches.isEmpty {
                        intro
                    } else {
                        ForEach(watches) { w in
                            NavigationLink(value: w.uuid) { WatchRow(watch: w) }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) { delete(w) } label: { Label(T("action.delete"), systemImage: "trash") }
                                }
                            Rectangle().fill(Palette.hair).frame(height: 1)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .refreshable {
                await WatchService.checkAll(watches, force: true)
                try? context.save()
            }
            .background(Palette.paper)
            .navigationDestination(for: UUID.self) { id in
                if let w = all.first(where: { $0.uuid == id }) { WatchDetailView(watch: w) }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("tab.watch")).font(Typo.head(44)).foregroundStyle(Palette.ink)
            let reached = watches.filter { PriceRules.gap(current: $0.current, target: $0.targetPrice) == 0 }.count
            Text(T("list.summary", watches.count, reached))
                .font(Typo.text(15, .medium)).foregroundStyle(Palette.muted)
            GaugeRule().padding(.top, 10).padding(.bottom, 4)
        }
        .padding(.top, 16)
    }

    /// Kein zentrierter Leer-Zustand: drei Wege links ausgerichtet, wie eine Gebrauchsanleitung auf der Latte.
    private var intro: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(T("intro.title")).font(Typo.head(26, .title)).foregroundStyle(Palette.ink).padding(.top, 18)
            ForEach(Array(["intro.1", "intro.2", "intro.3"].enumerated()), id: \.offset) { i, key in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text("0\(i + 1)").font(Typo.price(20, .bold)).foregroundStyle(Palette.accent)
                    Text(T(key)).font(Typo.text(16)).foregroundStyle(Palette.ink)
                }
            }
            BlockButton(title: T("add.title"), symbol: "plus") { nav.showAdd = true }
                .padding(.top, 8)
        }
    }

    private func delete(_ w: Watch) {
        context.delete(w)
        try? context.save()
    }
}

struct WatchRow: View {
    let watch: Watch

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(watch.displayShop.upper).font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1)
                    Text(watch.title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink).lineLimit(2)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    HStack(spacing: 6) {
                        TrendMark(trend: watch.trend)
                        Text(watch.current.map { $0.money(watch.currency) } ?? "–")
                            .font(Typo.price(24)).foregroundStyle(Palette.ink)
                    }
                    status
                }
            }
            PegelBar(fill: PriceRules.fill(current: watch.current, target: watch.targetPrice), height: 10)
        }
        .padding(.vertical, 16)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var status: some View {
        if let gap = PriceRules.gap(current: watch.current, target: watch.targetPrice), let target = watch.targetPrice {
            if gap == 0 {
                Text(T("status.reached").upper).font(Typo.label).foregroundStyle(Palette.onMark)
                    .padding(.horizontal, 6).padding(.vertical, 2).background(Palette.mark)
            } else {
                Text(T("status.gap", gap.money(watch.currency), target.money(watch.currency)))
                    .font(Typo.text(12.5, .medium, .caption)).foregroundStyle(Palette.muted)
            }
        } else if !watch.lastError.isEmpty {
            Text(PriceRules.errorText(watch.lastError)).font(Typo.text(12.5, .medium, .caption)).foregroundStyle(Palette.up)
        }
    }
}
