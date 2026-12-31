import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung des Starts (`LookVariant.bold`): Die Stücke liegen groß und leicht gedreht auf einem Tisch, das wertvollste zuerst.
// Name und Betrag stehen gerade unter jedem Stück. Bildgröße und Betrag gehören zusammen wie bei `ValueWall`.

/// Rechnet aus, wo jedes Stück auf dem Tisch liegt: oben die zwei wertvollsten, darunter höchstens drei weitere.
/// Kein Stück berührt den Rand oder ein anderes, keines liegt auf einer Beschriftung. In jeder Reihe stehen alle Texte auf einer Linie.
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
    /// Freier Raum zwischen den zwei wertvollsten Stücken; keines liegt auf dem anderen.
    static let topGap: CGFloat = 10
    /// So weit steht jeder Text rechts vom linken Rand seines Stücks; am Bildschirmrand ist das genau die Linie der Summe darüber.
    static let indent: CGFloat = KWStyle.side - margin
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

    private static func fits(_ items: [Item], room: CGFloat) -> Bool {
        let top: CGFloat = items.prefix(2).reduce(0) { $0 + $1.cell } + (items.count > 1 ? topGap : 0)
        let bottom: CGFloat = items.dropFirst(2).reduce(0) { $0 + $1.cell } + 6 * CGFloat(max(items.count - 3, 0))
        return top <= room && bottom <= room
    }

    private static func spot(_ item: Item, x: CGFloat, y: CGFloat, caption: CGFloat) -> Spot {
        let box = CGRect(origin: CGPoint(x: x, y: y), size: item.box)
        // Alle Texte haben denselben Einzug und enden mit ihrem Platz in der Reihe, damit keiner in den Nachbarn läuft.
        let text = CGRect(x: x + indent, y: box.maxY + captionGap, width: item.cell - indent, height: caption)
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
        while largest > 60, !fits(items, room: room) {
            largest -= 1
            items = kinds.enumerated().map { item($0.element, place: $0.offset, highest: highest, largest: largest) }
        }
        guard items.count > 1 else {
            let only = spot(items[0], x: (width - items[0].box.width) / 2, y: 0, caption: caption)
            return Plan(spots: [only], height: only.caption.maxY, largest: largest)
        }

        // Die beiden oberen Stücke stehen auf einer Linie, darum beginnen auch ihre Texte auf gleicher Höhe.
        let floor = max(items[0].box.height, items[1].box.height)
        let left = spot(items[0], x: margin, y: floor - items[0].box.height, caption: caption)
        let right = spot(items[1], x: width - margin - items[1].cell, y: floor - items[1].box.height, caption: caption)

        // Untere Reihe von links nach rechts, das wertvollere zuerst; ein einzelnes drittes Stück liegt rechts.
        let order: [Int] = Array(items.indices.dropFirst(2))
        var starts: [Int: CGFloat] = [:]
        if let last = order.last {
            starts[last] = width - margin - items[last].cell
            if order.count > 1 { starts[order[0]] = margin }
            if order.count == 3 {
                let from = margin + items[order[0]].cell, to = width - margin - items[last].cell
                starts[order[1]] = from + (to - from - items[order[1]].cell) / 2
            }
        }
        // Dasselbe gilt für die untere Reihe.
        let line = left.caption.maxY + gap + (order.map { items[$0].box.height }.max() ?? 0)

        var spots = [left, right]
        for index in items.indices.dropFirst(2) {
            spots.append(spot(items[index], x: starts[index] ?? margin, y: line - items[index].box.height, caption: caption))
        }
        return Plan(spots: spots, height: spots.map(\.caption.maxY).max() ?? 0, largest: largest)
    }

    /// Ein gemeinsames Maß für alle Namen: Ist einer zu lang für seinen Platz, werden alle gleich viel kleiner, höchstens um 15 %.
    static func titleScale(_ titles: [(text: String, width: CGFloat)], size: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size)
        let shares: [CGFloat] = titles.map { title in
            let needed = (title.text as NSString).size(withAttributes: [.font: font]).width + 1
            return title.width / needed
        }
        return min(max(shares.min() ?? 1, 0.85), 1)
    }

    /// Höhe von Name und Betrag in der eingestellten Schriftgröße.
    static var captionHeight: CGFloat {
        ((KWStyle.scaled(13, .footnote) + KWStyle.scaled(17, .headline)) * 1.24).rounded(.up)
    }
}

/// Die Stücke auf dem Tisch. Beim ersten Erscheinen drehen sie sich einmal ruhig in ihre Lage.
struct CardTableView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Absteigend nach Betrag.
    let pieces: [ValuePiece]
    let currency: String
    let width: CGFloat
    let wanted: CGFloat
    let destination: (UUID) -> CardStep?
    @State private var lies = false

    private var single: [ValuePiece] { Array(pieces.prefix(ValueWall.shown(pieces.count))) }
    private var rest: [ValuePiece] { Array(pieces.dropFirst(single.count)) }

    var body: some View {
        var kinds = single.map { CardTable.Kind(value: $0.value, isCoin: $0.isCoin, count: $0.count) }
        if !rest.isEmpty { kinds.append(CardTable.Kind(isRest: true)) }
        let plan = CardTable.plan(kinds, width: width, wanted: wanted, caption: CardTable.captionHeight)
        let count = kinds.count
        let size = nameSize(plan)
        return ZStack(alignment: .topLeading) {
            ForEach(Array(single.enumerated()), id: \.element.id) { index, piece in
                let spot = plan.spots[index]
                NavigationLink(value: destination(piece.id)) { label(piece, spot, size) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(piece.spoken(currency: currency))
                    .accessibilityAddTraits(.isButton)
                    .offset(x: spot.frame.minX, y: spot.frame.minY)
                    .zIndex(Double(count - index))
            }
            if !rest.isEmpty, let spot = plan.spots.last { restLink(spot, size) }
        }
        .frame(width: width, height: plan.height, alignment: .topLeading)
        .onAppear {
            guard !lies else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.6)) { lies = true }
        }
    }

    /// Alle Namen auf dem Tisch sind gleich groß.
    private func nameSize(_ plan: CardTable.Plan) -> CGFloat {
        let size = KWStyle.scaled(13, .footnote)
        var titles = zip(single, plan.spots).map { (text: ValueWall.title($0), width: $1.caption.width) }
        if !rest.isEmpty, let spot = plan.spots.last { titles.append((text: restTitle, width: spot.caption.width)) }
        return size * CardTable.titleScale(titles, size: size)
    }

    private var restTitle: String { TN("start.more", rest.reduce(0) { $0 + $1.count }) }

    private func label(_ piece: ValuePiece, _ spot: CardTable.Spot, _ size: CGFloat) -> some View {
        let frame = spot.frame
        return ZStack(alignment: .topLeading) {
            picture(piece, spot)
                .rotationEffect(.degrees(lies ? spot.angle : 0))
                .position(x: spot.box.midX - frame.minX, y: spot.box.midY - frame.minY)
            caption(ValueWall.title(piece), valueText(shownAmount(piece.value), currency: currency), size)
                .frame(width: spot.caption.width, height: spot.caption.height, alignment: .topLeading)
                .offset(x: spot.caption.minX - frame.minX, y: spot.caption.minY - frame.minY)
        }
        .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        .contentShape(Rectangle())
    }

    private func caption(_ title: String, _ amount: String, _ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.system(size: size)).lineLimit(1).minimumScaleFactor(0.97)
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

    private func restLink(_ spot: CardTable.Spot, _ size: CGFloat) -> some View {
        let title = restTitle
        let amount = valueText(shownAmount(rest.reduce(0) { $0 + $1.value }), currency: currency)
        return NavigationLink(value: CardStep.pieces(.afterFirst(single.count))) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(rest.prefix(3)) { piece in
                        if piece.isCoin { CoinPicture(data: piece.photo, size: 24) } else { CardThumb(data: piece.photo, name: piece.name, width: 24) }
                    }
                }
                .frame(height: spot.box.height, alignment: .bottomLeading)
                caption(title, amount, size)
            }
            .padding(.leading, CardTable.indent)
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

/// Der Tisch unter den Stücken: eine helle Stelle links oben, zu den Rändern kühler. Oben und unten geht er weich in den Bildschirmgrund über.
/// Hinter der Uhr deckt `kwScreen` mit der Grundfarbe; der Tisch beginnt darum erst darunter, sonst stünde dort eine Kante.
struct TableTop: View {
    /// Weicher Anfang und weiches Ende, ohne sichtbaren Knick wie bei einem gleichmäßigen Verlauf.
    static let fade: Gradient = {
        let steps = 12
        return Gradient(stops: (0...steps).map { step in
            let place = Double(step) / Double(steps)
            return Gradient.Stop(color: .black.opacity(CardRoom.eased(place)), location: CGFloat(place))
        })
    }()

    var body: some View {
        RadialGradient(colors: [KWStyle.dynamic(0xFFFFFF, 0x2C313D), KWStyle.dynamic(0xE6EAF1, 0x181B22), KWStyle.dynamic(0xD3DAE4, 0x0B0B0F)],
                       center: UnitPoint(x: 0.28, y: 0.38), startRadius: 0, endRadius: 620)
            .mask {
                VStack(spacing: 0) {
                    Color.clear.frame(height: 1)
                    LinearGradient(gradient: Self.fade, startPoint: .top, endPoint: .bottom).frame(height: 220)
                    Color.black
                    LinearGradient(gradient: Self.fade, startPoint: .bottom, endPoint: .top).frame(height: 170)
                    Color.clear.frame(height: 50)
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
