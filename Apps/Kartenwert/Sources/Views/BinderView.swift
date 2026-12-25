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
            .toolbar { tools }
            .sheet(isPresented: $showLookup) { PriceLookupView() }
            .sheet(isPresented: $showBundle) { BundleListingSheet(cards: cards) }
            .sheet(item: $exportFile, onDismiss: CollectionExport.removeFiles) { ShareSheet(items: [$0.url]) }
            .overlay(alignment: .bottom) { toast }
            .animation(.easeOut(duration: 0.25), value: message)
        }
    }

    // MARK: Leiste

    @ToolbarContentBuilder
    private var tools: some ToolbarContent {
        if !cards.isEmpty {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Haptics.tick()
                    layoutRaw = Layout.list.rawValue
                    // Das Feld gibt es erst nach dem Wechsel zur Liste.
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 150_000_000)
                        searchFocused = true
                    }
                } label: {
                    Image(systemName: "magnifyingglass")
                }
                .accessibilityLabel(T("binder.search"))
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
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
                if refreshing { ProgressView() } else { Image(systemName: "ellipsis.circle") }
            }
            .accessibilityLabel(T("detail.more"))
        }
    }

    private var layoutPicker: some View {
        Picker(T("binder.layout"), selection: Binding(get: { layout.rawValue }, set: { layoutRaw = $0 })) {
            Text(T("binder.layout.pages")).tag(Layout.pages.rawValue)
            Text(T("binder.layout.list")).tag(Layout.list.rawValue)
            if !coins.isEmpty { Text(T("kind.coins")).tag(Layout.coins.rawValue) }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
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
                KWMenuRow(title: T("binder.sort")) {
                    Picker(T("binder.sort"), selection: $sortRaw) {
                        ForEach(Sort.allCases, id: \.rawValue) { Text(T("binder.sort.\($0.rawValue)")).tag($0.rawValue) }
                    }
                }
                .font(KWStyle.body(15, relativeTo: .subheadline))
                let found = shown
                if found.isEmpty {
                    Text(T("binder.noMatch"))
                        .font(KWStyle.body(16, relativeTo: .body)).foregroundStyle(KWStyle.mute)
                        .frame(maxWidth: .infinity).padding(.vertical, 40)
                }
                ForEach(found) { card in
                    NavigationLink { CardDetailView(card: card) } label: { PieceRow(card: card) }.buttonStyle(.plain)
                    KWHairline()
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .refreshable { await refreshPrices() }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(KWStyle.mute).accessibilityHidden(true)
            TextField(T("binder.search"), text: $search)
                .font(KWStyle.body(17, relativeTo: .body))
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
        .background(KWStyle.track, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: Münzen

    private var coinTray: some View {
        let summary = Valuation.summary(of: coins)
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(summary.pricedCount > 0 ? valueText(summary.value, currency: summary.currency) : T("start.noPrice"))
                        .font(KWStyle.head(30, relativeTo: .title))
                    Text(T("start.priced", summary.pricedCount, summary.pieceCount))
                        .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 16, alignment: .top)], alignment: .leading, spacing: 22) {
                    ForEach(coins) { coin in
                        NavigationLink { CoinDetailView(coin: coin) } label: { CoinCell(coin: coin) }.buttonStyle(.plain)
                    }
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(20)
        }
    }

    // MARK: Leer

    private var empty: some View {
        ScrollView {
            VStack(spacing: 16) {
                PocketGrid(width: 74) { _ in PocketFrame() }
                    .accessibilityHidden(true)
                Text(T("binder.empty.title")).font(KWStyle.head(24, relativeTo: .title2)).accessibilityAddTraits(.isHeader)
                Text(T("binder.empty.body")).font(KWStyle.body(16, relativeTo: .body)).foregroundStyle(KWStyle.mute)
                Button(T("start.scan"), action: onScan).buttonStyle(.kwFilled)
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(KWStyle.fg)
            .padding(24)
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
    @Environment(\.dynamicTypeSize) private var typeSize
    let cards: [CollectedCard]
    @Binding var sheetID: String?

    private static let gap: CGFloat = 10

    var body: some View {
        let sheets = BinderPages.sheets(cards.map { BinderEntry(id: $0.id, game: $0.game, set: $0.setName, number: $0.number) })
        let byID = Dictionary(cards.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let index = sheets.firstIndex { $0.id == sheetID } ?? 0
        GeometryReader { proxy in
            let pocket = Self.pocketWidth(in: proxy.size)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header(sheets: sheets, index: index)
                    book(sheets, byID: byID, pocket: pocket)
                    if sheets.count > 1 {
                        Text(T("binder.page", index + 1, sheets.count))
                            .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute).monospacedDigit()
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.bottom, 12)
            }
        }
        .foregroundStyle(KWStyle.fg)
    }

    /// So groß, dass neun Taschen ohne Rollen auf die Seite passen; auf sehr niedrigen Bildschirmen nicht winzig.
    static func pocketWidth(in size: CGSize) -> CGFloat {
        let byWidth = (size.width - 40 - 2 * gap) / 3
        let byHeight = (size.height - 130 - 2 * gap) / 3 * cardAspect
        return max(min(byWidth, byHeight), min(byWidth, 78), 40)
    }

    @ViewBuilder
    private func header(sheets: [BinderSheet], index: Int) -> some View {
        if sheets.indices.contains(index) {
            let sheet = sheets[index]
            VStack(alignment: .leading, spacing: 6) {
                line(Text(sheet.set.isEmpty ? T("binder.noSet") : sheet.set).font(KWStyle.head(28, relativeTo: .title)),
                     Text(progress(sheet)).font(KWStyle.body(15, relativeTo: .subheadline)))
                if let total = sheet.total { SetRuler(owned: owned(sheet), total: total, page: pageRange(sheet)) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
        }
    }

    /// Eigene Nummern des Sets.
    private func owned(_ sheet: BinderSheet) -> [Int] {
        let set = sheet.set.lowercased()
        let same = cards.filter { $0.game == sheet.game && $0.setName.trimmingCharacters(in: .whitespaces).lowercased() == set }
        return Array(Set(same.compactMap { BinderPages.printed($0.number)?.value })).sorted()
    }

    /// Nummern der offenen Seite, aus der ersten Tasche mit Nummer.
    private func pageRange(_ sheet: BinderSheet) -> ClosedRange<Int>? {
        for (slot, pocket) in sheet.pockets.enumerated() {
            var number: Int?
            switch pocket {
            case .missing(let text): number = Int(text)
            case .card(let id): number = cards.first { $0.id == id }.flatMap { BinderPages.printed($0.number)?.value }
            case .free: number = nil
            }
            if let number, number > slot { return (number - slot)...(number - slot + BinderPages.perPage - 1) }
        }
        return nil
    }

    private func line(_ left: Text, _ right: Text) -> some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            left.lineLimit(stacked ? nil : 1).minimumScaleFactor(0.7)
            if !stacked { Spacer(minLength: 0) }
            right.foregroundStyle(KWStyle.mute).monospacedDigit()
        }
    }

    private func progress(_ sheet: BinderSheet) -> String {
        if let total = sheet.total { return T("binder.progress", sheet.owned, total) }
        let count = cards.filter { $0.game == sheet.game && $0.setName.trimmingCharacters(in: .whitespaces).lowercased() == sheet.set.lowercased() }.count
        return TN("count.cards", count)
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
            PocketFrame(number: number, width: width)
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
    var gap: CGFloat = 10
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

/// Leere Ordnertasche: nur die vier Winkel, in der Mitte die fehlende Nummer.
struct PocketFrame: View {
    var number: String?
    var width: CGFloat = 100

    var body: some View {
        PocketCorners()
            .stroke(KWStyle.tick, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            .padding(1)
            .overlay {
                if let number {
                    Text(number)
                        .font(.system(size: max(width * 0.17, 12), weight: .medium)).monospacedDigit()
                        .foregroundStyle(KWStyle.mute)
                }
            }
    }
}

struct PocketCorners: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let arm = rect.width * 0.17, bend = rect.width * 0.05
        let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (rect.minX, rect.minY, 1, 1), (rect.maxX, rect.minY, -1, 1), (rect.minX, rect.maxY, 1, -1), (rect.maxX, rect.maxY, -1, -1)
        ]
        for (x, y, dx, dy) in corners {
            path.move(to: CGPoint(x: x, y: y + dy * arm))
            path.addLine(to: CGPoint(x: x, y: y + dy * bend))
            path.addQuadCurve(to: CGPoint(x: x + dx * bend, y: y), control: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x + dx * arm, y: y))
        }
        return path
    }
}

/// Tasche mit Karte. Holo-Karten glänzen beim Kippen, außer „Bewegung reduzieren“ ist an.
struct FilledPocket: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let card: CollectedCard
    let width: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: max(width * 0.05, 3), style: .continuous)
        CardThumb(data: card.photo, name: card.name, width: width)
            .overlay {
                if !reduceMotion, card.analysis?.card.isFoil == true { HoloShine().clipShape(shape) }
            }
            .overlay(alignment: .bottomTrailing) {
                if card.quantity > 1 {
                    Text(verbatim: "×\(card.quantity)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(KWStyle.fg)
                        .padding(.horizontal, 7).padding(.vertical, 3)
                        .background(KWStyle.card, in: Capsule())
                        .padding(5)
                }
            }
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([card.name, card.number, Valuation.priceText(card.priceBasis, currency: card.currencyCode)].filter { !$0.isEmpty }.joined(separator: ", "))
            .accessibilityAddTraits(.isButton)
    }
}

/// Münze auf dem Tablett.
struct CoinCell: View {
    let coin: CollectedCoin

    var body: some View {
        let basis = coin.priceBasis
        VStack(spacing: 6) {
            CoinPicture(data: coin.photo, size: 88)
            Text(coin.name).font(KWStyle.body(14, weight: .semibold, relativeTo: .subheadline)).lineLimit(2)
            Text(Valuation.priceText(basis, currency: coin.currencyCode))
                .font(basis.isProven ? KWStyle.price(14) : KWStyle.body(14, relativeTo: .subheadline))
                .foregroundStyle(basis.isProven ? KWStyle.fg : KWStyle.mute)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
