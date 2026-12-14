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
                VStack(alignment: .leading, spacing: 18) {
                    valueHero
                    nextStep
                    if cards.isEmpty && coins.isEmpty {
                        emptyBinder
                    } else if layoutRaw == "folders" && gameFilter == nil && search.isEmpty {
                        layoutPicker
                        FolderGrid(cards: cards, coins: coins) { game in
                            withAnimation(.spring(response: 0.3)) {
                                gameFilter = game
                                layoutRaw = "pages"
                            }
                        }
                    } else {
                        layoutPicker
                        filters
                        if shown.isEmpty {
                            Text(T("binder.noMatch")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity).padding(.vertical, 30)
                        }
                        ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                            BinderPage(number: index + 1, cards: page)
                        }
                        lookupRow
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            .screenBackground()
            .navigationTitle(T("binder.title"))
            .searchable(text: $search, prompt: T("binder.search"))
            .refreshable { await refreshPrices(all: true) }
            .sheet(isPresented: $showLookup) { PriceLookupView() }
            .sheet(isPresented: $showBundle) { BundleListingSheet(cards: cards) }
            .toolbar {
                if !cards.isEmpty {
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
                        .font(theme.font(.subheadline, weight: .semibold))
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(.regularMaterial, in: Capsule())
                        .padding(.bottom, 96)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: refreshMessage)
        }
    }

    // MARK: Kopf

    /// Summe als Spanne: belegte Preise plus geschätzte Spanne; Karten ohne Beleg oder offen stehen daneben, nicht darin.
    private var valueHero: some View {
        VStack(spacing: 10) {
            Text(cards.isEmpty ? T("binder.hero.empty") : T("binder.hero.caption"))
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(theme.onAccent.opacity(0.85))
            if summary.isAllProven {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    CountUp(summary.low, font: .system(size: 54, weight: .heavy, design: theme.fontDesign))
                    Text("€").font(.system(size: 28, weight: .bold, design: theme.fontDesign))
                }
                .foregroundStyle(theme.onAccent)
            } else {
                VStack(spacing: 0) {
                    Text(T("approx")).font(.system(size: 20, weight: .bold, design: theme.fontDesign))
                    Text(Valuation.coarseRangeText(summary.low, summary.high))
                        .font(.system(size: 46, weight: .heavy, design: theme.fontDesign))
                        .monospacedDigit()
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                }
                .foregroundStyle(theme.onAccent)
            }
            if !cards.isEmpty {
                VStack(spacing: 3) {
                    if summary.provenCount > 0 {
                        Text(T("binder.hero.proven", Money.format(summary.provenValue)))
                    }
                    if summary.estimateCount > 0 {
                        Text(T("binder.hero.estimated", Valuation.coarseRangeText(summary.estimateLow, summary.estimateHigh)))
                    }
                    if summary.missingCount > 0 {
                        Text(T("binder.hero.missing", summary.missingCount))
                    }
                }
                .font(theme.font(.footnote, weight: .semibold))
                .foregroundStyle(theme.onAccent.opacity(0.92))
                .multilineTextAlignment(.center)
            }
            Text(T("binder.hero.count", summary.cardCount, summary.uniqueCount))
                .font(theme.font(.footnote, weight: .medium))
                .foregroundStyle(theme.onAccent.opacity(0.85))
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                theme.gradient
                // Angedeutete Kartenreihen im Hintergrund
                HStack(spacing: 14) {
                    ForEach(0..<5, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(.white.opacity(0.14), lineWidth: 2)
                            .frame(width: 54, height: 54 / cardAspect)
                            .rotationEffect(.degrees(Double(index - 2) * 7))
                    }
                }
                .offset(y: 40)
            }
            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius + 6, style: .continuous))
        }
        .shadow(color: theme.accent.opacity(0.3), radius: 18, y: 10)
        .accessibilityElement(children: .combine)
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
        Card {
            HStack(spacing: 14) {
                if let thumb {
                    CardThumb(data: thumb.photo, game: thumb.gameKind, name: thumb.name, width: 44)
                } else {
                    Image(systemName: icon)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 44, height: 44)
                        .background(theme.accent.opacity(0.12), in: Circle())
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("next.label")).font(theme.font(.caption, weight: .bold)).foregroundStyle(theme.accent)
                    Text(title).font(theme.font(.headline, weight: .bold)).multilineTextAlignment(.leading)
                    Text(detail).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
            }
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
            .cardSurface()
            .overlay {
                VStack(spacing: 10) {
                    Text(T("binder.empty.title")).font(theme.heading(.title3)).multilineTextAlignment(.center)
                    Text(T("binder.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.viewfinder") }
                        .buttonStyle(.primary)
                        .frame(maxWidth: 240)
                    Button { showLookup = true } label: { Label(T("lookup.button"), systemImage: "magnifyingglass") }
                        .font(theme.font(.subheadline, weight: .semibold))
                        .tint(theme.accent)
                }
                .padding(20)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                .padding(24)
            }
        }
    }

    /// Preis ohne Foto nachsehen: frei, aber nicht als zweiter Aufnahme-Knopf oben (Gutachten Nr. 9).
    private var lookupRow: some View {
        Button { showLookup = true } label: {
            Label(T("lookup.button"), systemImage: "magnifyingglass")
                .font(theme.font(.subheadline, weight: .semibold))
                .frame(maxWidth: .infinity)
        }
        .tint(theme.accent)
        .padding(.top, 4)
    }

    private var filters: some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: T("binder.all"), selected: gameFilter == nil) { gameFilter = nil }
                    if games.count > 1 {
                        ForEach(games) { game in
                            filterChip(title: game.title, selected: gameFilter == game) { gameFilter = game }
                        }
                    }
                }
            }
            Menu {
                Picker(T("binder.sort"), selection: $sortRaw) {
                    Text(T("binder.sort.newest")).tag(Sort.newest.rawValue)
                    Text(T("binder.sort.value")).tag(Sort.value.rawValue)
                    Text(T("binder.sort.name")).tag(Sort.name.rawValue)
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down.circle.fill")
                    .font(.title2)
                    .foregroundStyle(theme.accent)
            }
            .accessibilityLabel(T("binder.sort"))
        }
    }

    /// Umschalter Liste (Ordner-Karten) · Raster (Ordnerseiten zu neun).
    private var layoutPicker: some View {
        Picker(T("binder.layout"), selection: $layoutRaw) {
            Label(T("binder.layout.folders"), systemImage: "list.bullet.rectangle").tag("folders")
            Label(T("binder.layout.pages"), systemImage: "square.grid.3x3").tag("pages")
        }
        .pickerStyle(.segmented)
        .onChange(of: layoutRaw) { _, new in
            if new == "folders" { gameFilter = nil }
        }
    }

    private func filterChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.spring(response: 0.3)) { action() }
        } label: {
            Text(title)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 14).padding(.vertical, 8)
                .foregroundStyle(selected ? theme.onAccent : .primary)
                .background(selected ? theme.actionFill : AnyShapeStyle(Color.secondary.opacity(0.12)), in: Capsule())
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
                Text(T("binder.page", number)).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                Spacer()
                let page = Valuation.summary(of: cards)
                Text(Valuation.sumText(low: page.low, high: page.high) + (page.missingCount > 0 ? " " + T("binder.page.missing", page.missingCount) : ""))
                    .font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary).monospacedDigit()
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 14) {
                ForEach(cards) { card in
                    NavigationLink { CardDetailView(card: card) } label: { BinderSlot(card: card) }
                        .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .cardSurface()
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
                    .overlay(alignment: .topTrailing) {
                        if card.quantity > 1 {
                            Text("×\(card.quantity)")
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(.black.opacity(0.6), in: Capsule())
                                .padding(5)
                        }
                    }
                    .overlay(alignment: .topLeading) {
                        if card.isFavorite {
                            Image(systemName: "star.fill")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(AppRecipe.gold)
                                .padding(5)
                                .background(.black.opacity(0.45), in: Circle())
                                .padding(4)
                        }
                    }
            }
            .aspectRatio(cardAspect, contentMode: .fit)
            Text(card.name).font(theme.font(.caption, weight: .semibold)).lineLimit(1)
            HStack(spacing: 4) {
                PriceTag(basis: Valuation.basis(of: card), currency: Valuation.currency(of: card))
                Spacer(minLength: 0)
                if let analysis { GradeBadge(condition: analysis.condition) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(card.name), \(Valuation.priceText(Valuation.basis(of: card), currency: Valuation.currency(of: card)))")
        .accessibilityAddTraits(.isButton)
    }
}

/// Ordner-Karten (Entwurf Sammlung A1): je Kartenart ein Ordner mit Anzahl, Wert und Füllstand der letzten Seite;
/// Münzen als eigener Ordner. Antippen öffnet die Ordnerseiten bzw. die Münzliste.
struct FolderGrid: View {
    @Environment(\.theme) private var theme
    let cards: [CollectedCard]
    let coins: [CollectedCoin]
    let onOpen: (CardGame) -> Void

    private var games: [CardGame] { CardGame.allCases.filter { game in cards.contains { $0.gameKind == game } } }

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(games) { game in
                let inFolder = cards.filter { $0.gameKind == game }
                let summary = Valuation.summary(of: inFolder)
                Button { onOpen(game) } label: {
                    FolderTile(title: game.title, systemImage: game.systemImage, count: summary.cardCount,
                               value: Valuation.coarseRangeText(summary.low, summary.high),
                               fill: Self.fill(inFolder.count), fillText: Self.fillText(inFolder.count))
                }
                .buttonStyle(.plain)
            }
            if !coins.isEmpty {
                let range = CoinValuation.range(of: coins)
                NavigationLink {
                    CoinListView()
                } label: {
                    FolderTile(title: T("kind.coins"), systemImage: ItemKind.coin.systemImage, count: CoinValuation.count(of: coins),
                               value: Valuation.coarseRangeText(range.low, range.high), fill: nil, fillText: nil)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Füllstand der letzten Ordnerseite (neun Fächer), 0…1.
    static func fill(_ unique: Int) -> Double {
        guard unique > 0 else { return 0 }
        let rest = unique % 9
        return rest == 0 ? 1 : Double(rest) / 9
    }

    static func fillText(_ unique: Int) -> String {
        let pages = max(1, Int((Double(unique) / 9).rounded(.up)))
        let rest = unique % 9 == 0 ? 9 : unique % 9
        return T("folder.fill", pages, rest)
    }
}

struct FolderTile: View {
    @Environment(\.theme) private var theme
    let title: String
    let systemImage: String
    let count: Int
    let value: String
    let fill: Double?
    let fillText: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: systemImage).font(.title3.weight(.bold)).foregroundStyle(theme.accent)
                Spacer()
                Text(T("folder.count", count)).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
            }
            Text(title).font(theme.heading(.headline)).lineLimit(1)
            Text(value).font(theme.font(.subheadline, weight: .bold)).monospacedDigit().foregroundStyle(theme.accent)
            if let fill, let fillText {
                ProgressView(value: fill).tint(AppRecipe.gold)
                Text(fillText).font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
        .cardSurface()
        .accessibilityElement(children: .combine)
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
                        Text(Valuation.coarseRangeText(price.low * Double(max(coin.quantity, 1)), price.high * Double(max(coin.quantity, 1)), currency: price.currency))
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
