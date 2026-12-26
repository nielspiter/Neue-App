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
    /// Wo jeder Körper gezeichnet wird: die Höhe genau, seitlich höchstens `nudge` verschoben, damit Ringe und Scheiben sich nicht berühren.
    private(set) var spots: [Planet: CGPoint] = [:]
    static let nudge: CGFloat = 8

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
        spots = apart()
    }

    /// Halbmesser samt Ring; Saturns Ring ist breiter als die Kugel.
    static func extent(_ body: Planet) -> CGFloat { body == .saturn ? 14 : radius(body) }

    private func apart() -> [Planet: CGPoint] {
        var out: [Planet: CGPoint] = [:]
        // Große zuerst: Sie bleiben stehen, die kleinen rücken.
        let order = rows.sorted { Self.extent($0.body) > Self.extent($1.body) }
        for row in order {
            let home = point(row.pos), own = Self.extent(row.body)
            var best = home
            var widest = -CGFloat.infinity
            for step in 0...Int(Self.nudge) * 2 {
                let side: CGFloat = step % 2 == 0 ? 1 : -1
                let p = CGPoint(x: home.x + side * CGFloat((step + 1) / 2), y: home.y)
                guard p.x >= own, p.x <= size.width - own else { continue }
                var gap = CGFloat.infinity
                for (body, other) in out { gap = min(gap, hypot(p.x - other.x, p.y - other.y) - own - Self.extent(body)) }
                if gap > widest {
                    widest = gap
                    best = p
                }
                if gap >= 3 { break }
            }
            out[row.body] = best
        }
        return out
    }

    func spot(_ row: SkyRow) -> CGPoint { spots[row.body] ?? point(row.pos) }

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

    static func radius(_ body: Planet) -> CGFloat { body == .moon ? 28 : (body == .sun ? 14 : 9) }

    /// Namen neben die Körper, ohne Überdeckung. Was mit bloßem Auge zu sehen ist, kommt zuerst dran; findet ein Name keinen Platz, steht
    /// er nur in der Liste darunter.
    func labels(_ boxes: [Planet: CGSize], isNaked: (Planet) -> Bool) -> [Planet: CGRect] {
        var taken: [CGRect] = altitudes.map { CGRect(x: size.width - 58, y: y($0) - 10, width: 58, height: 20) }
        let discs = rows.map { row -> (body: Planet, rect: CGRect) in
            let p = spot(row), r = Self.radius(row.body) + 2
            return (row.body, CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r))
        }
        let order = rows.filter { isNaked($0.body) || $0.body == .sun } + rows.filter { !isNaked($0.body) && $0.body != .sun }
        var out: [Planet: CGRect] = [:]
        for row in order {
            guard let box = boxes[row.body] else { continue }
            let p = spot(row), r = Self.radius(row.body)
            let side = r + 8 + box.width / 2, stack = r + 4 + box.height / 2
            var offsets: [CGSize] = [CGSize(width: side, height: 0), CGSize(width: -side, height: 0), CGSize(width: 0, height: stack), CGSize(width: 0, height: -stack)]
            if row.body == .moon { offsets.swapAt(0, 2) }
            let slanted = [CGSize(width: side, height: 12), CGSize(width: side, height: -12), CGSize(width: -side, height: 12), CGSize(width: -side, height: -12)]
            // Am rechten Rand stehen die Gradzahlen: Erst wenn links davon nichts frei ist, darf ein Name bis an den Seitenrand.
            // Schräg versetzt erst ganz zuletzt, dort liest man ihn leicht zum Nachbarn.
            var tries: [(offset: CGSize, right: CGFloat)] = []
            for group in [offsets, slanted] {
                for right in [size.width - 60, size.width - Ink.gutter] {
                    for offset in group { tries.append((offset: offset, right: right)) }
                }
            }
            for (offset, right) in tries {
                let rect = CGRect(x: p.x + offset.width - box.width / 2, y: p.y + offset.height - box.height / 2, width: box.width, height: box.height)
                guard rect.minX >= 8, rect.maxX <= right, rect.minY >= 0, rect.maxY <= size.height - 2 else { continue }
                if discs.contains(where: { $0.body != row.body && $0.rect.intersects(rect) }) { continue }
                if taken.contains(where: { $0.intersects(rect) }) { continue }
                out[row.body] = rect
                taken.append(rect)
                break
            }
        }
        return out
    }

    /// Kurze Linie vom Körper zu einem schräg versetzten Namen; gerade daneben, darüber oder darunter braucht er keine.
    func leader(_ row: SkyRow, to label: CGRect) -> (from: CGPoint, to: CGPoint)? {
        let p = spot(row)
        guard abs(label.midX - p.x) > 1, abs(label.midY - p.y) > 1 else { return nil }
        let isRight = label.midX > p.x
        let edge = Self.radius(row.body) + 1
        let from = CGPoint(x: isRight ? p.x + edge : p.x - edge, y: p.y)
        let to = CGPoint(x: isRight ? label.minX - 1 : label.maxX + 1, y: (p.y + label.midY) / 2)
        return (from: from, to: to)
    }
}

/// Der Himmel über dem Ort: Horizont unten, Höhe in Grad nach oben, Himmelsrichtungen auf dem Boden darunter. Planeten sind Kugeln in
/// ihrer Farbe: Mit Lichthof sind sie mit bloßem Auge zu sehen, im Ring brauchen sie Fernglas, Fernrohr oder mehr Dunkelheit. Kleine
/// Punkte sind helle Sterne an ihrer Stelle, größer gezeichnet, je heller sie sind. Den Himmel dahinter malt `SkyTone`.
struct SkyPanorama: View {
    let rows: [SkyRow]
    let sights: [Planet: Sight]
    let look: MoonLook
    let isSouthern: Bool
    let tone: SkyTone
    var stars: [(pos: Horizontal, magnitude: Double)] = []
    var height: CGFloat = 279
    private static let air: CGFloat = 60

    private func isNaked(_ body: Planet) -> Bool { sights[body]?.isNaked == true }

    var body: some View {
        VStack(spacing: 0) {
            // Die Zeichenfläche reicht nach oben unter den Titel, sonst wäre der Lichthof des Monds gerade abgeschnitten.
            Canvas { context, size in
                var sky = context
                sky.translateBy(x: 0, y: Self.air)
                draw(sky, CGSize(width: size.width, height: height))
            }
            .frame(height: height + Self.air)
            .padding(.top, -Self.air)
            Canvas { context, size in directions(context, size) }
                .frame(height: 38)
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
                           with: .color(Ink.skyMute.opacity(0.22)), lineWidth: 1)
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
        let labels = layout.labels(boxes, isNaked: isNaked)
        drawStars(context, layout, avoiding: Array(labels.values))
        for row in layout.rows.reversed() {
            let p = layout.spot(row), r = PanoramaLayout.radius(row.body)
            let circle = Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r))
            switch row.body {
            case .moon:
                PlanetBall.glow(context, at: p, radius: r * 2.8, color: Color(hex: 0xDDE5FF), strength: 0.45 * look.illuminated)
                MoonDisc.draw(in: context, center: p, radius: r, look: look)
            // Blasses Gelb: Orange gehört der Geburt.
            case .sun:
                PlanetBall.glow(context, at: p, radius: r * 4.2, color: Color(hex: 0xFFF3C8), strength: 0.7)
                context.fill(circle, with: .color(Color(hex: 0xFFE7A0)))
            default: PlanetBall.draw(row.body, in: context, at: p, isNaked: isNaked(row.body))
            }
        }
        for (body, rect) in labels {
            if let name = names[body] { context.draw(name, at: CGPoint(x: rect.midX, y: rect.midY)) }
        }
        for row in layout.rows {
            guard let label = labels[row.body], let line = layout.leader(row, to: label) else { continue }
            var path = Path()
            path.move(to: line.from)
            path.addLine(to: line.to)
            context.stroke(path, with: .color(Ink.skyMute), lineWidth: 1)
        }
    }

    /// Sterne: Größe nach Helligkeit, zum Horizont hin blasser. Unter Schrift und Gradzahlen bleibt der Himmel leer.
    private func drawStars(_ context: GraphicsContext, _ layout: PanoramaLayout, avoiding labels: [CGRect]) {
        let taken = labels + layout.altitudes.map { CGRect(x: layout.size.width - 58, y: layout.y($0) - 10, width: 58, height: 20) }
        for star in stars {
            let p = layout.point(star.pos)
            guard p.x > 0, p.x < layout.size.width, p.y > 0, !taken.contains(where: { $0.contains(p) }) else { continue }
            let r = CGFloat(max(0.55, 2.3 - 0.42 * (star.magnitude + 1)))
            let haze: Double = min(1, 0.35 + star.pos.altitude / 25), shine: Double = min(1, 1.05 - 0.12 * star.magnitude)
            let light = haze * shine
            if star.magnitude < 0.6 { PlanetBall.glow(context, at: p, radius: r * 3.4, color: Color(hex: 0xCDD8FF), strength: 0.4 * light) }
            context.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)), with: .color(Color.white.opacity(light)))
        }
    }

    /// Der Boden: flache Hügel, die nie über die Horizontlinie ragen, sonst verdeckten sie, was tief steht.
    private func groundPath(_ size: CGSize) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: size.height))
        for x in stride(from: CGFloat(0), through: size.width + 6, by: 6) {
            let wide = 1.6 * (1 + sin(Double(x) / 47 + 0.6)), small = 1.1 * (1 + sin(Double(x) / 19 + 2))
            path.addLine(to: CGPoint(x: x, y: CGFloat(1 + wide + small)))
        }
        path.addLine(to: CGPoint(x: size.width + 6, y: size.height))
        path.closeSubpath()
        return path
    }

    /// Himmelsrichtungen auf dem Boden unter der Horizontlinie.
    private func directions(_ context: GraphicsContext, _ size: CGSize) {
        let layout = makeLayout(size.width)
        context.fill(groundPath(size), with: .color(tone.ground))
        for step in 0..<8 {
            let azimuth = Double(step) * 45
            guard abs(PanoramaLayout.turn(azimuth, from: layout.middle)) < PanoramaLayout.window / 2 else { continue }
            let word = FitText.line(SkyText.direction(azimuth), in: context, size: 13, weight: .medium, width: 60, color: Ink.skyMute)
            let half = word.measure(in: CGSize(width: 100, height: 60)).width / 2
            // Am Rand rückt das Kürzel ganz ins Bild.
            let x = min(max(layout.x(azimuth), half + 8), size.width - half - 8)
            context.draw(word, at: CGPoint(x: x, y: 23))
        }
    }
}
