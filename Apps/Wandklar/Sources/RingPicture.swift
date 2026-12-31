import SwiftUI
import UIKit
import PhotoCore

/// Ein Kringel mit dem Tag des Fotos, auf dem er gezogen wurde.
struct DatedRing: Equatable {
    var outline: Outline
    var day: String
    var isNewest: Bool
}

/// Welche Kringel zusammen auf das neueste Foto gehören.
enum RingPick {
    /// Der neueste Kringel und die vergleichbaren davor, höchstens drei: der erste und der vorige. Nach diesen beiden richtet sich auch
    /// das Urteil (`Growth.strictest`). Ein Kringel auf anderem Ausschnitt gehört nicht an dieselbe Stelle der Wand und fehlt.
    static func positions(_ outlines: [Outline?]) -> [Int] {
        guard let last = outlines.indices.last, let now = outlines[last], now.isUsable else { return [] }
        let earlier: [Int] = outlines.indices.dropLast().filter { index in
            guard let old = outlines[index] else { return false }
            return old.isComparable(to: now)
        }
        guard let first = earlier.first, let previous = earlier.last else { return [last] }
        return first == previous ? [first, last] : [first, previous, last]
    }

    /// Ältester zuerst. Ohne Kringel auf dem neuesten Foto leer.
    static func rings(_ timeline: [SpotCheck]) -> [DatedRing] {
        let outlines: [Outline?] = timeline.map(\.outline)
        let picked: [Int] = positions(outlines)
        return picked.compactMap { index -> DatedRing? in
            guard let outline = outlines[index] else { return nil }
            return DatedRing(outline: outline, day: ComparePhoto.day(timeline[index]), isNewest: index == picked.last)
        }
    }
}

/// Lage von Foto, Kringeln und Daten: Die Daten stehen in einer Spalte neben den Kringeln, jedes mit einem Strich zu seinem.
struct RingPlan {
    struct Mark: Equatable {
        var ring: DatedRing
        /// Punkt auf dem Kringel, an dem der Strich beginnt.
        var anchor: CGPoint
        /// Heller Untergrund des Datums.
        var label: CGRect
        /// Ende des Strichs am Datum.
        var end: CGPoint
        /// `false`, wenn der Kringel bis an sein Datum reicht.
        var hasLine: Bool
    }

    /// Lage des ganzen Fotos; es ist meist größer als die Fläche.
    let photo: CGRect
    let marks: [Mark]

    static let labelPadding = CGSize(width: 7, height: 4)
    private static let edge: CGFloat = 14
    private static let lead: CGFloat = 26
    /// Wie im Entwurf: Der Fleck wird höchstens auf das 1,8-Fache herangeholt.
    private static let zoom: CGFloat = 1.8

    /// - Parameters:
    ///   - top: Höhe unter Uhr und Akku; dort liegt kein Kringel und kein Datum.
    ///   - measure: Größe eines Datums ohne Untergrund.
    init(image: CGSize, frame: CGSize, top: CGFloat, rings: [DatedRing], measure: (DatedRing) -> CGSize) {
        guard !rings.isEmpty, image.width > 0, image.height > 0, frame.width > 0, frame.height > 0 else {
            self.photo = PhotoFit.wall(image: image, frame: frame, focus: nil)
            self.marks = []
            return
        }
        let sizes: [CGSize] = rings.map { ring in
            let text = measure(ring)
            return CGSize(width: text.width + 2 * Self.labelPadding.width, height: text.height + 2 * Self.labelPadding.height)
        }
        let column: CGFloat = sizes.map(\.width).max() ?? 0
        let focus: CGRect = rings.dropFirst().reduce(rings[0].outline.bounds) { $0.union($1.outline.bounds) }

        // Rechts neben dem Kringel ist meist Platz; sitzt der Fleck am rechten Bildrand, stehen die Daten links.
        let right = Self.place(image: image, frame: frame, top: top, focus: focus, column: column, labelsRight: true)
        let left = Self.place(image: image, frame: frame, top: top, focus: focus, column: column, labelsRight: false)
        let labelsRight: Bool = right.hidden <= left.hidden
        let area: CGRect = labelsRight ? right.photo : left.photo
        self.photo = area

        let curves: [[CGPoint]] = rings.map { $0.outline.samples(in: area) }
        let boxes: [CGRect] = curves.map(Self.bounds)
        let middles: [CGFloat] = Self.rows(boxes, heights: sizes.map(\.height), top: top + 6, bottom: frame.height - 10)
        var found: [Mark] = []
        for index in rings.indices {
            let size: CGSize = sizes[index]
            let x: CGFloat = labelsRight ? frame.width - Self.edge - column : Self.edge + column - size.width
            let label = CGRect(x: x, y: middles[index] - size.height / 2, width: size.width, height: size.height)
            let box: CGRect = boxes[index]
            let inset: CGFloat = min(6, box.height / 4)
            let y: CGFloat = min(max(middles[index], box.minY + inset), box.maxY - inset)
            let anchor: CGPoint = Self.crossing(curves[index], y: y, rightmost: labelsRight)
            let end = CGPoint(x: labelsRight ? label.minX : label.maxX, y: label.midY)
            let gap: CGFloat = labelsRight ? end.x - anchor.x : anchor.x - end.x
            found.append(Mark(ring: rings[index], anchor: anchor, label: label, end: end, hasLine: gap > 6))
        }
        self.marks = found
    }

    /// Foto so, dass alle Kringel ganz zu sehen sind und, wenn es geht, neben der Spalte mit den Daten liegen.
    /// `hidden`: wie weit die Kringel unter diese Spalte reichen.
    private static func place(image: CGSize, frame: CGSize, top: CGFloat, focus: CGRect, column: CGFloat,
                              labelsRight: Bool) -> (photo: CGRect, hidden: CGFloat) {
        let above: CGFloat = top + 18, below: CGFloat = 26
        let taken: CGFloat = edge + column + lead
        let fill: CGFloat = max(frame.width / image.width, frame.height / image.height)
        let wide: CGFloat = max(0.001, focus.width * image.width), tall: CGFloat = max(0.001, focus.height * image.height)
        let room = CGSize(width: max(60, frame.width - taken - 16), height: max(60, frame.height - above - below))
        let byHeight: CGFloat = room.height / tall
        var scale: CGFloat = min(room.width / wide, byHeight, fill * zoom)
        // Kleiner als die Fläche wird das Foto nur, wenn der Kringel sonst auch ohne Luft ringsum nicht ganz zu sehen wäre.
        if scale < fill {
            let byTightHeight: CGFloat = max(byHeight, (frame.height - top - 16) / tall)
            scale = min(fill, (frame.width - 2 * edge) / wide, byTightHeight)
        }
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let middleX: CGFloat = labelsRight ? 16 + room.width / 2 : taken + room.width / 2
        let middleY: CGFloat = above + room.height / 2
        let x: CGFloat = shift(middleX - focus.midX * size.width, length: size.width, available: frame.width)
        let y: CGFloat = shift(middleY - focus.midY * size.height, length: size.height, available: frame.height)
        let photo = CGRect(x: x, y: y, width: size.width, height: size.height)
        let ringMin: CGFloat = photo.minX + focus.minX * size.width, ringMax: CGFloat = photo.minX + focus.maxX * size.width
        let hidden: CGFloat = labelsRight ? ringMax - (frame.width - edge - column) : edge + column - ringMin
        return (photo, max(0, hidden))
    }

    /// Ist das Foto größer als die Fläche, bleibt kein Rand frei; ist es kleiner, bleibt es ganz in ihr.
    private static func shift(_ wanted: CGFloat, length: CGFloat, available: CGFloat) -> CGFloat {
        let low: CGFloat = min(0, available - length), high: CGFloat = max(0, available - length)
        return min(max(wanted, low), high)
    }

    private static func bounds(_ points: [CGPoint]) -> CGRect {
        Outline(points: points, aspect: 1).bounds
    }

    /// Mitten der Daten untereinander, ältestes oben: Beim kleinsten Kringel beginnt der Strich in dessen Mitte.
    static func rows(_ boxes: [CGRect], heights: [CGFloat], top: CGFloat, bottom: CGFloat) -> [CGFloat] {
        guard let smallest = boxes.indices.min(by: { boxes[$0].height < boxes[$1].height }) else { return [] }
        let height: CGFloat = heights.max() ?? 0
        let steps: CGFloat = CGFloat(max(1, boxes.count - 1))
        let step: CGFloat = min(40, max(height + 2, (bottom - top - height) / steps))
        let whole: CGFloat = step * CGFloat(boxes.count - 1)
        let wanted: CGFloat = boxes[smallest].midY - step * CGFloat(smallest)
        let low: CGFloat = top + height / 2
        let first: CGFloat = max(low, min(wanted, bottom - height / 2 - whole))
        return boxes.indices.map { first + step * CGFloat($0) }
    }

    /// Wo die Linie diese Höhe schneidet, ganz rechts oder ganz links.
    static func crossing(_ curve: [CGPoint], y: CGFloat, rightmost: Bool) -> CGPoint {
        var hits: [CGFloat] = []
        for index in curve.indices {
            let a: CGPoint = curve[index], b: CGPoint = curve[(index + 1) % curve.count]
            guard min(a.y, b.y) <= y, y <= max(a.y, b.y) else { continue }
            let rise: CGFloat = b.y - a.y
            hits.append(abs(rise) < 0.001 ? a.x : a.x + (b.x - a.x) * (y - a.y) / rise)
        }
        let x: CGFloat? = rightmost ? hits.max() : hits.min()
        return x.map { CGPoint(x: $0, y: y) } ?? curve.first ?? .zero
    }
}

/// Neue Gestaltung: das neueste Foto bis unter die Uhr, darauf die Kringel mit ihren Daten.
struct RingPicture: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    let rings: [DatedRing]
    var top: CGFloat = 0

    /// Auf Fotos in hell und dunkel gleich.
    private static let ink = Color(red: 0.059, green: 0.071, blue: 0.09)

    var body: some View {
        GeometryReader { geo in
            let plan = RingPlan(image: image.size, frame: geo.size, top: top, rings: rings, measure: Self.measure)
            ZStack(alignment: .topLeading) {
                Style.soft
                if !PhotoFit.covers(plan.photo, geo.size) { PhotoBackdrop(image: image, size: geo.size) }
                Image(uiImage: image).resizable()
                    .frame(width: plan.photo.width, height: plan.photo.height)
                    .offset(x: plan.photo.minX, y: plan.photo.minY)
                // Wie bisher: im Dunkeln das ganze Foto etwas dunkler, damit eine weiße Wand nicht blendet.
                if scheme == .dark { Color.black.opacity(0.2) }
                ForEach(plan.marks.indices, id: \.self) { index in line(plan.marks[index].ring, photo: plan.photo) }
                ForEach(plan.marks.indices, id: \.self) { index in mark(plan.marks[index]) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder private func line(_ ring: DatedRing, photo: CGRect) -> some View {
        if ring.isNewest {
            KringelLine(outline: ring.outline, photo: photo, width: 4.5)
        } else {
            OldKringelLine(outline: ring.outline, photo: photo)
        }
    }

    @ViewBuilder private func mark(_ mark: RingPlan.Mark) -> some View {
        if mark.hasLine {
            let path = Path { path in
                path.move(to: mark.anchor)
                path.addLine(to: mark.end)
            }
            path.stroke(Color.white.opacity(0.7), lineWidth: 3.6)
            path.stroke(Self.ink, lineWidth: 1.4)
            Circle().fill(Self.ink)
                .overlay { Circle().stroke(Color.white, lineWidth: 1.5) }
                .frame(width: 9, height: 9)
                .offset(x: mark.anchor.x - 4.5, y: mark.anchor.y - 4.5)
        }
        Text(mark.ring.day)
            .font(.system(.body, weight: mark.ring.isNewest ? .semibold : .medium))
            .foregroundStyle(Self.ink)
            .lineLimit(1).fixedSize()
            .frame(width: mark.label.width, height: mark.label.height)
            .background(Color.white.opacity(0.78), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .offset(x: mark.label.minX, y: mark.label.minY)
    }

    private static func measure(_ ring: DatedRing) -> CGSize {
        let base: CGFloat = UIFont.preferredFont(forTextStyle: .body).pointSize
        let font = UIFont.systemFont(ofSize: base, weight: ring.isNewest ? .semibold : .medium)
        let size: CGSize = (ring.day as NSString).size(withAttributes: [.font: font])
        return CGSize(width: size.width.rounded(.up), height: size.height.rounded(.up))
    }
}
