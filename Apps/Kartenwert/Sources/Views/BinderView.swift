import SwiftUI
import SwiftData
import PhotoCore

/// Sammlung: Ordnerseiten zum Blättern (Sets nach Nummern, fehlende Nummern sichtbar), Liste zum Suchen, Münzen als Tablett.
struct BinderView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    let onScan: () -> Void

    enum Layout: String { case pages, list, coins }
    enum Sort: String, CaseIterable { case newest, value, name }

    @AppStorage("kartenwert.binderLayout") private var layoutRaw = Layout.pages.rawValue
    @AppStorage("kartenwert.sort") private var sortRaw = Sort.newest.rawValue
    @State private var search = ""
    @State private var sheetID: String?
    @State private var refreshing = false
    @State private var message: String?
    @State private var showLookup = false
    @State private var showBundle = false
    @State private var exportFile: ExportFile?
    @FocusState private var searchFocused: Bool

    struct ExportFile: Identifiable {
        let url: URL
        var id: String { url.path }
    }

    /// Gewählte Ansicht; ohne Karten gibt es nur Münzen, ohne Münzen kein Tablett.
    private var layout: Layout {
        if cards.isEmpty { return .coins }
        let wanted = Layout(rawValue: layoutRaw) ?? .pages
        return wanted == .coins && coins.isEmpty ? .pages : wanted
    }

    var body: some View {
        NavigationStack {
            Group {
                if cards.isEmpty && coins.isEmpty {
                    empty
                } else {
                    VStack(spacing: 0) {
                        if !cards.isEmpty { layoutPicker }
                        switch layout {
                        case .pages: BinderBook(cards: cards, sheetID: $sheetID)
                        case .list: list
                        case .coins: coinTray
                        }
                    }
                }
            }
            .kwScreen()
            .navigationTitle(T("tab.binder"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { tools } }
            .sheet(isPresented: $showLookup) { PriceLookupView() }
            .sheet(isPresented: $showBundle) { BundleListingSheet(cards: cards) }
            .sheet(item: $exportFile, onDismiss: CollectionExport.removeFiles) { ShareSheet(items: [$0.url]) }
            .overlay(alignment: .bottom) { toast }
            .animation(.easeOut(duration: 0.25), value: message)
        }
    }

    // MARK: Leiste

    private var tools: some View {
        HStack(spacing: 0) {
            // In der Liste steht das Suchfeld schon da.
            if !cards.isEmpty, layout != .list {
                KWIconButton(symbol: "magnifyingglass", label: T("binder.search")) {
                    Haptics.tick()
                    layoutRaw = Layout.list.rawValue
                    // Das Feld gibt es erst nach dem Wechsel zur Liste.
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 150_000_000)
                        searchFocused = true
                    }
                }
            }
            menu
        }
    }

    private var menu: some View {
        Menu {
            Button { showLookup = true } label: { Label(T("lookup.button"), systemImage: "text.magnifyingglass") }
            if !cards.isEmpty {
                Button { Task { await refreshPrices() } } label: { Label(T("binder.refresh"), systemImage: "arrow.clockwise") }
                    .disabled(refreshing)
                Button { showBundle = true } label: { Label(T("bundle.export"), systemImage: "shippingbox") }
                    .disabled(Valuation.bundleCards(cards).isEmpty)
            }
            if !(cards.isEmpty && coins.isEmpty) {
                Button {
                    exportFile = CollectionExport.file(cards: cards, coins: coins).map { ExportFile(url: $0) }
                    if exportFile == nil { show(T("csv.failed")) }
                } label: { Label(T("csv.export"), systemImage: "tablecells") }
            }
        } label: {
            if refreshing { ProgressView().frame(width: 44, height: 44) } else { KWMenuDots() }
        }
        .accessibilityLabel(T("detail.more"))
    }

    private var layoutPicker: some View {
        var options: [(value: Layout, title: String)] = [(.pages, T("binder.layout.pages")), (.list, T("binder.layout.list"))]
        if !coins.isEmpty { options.append((.coins, T("kind.coins"))) }
        return KWSwitch(label: T("binder.layout"), options: options, selection: Binding(get: { layout }, set: { layoutRaw = $0.rawValue }))
            .padding(.horizontal, KWStyle.side)
    }

    @ViewBuilder
    private var toast: some View {
        if let message {
            Text(message)
                .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.onFg)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18).padding(.vertical, 12)
                .background(KWStyle.fg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(20)
                .transition(.opacity)
        }
    }

    // MARK: Liste

    private var shown: [CollectedCard] {
        let query = search.trimmingCharacters(in: .whitespaces)
        let found = query.isEmpty ? cards : cards.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.setName.localizedCaseInsensitiveContains(query) || $0.number.localizedCaseInsensitiveContains(query)
        }
        switch Sort(rawValue: sortRaw) ?? .newest {
        case .newest: return found
        case .value: return found.sorted { ($0.priceBasis.unit ?? -1) > ($1.priceBasis.unit ?? -1) }
        case .name: return found.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                searchField.padding(.vertical, 8)
                KWMenuRow(title: T("binder.sort"), value: T("binder.sort.\((Sort(rawValue: sortRaw) ?? .newest).rawValue)")) {
                    Picker(T("binder.sort"), selection: $sortRaw) {
                        ForEach(Sort.allCases, id: \.rawValue) { Text(T("binder.sort.\($0.rawValue)")).tag($0.rawValue) }
                    }
                }
                KWHairline()
                let found = shown
                if found.isEmpty {
                    Text(T("binder.noMatch"))
                        .font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
                        .frame(maxWidth: .infinity).padding(.vertical, 40)
                }
                ForEach(found) { card in
                    NavigationLink { CardDetailView(card: card) } label: { PieceRow(card: card) }.buttonStyle(.plain)
                    KWHairline()
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .refreshable { await refreshPrices() }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(KWStyle.mute).accessibilityHidden(true)
            TextField(T("binder.search"), text: $search)
                .font(KWStyle.body(17))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($searchFocused)
            if !search.isEmpty {
                Button { search = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(KWStyle.mute).frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("binder.search.clear"))
            }
        }
        .padding(.leading, 12)
        .frame(minHeight: 44)
        .kwSurface(14)
    }

    // MARK: Münzen

    private var coinTray: some View {
        let summary = Valuation.summary(of: coins)
        return ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 0) {
                    if summary.pricedCount > 0 {
                        BigNumber(text: valueText(shownAmount(summary.value), currency: summary.currency))
                    } else {
                        Text(T("start.noPrice")).font(KWStyle.head(30))
                    }
                    Text(TN("start.priced", summary.pieceCount, summary.pricedCount, summary.pieceCount))
                        .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 13, alignment: .top)], alignment: .leading, spacing: 24) {
                    ForEach(coins) { coin in
                        NavigationLink { CoinDetailView(coin: coin) } label: { CoinCell(coin: coin) }.buttonStyle(.plain)
                    }
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(KWStyle.side)
        }
    }

    // MARK: Leer

    private var empty: some View {
        ScrollView {
            VStack(spacing: 0) {
                PocketGrid(width: 74) { _ in PocketFrame() }
                    .accessibilityHidden(true)
                Text(T("binder.empty.title")).font(KWStyle.head(30)).tracking(-0.6).accessibilityAddTraits(.isHeader).padding(.top, 32)
                Text(T("binder.empty.body")).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute).padding(.top, 10)
                Button(T("start.scan"), action: onScan).buttonStyle(.kwFilled).padding(.top, 24)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.vertical, 24)
        }
    }

    // MARK: Aktionen

    private func refreshPrices() async {
        guard !refreshing else { return }
        let targets = cards.filter { Valuation.canAskMarket($0) }
        guard !targets.isEmpty else {
            show(T("binder.refresh.none"))
            return
        }
        refreshing = true
        let updated = await PriceRefresher.refreshAll(targets, context: context)
        refreshing = false
        show(updated > 0 ? TN("binder.refreshed", updated) : T("binder.refresh.nothing"))
    }

    private func show(_ text: String) {
        message = text
        UIAccessibility.post(notification: .announcement, argument: text)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if message == text { message = nil }
        }
    }
}

// MARK: - Ordner

/// Ordner zum Umblättern, je Seite neun Taschen.
struct BinderBook: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let cards: [CollectedCard]
    @Binding var sheetID: String?

    private static let gap: CGFloat = 13

    var body: some View {
        let sheets = BinderPages.sheets(cards.map { BinderEntry(id: $0.id, game: $0.game, set: $0.setName, number: $0.number) })
        let byID = Dictionary(cards.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let index = sheets.firstIndex { $0.id == sheetID } ?? 0
        GeometryReader { proxy in
            let pocket = Self.pocketWidth(in: proxy.size)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if sheets.indices.contains(index) { header(sheets[index]).padding(.top, 14).padding(.bottom, 14) }
                    book(sheets, byID: byID, pocket: pocket)
                    if sheets.count > 1 || sheets.first?.pageInSet != nil { pager(sheets, index: index).padding(.top, 8) }
                }
                .padding(.bottom, 8)
            }
        }
        .foregroundStyle(KWStyle.fg)
    }

    /// So groß, dass neun Taschen ohne Rollen auf die Seite passen; auf sehr niedrigen Bildschirmen nicht winzig.
    static func pocketWidth(in size: CGSize) -> CGFloat {
        let byWidth = (size.width - 2 * KWStyle.side - 2 * gap) / 3
        let byHeight = (size.height - 116 - 2 * gap) / 3 * cardAspect
        return max(min(byWidth, byHeight), min(byWidth, 78), 40)
    }

    private func header(_ sheet: BinderSheet) -> some View {
        let title = Text(sheet.set.isEmpty ? T("binder.noSet") : sheet.set).font(KWStyle.head(22, relativeTo: .title2))
        let count = Text(progress(sheet)).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute).monospacedDigit()
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                title.fixedSize()
                Spacer(minLength: 0)
                count.fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                title.fixedSize(horizontal: false, vertical: true)
                count
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, KWStyle.side)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func progress(_ sheet: BinderSheet) -> String {
        if let total = sheet.total { return T("binder.progress", sheet.owned, total) }
        let set = sheet.set.lowercased()
        let same = cards.filter { $0.game == sheet.game && $0.setName.trimmingCharacters(in: .whitespaces).lowercased() == set }
        return TN("count.cards", same.count)
    }

    /// „Seite 13 von 20“ mit zwei Pfeilen; Wischen geht auch. Geblättert wird nur durch Seiten, auf denen Karten stecken.
    private func pager(_ sheets: [BinderSheet], index: Int) -> some View {
        let shown = sheets[index].pageInSet ?? (page: index + 1, count: sheets.count)
        return HStack(spacing: 0) {
            arrow("chevron.left", T("binder.previous"), to: index - 1, in: sheets)
            Text(T("binder.page", shown.page, shown.count))
                .font(KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.mute)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
            arrow("chevron.right", T("binder.next"), to: index + 1, in: sheets)
        }
        .padding(.horizontal, 8)
    }

    private func arrow(_ symbol: String, _ label: String, to target: Int, in sheets: [BinderSheet]) -> some View {
        KWIconButton(symbol: symbol, label: label) {
            guard sheets.indices.contains(target) else { return }
            Haptics.tick()
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { sheetID = sheets[target].id }
        }
        .disabled(!sheets.indices.contains(target))
        .opacity(sheets.indices.contains(target) ? 1 : 0.35)
    }

    private func book(_ sheets: [BinderSheet], byID: [UUID: CollectedCard], pocket: CGFloat) -> some View {
        let still = reduceMotion
        let height = pocket / cardAspect * 3 + 2 * Self.gap
        return ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 0) {
                ForEach(sheets) { sheet in
                    PocketGrid(width: pocket, gap: Self.gap) { slot in
                        pocketView(sheet.pockets[slot], byID: byID, width: pocket)
                    }
                    .containerRelativeFrame(.horizontal)
                    .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                        content.rotation3DEffect(.degrees(still ? 0 : phase.value * -30), axis: (x: 0, y: 1, z: 0),
                                                 anchor: phase.value < 0 ? .trailing : .leading, perspective: 0.4)
                    }
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $sheetID)
        .frame(height: height)
    }

    @ViewBuilder
    private func pocketView(_ pocket: BinderPocket, byID: [UUID: CollectedCard], width: CGFloat) -> some View {
        switch pocket {
        case .card(let id):
            if let card = byID[id] {
                NavigationLink { CardDetailView(card: card) } label: { FilledPocket(card: card, width: width) }.buttonStyle(.plain)
            } else {
                PocketFrame()
            }
        case .missing(let number):
            PocketFrame(number: number)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("binder.missing", number))
        case .free:
            PocketFrame().accessibilityHidden(true)
        }
    }
}

/// Drei mal drei Taschen.
struct PocketGrid<Pocket: View>: View {
    let width: CGFloat
    var gap: CGFloat = 13
    @ViewBuilder let pocket: (Int) -> Pocket

    var body: some View {
        VStack(spacing: gap) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: gap) {
                    ForEach(0..<3, id: \.self) { column in
                        pocket(row * 3 + column).frame(width: width, height: width / cardAspect)
                    }
                }
            }
        }
    }
}

/// Leere Tasche: eine ruhige Fläche, in der Mitte die fehlende Nummer.
struct PocketFrame: View {
    var number: String?

    var body: some View {
        RoundedRectangle(cornerRadius: 5, style: .continuous)
            .fill(KWStyle.soft)
            .overlay {
                if let number {
                    Text(number)
                        .font(.system(size: 17)).monospacedDigit()
                        .foregroundStyle(KWStyle.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(4)
                }
            }
    }
}

/// Tasche mit Karte. Holo-Karten glänzen beim Kippen, außer „Bewegung reduzieren“ ist an.
struct FilledPocket: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let card: CollectedCard
    let width: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: max(width * 0.05, 3), style: .continuous)
        let spoken = [card.name, card.number, card.quantity > 1 ? T("result.quantity", card.quantity) : "",
                      Valuation.priceText(card.priceBasis, currency: card.currencyCode)]
        CardThumb(data: card.photo, name: card.name, width: width)
            .overlay {
                if !reduceMotion, card.analysis?.card.isFoil == true { HoloShine().clipShape(shape) }
            }
            .overlay(alignment: .topTrailing) {
                if card.quantity > 1 {
                    Text(verbatim: "\(card.quantity)×")
                        .font(.system(size: 13, weight: .semibold)).monospacedDigit()
                        // Liegt auf dem Kartenbild und bleibt darum auch im dunklen Modus weiß.
                        .foregroundStyle(Color(uiColor: KWStyle.uiColor(0x111317)))
                        .padding(.horizontal, 8)
                        .frame(height: 22)
                        .background(.white, in: Capsule())
                        .padding(6)
                }
            }
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken.filter { !$0.isEmpty }.joined(separator: ", "))
            .accessibilityAddTraits(.isButton)
    }
}

/// Münze auf dem Tablett.
struct CoinCell: View {
    let coin: CollectedCoin

    var body: some View {
        let basis = coin.priceBasis
        VStack(spacing: 0) {
            CoinPicture(data: coin.photo, size: 96).padding(.bottom, 8)
            Text(coin.name).font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline)).lineLimit(2)
            Text(Valuation.priceText(basis, currency: coin.currencyCode))
                .font(KWStyle.body(15, relativeTo: .subheadline)).monospacedDigit()
                .foregroundStyle(basis.isProven ? KWStyle.fg : KWStyle.mute)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
