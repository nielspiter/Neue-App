import SwiftUI
import UIKit
import PhotoCore

/// Ein Kringel mit dem Tag des Fotos, auf dem er gezogen wurde. Liegen zwei deckungsgleich, ist es einer mit beiden Tagen.
struct DatedRing: Equatable {
    var outline: Outline
    var day: String
    var isNewest: Bool
    /// Tag des älteren Fotos, dessen Kringel genau hier liegt.
    var sameDay: String?

    var days: [String] { [sameDay, day].compactMap { $0 } }
}

/// Welche Kringel zusammen auf das neueste Foto gehören.
enum RingPick {
    /// Der neueste Kringel und davor der, auf dem das Urteil beruht (`base`, siehe `Spot.strictest`): So passen Satz und Bild zusammen.
    /// Ein Kringel auf anderem Ausschnitt gehört nicht an dieselbe Stelle der Wand und fehlt. Ohne Kringel auf dem neuesten Foto leer.
    /// `isSame`: Auch das Urteil heißt „gleich groß“. Nur dann werden zwei deckungsgleiche Kringel zu einem.
    static func rings(_ timeline: [SpotCheck], base: SpotCheck?, isSame: Bool = false) -> [DatedRing] {
        guard let latest = timeline.last, let now = latest.outline, now.isUsable else { return [] }
        var newest = DatedRing(outline: now, day: ComparePhoto.day(latest), isNewest: true)
        guard let base, base.id != latest.id, let old = base.outline, old.isComparable(to: now) else { return [newest] }
        if isSame, covers(old, now) {
            newest.sameDay = ComparePhoto.day(base)
            return [newest]
        }
        return [DatedRing(outline: old, day: ComparePhoto.day(base), isNewest: false), newest]
    }

    /// Die Linien liegen überall so dicht beieinander, dass man zwei nicht unterscheiden könnte (3 % der Größe des Flecks).
    static func covers(_ old: Outline, _ now: Outline) -> Bool {
        let field = CGRect(x: 0, y: 0, width: now.aspect, height: 1)
        let first: [CGPoint] = old.samples(in: field, steps: 4), second: [CGPoint] = now.samples(in: field, steps: 4)
        guard !first.isEmpty, !second.isEmpty else { return false }
        let box: CGRect = Outline(points: second, aspect: 1).bounds
        let limit: CGFloat = hypot(box.width, box.height) * 0.03
        func isNear(_ line: [CGPoint], _ other: [CGPoint]) -> Bool {
            line.allSatisfy { point in other.contains { hypot($0.x - point.x, $0.y - point.y) <= limit } }
        }
        return isNear(first, second) && isNear(second, first)
    }
}

/// Lage von Foto, Kringeln und Daten: Die Schilder stehen neben dem Fleck; nur wo dafür kein Platz ist, auf der eigenen Linie.
/// Ein Strich führt von jedem Schild zu seinem Kringel.
struct RingPlan {
    /// Lage des ganzen Fotos; es ist meist größer als die Fläche.
    let photo: CGRect
    /// Ein Schild je Kringel, in derselben Reihenfolge.
    let labels: [CGRect]
    /// Je Schild der Strich zu seinem Kringel; `nil`, wenn das Schild schon auf der Linie sitzt.
    let leads: [Lead?]

    struct Lead: Equatable {
        let from: CGPoint
        let to: CGPoint
    }

    static let labelPadding = CGSize(width: 9, height: 4)
    /// Abstand der Schilder voneinander und vom Rand.
    static let gap: CGFloat = 6
    private static let edge: CGFloat = 8
    /// So weit reicht ein Schild über seine Linie.
    private static let overlap: CGFloat = 8
    private static let side: CGFloat = 14
    /// Ein großer Fleck wird höchstens auf das 1,8-Fache herangeholt.
    private static let zoom: CGFloat = 1.8
    /// Ein kleiner bis auf das 2,8-Fache, damit nicht fast nur leere Wand zu sehen ist; er füllt dann höchstens diesen Teil des Platzes.
    private static let closeZoom: CGFloat = 2.8
    private static let closeShare: CGFloat = 0.74
    /// Abstand der Schilder zum Kringel.
    private static let beside: CGFloat = 8

    /// - Parameters:
    ///   - top: Höhe unter Uhr und Akku; dort liegt kein Schild.
    ///   - measure: Größe eines Datums ohne Untergrund.
    init(image: CGSize, frame: CGSize, top: CGFloat, rings: [DatedRing], measure: (DatedRing) -> CGSize) {
        guard !rings.isEmpty, image.width > 0, image.height > 0, frame.width > 0, frame.height > 0 else {
            self.photo = PhotoFit.wall(image: image, frame: frame, focus: nil)
            self.labels = []
            self.leads = []
            return
        }
        let focus: CGRect = rings.dropFirst().reduce(rings[0].outline.bounds) { $0.union($1.outline.bounds) }
        let sizes: [CGSize] = rings.map { ring in
            let text: CGSize = measure(ring)
            return CGSize(width: text.width + 2 * Self.labelPadding.width, height: text.height + 2 * Self.labelPadding.height)
        }
        let widest: CGFloat = sizes.map(\.width).max() ?? 0
        let area: CGRect = Self.place(image: image, frame: frame, top: top, focus: focus, label: widest)
        let curves: [[CGPoint]] = rings.map { $0.outline.samples(in: area) }
        self.photo = area
        let labels: [CGRect] = Self.outside(curves, sizes: sizes, frame: frame, top: top)
            ?? Self.signs(curves, sizes: sizes, frame: frame, top: top)
        self.labels = labels
        self.leads = labels.indices.map { index in
            Self.lead(from: labels[index], to: curves[index], around: labels.indices.filter { $0 != index }.map { labels[$0] })
        }
    }

    /// Der kürzeste Weg vom Rand des Schilds zu seiner Linie, der kein anderes Schild kreuzt.
    static func lead(from label: CGRect, to curve: [CGPoint], around others: [CGRect]) -> Lead? {
        guard !curve.contains(where: { label.contains($0) }) else { return nil }
        var best: (length: CGFloat, lead: Lead)?
        for point in curve {
            let start = CGPoint(x: min(max(point.x, label.minX), label.maxX), y: min(max(point.y, label.minY), label.maxY))
            let length: CGFloat = hypot(point.x - start.x, point.y - start.y)
            if let best, length >= best.length { continue }
            let isFree: Bool = (0...12).allSatisfy { step in
                let share: CGFloat = CGFloat(step) / 12
                let way = CGPoint(x: start.x + (point.x - start.x) * share, y: start.y + (point.y - start.y) * share)
                return !others.contains { $0.contains(way) }
            }
            if isFree { best = (length, Lead(from: start, to: point)) }
        }
        return best?.lead
    }

    /// Foto so, dass alle Kringel ganz und mit Luft unter der Uhr zu sehen sind, etwas links der Mitte: Rechts ist dann Platz für die Schilder.
    private static func place(image: CGSize, frame: CGSize, top: CGFloat, focus: CGRect, label: CGFloat) -> CGRect {
        // Klarer Abstand zur Statusleiste: Auf dem iPhone SE stieß der Kringel sonst fast an die Uhr.
        let above: CGFloat = top + 30, below: CGFloat = 20
        let fill: CGFloat = max(frame.width / image.width, frame.height / image.height)
        let wide: CGFloat = max(0.001, focus.width * image.width), tall: CGFloat = max(0.001, focus.height * image.height)
        let byWidth: CGFloat = max(60, frame.width - 2 * side) / wide
        let byHeight: CGFloat = max(60, frame.height - above - below) / tall
        let close: CGFloat = min(fill * closeZoom, min(byWidth, byHeight) * closeShare)
        var scale: CGFloat = min(byWidth, byHeight, max(fill * zoom, close))
        // Kleiner als die Fläche wird das Foto nur, wenn der Kringel sonst auch ohne Luft ringsum nicht ganz zu sehen wäre.
        if scale < fill {
            let byTightHeight: CGFloat = max(byHeight, (frame.height - top - 16) / tall)
            scale = min(fill, byWidth, byTightHeight)
        }
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let half: CGFloat = wide * scale / 2
        let lowX: CGFloat = side + half
        let highX: CGFloat = max(lowX, frame.width - side - half)
        let besideLabel: CGFloat = frame.width - edge - label - beside - half
        let middleX: CGFloat = min(max(min(frame.width * 0.44, besideLabel), lowX), highX)
        // Ist es eng, geht die Luft oben zuerst weg, nicht die Linie unten.
        let lowest: CGFloat = frame.height - 8 - tall * scale / 2
        let middleY: CGFloat = min(above + (frame.height - above - below) / 2, lowest)
        let x: CGFloat = shift(middleX - focus.midX * size.width, length: size.width, available: frame.width)
        let y: CGFloat = shift(middleY - focus.midY * size.height, length: size.height, available: frame.height)
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }

    /// Ist das Foto größer als die Fläche, bleibt kein Rand frei; ist es kleiner, bleibt es ganz in ihr.
    private static func shift(_ wanted: CGFloat, length: CGFloat, available: CGFloat) -> CGFloat {
        let low: CGFloat = min(0, available - length), high: CGFloat = max(0, available - length)
        return min(max(wanted, low), high)
    }

    // MARK: Schilder

    /// Alle Schilder neben dem Fleck, das neueste zuletzt: rechts, links, darunter oder darüber. `nil`, wenn nirgends Platz ist.
    static func outside(_ curves: [[CGPoint]], sizes: [CGSize], frame: CGSize, top: CGFloat) -> [CGRect]? {
        let points: [CGPoint] = curves.flatMap { $0 }
        guard !points.isEmpty, !sizes.isEmpty else { return nil }
        let field = CGRect(x: edge, y: top + 4, width: max(1, frame.width - 2 * edge), height: max(1, frame.height - top - 4 - edge))
        let box: CGRect = Outline(points: points, aspect: 1).bounds
        for right in [true, false] {
            if let found = column(points, box: box, sizes: sizes, field: field, right: right) { return found }
        }
        let high: CGFloat = sizes.map(\.height).max() ?? 0
        for y in [box.maxY + beside, box.minY - beside - high] {
            if let found = row(y: y, middle: box.midX, sizes: sizes, field: field) { return found }
        }
        return nil
    }

    /// Untereinander neben dem Fleck, jedes so nah, wie die Linien auf seiner Höhe es erlauben.
    private static func column(_ points: [CGPoint], box: CGRect, sizes: [CGSize], field: CGRect, right: Bool) -> [CGRect]? {
        let heights: CGFloat = sizes.map(\.height).reduce(0, +)
        let total: CGFloat = heights + gap * CGFloat(sizes.count - 1)
        guard total <= field.height else { return nil }
        var y: CGFloat = min(max(box.midY - total / 2, field.minY), field.maxY - total)
        var found: [CGRect] = []
        for size in sizes {
            let low: CGFloat = y - beside, high: CGFloat = y + size.height + beside
            let level: [CGFloat] = points.filter { $0.y >= low && $0.y <= high }.map(\.x)
            let x: CGFloat
            if right {
                x = (level.max() ?? box.midX) + beside
            } else {
                x = (level.min() ?? box.midX) - beside - size.width
            }
            let rect = CGRect(x: x, y: y, width: size.width, height: size.height)
            guard field.insetBy(dx: -0.01, dy: -0.01).contains(rect) else { return nil }
            found.append(rect)
            y += size.height + gap
        }
        return found
    }

    /// Nebeneinander unter oder über dem Fleck.
    private static func row(y: CGFloat, middle: CGFloat, sizes: [CGSize], field: CGRect) -> [CGRect]? {
        let widths: CGFloat = sizes.map(\.width).reduce(0, +)
        let total: CGFloat = widths + gap * CGFloat(sizes.count - 1)
        guard total <= field.width else { return nil }
        var x: CGFloat = min(max(middle - total / 2, field.minX), field.maxX - total)
        var found: [CGRect] = []
        for size in sizes {
            let rect = CGRect(x: x, y: y, width: size.width, height: size.height)
            guard field.insetBy(dx: -0.01, dy: -0.01).contains(rect) else { return nil }
            found.append(rect)
            x += size.width + gap
        }
        return found
    }

    /// Ein Schild je Linie, das neueste zuerst: bevorzugt rechts an der Linie, nie über einem anderen Schild und nie aus dem Bild.
    /// Liegen zwei Kringel fast aufeinander, rückt das ältere Schild an eine andere Stelle seiner Linie.
    static func signs(_ curves: [[CGPoint]], sizes: [CGSize], frame: CGSize, top: CGFloat) -> [CGRect] {
        let field = CGRect(x: edge, y: top + 4, width: max(1, frame.width - 2 * edge), height: max(1, frame.height - top - 4 - edge))
        var placed = [CGRect](repeating: .null, count: curves.count)
        for index in curves.indices.reversed() {
            let taken: [CGRect] = placed.filter { !$0.isNull }
            let others: [CGPoint] = curves.indices.filter { $0 != index }.flatMap { curves[$0] }
            let isNewest: Bool = index == curves.count - 1
            let found: CGRect? = spot(on: curves[index], others: others, size: sizes[index], isNewest: isNewest, field: field, taken: taken)
            if let found {
                placed[index] = found
            } else {
                return corners(sizes, field: field)
            }
        }
        return placed
    }

    /// Das beste freie Schild auf dieser Linie; `nil`, wenn überall ein anderes im Weg ist.
    private static func spot(on curve: [CGPoint], others: [CGPoint], size: CGSize, isNewest: Bool, field: CGRect, taken: [CGRect]) -> CGRect? {
        let box: CGRect = Outline(points: curve, aspect: 1).bounds
        let wished = CGPoint(x: box.maxX, y: box.minY + box.height * (isNewest ? 0.7 : 0.45))
        var best: (cost: CGFloat, rect: CGRect)?
        for step in stride(from: 0, to: curve.count, by: 6) {
            let point: CGPoint = curve[step]
            let away: CGFloat = hypot(point.x - wished.x, point.y - wished.y) * 0.6
            for (origin, extra) in origins(point, size) {
                let rect: CGRect = inside(CGRect(origin: origin, size: size), field)
                guard rect.insetBy(dx: -0.5, dy: -0.5).contains(point) else { continue }
                if taken.contains(where: { $0.insetBy(dx: -gap, dy: -gap).intersects(rect) }) { continue }
                let moved: CGFloat = abs(rect.minX - origin.x) + abs(rect.minY - origin.y)
                var cost: CGFloat = extra + away + moved * 3
                // Schon zu teuer: Die Linien müssen nicht mehr gezählt werden.
                if let best, cost >= best.cost { continue }
                cost += CGFloat(others.filter { rect.contains($0) }.count) * 4
                cost += CGFloat(curve.filter { rect.contains($0) }.count)
                if let best, cost >= best.cost { continue }
                best = (cost, rect)
            }
        }
        return best?.rect
    }

    /// Rechts, links, unter und über dem Punkt, mit einem Aufschlag für die weniger guten Seiten.
    private static func origins(_ point: CGPoint, _ size: CGSize) -> [(CGPoint, CGFloat)] {
        let midX: CGFloat = point.x - size.width / 2, midY: CGFloat = point.y - size.height / 2
        return [(CGPoint(x: point.x - overlap, y: midY), 0), (CGPoint(x: point.x - size.width + overlap, y: midY), 25),
                (CGPoint(x: midX, y: point.y - overlap), 30), (CGPoint(x: midX, y: point.y - size.height + overlap), 35)]
    }

    private static func inside(_ rect: CGRect, _ field: CGRect) -> CGRect {
        let x: CGFloat = min(max(rect.minX, field.minX), max(field.minX, field.maxX - rect.width))
        let y: CGFloat = min(max(rect.minY, field.minY), max(field.minY, field.maxY - rect.height))
        return CGRect(x: x, y: y, width: rect.width, height: rect.height)
    }

    /// Ein kleiner Kringel in der Ecke kann keine zwei Schilder tragen: Dann stehen sie rechts, das ältere oben, das neueste unten.
    private static func corners(_ sizes: [CGSize], field: CGRect) -> [CGRect] {
        sizes.indices.map { index in
            let size: CGSize = sizes[index]
            let y: CGFloat = index == sizes.count - 1 ? field.maxY - size.height : field.minY
            return inside(CGRect(x: field.maxX - size.width, y: y, width: size.width, height: size.height), field)
        }
    }
}

/// Neue Gestaltung: das neueste Foto bis unter die Uhr, darauf der Kringel von heute und gestrichelt der letzte Vergleich.
/// Jedes Schild hängt mit einem Strich in der Art seiner Linie an seinem Kringel.
struct RingPicture: View {
    @Environment(\.colorScheme) private var scheme
    /// Nur damit die Schilder neu gemessen werden, wenn sich die Textgröße ändert.
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let rings: [DatedRing]
    var top: CGFloat = 0

    /// Auf Fotos in hell und dunkel gleich.
    private static let ink = Color(red: 0.059, green: 0.071, blue: 0.09)
    private static let oldInk = Color(red: 0.012, green: 0.412, blue: 0.631)

    var body: some View {
        let _ = typeSize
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
                // Die gestrichelte Linie liegt oben: Fast gleiche Kringel verdecken sich sonst.
                ForEach(rings.indices.reversed(), id: \.self) { index in line(rings[index], photo: plan.photo) }
                ForEach(plan.leads.indices, id: \.self) { index in
                    if let lead = plan.leads[index] { leadLine(lead, isNewest: rings[index].isNewest) }
                }
                ForEach(plan.labels.indices, id: \.self) { index in sign(rings[index], at: plan.labels[index]) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder private func line(_ ring: DatedRing, photo: CGRect) -> some View {
        if ring.isNewest {
            KringelLine(outline: ring.outline, photo: photo, width: 5)
        } else {
            let path = ring.outline.path(in: photo)
            path.stroke(Color.white, lineWidth: 5)
            path.stroke(Style.kringelOld, style: StrokeStyle(lineWidth: 3, dash: [8, 5]))
        }
    }

    /// Blau durchgezogen oder gestrichelt wie der Kringel, mit einem Punkt auf ihm.
    @ViewBuilder private func leadLine(_ lead: RingPlan.Lead, isNewest: Bool) -> some View {
        let path = Path { path in
            path.move(to: lead.from)
            path.addLine(to: lead.to)
        }
        let dot = Path(ellipseIn: CGRect(x: lead.to.x - 4.5, y: lead.to.y - 4.5, width: 9, height: 9))
        let tint: Color = isNewest ? Style.kringel : Style.kringelOld
        path.stroke(Color.white, lineWidth: 5)
        path.stroke(tint, style: StrokeStyle(lineWidth: 3, dash: isNewest ? [] : [5, 3]))
        dot.fill(tint)
        dot.stroke(Color.white, lineWidth: 1.5)
    }

    private static func text(_ ring: DatedRing) -> String { ring.days.joined(separator: "\n") }

    private func sign(_ ring: DatedRing, at rect: CGRect) -> some View {
        Text(Self.text(ring))
            .font(.system(size: Self.font.pointSize, weight: .semibold))
            .foregroundStyle(ring.isNewest ? Self.ink : Self.oldInk)
            .multilineTextAlignment(.center)
            .fixedSize()
            .frame(width: rect.width, height: rect.height)
            .background(ring.isNewest ? Style.kringel : Color.white, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            // Gestrichelt wie die Linie, zu der es gehört.
            .overlay {
                if !ring.isNewest {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(Style.kringelOld, style: StrokeStyle(lineWidth: 1.5, dash: [5, 3]))
                }
            }
            .offset(x: rect.minX, y: rect.minY)
    }

    /// Wächst mit der Textgröße, aber nur bis 23 Punkt: Größere Schilder verdeckten den Fleck. VoiceOver liest die Tage am Foto vor.
    private static var font: UIFont {
        let size: CGFloat = min(23, UIFont.preferredFont(forTextStyle: .body).pointSize)
        return UIFont.systemFont(ofSize: size, weight: .semibold)
    }

    private static func measure(_ ring: DatedRing) -> CGSize {
        let size: CGSize = (text(ring) as NSString).size(withAttributes: [.font: font])
        return CGSize(width: (size.width * 1.06).rounded(.up), height: size.height.rounded(.up))
    }
}
