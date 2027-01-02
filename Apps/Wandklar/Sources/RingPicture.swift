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
    /// Der neueste Kringel und davor der, auf dem das Urteil beruht (`base`, siehe `Spot.strictest`): So passen Satz und Bild zusammen.
    /// Ein Kringel auf anderem Ausschnitt gehört nicht an dieselbe Stelle der Wand und fehlt. Ohne Kringel auf dem neuesten Foto leer.
    /// `isSame`: Das Urteil heißt „gleich groß“. Dann sagt ein Kringel alles; zwei verschobene Linien sähen nach einem Unterschied aus.
    static func rings(_ timeline: [SpotCheck], base: SpotCheck?, isSame: Bool = false) -> [DatedRing] {
        guard let latest = timeline.last, let now = latest.outline, now.isUsable else { return [] }
        let newest = DatedRing(outline: now, day: ComparePhoto.day(latest), isNewest: true)
        guard !isSame, let base, base.id != latest.id, let old = base.outline, old.isComparable(to: now) else { return [newest] }
        return [DatedRing(outline: old, day: ComparePhoto.day(base), isNewest: false), newest]
    }
}

/// Lage des Fotos: Alle Kringel sind ganz und groß zu sehen, mit Luft unter der Uhr. Liegen zwei darauf, hat jeder ein Schild mit seinem
/// Tag: außen neben dem Fleck, mit einem kurzen Strich zur eigenen Linie, der nie quer über den Fleck läuft.
struct RingPlan {
    /// Lage des ganzen Fotos; es ist meist größer als die Fläche.
    let photo: CGRect
    /// Je Kringel ein Schild, in derselben Reihenfolge; leer bei nur einem. `nil`, wenn nirgends Platz ist (der Satz darunter nennt den Tag).
    let signs: [Sign?]

    struct Sign: Equatable {
        let rect: CGRect
        let fontSize: CGFloat
        /// Der Strich zur Linie; `nil`, wenn das Schild auf ihr sitzt.
        let lead: Lead?
    }

    struct Lead: Equatable {
        let from: CGPoint
        let to: CGPoint
    }

    /// Abstand der Schilder voneinander und vom Rand.
    static let gap: CGFloat = 6
    static let edge: CGFloat = 8
    /// Abstand eines Schilds zu allen Linien.
    private static let clear: CGFloat = 4
    /// So weit darf der Strich eines inneren Kringels durch den äußeren laufen: nur über dessen Saum.
    static let rim: CGFloat = 26

    private static let side: CGFloat = 14
    /// Ein großer Fleck wird höchstens auf das 1,8-Fache herangeholt.
    private static let zoom: CGFloat = 1.8
    /// Ein kleiner bis auf das 2,8-Fache, damit nicht fast nur leere Wand zu sehen ist; er füllt dann höchstens diesen Teil des Platzes.
    private static let closeZoom: CGFloat = 2.8
    private static let closeShare: CGFloat = 0.74

    /// - Parameters:
    ///   - top: Höhe unter Uhr und Akku; dort liegt kein Schild.
    ///   - fonts: Schriftgrößen der Schilder, die größte zuerst. Die erste, mit der alle neben dem Fleck Platz haben, gilt.
    ///   - measure: Größe eines Schilds in dieser Schrift.
    init(image: CGSize, frame: CGSize, top: CGFloat, rings: [DatedRing], fonts: [CGFloat] = [],
         measure: (DatedRing, CGFloat) -> CGSize = { _, _ in .zero }) {
        guard !rings.isEmpty, image.width > 0, image.height > 0, frame.width > 0, frame.height > 0 else {
            self.photo = PhotoFit.wall(image: image, frame: frame, focus: nil)
            self.signs = []
            return
        }
        let focus: CGRect = rings.dropFirst().reduce(rings[0].outline.bounds) { $0.union($1.outline.bounds) }
        let isCompared: Bool = rings.count > 1
        var widest: CGFloat = 0
        if isCompared, let font = fonts.first {
            for ring in rings { widest = max(widest, measure(ring, font).width) }
        }
        let area: CGRect = Self.place(image: image, frame: frame, top: top, focus: focus, label: widest)
        self.photo = area
        guard isCompared, !fonts.isEmpty else {
            self.signs = []
            return
        }
        let curves: [[CGPoint]] = rings.map { $0.outline.samples(in: area, steps: 4) }
        let field = CGRect(x: Self.edge, y: top + 4, width: max(1, frame.width - 2 * Self.edge), height: max(1, frame.height - top - 4 - Self.edge))
        // Der innere Kringel zuerst: Für ihn gibt es weniger Plätze.
        let order: [Int] = rings.indices.sorted { rings[$0].outline.share < rings[$1].outline.share }
        var found: [Sign?] = []
        for font in fonts {
            let sizes: [CGSize] = rings.map { measure($0, font) }
            found = Self.signs(curves, sizes: sizes, font: font, field: field, order: order, onLine: false)
            if found.allSatisfy({ $0 != nil }) { break }
        }
        if found.contains(where: { $0 == nil }), let font = fonts.last {
            let sizes: [CGSize] = rings.map { measure($0, font) }
            found = Self.signs(curves, sizes: sizes, font: font, field: field, order: order, onLine: true)
        }
        self.signs = found
    }

    // MARK: Schilder

    private static func signs(_ curves: [[CGPoint]], sizes: [CGSize], font: CGFloat, field: CGRect, order: [Int], onLine: Bool) -> [Sign?] {
        var result = [Sign?](repeating: nil, count: curves.count)
        for index in order {
            let taken: [CGRect] = result.compactMap { $0?.rect }
            var sign: Sign? = beside(index, curves: curves, size: sizes[index], font: font, field: field, taken: taken)
            if sign == nil, onLine { sign = onOwnLine(curves[index], size: sizes[index], font: font, field: field, taken: taken) }
            result[index] = sign
        }
        return result
    }

    /// Das nächste freie Schild außerhalb aller Kringel. Sein Strich kreuzt keine andere Fläche als den Saum des äußeren Kringels.
    private static func beside(_ index: Int, curves: [[CGPoint]], size: CGSize, font: CGFloat, field: CGRect, taken: [CGRect]) -> Sign? {
        let own: [CGPoint] = curves[index]
        let lines: [CGPoint] = curves.flatMap { $0 }
        var best: (cost: CGFloat, sign: Sign)?
        for step in stride(from: 0, to: own.count, by: 3) {
            let point: CGPoint = own[step]
            for rect in around(point, size: size) where field.contains(rect) {
                let start = CGPoint(x: min(max(point.x, rect.minX), rect.maxX), y: min(max(point.y, rect.minY), rect.maxY))
                let length: CGFloat = hypot(start.x - point.x, start.y - point.y)
                // Schilder dicht beieinander verwechselt man leichter.
                let crowd: CGFloat = taken.map { max(0, 140 - hypot($0.midX - rect.midX, $0.midY - rect.midY)) * 0.1 }.max() ?? 0
                var cost: CGFloat = length + crowd
                if let best, cost >= best.cost { continue }
                if taken.contains(where: { $0.insetBy(dx: -gap, dy: -gap).intersects(rect) }) { continue }
                let wide: CGRect = rect.insetBy(dx: -clear, dy: -clear)
                if lines.contains(where: { wide.contains($0) }) { continue }
                let middle = CGPoint(x: rect.midX, y: rect.midY)
                if curves.contains(where: { isInside(middle, $0) }) { continue }
                let crossed: CGFloat = lengthInside(from: point, to: start, own: own, curves: curves)
                if crossed > rim { continue }
                cost += crossed
                if let best, cost >= best.cost { continue }
                best = (cost, Sign(rect: rect, fontSize: font, lead: Lead(from: start, to: point)))
            }
        }
        return best?.sign
    }

    /// Rundum in acht Richtungen und je vier Abständen.
    private static func around(_ point: CGPoint, size: CGSize) -> [CGRect] {
        let steps: [CGFloat] = [-1, -0.5, 0, 0.5, 1]
        var found: [CGRect] = []
        for dx in steps {
            for dy in steps where max(abs(dx), abs(dy)) == 1 {
                for away in [CGFloat(8), 16, 26, 36] {
                    let x: CGFloat = point.x + dx * (away + size.width / 2) - size.width / 2
                    let y: CGFloat = point.y + dy * (away + size.height / 2) - size.height / 2
                    found.append(CGRect(x: x, y: y, width: size.width, height: size.height))
                }
            }
        }
        return found
    }

    /// Liegt ein Kringel rundum tief im anderen, sitzt sein Schild unten auf der eigenen Linie, ohne Strich.
    private static func onOwnLine(_ own: [CGPoint], size: CGSize, font: CGFloat, field: CGRect, taken: [CGRect]) -> Sign? {
        let lowFirst: [CGPoint] = own.sorted { $0.y > $1.y }
        for point in lowFirst {
            let rect = CGRect(x: point.x - size.width / 2, y: point.y - 6, width: size.width, height: size.height)
            guard field.contains(rect), !taken.contains(where: { $0.insetBy(dx: -gap, dy: -gap).intersects(rect) }) else { continue }
            return Sign(rect: rect, fontSize: font, lead: nil)
        }
        return nil
    }

    /// Länge des Wegs innerhalb irgendeines Kringels; durch den eigenen darf er gar nicht.
    static func lengthInside(from: CGPoint, to: CGPoint, own: [CGPoint], curves: [[CGPoint]]) -> CGFloat {
        let length: CGFloat = hypot(to.x - from.x, to.y - from.y)
        let count: Int = max(2, Int(length / 2))
        var inside = 0
        for step in 1...count {
            let share: CGFloat = CGFloat(step) / CGFloat(count)
            let way = CGPoint(x: from.x + (to.x - from.x) * share, y: from.y + (to.y - from.y) * share)
            if step > 1, isInside(way, own) { return .infinity }
            if curves.contains(where: { isInside(way, $0) }) { inside += 1 }
        }
        return length * CGFloat(inside) / CGFloat(count)
    }

    static func isInside(_ point: CGPoint, _ curve: [CGPoint]) -> Bool {
        guard var last = curve.last else { return false }
        var inside = false
        for next in curve {
            if (last.y > point.y) != (next.y > point.y) {
                let share: CGFloat = (point.y - last.y) / (next.y - last.y)
                if point.x < last.x + (next.x - last.x) * share { inside.toggle() }
            }
            last = next
        }
        return inside
    }

    // MARK: Foto

    /// Foto so, dass alle Kringel ganz und mit Luft unter der Uhr zu sehen sind, in der Mitte der Fläche. Mit Schildern
    /// (`label`: Breite des breitesten) rückt der Fleck so weit nach rechts, dass links eines Platz hat.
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
        let besideLabel: CGFloat = label > 0 ? edge + label + 12 + half : 0
        let middleX: CGFloat = min(max(frame.width / 2, lowX, besideLabel), highX)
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
}

/// Neue Gestaltung: das neueste Foto bis unter die Uhr, darauf der Kringel von heute und gestrichelt der letzte Vergleich.
/// Nur beim Vergleich steht an jedem Kringel sein Tag; ein einzelner braucht kein Schild.
struct RingPicture: View {
    @Environment(\.colorScheme) private var scheme
    /// Auch damit die Schilder neu gemessen werden, wenn sich die Textgröße ändert.
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let rings: [DatedRing]
    var top: CGFloat = 0

    /// Auf Fotos in hell und dunkel gleich.
    private static let ink = Color(red: 0.059, green: 0.071, blue: 0.09)
    private static let oldInk = Color(red: 0.012, green: 0.412, blue: 0.631)

    var body: some View {
        GeometryReader { geo in
            let plan = RingPlan(image: image.size, frame: geo.size, top: top, rings: rings,
                                fonts: Self.fonts(height: geo.size.height, isLarge: typeSize.isAccessibilitySize), measure: Self.measure)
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
                ForEach(plan.signs.indices, id: \.self) { index in
                    if let sign = plan.signs[index] { label(rings[index], sign: sign) }
                }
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

    /// Gestrichelter Kringel: weißes, gestricheltes Schild. Neuester: blaues. Ein Punkt sitzt auf der eigenen Linie.
    @ViewBuilder private func label(_ ring: DatedRing, sign: RingPlan.Sign) -> some View {
        let tint: Color = ring.isNewest ? Style.kringel : Style.kringelOld
        if let lead = sign.lead {
            let path = Path { path in
                path.move(to: lead.from)
                path.addLine(to: lead.to)
            }
            let dot = Path(ellipseIn: CGRect(x: lead.to.x - 4.5, y: lead.to.y - 4.5, width: 9, height: 9))
            path.stroke(Color.white, lineWidth: 5)
            path.stroke(tint, lineWidth: 3)
            dot.fill(tint)
            dot.stroke(Color.white, lineWidth: 1.5)
        }
        let shape = RoundedRectangle(cornerRadius: 9, style: .continuous)
        Text(ring.day)
            .font(.system(size: sign.fontSize, weight: .semibold))
            .foregroundStyle(ring.isNewest ? Self.ink : Self.oldInk)
            .fixedSize()
            .frame(width: sign.rect.width, height: sign.rect.height)
            .background(ring.isNewest ? Style.kringel : Color.white, in: shape)
            .overlay {
                if !ring.isNewest { shape.strokeBorder(Style.kringelOld, style: StrokeStyle(lineWidth: 1.5, dash: [5, 3])) }
            }
            .offset(x: sign.rect.minX, y: sign.rect.minY)
    }

    /// Wächst mit der Textgröße bis 23 Punkt; ist neben dem Fleck zu wenig Platz, geht es hinunter bis 13. VoiceOver liest die Tage vor.
    /// Auf einem niedrigen Foto (iPhone SE) gleich 13: Sonst sind die Schilder fast so groß wie der Kringel.
    static func fonts(height: CGFloat, isLarge: Bool) -> [CGFloat] {
        if height < 300, !isLarge { return [13] }
        let wished: CGFloat = min(23, max(15, UIFont.preferredFont(forTextStyle: .body).pointSize))
        let smaller: [CGFloat] = [17, 15, 13]
        return [wished] + smaller.filter { $0 < wished }
    }

    static func measure(_ ring: DatedRing, size: CGFloat) -> CGSize {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let text: CGSize = (ring.day as NSString).size(withAttributes: [.font: font])
        let isSmall: Bool = size < 15
        return CGSize(width: (text.width * 1.06).rounded(.up) + (isSmall ? 12 : 16), height: text.height.rounded(.up) + (isSmall ? 6 : 8))
    }
}
