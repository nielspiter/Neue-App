import SwiftUI
import UIKit

/// GP-0374 („Dein Tag auf einem Teller“): ein weißer Teller von oben, überall gleich. Jede Mahlzeit ist ein Stück bis zur Mitte,
/// so groß wie ihr Anteil am Ende des Zielbereichs, gefüllt mit dem eigenen Foto; ohne Foto eine glatte hellblaue Fläche.
/// GP-0375: Solange das Ziel offen ist, steht am Rand eine zartgrüne Kapsel; liegt der Tag darin,
/// ist der ganze Rand grün; darüber bleibt er bis zum Ende des Zielbereichs grün, der Überschuss schließt orange an.
/// Geplantes ist nur eine Strichlinie. Alles gezeichnet, kein Tellerbild. Unter 90 pt gibt es die kleine Fassung mit Rand und Zeichen (Haken oder
/// Pfeil); der laufende Tag hat dort weder Rand noch Wertung, nur einen blauen Punkt.
struct Z2PlateRing: View {
    let plate: Z2PlateDay
    /// Außenmaß des Porzellans.
    var side: CGFloat = 232
    var photos: [UUID: UIImage] = [:]
    /// Nur diese Mahlzeit kräftig, die übrigen blasser (Ergebnis: „so viel kommt dazu“).
    var highlighted: UUID? = nil
    /// Worte auf den Stücken: der Name eines Stücks ohne Foto, „geplant“.
    var showsWords: Bool = false
    /// „Ziel“ unter der Kapsel (Ergebnis). Auf „Heute“ steht der Zielbereich mit seinen Grenzen neben dem Teller.
    var showsGoal: Bool = false
    /// Neue Gestaltung des Ergebnisses: „Ziel“ steht auch auf dem etwas kleineren Teller, aber nur auf der freien Fläche mit Abstand zu
    /// jedem Stück.
    var isCompactGoal: Bool = false
    /// Kommender Tag: nur ein leerer Rand.
    var isFuture: Bool = false
    /// Laufender Tag (nur kleine Fassung): noch keine Wertung.
    var isRunning: Bool = false
    /// `false`: kleine Fassung ohne Punkt, Haken oder Pfeil, wo ein Wort daneben schon sagt, was der Teller zeigt.
    var showsMark: Bool = true
    /// Dieses Stück liegt ein wenig herausgezogen über dem Teller.
    var pulled: UUID? = nil
    /// Wie weit es herausliegt; `nil` = ein Zehntel des Tellers.
    var pullDistance: CGFloat? = nil
    /// Wie viel größer es ist als sein Platz auf dem Teller. Ein Stück über zwei Fünftel bleibt bei 1,06, sonst deckte es den Teller zu.
    var pulledScale: CGFloat = 1.06
    static func pulledScale(_ wanted: CGFloat, length: Double) -> CGFloat { length > 0.4 ? min(wanted, 1.06) : wanted }

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var isSmall: Bool { Self.isSmall(side) }
    private var food: CGFloat { Self.foodRadius(side: side) }

    static func isSmall(_ side: CGFloat) -> Bool { side < 90 }
    /// Breite des Rands.
    static func rimWidth(side: CGFloat) -> CGFloat { isSmall(side) ? max(3, side * 0.075) : max(3.4, side / 2 * 0.05) }
    /// Radius der Essfläche.
    static func foodRadius(side: CGFloat) -> CGFloat {
        isSmall(side) ? side / 2 - rimWidth(side: side) - 1.8 : side / 2 * 0.83
    }
    /// GP-0380: Rand eines Tages über dem Zielbereich, als Anteile des Umfangs: grün bis zum Ende des Bereichs, dahinter orange
    /// der Überschuss, so lang wie sein Stück. Beide Bögen sind um ihre runden Enden gekürzt, dazwischen bleibt eine Fuge.
    static func overRim(plate: Z2PlateDay, side: CGFloat) -> (green: ClosedRange<Double>, over: ClosedRange<Double>)? {
        guard side > 0, let excess = plate.excess else { return nil }
        let cap: Double = Double(rimWidth(side: side) * 0.75 / (side / 2 * 0.915)) / (2 * .pi)
        // Ein kleiner Überschuss bleibt als Punkt sichtbar; dafür weicht das Grün ein wenig zurück.
        let border: Double = min(excess.start, excess.end - cap * 2 - 0.001)
        let green: ClosedRange<Double> = cap...max(border - cap, cap)
        let from: Double = border + cap
        return (green, from...max(excess.end - cap, from))
    }
    /// Halbe Fuge zwischen zwei Stücken.
    static func inset(side: CGFloat) -> CGFloat { isSmall(side) ? 0.55 : max(1, side / 200) }

    var body: some View {
        ZStack {
            ground
            if !isFuture {
                ForEach(isSmall ? plate.miniSegments : plate.segments) { segment in
                    if segment.id != pulled { piece(segment) }
                }
                ForEach(plate.planned) { plannedPiece($0) }
            }
            band
            if showsGoal, !isSmall { goalWord }
            if let segment = plate.segments.first(where: { $0.id == pulled }), !isSmall { pulledPiece(segment) }
            if isSmall, !isFuture, showsMark { smallMark }
        }
        .frame(width: side, height: side)
        .z2FillAnimation(value: plate)
    }

    // MARK: Porzellan

    @ViewBuilder private var ground: some View {
        if isSmall {
            if !isFuture {
                Circle().fill(Z2PlateTone.porcelain.color).padding(Self.rimWidth(side: side) + 0.4)
            }
        } else {
            Circle()
                .fill(Self.light([Z2PlateTone.porcelain, Z2PlateTone.porcelain, Z2PlateTone.porcelainShade]))
                .shadow(color: Z2PlateTone.shade.color.opacity(side >= 120 ? 0.14 : 0.08), radius: side >= 120 ? 14 : 6,
                        x: 0, y: side >= 120 ? 9 : 4)
            Circle()
                .fill(Self.light([Z2PlateTone.track, Z2PlateTone.well, Z2PlateTone.porcelain]))
                .frame(width: food * 2 + 3, height: food * 2 + 3)
        }
    }

    /// Licht von oben links: Der Rand steht etwas höher, die Mulde liegt etwas tiefer.
    private static func light(_ colors: [SurfaceColor]) -> LinearGradient {
        LinearGradient(colors: colors.map(\.color), startPoint: UnitPoint(x: 0.15, y: 0), endPoint: UnitPoint(x: 0.85, y: 1))
    }

    // MARK: Stücke

    private func shape(_ segment: Z2PlateDay.Segment, inset: CGFloat? = nil) -> Z2PlatePiece {
        Z2PlatePiece(start: segment.start, end: segment.end, inset: inset ?? Self.inset(side: side))
    }

    private func strength(_ id: UUID) -> Double { highlighted == nil || highlighted == id ? 1 : 0.5 }

    /// Breite der weißen Kante um ein herausgezogenes Stück.
    static func pulledEdge(side: CGFloat) -> CGFloat { max(4, side * 0.024) }

    /// So weit ragt ein herausgezogenes Stück samt weißer Kante auf jeder Seite über den Teller hinaus; 0, wo es darin bleibt.
    static func pulledOverhang(from start: Double, to end: Double, side: CGFloat, distance: CGFloat, scale wanted: CGFloat) -> EdgeInsets {
        let scale: CGFloat = pulledScale(wanted, length: end - start)
        let reach: CGFloat = foodRadius(side: side) * scale
        let edge: CGFloat = pulledEdge(side: side) / 2 * scale
        let way: CGPoint = point(turn: (start + end) / 2, distance: distance, middle: 0)
        // Am weitesten draußen liegen die Spitze, die beiden Ecken oder der Bogen genau oben, rechts, unten, links.
        let quarters: [Double] = [0, 0.25, 0.5, 0.75, 1].filter { $0 > start && $0 < end }
        let ends: [CGPoint] = ([start, end] + quarters).map { point(turn: $0, distance: reach, middle: 0) }
        let xs: [CGFloat] = ends.map(\.x) + [0]
        let ys: [CGFloat] = ends.map(\.y) + [0]
        let half: CGFloat = side / 2
        func over(_ far: CGFloat) -> CGFloat { max(far + edge - half, 0) }
        return EdgeInsets(top: over(-(ys.min() ?? 0) - way.y), leading: over(-(xs.min() ?? 0) - way.x),
                          bottom: over((ys.max() ?? 0) + way.y), trailing: over((xs.max() ?? 0) + way.x))
    }

    /// Herausgezogen: das Stück mit weißer Kante und Schatten, längs seiner Winkelhalbierenden nach außen geschoben.
    private func pulledPiece(_ segment: Z2PlateDay.Segment) -> some View {
        let way: CGPoint = Self.point(turn: segment.middle, distance: pullDistance ?? side * 0.1, middle: 0)
        let form = shape(segment, inset: 0)
        return ZStack {
            form.fill(Z2PlateTone.edge.color)
                .overlay(form.stroke(Z2PlateTone.edge.color, style: StrokeStyle(lineWidth: Self.pulledEdge(side: side), lineJoin: .round)))
                .shadow(color: Z2PlateTone.shade.color.opacity(0.28), radius: 6, x: 0, y: 5)
            piece(segment, inset: 0)
        }
        .frame(width: food * 2, height: food * 2)
        // Der Rahmen hat die Tellermitte als Mitte: Die Spitze bleibt liegen, das Stück wächst nach außen.
        .scaleEffect(Self.pulledScale(pulledScale, length: segment.length))
        .offset(x: way.x, y: way.y)
        .allowsHitTesting(false)
    }

    private func piece(_ segment: Z2PlateDay.Segment, inset: CGFloat? = nil) -> some View {
        let form = shape(segment, inset: inset)
        return ZStack {
            if let image = photos[segment.id] {
                form.fill(Z2PlateTone.piece.color)
                picture(image, of: segment).clipShape(form)
            } else {
                form.fill((isSmall ? Z2PlateTone.pieceSmall : Z2PlateTone.piece).color)
                if showsWords, let word = Self.word(for: segment, side: side) {
                    Text(verbatim: word.text)
                        .font(.footnote.weight(.semibold))
                        .dynamicTypeSize(.large) // 13 pt, passend zu `width(of:)`
                        .foregroundColor(style.primaryText.color)
                        .fixedSize()
                        .position(word.center)
                }
            }
        }
        .frame(width: food * 2, height: food * 2)
        .opacity(strength(segment.id))
        .allowsHitTesting(false)
    }

    /// Quadratischer Ausschnitt, nicht gedreht, Mitte auf der Winkelhalbierenden des Stücks (`Z2PlateDay.fit`).
    private func picture(_ image: UIImage, of segment: Z2PlateDay.Segment) -> some View {
        let fit = Z2PlateDay.fit(degrees: segment.length * 360)
        let edge: CGFloat = food * CGFloat(fit.half) * 2 * 1.03
        let center: CGPoint = Self.point(turn: segment.middle, distance: food * CGFloat(fit.distance), middle: food)
        let zoomed: CGFloat = edge * Z2PlateImages.zoom(image.size)
        return Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: zoomed, height: zoomed)
            .frame(width: edge, height: edge)
            .clipped()
            .position(center)
            .frame(width: food * 2, height: food * 2)
    }

    /// Geplantes: ringsum gleich weit vom Nachbarstück entfernt, damit die Strichlinie nirgends halb verdeckt ist.
    @ViewBuilder private func plannedPiece(_ segment: Z2PlateDay.Segment) -> some View {
        if !isSmall {
            let form = shape(segment, inset: Self.inset(side: side) + 2.2)
            ZStack {
                if let image = photos[segment.id] {
                    picture(image, of: segment).clipShape(form).opacity(0.34)
                }
                form.stroke(Z2PlateTone.dash.color, style: StrokeStyle(lineWidth: 1.6, lineJoin: .round, dash: [5, 5]))
                if showsWords, segment.length * 360 >= 60 { plannedWords(segment) }
            }
            .frame(width: food * 2, height: food * 2)
            .allowsHitTesting(false)
        }
    }

    /// „Abendessen“ und darunter „geplant“; passt der Name nicht auf das Stück, nur „geplant“.
    private func plannedWords(_ segment: Z2PlateDay.Segment) -> some View {
        let distance: CGFloat = food * 0.53
        let room: CGFloat = 2 * distance * CGFloat(sin(min(segment.length, 0.5) * .pi))
        let fits: Bool = !segment.name.isEmpty && Self.width(of: segment.name, size: 15) <= room
        return VStack(spacing: 0) {
            if fits { Text(verbatim: segment.name).fontWeight(.semibold) }
            Text(T("gp374.plate.planned"))
        }
        .font(.subheadline)
        .dynamicTypeSize(.large) // 15 pt, das Stück wächst nicht mit
        .foregroundColor(style.primaryText.color)
        .fixedSize()
        .position(Self.point(turn: segment.middle, distance: distance, middle: food))
    }

    // MARK: Zielbereich

    @ViewBuilder private var band: some View {
        let width: CGFloat = Self.rimWidth(side: side)
        if isSmall {
            if isFuture {
                Circle().inset(by: 0.8).stroke(Z2PlateTone.ring.color, lineWidth: 1.6)
            } else if isRunning {
                Circle().inset(by: 0.6).stroke(Z2PlateTone.open.color, lineWidth: 1)
            } else {
                // GP-0383: dieselben Farben wie am großen Teller; das Zeichen sagt es auch ohne Farbe.
                Circle().inset(by: width / 2).stroke(Self.smallRim(plate.level).color, lineWidth: width)
            }
        } else if plate.level == .inside {
            Z2ReachedRing(start: plate.bandStart ?? 0, inset: side / 2 * 0.085, width: width)
        } else if let rim = Self.overRim(plate: plate, side: side) {
            // Das Erreichte bleibt grün; nur was über dem Zielbereich liegt, schließt orange an.
            rimArc(rim.green, color: Z2PlateTone.range.color, width: width)
            rimArc(rim.over, color: Z2PlateTone.over.color, width: width)
        } else if plate.level == .over {
            Circle().inset(by: side / 2 * 0.085).stroke(Z2PlateTone.over.color, lineWidth: width)
        } else if let start = plate.bandStart, let end = plate.bandEnd {
            let form = Z2GoalCapsule(start: start, end: end)
            form.fill(Z2PlateTone.goal.color)
                .overlay(form.stroke(Z2PlateTone.range.color, lineWidth: side < 200 ? 1.4 : 2))
        }
    }

    private func rimArc(_ part: ClosedRange<Double>, color: Color, width: CGFloat) -> some View {
        Circle()
            .inset(by: side / 2 * 0.085)
            .trim(from: CGFloat(part.lowerBound), to: CGFloat(part.upperBound))
            .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round))
            // Ein Kreis beginnt rechts, der Teller oben.
            .rotationEffect(.degrees(-90))
    }

    /// Rand eines abgeschlossenen Tages: grün im Zielbereich (so verspricht es der Einstieg), orange darüber, grau darunter.
    static func smallRim(_ level: Z2PlateDay.Level?) -> SurfaceColor {
        switch level {
        case .inside: return Z2PlateTone.range
        case .over: return Z2PlateTone.over
        case .below: return Z2PlateTone.open
        case nil: return Z2PlateTone.ring
        }
    }

    /// Unten rechts am kleinen Teller: Haken, Pfeil hoch oder Pfeil runter; der laufende Tag bekommt nur einen blauen Punkt.
    @ViewBuilder private var smallMark: some View {
        let mark: CGFloat = side * 0.33
        let shift: CGFloat = side / 2 - mark / 2 + 1
        if isRunning {
            Circle().fill(style.accentTint.color)
                .frame(width: mark * 0.72, height: mark * 0.72)
                .padding(1)
                .background(style.background.color, in: Circle())
                .offset(x: shift, y: shift)
        } else if let level = plate.level {
            Z2LevelMark(level: level, side: mark)
                .padding(1)
                .background(style.background.color, in: Circle())
                .offset(x: shift, y: shift)
        }
    }

    /// „Ziel“ unter der Kapsel, auf dem freien Porzellan (davor ragte es über den Rand ins Foto); nur ein kurzes Wort.
    @ViewBuilder private var goalWord: some View {
        let word: String = T("gp374.plate.goal")
        let wide: CGFloat = Self.width(of: word)
        let least: CGFloat = isCompactGoal ? 120 : 150
        let share: CGFloat = isCompactGoal ? 0.27 : 0.22
        if let start = plate.bandStart, plate.level != .inside, plate.level != .over, side >= least, wide <= side * share {
            let turn: Double = isCompactGoal ? Self.compactGoalTurn(start) : start
            if !isCompactGoal || Self.isGoalFree(plate, turn: turn, side: side, wide: wide) {
                Text(verbatim: word)
                    .font(.footnote.weight(.semibold))
                    .dynamicTypeSize(.large) // 13 pt, passend zu `width(of:)`
                    .foregroundColor(style.balanceGood.color)
                    .fixedSize()
                    .position(Self.point(turn: turn, distance: side / 2 * (isCompactGoal ? Self.compactGoalShare : 0.72), middle: side / 2))
            }
        }
    }

    /// Kleinerer Teller: „Ziel“ rückt vom ersten Stück oben rechts weg und liegt ganz in der Mulde.
    static let compactGoalShare: CGFloat = 0.6
    static func compactGoalTurn(_ bandStart: Double) -> Double { bandStart - 0.03 }

    /// Bleibt zwischen dem Wort und dem letzten Stück (auch einem geplanten) eine Lücke von mindestens 6 pt?
    static func isGoalFree(_ plate: Z2PlateDay, turn: Double, side: CGFloat, wide: CGFloat) -> Bool {
        let last: Double = (plate.segments + plate.planned).map(\.end).max() ?? 0
        let way: Double = Double(side / 2 * compactGoalShare)
        let gap: Double = Double(wide / 2 + 6) / way / (2 * .pi)
        return last <= turn - gap
    }

    // MARK: Rechnen

    static func point(turn: Double, distance: CGFloat, middle: CGFloat) -> CGPoint {
        let angle: Double = turn * 2 * .pi
        return CGPoint(x: middle + CGFloat(sin(angle)) * distance, y: middle - CGFloat(cos(angle)) * distance)
    }

    static func width(of text: String, size: CGFloat = 13) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width
    }

    /// Name auf einem Stück ohne Foto: ganz, wenn er passt, sonst sein erstes Wort. Ist das Stück dort schmaler als 40 pt,
    /// bleibt es ohne Wort; antippen öffnet die Mahlzeit mit ihrem Namen.
    static func word(for segment: Z2PlateDay.Segment, side: CGFloat) -> (text: String, center: CGPoint)? {
        let radius: CGFloat = foodRadius(side: side)
        let distance: CGFloat = radius * (segment.length < 0.125 ? 0.78 : 0.62)
        let half: Double = min(segment.length, 0.5) * .pi
        let room: CGFloat = 2 * distance * CGFloat(sin(half))
        guard room >= 40 else { return nil }
        let name: String = segment.name.trimmingCharacters(in: .whitespaces)
        let first: String = name.split(separator: " ").first.map(String.init) ?? name
        guard let text = [name, first].first(where: { !$0.isEmpty && width(of: $0, size: 13) <= room - 8 }) else { return nil }
        return (text, point(turn: segment.middle, distance: distance, middle: radius))
    }
}

/// GP-0376: Der Zielbereich ist erreicht: Der ganze Rand wird grün und wächst von der Untergrenze einmal herum. Mit
/// „Bewegung reduzieren“ steht er sofort da.
struct Z2ReachedRing: View {
    let start: Double
    let inset: CGFloat
    let width: CGFloat
    @State private var isGrown = false

    var body: some View {
        Circle()
            .inset(by: inset)
            .trim(from: 0, to: isGrown ? 1 : 0)
            .stroke(Z2PlateTone.range.color, style: StrokeStyle(lineWidth: width, lineCap: .round))
            // Ein Kreis beginnt rechts, der Teller oben.
            .rotationEffect(.degrees(start * 360 - 90))
            .z2FillAnimation(value: isGrown)
            .onAppear { isGrown = true }
    }
}

/// Der noch offene Zielbereich am Rand des großen Tellers: eine Kapsel mit runden Enden, längs des Rands gebogen.
struct Z2GoalCapsule: Shape {
    var start: Double
    var end: Double

    func path(in rect: CGRect) -> Path {
        let full: CGFloat = min(rect.width, rect.height) / 2
        let middle = CGPoint(x: rect.midX, y: rect.midY)
        let line: CGFloat = full * 0.915
        let half: CGFloat = max(3.4, full * 0.05) * 0.62
        // Die runden Enden ragen hinaus: vorher so viel kürzen, damit die Kapsel genau so lang wie der Bereich ist.
        let round: Double = full > 0 ? Double(half / line) : 0
        let from: Double = start * 2 * .pi + round
        let to: Double = max(end * 2 * .pi - round, from + 0.001)
        guard full > 0 else { return Path() }
        func at(_ angle: Double, _ distance: CGFloat) -> CGPoint {
            CGPoint(x: middle.x + CGFloat(sin(angle)) * distance, y: middle.y - CGFloat(cos(angle)) * distance)
        }
        let quarter: Double = .pi / 2
        var path = Path()
        path.addArc(center: middle, radius: line + half, startAngle: .radians(from - quarter), endAngle: .radians(to - quarter),
                    clockwise: false)
        path.addArc(center: at(to, line), radius: half, startAngle: .radians(to - quarter), endAngle: .radians(to + quarter),
                    clockwise: false)
        path.addArc(center: middle, radius: line - half, startAngle: .radians(to - quarter), endAngle: .radians(from - quarter),
                    clockwise: true)
        path.addArc(center: at(from, line), radius: half, startAngle: .radians(from + quarter), endAngle: .radians(from + quarter * 3),
                    clockwise: false)
        path.closeSubpath()
        return path
    }
}

/// Bilder der Stücke, einmal je Foto auf Tellergröße gerechnet (derselbe Teller wird oft neu gezeichnet).
enum Z2PlateImages {
    private static let cache = NSCache<NSString, UIImage>()

    /// GP-0385: Ein Kamerafoto zeigt den ganzen Teller im Kreis der Kamera. Als Stück zählt nur das Essen in seiner Mitte, ohne
    /// Tellerrand und Tisch. Quadratische Bilder sind schon zugeschnitten.
    static func zoom(_ size: CGSize) -> CGFloat {
        guard size.width > 0, size.height > 0 else { return 1 }
        return abs(size.width / size.height - 1) < 0.02 ? 1 : 1.42
    }

    /// Für den großen Teller. Der Schlüssel enthält die Größe der Datei, damit ein ausgetauschtes Foto neu gerechnet wird.
    static func image(id: UUID, data: Data?) -> UIImage? {
        guard let data else { return nil }
        return stored("\(id.uuidString)-\(data.count)", edge: 900) { data }
    }

    /// Für die kleinen Teller (Woche, Monat): lädt das Foto nur, wenn das kleine Bild noch fehlt. Das Foto einer Mahlzeit
    /// wechselt nie (eine neue Aufnahme ist ein neuer Eintrag), darum reicht die Kennung.
    static func mini(id: UUID, load: () -> Data?) -> UIImage? { stored("\(id.uuidString)-mini", edge: 160, load: load) }

    /// Für ein einzelnes Gericht (neue Seite „Mahlzeiten“): klein für die Zeile, sonst für einen Teller bis 160 Punkt.
    static func dish(_ name: String, isMini: Bool, load: () -> Data?) -> UIImage? {
        stored(name + (isMini ? "-mini" : "-dish"), edge: isMini ? 160 : 480, load: load)
    }

    private static func stored(_ name: String, edge: CGFloat, load: () -> Data?) -> UIImage? {
        let key: NSString = name as NSString
        if let known = cache.object(forKey: key) { return known }
        guard let data = load(), let full = UIImage(data: data) else { return nil }
        let longest: CGFloat = max(full.size.width, full.size.height)
        let scale: CGFloat = longest > edge ? edge / longest : 1
        let size = CGSize(width: full.size.width * scale, height: full.size.height * scale)
        let image: UIImage = scale < 1 ? (full.preparingThumbnail(of: size) ?? full) : full
        cache.setObject(image, forKey: key)
        return image
    }
}

/// Ein Stück des Tellers als Fläche von der Mitte bis zum Rand, ringsum um `inset` verkleinert (die Fuge). Lagen wie
/// `Z2PlateDay.Segment`; der Kreis füllt das Rechteck.
struct Z2PlatePiece: Shape {
    var start: Double
    var end: Double
    var inset: CGFloat = 0

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(start, end) }
        set {
            start = newValue.first
            end = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let full: CGFloat = min(rect.width, rect.height) / 2
        let middle = CGPoint(x: rect.midX, y: rect.midY)
        let length: Double = min(max(end - start, 0), 1)
        guard full > 0, length > 0 else { return Path() }
        // Einmal ganz herum: ein Kreis ohne Fuge.
        if length > 0.998 {
            return Path(ellipseIn: CGRect(x: middle.x - full, y: middle.y - full, width: full * 2, height: full * 2))
        }
        let half: Double = length * .pi
        let bend: Double = max(sin(half), 0.02)
        // Sehr schmale Stücke bekommen eine schmalere Fuge, damit sie sichtbar bleiben.
        let gap: Double = min(Double(inset), bend * Double(full) * 0.35)
        let radius: Double = Double(full) - (inset > 1.5 ? gap / 2 : 0)
        let turn: Double = asin(min(gap / radius, 1))
        let from: Double = start * 2 * .pi - .pi / 2 + turn
        let to: Double = end * 2 * .pi - .pi / 2 - turn
        // Spitze auf der Winkelhalbierenden, so weit draußen, dass beide geraden Kanten den Abstand `gap` halten.
        let tip: Double = min(gap / bend, radius * 0.6)
        let direction: Double = (start + end) * .pi - .pi / 2
        var path = Path()
        path.move(to: CGPoint(x: middle.x + CGFloat(cos(direction) * tip), y: middle.y + CGFloat(sin(direction) * tip)))
        path.addArc(center: middle, radius: CGFloat(radius), startAngle: .radians(from), endAngle: .radians(max(to, from)),
                    clockwise: false)
        path.closeSubpath()
        return path
    }
}

/// GP-0375: Bild am Anfang jeder Essenszeile: das eigene Foto, rund. Ohne Foto der Anfangsbuchstabe auf ruhigem Blau; zeigt
/// nie eine erfundene Speise und sieht nicht wie ein nicht geladenes Bild aus.
struct Z2FoodImage: View {
    var data: Data? = nil
    let name: String
    var side: CGFloat = 56
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: side, height: side)
                    .clipShape(Circle())
            } else {
                Circle().fill(Z2PlateTone.piece.color)
                    .overlay {
                        Text(verbatim: Self.initial(name))
                            .font(.system(size: side * 0.4, weight: .medium))
                            .foregroundColor(style.primaryText.color)
                    }
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    /// Erster Buchstabe (oder erste Ziffer) des Namens, groß; ohne Namen bleibt der Kreis leer.
    static func initial(_ name: String) -> String {
        name.first(where: { $0.isLetter || $0.isNumber }).map { String($0).uppercased() } ?? ""
    }
}

/// GP-0373: der leere Teller mit dem Zielbereich am Rand, für leere Seiten.
struct Z2EmptyPlate: View {
    var side: CGFloat = 96

    var body: some View {
        Z2PlateRing(plate: Z2PlateDay(segments: [], bandStart: 0.913, bandEnd: 1), side: side)
            .accessibilityHidden(true)
    }
}

/// GP-0371 (D11): Gerichtnamen ohne Silbentrennung („Nüssen“ statt „Nüs-sen“). SwiftUI kennt dafür keinen Schalter; ein
/// unsichtbares Verbindungszeichen zwischen den Buchstaben verhindert die Trennstelle, Leerzeichen und Bindestriche bleiben
/// Umbruchstellen. Der Vorlesetext bleibt der reine Name.
enum Z2WholeWords {
    static let joiner = "\u{2060}"

    static func joined(_ text: String) -> String {
        var out = ""
        var previousIsLetter = false
        for character in text {
            if character.isLetter, previousIsLetter { out += joiner }
            out.append(character)
            previousIsLetter = character.isLetter
        }
        return out
    }

    static func text(_ name: String) -> Text { Text(verbatim: joined(name)).accessibilityLabel(Text(verbatim: name)) }

    /// „Danach fehlen noch 1.240 kcal / bis zum Zielbereich.“: kein Wort wird getrennt, Zahl und Einheit stehen zusammen, und ein
    /// kurzer Rest hinter der Einheit wandert als Ganzes in die nächste Zeile. In jeder Sprache; steht hinter der Einheit
    /// nichts oder zu viel (`limit` Zeichen), bleibt es bei den Leerzeichen des Satzes. Nur für das Auge, nicht zum Vorlesen.
    static func sentence(_ text: String, keepsTail: Bool = true, limit: Int = 30) -> String {
        guard keepsTail, let last = text.lastIndex(where: \.isNumber) else { return joined(text) }
        let after: String.Index = text.index(after: last)
        let words: [Substring] = text[after...].split(separator: " ")
        guard let unit = words.first, text[after...].hasPrefix(" ") else { return joined(text) }
        let tail: String = words.dropFirst().joined(separator: "\u{00A0}")
        let start: String = String(text[..<after]) + "\u{00A0}" + String(unit)
        guard !tail.isEmpty else { return joined(start) }
        guard tail.count <= limit else { return joined(start + " " + words.dropFirst().joined(separator: " ")) }
        return joined(start + " " + tail)
    }
}
