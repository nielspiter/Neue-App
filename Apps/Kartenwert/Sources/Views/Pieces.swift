import SwiftUI
import SwiftData
import PhotoCore

/// Der schöne Moment: Die neue Karte fliegt in ihre Tasche, ringsum die eigenen Nachbarn und die Lücken.
struct FiledMoment: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let card: CollectedCard
    let cards: [CollectedCard]
    /// Platz nach Wert; `nil` ohne Preis oder ohne Vergleich.
    var rank: ValueRank?
    @State private var step = 0

    /// Dauer: hineinfallen, kurz liegen, der Rahmen setzt sich.
    static let fall = 0.32, rest = 0.3, settle = 0.25

    var body: some View {
        let sheet = BinderPages.sheets(cards.map(\.binderEntry)).first { $0.pockets.contains(.card(card.id)) }
        KWFirstScreen(sizes: typeSize.isAccessibilitySize ? [74] : [98, 90, 82, 74, 64]) { pocket in
            moment(sheet, pocket: pocket)
        }
        .task {
            guard step == 0 else { return }
            if reduceMotion {
                step = 2
                Haptics.success()
                return
            }
            // Zusammen unter einer Sekunde; die Knöpfe darunter gehen sofort.
            withAnimation(.easeIn(duration: Self.fall)) { step = 1 }
            try? await Task.sleep(for: .seconds(Self.fall))
            guard !Task.isCancelled else {
                step = 2
                return
            }
            // Genau wenn die Karte in der Tasche ankommt, spürt man es.
            Haptics.success()
            try? await Task.sleep(for: .seconds(Self.rest))
            withAnimation(.easeOut(duration: Self.settle)) { step = 2 }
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
            Text([PriceWords.short(card.priceBasis, currency: card.currencyCode), rank.map { T("result.rank", $0.rank) } ?? ""]
                .filter { !$0.isEmpty }.joined(separator: ", "))
                .font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    private func line(_ sheet: BinderSheet) -> String {
        sheet.progress.map { sheet.set + ", " + $0 } ?? sheet.set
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
                                .strokeBorder(KWStyle.fg, lineWidth: 2)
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

/// Preis in wenigen Zeichen: Marktpreis, eigener Preis oder „Preis unbekannt“.
enum PriceWords {
    static func short(_ basis: Valuation.PriceBasis, currency: String) -> String {
        if let unit = basis.unit { return valueText(unit, currency: currency) }
        return T(basis == .open ? "price.open.title" : "price.unknown.title")
    }
}

/// Fächer der Bezahlseite: links offen die eigenen Karten, rechts verdeckt, was noch nicht bestimmt ist. Davor die eigene Münze.
/// Er reicht immer von Rand zu Rand: Werden die Karten auf niedrigen iPhones kleiner, liegen sie weiter auseinander.
struct PieceFan: View {
    /// Eigene Karten, die neueste zuerst.
    let photos: [Data]
    var coin: Data?
    /// Breite einer Karte; alle anderen Maße folgen ihr.
    var width: CGFloat = 108

    static let hiddenCount = 8

    /// Höchstens vier offene Karten.
    static func pictures(_ own: [Data]) -> [Data] { Array(own.prefix(4)) }

    /// Lage jeder Karte von −1 (links) bis 1 (rechts): offene Karten zeigen mehr von sich als verdeckte.
    static func places(open: Int, hidden: Int = hiddenCount) -> [CGFloat] {
        var x: [CGFloat] = [0]
        for index in 1..<max(open + hidden, 2) { x.append(x[index - 1] + (index <= open ? 37 : 12)) }
        let half = (x.last ?? 1) / 2
        return x.prefix(max(open + hidden, 1)).map { ($0 - half) / max(half, 1) }
    }

    /// Abstand der äußersten Karten von der Mitte, damit der Fächer `available` füllt. 0,664: halbe Breite einer um 15 Grad gedrehten Karte.
    static func reach(card: CGFloat, available: CGFloat) -> CGFloat {
        min(max(available / 2 + 2 - card * 0.664, card * 0.8), card * 1.7)
    }

    var body: some View {
        GeometryReader { proxy in
            fan(reach: Self.reach(card: width, available: proxy.size.width)).frame(width: proxy.size.width, alignment: .top)
        }
        .frame(height: 196 * width / 108)
        .accessibilityHidden(true)
    }

    private func fan(reach: CGFloat) -> some View {
        let shown = Self.pictures(photos)
        let places = Self.places(open: shown.count)
        let scale = width / 108
        return ZStack(alignment: .top) {
            ForEach(places.indices.reversed(), id: \.self) { index in
                let place = places[index]
                card(index, shown)
                    .shadow(color: KWStyle.shade.opacity(0.26), radius: 5 * scale, x: 3 * scale, y: 6 * scale)
                    .rotationEffect(.degrees(Double(place) * 15))
                    .offset(x: place * reach, y: place * place * 20 * scale)
            }
            if let coin {
                CoinPicture(data: coin, size: 66 * scale)
                    .shadow(color: KWStyle.shade.opacity(0.45), radius: 6 * scale, y: 5 * scale)
                    .offset(x: reach * 0.2, y: 116 * scale)
            }
        }
        .padding(.top, 8 * scale)
    }

    @ViewBuilder
    private func card(_ index: Int, _ shown: [Data]) -> some View {
        if index < shown.count {
            CardThumb(data: shown[index], name: "", width: width)
        } else {
            CardBack(width: width)
        }
    }
}

/// Karten als leicht gebogene Reihe (Profil ohne Sammlung), dahinter verdeckt je eine Rückseite für jede Auswertung, die noch gratis ist.
struct PieceArc: View {
    let photos: [Data]
    var hidden = 0

    private static let most = 9

    /// Wie viele Karten offen und wie viele verdeckt liegen, zusammen höchstens neun.
    static func places(open: Int, hidden: Int) -> (open: Int, hidden: Int) {
        let covered = min(max(hidden, 0), most)
        return (min(open, most - covered), covered)
    }

    var body: some View {
        let places = Self.places(open: photos.count, hidden: hidden)
        let shown = Array(photos.suffix(places.open))
        let count = places.open + places.hidden
        let middle = Double(count - 1) / 2
        GeometryReader { proxy in
            let step = count > 1 ? min((proxy.size.width - 70) / CGFloat(count - 1), 62) : 0
            let start = (proxy.size.width - 70 - step * CGFloat(max(count - 1, 0))) / 2
            ForEach(0..<count, id: \.self) { index in
                let away = Double(index) - middle
                Group {
                    if index < shown.count { CardThumb(data: shown[index], name: "", width: 70) } else { CardBack(width: 70) }
                }
                    .shadow(color: KWStyle.shade.opacity(0.3), radius: 5, y: 4)
                    .rotationEffect(.degrees(away * 2.2))
                    .offset(x: start + CGFloat(index) * step, y: away * away * 1.1)
            }
        }
        .frame(height: 118)
        .accessibilityHidden(true)
    }
}

/// Ein Stapel im Profil: ein Set, die Münzen oder die Auswertungen, die noch gratis sind.
struct CollectionPile: Identifiable {
    enum Kind: Equatable { case cards, coins, free }

    let id: String
    let kind: Kind
    let title: String
    /// Alle Stücke, doppelte mitgezählt. Sie bestimmen die Höhe des Stapels.
    let count: Int
    /// Bilder von oben nach unten, doppelte mehrfach.
    var photos: [Data?] = []

    /// Höchstens so viele Stapel stehen nebeneinander.
    static let most = 3
    /// Mehr Karten zeigt ein Stapel nicht, sonst würde er höher als sein Bild.
    static let layers = 7

    /// Die größten Sets zuerst; was nicht mehr passt, liegt zusammen auf dem letzten Kartenstapel.
    static func all(cards: [CollectedCard], coins: [CollectedCoin], free: Int) -> [CollectionPile] {
        var others: [CollectionPile] = []
        if !coins.isEmpty {
            others.append(CollectionPile(id: "coins", kind: .coins, title: T("kind.coins"), count: CoinValuation.count(of: coins),
                                         photos: [coins.last?.photo]))
        }
        if free > 0 { others.append(CollectionPile(id: "free", kind: .free, title: T("scan.freeLeft", free), count: free)) }
        // Dieselben Sets wie im Ordner, auch wenn sie je Sprache anders heißen.
        let byID = Dictionary(cards.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let unsorted: [CollectionPile] = BinderPages.sets(cards.map(\.binderEntry)).map { set in
            pile(title: set.title.isEmpty ? T("binder.noSet") : set.title, id: "set-" + set.key, cards: set.entries.compactMap { byID[$0.id] })
        }
        let sets: [CollectionPile] = unsorted.sorted { $0.count == $1.count ? $0.title < $1.title : $0.count > $1.count }
        let room = max(most - others.count, 1)
        guard sets.count > room else { return sets + others }
        let single = Array(sets.prefix(room - 1)), rest = Array(sets.dropFirst(room - 1))
        // Passt nur ein Stapel, sind es einfach alle Karten.
        let joined = CollectionPile(id: "rest", kind: .cards, title: T(single.isEmpty ? "kind.cards" : "start.moreTitle"),
                                    count: rest.reduce(0) { $0 + $1.count }, photos: rest.flatMap(\.photos))
        return single + [joined] + others
    }

    private static func pile(title: String, id: String, cards: [CollectedCard]) -> CollectionPile {
        let newest = cards.sorted { $0.createdAt > $1.createdAt }
        return CollectionPile(id: id, kind: .cards, title: title, count: cards.reduce(0) { $0 + $1.pieces },
                              photos: newest.flatMap { card in Array(repeating: card.photo, count: min(card.pieces, CollectionPile.layers)) })
    }
}

/// Bis zu drei Stapel nebeneinander, darunter Name und Zahl; in sehr großer Schrift untereinander.
struct PileRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let piles: [CollectionPile]

    private static let width: CGFloat = 88
    /// So viel schaut von jeder unteren Karte hervor: nur ihr Rand. Bei mehr sähe man angeschnittene Zahlen.
    private static let step: CGFloat = 4

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 24) {
                ForEach(piles) { pile in
                    HStack(alignment: .center, spacing: 18) {
                        picture(pile).frame(width: Self.width + 4, alignment: .bottomLeading)
                        texts(pile)
                    }
                }
            }
        } else {
            HStack(alignment: .bottom, spacing: 16) {
                ForEach(piles) { pile in
                    VStack(alignment: .leading, spacing: 12) {
                        picture(pile)
                        texts(pile)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                // Immer drei Spalten, damit ein einzelner Stapel nicht in die Mitte rutscht.
                ForEach(min(piles.count, CollectionPile.most)..<CollectionPile.most, id: \.self) { _ in
                    Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                }
            }
        }
    }

    private func texts(_ pile: CollectionPile) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(pile.title)
                .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: pile.title, width: 220))
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.7)
            Text(pile.kind == .free ? T("scan.freeWord") : TN("count.pieces", pile.count))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute).monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func picture(_ pile: CollectionPile) -> some View {
        if pile.kind == .coins {
            CoinPicture(data: pile.photos.first ?? nil, size: 68)
                .shadow(color: KWStyle.shade.opacity(0.32), radius: 5, y: 5)
        } else {
            let shown = min(max(pile.count, 1), CollectionPile.layers)
            ZStack(alignment: .bottomLeading) {
                // Die unterste Karte zuerst; jede weitere liegt etwas höher.
                ForEach((0..<shown).reversed(), id: \.self) { layer in
                    face(pile, layer)
                        .shadow(color: KWStyle.shade.opacity(0.35), radius: 1.5, y: 1)
                        .offset(x: layer % 2 == 0 ? 0 : 3, y: -Self.step * CGFloat(shown - 1 - layer))
                }
            }
            .padding(.top, Self.step * CGFloat(shown - 1))
            .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private func face(_ pile: CollectionPile, _ layer: Int) -> some View {
        if pile.kind == .free {
            CardBack(width: Self.width)
        } else {
            CardThumb(data: layer < pile.photos.count ? pile.photos[layer] : pile.photos.last ?? nil, name: pile.title, width: Self.width)
        }
    }
}
