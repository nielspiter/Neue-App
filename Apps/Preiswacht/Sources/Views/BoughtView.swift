import SwiftUI
import SwiftData
import PhotoCore

/// „Gekauft“ = Nachkauf-Wache (P6): bezahlter Preis gegen heutigen Preis, Tage bis Fristende, Kassenbon-Kante.
struct BoughtView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Watch.createdAt, order: .reverse) private var all: [Watch]

    private var bought: [Watch] {
        all.filter { $0.isPurchased && !$0.archived }.sorted { ($0.deadline ?? .distantFuture) < ($1.deadline ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("tab.bought")).font(Typo.head(44)).foregroundStyle(Palette.ink).padding(.top, 16)
                    Text(T("bought.lead")).font(Typo.text(15, .medium)).foregroundStyle(Palette.muted).padding(.top, 4)
                    GaugeRule().padding(.vertical, 12)
                    if bought.isEmpty {
                        Text(T("bought.empty")).font(Typo.text(16)).foregroundStyle(Palette.ink).padding(.top, 8)
                    }
                    ForEach(bought) { w in
                        NavigationLink(value: w.uuid) { ReceiptRow(watch: w) }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button { w.archived = true; try? context.save() } label: { Label(T("bought.done"), systemImage: "checkmark") }
                                Button(role: .destructive) { context.delete(w); try? context.save() } label: { Label(T("action.delete"), systemImage: "trash") }
                            }
                            .padding(.bottom, 18)
                    }
                }
                .padding(.horizontal, 20)
            }
            .background(Palette.paper)
            .navigationDestination(for: UUID.self) { id in
                if let w = all.first(where: { $0.uuid == id }) { WatchDetailView(watch: w) }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

/// Ein Kauf als Kassenbon: gezackte Unterkante, bezahlt / heute / Differenz in Festbreite.
struct ReceiptRow: View {
    let watch: Watch

    private var saving: Double? {
        guard let paid = watch.purchasePrice, let now = watch.current, now < paid - 0.004 else { return nil }
        return paid - now
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(watch.displayShop.upper).font(Typo.label).foregroundStyle(Palette.muted)
                Spacer()
                if let d = watch.deadline {
                    let left = PriceRules.daysLeft(until: d)
                    Text(left < 0 ? T("bought.expired") : T("bought.left", left)).font(Typo.label)
                        .foregroundStyle(left >= 0 && left <= 3 ? Palette.up : Palette.muted)
                }
            }
            Text(watch.title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            line(T("bought.paid"), watch.purchasePrice)
            line(T("bought.today"), watch.current)
            if let saving {
                HStack {
                    Text(T("bought.back").upper).font(Typo.label).foregroundStyle(Palette.onMark)
                        .padding(.horizontal, 6).padding(.vertical, 2).background(Palette.mark)
                    Spacer()
                    Text(saving.money(watch.currency)).font(Typo.price(22)).foregroundStyle(Palette.down)
                }
            }
        }
        .padding(14)
        .background(Palette.wash)
        .overlay(alignment: .bottom) { ZigZag().fill(Palette.paper).frame(height: 6).offset(y: 3) }
        .accessibilityElement(children: .combine)
    }

    private func line(_ label: String, _ value: Double?) -> some View {
        HStack {
            Text(label).font(Typo.text(14)).foregroundStyle(Palette.muted)
            Text(String(repeating: ".", count: 30)).font(Typo.price(12, .regular)).foregroundStyle(Palette.hair).lineLimit(1)
            Text(value.map { $0.money(watch.currency) } ?? "–").font(Typo.price(15, .semibold)).foregroundStyle(Palette.ink)
        }
    }
}

/// Gezackte Abrisskante eines Kassenbons.
struct ZigZag: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w: CGFloat = 8
        p.move(to: CGPoint(x: 0, y: rect.maxY))
        var x: CGFloat = 0
        while x < rect.width {
            p.addLine(to: CGPoint(x: x + w / 2, y: 0))
            p.addLine(to: CGPoint(x: min(x + w, rect.width), y: rect.maxY))
            x += w
        }
        p.closeSubpath()
        return p
    }
}
