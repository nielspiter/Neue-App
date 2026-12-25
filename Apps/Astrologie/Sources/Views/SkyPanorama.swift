import SwiftUI

/// Womit ein Himmelskörper gerade zu sehen ist, vorsichtig geschätzt aus Höhe, Tageslicht und Helligkeit.
enum Sight: String, CaseIterable {
    /// Mit bloßem Auge; nur mit Fernglas; nur mit Fernrohr.
    case naked, binoculars, telescope
    /// Der Himmel ist zu hell; er steht zu tief; der Mond ist zu dünn; die Sonne selbst (nie hineinsehen).
    case bright, low, thin, sun

    var isNaked: Bool { self == .naked }

    init(_ body: Planet, altitude: Double, sunAltitude: Double, moonLit: Double) {
        switch body {
        case .sun: self = .sun
        case .moon: self = moonLit < 0.03 ? .thin : .naked
        default:
            // Venus und Jupiter sind schon kurz nach Sonnenuntergang zu finden, schwache Planeten erst in der Nacht.
            let bright: Bool = body == .venus || body == .jupiter
            let faint: Bool = body == .uranus || body == .neptune || body == .pluto
            if sunAltitude > (bright ? -3 : (faint ? -12 : -6)) {
                self = .bright
            } else if altitude < 5 {
                self = .low
            } else if faint {
                self = body == .uranus ? .binoculars : .telescope
            } else {
                self = .naked
            }
        }
    }

    var text: String { T("sight.\(rawValue)") }
}

/// Plätze auf dem Himmelsbild, ohne Oberfläche und darum prüfbar: Die Höhe über der Linie ist die gerechnete Höhe, der Platz von links
/// nach rechts die Himmelsrichtung.
struct PanoramaLayout {
    /// So viele Grad der Himmelsrichtung zeigt das Bild.
    static let window = 172.0
    let size: CGSize
    /// Himmelsrichtung in der Mitte des Bilds.
    let middle: Double
    let perDegree: CGFloat
    let rows: [SkyRow]

    /// Über dem höchsten Körper bleibt Platz für seine Scheibe.
    static let headroom: CGFloat = 34

    init(rows all: [SkyRow], size: CGSize, isSouthern: Bool, isNaked: (Planet) -> Bool) {
        self.size = size
        let up = all.filter(\.isUp)
        let highest = max(45, up.map(\.pos.altitude).max() ?? 45)
        perDegree = min(5, (size.height - Self.headroom) / CGFloat(highest))
        let center = Self.center(up, home: isSouthern ? 0 : 180, isNaked: isNaked)
        middle = center
        rows = up.filter { abs(Self.turn($0.pos.azimuth, from: center)) <= Self.window / 2 - 6 }
    }

    /// Kürzester Weg von einer Richtung zur anderen, −180…180, nach rechts positiv.
    static func turn(_ azimuth: Double, from center: Double) -> Double {
        let d = Ephemeris.norm(azimuth - center)
        return d > 180 ? d - 360 : d
    }

    /// Die Blickrichtung, in der am meisten zu sehen ist, das Sichtbare möglichst in der Mitte; ohne Körper nach Süden (südlich des
    /// Äquators nach Norden).
    private static func center(_ up: [SkyRow], home: Double, isNaked: (Planet) -> Bool) -> Double {
        guard !up.isEmpty else { return home }
        let items = up.map { (azimuth: $0.pos.azimuth, weight: isNaked($0.body) || $0.body == .sun ? 3.0 : 1.0) }
        var best = home, bestScore = -Double.infinity
        for step in 0..<180 {
            let candidate = Double(step) * 2
            var score = 0.0, farthest = 0.0
            for item in items {
                let away = abs(turn(item.azimuth, from: candidate))
                if away <= window / 2 - 16 {
                    score += item.weight
                    farthest = max(farthest, away)
                }
            }
            score -= farthest / 1000 + abs(turn(candidate, from: home)) / 1_000_000
            if score > bestScore { best = candidate; bestScore = score }
        }
        return best
    }

    func x(_ azimuth: Double) -> CGFloat {
        size.width / 2 + CGFloat(Self.turn(azimuth, from: middle) / Self.window) * size.width
    }

    /// Unterkante des Bilds ist der Horizont.
    func y(_ altitude: Double) -> CGFloat { size.height - CGFloat(max(0, altitude)) * perDegree }

    func point(_ pos: Horizontal) -> CGPoint { CGPoint(x: x(pos.azimuth), y: y(pos.altitude)) }

    /// Höhenlinien mit Zahl am rechten Rand.
    var altitudes: [Double] { [15, 30, 45, 60, 75].filter { y($0) > 14 } }

    static func radius(_ body: Planet) -> CGFloat { body == .moon ? 28 : (body == .sun ? 14 : 7) }

    /// Namen neben die Körper, ohne Überdeckung. Was mit bloßem Auge zu sehen ist, kommt zuerst dran; findet ein Name keinen Platz, steht
    /// er nur in der Liste darunter.
    func labels(_ boxes: [Planet: CGSize], isNaked: (Planet) -> Bool) -> [Planet: CGRect] {
        var taken: [CGRect] = altitudes.map { CGRect(x: size.width - 58, y: y($0) - 10, width: 58, height: 20) }
        let discs = rows.map { row -> (body: Planet, rect: CGRect) in
            let p = point(row.pos), r = Self.radius(row.body) + 2
            return (row.body, CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r))
        }
        let order = rows.filter { isNaked($0.body) || $0.body == .sun } + rows.filter { !isNaked($0.body) && $0.body != .sun }
        var out: [Planet: CGRect] = [:]
        for row in order {
            guard let box = boxes[row.body] else { continue }
            let p = point(row.pos), r = Self.radius(row.body)
            let side = r + 8 + box.width / 2, stack = r + 4 + box.height / 2
            var offsets: [CGSize] = [CGSize(width: side, height: 0), CGSize(width: -side, height: 0), CGSize(width: 0, height: stack), CGSize(width: 0, height: -stack)]
            if row.body == .moon { offsets.swapAt(0, 2) }
            offsets += [CGSize(width: side, height: 12), CGSize(width: side, height: -12), CGSize(width: -side, height: 12), CGSize(width: -side, height: -12)]
            for offset in offsets {
                let rect = CGRect(x: p.x + offset.width - box.width / 2, y: p.y + offset.height - box.height / 2, width: box.width, height: box.height)
                // Namen halten den Seitenrand ein; „Neptun“ stand sonst näher am Rand als die Gradzahlen.
                guard rect.minX >= 8, rect.maxX <= size.width - Ink.gutter, rect.minY >= 0, rect.maxY <= size.height - 2 else { continue }
                if discs.contains(where: { $0.body != row.body && $0.rect.intersects(rect) }) { continue }
                if taken.contains(where: { $0.intersects(rect) }) { continue }
                out[row.body] = rect
                taken.append(rect)
                break
            }
        }
        return out
    }
}

/// Der Himmel über dem Ort: Horizont unten, Höhe in Grad nach oben, Himmelsrichtungen darunter. Gefüllt ist, was mit bloßem Auge zu
/// sehen ist; ein leerer Kreis braucht Fernglas, Fernrohr oder mehr Dunkelheit.
struct SkyPanorama: View {
    let rows: [SkyRow]
    let sights: [Planet: Sight]
    let look: MoonLook
    let isSouthern: Bool
    var height: CGFloat = 279

    private func isNaked(_ body: Planet) -> Bool { sights[body]?.isNaked == true }

    var body: some View {
        VStack(spacing: 0) {
            Canvas { context, size in draw(context, size) }
                .frame(height: height)
                .background(Ink.sky)
            Canvas { context, size in directions(context, size) }
                .frame(height: 32)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isImage)
    }

    private var spoken: String {
        let up = rows.filter(\.isUp)
        guard !up.isEmpty else { return T("sky.empty") }
        return up.map { TransitText.body($0.body) + ": " + SkyText.row($0.pos, isUp: true) }.joined(separator: ". ")
    }

    private func makeLayout(_ width: CGFloat) -> PanoramaLayout {
        PanoramaLayout(rows: rows, size: CGSize(width: width, height: height), isSouthern: isSouthern, isNaked: isNaked)
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let layout = makeLayout(size.width)
        for altitude in layout.altitudes {
            let y = layout.y(altitude)
            context.stroke(Path { $0.move(to: CGPoint(x: 0, y: y)); $0.addLine(to: CGPoint(x: size.width - 56, y: y)) },
                           with: .color(Ink.skyMute.opacity(0.45)), lineWidth: 1)
            context.draw(FitText.line("\(Int(altitude))°", in: context, size: 13, weight: .regular, width: 34, color: Ink.skyMute),
                         at: CGPoint(x: size.width - Ink.gutter, y: y), anchor: .trailing)
        }

        var names: [Planet: GraphicsContext.ResolvedText] = [:]
        var boxes: [Planet: CGSize] = [:]
        for row in layout.rows {
            let strong = isNaked(row.body) || row.body == .sun
            let name = FitText.line(TransitText.body(row.body), in: context, size: 15, weight: strong ? .semibold : .regular, width: 150,
                                    color: strong ? Ink.onSky : Ink.skyMute)
            names[row.body] = name
            boxes[row.body] = name.measure(in: CGSize(width: 400, height: 100))
        }
        for row in layout.rows.reversed() {
            let p = layout.point(row.pos), r = PanoramaLayout.radius(row.body)
            let circle = Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r))
            switch row.body {
            case .moon: MoonDisc.draw(in: context, center: p, radius: r, look: look)
            // Blasses Gelb: Orange gehört der Geburt.
            case .sun: context.fill(circle, with: .color(Color(hex: 0xFFE7A0)))
            default:
                if isNaked(row.body) {
                    context.fill(circle, with: .color(Ink.onSky))
                } else {
                    context.fill(circle, with: .color(Ink.sky))
                    context.stroke(circle, with: .color(Ink.skyMute), lineWidth: 2)
                }
            }
        }
        for (body, rect) in layout.labels(boxes, isNaked: isNaked) {
            if let name = names[body] { context.draw(name, at: CGPoint(x: rect.midX, y: rect.midY)) }
        }
    }

    /// Himmelsrichtungen unter der Horizontlinie.
    private func directions(_ context: GraphicsContext, _ size: CGSize) {
        let layout = makeLayout(size.width)
        for step in 0..<8 {
            let azimuth = Double(step) * 45
            guard abs(PanoramaLayout.turn(azimuth, from: layout.middle)) < PanoramaLayout.window / 2 else { continue }
            let word = FitText.line(SkyText.direction(azimuth), in: context, size: 13, weight: .medium, width: 60, color: Ink.mute)
            let half = word.measure(in: CGSize(width: 100, height: 60)).width / 2
            // Am Rand rückt das Kürzel ganz ins Bild.
            let x = min(max(layout.x(azimuth), half + 8), size.width - half - 8)
            context.draw(word, at: CGPoint(x: x, y: 17))
        }
    }
}
