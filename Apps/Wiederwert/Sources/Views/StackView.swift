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

    /// Saison-Hinweis angetippt: nur die passenden Teile zeigen.
    @State private var seasonOnly = false
    private var seasonHint: SeasonHint? { Selling.seasonHint(items) }

    private var filtered: [ClosetItem] {
        var base = items
        if seasonOnly, let hint = seasonHint {
            let ids = Set(hint.items.map(\.id))
            base = items.filter { ids.contains($0.id) }
        }
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return base }
        return base.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.brand.localizedCaseInsensitiveContains(query) }
    }
    private var groups: [StackGroup] { Selling.stack(filtered) }
    private var stale: [ClosetItem] { items.filter { Selling.staleSuggestion(of: $0) != nil } }
    @State private var shotItem: ClosetItem?

    private func count(_ status: StackStatus) -> Int { items.filter { Selling.stackStatus(of: $0) == status }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    if let hint = seasonHint { seasonCard(hint) }
                    if showPrice, let item = stale.first, let lower = Selling.staleSuggestion(of: item) {
                        NavigationLink { StackItemView(item: item) } label: {
                            Card(padding: 14) {
                                HStack(spacing: 12) {
                                    ItemThumb(data: item.photo, size: 44)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(T("stale.title")).font(theme.font(.caption, weight: .bold)).foregroundStyle(Color.openText)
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
                                .foregroundStyle(group.status == .toCheck ? Color.openText : theme.accent)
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
            // Nur für Belegbilder (`-shotStackItem YES`): das erste Teil mit Orientierungspreis öffnen.
            .navigationDestination(item: $shotItem) { StackItemView(item: $0) }
            .onAppear {
                if UserDefaults.standard.bool(forKey: "shotStackItem"), shotItem == nil {
                    shotItem = items.first { PriceOrigin(rawValue: $0.priceOrigin) == .orientation }
                }
            }
            .searchable(text: $search, prompt: T("stack.search"))
            .toolbar {
                // Design-Prüfung Punkt 9: Export in ein Menü „…“ mit Beschriftung; die Gratis-Anzeige steht als Zeile in der Übersicht.
                if !items.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            ShareLink(item: Selling.csv(items), preview: SharePreview(T("csv.share"))) {
                                Label(T("csv.export"), systemImage: "square.and.arrow.up")
                            }
                        } label: {
                            Label(T("stack.more"), systemImage: "ellipsis.circle")
                        }
                    }
                }
            }
        }
    }

    /// Ruhiger Hinweis zur Saison. Antippen zeigt nur die passenden Teile, noch einmal antippen wieder alle.
    private func seasonCard(_ hint: SeasonHint) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.spring(response: 0.3)) { seasonOnly.toggle() }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: hint.season.systemImage).font(.title3).foregroundStyle(theme.accent).frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(hint.season.title).font(theme.font(.subheadline, weight: .semibold))
                    Text(seasonOnly ? T("season.showAll") : Selling.seasonText(hint))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: seasonOnly ? "xmark.circle.fill" : "line.3.horizontal.decrease.circle")
                    .foregroundStyle(seasonOnly ? AnyShapeStyle(theme.accent) : AnyShapeStyle(.secondary))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface(selected: seasonOnly)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(seasonOnly ? .isSelected : [])
    }

    /// Summe der Inseratspreise aller noch nicht verkauften Teile (Sammlung mit Gesamtwert, Vorlage Flippr).
    private var openValue: String? {
        let open = items.filter { !$0.stage.isSold }
        let currency = open.first?.analysis?.price.normalized.currency ?? "EUR"
        return Selling.sumText(open.compactMap { Selling.stackPrice(of: $0) }, currency: currency)
    }

    private var nextStep: String {
        if count(.toCheck) > 0 { return T("stack.next.check", count(.toCheck)) }
        if count(.ready) > 0 { return T("stack.next.list", count(.ready)) }
        if count(.online) > 0 { return T("stack.next.sold") }
        return T("stack.next.scan")
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Urteil 3, Punkt 10: die Zeile nennt den nächsten Schritt.
            Text(items.isEmpty ? T("stack.hero.empty") : nextStep)
                .font(theme.font(.subheadline, weight: .medium))
                .foregroundStyle(.secondary)
            if !items.isEmpty {
                HStack(spacing: 0) {
                    ForEach([StackStatus.toCheck, .ready, .online], id: \.self) { status in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(count(status))")
                                .font(.system(size: 30, weight: .semibold, design: theme.fontDesign)).monospacedDigit()
                                .foregroundStyle(status == .toCheck && count(status) > 0 ? Color.openText : Color.primary)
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
                let openPrices = items.filter { !$0.stage.isSold && Selling.stackPrice(of: $0) == nil }.count
                if openPrices > 0 {
                    Text(T("stack.total.open", openPrices)).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            if !core.purchases.hasAccess {
                Label(T("stack.free", core.gate.freeScansLeft), systemImage: "tag")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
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
                    // Nichts mit „…“ abschneiden (Checkliste Punkt 1): lieber eine zweite Zeile.
                    Text(item.title).font(theme.font(.headline, weight: .semibold)).lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Text(subtitle).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var subtitle: String {
        let status = Selling.stackStatus(of: item)
        if Selling.priceUnconfirmed(item) {
            let range = showPrice ? Selling.orientationRangeText(of: item) : nil
            return [Selling.stackTitle(of: item), range].compactMap { $0 }.joined(separator: " · ")
        }
        if status == .toCheck { return T("stack.row.check") }
        guard showPrice, let entry = Selling.stackPrice(of: item),
              let text = Selling.priceText(entry.price, confirmed: entry.confirmed, currency: item.analysis?.price.normalized.currency ?? "EUR")
        else { return Selling.stackTitle(of: item) }
        return "\(Selling.stackTitle(of: item)) · \(text)"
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
        // Ins Inserat nur ein selbst festgelegter Preis (die Tabelle ist nur grobe Orientierung).
        return item.askingPrice > 0 ? item.askingPrice : nil
    }

    var body: some View {
        ScrollViewReader { reader in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    ItemThumb(data: item.photo, size: 72)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                        Text(Selling.stackTitle(of: item)).font(theme.font(.subheadline))
                            .foregroundStyle(Selling.priceUnconfirmed(item) ? AnyShapeStyle(Color.openText) : AnyShapeStyle(.secondary))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if let analysis = item.analysis {
                    ListingCheckCard(
                        analysis: analysis,
                        price: price,
                        priceHint: showPrice,
                        canCorrect: false,
                        confirmed: $confirmed,
                        platform: $platform,
                        edits: $edits,
                        onChange: {},
                        priceIsOrientation: Selling.priceUnconfirmed(item),
                        onConfirmPrice: {
                            Haptics.tick()
                            item.priceOrigin = PriceOrigin.own.rawValue
                        },
                        shipping: $item.shippingSelection,
                        parcelSuggestion: Selling.suggestedParcel(for: analysis, profile: Selling.shipping),
                        onCopied: markReady
                    )
                    .id("listing")
                    Button {
                        Haptics.success()
                        confirmed = Selling.bulkConfirm(analysis, alreadyConfirmed: confirmed)
                        lastPlatform = platform.rawValue
                        item.marketplace = platform.rawValue
                        markReady()
                        let text = Selling.applying(edits, to: Selling.listing(analysis, for: platform, price: price, shipping: Selling.shipping, confirmed: confirmed,
                            parcelLine: Selling.parcelListingLine(Selling.shippingPlan(item.shippingSelection, platform: platform), choice: Selling.shipping)), platform: platform)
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
            // Luft am Ende, damit der letzte Knopf frei über der Menüleiste steht (Design-Prüfung Punkt 2).
            .padding(.bottom, 32)
        }
        .onAppear {
            // Nur für Belegbilder (`-shotStackItem YES`): Ende der Inseratskarte genau über die Menüleiste, nichts angeschnitten.
            if UserDefaults.standard.bool(forKey: "shotStackItem") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("listing", anchor: .bottom) }
            }
        }
        }
        .screenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .solidTopEdge()
        .onAppear {
            platform = Selling.preselectedPlatform(lastUsed: lastPlatform, recommended: item.marketplace)
            if item.listingReadyAt != nil, let analysis = item.analysis {
                confirmed = Selling.bulkConfirm(analysis, alreadyConfirmed: confirmed)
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

/// Unter der oberen Leiste darf kein Inhalt durchschimmern (Gegenprüfung Runde 7). Ab iOS 26 blendet die Leiste
/// Inhalte nur weich aus; die harte Kante deckt sie ganz ab. Davor reicht `toolbarBackground(.visible)`.
private struct SolidTopEdge: ViewModifier {
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.scrollEdgeEffectStyle(.hard, for: .top)
        } else {
            content
        }
        #else
        content
        #endif
    }
}

extension View {
    func solidTopEdge() -> some View { modifier(SolidTopEdge()) }
}
