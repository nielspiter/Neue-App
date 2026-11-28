import SwiftUI
import SwiftData
import PhotoCore

/// Haupteinstieg: der Stapel. Teile nacheinander fotografieren, je Teil die Angaben bestätigen,
/// Inserate als Liste mit Stand (Pilot, docs/KOMPROMISS.md).
struct StackView: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \ClosetItem.createdAt, order: .reverse) private var items: [ClosetItem]
    let onScan: () -> Void

    private var groups: [StackGroup] { Selling.stack(items) }
    private func count(_ status: StackStatus) -> Int { items.filter { Selling.stackStatus(of: $0) == status }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    if items.isEmpty {
                        Card {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(T("stack.empty.title")).font(theme.heading(.headline))
                                Text(T("stack.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    ForEach(groups) { group in
                        VStack(alignment: .leading, spacing: 10) {
                            Label("\(group.status.title) · \(group.items.count)", systemImage: group.status.systemImage)
                                .font(theme.font(.subheadline, weight: .bold))
                                .foregroundStyle(group.status == .toCheck ? Color.orange : theme.accent)
                            ForEach(group.items) { item in
                                NavigationLink { StackItemView(item: item) } label: { StackRow(item: item, showPrice: showPrice) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("stack.title"))
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "tag", tint: theme.accent)
                    }
                }
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(items.isEmpty ? T("stack.hero.empty") : T("stack.hero.caption"))
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(theme.onAccent.opacity(0.85))
            HStack(spacing: 0) {
                ForEach([StackStatus.toCheck, .ready, .online], id: \.self) { status in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(count(status))").font(.system(size: 34, weight: .heavy, design: theme.fontDesign)).monospacedDigit()
                        Text(status.title).font(theme.font(.caption)).opacity(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .foregroundStyle(theme.onAccent)
            Button(action: onScan) {
                Label(items.isEmpty ? T("stack.scan.first") : T("stack.scan.next"), systemImage: "camera.fill")
                    .font(theme.font(.headline, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(theme.onAccent, in: Capsule())
                    .foregroundStyle(theme.accent)
            }
            .buttonStyle(.plain)
            Text(T("stack.hint")).font(theme.font(.caption)).foregroundStyle(theme.onAccent.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.gradient, in: RoundedRectangle(cornerRadius: theme.cornerRadius + 8, style: .continuous))
        .shadow(color: theme.accent.opacity(0.3), radius: 18, y: 10)
    }
}

private struct StackRow: View {
    @Environment(\.theme) private var theme
    let item: ClosetItem
    let showPrice: Bool

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                ItemThumb(data: item.photo, size: 48)
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    Text(subtitle).font(theme.font(.caption)).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var subtitle: String {
        let status = Selling.stackStatus(of: item)
        if status == .toCheck { return T("stack.row.check") }
        guard showPrice, let price = Selling.listingPrice(of: item), price > 0 else { return status.title }
        return "\(status.title) · \(Money.format(price, currency: item.analysis?.price.normalized.currency ?? "EUR"))"
    }
}

/// Ein Teil aus dem Stapel: Angaben bestätigen, Inserat kopieren, als online markieren.
struct StackItemView: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Bindable var item: ClosetItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    ItemThumb(data: item.photo, size: 72)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                        Text(Selling.stackStatus(of: item).title).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                }
                if let analysis = item.analysis {
                    ListingCheckCard(
                        analysis: analysis,
                        price: showPrice ? Selling.listingPrice(of: item) : nil,
                        canCorrect: false,
                        onChange: {},
                        onCopied: markReady
                    )
                }
                if item.stage < .listed {
                    Button {
                        Haptics.success()
                        if item.listingReadyAt == nil { item.listingReadyAt = .now }
                        item.stage = .listed
                        item.listedAt = .now
                        try? context.save()
                    } label: {
                        Label(T("stack.online"), systemImage: "megaphone.fill")
                    }
                    .buttonStyle(.primary)
                }
                NavigationLink { SellPlanView(item: item) } label: {
                    Label(T("stack.plan"), systemImage: "list.bullet.clipboard")
                }
                .buttonStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationBarTitleDisplayMode(.inline)
    }

    private func markReady() {
        guard item.listingReadyAt == nil else { return }
        item.listingReadyAt = .now
        try? context.save()
    }
}
