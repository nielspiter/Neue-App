import SwiftUI
import PhotoCore

// Neue Gestaltung des Starts (`LookVariant.bold`): Die Stücke liegen groß und leicht gedreht auf einem Tisch, das wertvollste zuerst.
// Name und Betrag stehen gerade unter jedem Stück. Bildgröße und Betrag gehören zusammen wie bei `ValueWall`.

/// Rechnet aus, wo jedes Stück auf dem Tisch liegt: oben die zwei wertvollsten, darunter höchstens drei weitere.
/// Kein Stück berührt den Rand, keines liegt auf einer Beschriftung, kein Name einer Karte ist verdeckt.
enum CardTable {
    struct Kind: Equatable {
        var value: Double = 0
        var isCoin = false
        var count = 1
        /// Platz für „3 weitere“ statt eines Stücks.
        var isRest = false
    }

    struct Spot: Equatable {
        /// Umriss des gedrehten Stücks.
        var box: CGRect
        var caption: CGRect
        /// Breite der Karte bzw. Durchmesser der Münze, ohne den Stapel dahinter.
        var width: CGFloat
        /// Bild samt den Karten, die dahinter hervorschauen, vor dem Drehen.
        var size: CGSize
        /// Im Uhrzeigersinn, in Grad.
        var angle: Double

        var frame: CGRect { box.union(caption) }
    }

    struct Plan: Equatable {
        var spots: [Spot]
        var height: CGFloat
        /// Breite des wertvollsten Stücks.
        var largest: CGFloat
    }

    /// Größen zum Probieren, die größte zuerst.
    static let sizes: [CGFloat] = Array(stride(from: CGFloat(232), through: 112, by: -4))
    /// Abstand zum Bildschirmrand.
    static let margin: CGFloat = 16
    static let gap: CGFloat = 8
    private static let captionGap: CGFloat = 5
    private static let angles: [Double] = [-5, 6, 4, -5, -3]

    private struct Item {
        var width: CGFloat
        var size: CGSize
        var angle: Double

        var box: CGSize {
            let turn = CGFloat(abs(angle) * Double.pi / 180)
            return CGSize(width: size.width * cos(turn) + size.height * sin(turn), height: size.height * cos(turn) + size.width * sin(turn))
        }

        /// Platz in der Reihe: nie schmaler als Name und Betrag.
        var cell: CGFloat { max(box.width, ValueSize.column) }
    }

    private static func item(_ kind: Kind, place: Int, highest: Double, largest: CGFloat) -> Item {
        if kind.isRest { return Item(width: 24, size: CGSize(width: ValueSize.column, height: 36), angle: 0) }
        let width = ValueSize.width(kind.value, isCoin: kind.isCoin, highest: highest, largest: largest)
        guard !kind.isCoin else { return Item(width: width, size: CGSize(width: width, height: width), angle: 0) }
        let more = ValueSize.step * CGFloat(ValueSize.behind(kind.count, isCoin: false, width: width))
        return Item(width: width, size: CGSize(width: width + more, height: width / cardAspect + more), angle: angles[place % angles.count])
    }

    /// Die erste Karte schiebt sich ein wenig über die leere untere Ecke der zweiten.
    private static func overlap(_ kinds: [Kind], _ largest: CGFloat) -> CGFloat {
        guard kinds.count > 1, !kinds[0].isCoin, !kinds[1].isCoin else { return 0 }
        return largest * 0.12
    }

    private static func fits(_ items: [Item], overlap: CGFloat, room: CGFloat) -> Bool {
        let top: CGFloat = items.prefix(2).reduce(0) { $0 + $1.cell } - overlap
        let bottom: CGFloat = items.dropFirst(2).reduce(0) { $0 + $1.cell } + 6 * CGFloat(max(items.count - 3, 0))
        return top <= room && bottom <= room
    }

    private static func spot(_ item: Item, x: CGFloat, y: CGFloat, caption: CGFloat) -> Spot {
        let box = CGRect(origin: CGPoint(x: x, y: y), size: item.box)
        let turn = CGFloat(item.angle * Double.pi / 180)
        // Der Text beginnt an der unteren linken Ecke des gedrehten Stücks.
        let corner = box.midX - item.size.width / 2 * cos(turn) - item.size.height / 2 * sin(turn)
        let start = max(corner, x) + 2
        // Der Text endet mit seinem Platz in der Reihe, damit er nie in den Nachbarn läuft.
        let length = min(max(ValueSize.column - 4, item.width * 0.72), x + item.cell - start)
        let text = CGRect(x: start, y: box.maxY + captionGap, width: length, height: caption)
        return Spot(box: box, caption: text, width: item.width, size: item.size, angle: item.angle)
    }

    /// `kinds`: höchstens fünf, das wertvollste zuerst. `caption`: Höhe von Name und Betrag.
    static func plan(_ all: [Kind], width: CGFloat, wanted: CGFloat, caption: CGFloat) -> Plan {
        let kinds = Array(all.prefix(5))
        guard let first = kinds.first else { return Plan(spots: [], height: 0, largest: 0) }
        let highest = max(kinds.map(\.value).max() ?? 0, first.value)
        let room = width - 2 * margin
        var largest = wanted
        var items = kinds.enumerated().map { item($0.element, place: $0.offset, highest: highest, largest: largest) }
        while largest > 60, !fits(items, overlap: overlap(kinds, largest), room: room) {
            largest -= 1
            items = kinds.enumerated().map { item($0.element, place: $0.offset, highest: highest, largest: largest) }
        }
        guard items.count > 1 else {
            let only = spot(items[0], x: (width - items[0].box.width) / 2, y: 0, caption: caption)
            return Plan(spots: [only], height: only.caption.maxY, largest: largest)
        }

        let left = spot(items[0], x: margin, y: 0, caption: caption)
        var right = spot(items[1], x: width - margin - items[1].cell, y: 0, caption: caption)
        right.caption.origin.x = max(right.caption.minX, left.box.maxX + 6)
        right.caption.size.width = min(right.caption.width, width - margin - right.caption.minX)

        // Untere Reihe von links nach rechts; das dritte Stück liegt rechts, dort ist über ihm mehr Platz.
        let orders: [[Int]] = [[], [2], [3, 2], [3, 4, 2]]
        let order = orders[items.count - 2]
        var starts: [Int: CGFloat] = [:]
        if let last = order.last {
            starts[last] = width - margin - items[last].cell
            if order.count > 1 { starts[order[0]] = margin }
            if order.count == 3 {
                let from = margin + items[order[0]].cell, to = width - margin - items[last].cell
                starts[order[1]] = from + (to - from - items[order[1]].cell) / 2
            }
        }
        func below(_ index: Int, _ rects: [CGRect]) -> CGFloat? {
            let x = starts[index] ?? margin, end = x + items[index].cell
            return rects.filter { $0.minX < end + 4 && x < $0.maxX + 4 }.map { $0.maxY + gap }.max()
        }
        // Alle unteren Beschriftungen beginnen auf einer Linie.
        let line = order.map { (below($0, [left.box, left.caption, right.box, right.caption]) ?? 0) + items[$0].box.height }.max() ?? 0
        // Was über der unteren Reihe rechts frei bliebe, verteilt sich über und unter dem zweiten Stück.
        let free: CGFloat
        if order.isEmpty {
            free = max(left.box.height - right.box.height, 0)
        } else {
            free = order.compactMap { index in
                below(index, [right.box, right.caption]).map { line - items[index].box.height - $0 }
            }.min() ?? 0
        }
        right.box.origin.y += max(free, 0) / 2
        right.caption.origin.y += max(free, 0) / 2

        var spots = [left, right]
        for index in items.indices.dropFirst(2) {
            spots.append(spot(items[index], x: starts[index] ?? margin, y: line - items[index].box.height, caption: caption))
        }
        return Plan(spots: spots, height: spots.map(\.caption.maxY).max() ?? 0, largest: largest)
    }

    /// Höhe von Name und Betrag in der eingestellten Schriftgröße.
    static var captionHeight: CGFloat {
        ((KWStyle.scaled(13, .footnote) + KWStyle.scaled(17, .headline)) * 1.24).rounded(.up)
    }
}

/// Die Stücke auf dem Tisch. Beim ersten Erscheinen drehen sie sich einmal ruhig in ihre Lage.
struct CardTableView<Destination: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Absteigend nach Betrag.
    let pieces: [ValuePiece]
    let currency: String
    let width: CGFloat
    let wanted: CGFloat
    @ViewBuilder let destination: (UUID) -> Destination
    @State private var lies = false

    private var single: [ValuePiece] { Array(pieces.prefix(ValueWall<EmptyView>.shown(pieces.count))) }
    private var rest: [ValuePiece] { Array(pieces.dropFirst(single.count)) }

    var body: some View {
        var kinds = single.map { CardTable.Kind(value: $0.value, isCoin: $0.isCoin, count: $0.count) }
        if !rest.isEmpty { kinds.append(CardTable.Kind(isRest: true)) }
        let plan = CardTable.plan(kinds, width: width, wanted: wanted, caption: CardTable.captionHeight)
        let count = kinds.count
        return ZStack(alignment: .topLeading) {
            ForEach(Array(single.enumerated()), id: \.element.id) { index, piece in
                let spot = plan.spots[index]
                NavigationLink { destination(piece.id) } label: { label(piece, spot) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(piece.spoken(currency: currency))
                    .accessibilityAddTraits(.isButton)
                    .offset(x: spot.frame.minX, y: spot.frame.minY)
                    .zIndex(Double(count - index))
            }
            if !rest.isEmpty, let spot = plan.spots.last { restLink(spot) }
        }
        .frame(width: width, height: plan.height, alignment: .topLeading)
        .onAppear {
            guard !lies else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.6)) { lies = true }
        }
    }

    private func label(_ piece: ValuePiece, _ spot: CardTable.Spot) -> some View {
        let frame = spot.frame
        return ZStack(alignment: .topLeading) {
            picture(piece, spot)
                .rotationEffect(.degrees(lies ? spot.angle : 0))
                .position(x: spot.box.midX - frame.minX, y: spot.box.midY - frame.minY)
            caption(ValueWall<EmptyView>.title(piece), valueText(shownAmount(piece.value), currency: currency))
                .frame(width: spot.caption.width, height: spot.caption.height, alignment: .topLeading)
                .offset(x: spot.caption.minX - frame.minX, y: spot.caption.minY - frame.minY)
        }
        .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        .contentShape(Rectangle())
    }

    private func caption(_ title: String, _ amount: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(KWStyle.body(13, relativeTo: .footnote)).lineLimit(1).minimumScaleFactor(0.8)
            Text(amount).font(KWStyle.price(17, relativeTo: .headline)).fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.7)
        }
        .foregroundStyle(KWStyle.fg)
    }

    @ViewBuilder
    private func picture(_ piece: ValuePiece, _ spot: CardTable.Spot) -> some View {
        if piece.isCoin {
            CoinPicture(data: piece.photo, size: spot.width)
                .shadow(color: KWStyle.shade.opacity(0.4), radius: 9, x: -3, y: 9)
        } else {
            CardStack(photo: piece.photo, name: piece.name, count: piece.count, width: spot.width)
                .overlay { TableLight().clipShape(RoundedRectangle(cornerRadius: max(spot.width * 0.05, 2), style: .continuous)) }
                .frame(width: spot.size.width, height: spot.size.height, alignment: .bottomLeading)
        }
    }

    private func restLink(_ spot: CardTable.Spot) -> some View {
        let count = rest.reduce(0) { $0 + $1.count }
        let title = TN("start.more", count)
        let amount = valueText(shownAmount(rest.reduce(0) { $0 + $1.value }), currency: currency)
        return NavigationLink { PieceListPage(kind: .afterFirst(single.count)) } label: {
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(rest.prefix(3)) { piece in
                        if piece.isCoin { CoinPicture(data: piece.photo, size: 24) } else { CardThumb(data: piece.photo, name: piece.name, width: 24) }
                    }
                }
                .frame(height: spot.box.height, alignment: .bottomLeading)
                caption(title, amount)
            }
            .frame(width: spot.box.width, height: spot.frame.height, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title + ", " + amount)
        .accessibilityAddTraits(.isButton)
        .offset(x: spot.box.minX, y: spot.box.minY)
    }
}

/// Licht von links oben auf einer Karte.
private struct TableLight: View {
    var body: some View {
        LinearGradient(stops: [
            Gradient.Stop(color: .white.opacity(0.2), location: 0),
            Gradient.Stop(color: .white.opacity(0.04), location: 0.34),
            Gradient.Stop(color: .clear, location: 0.5),
            Gradient.Stop(color: .black.opacity(0.1), location: 1)
        ], startPoint: .topLeading, endPoint: .bottomTrailing)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Der Tisch unter den Stücken: eine helle Stelle links oben, zu den Rändern kühler. Oben und unten geht er in den Bildschirmgrund über,
/// damit Uhrzeit und Menüleiste keine Kante bekommen.
struct TableTop: View {
    var body: some View {
        RadialGradient(colors: [KWStyle.dynamic(0xFFFFFF, 0x2C313D), KWStyle.dynamic(0xE6EAF1, 0x181B22), KWStyle.dynamic(0xD3DAE4, 0x0B0B0F)],
                       center: UnitPoint(x: 0.28, y: 0.38), startRadius: 0, endRadius: 620)
            .mask {
                LinearGradient(stops: [
                    Gradient.Stop(color: .clear, location: 0.06),
                    Gradient.Stop(color: .black, location: 0.32),
                    Gradient.Stop(color: .black, location: 0.72),
                    Gradient.Stop(color: .clear, location: 0.92)
                ], startPoint: .top, endPoint: .bottom)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
