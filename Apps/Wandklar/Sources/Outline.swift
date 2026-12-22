import SwiftUI
import PhotoCore

/// Der Kringel: Umriss des Flecks, den der Nutzer selbst mit dem Finger um die Stelle zieht.
/// Punkte liegen zwischen 0 und 1 im Foto (links oben ist 0/0). Die App erkennt den Rand nicht selbst und behauptet das auch nicht.
struct Outline: Equatable {
    var points: [CGPoint]
    /// Breite geteilt durch Höhe des Fotos, auf dem gezeichnet wurde.
    var aspect: Double

    /// Anteil der Bildfläche, den der Umriss einschließt (0 bis 1).
    var share: Double {
        guard points.count >= 3 else { return 0 }
        var sum = 0.0
        for index in points.indices {
            let a = points[index], b = points[(index + 1) % points.count]
            sum += Double(a.x * b.y - b.x * a.y)
        }
        return abs(sum) / 2
    }

    var center: CGPoint {
        guard !points.isEmpty else { return CGPoint(x: 0.5, y: 0.5) }
        let box = bounds
        return CGPoint(x: box.midX, y: box.midY)
    }

    var bounds: CGRect {
        guard let first = points.first else { return .zero }
        var minX = first.x, maxX = first.x, minY = first.y, maxY = first.y
        for point in points {
            minX = min(minX, point.x); maxX = max(maxX, point.x)
            minY = min(minY, point.y); maxY = max(maxY, point.y)
        }
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    /// Zu wenige Punkte oder ein Tupfer sind kein Umriss.
    var isUsable: Bool { points.count >= 6 && share >= 0.0005 }

    /// Nur Umrisse auf Fotos mit gleichem Seitenverhältnis sind vergleichbar (sonst ist es ein anderer Ausschnitt).
    func isComparable(to other: Outline) -> Bool {
        guard isUsable, other.isUsable, aspect > 0, other.aspect > 0 else { return false }
        return abs(log(aspect / other.aspect)) < 0.1
    }

    /// Aus einem Fingerstrich: gleichmäßig verteilte Punkte, höchstens `limit`.
    static func fromStroke(_ stroke: [CGPoint], aspect: Double, limit: Int = 48) -> Outline? {
        guard stroke.count >= 6 else { return nil }
        let step = max(1.0, Double(stroke.count) / Double(limit))
        var picked: [CGPoint] = []
        var position = 0.0
        while Int(position) < stroke.count {
            let point = stroke[Int(position)]
            picked.append(CGPoint(x: min(max(point.x, 0), 1), y: min(max(point.y, 0), 1)))
            position += step
        }
        let outline = Outline(points: picked, aspect: aspect)
        return outline.isUsable ? outline : nil
    }

    // MARK: Speichern als kurzer Text

    /// „0.7500|0.1200,0.3000;…“, unabhängig von Sprache und Region.
    var encoded: String {
        let posix = Locale(identifier: "en_US_POSIX")
        func text(_ value: Double) -> String { String(format: "%.4f", locale: posix, value) }
        return text(aspect) + "|" + points.map { text(Double($0.x)) + "," + text(Double($0.y)) }.joined(separator: ";")
    }

    init(points: [CGPoint], aspect: Double) {
        self.points = points
        self.aspect = aspect
    }

    init?(encoded: String?) {
        guard let encoded else { return nil }
        let halves = encoded.split(separator: "|", maxSplits: 1)
        guard halves.count == 2, let aspect = Double(halves[0]) else { return nil }
        let points = halves[1].split(separator: ";").compactMap { pair -> CGPoint? in
            let numbers = pair.split(separator: ",").compactMap { Double($0) }
            return numbers.count == 2 ? CGPoint(x: numbers[0], y: numbers[1]) : nil
        }
        self.init(points: points, aspect: aspect)
        guard isUsable else { return nil }
    }

    // MARK: Zwischenstufen für den Schieber

    /// Abstand vom Mittelpunkt in gleichmäßigen Winkeln (für weiche Übergänge zwischen zwei Umrissen).
    private func radii(_ count: Int) -> [Double] {
        let middle = center
        var sums = [Double](repeating: 0, count: count)
        for point in points {
            let dx = Double(point.x - middle.x), dy = Double(point.y - middle.y)
            let turn = (atan2(dy, dx) / (2 * .pi) + 1).truncatingRemainder(dividingBy: 1)
            let slot = Int(turn * Double(count)) % count
            sums[slot] = max(sums[slot], (dx * dx + dy * dy).squareRoot())
        }
        guard let start = sums.firstIndex(where: { $0 > 0 }) else { return sums }
        // Leere Winkel zwischen den Nachbarn auffüllen.
        var filled = sums
        var last = start
        for offset in 1...count {
            let index = (start + offset) % count
            guard sums[index] > 0 else { continue }
            let gap = offset - ((last - start + count) % count)
            if gap > 1 {
                for inner in 1..<gap {
                    let share = Double(inner) / Double(gap)
                    filled[(last + inner) % count] = sums[last] * (1 - share) + sums[index] * share
                }
            }
            last = index
        }
        return filled
    }

    /// Umriss zwischen `self` (0) und `other` (1).
    func blended(to other: Outline, amount: Double) -> Outline {
        if amount <= 0.01 { return self }
        if amount >= 0.99 { return other }
        let count = 36
        let from = radii(count), to = other.radii(count)
        let a = center, b = other.center
        let middle = CGPoint(x: a.x + (b.x - a.x) * amount, y: a.y + (b.y - a.y) * amount)
        let mixed = (0..<count).map { index -> CGPoint in
            let radius = from[index] * (1 - amount) + to[index] * amount
            let angle = (Double(index) + 0.5) / Double(count) * 2 * .pi
            return CGPoint(x: Double(middle.x) + cos(angle) * radius, y: Double(middle.y) + sin(angle) * radius)
        }
        return Outline(points: mixed, aspect: other.aspect)
    }

    /// Weiche, geschlossene Linie durch die Punkte, umgerechnet auf die Fläche des Fotos.
    func path(in photo: CGRect) -> Path {
        var path = Path()
        guard points.count >= 3 else { return path }
        let real = points.map { CGPoint(x: photo.minX + $0.x * photo.width, y: photo.minY + $0.y * photo.height) }
        func middle(_ a: CGPoint, _ b: CGPoint) -> CGPoint { CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2) }
        path.move(to: middle(real[real.count - 1], real[0]))
        for index in real.indices {
            path.addQuadCurve(to: middle(real[index], real[(index + 1) % real.count]), control: real[index])
        }
        path.closeSubpath()
        return path
    }
}

/// Wo das Foto in einer Fläche liegt, die es ganz füllt. Der Ausschnitt rückt so, dass der Umriss sichtbar bleibt.
enum PhotoFit {
    static func fill(image: CGSize, frame: CGSize, focus: CGPoint = CGPoint(x: 0.5, y: 0.5)) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let scale = max(frame.width / image.width, frame.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let x = min(0, max(frame.width - size.width, frame.width / 2 - focus.x * size.width))
        let y = min(0, max(frame.height - size.height, frame.height / 2 - focus.y * size.height))
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }

    static func fit(image: CGSize, frame: CGSize) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let scale = min(frame.width / image.width, frame.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        return CGRect(x: (frame.width - size.width) / 2, y: (frame.height - size.height) / 2, width: size.width, height: size.height)
    }
}

// MARK: - Ansichten

/// Foto einer Stelle, das seine Fläche füllt, mit dem selbst gezogenen Umriss. Ohne Umriss bleibt es ein schlichtes Foto.
struct KringelPhoto: View {
    let image: UIImage?
    var outline: Outline? = nil
    var kind: FindingKind = .other
    var lineWidth: CGFloat = 3

    var body: some View {
        GeometryReader { geo in
            if let image {
                let rect = PhotoFit.fill(image: image.size, frame: geo.size, focus: outline?.center ?? CGPoint(x: 0.5, y: 0.5))
                ZStack(alignment: .topLeading) {
                    Image(uiImage: image).resizable()
                        .frame(width: rect.width, height: rect.height)
                        .offset(x: rect.minX, y: rect.minY)
                    if let outline {
                        KringelLine(path: outline.path(in: rect), lineWidth: lineWidth)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .clipped()
            } else {
                ZStack {
                    Rectangle().fill(Style.soft)
                    Image(systemName: kind.symbol)
                        .font(.system(size: min(geo.size.width, geo.size.height) * 0.32))
                        .foregroundStyle(Style.mute)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Die Linie des Kringels: Himmelblau, darunter ein zarter heller Saum, damit sie auf dunklen Flecken sichtbar bleibt.
struct KringelLine: View {
    let path: Path
    var lineWidth: CGFloat = 3
    var dashed = false

    var body: some View {
        let style = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round, dash: dashed ? [7, 6] : [])
        ZStack {
            path.stroke(Color.white.opacity(0.55), style: StrokeStyle(lineWidth: lineWidth + 2, lineCap: .round, lineJoin: .round, dash: dashed ? [7, 6] : []))
            path.stroke(Style.kringel, style: style)
        }
    }
}

/// Blatt „Fleck einkreisen“: Foto ganz zu sehen, mit dem Finger einmal um den Fleck fahren. Der frühere Umriss liegt gestrichelt darunter.
struct OutlineSheet: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage
    var earlier: Outline? = nil
    var skipTitle: String? = nil
    var current: Outline? = nil
    var onCancel: () -> Void = {}
    /// `nil` = ohne Umriss weiter.
    let onDone: (Outline?) -> Void

    @State private var stroke: [CGPoint] = []
    @State private var outline: Outline?

    private var aspect: Double { image.size.height > 0 ? Double(image.size.width / image.size.height) : 1 }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("outline.title"))
                    .font(Style.display(28, relativeTo: .title)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(earlier == nil ? T("outline.body") : T("outline.body.earlier"))
                    .font(Style.text()).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                canvas
                Button(T("outline.done")) { onDone(outline); dismiss() }
                    .buttonStyle(.chalkPrimary)
                    .disabled(outline == nil)
                Button(skipTitle ?? T("outline.skip")) { onDone(nil); dismiss() }
                    .buttonStyle(.chalkOutline)
            }
            .padding(Style.gutter)
            .wandBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { onCancel(); dismiss() } }
                ToolbarItem(placement: .primaryAction) {
                    if outline != nil { Button(T("outline.again")) { outline = nil; stroke = [] } }
                }
            }
            .onAppear { if outline == nil { outline = current } }
        }
    }

    private var canvas: some View {
        GeometryReader { geo in
            let rect = PhotoFit.fit(image: image.size, frame: geo.size)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: rect.width, height: rect.height)
                    .clipShape(RoundedRectangle(cornerRadius: Style.smallCorner, style: .continuous))
                    .offset(x: rect.minX, y: rect.minY)
                if let earlier, earlier.isUsable {
                    KringelLine(path: earlier.path(in: rect), lineWidth: 2, dashed: true)
                }
                if let outline {
                    KringelLine(path: outline.path(in: rect))
                } else if stroke.count > 1 {
                    Path { path in
                        path.addLines(stroke.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) })
                    }
                    .stroke(Style.kringel, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 2)
                    .onChanged { value in
                        if outline != nil { outline = nil; stroke = [] }
                        guard rect.width > 0, rect.height > 0 else { return }
                        stroke.append(CGPoint(x: (value.location.x - rect.minX) / rect.width, y: (value.location.y - rect.minY) / rect.height))
                    }
                    .onEnded { _ in
                        outline = Outline.fromStroke(stroke, aspect: aspect)
                        stroke = []
                        if outline != nil { Haptics.success() }
                    }
            )
        }
        .frame(minHeight: 220)
        .accessibilityElement()
        .accessibilityLabel(T("outline.a11y"))
    }
}
