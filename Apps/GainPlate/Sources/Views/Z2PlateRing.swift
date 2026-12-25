import SwiftUI
import UIKit

/// GP-0374 („Dein Tag auf einem Teller“): ein weißer Teller von oben, überall gleich. Jede Mahlzeit ist ein Stück bis zur Mitte,
/// so groß wie ihr Anteil am Ende des Zielbereichs, gefüllt mit dem eigenen Foto; ohne Foto eine glatte hellblaue Fläche.
/// Der grüne Bogen am Rand ist der Zielbereich; liegt der Tag darin, ist der ganze Rand grün; darüber ist er
/// bernsteinfarben und der Überschuss ein eigenes Stück. Geplantes ist nur eine
/// Strichlinie. Alles gezeichnet, kein Tellerbild. Unter 90 pt gibt es die kleine Fassung mit durchgehendem Rand.
struct Z2PlateRing: View {
    let plate: Z2PlateDay
    /// Außenmaß des Porzellans.
    var side: CGFloat = 305
    var photos: [UUID: UIImage] = [:]
    /// Nur diese Mahlzeit kräftig, die übrigen blasser (Ergebnis: „so viel kommt dazu“).
    var highlighted: UUID? = nil
    /// Worte auf dem Teller: „Ziel“ am Bogen, der Name eines Stücks ohne Foto, „geplant“.
    var showsWords: Bool = false
    /// Kommender Tag: nur ein leerer Rand.
    var isFuture: Bool = false

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var isSmall: Bool { Self.isSmall(side) }
    private var food: CGFloat { Self.foodRadius(side: side) }

    static func isSmall(_ side: CGFloat) -> Bool { side < 90 }
    /// Breite des Bogens bzw. des kleinen Rands.
    static func rimWidth(side: CGFloat) -> CGFloat { isSmall(side) ? max(3, side * 0.075) : side / 2 * 0.055 }
    /// Radius der Essfläche.
    static func foodRadius(side: CGFloat) -> CGFloat {
        isSmall(side) ? side / 2 - rimWidth(side: side) - 1.6 : side / 2 * 0.82
    }
    /// Halbe Fuge zwischen zwei Stücken.
    static func inset(side: CGFloat) -> CGFloat { isSmall(side) ? 0.75 : max(1, side / 210) }

    var body: some View {
        ZStack {
            ground
            if !isFuture {
                ForEach(isSmall ? plate.segments : plate.drawnSegments) { piece($0) }
                if !isSmall, let excess = plate.excess { excessPiece(excess) }
                ForEach(plate.planned) { plannedPiece($0) }
            }
            band
            if showsWords, !isSmall { goalWord }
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
                .fill(Z2PlateTone.porcelain.color)
                .shadow(color: Z2PlateTone.shade.color.opacity(side >= 160 ? 0.1 : 0), radius: 14, x: 0, y: 9)
            Circle()
                .fill(Z2PlateTone.well.color)
                .frame(width: food * 2 + 3, height: food * 2 + 3)
        }
    }

    // MARK: Stücke

    private func shape(_ segment: Z2PlateDay.Segment, inset: CGFloat? = nil) -> Z2PlatePiece {
        Z2PlatePiece(start: segment.start, end: segment.end, inset: inset ?? Self.inset(side: side))
    }

    private func strength(_ id: UUID) -> Double { highlighted == nil || highlighted == id ? 1 : 0.32 }

    private func piece(_ segment: Z2PlateDay.Segment) -> some View {
        let form = shape(segment)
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

    /// Was über dem Zielbereich liegt: ein eigenes Stück in der Farbe des Rands, darauf „+300“.
    private func excessPiece(_ segment: Z2PlateDay.Segment) -> some View {
        var named: Z2PlateDay.Segment = segment
        named.name = plate.overKcal.map { "+" + Z2Units.energyNumber($0) } ?? ""
        return ZStack {
            shape(segment).fill(Z2PlateTone.over.color)
            if showsWords, let word = Self.word(for: named, side: side) {
                Text(verbatim: word.text)
                    .font(.footnote.weight(.semibold))
                    .dynamicTypeSize(.large) // 13 pt, passend zu `width(of:)`
                    .foregroundColor(Z2PlateTone.onOver.color)
                    .fixedSize()
                    .position(word.center)
            }
        }
        .frame(width: food * 2, height: food * 2)
        .allowsHitTesting(false)
    }

    /// Quadratischer Ausschnitt, nicht gedreht, Mitte auf der Winkelhalbierenden des Stücks (`Z2PlateDay.fit`).
    private func picture(_ image: UIImage, of segment: Z2PlateDay.Segment) -> some View {
        let fit = Z2PlateDay.fit(degrees: segment.length * 360)
        let edge: CGFloat = food * CGFloat(fit.half) * 2 * 1.03
        let center: CGPoint = Self.point(turn: segment.middle, distance: food * CGFloat(fit.distance), middle: food)
        return Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: edge, height: edge)
            .clipped()
            .position(center)
            .frame(width: food * 2, height: food * 2)
    }

    /// Geplantes: ringsum gleich weit vom Nachbarstück entfernt, damit die Strichlinie nirgends halb verdeckt ist.
    @ViewBuilder private func plannedPiece(_ segment: Z2PlateDay.Segment) -> some View {
        if !isSmall {
            let form = shape(segment, inset: Self.inset(side: side) + 2.5)
            ZStack {
                if let image = photos[segment.id] {
                    picture(image, of: segment).clipShape(form).opacity(0.3)
                }
                form.stroke(Z2PlateTone.dash.color, style: StrokeStyle(lineWidth: 1.6, lineJoin: .round, dash: [5, 5]))
                if showsWords, segment.length * 360 >= 60 {
                    Text(T("gp374.plate.planned"))
                        .font(.subheadline.weight(.medium))
                        .dynamicTypeSize(.large) // 15 pt, das Stück wächst nicht mit
                        .foregroundColor(style.primaryText.color)
                        .fixedSize()
                        .position(Self.point(turn: segment.middle, distance: food * 0.6, middle: food))
                }
            }
            .frame(width: food * 2, height: food * 2)
            .allowsHitTesting(false)
        }
    }

    // MARK: Zielbereich

    @ViewBuilder private var band: some View {
        let width: CGFloat = Self.rimWidth(side: side)
        let edge: CGFloat = isSmall ? width / 2 : side / 2 * 0.085
        if isSmall {
            Circle().inset(by: edge).stroke(smallRim, lineWidth: width)
            if !isFuture, plate.level == .below { arc(width: width, edge: edge, cap: .butt) }
            // Über dem Bereich zusätzlich eine Form: ein Strich quer über den Rand, nicht nur die Farbe.
            if !isFuture, plate.level == .over {
                Capsule()
                    .fill(style.primaryText.color)
                    .frame(width: 2, height: width + 3)
                    .offset(y: -(side / 2 - edge))
            }
        } else if plate.level == .inside {
            Circle().inset(by: edge).stroke(Z2PlateTone.range.color, lineWidth: width)
        } else if plate.level == .over {
            // Derselbe Rand wie auf dem kleinen Teller dieses Tages; ein verschobener grüner Bogen hieße „noch nicht da“.
            Circle().inset(by: edge).stroke(Z2PlateTone.over.color, lineWidth: width)
        } else {
            arc(width: width, edge: edge, cap: .round)
        }
    }

    private var smallRim: Color {
        guard !isFuture else { return Z2PlateTone.ring.color }
        switch plate.level {
        case .inside: return Z2PlateTone.range.color
        case .over: return Z2PlateTone.over.color
        default: return Z2PlateTone.ring.color
        }
    }

    @ViewBuilder private func arc(width: CGFloat, edge: CGFloat, cap: CGLineCap) -> some View {
        if let start = plate.bandStart, let end = plate.bandEnd {
            // Runde Enden ragen um eine halbe Strichbreite hinaus: vorher so viel kürzen.
            let trimmed: Double = cap == .round ? Double(width / 2) / (2 * .pi * Double(side / 2 - edge)) : 0
            Circle()
                .inset(by: edge)
                .trim(from: start + trimmed, to: max(end - trimmed, start + trimmed))
                .rotation(.degrees(-90))
                .stroke(Z2PlateTone.range.color, style: StrokeStyle(lineWidth: width, lineCap: cap))
        }
    }

    /// „Ziel“ neben dem Anfang des grünen Bogens, auf dem Porzellan.
    @ViewBuilder private var goalWord: some View {
        if let start = plate.bandStart, plate.level != .inside, plate.level != .over, side >= 250 {
            let word: String = T("gp374.plate.goal")
            let half: Double = Double(Self.width(of: word)) / 2 + 9
            let turn: Double = start - half / (2 * .pi * Double(side / 2 * 0.91))
            Text(verbatim: word)
                .font(.footnote.weight(.semibold))
                .dynamicTypeSize(.large) // 13 pt, passend zu `width(of:)`
                .foregroundColor(style.balanceGood.color)
                .fixedSize()
                .position(Self.point(turn: turn, distance: side / 2 * 0.91, middle: side / 2))
        }
    }

    // MARK: Rechnen

    static func point(turn: Double, distance: CGFloat, middle: CGFloat) -> CGPoint {
        let angle: Double = turn * 2 * .pi
        return CGPoint(x: middle + CGFloat(sin(angle)) * distance, y: middle - CGFloat(cos(angle)) * distance)
    }

    static func width(of text: String) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 13, weight: .semibold)]).width
    }

    /// Name auf einem Stück ohne Foto: ganz, wenn er passt, sonst sein erstes Wort. Ist das Stück dort schmaler als 40 pt,
    /// bleibt es ohne Wort; antippen öffnet die Mahlzeit mit ihrem Namen.
    static func word(for segment: Z2PlateDay.Segment, side: CGFloat) -> (text: String, center: CGPoint)? {
        let radius: CGFloat = foodRadius(side: side)
        let distance: CGFloat = radius * (segment.length < 0.14 ? 0.8 : 0.62)
        let half: Double = min(segment.length, 0.5) * .pi
        let room: CGFloat = 2 * distance * CGFloat(sin(half))
        guard room >= 40 else { return nil }
        let name: String = segment.name.trimmingCharacters(in: .whitespaces)
        let first: String = name.split(separator: " ").first.map(String.init) ?? name
        guard let text = [name, first].first(where: { !$0.isEmpty && width(of: $0) <= room - 8 }) else { return nil }
        return (text, point(turn: segment.middle, distance: distance, middle: radius))
    }
}

/// Bilder der Stücke, einmal je Foto auf Tellergröße gerechnet (derselbe Teller wird oft neu gezeichnet).
enum Z2PlateImages {
    private static let cache = NSCache<NSString, UIImage>()

    /// Für den großen Teller. Der Schlüssel enthält die Größe der Datei, damit ein ausgetauschtes Foto neu gerechnet wird.
    static func image(id: UUID, data: Data?) -> UIImage? {
        guard let data else { return nil }
        return stored("\(id.uuidString)-\(data.count)", edge: 900) { data }
    }

    /// Für die kleinen Teller (Woche, Monat): lädt das Foto nur, wenn das kleine Bild noch fehlt. Das Foto einer Mahlzeit
    /// wechselt nie (eine neue Aufnahme ist ein neuer Eintrag), darum reicht die Kennung.
    static func mini(id: UUID, load: () -> Data?) -> UIImage? { stored("\(id.uuidString)-mini", edge: 160, load: load) }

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

/// GP-0374: Bild am Anfang jeder Essenszeile: das eigene Foto, rund. Ohne Foto ein kleiner weißer Teller mit einem hellblauen
/// Stück, so groß wie der Anteil der Mahlzeit am Tag. Zeigt nie eine erfundene Speise; ohne Zahl bleibt der Teller leer.
struct Z2FoodImage: View {
    var data: Data? = nil
    /// Kalorien der Mahlzeit; `nil` = nicht bekannt oder nicht zu zeigen (Schutzfall, zahlenarm).
    var kcal: Double? = nil
    var side: CGFloat = 56
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: side, height: side)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(style.primaryText.color.opacity(0.12), lineWidth: 1))
            } else {
                ZStack {
                    Circle().fill(Z2PlateTone.porcelain.color)
                    Circle().strokeBorder(Z2PlateTone.ring.color, lineWidth: 1.4)
                    if let share = Self.share(kcal: kcal) {
                        Z2PlatePiece(start: 0, end: share)
                            .fill(Z2PlateTone.pieceSmall.color)
                            .padding(side * 0.1)
                    }
                }
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    /// Anteil am vollen Teller: das Ende des Zielbereichs, sonst das Tagesziel (`Z2PlateScale`).
    static func share(kcal: Double?, full: Double = Z2PlateScale.full) -> Double? {
        guard let kcal, kcal > 0, kcal.isFinite, full > 0 else { return nil }
        return min(max(kcal / full, 0.01), 1)
    }
}

/// Was ein voller Teller bedeutet, für Bilder außerhalb von „Heute“ (Listen, Suche). „Heute“ setzt den Wert, sobald Plan und
/// Zielbereich feststehen; davor gilt ein üblicher Wert. Nur für das kleine Bild, nie für eine Zahl.
enum Z2PlateScale {
    static let key = "gp374.plate.full"
    static let fallback: Double = 2_600

    static var full: Double { full(defaults: .standard) }

    static func full(defaults: UserDefaults) -> Double {
        let value: Double = defaults.double(forKey: key)
        return value > 500 && value.isFinite ? value : fallback
    }

    static func set(_ value: Double, defaults: UserDefaults = .standard) {
        guard value.isFinite, value > 500, abs(defaults.double(forKey: key) - value) > 0.5 else { return }
        defaults.set(value, forKey: key)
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
}
