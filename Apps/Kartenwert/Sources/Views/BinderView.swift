import SwiftUI
import SwiftData
import PhotoCore

/// Sammlung: Ordnerseiten zum Blättern (Sets nach Nummern, fehlende Nummern sichtbar) oder „Nur meine“ ohne Lücken, Liste zum Suchen, Münzen als Tablett.
struct BinderView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    let onScan: () -> Void

    enum Layout: String { case pages, mine, list, coins }
    enum Sort: String, CaseIterable { case newest, value, name }

    @AppStorage("kartenwert.binderLayout") private var layoutRaw = Layout.pages.rawValue
    @AppStorage("kartenwert.sort") private var sortRaw = Sort.newest.rawValue
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var steps = CardSteps()
    @State private var query = ""
    @State private var sheetID: String?
    @State private var refreshing = false
    @State private var message: String?
    /// Wichtiges (keine Verbindung, Datei nicht erstellt) bleibt stehen, bis man es schließt.
    @State private var staysOpen = false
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

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Neue Gestaltung: Die Ordnerseiten liegen als Album auf einem getönten Grund, dort sind Knöpfe weiß.
    private var isAlbum: Bool { isBold && layout == .pages && !cards.isEmpty }
    private var surface: Color { isAlbum ? AlbumPage.surface : KWStyle.soft }

    var body: some View {
        NavigationStack(path: $steps.path) {
            Group {
                if cards.isEmpty && coins.isEmpty {
                    empty
                } else {
                    VStack(spacing: 0) {
                        bar
                        switch layout {
                        case .pages: BinderBook(cards: cards, sheetID: $sheetID) { layoutRaw = Layout.mine.rawValue }
                        case .mine: OwnCards(cards: cards) { layoutRaw = Layout.pages.rawValue }
                        case .list: list
                        case .coins: coinTray
                        }
                    }
                }
            }
            .binderGround(isAlbum: isAlbum)
            .kwScreen(isOpen: isAlbum)
            .navigationTitle(T("tab.binder"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showLookup) { PriceLookupView() }
            .sheet(isPresented: $showBundle) { BundleListingSheet(cards: cards) }
            .sheet(item: $exportFile, onDismiss: CollectionExport.removeFiles) { ShareSheet(items: [$0.url]) }
            .overlay(alignment: .bottom) { toast }
            .animation(.easeOut(duration: 0.25), value: message)
            .cardSteps()
        }
        .environment(steps)
    }

    // MARK: Leiste

    /// Kopfzeile: links Karten oder Münzen, rechts Suche und alles Weitere als Kreise.
    private var bar: some View {
        HStack(spacing: 8) {
            if cards.isEmpty || coins.isEmpty {
                Text(T("tab.binder")).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline)).lineLimit(1).minimumScaleFactor(0.6)
            } else {
                KWSwitch(label: T("binder.layout"), options: [(value: false, title: T("kind.cards")), (value: true, title: T("kind.coins"))],
                         selection: Binding(get: { layout == .coins }, set: { layoutRaw = ($0 ? Layout.coins : .pages).rawValue }), fillsWidth: false,
                         track: surface, isStrong: isBold)
            }
            Spacer(minLength: 0)
            if layout == .list {
                roundButton("square.grid.2x2", T("binder.layout.pages")) { layoutRaw = Layout.pages.rawValue }
            } else if !cards.isEmpty {
                roundButton("magnifyingglass", T("binder.search"), action: search)
            }
            menu
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.horizontal, KWStyle.side)
        // Etwas Abstand nach oben, sonst kappt der Seitenrand die runden Knöpfe um einen Strich.
        .padding(.top, 2)
        .padding(.bottom, 2)
    }

    private func roundButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: { roundSymbol(symbol) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }

    private func roundSymbol(_ name: String) -> some View {
        KWBarSymbol(name: name).frame(width: 44, height: 44).background(surface, in: Circle()).contentShape(Circle())
    }

    /// Öffnet die Liste mit dem Suchfeld.
    private func search() {
        layoutRaw = Layout.list.rawValue
        // Das Feld gibt es erst nach dem Wechsel zur Liste.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 150_000_000)
            searchFocused = true
        }
    }

    private var menu: some View {
        Menu {
            if !cards.isEmpty {
                let isList = layout == .list
                Button { layoutRaw = (isList ? Layout.pages : .list).rawValue } label: {
                    Label(T(isList ? "binder.layout.pages" : "binder.layout.list"), systemImage: isList ? "square.grid.2x2" : "list.bullet")
                }
            }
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
                    if exportFile == nil { show(T("csv.failed") + " " + T("csv.failed.help"), stays: true) }
                } label: { Label(T("csv.export"), systemImage: "tablecells") }
            }
        } label: {
            if refreshing { ProgressView().frame(width: 44, height: 44) } else { roundSymbol("ellipsis") }
        }
        .accessibilityLabel(T("detail.more"))
    }

    @ViewBuilder
    private var toast: some View {
        if let message {
            HStack(spacing: 0) {
                Text(message)
                    .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                    .multilineTextAlignment(staysOpen ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
                if staysOpen {
                    Button { self.message = nil } label: {
                        Image(systemName: "xmark").font(.system(size: 14, weight: .semibold)).frame(width: 44, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                }
            }
                .foregroundStyle(KWStyle.onFg)
                .padding(.leading, 18).padding(.trailing, staysOpen ? 4 : 18)
                .background(KWStyle.fg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(20)
                .transition(.opacity)
        }
    }

    // MARK: Liste

    private var shown: [CollectedCard] {
        let query = self.query.trimmingCharacters(in: .whitespaces)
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
                    NavigationLink(value: CardStep.card(card)) { PieceRow(card: card) }.buttonStyle(.plain)
                    KWHairline()
                }
            }
            // Beim Sortieren sieht man, wohin eine Karte rutscht.
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: sortRaw)
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.bottom, 24)
        }
        .kwFade()
        .scrollDismissesKeyboard(.immediately)
        .refreshable { await refreshPrices() }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(KWStyle.mute).accessibilityHidden(true)
            TextField(T("binder.search"), text: $query)
                .font(KWStyle.body(17))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($searchFocused)
            if !query.isEmpty {
                Button { query = "" } label: {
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
                    ForEach(Valuation.sumNotes(summary), id: \.self) {
                        Text($0).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    }
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 13, alignment: .top)], alignment: .leading, spacing: 24) {
                    ForEach(coins) { coin in
                        NavigationLink(value: CardStep.coin(coin)) { CoinCell(coin: coin) }.buttonStyle(.plain)
                    }
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(KWStyle.side)
        }
        .kwFade()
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
        let result = await PriceRefresher.refreshAll(targets, context: context)
        refreshing = false
        let found = result.updated > 0 ? TN("binder.refreshed", result.updated) : ""
        show(result.isOffline ? [found, T("price.offline")].filter { !$0.isEmpty }.joined(separator: " ") : found.isEmpty ? T("binder.refresh.nothing") : found,
             stays: result.isOffline)
    }

    private func show(_ text: String, stays: Bool = false) {
        staysOpen = stays
        message = text
        UIAccessibility.post(notification: .announcement, argument: text)
        guard !stays else { return }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if message == text { message = nil }
        }
    }
}

// MARK: - Ordner

/// Ordner zum Umblättern, je Seite neun Taschen. Unter jeder Karte steht ihr Preis. Ganz unten bleiben alle Seiten des Sets als Streifen
/// stehen, auch wenn die Taschen auf einem kleinen iPhone rollen.
struct BinderBook: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let cards: [CollectedCard]
    @Binding var sheetID: String?
    /// Wechsel zu „Nur meine“.
    let onOwn: () -> Void

    private static let rowGap: CGFloat = 6, captionGap: CGFloat = 4, stripHeight: CGFloat = 52
    /// Luft über und unter dem Streifen, dazwischen seine Zeile „Seite 13 von 20, 6 Karten fehlen“.
    private static let stripTop: CGFloat = 8, stripBottom: CGFloat = 14, lineGap: CGFloat = 6
    private static var lineSize: CGFloat { min(KWStyle.scaled(13, .footnote), 20) }
    private static var lineHeight: CGFloat { (lineSize * 1.3).rounded(.up) }
    /// Kopf mit Set-Namen samt Abstand nach oben und unten.
    private static let headTop: CGFloat = 6, headBottom: CGFloat = 8, headline: CGFloat = 58
    /// Neue Gestaltung: mehr Luft um den Namen und Platz für den Schatten der Albumseite.
    private static let albumTop: CGFloat = 10, albumGap: CGFloat = 14, albumShade: CGFloat = 6

    var body: some View {
        let sheets = BinderPages.sheets(cards.map(\.binderEntry))
        let byID = Dictionary(cards.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let index = sheets.firstIndex { $0.id == sheetID } ?? 0
        let isAlbum = LookVariant.shown(lookRaw) == .bold
        GeometryReader { proxy in
            let pocket = isAlbum ? Self.albumPocket(in: proxy.size, caption: Self.captionHeight) : Self.pocketWidth(in: proxy.size, caption: Self.captionHeight)
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if sheets.indices.contains(index) {
                            header(sheets, index: index, isAlbum: isAlbum)
                                .padding(.top, isAlbum ? Self.albumTop : Self.headTop)
                                .padding(.bottom, isAlbum ? Self.albumGap : Self.headBottom)
                        }
                        if isAlbum {
                            album(sheets, byID: byID, pocket: pocket, width: proxy.size.width)
                        } else {
                            book(sheets, byID: byID, pocket: pocket, gap: Self.columnGap(proxy.size.width, pocket: pocket))
                        }
                    }
                }
                .kwFade(largeOnly: true, ground: isAlbum ? AlbumPage.ground : KWStyle.bg)
                if sheets.indices.contains(index) {
                    foot(sheets, index: index, width: proxy.size.width - 2 * KWStyle.side, isAlbum: isAlbum).padding(.top, Self.stripTop).padding(.bottom, Self.stripBottom)
                }
            }
        }
        .foregroundStyle(KWStyle.fg)
    }

    /// Höhe der Preiszeile unter einer Tasche. Sie wächst nur so weit, wie eine Tasche breit genug ist.
    static var captionSize: CGFloat { min(KWStyle.scaled(15, .subheadline), 22) }
    static var captionHeight: CGFloat { (captionSize * 1.3).rounded(.up) }

    /// So groß, dass neun Taschen mit Preis ohne Rollen auf die Seite passen; auf sehr niedrigen Bildschirmen nicht winzig.
    static func pocketWidth(in size: CGSize, caption: CGFloat) -> CGFloat {
        let byWidth = min((size.width - 2 * KWStyle.side - 2 * 20) / 3, 113)
        let around = headTop + headline + headBottom + stripTop + lineHeight + lineGap + stripHeight + stripBottom + 2
        let byHeight = ((size.height - around - 2 * rowGap) / 3 - captionGap - caption) * cardAspect
        return max(min(byWidth, byHeight), min(byWidth, 78), 40)
    }

    /// Neue Gestaltung: Karte im Fach der Albumseite, ebenfalls so groß, dass alles ohne Rollen passt.
    static func albumPocket(in size: CGSize, caption: CGFloat) -> CGFloat {
        let head: CGFloat = albumTop + headline + albumGap + albumShade
        let strip: CGFloat = stripTop + lineHeight + lineGap + stripHeight + stripBottom + 2
        return AlbumPage.pocketWidth(width: size.width, height: size.height - head - strip, caption: caption)
    }

    /// Höchstens 20, damit die neun Taschen als eine Albumseite zusammenhalten; kleinere Taschen stehen mittig.
    static func columnGap(_ width: CGFloat, pocket: CGFloat) -> CGFloat {
        let free: CGFloat = max((width - 2 * KWStyle.side - 3 * pocket) / 2, 13)
        return min(free, 20)
    }

    private func header(_ sheets: [BinderSheet], index: Int, isAlbum: Bool) -> some View {
        let sheet = sheets[index]
        let starts = Self.firstSheets(sheets)
        return BinderHead(isOwn: false, onToggle: onOwn, surface: isAlbum ? AlbumPage.surface : KWStyle.soft) {
            if starts.count > 1 {
                Menu {
                    ForEach(starts) { start in
                        Button(Self.title(start)) { sheetID = start.id }
                    }
                } label: { SetTitle(sheet: sheet, isMenu: true, isAiry: isAlbum) }
                    .buttonStyle(.plain)
            } else {
                SetTitle(sheet: sheet, isAiry: isAlbum).accessibilityAddTraits(.isHeader)
            }
        }
        .frame(minHeight: Self.headline)
        .padding(.horizontal, KWStyle.side)
    }

    /// Erste Seite jedes Sets, in der Reihenfolge des Ordners.
    static func firstSheets(_ sheets: [BinderSheet]) -> [BinderSheet] {
        var seen = Set<String>()
        return sheets.filter { seen.insert($0.key).inserted }
    }

    static func title(_ sheet: BinderSheet) -> String { sheet.set.isEmpty ? T("binder.noSet") : sheet.set }

    static func progress(_ sheet: BinderSheet) -> String { sheet.progress ?? TN("count.cards", sheet.cards) }

    /// Ein Set in „Nur meine“: seine erste Ordnerseite und alle eigenen Karten.
    struct OwnSet: Identifiable {
        let first: BinderSheet
        let ids: [UUID]
        var id: String { first.id }
    }

    /// Jedes Set mit seinen eigenen Karten in der Reihenfolge des Ordners, ohne die Lücken.
    static func ownSets(_ sheets: [BinderSheet]) -> [OwnSet] {
        firstSheets(sheets).map { first in
            let same = sheets.filter { $0.key == first.key }
            let ids = same.flatMap(\.pockets).compactMap { pocket -> UUID? in
                if case .card(let id) = pocket { return id }
                return nil
            }
            return OwnSet(first: first, ids: ids)
        }
    }

    // MARK: Seiten

    /// Mit gedruckter Set-Größe alle Seiten des Sets als Streifen, sonst zwei Pfeile. Wischen geht immer.
    @ViewBuilder
    private func foot(_ sheets: [BinderSheet], index: Int, width: CGFloat, isAlbum: Bool) -> some View {
        if let shown = sheets[index].pageInSet {
            let line = Self.pageLine(sheets[index], page: shown.page, count: shown.count)
            VStack(alignment: .leading, spacing: Self.lineGap) {
                Text(line)
                    .font(.system(size: Self.lineSize)).monospacedDigit()
                    .foregroundStyle(KWStyle.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(height: Self.lineHeight)
                strip(sheets, index: index, count: shown.count, width: width, isAlbum: isAlbum)
            }
            .padding(.horizontal, KWStyle.side)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(line)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: turn(to: index + 1, in: sheets)
                case .decrement: turn(to: index - 1, in: sheets)
                @unknown default: break
                }
            }
        } else if sheets.count > 1 {
            pager(sheets, index: index)
        }
    }

    /// „Seite 13 von 20, 6 Karten fehlen“; ist die Seite voll, nur die Seite.
    static func pageLine(_ sheet: BinderSheet, page: Int, count: Int) -> String {
        let text = T("binder.page", page, count)
        let missing = sheet.pockets.filter { pocket in
            if case .missing = pocket { return true }
            return false
        }.count
        return missing > 0 ? TN("binder.pageMissing", missing, text, missing) : text
    }

    private static let markGap: CGFloat = 2

    /// Breite einer Seite im Streifen: eine ungerade Zahl passt genau hinein. So steht die offene Seite in der Mitte, und am Rand ist nie
    /// eine Seite angeschnitten.
    static func markWidth(_ available: CGFloat) -> CGFloat {
        let fitting = max(Int((available + markGap) / (44 + markGap)), 1)
        let count = CGFloat(fitting % 2 == 0 ? fitting - 1 : fitting)
        return max((available - markGap * (count - 1)) / count, 44)
    }

    /// Jede Seite als kleines Bild ihrer neun Taschen; dunkel ist, was schon steckt. Leere Seiten lassen sich nicht öffnen.
    private func strip(_ sheets: [BinderSheet], index: Int, count: Int, width: CGFloat, isAlbum: Bool) -> some View {
        let current = sheets[index], mark = Self.markWidth(width)
        let own = Self.pages(of: current, in: sheets)
        return ScrollViewReader { reader in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: Self.markGap) {
                    ForEach(1...max(count, 1), id: \.self) { page in
                        Button {
                            if let sheet = own[page] { show(sheet) }
                        } label: {
                            PageMark(page: page, filled: Self.filled(own[page]), isCurrent: page == current.page, width: mark, isAlbum: isAlbum)
                        }
                        .buttonStyle(MarkStyle())
                        .disabled(own[page] == nil)
                        .id(page)
                    }
                }
                .scrollTargetLayout()
            }
            // Rastet auf ganzen Seiten ein.
            .scrollTargetBehavior(.viewAligned)
            .frame(height: Self.stripHeight)
            .task(id: current.id) {
                // Erst nach dem ersten Zeichnen kennt der Streifen seine Breite.
                try? await Task.sleep(nanoseconds: 50_000_000)
                reader.scrollTo(current.page ?? 1, anchor: .center)
            }
        }
    }

    /// Seiten desselben Sets, nach Seitenzahl.
    static func pages(of sheet: BinderSheet, in sheets: [BinderSheet]) -> [Int: BinderSheet] {
        var result: [Int: BinderSheet] = [:]
        for other in sheets where other.key == sheet.key {
            if let page = other.page { result[page] = other }
        }
        return result
    }

    static func filled(_ sheet: BinderSheet?) -> [Bool] {
        guard let sheet else { return Array(repeating: false, count: BinderPages.perPage) }
        return sheet.pockets.map { pocket in
            if case .card = pocket { return true }
            return false
        }
    }

    private func show(_ sheet: BinderSheet) {
        Haptics.tick()
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { sheetID = sheet.id }
    }

    private func turn(to target: Int, in sheets: [BinderSheet]) {
        if sheets.indices.contains(target) { show(sheets[target]) }
    }

    /// Seitenzahl mit zwei Pfeilen für Sets ohne gedruckte Größe.
    private func pager(_ sheets: [BinderSheet], index: Int) -> some View {
        HStack(spacing: 0) {
            arrow("chevron.left", T("binder.previous"), to: index - 1, in: sheets)
            Text(T("binder.page", index + 1, sheets.count))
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
        KWIconButton(symbol: symbol, label: label) { turn(to: target, in: sheets) }
            .disabled(!sheets.indices.contains(target))
            .opacity(sheets.indices.contains(target) ? 1 : 0.35)
    }

    // MARK: Taschen

    private func book(_ sheets: [BinderSheet], byID: [UUID: CollectedCard], pocket: CGFloat, gap: CGFloat) -> some View {
        let still = reduceMotion
        let row = pocket / cardAspect + Self.captionGap + Self.captionHeight
        return ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 0) {
                ForEach(sheets) { sheet in
                    page(sheet, byID: byID, pocket: pocket, gap: gap)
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
        .frame(height: row * 3 + 2 * Self.rowGap)
    }

    /// Neue Gestaltung: dieselben Seiten als dunkles Album, geblättert wird gleich.
    private func album(_ sheets: [BinderSheet], byID: [UUID: CollectedCard], pocket: CGFloat, width: CGFloat) -> some View {
        let still = reduceMotion
        let height = AlbumPage.cellHeight(pocket: pocket, caption: Self.captionHeight)
        let cell = CGSize(width: AlbumPage.cellWidth(width), height: height)
        return ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 0) {
                ForEach(sheets) { sheet in
                    AlbumSheet(cell: cell) { slot in
                        albumPocketView(sheet.pockets[slot], byID: byID, width: pocket, cell: cell)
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
        .scrollClipDisabled()
        .frame(height: height * 3)
        .padding(.bottom, Self.albumShade)
    }

    @ViewBuilder
    private func albumPocketView(_ pocket: BinderPocket, byID: [UUID: CollectedCard], width: CGFloat, cell: CGSize) -> some View {
        switch pocket {
        case .card(let id):
            if let card = byID[id] {
                AlbumCard(card: card, width: width, cell: cell)
            } else {
                AlbumGap(width: width)
            }
        case .missing(let number):
            AlbumGap(number: number, width: width)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("binder.missing", number))
        case .free:
            AlbumGap(width: width).accessibilityHidden(true)
        }
    }

    private func page(_ sheet: BinderSheet, byID: [UUID: CollectedCard], pocket: CGFloat, gap: CGFloat) -> some View {
        VStack(spacing: Self.rowGap) {
            ForEach(0..<3, id: \.self) { row in
                HStack(alignment: .top, spacing: gap) {
                    ForEach(0..<3, id: \.self) { column in
                        pocketView(sheet.pockets[row * 3 + column], byID: byID, width: pocket)
                            .frame(width: pocket, height: pocket / cardAspect + Self.captionGap + Self.captionHeight, alignment: .top)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func pocketView(_ pocket: BinderPocket, byID: [UUID: CollectedCard], width: CGFloat) -> some View {
        let height = width / cardAspect
        switch pocket {
        case .card(let id):
            if let card = byID[id] {
                PocketCard(card: card, width: width, gap: Self.captionGap)
            } else {
                PocketFrame().frame(height: height)
            }
        case .missing(let number):
            // Die Nummer wächst mit der Schrift, höchstens so weit, wie sie in die Tasche passt.
            PocketFrame(number: number, numberSize: min(KWStyle.scaled(17, .body), width * 0.36)).frame(height: height)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("binder.missing", number))
        case .free:
            PocketFrame().frame(height: height).accessibilityHidden(true)
        }
    }

    /// Preis unter der Tasche; bei mehreren gleichen Karten mit Anzahl: „2 × 21 €“.
    static func caption(_ card: CollectedCard) -> String {
        let price = Valuation.priceText(card.priceBasis, currency: card.currencyCode)
        return card.pieces > 1 && card.priceBasis.isProven ? "\(card.pieces)\u{00A0}×\u{00A0}" + price : price
    }
}

/// Karte in der Tasche mit ihrem Preis darunter; antippen öffnet sie.
private struct PocketCard: View {
    let card: CollectedCard
    let width: CGFloat
    let gap: CGFloat

    var body: some View {
        NavigationLink(value: CardStep.card(card)) {
            VStack(alignment: .leading, spacing: gap) {
                FilledPocket(card: card, width: width)
                Text(BinderBook.caption(card))
                    .font(.system(size: BinderBook.captionSize, weight: .medium)).monospacedDigit()
                    .foregroundStyle(card.priceBasis.isProven ? KWStyle.fg : KWStyle.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(height: BinderBook.captionHeight)
                    .accessibilityHidden(true)
            }
        }
        .buttonStyle(.plain)
    }
}

extension BinderSheet {
    /// „197 von 197 Karten und 1 Sonderkarte“; `nil` ohne gedruckte Set-Größe.
    var progress: String? {
        guard let total else { return nil }
        let text = T("binder.progress", owned, total)
        return extra > 0 ? TN("binder.extra", extra, text, extra) : text
    }
}

/// Name des Sets, darunter klein, wie viele Karten davon da sind. `isMenu`: Antippen wechselt das Set.
private struct SetTitle: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let sheet: BinderSheet
    var isMenu = false
    /// Neue Gestaltung: mehr Luft zwischen Name und Zahl, die Zahl größer.
    var isAiry = false

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let arrow = Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.down")).font(.system(size: 14, weight: .semibold))
        let name = Text(BinderBook.title(sheet)).font(KWStyle.head(28, relativeTo: .title2))
        VStack(alignment: .leading, spacing: isAiry ? 3 : 0) {
            (isMenu ? name + arrow : name)
                .lineLimit(isLarge ? nil : 1)
                .minimumScaleFactor(0.6)
            // „3 von 180 Karten“ ist neben der Seite selbst das Wichtigste.
            Text(BinderBook.progress(sheet))
                .font(KWStyle.body(isAiry ? 17 : 15, weight: .semibold, relativeTo: .subheadline)).foregroundStyle(KWStyle.fg).monospacedDigit()
        }
        .foregroundStyle(KWStyle.fg)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Kopf der Sammlung: links das Set, rechts der Schalter „Nur meine“, schwarz, solange er an ist. In sehr großer Schrift untereinander.
private struct BinderHead<Title: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let isOwn: Bool
    let onToggle: () -> Void
    var surface = KWStyle.soft
    @ViewBuilder let title: Title

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            title
            Button {
                Haptics.tick()
                onToggle()
            } label: {
                Text(T("binder.mine"))
                    .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                    .foregroundStyle(isOwn ? KWStyle.onFg : KWStyle.fg)
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 36)
                    .background(isOwn ? KWStyle.fg : surface, in: Capsule())
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .fixedSize()
            .accessibilityAddTraits(isOwn ? .isSelected : [])
        }
    }
}

/// „Nur meine“: alle eigenen Karten groß und ohne Lücken, Set für Set in derselben Reihenfolge wie im Ordner.
struct OwnCards: View {
    let cards: [CollectedCard]
    /// Zurück zu den Ordnerseiten.
    let onPages: () -> Void

    private static let gap: CGFloat = 25

    /// Zwei Karten nebeneinander, auf breiten Bildschirmen mehr.
    static func columns(_ available: CGFloat) -> (count: Int, width: CGFloat) {
        let count = max(Int((available + gap) / (190 + gap)), 2)
        return (count, max((available - gap * CGFloat(count - 1)) / CGFloat(count), 40))
    }

    var body: some View {
        let sheets = BinderPages.sheets(cards.map(\.binderEntry))
        let byID = Dictionary(cards.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let sets = BinderBook.ownSets(sheets)
        GeometryReader { proxy in
            let columns = Self.columns(proxy.size.width - 2 * KWStyle.side)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 28) {
                    ForEach(sets) { set in
                        VStack(alignment: .leading, spacing: 12) {
                            if set.id == sets.first?.id {
                                BinderHead(isOwn: true, onToggle: onPages) { title(set.first) }.frame(minHeight: 52)
                            } else {
                                title(set.first)
                            }
                            grid(set.ids.compactMap { byID[$0] }, columns: columns)
                        }
                    }
                }
                .padding(.horizontal, KWStyle.side)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .kwFade()
        }
        .foregroundStyle(KWStyle.fg)
    }

    private func title(_ sheet: BinderSheet) -> some View {
        SetTitle(sheet: sheet).accessibilityAddTraits(.isHeader)
    }

    private func grid(_ shown: [CollectedCard], columns: (count: Int, width: CGFloat)) -> some View {
        let items = Array(repeating: GridItem(.fixed(columns.width), spacing: Self.gap, alignment: .top), count: columns.count)
        return LazyVGrid(columns: items, alignment: .leading, spacing: 14) {
            ForEach(shown) { PocketCard(card: $0, width: columns.width, gap: 7) }
        }
    }
}

/// Gesperrte Seiten blassen nicht zusätzlich aus: Ihre Zahl bleibt lesbar.
private struct MarkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label.opacity(configuration.isPressed ? 0.6 : 1) }
}

/// Eine Ordnerseite als kleines Bild: neun Taschen, dunkel ist, was schon steckt. Darunter die Seitenzahl. Tippfläche mindestens 44 mal 52.
private struct PageMark: View {
    let page: Int
    let filled: [Bool]
    let isCurrent: Bool
    let width: CGFloat
    var isAlbum = false

    var body: some View {
        let empty = isAlbum ? AlbumPage.mark : KWStyle.off
        let ground = isAlbum ? AlbumPage.surface : KWStyle.soft
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        VStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { column in
                        RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                            .fill(filled[row * 3 + column] ? KWStyle.fg : empty)
                            .frame(width: isAlbum ? 7 : 8, height: isAlbum ? 7 : 8)
                    }
                }
            }
            Text(page, format: .number)
                .font(.system(size: 13, weight: isCurrent ? .semibold : .regular)).monospacedDigit()
                .foregroundStyle(isCurrent ? KWStyle.fg : KWStyle.mute)
                .padding(.top, 2)
        }
        .frame(width: width, height: 52)
        .background(isCurrent ? ground : .clear, in: shape)
        .overlay { if isCurrent && isAlbum { shape.strokeBorder(KWStyle.fg, lineWidth: 2) } }
        .contentShape(Rectangle())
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
    var numberSize: CGFloat = 17

    var body: some View {
        RoundedRectangle(cornerRadius: 5, style: .continuous)
            .fill(KWStyle.soft)
            .overlay {
                if let number {
                    Text(number)
                        .font(.system(size: numberSize)).monospacedDigit()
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
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken.filter { !$0.isEmpty }.joined(separator: ", "))
            .accessibilityAddTraits(.isButton)
    }
}

/// Münze auf dem Tablett.
struct CoinCell: View {
    let coin: CollectedCoin

    /// „3 × 5 €“ bei mehreren gleichen Münzen, wie unter den Karten im Ordner; ohne Preis nur die Stückzahl davor.
    static func amount(_ coin: CollectedCoin) -> String {
        let price = Valuation.priceText(coin.priceBasis, currency: coin.currencyCode)
        guard coin.pieces > 1 else { return price }
        return coin.priceBasis.isProven ? "\(coin.pieces)\u{00A0}×\u{00A0}" + price : TN("count.pieces", coin.pieces) + ", " + price
    }

    var body: some View {
        let basis = coin.priceBasis
        VStack(spacing: 0) {
            CoinPicture(data: coin.photo, size: 96).padding(.bottom, 8)
            Text(coin.name).font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline)).lineLimit(2)
            Text(Self.amount(coin))
                .font(KWStyle.body(15, relativeTo: .subheadline)).monospacedDigit()
                .foregroundStyle(basis.isProven ? KWStyle.fg : KWStyle.mute)
            if case .own = basis {
                Text(T("basis.own")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
