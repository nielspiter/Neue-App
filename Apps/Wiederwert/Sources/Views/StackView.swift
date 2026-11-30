import SwiftUI
import SwiftData
import PhotoCore

/// Haupteinstieg: der Stapel als Arbeitsliste. Teile nacheinander fotografieren, je Teil genau eine nächste Aufgabe,
/// Inserate als Liste mit Stand (Pilot, docs/KOMPROMISS.md; Astra 4, E9).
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
        // Gesucht wird in dem, was die Liste zeigt: Name und Marke nach der Belegregel.
        return base.filter {
            Selling.safeTitle(of: $0).localizedCaseInsensitiveContains(query) || Selling.safeBrand(of: $0).localizedCaseInsensitiveContains(query)
        }
    }
    private var groups: [StackGroup] { Selling.stack(filtered, showPrice: showPrice) }
    private var stale: [ClosetItem] { items.filter { Selling.staleSuggestion(of: $0) != nil } }
    /// Teile, bei denen jetzt etwas zu tun ist, in der Reihenfolge der Liste.
    private var needing: [ClosetItem] { Selling.needingYou(items, showPrice: showPrice) }
    /// Geöffnetes Teil: über die Kopfzeile „… brauchen dich“ oder für Belegbilder.
    @State private var opened: ClosetItem?

    private func count(_ status: StackStatus) -> Int { items.filter { Selling.stackStatus(of: $0, showPrice: showPrice) == status }.count }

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
                                        Text(T("stale.body", Selling.safeTitle(of: item), Money.format(lower, currency: item.analysis?.price.normalized.currency ?? "EUR")))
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
            .navigationDestination(item: $opened) { StackItemView(item: $0) }
            .onAppear {
                // Nur für Belegbilder (`-shotStackItem YES`): das erste Teil mit offenem Preis öffnen.
                if UserDefaults.standard.bool(forKey: "shotStackItem"), opened == nil {
                    opened = items.first { PriceOrigin(rawValue: $0.priceOrigin) == .orientation }
                }
            }
            .searchable(text: $search, prompt: T("stack.search"))
            .toolbar {
                // Design-Prüfung Punkt 9, Astra 4: kein Symbol ohne Wort. Das Menü heißt sichtbar „Mehr“.
                if !items.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            ShareLink(item: Selling.csv(items), preview: SharePreview(T("csv.share"))) {
                                Label(T("csv.export"), systemImage: "square.and.arrow.up")
                            }
                        } label: {
                            Label(T("stack.more"), systemImage: "ellipsis.circle")
                                .labelStyle(.titleAndIcon)
                        }
                        .accessibilityLabel(T("stack.more"))
                        .accessibilityHint(T("csv.export"))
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
                    .accessibilityHidden(true)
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
                    .accessibilityHidden(true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface(selected: seasonOnly)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(seasonOnly ? .isSelected : [])
    }

    /// „Bestätigte Inseratspreise“: nur Preise, die der Verkäufer gesetzt hat. Kein Marktwert, keine erwarteten Einnahmen.
    private var confirmedTotal: String? {
        let total = Selling.confirmedListingSum(items)
        guard total > 0 else { return nil }
        let currency = items.first(where: { !$0.stage.isSold })?.analysis?.price.normalized.currency ?? "EUR"
        return Money.format(total, currency: currency)
    }

    /// Zeile, wenn gerade nichts zu tun ist.
    private var idleLine: String {
        count(.online) > 0 ? T("stack.next.sold") : T("stack.next.scan")
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Astra 4, E9: eine Zeile, die sagt, wie viele Teile jetzt jemanden brauchen. Antippen öffnet das erste davon.
            if items.isEmpty {
                Text(T("stack.hero.empty"))
                    .font(theme.font(.subheadline, weight: .medium))
                    .foregroundStyle(.secondary)
            } else if let first = needing.first {
                Button {
                    Haptics.tick()
                    opened = first
                } label: {
                    HStack(spacing: 8) {
                        Text(needing.count == 1 ? T("stack.needs.one") : T("stack.needs.many", needing.count))
                            .font(theme.font(.headline, weight: .semibold))
                            .foregroundStyle(Color.openText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("stack.needs.hint"))
            } else {
                Text(idleLine)
                    .font(theme.font(.subheadline, weight: .medium))
                    .foregroundStyle(.secondary)
            }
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
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            if showPrice, let total = confirmedTotal {
                Divider()
                HStack(alignment: .firstTextBaseline) {
                    Text(T("stack.total")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Spacer()
                    Text(total).font(theme.font(.headline, weight: .semibold)).monospacedDigit()
                }
                .accessibilityElement(children: .combine)
                // Nur Teile, deren Preis wirklich noch offen ist; „bewusst ohne Preis“ ist nicht offen.
                let openPrices = items.filter { !$0.stage.isSold && Selling.priceUnconfirmed($0) }.count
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

    private var nextTask: StackTask? { Selling.nextTask(of: item, showPrice: showPrice) }

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                ItemThumb(data: item.photo, size: 48)
                VStack(alignment: .leading, spacing: 4) {
                    // Nichts mit „…“ abschneiden (Checkliste Punkt 1): lieber eine zweite Zeile.
                    Text(Selling.safeTitle(of: item)).font(theme.font(.headline, weight: .semibold)).lineLimit(2)
                        .multilineTextAlignment(.leading)
                    // Genau eine nächste Aufgabe je Zeile; der Preis steht nur als Zusatz dahinter.
                    Text(subtitle).font(theme.font(.caption, weight: nextTask?.needsYou == true ? .semibold : .regular))
                        .foregroundStyle(isOpen ? AnyShapeStyle(Color.openText) : AnyShapeStyle(.secondary))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Offen (orange) sind nur Teile im Stand „zu prüfen“.
    private var isOpen: Bool { Selling.stackStatus(of: item, showPrice: showPrice) == .toCheck }

    private var subtitle: String {
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        guard let task = nextTask else {
            // Abgeschlossen: kein Auftrag mehr, nur der erzielte Erlös.
            return item.soldPrice > 0 ? "\(StackStatus.sold.title) · \(Money.format(item.soldPrice, currency: currency))" : StackStatus.sold.title
        }
        guard showPrice else { return task.title }
        if task == .setPrice {
            // Nr. 38: offene Orientierung nur als Spanne mit „etwa“.
            return [task.title, Selling.orientationRangeText(of: item)].compactMap { $0 }.joined(separator: " · ")
        }
        if task == .ship, item.soldPrice > 0 { return "\(task.title) · \(Money.format(item.soldPrice, currency: currency))" }
        if let entry = Selling.stackPrice(of: item) { return "\(task.title) · \(Money.format(entry.price, currency: currency))" }
        return task.title
    }
}

/// Ein Teil aus dem Stapel: Angaben bestätigen, Preis festlegen oder bewusst weglassen, an die Plattform übergeben,
/// als online bestätigen (Astra 4, E1 und E9).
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
    @State private var priceText = ""
    @State private var editingPrice = false
    @FocusState private var priceFocused: Bool

    /// Ins Inserat nur ein selbst festgelegter Preis (die Tabelle ist nur grobe Orientierung), und nur bei eingeschalteter Preisanzeige.
    private var price: Double? { Selling.inseratPrice(of: item, showPrice: showPrice) }
    private var nextTask: StackTask? { Selling.nextTask(of: item, showPrice: showPrice) }

    private func requiredConfirmed(_ analysis: ResaleAnalysis) -> Bool {
        Selling.requiredFacts(analysis).allSatisfy { confirmed.contains($0.id) }
    }

    /// Titel und Text für die gewählte Plattform, mit den eigenen Änderungen des Verkäufers.
    private func draft(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> (title: String, text: String) {
        Selling.applying(edits, to: Selling.listing(analysis, for: platform, price: price, shipping: Selling.shipping, confirmed: confirmed,
            parcelLine: Selling.parcelListingLine(Selling.shippingPlan(item.shippingSelection, platform: platform), choice: Selling.shipping)), platform: platform)
    }

    var body: some View {
        ScrollViewReader { reader in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    ItemThumb(data: item.photo, size: 72)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Selling.safeTitle(of: item)).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                        // Die eine nächste Aufgabe dieses Teils, wie in der Stapelzeile.
                        Text(nextTask?.title ?? Selling.stackTitle(of: item, showPrice: showPrice)).font(theme.font(.subheadline))
                            .foregroundStyle(Selling.stackStatus(of: item, showPrice: showPrice) == .toCheck ? AnyShapeStyle(Color.openText) : AnyShapeStyle(.secondary))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if let analysis = item.analysis {
                    ListingCheckCard(
                        analysis: analysis,
                        price: price,
                        priceHint: false,
                        canCorrect: false,
                        confirmed: $confirmed,
                        platform: $platform,
                        edits: $edits,
                        onChange: {},
                        shipping: $item.shippingSelection,
                        parcelSuggestion: Selling.suggestedParcel(for: analysis, profile: Selling.shipping),
                        onCopied: markReady
                    )
                    .id("listing")
                    if item.stage < .listed {
                        if showPrice { priceCard(analysis) }
                        handoverSection(analysis)
                    }
                }
                // Nach Speichern oder Übergabe: gleich weiter zum nächsten offenen Teil oder zur Kamera.
                if item.listingReadyAt != nil { NextUpCard(current: item) }
                NavigationLink { SellPlanView(item: item) } label: {
                    Label(T("stack.plan"), systemImage: "list.bullet.clipboard")
                }
                .buttonStyle(.secondary)
            }
            .padding(.horizontal, 20)
            // Luft am Ende, damit der letzte Knopf frei über der Menüleiste steht (Design-Prüfung Punkt 2).
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            // Nur für Belegbilder (`-shotStackItem YES`): zur Preiswahl scrollen, mit `-shotStackScroll handover` zur Übergabe.
            if UserDefaults.standard.bool(forKey: "shotStackItem") {
                let target = UserDefaults.standard.string(forKey: "shotStackScroll") ?? "price"
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo(target, anchor: .center) }
            }
        }
        }
        .screenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .solidTopEdge()
        .onAppear {
            platform = Selling.preselectedPlatform(lastUsed: lastPlatform, recommended: item.marketplace)
            // Was der Verkäufer an diesem Teil schon bestätigt hat, bleibt bestätigt (auch einzeln angetippte unsichere Angaben).
            var known = item.confirmedFacts
            if item.listingReadyAt != nil, let analysis = item.analysis {
                known = Selling.bulkConfirm(analysis, alreadyConfirmed: known)
            }
            confirmed = known
        }
        .onChange(of: confirmed) { _, now in
            guard item.confirmedFacts != now else { return }
            item.confirmedFacts = now
            try? context.save()
        }
        .sheet(isPresented: Binding(get: { shareItems != nil }, set: { if !$0 { shareItems = nil } })) {
            if let shareItems {
                ShareSheet(items: shareItems).presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: Preis: eine bewusste Wahl (Astra 4, E5)

    private func priceCard(_ analysis: ResaleAnalysis) -> some View {
        let currency = analysis.price.normalized.currency
        let own = Selling.stackPrice(of: item)
        return Card(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("plan.listing.price")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                if let own, !editingPrice {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Money.format(own.price, currency: currency))
                                .font(theme.font(.title3, weight: .semibold)).monospacedDigit()
                            Text(item.origin.label).font(theme.font(.caption)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 8)
                        Button(T("stackitem.price.change")) {
                            priceText = ""
                            editingPrice = true
                        }
                        .font(theme.font(.subheadline, weight: .semibold)).tint(theme.accent)
                    }
                } else {
                    // Vor der Wahl keine einzelne Zahl: die Orientierung nur als Spanne mit „etwa“ und Herkunft (Nr. 38).
                    Text(openPriceLine(analysis))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(Selling.priceUnconfirmed(item) ? AnyShapeStyle(Color.openText) : AnyShapeStyle(.primary))
                        .fixedSize(horizontal: false, vertical: true)
                    if let middle = Selling.orientationPrice(analysis) {
                        Button {
                            setPrice(middle, origin: .chosen)
                        } label: {
                            Text(T("stackitem.price.choose", Money.format(middle, currency: currency)))
                                .font(theme.font(.subheadline, weight: .semibold))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(theme.accent)
                    }
                    HStack(spacing: 10) {
                        TextField(T("stackitem.price.own"), text: $priceText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .focused($priceFocused)
                            .accessibilityLabel(T("stackitem.price.own"))
                        Text(Selling.symbol(for: currency)).font(theme.font(.body)).foregroundStyle(.secondary)
                        Button(T("stackitem.price.apply")) {
                            if let value = Selling.parsePrice(priceText) { setPrice(value, origin: .own) }
                        }
                        .font(theme.font(.subheadline, weight: .semibold)).tint(theme.accent)
                        .disabled(Selling.parsePrice(priceText) == nil)
                    }
                    Text(T("stackitem.price.optional", platform.name)).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .id("price")
    }

    private func openPriceLine(_ analysis: ResaleAnalysis) -> String {
        if item.priceOrigin == PriceOrigin.none.rawValue { return PriceOrigin.none.label }
        let range = Selling.orientationRangeText(analysis).map { T("stackitem.price.orientation", $0) }
        return [T("stackitem.price.open"), range].compactMap { $0 }.joined(separator: " ")
    }

    /// Eigener Preis oder bewusst gewählte Mitte der Orientierung: ab jetzt bestätigt, zählt in Inserat, „Dir bleiben“ und Summe.
    private func setPrice(_ value: Double, origin: PriceOrigin) {
        Haptics.tick()
        item.askingPrice = value
        item.priceOrigin = origin.rawValue
        if item.stage < .priced { item.stage = .priced }
        editingPrice = false
        priceFocused = false
        priceText = ""
        try? context.save()
    }

    // MARK: Übergabe je Plattform am Teil (Astra 4, E1)

    @ViewBuilder
    private func handoverSection(_ analysis: ResaleAnalysis) -> some View {
        let ready = requiredConfirmed(analysis)
        let withoutPrice = showPrice && price == nil
        let text = draft(analysis, confirmed: confirmed)
        VStack(alignment: .leading, spacing: 10) {
            // Der Knopf direkt darunter bestätigt genau das, was hier steht (sichere Angaben, Zustand mit Mängeln).
            if !ready {
                Text(T("result.handover.summary", Selling.bulkSummary(analysis)))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button {
                handOver(analysis)
            } label: {
                Label(handoverLabel(ready: ready, withoutPrice: withoutPrice), systemImage: "square.and.arrow.up")
                    .lineLimit(2).minimumScaleFactor(0.8)
            }
            .buttonStyle(.primary)
            HandoverSteps(platform: platform, title: text.title, text: text.text,
                          photo: item.photo.flatMap(UIImage.init(data:)), enabled: ready, onCopied: markReady)
                .id("handover")
            // „Ist online“ setzt nur der Verkäufer selbst, nie die App nach dem Teilen.
            if item.listingReadyAt != nil {
                Card(padding: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("online.title")).font(theme.font(.subheadline, weight: .semibold))
                        Text(T("stackitem.online.body", platform.name)).font(theme.font(.caption)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Button {
                            item.marketplace = platform.rawValue
                            markOnline(item, context: context)
                        } label: {
                            Label(T("online.yes"), systemImage: "megaphone.fill")
                        }
                        .buttonStyle(.secondary)
                    }
                }
            }
        }
    }

    private func handoverLabel(ready: Bool, withoutPrice: Bool) -> String {
        if withoutPrice { return T(ready ? "stackitem.handover.noPrice" : "stackitem.handover.noPrice.confirm", platform.name) }
        return T(ready ? "result.handover" : "result.handover.confirm", platform.name)
    }

    /// „Angaben stimmen, an … übergeben“: zählt als Bestätigung aller sicheren Angaben (der Knopf nennt sie darüber).
    private func handOver(_ analysis: ResaleAnalysis) {
        Haptics.success()
        let all = Selling.bulkConfirm(analysis, alreadyConfirmed: confirmed)
        confirmed = all
        lastPlatform = platform.rawValue
        item.marketplace = platform.rawValue
        // Ohne eigenen Preis übergeben ist eine bewusste Wahl. Bei ausgeschalteter Preisanzeige bleibt der Preis unberührt.
        if showPrice { Selling.handOverWithoutPrice(item) }
        if item.listingReadyAt == nil { item.listingReadyAt = .now }
        try? context.save()
        let text = draft(analysis, confirmed: all)
        shareItems = ListingHandover.items(title: text.title, text: text.text, photo: item.photo.flatMap(UIImage.init(data:)))
    }

    private func markReady() {
        guard item.listingReadyAt == nil else { return }
        item.listingReadyAt = .now
        try? context.save()
    }
}

/// Übergabe Schritt für Schritt am Teil, falls das Teilen-Menü nicht alles in die Ziel-App bringt:
/// Titel kopieren, Text kopieren, Foto sichern, Plattform öffnen (Astra 4, E1).
struct HandoverSteps: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    let platform: ListingPlatform
    let title: String
    let text: String
    let photo: UIImage?
    /// Kopieren und Sichern erst, wenn die Angaben bestätigt sind. Öffnen geht immer.
    let enabled: Bool
    /// Wird beim Kopieren von Titel oder Text aufgerufen (Zeitpunkt „Inserat fertig“ merken).
    var onCopied: () -> Void = {}

    @State private var done: Set<String> = []
    @State private var photoFailed = false

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("steps.title", platform.name)).font(theme.font(.subheadline, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(T(enabled ? "steps.body" : "steps.locked")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                step("title", label: T("steps.copyTitle"), systemImage: "textformat") {
                    UIPasteboard.general.string = title
                    onCopied()
                }
                step("text", label: T("steps.copyText"), systemImage: "doc.on.doc") {
                    UIPasteboard.general.string = text
                    onCopied()
                }
                if let photo, Handover.canSaveToPhotos {
                    step("photo", label: T(photoFailed ? "steps.photoFailed" : "steps.savePhoto"), systemImage: "square.and.arrow.down", marksDone: false) {
                        Task {
                            let saved = await Handover.saveToPhotos([photo])
                            if saved {
                                Haptics.success()
                                photoFailed = false
                                done.insert("photo")
                            } else {
                                Haptics.warning()
                                photoFailed = true
                            }
                        }
                    }
                }
                step("open", label: T("plan.open", platform.name), systemImage: "arrow.up.forward.app", locked: false) {
                    openURL(platform.sellURL)
                }
            }
        }
    }

    private func step(_ id: String, label: String, systemImage: String, marksDone: Bool = true, locked: Bool = true,
                      action: @escaping () -> Void) -> some View {
        let isDone = done.contains(id)
        return Button {
            Haptics.tick()
            action()
            if marksDone { done.insert(id) }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isDone ? "checkmark.circle.fill" : systemImage)
                    .foregroundStyle(isDone ? Color.green : theme.accent)
                    .frame(width: 26)
                    .accessibilityHidden(true)
                Text(label).font(theme.font(.body)).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .frame(minHeight: 40)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(locked && !enabled)
        .opacity(locked && !enabled ? 0.45 : 1)
        .accessibilityValue(isDone ? T("steps.done") : "")
    }
}

/// Nach Speichern oder Übergabe: „Nächstes offenes Teil“ und „Weiter fotografieren“ (Astra 4, E9).
struct NextUpCard: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(CoreServices.self) private var core
    @Query(sort: \ClosetItem.createdAt, order: .reverse) private var items: [ClosetItem]
    let current: ClosetItem

    var body: some View {
        VStack(spacing: 10) {
            if let next = Selling.nextOpen(items, after: current, showPrice: showPrice) {
                NavigationLink { StackItemView(item: next) } label: {
                    Label(T("stack.nextOpen"), systemImage: "arrow.right.circle")
                }
                .buttonStyle(.secondary)
                .accessibilityHint(Selling.safeTitle(of: next))
            }
            Button {
                // Derselbe Weg wie der Mittelknopf der Menüleiste: Die Kamera öffnet sich über der aktuellen Ansicht.
                core.wantsImmediateScan = true
            } label: {
                Label(T("stack.keepScanning"), systemImage: "camera.fill")
            }
            .buttonStyle(.secondary)
        }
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
    let title = Selling.safeTitle(of: item)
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
