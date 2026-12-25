import SwiftUI
import SwiftData
import PhotoCore

/// Ein Stück mit seinem Betrag: Preis mal Anzahl. Dieselbe Zahl bestimmt Bildgröße, Reihenfolge und die Beschriftung darunter.
struct ValuePiece: Identifiable {
    let id: UUID
    let name: String
    let photo: Data?
    let isCoin: Bool
    let count: Int
    let unit: Double
    /// Vom Nutzer eingetragener Preis statt eines Marktpreises.
    let isOwnPrice: Bool

    var value: Double { unit * Double(max(count, 1)) }

    /// Alle Stücke mit Preis in der Währung der Summe, das wertvollste zuerst.
    static func all(cards: [CollectedCard], coins: [CollectedCoin], currency: String) -> [ValuePiece] {
        var found: [ValuePiece] = []
        for card in cards where card.currencyCode == currency {
            guard let unit = card.priceBasis.unit else { continue }
            found.append(ValuePiece(id: card.id, name: card.name, photo: card.photo, isCoin: false, count: card.pieces, unit: unit,
                                    isOwnPrice: isOwn(card.priceBasis)))
        }
        for coin in coins where coin.currencyCode == currency {
            guard let unit = coin.priceBasis.unit else { continue }
            found.append(ValuePiece(id: coin.id, name: coin.name, photo: coin.photo, isCoin: true, count: coin.pieces, unit: unit,
                                    isOwnPrice: isOwn(coin.priceBasis)))
        }
        return found.sorted { $0.value > $1.value }
    }

    private static func isOwn(_ basis: Valuation.PriceBasis) -> Bool {
        if case .own = basis { return true }
        return false
    }
}

/// Rechnet Bildbreiten aus: Die Fläche entspricht dem Betrag. Eine Münze hat bei gleichem Betrag dieselbe Fläche wie eine Karte.
enum ValueSize {
    static let gap: CGFloat = 26
    /// Schmalste Spalte, damit Name und Betrag Platz haben.
    static let column: CGFloat = 84
    /// Kleinstes Bild; darunter wäre nichts mehr zu erkennen.
    static let smallest: CGFloat = 28
    /// Durchmesser einer Münze im Verhältnis zur Breite einer Karte gleicher Fläche.
    static let coinFactor = CGFloat((4 * 88.0 / 63 / Double.pi).squareRoot())

    /// Breite einer Karte bzw. Durchmesser einer Münze, wenn eine Karte mit dem Betrag `highest` `largest` breit ist.
    static func width(_ value: Double, isCoin: Bool, highest: Double, largest: CGFloat) -> CGFloat {
        guard highest > 0, value > 0 else { return smallest }
        let card = largest * CGFloat((value / highest).squareRoot())
        return max(isCoin ? card * coinFactor : card, smallest)
    }

    /// Größte Breite des wertvollsten Stücks, bei der jede Reihe in `available` passt.
    static func largest(rows: [[(value: Double, isCoin: Bool)]], available: CGFloat, wanted: CGFloat) -> CGFloat {
        let highest = rows.joined().map(\.value).max() ?? 0
        var size = wanted
        while size > 60 {
            let fits = rows.allSatisfy { row in
                let widths = row.map { max(width($0.value, isCoin: $0.isCoin, highest: highest, largest: size), column) }
                return widths.reduce(0, +) + gap * CGFloat(max(row.count - 1, 0)) <= available
            }
            if fits { return size }
            size -= 2
        }
        return size
    }
}

/// Start: die eigenen Stücke als Bilder, das wertvollste zuerst. Darunter Name und Betrag; Mehrfache tragen ihre Anzahl.
struct ValueWall<Destination: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Absteigend nach Betrag.
    let pieces: [ValuePiece]
    let currency: String
    @ViewBuilder let destination: (UUID) -> Destination
    @State private var width: CGFloat = 353

    /// Einzeln stehen höchstens fünf Stücke; sind es mehr, vier und eine Gruppe für den Rest.
    static func shown(_ count: Int) -> Int { count > 5 ? 4 : count }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize { column } else { wall }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.size.width, initial: true) { _, new in width = new }
            }
        }
    }

    private var single: [ValuePiece] { Array(pieces.prefix(Self.shown(pieces.count))) }
    private var rest: [ValuePiece] { Array(pieces.dropFirst(single.count)) }

    // MARK: Normale Schrift

    private var wall: some View {
        let top = Array(single.prefix(2)), bottom = Array(single.dropFirst(2))
        let rows = [top, bottom].map { row in row.map { (value: $0.value, isCoin: $0.isCoin) } }
        // Die Gruppe der übrigen Stücke braucht in der zweiten Reihe eine Spalte.
        let room = rest.isEmpty ? width : width - ValueSize.column - ValueSize.gap
        let largest = min(ValueSize.largest(rows: [rows[0]], available: width, wanted: 176),
                          ValueSize.largest(rows: rows, available: max(room, 200), wanted: 176))
        return VStack(alignment: .leading, spacing: 28) {
            line(top, largest: largest, hasRest: false)
            if !bottom.isEmpty || !rest.isEmpty { line(bottom, largest: largest, hasRest: !rest.isEmpty) }
        }
    }

    private func line(_ row: [ValuePiece], largest: CGFloat, hasRest: Bool) -> some View {
        let sizes = row.map { size($0, largest) }
        // Alle Bilder einer Reihe stehen auf einer Linie, die Texte beginnen auf gleicher Höhe.
        let height = zip(row, sizes).map { $0.isCoin ? $1 : $1 / cardAspect }.max() ?? 0
        return HStack(alignment: .top, spacing: ValueSize.gap) {
            ForEach(Array(row.enumerated()), id: \.element.id) { index, piece in
                NavigationLink { destination(piece.id) } label: {
                    VStack(alignment: .leading, spacing: 9) {
                        picture(piece, sizes[index]).frame(height: height, alignment: .bottomLeading)
                        caption(piece)
                    }
                    .frame(width: max(sizes[index], ValueSize.column), alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken(piece))
                .accessibilityAddTraits(.isButton)
            }
            if hasRest { restLink(height: max(height, 60)) }
        }
    }

    private func caption(_ piece: ValuePiece) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(piece.name)
                .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                .minimumScaleFactor(0.8)
            Text(valueText(shownAmount(piece.value), currency: currency)).font(KWStyle.price(17, relativeTo: .headline))
                .minimumScaleFactor(0.7)
            if let note = note(piece) {
                Text(note).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute).monospacedDigit()
                    .minimumScaleFactor(0.7)
            }
        }
        .lineLimit(1)
    }

    /// „2 × 21 €“ bei Mehrfachen, „Deine Angabe“ bei einem selbst eingetragenen Preis.
    private func note(_ piece: ValuePiece) -> String? {
        let own = piece.isOwnPrice ? T("basis.own") : ""
        let times = piece.count > 1 ? "\(piece.count)\u{00A0}×\u{00A0}" + valueText(piece.unit, currency: currency) : ""
        let text = [times, own].filter { !$0.isEmpty }.joined(separator: ", ")
        return text.isEmpty ? nil : text
    }

    private func spoken(_ piece: ValuePiece) -> String {
        [piece.name, valueText(shownAmount(piece.value), currency: currency), note(piece) ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    private func restLink(height: CGFloat) -> some View {
        NavigationLink { PieceListPage(kind: .afterFirst(single.count)) } label: {
            VStack(alignment: .leading, spacing: 9) {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(rest.prefix(3)) { piece in
                        if piece.isCoin { CoinPicture(data: piece.photo, size: 24) } else { CardThumb(data: piece.photo, name: piece.name, width: 24) }
                    }
                }
                .frame(height: height, alignment: .bottomLeading)
                VStack(alignment: .leading, spacing: 0) {
                    Text(restTitle).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                        .minimumScaleFactor(0.7)
                    Text(restAmount).font(KWStyle.price(17, relativeTo: .headline)).minimumScaleFactor(0.7)
                }
                .lineLimit(1)
            }
            .frame(width: ValueSize.column, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(restTitle + ", " + restAmount)
        .accessibilityAddTraits(.isButton)
    }

    private var restTitle: String {
        let count = rest.reduce(0) { $0 + $1.count }
        return TN("start.more", count)
    }

    private var restAmount: String { valueText(shownAmount(rest.reduce(0) { $0 + $1.value }), currency: currency) }

    private func size(_ piece: ValuePiece, _ largest: CGFloat) -> CGFloat {
        ValueSize.width(piece.value, isCoin: piece.isCoin, highest: pieces.first?.value ?? 0, largest: largest)
    }

    @ViewBuilder
    private func picture(_ piece: ValuePiece, _ width: CGFloat) -> some View {
        if piece.isCoin {
            CoinPicture(data: piece.photo, size: width)
                .shadow(color: KWStyle.shade.opacity(0.32), radius: 5, y: 5)
        } else {
            CardThumb(data: piece.photo, name: piece.name, width: width)
                .overlay(alignment: .topTrailing) {
                    if piece.count > 1, width >= 64 { TimesMark(count: piece.count).padding(6) }
                }
                .shadow(color: KWStyle.shade.opacity(0.28), radius: 9, y: 8)
        }
    }

    // MARK: Große Schrift

    /// Untereinander: Bild, Name, Betrag. Die Größen bleiben im selben Verhältnis.
    private var column: some View {
        VStack(alignment: .leading, spacing: 26) {
            ForEach(single) { piece in
                NavigationLink { destination(piece.id) } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        picture(piece, size(piece, 192)).padding(.bottom, 14)
                        Text(piece.name).font(KWStyle.body(17)).multilineTextAlignment(.leading)
                        BigNumber(text: valueText(shownAmount(piece.value), currency: currency))
                        if let note = note(piece) {
                            Text(note).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute).multilineTextAlignment(.leading)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken(piece))
                .accessibilityAddTraits(.isButton)
            }
            if !rest.isEmpty {
                NavigationLink { PieceListPage(kind: .afterFirst(single.count)) } label: {
                    KWListLabel(title: restTitle, value: restAmount)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Anzahl auf dem Kartenbild. Liegt auf einem Foto und bleibt darum auch im dunklen Modus weiß.
struct TimesMark: View {
    let count: Int

    var body: some View {
        Text(verbatim: "\(count)×")
            .font(.system(size: 13, weight: .semibold)).monospacedDigit()
            .foregroundStyle(Color(uiColor: KWStyle.uiColor(0x111317)))
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(.white, in: Capsule())
            .accessibilityHidden(true)
    }
}

/// Liste hinter dem Start: Stücke ohne Preis oder die, die dort nicht einzeln stehen.
struct PieceListPage: View {
    enum Kind: Equatable {
        case unpriced
        /// Alle nach den ersten Stücken, nach Betrag geordnet.
        case afterFirst(Int)
    }

    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    let kind: Kind

    private struct Entry: Identifiable {
        let id: UUID
        var card: CollectedCard?
        var coin: CollectedCoin?
    }

    private var entries: [Entry] {
        switch kind {
        case .unpriced:
            return cards.filter { !$0.priceBasis.isProven }.map { Entry(id: $0.id, card: $0) }
                + coins.filter { !$0.priceBasis.isProven }.map { Entry(id: $0.id, coin: $0) }
        case .afterFirst(let first):
            let currency = Valuation.mainCurrency(Valuation.pieces(cards, coins))
            return ValuePiece.all(cards: cards, coins: coins, currency: currency).dropFirst(first).compactMap { piece -> Entry? in
                if let card = cards.first(where: { $0.id == piece.id }) { return Entry(id: piece.id, card: card) }
                return coins.first { $0.id == piece.id }.map { Entry(id: piece.id, coin: $0) }
            }
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(entries) { entry in
                    if let card = entry.card {
                        NavigationLink { CardDetailView(card: card) } label: { PieceRow(card: card) }.buttonStyle(.plain)
                    } else if let coin = entry.coin {
                        NavigationLink { CoinDetailView(coin: coin) } label: { PieceRow(coin: coin) }.buttonStyle(.plain)
                    }
                    KWHairline()
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.bottom, 24)
        }
        .kwScreen()
        .navigationTitle(kind == .unpriced ? T("start.withoutPrice") : T("start.moreTitle"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Platz eines neuen Stücks unter den eigenen, nach demselben Betrag wie auf dem Start.
struct ValueRank {
    /// Ab 1 gezählt.
    let rank: Int
    /// Ausschnitt um das neue Stück, das wertvollste zuerst.
    let shown: [ValuePiece]
    let newID: UUID

    /// `nil` beim ersten Stück mit Preis: Dann gibt es nichts zu vergleichen.
    static func of(_ new: ValuePiece, among others: [ValuePiece]) -> ValueRank? {
        guard new.value > 0, !others.isEmpty else { return nil }
        let place = others.filter { $0.value > new.value }.count
        var all = others.sorted { $0.value > $1.value }
        all.insert(new, at: place)
        guard all.count > 5 else { return ValueRank(rank: place + 1, shown: all, newID: new.id) }
        // Bis zwei davor und bis zwei danach; am Rand rückt der Ausschnitt nach.
        let start = min(max(place - 2, 0), all.count - 5)
        return ValueRank(rank: place + 1, shown: Array(all[start..<start + 5]), newID: new.id)
    }
}

/// „Platz 2 nach Wert“, rechts die Nachbarn als kleine Bilder; das neue Stück ist voll zu sehen, die anderen blass.
struct RankRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let rank: ValueRank

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("result.rank", rank.rank)).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                Text(T("result.rank.sub")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(rank.shown) { piece in
                    picture(piece).opacity(piece.id == rank.newID ? 1 : 0.3)
                }
            }
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func picture(_ piece: ValuePiece) -> some View {
        let highest = rank.shown.first?.value ?? 0
        let width = max(37 * CGFloat((piece.value / max(highest, 0.01)).squareRoot()), 9)
        if piece.isCoin {
            CoinPicture(data: piece.photo, size: width * ValueSize.coinFactor)
        } else {
            CardThumb(data: piece.photo, name: piece.name, width: width)
        }
    }
}
