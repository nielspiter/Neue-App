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

    /// Beim Überblenden sind beide Fotos zugleich zu sehen. Der Kringel muss deshalb schon um den größeren Fleck liegen, solange dieser
    /// sichtbar ist: Wächst der Fleck, geht die Linie dem Foto voraus, sonst folgt sie ihm.
    static func stage(_ amount: Double, growing: Bool) -> (line: Double, photo: Double) {
        let time = growing ? amount : 1 - amount
        let line = min(1, max(0, time / 0.35)), photo = min(1, max(0, (time - 0.25) / 0.65))
        return growing ? (line, photo) : (1 - line, 1 - photo)
    }

    /// Umriss zwischen `self` (0) und `other` (1).
    func blended(to other: Outline, amount: Double) -> Outline {
        if amount <= 0.01 { return self }
        if amount >= 0.99 { return other }
        let count = 36
        let from = radii(count), to = other.radii(count)
        let a = center, b = other.center
        let middle = CGPoint(x: a.x + (b.x - a.x) * amount, y: a.y + (b.y - a.y) * amount)
        // Beginnt wie die gezogenen Kringel links oben, damit das Strichende beim Schieben nicht nach rechts springt.
        let start = count * 5 / 8
        let mixed = (0..<count).map { step -> CGPoint in
            let index = (start + step) % count
            let radius = from[index] * (1 - amount) + to[index] * amount
            let angle = (Double(index) + 0.5) / Double(count) * 2 * .pi
            return CGPoint(x: Double(middle.x) + cos(angle) * radius, y: Double(middle.y) + sin(angle) * radius)
        }
        return Outline(points: mixed, aspect: other.aspect)
    }

    /// Die weiche, geschlossene Linie durch die Punkte, dicht abgetastet und umgerechnet auf die Fläche des Fotos.
    func samples(in photo: CGRect, steps: Int = 8) -> [CGPoint] {
        guard points.count >= 3, steps > 0 else { return [] }
        let real = points.map { CGPoint(x: photo.minX + $0.x * photo.width, y: photo.minY + $0.y * photo.height) }
        func middle(_ a: CGPoint, _ b: CGPoint) -> CGPoint { CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2) }
        var result: [CGPoint] = []
        result.reserveCapacity(real.count * steps)
        for index in real.indices {
            let bend = real[index]
            let from = middle(real[(index + real.count - 1) % real.count], bend)
            let to = middle(bend, real[(index + 1) % real.count])
            for step in 0..<steps {
                let t = CGFloat(step) / CGFloat(steps)
                let a = (1 - t) * (1 - t), b = 2 * t * (1 - t), c = t * t
                result.append(CGPoint(x: a * from.x + b * bend.x + c * to.x, y: a * from.y + b * bend.y + c * to.y))
            }
        }
        return result
    }

    /// Dieselbe Linie als geschlossene Form (zum Ausschneiden und für den gestrichelten Kringel).
    func path(in photo: CGRect) -> Path {
        var path = Path()
        let line = samples(in: photo)
        guard line.count >= 3 else { return path }
        path.addLines(line)
        path.closeSubpath()
        return path
    }
}

/// Der Strich des Kringels: wie mit dem Finger gezogen, mal etwas dicker, mal dünner, am Ende ein Stück über den Anfang hinaus.
enum KringelInk {
    /// - Parameter part: wie weit der Strich schon gezogen ist (0 bis 1).
    static func path(_ curve: [CGPoint], width: CGFloat, part: CGFloat = 1) -> Path {
        var path = Path()
        let count = curve.count
        guard count >= 8 else { return path }
        let over = part >= 1 ? max(2, Int((Double(count) * 0.045).rounded())) : 0
        let total = min(count, Int((CGFloat(count) * max(0, part)).rounded())) + over
        guard total >= 4 else { return path }

        var middle = CGPoint.zero
        for point in curve { middle.x += point.x; middle.y += point.y }
        middle.x /= CGFloat(count); middle.y /= CGFloat(count)

        // Das letzte Stück liegt ein wenig neben dem Anfang.
        let tail = CGFloat(over) * 2.6
        var line: [CGPoint] = []
        line.reserveCapacity(total)
        for index in 0..<total {
            let point = curve[index % count]
            var shift: CGFloat = 0
            if tail > 0 {
                let late = (CGFloat(index) - (CGFloat(total) - tail)) / tail
                if late > 0 { shift = late * late * width * 0.9 }
            }
            let dx = point.x - middle.x, dy = point.y - middle.y
            let length = max(1, (dx * dx + dy * dy).squareRoot())
            line.append(CGPoint(x: point.x + dx / length * shift, y: point.y + dy / length * shift))
        }

        var left: [CGPoint] = [], right: [CGPoint] = []
        for index in 0..<total {
            let a = line[max(0, index - 2)], b = line[min(total - 1, index + 2)]
            let dx = b.x - a.x, dy = b.y - a.y
            let length = max(0.001, (dx * dx + dy * dy).squareRoot())
            let half = halfWidth(at: Double(index) / Double(total - 1), width: width)
            left.append(CGPoint(x: line[index].x - dy / length * half, y: line[index].y + dx / length * half))
            right.append(CGPoint(x: line[index].x + dy / length * half, y: line[index].y - dx / length * half))
        }
        path.addLines(left + right.reversed())
        path.closeSubpath()
        return path
    }

    /// Halbe Strichbreite an der Stelle `t` (0 bis 1): dünn am Anfang und am Ende, dazwischen leicht wechselnd.
    static func halfWidth(at t: Double, width: CGFloat) -> CGFloat {
        let pressure = 0.86 + 0.16 * sin(t * 19 + 1) + 0.10 * sin(t * 43)
        let begin = min(1, 0.55 + t * 18), end = min(1, 0.12 + (1 - t) * 16)
        return width / 2 * CGFloat(pressure * begin * end)
    }
}

/// Ein frei gezogener Kringel um ein Wort, ein Zeichen oder eine Uhrzeit: derselbe Strich wie um den Fleck.
/// Er heißt immer „das hier ist gemeint“ (gewählter Raum, gewählte Antwort, nächste Lüftzeit), nie bloß Schmuck.
struct HandRing: Shape {
    var width: CGFloat = 2.8
    /// 2 = Ellipse; größer = eckiger, damit breite Wörter hineinpassen.
    var fullness: Double = 2.6
    var part: CGFloat = 1

    var animatableData: CGFloat {
        get { part }
        set { part = newValue }
    }

    func path(in rect: CGRect) -> Path { KringelInk.path(Self.samples(in: rect, inset: width, fullness: fullness), width: width, part: part) }

    /// Beginnt links oben und läuft im Uhrzeigersinn, leicht unrund wie von Hand.
    static func samples(in rect: CGRect, inset: CGFloat, fullness: Double) -> [CGPoint] {
        let halfWidth = Double(rect.width / 2 - inset), halfHeight = Double(rect.height / 2 - inset)
        guard halfWidth > 0, halfHeight > 0 else { return [] }
        let count = 160, power = 2 / fullness
        return (0..<count).map { index -> CGPoint in
            let angle = -2.2 + Double(index) / Double(count) * 2 * Double.pi
            let wobble = 0.97 * (1 + 0.018 * sin(angle * 2 + 0.7) + 0.012 * sin(angle * 3))
            let c = cos(angle), s = sin(angle)
            let x = (c < 0 ? -1.0 : 1.0) * pow(abs(c), power) * halfWidth * wobble
            let y = (s < 0 ? -1.0 : 1.0) * pow(abs(s), power) * halfHeight * wobble
            return CGPoint(x: Double(rect.midX) + x, y: Double(rect.midY) + y)
        }
    }
}

/// Wo das Foto in einer Fläche liegt.
enum PhotoFit {
    /// So nah darf ein hoher Kringel dem Rand kommen, damit das Foto die Fläche füllt.
    static let tightest: CGFloat = 4

    /// Reicht das Foto bis an alle Ränder?
    static func covers(_ photo: CGRect, _ frame: CGSize) -> Bool {
        photo.insetBy(dx: -0.5, dy: -0.5).contains(CGRect(origin: .zero, size: frame))
    }

    /// Ganz zu sehen.
    static func fit(image: CGSize, frame: CGSize) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let scale = min(frame.width / image.width, frame.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        return CGRect(x: (frame.width - size.width) / 2, y: (frame.height - size.height) / 2, width: size.width, height: size.height)
    }

    /// Das Foto füllt die Fläche, der Kringel (`focus`, 0 bis 1 im Foto) ist aber immer ganz zu sehen. Ein hoher Kringel nimmt erst die Luft
    /// ringsum in Anspruch; reicht auch das nicht, wird das Foto schmaler als die Fläche, und `PhotoBackdrop` füllt den Rest.
    /// Ein kleiner holt es höchstens auf das `zoom`-Fache heran.
    static func wall(image: CGSize, frame: CGSize, focus: CGRect?, top: CGFloat = 18, bottom: CGFloat = 18, side: CGFloat = 14,
                     zoom: CGFloat = 2) -> CGRect {
        guard image.width > 0, image.height > 0, frame.width > 0, frame.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let fill = max(frame.width / image.width, frame.height / image.height)
        var scale = fill
        var middle = CGPoint(x: 0.5, y: 0.5)
        if let focus, focus.width > 0, focus.height > 0 {
            let room = CGSize(width: max(40, frame.width - 2 * side), height: max(40, frame.height - top - bottom))
            scale = min(room.width / (focus.width * image.width), room.height / (focus.height * image.height), fill * zoom)
            // Passt der Kringel auch auf das randlose Foto ganz, füllt es die Fläche; er rückt dafür näher an den Rand.
            if scale < fill {
                let wide: CGFloat = focus.width * image.width * fill, tall: CGFloat = focus.height * image.height * fill
                if wide <= frame.width - 2 * tightest, tall <= frame.height - 2 * tightest { scale = fill }
            }
            middle = CGPoint(x: focus.midX, y: focus.midY)
        }
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let target = CGPoint(x: frame.width / 2, y: focus == nil ? frame.height / 2 : top + (frame.height - top - bottom) / 2)
        /// Ist das Foto größer als die Fläche, bleibt kein Rand frei; ist es kleiner, bleibt es ganz in ihr.
        func place(_ wanted: CGFloat, _ length: CGFloat, _ available: CGFloat) -> CGFloat {
            min(max(wanted, min(0, available - length)), max(0, available - length))
        }
        return CGRect(x: place(target.x - middle.x * size.width, size.width, frame.width),
                      y: place(target.y - middle.y * size.height, size.height, frame.height),
                      width: size.width, height: size.height)
    }
}

// MARK: - Ansichten

/// Dasselbe Foto, weichgezeichnet und randlos: hinter einem Foto, das für einen hohen Kringel schmaler ist als seine Fläche.
struct PhotoBackdrop: View {
    let image: UIImage
    let size: CGSize

    var body: some View {
        Image(uiImage: image).resizable().scaledToFill()
            .frame(width: size.width, height: size.height)
            .blur(radius: 18, opaque: true)
            .frame(width: size.width, height: size.height)
            .clipped()
            .accessibilityHidden(true)
    }
}

/// Fertig gerechnete Form, unabhängig von der Fläche.
struct FixedPath: Shape {
    let path: Path
    func path(in rect: CGRect) -> Path { path }
}

/// Der Strich als Form; `part` lässt ihn beim Einstieg wie von Hand entstehen.
struct KringelStroke: Shape {
    let outline: Outline
    let photo: CGRect
    var width: CGFloat
    var part: CGFloat = 1

    var animatableData: CGFloat {
        get { part }
        set { part = newValue }
    }

    func path(in rect: CGRect) -> Path { KringelInk.path(outline.samples(in: photo), width: width, part: part) }
}

/// Kreis an der Spitze des Strichs.
struct KringelTip: Shape {
    let outline: Outline
    let photo: CGRect
    let radius: CGFloat
    var part: CGFloat

    var animatableData: CGFloat {
        get { part }
        set { part = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let curve = outline.samples(in: photo)
        guard !curve.isEmpty else { return Path() }
        let tip = curve[min(curve.count - 1, max(0, Int(CGFloat(curve.count) * part) - 1))]
        return Path(ellipseIn: CGRect(x: tip.x - radius, y: tip.y - radius, width: radius * 2, height: radius * 2))
    }
}

/// Der Kringel: Himmelblau. Auf Fotos mit zartem hellem Saum, damit er auch auf dunklen Flecken zu sehen ist.
struct KringelLine: View {
    let outline: Outline
    let photo: CGRect
    var width: CGFloat = 3.4
    var part: CGFloat = 1
    var onPhoto = true

    var body: some View {
        let stroke = KringelStroke(outline: outline, photo: photo, width: width, part: part)
        ZStack {
            if onPhoto { stroke.stroke(Color.white.opacity(0.75), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round)) }
            stroke.fill(Style.kringel)
        }
        .accessibilityHidden(true)
    }
}

/// Der Kringel vom letzten Mal: gestrichelt auf weißem Saum.
struct OldKringelLine: View {
    let outline: Outline
    let photo: CGRect

    var body: some View {
        let path = outline.path(in: photo)
        ZStack {
            path.stroke(Color.white.opacity(0.9), lineWidth: 3.6)
            path.stroke(Style.kringelOld, style: StrokeStyle(lineWidth: 2.2, dash: [7, 4.5]))
        }
        .accessibilityHidden(true)
    }
}

/// Der Zuwachs seit dem letzten Foto: zart blau, was im neuen Kringel liegt, aber nicht im alten.
struct GrowthTint: View {
    let old: Outline
    let now: Outline
    let photo: CGRect

    var body: some View {
        now.path(in: photo).subtracting(old.path(in: photo))
            .fill(Style.kringel.opacity(0.15))
            .accessibilityHidden(true)
    }
}

/// Foto der Wand: randlos, in voller Farbe und mit klarer Unterkante. Den Fleck zeigt allein der Kringel.
/// Liegt der Kringel vom letzten Mal dabei, ist der Zuwachs dazwischen zart blau.
/// Mit `earlier` blendet `amount` (0 bis 1) vom früheren zum neueren Foto und lässt den Kringel mitwachsen.
struct WallPicture: View {
    /// Auf Start und im Vergleich: nur wenig heranholen. So sieht dasselbe Foto auf beiden Seiten gleich groß aus, und ein kleiner Fleck
    /// wirkt nicht so groß wie ein späterer.
    static let seriesZoom: CGFloat = 1.25

    @Environment(\.colorScheme) private var scheme
    let image: UIImage?
    var outline: Outline? = nil
    var old: Outline? = nil
    var earlier: UIImage? = nil
    var amount: Double = 1
    var part: CGFloat = 1
    var lineWidth: CGFloat = 3.4
    var kind: FindingKind = .other
    /// Beim Einstieg: heller Kreis dort, wo der Finger gerade ist.
    var showsFinger = false
    /// So nah holt ein kleiner Fleck das Foto höchstens heran.
    var zoom: CGFloat = 2
    /// Luft über und unter dem Kringel; flache Bilder brauchen weniger.
    var margin: CGFloat = 18

    /// Nur ein Kringel auf einem Foto mit gleichem Seitenverhältnis gehört an dieselbe Stelle der Wand.
    private var comparableOld: Outline? {
        guard let old, let outline, old.isComparable(to: outline) else { return nil }
        return old
    }

    private var focus: CGRect? {
        guard let outline else { return nil }
        guard let comparableOld else { return outline.bounds }
        return outline.bounds.union(comparableOld.bounds)
    }

    /// Umriss zum Stand des Schiebers.
    private var current: Outline? {
        guard let outline, earlier != nil else { return outline }
        guard let comparableOld else { return nil }
        return comparableOld.blended(to: outline, amount: stage.line)
    }

    /// Stand von Linie und Foto zum Schieber; ohne vergleichbaren Kringel blendet nur das Foto über.
    private var stage: (line: Double, photo: Double) {
        guard let comparableOld, let outline else { return (amount, amount) }
        return Outline.stage(amount, growing: outline.share >= comparableOld.share)
    }

    var body: some View {
        GeometryReader { geo in
            if let image {
                let rect = PhotoFit.wall(image: image.size, frame: geo.size, focus: focus, top: margin, bottom: margin, zoom: zoom)
                ZStack(alignment: .topLeading) {
                    Style.soft
                    // Ein hoher Kringel kann das Foto schmaler machen als die Fläche; dann bleibt am Rand kein heller Streifen.
                    if !PhotoFit.covers(rect, geo.size) { PhotoBackdrop(image: image, size: geo.size) }
                    photos(image, rect: rect, frame: geo.size)
                    // Im Dunkeln das ganze Foto gleichmäßig etwas dunkler, damit eine weiße Wand nicht blendet.
                    if scheme == .dark { Color.black.opacity(0.2) }
                    if let comparableOld, let current { GrowthTint(old: comparableOld, now: current, photo: rect) }
                    if let comparableOld { OldKringelLine(outline: comparableOld, photo: rect) }
                    if let current { KringelLine(outline: current, photo: rect, width: lineWidth, part: part) }
                    if showsFinger, let current {
                        KringelTip(outline: current, photo: rect, radius: 23, part: part).fill(Color.white.opacity(0.55))
                        KringelTip(outline: current, photo: rect, radius: 23, part: part).stroke(Color.white, lineWidth: 2)
                        KringelTip(outline: current, photo: rect, radius: lineWidth, part: part).fill(Style.kringel)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            } else {
                ZStack {
                    Style.soft
                    Image(systemName: kind.symbol).font(.system(size: 44)).foregroundStyle(Style.mute)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func photos(_ image: UIImage, rect: CGRect, frame: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            if let earlier {
                // Andere Bildform: Das frühere Foto füllt die Fläche für sich.
                let own = comparableOld != nil ? rect : PhotoFit.wall(image: earlier.size, frame: frame, focus: nil)
                Image(uiImage: earlier).resizable().frame(width: own.width, height: own.height).offset(x: own.minX, y: own.minY)
            }
            Image(uiImage: image).resizable().frame(width: rect.width, height: rect.height).offset(x: rect.minX, y: rect.minY)
                .opacity(earlier == nil ? 1 : stage.photo)
        }
        .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        .clipped()
    }
}

/// Nur das, was im Kringel liegt, ausgeschnitten auf dem Grund der Seite. Ohne Kringel ein kleines Foto mit runden Ecken,
/// ohne Foto nur die Linie.
struct KringelCutout: View {
    let image: UIImage?
    let outline: Outline?
    /// Punkte je Fotohöhe: derselbe Wert für mehrere Fotos macht sie vergleichbar.
    let scale: CGFloat
    /// Kantenlänge des kleinen Fotos, solange kein Kringel da ist.
    var fallback: CGFloat = 56
    var lineWidth: CGFloat = 2.8

    /// Platz für Strich und Überstand.
    static let pad: CGFloat = 6

    /// Größter Maßstab, bei dem jeder dieser Umrisse in die Höhe und Breite passt.
    static func scale(for outlines: [Outline], maxWidth: CGFloat, maxHeight: CGFloat) -> CGFloat {
        let sizes = outlines.map { CGSize(width: $0.bounds.width * CGFloat($0.aspect), height: $0.bounds.height) }
        guard let width = sizes.map(\.width).max(), let height = sizes.map(\.height).max(), width > 0, height > 0 else { return 100 }
        return max(10, min((maxWidth - 2 * pad) / width, (maxHeight - 2 * pad) / height))
    }

    /// Größe eines Ausschnitts samt Rand.
    static func size(_ outline: Outline, scale: CGFloat) -> CGSize {
        CGSize(width: outline.bounds.width * CGFloat(outline.aspect) * scale + 2 * pad, height: outline.bounds.height * scale + 2 * pad)
    }

    var body: some View {
        if let outline {
            let size = Self.size(outline, scale: scale), box = outline.bounds
            let photo = CGRect(x: Self.pad - box.minX * CGFloat(outline.aspect) * scale, y: Self.pad - box.minY * scale,
                               width: CGFloat(outline.aspect) * scale, height: scale)
            ZStack(alignment: .topLeading) {
                if let image {
                    Image(uiImage: image).resizable()
                        .frame(width: photo.width, height: photo.height)
                        .offset(x: photo.minX, y: photo.minY)
                        .frame(width: size.width, height: size.height, alignment: .topLeading)
                        .clipShape(FixedPath(path: outline.path(in: photo)))
                }
                KringelLine(outline: outline, photo: photo, width: lineWidth, onPhoto: false)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .accessibilityHidden(true)
        } else if let image {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: fallback, height: fallback)
                .clipShape(RoundedRectangle(cornerRadius: Style.smallCorner, style: .continuous))
                .accessibilityHidden(true)
        }
    }
}

/// Zeichenerklärung unter dem Foto: gestrichelt = letztes Mal, durchgezogen = jetzt. Bei großer Schrift untereinander.
struct KringelLegend: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var old: String?
    let now: String

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 18))
        layout {
            if let old { item(old, dashed: true) }
            item(now, dashed: false)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func item(_ text: String, dashed: Bool) -> some View {
        HStack(spacing: 8) {
            Line()
                .stroke(dashed ? Style.kringelOld : Style.kringel,
                        style: StrokeStyle(lineWidth: dashed ? 2.6 : 4, lineCap: dashed ? .butt : .round, dash: dashed ? [7, 4.5] : []))
                .frame(width: 30, height: 4)
            Text(text).font(Style.text(15, relativeTo: .subheadline, bold: !dashed)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            return path
        }
    }
}

/// Blatt „Fleck einkreisen“: Foto ganz zu sehen, mit dem Finger einmal um den Fleck fahren. Der frühere Umriss liegt gestrichelt darunter.
struct OutlineSheet: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage
    var earlier: Outline? = nil
    /// Tag des früheren Umrisses, für die Zeichenerklärung.
    var earlierDate: Date? = nil
    var current: Outline? = nil
    var onCancel: () -> Void = {}
    /// `nil` = ohne Umriss weiter.
    let onDone: (Outline?) -> Void

    @State private var stroke: [CGPoint] = []
    @State private var outline: Outline?

    private var aspect: Double { image.size.width > 0 && image.size.height > 0 ? Double(image.size.width / image.size.height) : 1 }

    /// Der alte Umriss hilft nur auf einem Foto mit gleichem Ausschnitt.
    private var guideline: Outline? {
        guard let earlier, earlier.isUsable, earlier.aspect > 0, abs(log(earlier.aspect / aspect)) < 0.1 else { return nil }
        return earlier
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                PageTitle(text: T("outline.title"))
                RoundButton(symbol: "xmark", label: T("common.cancel")) { onCancel(); dismiss() }
            }
            .padding(.horizontal, Style.gutter)
            Text(T("outline.body"))
                .font(Style.text(17)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Style.gutter)
                .padding(.top, 6)
                .padding(.bottom, 16)
            canvas
                .aspectRatio(CGFloat(aspect), contentMode: .fit)
                .frame(maxWidth: .infinity, minHeight: 160)
                .layoutPriority(1)
            VStack(alignment: .leading, spacing: 10) {
                if guideline != nil, let earlierDate {
                    KringelLegend(old: T("outline.legend.old", earlierDate.shortDay), now: T("outline.legend.now"))
                    note(T("outline.compare.hint"))
                } else {
                    note(T("outline.why"))
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 14)
            Spacer(minLength: 14)
            buttons
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, 10)
        }
        .padding(.top, 6)
        // Hier muss das Foto groß genug zum Zeichnen bleiben, ein Rollen würde den Finger stören.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .wandBackground()
        .onAppear { if outline == nil { outline = current } }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Nebeneinander; passen die Wörter nicht, untereinander.
    private var buttons: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { secondary; use }
            VStack(spacing: 8) { use; secondary }
        }
    }

    @ViewBuilder private var secondary: some View {
        if outline == nil {
            Button(T("outline.skip")) { onDone(nil); dismiss() }.buttonStyle(.chalkOutline)
        } else {
            Button(T("outline.again")) { outline = nil; stroke = [] }.buttonStyle(.chalkOutline)
        }
    }

    private var use: some View {
        Button(T("outline.done")) { onDone(outline); dismiss() }
            .buttonStyle(.chalkPrimary)
            .disabled(outline == nil)
    }

    private var canvas: some View {
        GeometryReader { geo in
            let rect = PhotoFit.fit(image: image.size, frame: geo.size)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                if let guideline, let outline { GrowthTint(old: guideline, now: outline, photo: rect) }
                if let guideline { OldKringelLine(outline: guideline, photo: rect) }
                if let outline {
                    KringelLine(outline: outline, photo: rect, width: 4)
                } else if stroke.count > 1 {
                    Path { path in
                        path.addLines(stroke.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) })
                    }
                    .stroke(Style.kringel, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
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
        .accessibilityElement()
        .accessibilityLabel(T("outline.a11y"))
    }
}
