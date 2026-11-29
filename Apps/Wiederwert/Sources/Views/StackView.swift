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
    @State private var search = ""

    private var filtered: [ClosetItem] {
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return items }
        return items.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.brand.localizedCaseInsensitiveContains(query) }
    }
    private var groups: [StackGroup] { Selling.stack(filtered) }
    private var stale: [ClosetItem] { items.filter { Selling.staleSuggestion(of: $0) != nil } }
    private func count(_ status: StackStatus) -> Int { items.filter { Selling.stackStatus(of: $0) == status }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    if showPrice, let item = stale.first, let lower = Selling.staleSuggestion(of: item) {
                        NavigationLink { StackItemView(item: item) } label: {
                            Card(padding: 14) {
                                HStack(spacing: 12) {
                                    ItemThumb(data: item.photo, size: 44)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(T("stale.title")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.orange)
                                        Text(T("stale.body", item.title, Money.format(lower, currency: item.analysis?.price.normalized.currency ?? "EUR")))
                                            .font(theme.font(.subheadline)).multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    Spacer(minLength: 0)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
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
            .searchable(text: $search, prompt: T("stack.search"))
            .toolbar {
                if !items.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        ShareLink(item: Selling.csv(items), preview: SharePreview(T("csv.share"))) {
                            Label(T("csv.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "tag", tint: theme.accent)
                    }
                }
            }
        }
    }

    /// Summe der Inseratspreise aller noch nicht verkauften Teile (Sammlung mit Gesamtwert, Vorlage Flippr).
    private var openValue: String? {
        let open = items.filter { !$0.stage.isSold }
        let prices = open.compactMap { Selling.listingPrice(of: $0) }
        guard !prices.isEmpty else { return nil }
        let currency = open.first?.analysis?.price.normalized.currency ?? "EUR"
        return Money.format(prices.reduce(0, +), currency: currency)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(items.isEmpty ? T("stack.hero.empty") : T("stack.hero.caption"))
                .font(theme.font(.subheadline, weight: .medium))
                .foregroundStyle(.secondary)
            if !items.isEmpty {
                HStack(spacing: 0) {
                    ForEach([StackStatus.toCheck, .ready, .online], id: \.self) { status in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(count(status))")
                                .font(.system(size: 30, weight: .semibold, design: theme.fontDesign)).monospacedDigit()
                                .foregroundStyle(status == .toCheck && count(status) > 0 ? Color.orange : Color.primary)
                            Text(status.title).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            if showPrice, let total = openValue {
                Divider()
                HStack(alignment: .firstTextBaseline) {
                    Text(T("stack.total")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Spacer()
                    Text(total).font(theme.font(.headline, weight: .semibold)).monospacedDigit()
                }
            }
            // Ein einziger Weg zur Kamera: der Mittelknopf der Menüleiste. Nur der leere Stapel zeigt zusätzlich einen großen Knopf.
            if items.isEmpty {
                Button(action: onScan) {
                    Label(T("stack.scan.first"), systemImage: "camera.fill")
                }
                .buttonStyle(.primary)
                Text(T("stack.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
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
    @AppStorage(Selling.lastPlatformKey) private var lastPlatform = ""
    @Bindable var item: ClosetItem
    @State private var confirmed: Set<String> = []
    @State private var platform: ListingPlatform = .vinted
    @State private var shareItems: [Any]?
    @State private var edits: [String: String] = [:]

    private var price: Double? {
        guard showPrice else { return nil }
        if item.askingPrice > 0 { return item.askingPrice }
        guard let analysis = item.analysis else { return nil }
        return Selling.listingPrice(analysis, marketplace: platform.rawValue, strategy: item.strategy)
    }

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
                        price: price,
                        canCorrect: false,
                        confirmed: $confirmed,
                        platform: $platform,
                        edits: $edits,
                        onChange: {},
                        onCopied: markReady
                    )
                    Button {
                        Haptics.success()
                        confirmed = Set(Selling.factsToConfirm(analysis).map(\.id))
                        lastPlatform = platform.rawValue
                        item.marketplace = platform.rawValue
                        markReady()
                        let text = Selling.applying(edits, to: Selling.listing(analysis, for: platform, price: price, shipping: Selling.shipping), platform: platform)
                        shareItems = ListingHandover.items(title: text.title, text: text.text, photo: item.photo.flatMap(UIImage.init(data:)))
                    } label: {
                        Label(T("result.handover", platform.name), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.primary)
                }
                if item.stage < .listed {
                    Button {
                        markOnline(item, context: context)
                    } label: {
                        Label(T("stack.online"), systemImage: "megaphone.fill")
                    }
                    .buttonStyle(.secondary)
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
        .onAppear {
            platform = Selling.preselectedPlatform(lastUsed: lastPlatform, recommended: item.marketplace)
            if item.listingReadyAt != nil, let analysis = item.analysis {
                confirmed = Set(Selling.factsToConfirm(analysis).map(\.id))
            }
        }
        .sheet(isPresented: Binding(get: { shareItems != nil }, set: { if !$0 { shareItems = nil } })) {
            if let shareItems {
                ShareSheet(items: shareItems).presentationDetents([.medium, .large])
            }
        }
    }

    private func markReady() {
        guard item.listingReadyAt == nil else { return }
        item.listingReadyAt = .now
        try? context.save()
    }
}


/// Teil als online markieren und nach 14 Tagen an den Ladenhüter-Vorschlag erinnern.
@MainActor
func markOnline(_ item: ClosetItem, context: ModelContext) {
    Haptics.success()
    if item.listingReadyAt == nil { item.listingReadyAt = .now }
    if item.stage < .listed {
        item.stage = .listed
        item.listedAt = .now
    }
    try? context.save()
    let title = item.title
    let id = "stale-\(item.id.uuidString)"
    Task {
        guard await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: id, afterDays: Selling.staleDays,
                                     title: T("stale.push.title"), body: T("stale.push.body", title))
    }
}
