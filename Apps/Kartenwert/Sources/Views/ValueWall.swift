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
    /// Kleinster Abstand zweier Stücke; was in der Reihe übrig bleibt, verteilt sich gleichmäßig auf die Lücken.
    static let gap: CGFloat = 20
    /// Abstand der zwei wertvollsten Stücke in der ersten Reihe.
    static let topGap: CGFloat = 26
    /// Größtes Bild; ein Stück allein bleibt bei `alone`.
    static let highest: CGFloat = 176
    static let alone: CGFloat = 184
    /// Größen zum Probieren auf dem Start, die größte zuerst: So passen beide Reihen mit Name und Betrag über die Leiste.
    static let sizes: [CGFloat] = [176, 170, 164, 158, 152, 146, 140, 132, 124]
    /// Schmalste Spalte, damit Name und Betrag Platz haben.
    static let column: CGFloat = 88
    /// Kleinstes Bild; darunter wäre das Motiv nicht mehr zu erkennen.
    static let smallest: CGFloat = 44
    /// Durchmesser einer Münze im Verhältnis zur Breite einer Karte gleicher Fläche.
    static let coinFactor = CGFloat((4 * 88.0 / 63 / Double.pi).squareRoot())

    /// Breite einer Karte bzw. Durchmesser einer Münze, wenn eine Karte mit dem Betrag `highest` `largest` breit ist.
    static func width(_ value: Double, isCoin: Bool, highest: Double, largest: CGFloat) -> CGFloat {
        guard highest > 0, value > 0 else { return smallest }
        let card = max(largest * CGFloat((value / highest).squareRoot()), smallest)
        return isCoin ? card * coinFactor : card
    }

    /// Größte Breite des wertvollsten Stücks, bei der jede Reihe in `available` passt. `highest`: sein Betrag, wenn es nicht in `rows` steht.
    static func largest(rows: [[(value: Double, isCoin: Bool)]], available: CGFloat, wanted: CGFloat, gap: CGFloat = ValueSize.gap,
                        highest known: Double? = nil) -> CGFloat {
        let highest = known ?? rows.joined().map(\.value).max() ?? 0
        var size = wanted
        while size > 60 {
            let fits = rows.allSatisfy { row in
                let widths = row.map { max(width($0.value, isCoin: $0.isCoin, highest: highest, largest: size), column) }
                return widths.reduce(0, +) + gap * CGFloat(max(row.count - 1, 0)) <= available
            }
            if fits { return size }
            size -= 0.5
        }
        return size
    }

    /// Lücke einer Reihe, die bis zum rechten Rand reicht.
    static func spread(_ widths: [CGFloat], available: CGFloat, least: CGFloat = ValueSize.gap) -> CGFloat {
        guard widths.count > 1 else { return least }
        return max((available - widths.reduce(0, +)) / CGFloat(widths.count - 1), least)
    }

    /// Wie viele Karten hinter der vordersten hervorschauen, damit Mehrfache als Stapel zu erkennen sind.
    static func behind(_ count: Int, isCoin: Bool, width: CGFloat) -> Int {
        isCoin || width < 64 ? 0 : min(max(count - 1, 0), 2)
    }

    /// Versatz je Karte im Stapel, nach rechts und nach oben.
    static let step: CGFloat = 5
}

/// Start: die eigenen Stücke als Bilder, das wertvollste zuerst. Darunter Name und Betrag; Mehrfache tragen ihre Anzahl.
struct ValueWall<Destination: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Absteigend nach Betrag.
    let pieces: [ValuePiece]
    let currency: String
    /// Größtes Bild, wenn der Platz reicht.
    var wanted: CGFloat = ValueSize.highest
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
        let wanted = pieces.count == 1 ? self.wanted * ValueSize.alone / ValueSize.highest : self.wanted
        let highest = pieces.first?.value ?? 0
        let first = ValueSize.largest(rows: [rows[0]], available: width, wanted: wanted, gap: ValueSize.topGap)
        // Dasselbe Maß für die zweite Reihe: Passt sie nicht, werden beide Reihen kleiner.
        let largest = ValueSize.largest(rows: [rows[1]], available: max(room, 200), wanted: first, highest: highest)
        return VStack(alignment: .leading, spacing: 17) {
            line(top, largest: largest, hasRest: false)
            if !bottom.isEmpty || !rest.isEmpty { line(bottom, largest: largest, hasRest: !rest.isEmpty) }
        }
    }

    /// Bildhöhe samt den Karten, die dahinter hervorschauen.
    private func height(_ piece: ValuePiece, _ size: CGFloat) -> CGFloat {
        guard !piece.isCoin else { return size }
        return size / cardAspect + ValueSize.step * CGFloat(ValueSize.behind(piece.count, isCoin: false, width: size))
    }

    private func line(_ row: [ValuePiece], largest: CGFloat, hasRest: Bool) -> some View {
        let sizes = row.map { size($0, largest) }
        // Alle Bilder einer Reihe stehen auf einer Linie, die Texte beginnen auf gleicher Höhe.
        let height = zip(row, sizes).map { self.height($0, $1) }.max() ?? 0
        let columns = sizes.map { max($0, ValueSize.column) } + (hasRest ? [ValueSize.column] : [])
        // Zwei Stücke oben und drei oder mehr unten reichen bis zum rechten Rand.
        let isFull = columns.count > 2 || (columns.count == 2 && row.first?.id == pieces.first?.id)
        let gap = isFull ? ValueSize.spread(columns, available: width) : ValueSize.topGap
        return HStack(alignment: .top, spacing: gap) {
            ForEach(Array(row.enumerated()), id: \.element.id) { index, piece in
                NavigationLink { destination(piece.id) } label: {
                    VStack(alignment: .leading, spacing: 9) {
                        picture(piece, sizes[index]).frame(height: height, alignment: .bottomLeading)
                        caption(piece, isStack: ValueSize.behind(piece.count, isCoin: piece.isCoin, width: sizes[index]) > 0)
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

    /// Name und Betrag. Trägt das Bild keine Anzahl (Münze, sehr kleine Karte), steht sie vor dem Namen.
    private func caption(_ piece: ValuePiece, isStack: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Self.title(piece, isStack: isStack))
                .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                .minimumScaleFactor(0.8)
            Text(valueText(shownAmount(piece.value), currency: currency)).font(KWStyle.price(17, relativeTo: .headline))
                .minimumScaleFactor(0.7)
        }
        .lineLimit(1)
    }

    static func title(_ piece: ValuePiece, isStack: Bool) -> String {
        piece.count > 1 && !isStack ? "\(piece.count)\u{00A0}×\u{00A0}" + piece.name : piece.name
    }

    /// „2 × 21 €“ bei Mehrfachen; „Dein Preis“ bei einem selbst eingetragenen Preis. Nur für VoiceOver und in sehr großer Schrift.
    private func note(_ piece: ValuePiece) -> String? {
        let own = piece.isOwnPrice ? T("basis.own") : ""
        let unit = valueText(piece.unit, currency: currency)
        let times = piece.count < 2 ? "" : "\(piece.count)\u{00A0}×\u{00A0}" + unit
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
            CardStack(photo: piece.photo, name: piece.name, count: piece.count, width: width)
        }
    }

    // MARK: Große Schrift

    /// Breite des Bildes und Platz für den Text daneben.
    private static var pictureColumn: CGFloat { 140 }
    private var textColumn: CGFloat { max(width - Self.pictureColumn - 18, 80) }

    /// Je Stück eine Zeile: links das Bild, alle im selben Verhältnis, rechts Name und Betrag. Ist ein Wort des Namens zu breit,
    /// steht der Text unter dem Bild.
    private var column: some View {
        VStack(alignment: .leading, spacing: 28) {
            ForEach(single) { piece in
                NavigationLink { destination(piece.id) } label: { largeRow(piece) }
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

    private func largeRow(_ piece: ValuePiece) -> some View {
        let nameSize = KWStyle.scaled(17, .body)
        let isNarrow = KWStyle.fitted(piece.name, size: nameSize, width: textColumn) < nameSize
        let layout = isNarrow ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(alignment: .center, spacing: 18))
        let picked = size(piece, Self.pictureColumn)
        let behind = ValueSize.behind(piece.count, isCoin: piece.isCoin, width: picked)
        return layout {
            picture(piece, picked)
                .padding(.top, ValueSize.step * CGFloat(behind))
                .frame(width: Self.pictureColumn, alignment: .leading)
            VStack(alignment: .leading, spacing: 0) {
                Text(piece.name)
                    .font(.system(size: isNarrow ? KWStyle.fitted(piece.name, size: nameSize, width: width) : nameSize))
                    .foregroundStyle(KWStyle.mute)
                    .multilineTextAlignment(.leading)
                BigNumber(text: valueText(shownAmount(piece.value), currency: currency), size: 46)
                if let note = note(piece) {
                    Text(note)
                        .font(KWStyle.body(13, relativeTo: .footnote, fitting: note, width: isNarrow ? width : textColumn))
                        .foregroundStyle(KWStyle.mute).multilineTextAlignment(.leading)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Eine Karte in Wertgröße (Start und Wertseite); Mehrfache liegen als Stapel und tragen ihre Anzahl. Die Karten dahinter ragen nach oben
/// und rechts über den Rahmen hinaus.
struct CardStack: View {
    let photo: Data?
    let name: String
    let count: Int
    let width: CGFloat

    var body: some View {
        let behind = ValueSize.behind(count, isCoin: false, width: width)
        CardThumb(data: photo, name: name, width: width)
            .shadow(color: KWStyle.shade.opacity(0.28), radius: 9, y: 8)
            .background {
                // Zusammen sind sie so viel wert, wie das Bild groß ist.
                ForEach(Array(stride(from: behind, to: 0, by: -1)), id: \.self) { place in
                    CardThumb(data: photo, name: "", width: width)
                        .brightness(-0.08 * Double(place))
                        .shadow(color: KWStyle.shade.opacity(0.5), radius: 0.8)
                        .offset(x: ValueSize.step * CGFloat(place), y: -ValueSize.step * CGFloat(place))
                }
            }
            .overlay(alignment: .topTrailing) {
                if behind > 0 { TimesMark(count: count).offset(x: 7, y: -7) }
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
            .shadow(color: .black.opacity(0.28), radius: 2.5, y: 1)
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

/// „Platz 2 nach Wert“, rechts die Nachbarn als kleine Bilder; das neue Stück ist voll zu sehen, die anderen blass. Steht im Ergebnis unter „Mehr“.
struct RankRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var colorScheme
    let rank: ValueRank

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Text(T("result.rank", rank.rank))
                .font(.system(size: KWStyle.fitted(T("result.rank", rank.rank), size: KWStyle.scaled(22, .title2), width: KWStyle.narrowest), weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(rank.shown) { piece in
                    // Auf Schwarz bleiben dunkle Karten sonst kaum zu sehen.
                    picture(piece).opacity(piece.id == rank.newID ? 1 : colorScheme == .dark ? 0.55 : 0.3)
                }
            }
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func picture(_ piece: ValuePiece) -> some View {
        let highest = rank.shown.first?.value ?? 0
        let width = max(48 * CGFloat((piece.value / max(highest, 0.01)).squareRoot()), 9)
        if piece.isCoin {
            CoinPicture(data: piece.photo, size: width * ValueSize.coinFactor)
        } else {
            CardThumb(data: piece.photo, name: piece.name, width: width)
        }
    }
}
