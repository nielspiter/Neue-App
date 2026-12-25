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

    var body: some View {
        let shown = Self.pictures(photos)
        let places = Self.places(open: shown.count)
        let scale = width / 108
        ZStack(alignment: .top) {
            ForEach(places.indices.reversed(), id: \.self) { index in
                let place = places[index]
                card(index, shown)
                    .shadow(color: KWStyle.shade.opacity(0.26), radius: 5 * scale, x: 3 * scale, y: 6 * scale)
                    .rotationEffect(.degrees(Double(place) * 15))
                    .offset(x: place * 107 * scale, y: place * place * 20 * scale)
            }
            if let coin {
                CoinPicture(data: coin, size: 66 * scale)
                    .shadow(color: KWStyle.shade.opacity(0.45), radius: 6 * scale, y: 5 * scale)
                    .offset(x: 22 * scale, y: 116 * scale)
            }
        }
        .padding(.top, 8 * scale)
        .frame(maxWidth: .infinity)
        .frame(height: 196 * scale, alignment: .top)
        .accessibilityHidden(true)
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

/// Die eigenen Karten als leicht gebogene Reihe (Profil), dahinter verdeckt je eine Rückseite für jede Auswertung, die noch gratis ist.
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
