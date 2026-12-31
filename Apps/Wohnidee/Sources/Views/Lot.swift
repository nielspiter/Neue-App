import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`), Raum in Arbeit: das Zimmer mit einer einzigen Stelle, von ihr eine Linie hinunter
// zum Feld des Schritts in der Strecke. Im Feld steht der Preis.

/// Wo die Stelle liegt, wo die Linie ankommt und ob der Preis ins Feld passt. Reine Rechnung, ohne Oberfläche.
enum LotRechnung {
    /// So weit innen im Feld kommt eine Linie mit Knick an.
    static let inset: CGFloat = 14
    /// So hoch über der Unterkante des Fotos knickt sie ab; tiefer sitzt auch keine Stelle.
    static let bend: CGFloat = 16

    struct Weg: Equatable {
        let point: CGPoint
        /// Wo die Linie auf die Strecke trifft.
        let end: CGFloat
        var isBent: Bool { abs(end - point.x) > 0.5 }
    }

    /// Von wo bis wo jedes Feld der Strecke reicht.
    static func fields(_ layout: BandLayout, gap: CGFloat = 2) -> [ClosedRange<CGFloat>] {
        var start: CGFloat = 0
        return layout.widths.map { width in
            let field: ClosedRange<CGFloat> = start...(start + max(width, 0))
            start += max(width, 0) + gap
            return field
        }
    }

    /// Stelle im Feld, die am nächsten liegt, mit Abstand zu seinen Rändern.
    static func nearest(_ x: CGFloat, in field: ClosedRange<CGFloat>) -> CGFloat {
        let room: CGFloat = min(inset, (field.upperBound - field.lowerBound) / 2)
        return min(max(x, field.lowerBound + room), field.upperBound - room)
    }

    /// Ausschnitt des Fotos: so nah an der Mitte wie möglich, aber so, dass die Stelle über ihrem Feld steht, wenn das Foto das hergibt.
    static func anchor(_ spot: PhotoSpot, field: ClosedRange<CGFloat>, image: CGSize, frame: CGSize) -> CGPoint {
        let usual: CGPoint = SpotMap.anchor(showing: spot, image: image, frame: frame, inset: 44)
        let area: CGRect = SpotMap.fill(image, frame, SpotMap.center)
        let over: CGFloat = area.width - frame.width
        guard over > 0.5 else { return usual }
        let place: CGFloat = area.width * CGFloat(spot.x) / 100
        let wanted: CGFloat = nearest(place - over / 2, in: field)
        return CGPoint(x: min(max((place - wanted) / over, 0), 1), y: usual.y)
    }

    /// Senkrecht, wo die Stelle über ihrem Feld steht, sonst mit einem Knick kurz über der Strecke.
    static func weg(_ point: CGPoint, field: ClosedRange<CGFloat>, frame: CGSize) -> Weg {
        let x: CGFloat = min(max(point.x, inset), max(frame.width - inset, inset))
        let y: CGFloat = min(max(point.y, inset), max(frame.height - bend, inset))
        let isOver: Bool = x >= field.lowerBound + 4 && x <= field.upperBound - 4
        return Weg(point: CGPoint(x: x, y: y), end: isOver ? x : nearest(x, in: field))
    }

    /// Platz für Schrift in einem Feld. Läuft die rote Grenze des Budgets hindurch, nur die größere Seite davon.
    static func textArea(_ field: ClosedRange<CGFloat>, mark: CGFloat?) -> ClosedRange<CGFloat> {
        guard let mark, mark > field.lowerBound, mark < field.upperBound else { return field }
        let isLeft: Bool = mark - field.lowerBound >= field.upperBound - mark
        return isLeft ? field.lowerBound...max(mark - 2, field.lowerBound) : min(mark + 2, field.upperBound)...field.upperBound
    }

    /// Größte Schrift, in der der Text mit 6 % Luft und etwas Rand in die Breite passt; `nil`: Er gehört unter den Namen.
    static func fitting(_ text: String, sizes: [CGFloat], width: CGFloat) -> CGFloat? {
        sizes.first { size in self.width(text, size: size) * 1.06 + 12 <= width }
    }

    /// Schriftgröße, in der auch das längste Wort in die Zeile passt: Kein Wort bricht im Wort.
    static func wordSafe(_ text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        let words: [String] = text.split { $0.isWhitespace || $0 == "-" }.map { String($0) + "-" }
        let widest: CGFloat = words.map { self.width($0, size: wanted) }.max() ?? 0
        guard widest * 1.06 > width else { return wanted }
        return max(wanted * width / (widest * 1.06), 15)
    }

    static func width(_ text: String, size: CGFloat) -> CGFloat {
        let font: UIFont = UIFont(name: Grundriss.strongFont, size: size) ?? .systemFont(ofSize: size, weight: .semibold)
        return (text as NSString).size(withAttributes: [.font: font]).width
    }

    /// Schriftgröße des Preises im Feld des gewählten Schritts. `nil`: zu schmal, erledigt, schon bezahlt oder sehr große Schrift.
    /// Dann steht er unter dem Namen.
    static func priceSize(changes: [InteriorProposal.Change], budget: Int, done: Set<Int>, selected: Int?, total: CGFloat,
                          isLarge: Bool, isTight: Bool) -> CGFloat? {
        guard !isLarge, let selected, changes.indices.contains(selected), !done.contains(selected), changes[selected].paid == nil else { return nil }
        let layout: BandLayout = Budgetstrecke.layout(changes, budget: budget, total: total, isLarge: isLarge)
        let area: ClosedRange<CGFloat> = textArea(fields(layout)[selected], mark: layout.budgetMark)
        let sizes: [CGFloat] = isTight ? [18, 16] : [21, 18, 16]
        return fitting(changes[selected].priceText, sizes: sizes, width: area.upperBound - area.lowerBound)
    }
}

/// Eine Zeile: was am Ende vom Budget bleibt. Leise der Rahmen, kräftig die Zahl.
struct EndeZeile: Equatable {
    var quiet = ""
    var strong = ""
    var isOver = false

    init(_ stand: BudgetStand) {
        if let over = stand.restLine, stand.isOver {
            strong = over
            isOver = true
        } else if let left = stand.leftText {
            quiet = T("start.left")
            strong = T("start.left.of", left, stand.budget.euro)
        } else if stand.budget > 0 {
            // Genau aufgebraucht: Was bezahlt ist, sagt hier mehr als „0 €“.
            strong = stand.paidLine
        } else {
            let planned: String = stand.plannedLine ?? ""
            quiet = stand.paid > 0 ? stand.paidLine + (planned.isEmpty ? "" : ",") : ""
            strong = planned
        }
    }

    var isEmpty: Bool { quiet.isEmpty && strong.isEmpty }
}

struct EndeText: View {
    let line: EndeZeile

    var body: some View {
        let gap: String = line.quiet.isEmpty || line.strong.isEmpty ? "" : " "
        let quiet: Text = Text(line.quiet + gap).font(Grundriss.body).foregroundColor(Grundriss.mute)
        let strong: Text = Text(line.strong).font(Grundriss.strong).foregroundColor(line.isOver ? Grundriss.warn : Grundriss.ink)
        (quiet + strong)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Name des Schritts, groß und immer in ganzen Wörtern. Mit Pfeil, wenn Antippen die Einzelheiten öffnet.
struct SchrittName: View {
    let title: String
    /// Preis, wenn er nicht im Feld der Strecke steht.
    var note: String?
    var hasArrow = false
    var isTight = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var unit: CGFloat = 32

    private var size: CGFloat {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let isLong: Bool = title.count > 44
        let base: CGFloat = isLarge ? 22 : (isTight ? (isLong ? 23 : 27) : (isLong ? 26 : 32))
        let width: CGFloat = UIScreen.main.bounds.width - Grundriss.gutter * 2 - (hasArrow ? 28 : 0)
        return LotRechnung.wordSafe(title, wanted: unit * base / 32, width: width)
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.custom(Grundriss.strongFont, fixedSize: size)).tracking(-0.5)
                if let note { Text(note).font(Grundriss.strong) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if hasArrow {
                Image(systemName: "chevron.right").font(.system(size: 16, weight: .semibold)).accessibilityHidden(true)
            }
        }
        .foregroundStyle(Grundriss.ink)
        .frame(minHeight: PremiumMetrics.tapTarget)
        .contentShape(Rectangle())
    }
}

/// Das eigene Zimmer, eine Stelle und die Linie zu ihrem Feld in der Strecke darunter. `height` gilt für Foto und Strecke zusammen.
struct RaumMitLot: View {
    let room: SavedRoom
    let selected: Int?
    let height: CGFloat
    /// Preis im Feld, in dieser Größe.
    let priceSize: CGFloat?
    var isTight = false
    let onSelect: (Int) -> Void
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.uhrHoehe) private var clock

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var bar: CGFloat { isTight ? 46 : 52 }

    var body: some View {
        GeometryReader { geo in block(geo.size.width) }
            .frame(height: height)
    }

    /// Lage der gewählten Stelle: der Ausschnitt des Fotos und die Linie. `nil` ohne Foto oder ohne Stelle.
    private struct Ziel {
        let anchor: CGPoint
        let weg: LotRechnung.Weg
        let isDone: Bool
    }

    private func ziel(_ changes: [InteriorProposal.Change], image: UIImage?, frame: CGSize) -> Ziel? {
        guard let image, let selected, changes.indices.contains(selected), let spot = changes[selected].spot, spot.isVisible else { return nil }
        let layout: BandLayout = Budgetstrecke.layout(changes, budget: room.budget, total: frame.width, isLarge: isLarge)
        let fields: [ClosedRange<CGFloat>] = LotRechnung.fields(layout)
        guard fields.indices.contains(selected) else { return nil }
        let field: ClosedRange<CGFloat> = fields[selected]
        let anchor: CGPoint = LotRechnung.anchor(spot, field: field, image: image.size, frame: frame)
        let point: CGPoint = SpotMap.position(spot, image: image.size, frame: frame, anchor: anchor)
        return Ziel(anchor: anchor, weg: LotRechnung.weg(point, field: field, frame: frame), isDone: room.done.contains(selected))
    }

    private func block(_ width: CGFloat) -> some View {
        let changes: [InteriorProposal.Change] = room.proposal?.changes ?? []
        let strip: CGFloat = changes.isEmpty ? 0 : bar + 2
        let frame = CGSize(width: width, height: max(height - strip, 1))
        let image: UIImage? = room.stageImage
        let ziel: Ziel? = self.ziel(changes, image: image, frame: frame)
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                photo(image, frame: frame, ziel: ziel)
                Budgetstrecke(changes: changes, budget: room.budget, done: room.done, selected: selected, tallness: bar, priceSize: priceSize,
                              onSelect: onSelect)
            }
            if let ziel {
                LotLinie(weg: ziel.weg, bottom: frame.height + 2, bend: frame.height - LotRechnung.bend, isDone: ziel.isDone)
            }
            pill(ziel?.weg, width: width)
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    @ViewBuilder
    private func photo(_ image: UIImage?, frame: CGSize, ziel: Ziel?) -> some View {
        if let image {
            RaumFoto(image: image, marks: .none, height: frame.height, isUnderClock: true, crop: ziel?.anchor)
                .overlay(alignment: .bottom) { sign(ziel?.weg, width: frame.width) }
        } else {
            RoomHero(room: room, marks: .none, height: frame.height, isUnderClock: true)
        }
    }

    /// Was das Foto zeigt („Vor dem Start“, „Farbprobe“), auf der Seite neben der Linie; über dem Knick, falls sie einen hat.
    @ViewBuilder
    private func sign(_ weg: LotRechnung.Weg?, width: CGFloat) -> some View {
        if let text = RoomHero.sign(for: room) {
            let isRight: Bool = (weg?.point.x ?? width) < width / 2
            let free: CGFloat = weg.map { isRight ? width - $0.point.x : $0.point.x } ?? width
            let lift: CGFloat = weg?.isBent ?? false ? LotRechnung.bend + 14 : 14
            FotoSchild(text: text, lines: 2)
                .frame(maxWidth: max(free - Grundriss.gutter - 14, 80), alignment: isRight ? .trailing : .leading)
                .padding(.horizontal, Grundriss.gutter)
                .padding(.bottom, lift)
                .frame(maxWidth: .infinity, alignment: isRight ? .trailing : .leading)
        }
    }

    /// Name des Raums. Liegt die Stelle links oben, rückt er nach rechts und lässt sie frei.
    private func pill(_ weg: LotRechnung.Weg?, width: CGFloat) -> some View {
        let isHigh: Bool = weg.map { $0.point.y < clock + 3 + PremiumMetrics.tapTarget + 14 } ?? false
        let x: CGFloat = weg?.point.x ?? width
        let isRight: Bool = isHigh && x < width / 2
        let most: CGFloat = isHigh ? max(x, width - x) - 14 : width
        return FotoPille(title: room.name, hint: T("ideas.open"), id: "ideas.active", action: onOpen)
            .frame(maxWidth: max(most, 120), alignment: isRight ? .trailing : .leading)
            .frame(width: width, alignment: isRight ? .trailing : .leading)
    }
}

/// Punkt an der Stelle und Linie zum Feld, in der Farbe des Felds mit Saum: auf hellen und dunklen Fotos zu sehen.
struct LotLinie: View {
    let weg: LotRechnung.Weg
    let bottom: CGFloat
    let bend: CGFloat
    var isDone = false

    var body: some View {
        let color: Color = isDone ? Grundriss.done : Grundriss.ink
        let rim: Color = isDone ? Grundriss.onDone : Grundriss.onInk
        let line = LotForm(point: weg.point, end: weg.end, bend: bend, bottom: bottom)
        ZStack(alignment: .topLeading) {
            line.stroke(rim, style: StrokeStyle(lineWidth: 6, lineJoin: .round))
            line.stroke(color, style: StrokeStyle(lineWidth: 3, lineJoin: .round))
            Circle().fill(rim)
                .overlay(Circle().strokeBorder(color, lineWidth: 4))
                .frame(width: 22, height: 22)
                .position(weg.point)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct LotForm: Shape {
    var point: CGPoint
    var end: CGFloat
    let bend: CGFloat
    let bottom: CGFloat

    var animatableData: AnimatablePair<CGPoint.AnimatableData, CGFloat> {
        get { AnimatablePair(point.animatableData, end) }
        set {
            point.animatableData = newValue.first
            end = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point)
        if abs(end - point.x) > 0.5 {
            path.addLine(to: CGPoint(x: point.x, y: bend))
            path.addLine(to: CGPoint(x: end, y: bend))
        }
        path.addLine(to: CGPoint(x: end, y: bottom))
        return path
    }
}
