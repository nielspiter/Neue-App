import SwiftUI
import SwiftData
import PhotoCore

/// Der schöne Moment: Die neue Karte fliegt in ihre Tasche, ringsum die eigenen Nachbarn und die Lücken.
struct FiledMoment: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let card: CollectedCard
    let cards: [CollectedCard]
    @State private var step = 0

    var body: some View {
        let entries = cards.map { BinderEntry(id: $0.id, game: $0.game, set: $0.setName, number: $0.number) }
        let sheet = BinderPages.sheets(entries).first { $0.pockets.contains(.card(card.id)) }
        KWFirstScreen(sizes: typeSize.isAccessibilitySize ? [74] : [98, 90, 82, 74, 64]) { pocket in
            moment(sheet, pocket: pocket)
        }
        .task {
            guard step == 0 else { return }
            if reduceMotion {
                step = 2
                return
            }
            withAnimation(.easeOut(duration: 0.45)) { step = 1 }
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            withAnimation(.easeInOut(duration: 0.3)) { step = 2 }
        }
    }

    private func moment(_ sheet: BinderSheet?, pocket: CGFloat) -> some View {
        VStack(spacing: 0) {
            Text(T("result.added")).font(KWStyle.head(30)).tracking(-0.6).accessibilityAddTraits(.isHeader)
            if let sheet, !sheet.set.isEmpty {
                Text(line(sheet)).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute).padding(.top, 4)
            }
            if let sheet {
                PocketGrid(width: pocket, gap: 13) { slot in pocketView(sheet.pockets[slot], width: pocket) }
                    .padding(.vertical, 36)
                    .accessibilityHidden(true)
            }
            Text(card.name).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            Text(PriceWords.short(card.priceBasis, currency: card.currencyCode)).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    private func line(_ sheet: BinderSheet) -> String {
        guard let total = sheet.total else { return sheet.set }
        return sheet.set + ", " + T("binder.progress", sheet.owned, total)
    }

    @ViewBuilder
    private func pocketView(_ content: BinderPocket, width: CGFloat) -> some View {
        switch content {
        case .card(let id):
            if let found = cards.first(where: { $0.id == id }) {
                if id == card.id {
                    CardThumb(data: found.photo, name: found.name, width: width)
                        .overlay {
                            RoundedRectangle(cornerRadius: width * 0.05 + 5, style: .continuous)
                                .strokeBorder(KWStyle.ac, lineWidth: 2)
                                .padding(-5)
                                .opacity(step == 0 ? 0 : 1)
                        }
                        .kwShade(step == 2 ? 0.4 : 0.8)
                        .scaleEffect([1.4, 1.06, 1][min(step, 2)])
                        .opacity(step == 0 ? 0 : 1)
                        .zIndex(1)
                } else {
                    CardThumb(data: found.photo, name: found.name, width: width).opacity(0.42)
                }
            } else {
                PocketFrame()
            }
        case .missing(let number): PocketFrame(number: number)
        case .free: PocketFrame()
        }
    }
}

/// Preis in wenigen Zeichen: Spanne der Quelle, eigener Preis oder „Preis unbekannt“.
enum PriceWords {
    static func short(_ basis: Valuation.PriceBasis, currency: String) -> String {
        if case .market(_, let quote) = basis, let range = quote.range { return rangeText(range, currency: currency) }
        if let unit = basis.unit { return valueText(unit, currency: currency) }
        return T(basis == .open ? "price.open.title" : "price.unknown.title")
    }
}

/// Fächer aus den eigenen Stücken für die Bezahlseite; ohne eigene Stücke eine verdeckte Karte.
struct PieceFan: View {
    let photos: [Data]
    var coin: Data?
    /// Breite einer Karte; alle anderen Maße folgen ihr.
    var width: CGFloat = 94

    /// Höchstens vier Karten.
    static func pictures(_ own: [Data]) -> [Data] { Array(own.prefix(4)) }

    /// Drehung je Karte, um die Mitte verteilt: vier Karten stehen bei ±6,5° und ±19,5°.
    static func angle(_ index: Int, of count: Int) -> Double {
        (Double(index) - Double(count - 1) / 2) * 13
    }

    var body: some View {
        let shown = Self.pictures(photos)
        let turn = UnitPoint(x: 0.5, y: 2.2)
        let scale = width / 94
        ZStack(alignment: .top) {
            if shown.isEmpty {
                if coin == nil {
                    CardBack(width: width).kwShade(0.6).rotationEffect(.degrees(4))
                }
            } else {
                ForEach(Array(shown.enumerated()), id: \.offset) { index, data in
                    CardThumb(data: data, name: "", width: width)
                        .kwShade(0.4)
                        .rotationEffect(.degrees(Self.angle(index, of: shown.count)), anchor: turn)
                }
            }
            if let coin {
                CoinPicture(data: coin, size: (shown.isEmpty ? 100 : 60) * scale)
                    .shadow(color: KWStyle.shade.opacity(0.45), radius: 8 * scale, y: 6 * scale)
                    .padding(.top, (shown.isEmpty ? 20 : 92) * scale)
            }
        }
        .padding(.top, 8)
        .frame(maxWidth: .infinity)
        .frame(height: 160 * scale + 8, alignment: .top)
        .accessibilityHidden(true)
    }
}

/// Alle eigenen Karten als leicht gebogene Reihe (Profil).
struct PieceArc: View {
    let photos: [Data]

    var body: some View {
        let shown = Array(photos.prefix(9))
        let count = shown.count
        let middle = Double(count - 1) / 2
        GeometryReader { proxy in
            let step = count > 1 ? min((proxy.size.width - 70) / CGFloat(count - 1), 62) : 0
            let start = (proxy.size.width - 70 - step * CGFloat(max(count - 1, 0))) / 2
            ForEach(Array(shown.enumerated()), id: \.offset) { index, data in
                let away = Double(index) - middle
                CardThumb(data: data, name: "", width: 70)
                    .shadow(color: KWStyle.shade.opacity(0.3), radius: 5, y: 4)
                    .rotationEffect(.degrees(away * 2.2))
                    .offset(x: start + CGFloat(index) * step, y: away * away * 1.1)
            }
        }
        .frame(height: 118)
        .accessibilityHidden(true)
    }
}

/// Rechnet aus, wie groß jedes Bild unter „Wo der Wert steckt“ steht: die Fläche entspricht dem Wert.
struct ValueShares: Equatable {
    struct Tile: Equatable {
        var index: Int
        var width: CGFloat
    }

    /// Die drei wertvollsten Stücke, einzeln mit Betrag.
    var lead: [Tile]
    /// Bis zu vier weitere, gemeinsam mit einer Summe.
    var rest: [Tile]

    static let largest: CGFloat = 91
    static let smallest: CGFloat = 20
    static let leadGap: CGFloat = 8
    static let restGap: CGFloat = 6
    static let groupGap: CGFloat = 12

    /// `values` absteigend sortiert.
    static func make(values: [Double], available: CGFloat) -> ValueShares {
        guard let highest = values.first, highest > 0 else { return ValueShares(lead: [], rest: []) }
        let shown = Array(values.prefix(7).filter { $0 > 0 })
        let leadCount = min(shown.count, 3), restCount = shown.count - leadCount
        var gaps = leadGap * CGFloat(leadCount - 1)
        if restCount > 0 { gaps += groupGap + restGap * CGFloat(restCount - 1) }
        let wanted = shown.map { max(largest * CGFloat(($0 / highest).squareRoot()), smallest) }
        let factor = min((available - gaps) / wanted.reduce(0, +), 1)
        let tiles = wanted.enumerated().map { Tile(index: $0.offset, width: max(($0.element * factor * 10).rounded(.down) / 10, 1)) }
        return ValueShares(lead: Array(tiles.prefix(leadCount)), rest: Array(tiles.dropFirst(leadCount)))
    }
}

/// „Wo der Wert steckt“: eigene Bilder auf einer Grundlinie. Je größer das Bild, desto mehr wert.
struct ValueGallery: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    struct Piece: Identifiable {
        let id: UUID
        let name: String
        let photo: Data?
        let isCoin: Bool
        let value: Double
    }

    /// Absteigend nach Wert.
    let pieces: [Piece]
    let currency: String
    @State private var width: CGFloat = 353

    /// Alle Stücke mit Preis in der Währung der Summe.
    static func pieces(cards: [CollectedCard], coins: [CollectedCoin], currency: String) -> [Piece] {
        var found: [Piece] = []
        for card in cards where card.currencyCode == currency {
            guard let unit = card.priceBasis.unit else { continue }
            found.append(Piece(id: card.id, name: card.name, photo: card.photo, isCoin: false, value: unit * Double(card.pieces)))
        }
        for coin in coins where coin.currencyCode == currency {
            guard let unit = coin.priceBasis.unit else { continue }
            found.append(Piece(id: coin.id, name: coin.name, photo: coin.photo, isCoin: true, value: unit * Double(coin.pieces)))
        }
        return found.sorted { $0.value > $1.value }
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize { rows } else { shelf }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { width = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, new in width = new }
            }
        }
    }

    private var shelf: some View {
        let shares = ValueShares.make(values: pieces.map(\.value), available: width)
        // Die Summe rechts enthält alle Stücke, die nicht einzeln stehen.
        let restSum = pieces.dropFirst(3).reduce(0) { $0 + $1.value }
        return HStack(alignment: .bottom, spacing: 0) {
            HStack(alignment: .bottom, spacing: ValueShares.leadGap) {
                ForEach(shares.lead, id: \.index) { tile in
                    let piece = pieces[tile.index]
                    VStack(spacing: 8) {
                        picture(piece, tile.width)
                        amount(piece.value).frame(width: max(tile.width, 40))
                    }
                    .frame(width: tile.width)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(piece.name + ", " + valueText(piece.value, currency: currency))
                }
            }
            if !shares.rest.isEmpty {
                VStack(spacing: 8) {
                    HStack(alignment: .bottom, spacing: ValueShares.restGap) {
                        ForEach(shares.rest, id: \.index) { tile in picture(pieces[tile.index], tile.width) }
                    }
                    amount(restSum)
                }
                .padding(.leading, ValueShares.groupGap)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(pieces.dropFirst(3).prefix(4).map(\.name).joined(separator: ", ") + ", " + valueText(restSum, currency: currency))
            }
        }
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(pieces.prefix(7)) { piece in
                HStack(spacing: 16) {
                    picture(piece, 52)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(piece.name).font(KWStyle.body(17))
                        Text(valueText(piece.value, currency: currency)).font(KWStyle.price(17, relativeTo: .body))
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder
    private func picture(_ piece: Piece, _ width: CGFloat) -> some View {
        if piece.isCoin {
            CoinPicture(data: piece.photo, size: width)
        } else {
            CardThumb(data: piece.photo, name: piece.name, width: width)
        }
    }

    private func amount(_ value: Double) -> some View {
        Text(valueText(value, currency: currency))
            .font(KWStyle.price(15))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}

/// Erste Seite der App: Sie zeigt die Messung an einer erfundenen Karte. Zwei Linien fahren an den Rand des Bildes, darunter das Ergebnis.
struct WelcomePage: View {
    /// Gemerkt, sobald jemand weitergeht; „Alle Daten löschen“ vergisst es.
    static let seenKey = "kartenwert.welcomed"

    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        KWPage(top: 16) {
            KWFirstScreen(sizes: isLarge ? [130] : [260, 244, 228, 212, 196, 180, 164, 148, 132]) { width in
                VStack(spacing: 0) {
                    WelcomeMeasure(width: width)
                    Text(T("q.welcome.title"))
                        .font(KWStyle.head(30)).tracking(-0.6)
                        .lineLimit(isLarge ? nil : 2)
                        .minimumScaleFactor(0.8)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 26)
                    Text(isLarge ? T("q.welcome.sub") : keepTogether(T("q.welcome.sub")))
                        .font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
                        .padding(.top, 10)
                    Text(T("example.tag"))
                        .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                        .padding(.top, 14)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            }
        } dock: {
            Button(coreText("common.continue")) {
                Haptics.tap()
                onNext()
            }
            .buttonStyle(.kwFilled)
        }
    }
}

private struct WelcomeMeasure: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let width: CGFloat
    @State private var isMeasured = false

    var body: some View {
        let guides = ScreenshotSupport.demoGuides
        let left = CGFloat(guides.left) * width, right = CGFloat(guides.right) * width
        VStack(spacing: 0) {
            CardThumb(data: ScreenshotSupport.photo("sample-1"), name: "", width: width)
                .overlay(alignment: .leading) { margin(left) }
                .overlay(alignment: .trailing) { margin(right) }
                .clipShape(RoundedRectangle(cornerRadius: width * 0.05, style: .continuous))
                .background { RoundedRectangle(cornerRadius: width * 0.05, style: .continuous).fill(KWStyle.bg).kwShade() }
                .overlay(alignment: .leading) { line.offset(x: (isMeasured ? left : -28) - 1) }
                .overlay(alignment: .trailing) { line.offset(x: (isMeasured ? -right : 28) + 1) }
                .padding(.vertical, 16)
            Text(CenteringGuides.text(guides.horizontal))
                .font(KWStyle.number(40)).tracking(-1.2)
                .padding(.top, 10)
            Text(T("center.leftRight")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
        }
        .accessibilityElement(children: .combine)
        .onAppear {
            guard !reduceMotion else {
                isMeasured = true
                return
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.35)) { isMeasured = true }
        }
    }

    private func margin(_ size: CGFloat) -> some View {
        Rectangle().fill(KWStyle.margin).frame(width: size).opacity(isMeasured ? 1 : 0)
    }

    /// Ragt oben und unten über die Karte, wie beim Messen.
    private var line: some View {
        Rectangle().fill(KWStyle.ac)
            .frame(width: 2, height: width / cardAspect + 32)
            .shadow(color: .white.opacity(0.6), radius: 0.5)
            .accessibilityHidden(true)
    }
}
