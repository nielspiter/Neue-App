import SwiftUI
import SwiftData
import PhotoCore

/// Start: der Sammelordner. Gesamtwert, der wichtigste nächste Schritt und die Karten als Ordnerseiten zu je neun.
struct BinderView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    let onScan: () -> Void
    /// Sammlung A1 (Entwurf): „folders“ = Ordner-Karten (Liste), „pages“ = Ordnerseiten zu neun (Raster).
    @AppStorage("kartenwert.binderLayout") private var layoutRaw = "folders"

    enum Sort: String, CaseIterable, Identifiable {
        case newest, value, name
        var id: String { rawValue }
    }

    @AppStorage("kartenwert.sort") private var sortRaw = Sort.value.rawValue
    @State private var gameFilter: CardGame?
    @State private var search = ""
    @State private var refreshing = false
    @State private var refreshMessage: String?
    @State private var showLookup = false
    @State private var showBundle = false
    /// Suche als Lupe in der Leiste: erst ein Tipp zeigt das Feld (Blindtest Claude Runde 5 Nr. 7).
    @State private var showSearch = false
    @FocusState private var searchFocused: Bool

    private var sort: Sort { Sort(rawValue: sortRaw) ?? .newest }
    private var summary: Valuation.Summary { Valuation.summary(of: cards) }
    private var games: [CardGame] { CardGame.allCases.filter { game in cards.contains { $0.gameKind == game } } }

    private var shown: [CollectedCard] {
        var list = cards
        if let gameFilter { list = list.filter { $0.gameKind == gameFilter } }
        let query = search.trimmingCharacters(in: .whitespaces)
        if !query.isEmpty {
            list = list.filter { $0.name.localizedCaseInsensitiveContains(query) || $0.setName.localizedCaseInsensitiveContains(query) }
        }
        switch sort {
        case .newest: return list
        case .value: return list.sorted { Valuation.rankValue(of: $0) > Valuation.rankValue(of: $1) }
        case .name: return list.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
    }

    /// Ordnerseiten zu je neun Karten.
    private var pages: [[CollectedCard]] {
        stride(from: 0, to: shown.count, by: 9).map { Array(shown[$0..<min($0 + 9, shown.count)]) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Suchfeld nur nach Tipp auf die Lupe oben rechts (Blindtest Claude Runde 5 Nr. 7: nicht drei Bedienteile
                    // übereinander vor dem Inhalt).
                    if showSearch || !search.isEmpty {
                        searchField
                    }
                    header
                    valueHero
                    nextStep
                    if cards.isEmpty && coins.isEmpty {
                        emptyBinder
                    } else if layoutRaw == "folders" && gameFilter == nil && search.isEmpty {
                        FolderGrid(cards: cards, coins: coins) { game in
                            withAnimation(.spring(response: 0.3)) {
                                gameFilter = game
                                layoutRaw = "pages"
                            }
                        }
                    } else {
                        filters
                        if shown.isEmpty {
                            Text(T("binder.noMatch")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                                .frame(maxWidth: .infinity).padding(.vertical, 30)
                        }
                        ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                            BinderPage(number: index + 1, cards: page)
                        }
                        lookupRow
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
            .kwScreen()
            // Großer Systemtitel „Sammlung“ wie in der Menüleiste; beim Scrollen steht er klein und mittig in der Leiste
            // (Blindtest Claude Runde 5 Nr. 7: kein leerer Kopf mehr, gleicher Abstand wie auf den anderen Hauptseiten).
            .navigationTitle(T("tab.binder"))
            .refreshable { await refreshPrices(all: true) }
            .sheet(isPresented: $showLookup) { PriceLookupView() }
            .sheet(isPresented: $showBundle) { BundleListingSheet(cards: cards) }
            .toolbar {
                if !cards.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Haptics.tick()
                            withAnimation(.easeOut(duration: 0.2)) {
                                if showSearch {
                                    search = ""
                                    searchFocused = false
                                }
                                showSearch.toggle()
                            }
                        } label: {
                            Image(systemName: showSearch ? "xmark" : "magnifyingglass")
                        }
                        .accessibilityLabel(showSearch ? T("binder.search.clear") : T("binder.search"))
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            ShareLink(item: Valuation.csv(cards), preview: SharePreview(T("csv.share"))) {
                                Label(T("csv.export"), systemImage: "tablecells")
                            }
                            Button { showBundle = true } label: {
                                Label(T("bundle.export"), systemImage: "square.stack.3d.down.right")
                            }
                        } label: {
                            Label(T("csv.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if let refreshMessage {
                    Text(refreshMessage)
                        .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.onFg)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(KWStyle.fg, in: RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous))
                        .padding(.bottom, 96)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: refreshMessage)
        }
    }

    // MARK: Kopf

    /// Kopf unter dem großen Systemtitel: nur der Umschalter Liste · Seiten (Ordner-Zeilen oder Ordnerseiten zu neun).
    @ViewBuilder
    private var header: some View {
        if !(cards.isEmpty && coins.isEmpty) {
            layoutPicker.frame(maxWidth: 240, alignment: .leading)
        }
    }

    /// Suchfeld 36 pt hoch auf #ECEEF1, unter dem Titel; erscheint nach Tipp auf die Lupe und bekommt gleich den Fokus.
    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline)
                .foregroundStyle(KWStyle.mute)
                .accessibilityHidden(true)
            TextField(T("binder.search"), text: $search)
                .font(KWStyle.body(17, relativeTo: .body))
                .foregroundStyle(KWStyle.fg)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($searchFocused)
                .onAppear { searchFocused = true }
            if !search.isEmpty {
                Button {
                    search = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(KWStyle.mute)
                        .frame(minWidth: 28, minHeight: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("binder.search.clear"))
            }
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 36)
        .background(KWStyle.track, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    /// Wert-Etikett: Kopf „Gesamt · N Karten“, die Summe (belegte Preise plus geschätzte Spanne, mit „etwa“, sobald etwas
    /// geschätzt ist) und genau eine Zeile „Wie gerechnet?“. Verschiedene Karten, nicht mitgerechnete Karten, die Aufteilung
    /// belegt/geschätzt und „ohne Gewähr“ stehen aufgeklappt darunter (Blindtest Claude Runde 3, Sammlung Nr. 1; kein Wertband, Nr. 7).
    private var valueHero: some View {
        KWLabel(padding: 16) {
            VStack(alignment: .leading, spacing: 6) {
                // Schlanke Zeile statt zweiter großer Wertkarte (Blindtest Claude Runde 5 Nr. 4: die große Zahl gehört zu „Wert“):
                // links „Gesamt · 205 Karten“, rechts „ca. 1.680–1.800 €“. Mit Münzen steht ausdrücklich „nur Karten“ da.
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    KWLabelHead(text: cards.isEmpty ? T("binder.hero.empty")
                                : (coins.isEmpty ? T("binder.label.head", summary.cardCount) : T("binder.label.head.cardsOnly", summary.cardCount)))
                    if !cards.isEmpty {
                        Spacer(minLength: 8)
                        Text(Valuation.listSumText(low: summary.low, high: summary.high))
                            .font(KWStyle.price(19, relativeTo: .headline))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                if !cards.isEmpty {
                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("binder.hero.count", summary.cardCount, summary.uniqueCount))
                            if summary.provenCount > 0 {
                                Text(T("binder.hero.proven", Money.format(summary.provenValue)))
                            }
                            if summary.estimateCount > 0 {
                                Text(T("binder.hero.estimated", Valuation.coarseRangeText(summary.estimateLow, summary.estimateHigh)))
                            }
                            if summary.missingCount > 0 {
                                Text(T("binder.hero.missing", summary.missingCount))
                            }
                            if !summary.isAllProven {
                                Text(T("binder.hero.noGuarantee"))
                            }
                        }
                        .font(KWStyle.body(13, relativeTo: .footnote))
                        .foregroundStyle(KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 4)
                    } label: {
                        Text(T("binder.hero.how"))
                            .font(KWStyle.body(15, relativeTo: .subheadline))
                            .foregroundStyle(KWStyle.fg)
                    }
                    .tint(KWStyle.mute)
                }
            }
            .foregroundStyle(KWStyle.fg)
        }
        .accessibilityElement(children: .contain)
    }

    /// Der Nutzer soll immer wissen, was als Nächstes kommt.
    @ViewBuilder
    private var nextStep: some View {
        let stale = Valuation.needsPriceCheck(cards)
        let open = cards.filter { !$0.identityConfirmed }
        if cards.isEmpty {
            EmptyView()
        } else if let first = open.first {
            NavigationLink { CardDetailView(card: first) } label: {
                nextCard(icon: "questionmark.circle", title: T("next.confirm.title", open.count), detail: T("next.confirm.body"), thumb: first)
            }
            .buttonStyle(.plain)
        } else if let valuable = Valuation.unprotectedValuable(cards) {
            let basis = Valuation.basis(of: valuable)
            NavigationLink { CardDetailView(card: valuable) } label: {
                nextCard(
                    icon: "shield.lefthalf.filled",
                    title: T("next.protect.title", valuable.name),
                    detail: basis.isProven
                        ? T("next.protect.body", Valuation.priceText(basis, currency: Valuation.currency(of: valuable)))
                        : T("next.protect.bodyNoPrice"),
                    thumb: valuable
                )
            }
            .buttonStyle(.plain)
        } else if !stale.isEmpty {
            Button {
                Task { await refreshPrices(all: false) }
            } label: {
                nextCard(icon: refreshing ? "hourglass" : "arrow.clockwise",
                         title: T("next.refresh.title", stale.count),
                         detail: T("next.refresh.body"), thumb: nil)
            }
            .buttonStyle(.plain)
            .disabled(refreshing)
        } else {
            Button(action: onScan) {
                nextCard(icon: "camera.viewfinder", title: T("next.more.title"), detail: T("next.more.body"), thumb: nil)
            }
            .buttonStyle(.plain)
        }
    }

    private func nextCard(icon: String, title: String, detail: String, thumb: CollectedCard?) -> some View {
        KWLabel {
            HStack(spacing: 14) {
                if let thumb {
                    CardThumb(data: thumb.photo, game: thumb.gameKind, name: thumb.name, width: 44)
                } else {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(KWStyle.fg)
                        .frame(width: 44, height: 44)
                }
                VStack(alignment: .leading, spacing: 3) {
                    KWLabelHead(text: T("next.label"))
                    Text(title).font(KWStyle.body(17, weight: .bold, relativeTo: .headline)).multilineTextAlignment(.leading)
                    Text(detail).font(KWStyle.body(14, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(KWStyle.mute)
            }
            .foregroundStyle(KWStyle.fg)
        }
    }

    private var emptyBinder: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(0..<9, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        .foregroundStyle(.secondary.opacity(0.4))
                        .aspectRatio(cardAspect, contentMode: .fit)
                }
            }
            .padding(14)
            .kwCard()
            .overlay {
                VStack(spacing: 10) {
                    Text(T("binder.empty.title")).font(theme.heading(.title3)).multilineTextAlignment(.center)
                    Text(T("binder.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    Button(action: onScan) { Label(T("scan.button"), systemImage: "viewfinder") }
                        .buttonStyle(.kwOutline)
                        .frame(maxWidth: 240)
                    Button { showLookup = true } label: { Label(T("lookup.button"), systemImage: "magnifyingglass") }
                        .font(theme.font(.subheadline, weight: .semibold))
                        .tint(KWStyle.fg)
                }
                .padding(20)
                .kwCard()
                .padding(24)
            }
        }
    }

    /// Preis ohne Foto nachsehen: frei, aber nicht als zweiter Aufnahme-Knopf oben (Gutachten Nr. 9). Als Zeile mit Pfeil
    /// in einer Karte, fast schwarz statt Akzent-Link (Blindtest Claude Runde 4 Nr. 1).
    private var lookupRow: some View {
        Button { showLookup = true } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.subheadline.weight(.semibold))
                    .accessibilityHidden(true)
                Text(T("lookup.button"))
                    .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(KWStyle.mute)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
            .kwCard()
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
    }

    /// Filter-Reihe rechts 24 pt ausgeblendet, Sortierknopf mit 12 pt Abstand daneben (Blindtest 2 Nr. 7).
    private var filters: some View {
        HStack(spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: T("binder.all"), selected: gameFilter == nil) { gameFilter = nil }
                    if games.count > 1 {
                        ForEach(games) { game in
                            filterChip(title: game.title, selected: gameFilter == game) { gameFilter = game }
                        }
                    }
                }
                .padding(.trailing, 24)
            }
            .mask {
                HStack(spacing: 0) {
                    Color.black
                    LinearGradient(colors: [.black, .black.opacity(0)], startPoint: .leading, endPoint: .trailing)
                        .frame(width: 24)
                }
            }
            Menu {
                Picker(T("binder.sort"), selection: $sortRaw) {
                    Text(T("binder.sort.newest")).tag(Sort.newest.rawValue)
                    Text(T("binder.sort.value")).tag(Sort.value.rawValue)
                    Text(T("binder.sort.name")).tag(Sort.name.rawValue)
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.body.weight(.bold))
                    .foregroundStyle(KWStyle.fg)
                    .frame(width: 36, height: 36)
                    .kwCard()
            }
            .accessibilityLabel(T("binder.sort"))
        }
    }

    /// Umschalter Liste (Ordner-Zeilen) · Seiten (Ordnerseiten zu neun).
    private var layoutPicker: some View {
        KWSegmented(options: [(value: "folders", title: T("binder.layout.folders")), (value: "pages", title: T("binder.layout.pages"))],
                    selection: $layoutRaw)
            .onChange(of: layoutRaw) { _, new in
                if new == "folders" { gameFilter = nil }
            }
    }

    private func filterChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.spring(response: 0.3)) { action() }
        } label: {
            // Gewählt: helle Akzent-Fläche mit Akzent-Schrift (Blindtest Claude Runde 5 Nr. 2: feste Aufgabe des Akzents);
            // sonst Weiß mit 0,5-pt-Linie, 34 pt hoch, nie umbrochen.
            Text(title)
                .font(KWStyle.body(15, weight: selected ? .semibold : .medium, relativeTo: .subheadline))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, 14)
                .frame(minHeight: 34)
                .foregroundStyle(selected ? KWStyle.ac : KWStyle.fg)
                .background(selected ? KWStyle.acTint : KWStyle.card, in: Capsule())
                .overlay { Capsule().strokeBorder(selected ? Color.clear : KWStyle.chipLine, lineWidth: 0.5) }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func refreshPrices(all: Bool) async {
        guard !refreshing else { return }
        let targets = all ? cards.filter { card in
            guard let analysis = card.analysis else { return false }
            return LivePrices.isSupported(analysis.card, currency: analysis.price.normalized.currency)
        } : Valuation.needsPriceCheck(cards)
        guard !targets.isEmpty else { return }
        refreshing = true
        let updated = await PriceRefresher.refreshAll(targets, context: context)
        refreshing = false
        refreshMessage = T("binder.refreshed", updated, targets.count)
        try? await Task.sleep(nanoseconds: 2_500_000_000)
        refreshMessage = nil
    }
}

/// Eine Ordnerseite mit bis zu neun Karten im 3×3-Raster.
struct BinderPage: View {
    @Environment(\.theme) private var theme
    let number: Int
    let cards: [CollectedCard]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                KWLabelHead(text: T("binder.page", number))
                Spacer()
                let page = Valuation.summary(of: cards)
                // Summe dunkel mit „ca.“ statt grau (Blindtest Claude Runde 5 Nr. 5).
                Text(Valuation.listSumText(low: page.low, high: page.high) + (page.missingCount > 0 ? " " + T("binder.page.missing", page.missingCount) : ""))
                    .font(KWStyle.body(13, weight: .semibold, relativeTo: .caption)).foregroundStyle(KWStyle.fg).monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 14) {
                ForEach(cards) { card in
                    NavigationLink { CardDetailView(card: card) } label: { BinderSlot(card: card) }
                        .buttonStyle(.plain)
                }
            }
        }
        // Raster direkt auf dem Grund, ohne umgebende Karte (Blindtest Claude Runde 4, Sammlung Nr. 2: keine Karte in Karte).
        .padding(.vertical, 4)
    }
}

/// Ein Fach im Ordner: Kartenbild, Wert, Zustand, Anzahl.
struct BinderSlot: View {
    @Environment(\.theme) private var theme
    let card: CollectedCard

    var body: some View {
        let analysis = card.analysis
        VStack(alignment: .leading, spacing: 5) {
            GeometryReader { proxy in
                CardThumb(data: card.photo, game: card.gameKind, name: card.name, width: proxy.size.width)
                    // Feiner Schatten, weil das Raster jetzt direkt auf dem Grund liegt (Blindtest Claude Runde 4).
                    .shadow(color: .black.opacity(0.06), radius: 1, x: 0, y: 1)
                    .overlay(alignment: .topTrailing) {
                        if card.quantity > 1 {
                            // Helle Marke statt dunklem Kreis (Blindtest 2 Nr. 7).
                            Text("×\(card.quantity)")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color(uiColor: KWStyle.uiColor(0x1C1C1E)))
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(Color.white.opacity(0.9), in: Capsule())
                                .background(.ultraThinMaterial, in: Capsule())
                                .padding(5)
                        }
                    }
                    .overlay(alignment: .bottomLeading) {
                        // Zustandsmarke auf dem Bild statt neben dem Preis: der Preis hat so die volle Breite (Blindtest Claude Runde 3 Nr. 6).
                        if let analysis { GradeBadge(condition: analysis.condition).padding(5) }
                    }
                    .overlay(alignment: .topLeading) {
                        if card.isFavorite {
                            Image(systemName: "star.fill")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(AppRecipe.gold)
                                .padding(5)
                                .background(Color.white.opacity(0.9), in: Circle())
                                .background(.ultraThinMaterial, in: Circle())
                                .padding(4)
                        }
                    }
            }
            .aspectRatio(cardAspect, contentMode: .fit)
            // Name bis zu zwei Zeilen statt gekürzt (Blindtest Claude Runde 6 Nr. 4); Preis einzeilig, schrumpft höchstens auf 80 %.
            Text(card.name)
                .font(KWStyle.body(13, weight: .semibold, relativeTo: .caption))
                .foregroundStyle(KWStyle.fg)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            PriceTag(basis: Valuation.basis(of: card), currency: Valuation.currency(of: card), font: .subheadline, minimumScale: 0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(card.name), \(Valuation.priceText(Valuation.basis(of: card), currency: Valuation.currency(of: card)))")
        .accessibilityAddTraits(.isButton)
    }
}

/// Ordner-Zeilen (Grundstil „Grading-Etikett“, Bild 4-empfehlung): je Kartenart ein Ordner mit Anzahl, wertvollstem Stück,
/// Spanne und Füllstand der letzten Seite als neun Fächer mit Legende; Münzen als eigener Ordner mit eigenem Münz-Symbol.
/// Antippen öffnet die Ordnerseiten bzw. die Münzliste.
struct FolderGrid: View {
    let cards: [CollectedCard]
    let coins: [CollectedCoin]
    let onOpen: (CardGame) -> Void

    private var games: [CardGame] { CardGame.allCases.filter { game in cards.contains { $0.gameKind == game } } }
    private var folderCount: Int { games.count + (coins.isEmpty ? 0 : 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Ohne Füllstand-Legende und Mini-Balken (Blindtest Claude Runde 4: lose Kleinzeilen abbauen).
            KWSectionTitle(T("folder.section", folderCount))
            ForEach(games) { game in
                let inFolder = cards.filter { $0.gameKind == game }
                let summary = Valuation.summary(of: inFolder)
                Button { onOpen(game) } label: {
                    FolderRow(
                        title: game.title,
                        subtitle: Self.subtitle(count: summary.cardCount, top: Valuation.topCards(inFolder, limit: 1).first?.name, coins: false),
                        value: Valuation.listSumText(low: summary.low, high: summary.high),
                        lastPage: Self.lastPageCount(inFolder.count),
                        isCoin: false,
                        photo: Self.folderPhoto(inFolder)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityHint(Self.fillText(inFolder.count))
                Rectangle().fill(KWStyle.line).frame(height: KWStyle.hairline)
            }
            if !coins.isEmpty {
                let range = CoinValuation.range(of: coins)
                let top = coins.filter(\.identityConfirmed).max { lhs, rhs in
                    (lhs.analysis?.price.normalized.high ?? 0) < (rhs.analysis?.price.normalized.high ?? 0)
                }
                NavigationLink {
                    CoinListView()
                } label: {
                    FolderRow(
                        title: T("kind.coins"),
                        subtitle: Self.subtitle(count: CoinValuation.count(of: coins), top: top?.name, coins: true),
                        value: Valuation.listSumText(low: range.low, high: range.high),
                        lastPage: nil,
                        isCoin: true,
                        photo: top?.photo ?? coins.first(where: { $0.photo != nil })?.photo
                    )
                }
                .buttonStyle(.plain)
                Rectangle().fill(KWStyle.line).frame(height: KWStyle.hairline)
            }
        }
    }

    /// Vorschaubild eines Ordners: Foto der wertvollsten Karte, sonst irgendeines mit Foto; `nil` = Platzhalter.
    static func folderPhoto(_ cards: [CollectedCard]) -> Data? {
        if let top = Valuation.topCards(cards, limit: 1).first, let photo = top.photo { return photo }
        return cards.first(where: { $0.photo != nil })?.photo
    }

    /// Unterzeile nur „120 Karten“ (Blindtest Claude Runde 6 Nr. 4): das Top-Stück zeigt das Vorschaubild, nicht mehr ein
    /// gekürzter Text „Top: …“. `top` wird nicht mehr gezeigt; der Parameter bleibt für die Aufrufer.
    static func subtitle(count: Int, top: String?, coins: Bool) -> String {
        coins ? T("folder.coins", count) : T("folder.cards", count)
    }

    /// Füllstand der letzten Ordnerseite (neun Fächer), 0…1.
    static func fill(_ unique: Int) -> Double {
        guard unique > 0 else { return 0 }
        let rest = unique % 9
        return rest == 0 ? 1 : Double(rest) / 9
    }

    /// Belegte Fächer der letzten Seite (0…9).
    static func lastPageCount(_ unique: Int) -> Int {
        guard unique > 0 else { return 0 }
        let rest = unique % 9
        return rest == 0 ? 9 : rest
    }

    static func fillText(_ unique: Int) -> String {
        let pages = max(1, Int((Double(unique) / 9).rounded(.up)))
        let rest = unique % 9 == 0 ? 9 : unique % 9
        return T("folder.fill", pages, rest)
    }
}

/// Eine Ordner-Zeile: Vorschaubild (Foto der Top-Karte bzw. einer Münze, sonst Platzhalter), Name, „N Karten · Top: …“,
/// rechts die Spanne (Blindtest Claude Runde 4 Nr. 3: Bilder statt Linien-Symbol, kein Füllstand-Streifen mehr).
struct FolderRow: View {
    let title: String
    let subtitle: String
    let value: String
    /// Belegte Fächer der letzten Seite; `nil` bei Münzen. Wird nur noch für VoiceOver-Hinweise berechnet, nicht gezeichnet.
    let lastPage: Int?
    let isCoin: Bool
    /// Gespeichertes Foto für das Vorschaubild; `nil` = Platzhalter.
    var photo: Data? = nil

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            thumb
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline)).lineLimit(2).minimumScaleFactor(0.8)
                Text(subtitle).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute).lineLimit(1)
            }
            Spacer(minLength: 8)
            // Preis Semibold 16 statt größer und fetter als der Ordnername (Blindtest Claude Runde 6, Sammlung Nr. 1).
            Text(value)
                .font(KWStyle.price(16, relativeTo: .headline))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .layoutPriority(1)
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Karten 32 × 44 pt mit Ecken 6, Münzen als Kreis 40 pt; ohne Foto der bisherige Platzhalter auf neutraler Fläche.
    @ViewBuilder
    private var thumb: some View {
        let image = photo.flatMap { UIImage(data: $0) }
        if isCoin {
            Group {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    CoinSymbol(size: 24).frame(maxWidth: .infinity, maxHeight: .infinity).background(KWStyle.soft)
                }
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())
            .accessibilityHidden(true)
        } else {
            Group {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "book.closed")
                        .font(.subheadline)
                        .foregroundStyle(KWStyle.fg)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(KWStyle.soft)
                }
            }
            .frame(width: 32, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .frame(width: 40)
            .accessibilityHidden(true)
        }
    }
}

/// Münzen in der Sammlung: Liste mit Bild, Angaben und Spanne; offene Münzen ohne Preis (Messlatte Nr. 37).
struct CoinListView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]

    var body: some View {
        List {
            ForEach(coins) { coin in
                HStack(spacing: 12) {
                    Group {
                        if let data = coin.photo, let image = UIImage(data: data) {
                            Image(uiImage: image).resizable().scaledToFill()
                        } else {
                            Image(systemName: ItemKind.coin.systemImage).foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(coin.name).font(theme.font(.subheadline, weight: .semibold))
                        Text(coin.analysis?.coin.issueLine ?? coin.country).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if coin.identityConfirmed, let price = coin.analysis?.price.normalized {
                        Text(Valuation.listSumText(low: price.low * Double(max(coin.quantity, 1)), high: price.high * Double(max(coin.quantity, 1)), currency: price.currency))
                            .font(theme.font(.subheadline, weight: .semibold)).monospacedDigit()
                    } else {
                        Text(T("basis.open")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { offsets in
                for index in offsets { context.delete(coins[index]) }
                try? context.save()
            }
        }
        .navigationTitle(T("kind.coins"))
    }
}
