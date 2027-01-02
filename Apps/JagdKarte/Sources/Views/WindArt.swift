import SwiftUI
import MapKit
import PhotoCore

// Das Bild der App: der eigene Geruch als Fahne am Sitz. Dieselbe Form steht auf der echten Karte (MapScreen), in jedem Ausschnitt des Reviers
// (RevierCutout). Regel: Die Fahne zeigt, wohin der Geruch zieht, der Keil am Kranz und jedes Wort („aus SW“), woher der Wind kommt.

/// Gemeinsame Zeichenteile für alle Bilder der App.
enum WindArt {
    /// Punkt der Fahnenform (längs, quer; 1 = ganze Länge) auf dem Bildschirm.
    static func place(_ p: CGPoint, from c: CGPoint, length: CGFloat, bearing: Double) -> CGPoint {
        let a = CGFloat((bearing - 90) * .pi / 180)
        let x = p.x * length, y = p.y * length
        return CGPoint(x: c.x + x * cos(a) - y * sin(a), y: c.y + x * sin(a) + y * cos(a))
    }

    static func shape(at c: CGPoint, length: CGFloat, bearing: Double) -> Path {
        var shape = Path()
        shape.move(to: c)
        for p in ScentPlume.outline { shape.addLine(to: place(p, from: c, length: length, bearing: bearing)) }
        shape.closeSubpath()
        return shape
    }

    /// Verlauf der Fahne: am Sitz dicht, an der Spitze fast durchsichtig. Ein einziger Verlauf, keine Stufen.
    static func fade(_ color: Color) -> Gradient { Gradient(colors: [color.opacity(0.78), color.opacity(0.4), color.opacity(0.05)]) }

    /// Geruchsfahne: am Sitz dicht, nach außen auslaufend; `bearing` ist die Richtung, in die der Geruch zieht.
    static func plume(_ ctx: GraphicsContext, at c: CGPoint, length: CGFloat, bearing: Double, color: Color, lineWidth: CGFloat = 1.5) {
        let tip = place(CGPoint(x: 1, y: 0), from: c, length: length, bearing: bearing)
        ctx.fill(shape(at: c, length: length, bearing: bearing), with: .linearGradient(fade(color), startPoint: c, endPoint: tip))
        // Kleine Fahnen bleiben ohne Fäden, sonst verschwimmen sie.
        if length > 64 { threads(ctx, at: c, length: length, bearing: bearing, color: color.opacity(0.85), lineWidth: lineWidth) }
    }

    /// Drei Windfäden in der Fahne.
    static func threads(_ ctx: GraphicsContext, at c: CGPoint, length: CGFloat, bearing: Double, color: Color, lineWidth: CGFloat = 1.5) {
        for thread in ScentPlume.threads {
            var line = Path()
            line.addLines(thread.map { place($0, from: c, length: length, bearing: bearing) })
            ctx.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
    }

    /// Sitz in kleinen Bildern: das Urteil als Zeichen im Kreis (Haken, Halbkreis, Kreuz), damit nie nur die Farbe spricht. Ohne Urteil der Hochsitz.
    /// `isQuiet`: nur Umriss und Zeichen in der Farbe statt der vollen Scheibe, für Sitze, die neben der Empfehlung nicht passen.
    static func seat(_ ctx: GraphicsContext, at c: CGPoint, radius r: CGFloat, fit: WindFit, isQuiet: Bool = false) {
        func disc(_ r: CGFloat) -> Path { Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)) }
        let color = fit == .unknown ? AppRecipe.ink : AppRecipe.flagColor(fit), sign = isQuiet ? color : AppRecipe.page
        ctx.fill(disc(r + max(1.2, r * 0.18)), with: .color(AppRecipe.page))
        if isQuiet { ctx.stroke(disc(r - 0.8), with: .color(color), lineWidth: 1.6) } else { ctx.fill(disc(r), with: .color(color)) }
        func line(_ points: [CGPoint]) -> Path { Path { $0.addLines(points.map { CGPoint(x: c.x + $0.x * r, y: c.y + $0.y * r) }) } }
        let pen = StrokeStyle(lineWidth: max(1.4, r * 0.24), lineCap: .round, lineJoin: .round)
        switch fit {
        case .good:
            ctx.stroke(line([CGPoint(x: -0.42, y: 0.04), CGPoint(x: -0.12, y: 0.36), CGPoint(x: 0.44, y: -0.3)]), with: .color(sign), style: pen)
        case .borderline:
            var half = Path()
            // Immer rechts die Farbe, links der Grund, wie das Zeichen neben „knapp“.
            half.addArc(center: c, radius: r * (isQuiet ? 0.56 : 0.76), startAngle: .degrees(isQuiet ? -90 : 90), endAngle: .degrees(isQuiet ? 90 : 270), clockwise: false)
            half.closeSubpath()
            ctx.fill(half, with: .color(sign))
        case .bad:
            ctx.stroke(line([CGPoint(x: -0.34, y: -0.34), CGPoint(x: 0.34, y: 0.34)]), with: .color(sign), style: pen)
            ctx.stroke(line([CGPoint(x: 0.34, y: -0.34), CGPoint(x: -0.34, y: 0.34)]), with: .color(sign), style: pen)
        case .unknown:
            let side = r * 1.35
            let glyph = SeatGlyph().path(in: CGRect(x: c.x - side / 2, y: c.y - side / 2, width: side, height: side))
            ctx.stroke(glyph, with: .color(AppRecipe.page), style: StrokeStyle(lineWidth: max(1, side * 0.088), lineCap: .round, lineJoin: .round))
        }
    }

    /// Geglätteter Linienzug durch Punkte (für die Zeichnung der Begrüßung).
    static func smooth(_ p: [CGPoint], tension k: CGFloat, closed: Bool) -> Path {
        var path = Path()
        guard p.count > 2 else { return path }
        let n = p.count
        func at(_ i: Int) -> CGPoint { closed ? p[(i + n) % n] : p[min(max(i, 0), n - 1)] }
        path.move(to: p[0])
        for i in 0..<(closed ? n : n - 1) {
            let a = at(i - 1), b = at(i), c = at(i + 1), e = at(i + 2)
            path.addCurve(to: c, control1: CGPoint(x: b.x + (c.x - a.x) * k / 3, y: b.y + (c.y - a.y) * k / 3),
                          control2: CGPoint(x: c.x - (e.x - b.x) * k / 3, y: c.y - (e.y - b.y) * k / 3))
        }
        if closed { path.closeSubpath() }
        return path
    }
}

/// Eigenes Zeichen für jeden Sitz: Hochsitz mit Dach, Kanzel, Beinen und Sprossen (Raster 24).
struct SeatGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let x0 = rect.midX - 12 * s, y0 = rect.midY - 12 * s
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x0 + x * s, y: y0 + y * s) }
        var path = Path()
        path.addLines([p(4.6, 5.4), p(19.4, 3.4)])
        path.addLines([p(7, 5.3), p(7, 11.3), p(17, 11.3), p(17, 3.9)])
        path.addLines([p(8.2, 11.3), p(5, 21)])
        path.addLines([p(15.8, 11.3), p(19, 21)])
        path.addLines([p(7, 15), p(17, 15)])
        path.addLines([p(5.9, 18.4), p(18.1, 18.4)])
        return path
    }
}

struct SeatIcon: View {
    var size: CGFloat = 25
    /// Strichstärke im Raster 24.
    var line: CGFloat = 1.8

    var body: some View {
        SeatGlyph().stroke(style: StrokeStyle(lineWidth: line * size / 24, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Zeichen „Revier“: Vieleck mit Eckpunkten.
struct GroundGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let points = [CGPoint(x: 8, y: 5), CGPoint(x: 17, y: 4.5), CGPoint(x: 20.5, y: 13), CGPoint(x: 15, y: 19.5), CGPoint(x: 6, y: 17.5), CGPoint(x: 3.5, y: 10.5)]
            .map { CGPoint(x: rect.midX + ($0.x - 12) * s, y: rect.midY + ($0.y - 12) * s) }
        var path = Path()
        for (i, a) in points.enumerated() {
            let b = points[(i + 1) % points.count]
            let length = max(hypot(b.x - a.x, b.y - a.y), 0.1), r = 1.7 * s
            path.addEllipse(in: CGRect(x: a.x - r, y: a.y - r, width: 2 * r, height: 2 * r))
            let dx = (b.x - a.x) / length * r, dy = (b.y - a.y) / length * r
            path.move(to: CGPoint(x: a.x + dx, y: a.y + dy))
            path.addLine(to: CGPoint(x: b.x - dx, y: b.y - dy))
        }
        return path
    }
}

/// Bringt Koordinaten eines Reviers maßstabsgetreu in eine Bildfläche (Norden oben).
struct RevierFit {
    private let midLat: Double
    private let midLon: Double
    /// Längengrade werden zum Pol hin schmaler: mit cos(Breite) ausgleichen, sonst ist das Revier zu breit.
    private let narrow: Double
    /// Bildpunkte je Breitengrad.
    let scale: Double
    private let mid: CGPoint

    init?(_ points: [Coord], size: CGSize, padding: CGFloat, shift: CGFloat = 0) {
        guard points.count >= 3,
              let minLat = points.map(\.lat).min(), let maxLat = points.map(\.lat).max(),
              let minLon = points.map(\.lon).min(), let maxLon = points.map(\.lon).max() else { return nil }
        midLat = (minLat + maxLat) / 2
        midLon = (minLon + maxLon) / 2
        narrow = cos(midLat * .pi / 180)
        let w = max((maxLon - minLon) * narrow, 1e-9), h = max(maxLat - minLat, 1e-9)
        scale = min(Double(max(size.width - 2 * padding, 8)) / w, Double(max(size.height - 2 * padding, 8)) / h)
        mid = CGPoint(x: size.width / 2 + shift, y: size.height / 2)
    }

    /// Ausschnitt um einen Punkt, `radius` Bildpunkte entsprechen `meters` Metern.
    init(around c: Coord, meters: Double, radius: CGFloat, mid: CGPoint) {
        midLat = c.lat
        midLon = c.lon
        narrow = cos(c.lat * .pi / 180)
        scale = Double(radius) / (meters / 111_320)
        self.mid = mid
    }

    func point(_ c: Coord) -> CGPoint {
        CGPoint(x: mid.x + CGFloat((c.lon - midLon) * narrow * scale), y: mid.y - CGFloat((c.lat - midLat) * scale))
    }

    /// Umkehrung von `point`: welche Stelle liegt an diesem Bildpunkt?
    func coord(at p: CGPoint) -> Coord {
        Coord(lat: midLat - Double(p.y - mid.y) / scale, lon: midLon + Double(p.x - mid.x) / scale / narrow)
    }

    func length(meters: Double) -> CGFloat { CGFloat(meters / 111_320 * scale) }

    func path(_ points: [Coord]) -> Path {
        var p = Path()
        p.addLines(points.map { point($0) })
        p.closeSubpath()
        return p
    }
}

/// Wie die App Apples Karte abstimmt: kräftig auf Übersichten (laufende Karte, Strecke, Ebenen), blass (`isCalm`) hinter Wind und Geruch, sonst
/// stünden Fahne und grüner Bogen Grün auf Grün. Auf Übersichten wird die Farbe zurückgenommen und der Unterschied in der Helligkeit verstärkt:
/// Waldkanten, Wege und Wasser sind klar, die kräftigsten Farben sind Fahnen und Sitze. Dazugezeichnet wird nichts.
enum MapTone {
    /// Erst Sättigung und Farbton, dann Helligkeit (addiert), dann Kontrast um die Mitte, wie die gleichnamigen SwiftUI-Schritte.
    struct Look: Equatable {
        var saturation = 1.0
        var brightness = 0.0
        var contrast = 1.0
        /// Drehung des Farbtons in Grad; Grau, Schwarz und Weiß bleiben, wie sie sind.
        var hue = 0.0

        /// Ein Grauwert (0…1) nach der Abstimmung.
        func shown(_ value: Double) -> Double { min(max((value + brightness - 0.5) * contrast + 0.5, 0), 1) }
        /// Gegenrechnung für Fahnen, Sitze und Namen, die in der laufenden Karte stecken und ihre eigenen Farben behalten.
        func undone(_ value: Double) -> Double { (value - 0.5) / contrast + 0.5 - brightness }
    }

    /// Weiß bleibt weiß, Wald und Wasser werden dunkler, aber nicht bunter. Sättigung mal Kontrast bleibt über 1: Weniger ließe sich für das Rot der
    /// Sitze nicht mehr zurückrechnen (`mapLookUndone`), es würde matt.
    /// Der Kontrast bleibt klein: Er streckt auch die weichen Säume, die Apple um seine Kartennamen zeichnet, und macht daraus harte Stufen (bei 1,6 zu sehen).
    static let day = Look(saturation: 0.8, brightness: -0.115, contrast: 1.3)
    /// Nimmt am Tag Farbe heraus, ohne die Zeichen zu berühren: liegt in der laufenden Karte unter den Namen.
    static let dayTint = Color.white.opacity(0.2)
    /// Bäche, Wege und Straßen heben sich vom Wald ab, der Grund bleibt dunkel. Die Drehung des Farbtons macht aus Apples Petrol Waldgrün und aus seinem
    /// fast violetten Wasser ein gedämpftes Blau. Eine warme Fläche darüber nahm zwar das Petrol, färbte das Wasser aber dunkelviolett.
    static let night = Look(saturation: 1.2, brightness: 0.12, contrast: 1.5, hue: -20)

    /// Luftbilder bleiben, wie sie sind.
    static func look(_ kind: MapKind, dark: Bool, isCalm: Bool = false, isBold: Bool = false) -> Look {
        guard kind == .standard, !isCalm else { return Look() }
        return dark ? (isBold ? boldNight : night) : day
    }

    /// Neue Gestaltung bei Nacht: weniger Farbe. Mit `night` fiel das Rot im Wald auf null, Wald und Feld wurden zu derselben grünen Fläche.
    /// Helligkeit und Kontrast bleiben wie in `night`, der Schleier außerhalb rechnet damit.
    static let boldNight = Look(saturation: 0.85, brightness: night.brightness, contrast: night.contrast, hue: night.hue)

    /// Nur nachts: dämpft das Grün. So schwach, dass Wasser blau bleibt.
    static let nightTint = Color(red: 0.28, green: 0.18, blue: 0.12).opacity(0.2)
    /// Dasselbe in der neuen Gestaltung, durchsichtiger: Das Gelände bleibt zu sehen.
    static let boldNightTint = Color(red: 0.28, green: 0.18, blue: 0.12).opacity(0.08)

    /// Der blasse Ton auf einem fertigen Kartenbild. Am Tag ein heller Schleier, der auch fremde Ortsnamen zurücknimmt; nachts wird der Farbton
    /// getauscht und das Bild abgedunkelt.
    static func paintCalm(_ context: CGContext, _ area: CGRect, dark: Bool) {
        context.saveGState()
        if dark {
            context.setBlendMode(.color)
            context.setFillColor(UIColor(red: 0.15, green: 0.24, blue: 0.16, alpha: 0.5).cgColor)
            context.fill(area)
            context.setBlendMode(.multiply)
            context.setFillColor(UIColor(white: 0.74, alpha: 1).cgColor)
            context.fill(area)
        } else {
            context.setFillColor(UIColor(red: 0.97, green: 0.98, blue: 0.94, alpha: 0.50).cgColor)
            context.fill(area)
        }
        context.restoreGState()
    }

    /// `dayTint` auf einem fertigen Kartenbild.
    static func paintDay(_ context: CGContext, _ area: CGRect) {
        context.saveGState()
        context.setFillColor(UIColor(white: 1, alpha: 0.2).cgColor)
        context.fill(area)
        context.restoreGState()
    }

    /// `nightTint` auf einem fertigen Kartenbild; den Farbton dreht danach `night`, wie auf der laufenden Karte.
    static func paintNight(_ context: CGContext, _ area: CGRect) {
        context.saveGState()
        context.setFillColor(UIColor(red: 0.28, green: 0.18, blue: 0.12, alpha: 0.2).cgColor)
        context.fill(area)
        context.restoreGState()
    }
}

extension View {
    func mapLook(_ look: MapTone.Look) -> some View {
        saturation(look.saturation).hueRotation(.degrees(look.hue)).brightness(look.brightness).contrast(look.contrast)
    }

    /// Hebt `mapLook` für ein Zeichen in der laufenden Karte wieder auf: dieselben Schritte rückwärts.
    func mapLookUndone(_ look: MapTone.Look) -> some View {
        contrast(1 / look.contrast).brightness(-look.brightness).hueRotation(.degrees(-look.hue)).saturation(1 / look.saturation)
    }
}

/// Kartenbilder von Apple für die Ausschnitte des Reviers, einmal geholt und gemerkt.
@MainActor
final class MapImages {
    static let shared = MapImages()
    private var cache: [String: UIImage] = [:]

    static func key(_ a: Coord, _ b: Coord, _ size: CGSize, dark: Bool, kind: MapKind = .standard, isCalm: Bool = false,
                    hasFineNames: Bool = false) -> String {
        String(format: "%.5f %.5f %.5f %.5f %d %d %d ", a.lat, a.lon, b.lat, b.lon, Int(size.width.rounded()), Int(size.height.rounded()), dark ? 1 : 0)
            + kind.rawValue + (isCalm ? " calm" : "") + (hasFineNames ? " fine" : "")
    }

    func cached(_ key: String) -> UIImage? { cache[key] }

    /// So hoch ist der Streifen am unteren Rand, in dem Apple sein Zeichen zeichnet. Er wird mitgeholt und abgeschnitten, damit weder Grenze noch
    /// Zuschnitt das Zeichen halbieren; die Herkunft steht dafür ganz als `MapCredit` am Bild.
    private static let markStrip: CGFloat = 40

    /// Wohin das geholte Bild gezeichnet wird, damit seine Punkte `first` und `last` genau auf den Ecken der Fläche liegen.
    static func placement(first: CGPoint, last: CGPoint, image: CGSize, in size: CGSize) -> CGRect? {
        let w = last.x - first.x, h = last.y - first.y
        guard w > 1, h > 1 else { return nil }
        let sx = size.width / w, sy = size.height / h
        return CGRect(x: -first.x * sx, y: -first.y * sy, width: image.width * sx, height: image.height * sy)
    }

    /// So viel größer wird ein Bild geholt und dann verkleinert. Winzige Flächen kämen sonst aus groben, unscharfen Kacheln. Apples Namen lassen sich
    /// nicht abschalten; mit `hasFineNames` werden sie so klein, dass sie unter Sitzen und Grenzen nicht mehr halb hervorschauen.
    static func detail(_ kind: MapKind, width: CGFloat, hasFineNames: Bool) -> CGFloat {
        if hasFineNames { return 3 }
        guard width < 120 else { return 1 }
        return kind == .standard ? 3 : 2
    }

    /// Kartenbild genau zwischen der Ecke oben links `a` und unten rechts `b`. `nil` ohne Netz: Dann bleibt die ruhige Fläche stehen.
    func image(from a: Coord, to b: Coord, size: CGSize, dark: Bool, kind: MapKind = .standard, isCalm: Bool = false,
               hasFineNames: Bool = false) async -> UIImage? {
        let key = Self.key(a, b, size, dark: dark, kind: kind, isCalm: isCalm, hasFineNames: hasFineNames)
        if let known = cache[key] { return known }
        // Foto „ohne Netz“: auch dann kein Bild, wenn der Rechner verbunden ist.
        guard !ScreenshotSupport.offline, a.isValid, b.isValid, size.width > 8, size.height > 8 else { return nil }
        let p = MKMapPoint(a.clCoordinate), q = MKMapPoint(b.clCoordinate)
        let detail = Self.detail(kind, width: size.width, hasFineNames: hasFineNames)
        // Große Bilder dreifach geholt haben schon genug Bildpunkte.
        let density: CGFloat = hasFineNames ? 1 : 3
        let options = MKMapSnapshotter.Options()
        options.mapRect = MKMapRect(x: min(p.x, q.x), y: min(p.y, q.y), width: abs(p.x - q.x),
                                    height: abs(p.y - q.y) * Double((size.height + Self.markStrip) / size.height))
        options.size = CGSize(width: size.width * detail, height: (size.height + Self.markStrip) * detail)
        options.mapType = kind.imageType
        options.pointOfInterestFilter = .excludingAll
        options.traitCollection = UITraitCollection(traitsFrom: [
            UITraitCollection(userInterfaceStyle: dark ? .dark : .light), UITraitCollection(displayScale: density)
        ])
        guard let shot = try? await MKMapSnapshotter(options: options).start(),
              // Apple darf den Ausschnitt anpassen: Darum zählt, wo die Ecken im fertigen Bild wirklich liegen.
              let target = Self.placement(first: shot.point(for: a.clCoordinate), last: shot.point(for: b.clCoordinate), image: shot.image.size, in: size)
        else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        let picture = UIGraphicsImageRenderer(size: size, format: format).image { context in
            context.cgContext.interpolationQuality = .high
            shot.image.draw(in: target)
            let area = CGRect(origin: .zero, size: size)
            if kind == .standard, isCalm {
                MapTone.paintCalm(context.cgContext, area, dark: dark)
            } else if kind == .standard, dark {
                MapTone.paintNight(context.cgContext, area)
            } else if kind == .standard {
                MapTone.paintDay(context.cgContext, area)
            }
        }
        if cache.count > 40 { cache.removeAll() }
        cache[key] = picture
        return picture
    }
}

/// Stück der Apple-Karte hinter einer Zeichnung; ohne Netz eine ruhige Fläche.
struct MapImage: View {
    let fit: RevierFit
    let size: CGSize
    var kind = MapKind.standard
    /// Blass, wo Wind oder Geruch darüber gezeigt wird.
    var isCalm = false
    /// Apples Namen ganz klein, wo Sitze und Grenzen eng stehen.
    var hasFineNames = false
    /// Meldet nach jedem Holen, ob ein Kartenbild da ist: Ohne Bild gehört auch kein Hinweis auf seine Herkunft daneben.
    var onLoad: ((Bool) -> Void)?
    @Environment(\.colorScheme) private var scheme
    @Environment(NetState.self) private var net: NetState?
    @State private var image: UIImage?

    var body: some View {
        let a = fit.coord(at: .zero), b = fit.coord(at: CGPoint(x: size.width, y: size.height))
        let dark = scheme == .dark
        let key = MapImages.key(a, b, size, dark: dark, kind: kind, isCalm: isCalm, hasFineNames: hasFineNames)
        ZStack {
            AppRecipe.soft
            if let picture = MapImages.shared.cached(key) ?? image {
                Image(uiImage: picture).resizable().mapLook(MapTone.look(kind, dark: dark, isCalm: isCalm))
            }
        }
        .frame(width: size.width, height: size.height)
        // Kommt das Netz wieder, wird das fehlende Bild geholt.
        .task(id: key + (net?.isOnline == false ? "-" : "+")) {
            image = nil
            let loaded = await MapImages.shared.image(from: a, to: b, size: size, dark: dark, kind: kind, isCalm: isCalm,
                                                      hasFineNames: hasFineNames)
            // Abgelöst durch einen neueren Ausschnitt: Der meldet sich selbst.
            guard !Task.isCancelled else { return }
            image = loaded
            onLoad?(loaded != nil)
        }
        .accessibilityHidden(true)
    }
}

/// Ein Sitz in einem gezeichneten Revier.
struct SeatMark {
    var coord: Coord
    var name: String
    var goodWinds: [WindDir]

    init(coord: Coord, name: String, goodWinds: [WindDir]) {
        self.coord = coord
        self.name = name
        self.goodWinds = goodWinds
    }

    init(_ f: Facility) { self.init(coord: f.coord, name: f.name, goodWinds: f.goodWinds) }
}

/// Ort eines Eintrags mit der Wildart; der jüngste steht schwarz und größer da.
struct SpotMark {
    var coord: Coord
    var species: Species
    var isLatest = false
}

/// Das eigene Revier, aus der Karte ausgeschnitten: Kartenbild nur innerhalb der Grenze, darüber Sitze mit Fahne oder die Orte der Strecke.
struct RevierCutout: View {
    let boundary: [Coord]
    var seats: [SeatMark] = []
    var wind: WindDir?
    var strength: Int?
    var spots: [SpotMark] = []
    var markRadius: CGFloat = 10
    /// Fahnen dürfen über den Rand des Bildes stehen.
    private static let over: CGFloat = 30

    var body: some View {
        GeometryReader { g in
            if let fit = RevierFit(boundary, size: g.size, padding: 1.5) {
                let border = fit.path(boundary)
                MapImage(fit: fit, size: g.size, isCalm: wind != nil).clipShape(border)
                Canvas { ctx, _ in
                    var c = ctx
                    c.translateBy(x: Self.over, y: Self.over)
                    c.stroke(border, with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: 2.2, lineJoin: .round))
                    drawSeats(c, fit)
                    drawSpots(c, fit)
                }
                .padding(-Self.over)
            }
        }
        .accessibilityHidden(true)
    }

    private func drawSeats(_ ctx: GraphicsContext, _ fit: RevierFit) {
        let length = fit.length(meters: ScentFlag.length(strength))
        if let wind {
            for s in seats {
                let rating = WindFit.rate(wind: wind, good: s.goodWinds)
                WindArt.plume(ctx, at: fit.point(s.coord), length: length, bearing: wind.scentDegrees, color: AppRecipe.flagColor(rating))
            }
        }
        for s in seats { WindArt.seat(ctx, at: fit.point(s.coord), radius: markRadius, fit: WindFit.rate(wind: wind, good: s.goodWinds)) }
    }

    private func drawSpots(_ ctx: GraphicsContext, _ fit: RevierFit) {
        let radii: [CGFloat] = spots.map { $0.isLatest ? 15 : 11 }
        let points = SpotLayout.kept(spots.map { fit.point($0.coord) }, radii: radii, fixed: spots.firstIndex { $0.isLatest }, inside: boundary.map { fit.point($0) })
        let all = Array(zip(spots, points))
        // Das jüngste Stück zuletzt, damit es obenauf liegt.
        for (spot, p) in all where !spot.isLatest { TrackArt.disc(ctx, spot.species, at: p, radius: 11, isLatest: false) }
        for (spot, p) in all where spot.isLatest { TrackArt.disc(ctx, spot.species, at: p, radius: 15, isLatest: true) }
    }
}

/// Blasser Umriss eines Reviers, solange es nichts zu zeigen gibt. Ohne Kartenbild. Gepunktete Kreise zeigen, was hier einmal liegt.
struct GroundOutline: View {
    enum Places { case none, species, seats }

    let boundary: [Coord]
    var places = Places.none
    private static let species: [Species] = [.reh, .schwarzwild, .fuchs, .rotwild]
    private static let size: CGFloat = 46

    /// Vier freie Stellen im Revier, weit genug auseinander; ein schmales Revier bekommt weniger.
    static func spots(_ boundary: [Coord], _ fit: RevierFit, in size: CGSize) -> [CGPoint] {
        let wanted: [(x: CGFloat, y: CGFloat)] = [(0.27, 0.27), (0.7, 0.33), (0.33, 0.72), (0.72, 0.68), (0.5, 0.2), (0.5, 0.8), (0.2, 0.5), (0.8, 0.5)]
        var result: [CGPoint] = []
        for part in wanted where result.count < 4 {
            let p = CGPoint(x: size.width * part.x, y: size.height * part.y)
            guard Geo.contains(boundary, fit.coord(at: p)), !result.contains(where: { hypot($0.x - p.x, $0.y - p.y) < Self.size + 12 }) else { continue }
            result.append(p)
        }
        return result
    }

    var body: some View {
        GeometryReader { g in
            if let fit = RevierFit(boundary, size: g.size, padding: 2) {
                fit.path(boundary).fill(AppRecipe.soft)
                fit.path(boundary).stroke(AppRecipe.other, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round, dash: [0.1, 6]))
                if places != .none {
                    ForEach(Array(Self.spots(boundary, fit, in: g.size).enumerated()), id: \.offset) { item in
                        place(item.offset).position(item.element)
                    }
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func place(_ index: Int) -> some View {
        Circle().fill(AppRecipe.page)
            .overlay(Circle().strokeBorder(AppRecipe.other, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.1, 5])))
            .overlay {
                if places == .seats {
                    SeatIcon(size: 26).foregroundStyle(AppRecipe.other)
                } else {
                    TrackIcon(species: Self.species[index % Self.species.count], size: 32, color: AppRecipe.other)
                }
            }
            .frame(width: Self.size, height: Self.size)
    }
}

/// Einträge an fast derselben Stelle auseinanderrücken, damit jeder Punkt zu sehen ist.
enum SpotLayout {
    static func spread(_ points: [CGPoint], gap: CGFloat = 14) -> [CGPoint] { separate(points, fixed: nil) { _, _ in gap } }

    /// Marken verschiedener Größe mit `air` Punkten Luft dazwischen. `fixed` bleibt an seiner Stelle, die anderen weichen.
    static func spread(_ points: [CGPoint], radii: [CGFloat], fixed: Int?, air: CGFloat = 4) -> [CGPoint] {
        guard radii.count == points.count else { return points }
        return separate(points, fixed: fixed) { radii[$0] + radii[$1] + air }
    }

    /// Zeichen auf der laufenden Karte, die sich sonst verdecken: Sie rücken höchstens `limit` Punkte zur Seite, damit jedes an seinem Ort bleibt.
    static func nudged(_ points: [CGPoint], radii: [CGFloat], fixed: Int?, limit: CGFloat = 16) -> [CGPoint] {
        zip(points, spread(points, radii: radii, fixed: fixed, air: 1)).map { from, to in
            let dx = to.x - from.x, dy = to.y - from.y, far = hypot(dx, dy)
            guard far > limit else { return to }
            return CGPoint(x: from.x + dx / far * limit, y: from.y + dy / far * limit)
        }
    }

    /// Wie `spread`, aber keine Marke ragt über die Reviergrenze: Was hinausgeschoben würde, rückt nach innen und die Nachbarn weichen.
    /// Reicht der Platz nicht, zählt die Grenze mehr als die Luft zwischen den Marken.
    static func kept(_ points: [CGPoint], radii: [CGFloat], fixed: Int?, inside border: [CGPoint]) -> [CGPoint] {
        var result = spread(points, radii: radii, fixed: fixed)
        guard border.count >= 3, radii.count == points.count else { return result }
        var area = Path()
        area.addLines(border)
        area.closeSubpath()
        for round in 0..<12 {
            // Drei Punkte Rand: halbe Grenzlinie und etwas Luft.
            let pulled: [CGPoint] = zip(result, radii).map { inland($0, room: $1 + 3, border: border, area: area) }
            let isDone = zip(result, pulled).allSatisfy { hypot($0.x - $1.x, $0.y - $1.y) < 0.1 }
            result = isDone || round == 11 ? pulled : spread(pulled, radii: radii, fixed: fixed)
            if isDone { break }
        }
        return result
    }

    /// Der Punkt, mindestens `room` von der Grenze nach innen gerückt.
    private static func inland(_ p: CGPoint, room: CGFloat, border: [CGPoint], area: Path) -> CGPoint {
        var nearest = p, distance = CGFloat.infinity
        for i in border.indices {
            let a = border[i], b = border[(i + 1) % border.count]
            let dx = b.x - a.x, dy = b.y - a.y, whole = dx * dx + dy * dy
            let part = whole > 0 ? min(max(((p.x - a.x) * dx + (p.y - a.y) * dy) / whole, 0), 1) : 0
            let q = CGPoint(x: a.x + part * dx, y: a.y + part * dy), far = hypot(p.x - q.x, p.y - q.y)
            if far < distance { nearest = q; distance = far }
        }
        let side: CGFloat = area.contains(p) ? 1 : -1
        // Genau auf der Linie gibt es keine Richtung: Dann bleibt die Marke, wo sie ist.
        guard distance > 0.01, side * distance < room - 0.05 else { return p }
        return CGPoint(x: nearest.x + (p.x - nearest.x) / distance * side * room, y: nearest.y + (p.y - nearest.y) / distance * side * room)
    }

    private static func separate(_ points: [CGPoint], fixed: Int?, _ need: (Int, Int) -> CGFloat) -> [CGPoint] {
        var result = points
        guard points.count > 1, points.count <= 60 else { return points }
        for _ in 0..<40 {
            var moved = false
            for i in result.indices {
                for j in result.indices where j > i {
                    let gap = need(i, j)
                    var dx = result[j].x - result[i].x, dy = result[j].y - result[i].y
                    var distance = hypot(dx, dy)
                    guard distance < gap - 0.05 else { continue }
                    if distance < 0.01 {
                        // Genau dieselbe Stelle: jedes Paar in eine andere Richtung.
                        let angle = CGFloat(i * 7 + j) * 2.4
                        dx = cos(angle)
                        dy = sin(angle)
                        distance = 1
                    }
                    let push = (gap - min(distance, gap)) / 2 + 0.05
                    let ux = dx / distance, uy = dy / distance
                    let first: CGFloat = i == fixed ? 0 : j == fixed ? 2 : 1, second = 2 - first
                    result[i].x -= ux * push * first
                    result[i].y -= uy * push * first
                    result[j].x += ux * push * second
                    result[j].y += uy * push * second
                    moved = true
                }
            }
            if !moved { break }
        }
        return result
    }
}

/// Beispiele für Leerzustände und die Bezahlseite.
enum SampleGround {
    static let boundary = DemoData.boundary
    static var seats: [SeatMark] {
        DemoData.seats.filter { $0.kind.isSeat }.map { SeatMark(coord: $0.coord, name: $0.name, goodWinds: $0.winds) }
    }

    /// Zweites Beispiel-Revier „Erlengrund“: Ecken in Metern östlich und nördlich seiner Mitte.
    static let neighbourSize = CGSize(width: 1680, height: 1620)
    private static let corners: [(Double, Double)] = [
        (-700, 520), (-360, 820), (90, 700), (380, 860), (760, 560), (640, 180), (820, -200), (520, -640), (60, -520), (-240, -760),
        (-620, -560), (-560, -120), (-860, 140)
    ]
    private static let neighbourWinds: [(Double, Double, WindDir)] = [(-330, 560, .n), (420, 430, .sw), (120, -260, .sw)]

    /// Dasselbe Beispiel um eine beliebige Mitte, `scale` 1 = wirkliche Größe.
    static func neighbour(around c: Coord, scale: Double) -> (boundary: [Coord], seats: [SeatMark]) {
        func spot(_ east: Double, _ north: Double) -> Coord {
            Coord(lat: c.lat + north * scale / 111_320, lon: c.lon + east * scale / (111_320 * cos(c.lat * .pi / 180)))
        }
        return (boundary: corners.map { spot($0.0, $0.1) },
                seats: neighbourWinds.map { SeatMark(coord: spot($0.0, $0.1), name: "", goodWinds: [$0.2]) })
    }
}

/// Windrose um einen Sitz: Kranz, gute Richtungen als grüner Bogen, schwarzes Dreieck auf der Seite, von der der Wind kommt, weißes für später.
struct WindRing: View {
    /// `main`: die vier Hauptrichtungen, dazu nur die guten und die, von denen der Wind kommt.
    enum Labels { case none, main, all }

    let good: [WindDir]
    let wind: WindDir?
    /// Mitte des Kranzes.
    let radius: CGFloat
    var width: CGFloat = 8
    var labels: Labels = .all
    var labelSize: CGFloat = 14
    /// Aus dieser Richtung kommt der Wind später; `nil` = er dreht nicht.
    var later: WindDir?
    /// „Wind jetzt“, „Wind 16 Uhr“ unter dem Buchstaben, von dem der Wind jetzt und später kommt.
    var notes: [WindDir: String] = [:]
    /// Von der Mitte bis zum Bildrand: So weit dürfen die Worte reichen.
    var reach: CGFloat = 0
    /// Auf Luftbildern: auch die übrigen Himmelsrichtungen in voller Schriftfarbe, Grau ginge im Wald unter.
    var isStrong = false

    private var room: CGFloat { labels == .none ? width / 2 + 4 : labelSize + (notes.isEmpty ? 24 : 40) }

    private var laterSize: CGFloat { max(13, width * 3) }
    private var windSize: CGFloat { max(13, width * (notes.isEmpty || later != nil ? 3 : 3.75)) }

    /// So weit ragt ein Zeiger dieser Länge über die Mitte des Kranzes nach außen.
    static func overhang(_ size: CGFloat) -> CGFloat { size * 0.32 }

    /// Von der Mitte bis zur Mitte eines Buchstabens. `pointer`: Länge des Zeigers an derselben Stelle; davor bleiben 4 Punkte Luft, auch bei zwei
    /// Buchstaben an einer Schräge („SW“).
    static func letterDistance(radius: CGFloat, width: CGFloat, labelSize: CGFloat, pointer: CGFloat?, box: CGSize, bearing: Double) -> CGFloat {
        let usual = radius + width / 2 + labelSize * 0.95 + 2
        guard let pointer else { return usual }
        let a = bearing * .pi / 180
        // Halbe Ausdehnung der Schrift in Richtung des Zeigers; über und unter den Buchstaben ist etwas Luft in der Zeile.
        let across = box.width / 2 * CGFloat(abs(sin(a)))
        let along = box.height * 0.38 * CGFloat(abs(cos(a)))
        return max(usual, radius + overhang(pointer) + 4 + across + along)
    }

    private func pointer(at d: WindDir) -> CGFloat? {
        if d == wind { return windSize }
        return d == later ? laterSize : nil
    }

    var body: some View {
        ZStack {
            Canvas { ctx, size in
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                let ring = Path(ellipseIn: CGRect(x: c.x - radius, y: c.y - radius, width: 2 * radius, height: 2 * radius))
                ctx.stroke(ring, with: .color(AppRecipe.ring), lineWidth: width)
                for d in good {
                    var arc = Path()
                    // 0° = Norden oben, im Uhrzeigersinn; ein halbes Grad Überlappung schließt die Naht zwischen Nachbarn.
                    arc.addArc(center: c, radius: radius, startAngle: .degrees(d.degrees - 113), endAngle: .degrees(d.degrees - 67), clockwise: false)
                    ctx.stroke(arc, with: .color(AppRecipe.flagGood), lineWidth: width)
                }
                guard labels != .none else { return }
                for d in shown {
                    let isGood = good.contains(d)
                    let text = Text(d.title).font(.system(size: labelSize, weight: isGood ? .bold : isStrong ? .semibold : .regular))
                    let letter = text.foregroundColor(isGood ? AppRecipe.good : isStrong ? AppRecipe.ink : AppRecipe.muted)
                    let box = ctx.resolve(letter).measure(in: CGSize(width: 1000, height: 1000))
                    let far = Self.letterDistance(radius: radius, width: width, labelSize: labelSize, pointer: pointer(at: d), box: box, bearing: d.degrees)
                    let p = WindArt.place(CGPoint(x: 1, y: 0), from: c, length: far, bearing: d.degrees)
                    if let note = notes[d] { draw(note, d, letter, at: p, c, ctx, size) } else { ctx.draw(letter, at: p) }
                }
            }
            if let later, later != wind { WindPointer(wind: later, radius: radius, size: laterSize, isLater: true) }
            if let wind { WindPointer(wind: wind, radius: radius, size: windSize) }
        }
        .frame(width: 2 * max(radius + room, reach), height: 2 * (radius + room))
        .accessibilityHidden(true)
    }

    private var shown: [WindDir] {
        labels == .all ? WindDir.allCases : WindDir.allCases.filter { [.n, .e, .s, .w].contains($0) || good.contains($0) || notes[$0] != nil }
    }

    /// Links und rechts neben dem Kranz bündig nach außen und in zwei Zeilen, an den Schrägen bündig nach außen (zweizeilig, wenn es sonst nicht passt), sonst mittig. So läuft nichts in den Ring.
    private func draw(_ note: String, _ d: WindDir, _ letter: Text, at p: CGPoint, _ c: CGPoint, _ ctx: GraphicsContext, _ size: CGSize) {
        let isBeside = d == .w || d == .e
        let side: CGFloat = [.w, .nw, .sw].contains(d) ? -1 : [.e, .ne, .se].contains(d) ? 1 : 0
        let anchor: UnitPoint = side < 0 ? .trailing : side > 0 ? .leading : .center
        let start = max(width / 2 + 7, pointer(at: d).map { Self.overhang($0) + 4 } ?? 0)
        let x = isBeside ? c.x + side * (radius + start) : p.x - side * 5
        if isBeside { ctx.draw(letter, at: CGPoint(x: x, y: p.y), anchor: anchor) } else { ctx.draw(letter, at: p) }
        // Oben über, sonst unter dem Buchstaben, damit nichts auf dem Kranz steht.
        let up: CGFloat = [.n, .ne, .nw].contains(d) ? -1 : 1
        func words(_ line: String, _ size: CGFloat) -> GraphicsContext.ResolvedText {
            ctx.resolve(Text(line).font(.system(size: size, weight: d == wind ? .semibold : .medium)).foregroundColor(AppRecipe.ink))
        }
        func wide(_ line: String) -> CGFloat {
            words(line, labelSize - 1).measure(in: CGSize(width: 1000, height: 1000)).width
        }
        // An den Schrägen bleibt der Seitenrand der App frei.
        let edge: CGFloat = isBeside || side == 0 ? 0 : 12
        let space = side < 0 ? x : side > 0 ? size.width - x : size.width
        let free = max(space - edge, 1)
        // „Vent maintenant“ passt an der Schräge nicht in eine Zeile, dann stehen auch dort zwei.
        let isSplit = isBeside || wide(note) > free
        let lines = isSplit ? note.split(separator: " ", maxSplits: 1).map(String.init) : [note]
        // Über dem Buchstaben wachsen die Zeilen nach oben, nicht in ihn hinein.
        let lift: CGFloat = up < 0 && !isBeside ? CGFloat(lines.count - 1) * labelSize * 1.12 : 0
        for (i, line) in lines.enumerated() {
            // Reicht der Platz trotzdem nicht, wird die Schrift kleiner, nie abgeschnitten („16 Uhr“ läse sich als „6 Uhr“).
            let share = min(1, free / max(wide(line), 1) * 0.98)
            let first = p.y + up * labelSize * 1.2 - lift
            let y = first + CGFloat(i) * labelSize * 1.12
            ctx.draw(words(line, (labelSize - 1) * share), at: CGPoint(x: x, y: y), anchor: anchor)
        }
    }
}

/// Dreieck am Kranz; dreht beim Wechsel des Windes auf dem kürzeren Weg mit.
private struct WindPointer: View {
    let wind: WindDir
    let radius: CGFloat
    /// Länge; die Breite ist gut die Hälfte, so ist die Richtung sofort zu sehen.
    let size: CGFloat
    var isLater = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var turned: Double?

    var body: some View {
        Triangle()
            .fill(isLater ? AppRecipe.page : AppRecipe.ink)
            .overlay(Triangle().stroke(isLater ? AppRecipe.ink : AppRecipe.page, style: StrokeStyle(lineWidth: 1.8, lineJoin: .round)))
            .frame(width: size * 0.62, height: size)
            .offset(y: -radius + size * 0.18)
            .rotationEffect(.degrees(turned ?? wind.degrees))
            .onChange(of: wind) { old, new in
                let from = turned ?? old.degrees
                var step = (new.degrees - from).truncatingRemainder(dividingBy: 360)
                if step > 180 { step -= 360 }
                if step < -180 { step += 360 }
                if reduceMotion { turned = from + step } else { withAnimation(.easeOut(duration: 0.28)) { turned = from + step } }
            }
    }
}

/// Spitze unten: zeigt vom Kranz zur Mitte.
private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addLines([CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY), CGPoint(x: rect.midX, y: rect.maxY)])
        p.closeSubpath()
        return p
    }
}

/// Runder Kartenausschnitt um einen Sitz mit Grenze und Fahnen (Einrichtung).
struct SeatLens: View {
    let center: Coord
    var boundary: [Coord] = []
    let radius: CGFloat
    /// So viele Meter sind es vom Sitz bis zum Rand.
    var reach = 600.0
    /// Fahnen ab dem Sitz: Zugrichtung und Farbe.
    var plumes: [(bearing: Double, color: Color)] = []
    var plumeMeters = 450.0
    let fit: WindFit

    var body: some View {
        let size = CGSize(width: 2 * radius, height: 2 * radius)
        let mid = CGPoint(x: radius, y: radius)
        let map = RevierFit(around: center, meters: reach, radius: radius, mid: mid)
        ZStack {
            MapImage(fit: map, size: size, isCalm: true)
            Canvas { ctx, _ in
                if boundary.count >= 3 {
                    ctx.stroke(map.path(boundary), with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: 2.2, lineJoin: .round))
                }
                let length = min(map.length(meters: plumeMeters), radius - 4)
                for p in plumes { WindArt.plume(ctx, at: mid, length: length, bearing: p.bearing, color: p.color) }
            }
            SeatPin(fit: fit, radius: 18)
        }
        .frame(width: size.width, height: size.height)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}

/// Ein Feld der großen Windrose als Ringstück.
struct RoseField: Shape {
    let bearing: Double
    let inner: CGFloat
    let outer: CGFloat
    /// Halbe Lücke zum Nachbarn.
    var gap: CGFloat = 1.25

    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        func edge(_ r: CGFloat) -> Double { 22.5 - Double(gap / r) * 180 / .pi }
        var p = Path()
        p.addArc(center: c, radius: outer, startAngle: .degrees(bearing - 90 - edge(outer)), endAngle: .degrees(bearing - 90 + edge(outer)), clockwise: false)
        p.addArc(center: c, radius: inner, startAngle: .degrees(bearing - 90 + edge(inner)), endAngle: .degrees(bearing - 90 - edge(inner)), clockwise: true)
        p.closeSubpath()
        return p
    }
}

/// Acht Felder rund um ein Bild zum Antippen: gute Winde eines Sitzes oder der Wind von heute. Bei sehr großer Schrift ein Raster.
struct RosePicker<Center: View>: View {
    let selected: [WindDir]
    let color: Color
    let onColor: Color
    /// Kranz 26 breit um Radius 112.
    var inner: CGFloat = 99
    var outer: CGFloat = 125
    let action: (WindDir) -> Void
    @ViewBuilder var center: Center
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 16) {
                center.accessibilityHidden(true)
                WindGrid(isOn: { selected.contains($0) }, action: action)
            }
        } else {
            ZStack {
                center.accessibilityHidden(true)
                ForEach(WindDir.allCases) { d in field(d) }
            }
            .frame(width: 2 * outer, height: 2 * outer)
        }
    }

    private func field(_ d: WindDir) -> some View {
        let isOn = selected.contains(d)
        let p = WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: (inner + outer) / 2, bearing: d.degrees)
        // Tippfläche reicht nach innen bis auf 44.
        let touch = RoseField(bearing: d.degrees, inner: outer - 44, outer: outer, gap: 0)
        return Button {
            Haptics.tick()
            action(d)
        } label: {
            ZStack {
                RoseField(bearing: d.degrees, inner: inner, outer: outer).fill(isOn ? color : AppRecipe.ring)
                Text(d.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(isOn ? onColor : AppRecipe.ink).offset(x: p.x, y: p.y)
            }
            .contentShape([.interaction, .accessibility], touch)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(d.longTitle)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Der Tag als Band: gelb, solange Büchsenlicht ist, mit einer Marke für jetzt und den Uhrzeiten darunter.
struct DaylightBand: View {
    let day: Astro.Day
    /// `nil` an anderen Tagen.
    let now: Date?

    var body: some View {
        if let scale = DaylightScale(day) {
            GeometryReader { g in
                let w = g.size.width
                let from = scale.dawn * w, to = scale.dusk * w
                Capsule().fill(AppRecipe.ring).frame(height: 10).offset(y: 5)
                Capsule().fill(AppRecipe.yellow).frame(width: to - from, height: 10).offset(x: from, y: 5)
                if let now {
                    let x = min(max(scale.position(now) * w, 2), w - 2)
                    RoundedRectangle(cornerRadius: 1.5).fill(AppRecipe.ink).frame(width: 3, height: 20)
                        .background(RoundedRectangle(cornerRadius: 3).fill(AppRecipe.page).padding(-2))
                        .offset(x: x - 1.5)
                    mark(T("sit.now"), at: x, width: w)
                    if abs(x - from) > 50 { time(day.civilDawn, at: from, width: w) }
                    if abs(x - to) > 50 { time(day.civilDusk, at: to, width: w) }
                } else {
                    time(day.civilDawn, at: from, width: w)
                    time(day.civilDusk, at: to, width: w)
                }
            }
            .frame(height: 42)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityHidden(true)
        }
    }

    private func time(_ date: Date?, at x: CGFloat, width: CGFloat) -> some View { mark(date?.clock ?? "", at: x, width: width) }

    private func mark(_ text: String, at x: CGFloat, width: CGFloat) -> some View {
        Text(text).font(.system(size: 13)).monospacedDigit().foregroundStyle(AppRecipe.muted).fixedSize()
            .frame(width: 60)
            .position(x: min(max(x, 24), width - 24), y: 34)
    }
}

/// Büchsenlicht als Band: von jetzt bis zum letzten Licht, jede Minute gleich lang. Man zieht den Griff oder tippt auf eine Stunde, dann drehen
/// sich die Fahnen auf der Karte. Die Punkte sind die vollen Stunden; der Wind steht nur unter der Stunde, in der er dreht.
struct LightBand: View {
    let timeline: WindTimeline
    /// Gewählte Stunde, `nil` = jetzt.
    @Binding var hour: Date?
    /// Neue Gestaltung: Das dunkle Ende trägt sein Wort und die Uhrzeit, und der Wind steht auch unter „Jetzt“ und der gewählten Stunde.
    var isLabeled = false
    /// Kleines iPhone: etwas niedriger, damit die Karte mehr Höhe hat. Ziehen und Tippen gehen auf der ganzen Fläche samt Uhrzeiten.
    var isLow = false
    /// Neue Gestaltung, vor Tagesanbruch: Bis dahin ist auch der Anfang dunkel.
    var dawn: Date?

    private var chosen: WindSlot? { timeline.starting(at: hour).now }

    var body: some View {
        GeometryReader { g in
            if let first = timeline.slots.first, let end = timeline.lightEnd {
                let scale = LightScale(start: first.date, end: end, width: g.size.width, tail: tail)
                VStack(spacing: 0) {
                    band(scale).frame(height: bandHeight)
                    captions(scale).frame(height: captionHeight)
                }
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { pick(scale.nearest($0.location.x, in: timeline.slots)) })
            }
        }
        .frame(height: bandHeight + captionHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(timeline.lightEnd.map { T("light.until", $0.clock) } ?? "")
        .accessibilityValue(chosen.map { Self.title($0) + ", " + WindText.spoken($0.direction, $0.strength) } ?? "")
        .accessibilityAdjustableAction { direction in
            guard let i = timeline.slots.firstIndex(where: { $0.id == chosen?.id }) else { return }
            let next = direction == .increment ? i + 1 : i - 1
            if timeline.slots.indices.contains(next) { pick(timeline.slots[next]) }
        }
    }

    /// Zwischen zwei Stunden kommt der Wind aus einer anderen Richtung: Die Fahnen drehen.
    static func turns(from old: WindSlot?, to new: WindSlot) -> Bool { old.map { $0.direction != new.direction } ?? false }

    /// „Jetzt“, bei einem älteren Wert „Stand 6:00“, sonst die Stunde.
    static func title(_ s: WindSlot) -> String {
        if let old = s.old { return SeatText.capital(T("wind.asOf", old.clock)) }
        return s.isNow ? T("sit.nowTitle") : SeatText.hour(s.date)
    }

    private func pick(_ slot: WindSlot?) {
        guard let slot, slot.id != chosen?.id else { return }
        // Die Stunde, in der sich der Wind dreht, spürt man beim Ziehen deutlicher als die übrigen.
        if Self.turns(from: chosen, to: slot) { Haptics.tap() } else { Haptics.tick() }
        hour = slot.isNow ? nil : slot.date
    }

    /// „ab 16:59“, steht unter „dunkel“.
    private static func darkFrom(_ end: Date?) -> String? { end.map { T("map.dark.from", $0.clock) } }

    /// Platz für „dunkel“ neben dem Griff und für „ab 16:59“ darunter.
    private var tail: CGFloat {
        guard isLabeled else { return LightScale.night }
        let word = Self.width(T("map.dark"), 14, .medium) + 38
        let time = Self.width(Self.darkFrom(timeline.lightEnd) ?? "", 16, .semibold) + 2
        return max(word, time).rounded(.up)
    }

    private func band(_ scale: LightScale) -> some View {
        let half: CGFloat = isLabeled ? 12 : 7
        return Canvas { ctx, size in
            let mid = size.height / 2
            let whole = Path(roundedRect: CGRect(x: 0, y: mid - half, width: size.width, height: 2 * half), cornerRadius: half)
            ctx.fill(whole, with: .color(AppRecipe.night))
            var light = ctx
            light.clip(to: whole)
            light.fill(Path(CGRect(x: 0, y: mid - half, width: scale.dusk, height: 2 * half)), with: .color(AppRecipe.yellow))
            let first: CGFloat = dawn.map { scale.x($0) } ?? 0
            if first > 0 { light.fill(Path(CGRect(x: 0, y: mid - half, width: first, height: 2 * half)), with: .color(AppRecipe.night)) }
            if isLabeled {
                let word = Text(T("map.dark")).font(.system(size: 14, weight: .medium)).foregroundColor(.white)
                ctx.draw(ctx.resolve(word), at: CGPoint(x: (scale.dusk + size.width) / 2, y: mid))
                // Ein Strich an jeder Stunde, die darunter steht: So sieht man, dass die Abstände der Zeit folgen.
                for slot in captioned where !slot.isNow {
                    let place = scale.x(slot.date)
                    light.fill(Path(CGRect(x: place - 0.75, y: mid + half - 7, width: 1.5, height: 7)), with: .color(place < first ? .white : AppRecipe.onYellow))
                }
            }
            func dot(_ x: CGFloat, _ r: CGFloat) -> Path { Path(ellipseIn: CGRect(x: x - r, y: mid - r, width: 2 * r, height: 2 * r)) }
            let x = scale.x(chosen?.date ?? scale.start)
            // Neben dem Griff kein halber Punkt.
            // In der neuen Gestaltung ohne Punkte: Niemand erklärte sie, die Stunden und der Wind, der dreht, stehen darunter.
            for s in timeline.slots where !isLabeled && abs(scale.x(s.date) - x) >= 19 {
                let place = scale.x(s.date)
                ctx.fill(dot(place, s.id == timeline.turn?.id ? 5 : 3), with: .color(place < first ? .white : AppRecipe.onYellow))
            }
            if isLabeled {
                grip(ctx, at: CGPoint(x: Self.gripMiddle(x, in: size.width), y: mid))
            } else {
                ctx.fill(dot(x, 14.5), with: .color(AppRecipe.page))
                ctx.fill(dot(x, 11.5), with: .color(AppRecipe.ink))
            }
        }
    }

    /// Griff der neuen Gestaltung samt hellem Rand.
    static let gripSize = CGSize(width: 44, height: 30)

    /// Am Anfang und am Ende bleibt der Griff ganz im Bild.
    static func gripMiddle(_ x: CGFloat, in width: CGFloat) -> CGFloat {
        let half: CGFloat = gripSize.width / 2
        return max(min(x, width - half), half)
    }

    /// Ein breiter Griff mit Pfeilen nach links und rechts: So sieht man, dass er sich ziehen lässt.
    private func grip(_ ctx: GraphicsContext, at middle: CGPoint) {
        let whole = CGRect(x: middle.x - Self.gripSize.width / 2, y: middle.y - Self.gripSize.height / 2, width: Self.gripSize.width, height: Self.gripSize.height)
        ctx.fill(Path(roundedRect: whole, cornerRadius: whole.height / 2), with: .color(AppRecipe.page))
        let inner = whole.insetBy(dx: 2.5, dy: 2.5)
        ctx.fill(Path(roundedRect: inner, cornerRadius: inner.height / 2), with: .color(AppRecipe.ink))
        var arrows = Path()
        for side in [-1, 1] as [CGFloat] {
            let tip: CGFloat = middle.x + side * 12, back: CGFloat = middle.x + side * 7.5
            arrows.move(to: CGPoint(x: back, y: middle.y - 4.5))
            arrows.addLine(to: CGPoint(x: tip, y: middle.y))
            arrows.addLine(to: CGPoint(x: back, y: middle.y + 4.5))
        }
        ctx.stroke(arrows, with: .color(AppRecipe.onInk), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
    }

    private var bandHeight: CGFloat { isLow ? 30 : 36 }

    /// Eine Zeile Uhrzeiten; die zweite nur, wenn der Wind dreht.
    private var captionHeight: CGFloat { isLabeled ? (isLow ? 42 : 44) : SeatText.windChanges(captioned).isEmpty ? 26 : 44 }

    @ViewBuilder private func captions(_ scale: LightScale) -> some View {
        if isLabeled { labels(scale) } else { plainCaptions(scale) }
    }

    /// Neue Gestaltung: Stunden mit ihrem Wind, unter dem dunklen Stück, ab wann es gilt. Der Wind steht unter „Jetzt“, der gewählten Stunde
    /// und dort, wo er dreht.
    private func labels(_ scale: LightScale) -> some View {
        let winds: Set<Date> = SeatText.windChanges(captioned).union([chosen?.date, timeline.now?.date].compactMap { $0 })
        var texts: [Caption] = captioned.map { slot in
            Caption(id: slot.date, top: Self.title(slot), bottom: winds.contains(slot.date) ? SeatText.wind(slot.direction, slot.strength) : nil)
        }
        let end: Date? = timeline.lightEnd
        let dark: String = Self.darkFrom(end) ?? ""
        if let end { texts.append(Caption(id: end, top: dark, bottom: nil)) }
        let endWidth: CGFloat = Self.width(dark, 16, .semibold)
        func middle(_ id: Date) -> CGFloat { id == end ? scale.endLabel(endWidth) : scale.x(id) }
        // Vorrang: gewählte Stunde, die Stunde, in der der Wind dreht, jetzt, das Ende des Lichts, die übrigen.
        let first: [Date] = [chosen?.date, timeline.turn?.date, timeline.now?.date, end].compactMap { $0 }
        let order: [Caption] = first.compactMap { id in texts.first { $0.id == id } } + texts.filter { !first.contains($0.id) }
        let wanted: [(id: Date, x: CGFloat, width: CGFloat)] = order.map { text in
            (id: text.id, x: middle(text.id), width: Self.width(text.top, 16, .semibold))
        }
        let below: [(id: Date, x: CGFloat, width: CGFloat)] = order.compactMap { text in
            guard let bottom = text.bottom else { return nil }
            return (id: text.id, x: middle(text.id), width: Self.width(bottom, 15, .medium))
        }
        let places = LightScale.labels(wanted, in: scale.width, gap: 10, slack: 20)
        // Mit Windzeichen davor; wo dadurch eine Angabe wegfiele, bleibt es weg.
        let marked: [(id: Date, x: CGFloat, width: CGFloat)] = below.map { (id: $0.id, x: $0.x, width: $0.width + Self.windMark) }
        let plain = LightScale.labels(below, in: scale.width, gap: 10, slack: 24)
        let wide = LightScale.labels(marked, in: scale.width, gap: 12, slack: 24)
        let hasMark: Bool = wide.count >= plain.count
        let notes: [Date: CGFloat] = hasMark ? wide : plain
        return ZStack(alignment: .topLeading) {
            ForEach(texts) { text in
                if let x = places[text.id] {
                    Text(text.top).font(.system(size: 16, weight: text.id == chosen?.date ? .semibold : .regular))
                        .foregroundStyle(text.id == end ? AppRecipe.caption : AppRecipe.ink)
                        .monospacedDigit().lineLimit(1).fixedSize()
                        .position(x: x, y: 11)
                    if let bottom = text.bottom, let under = notes[text.id] {
                        windNote(bottom, hasMark: hasMark).position(x: under, y: 32)
                    }
                }
            }
        }
    }

    /// Breite des Windzeichens samt Abstand.
    private static let windMark: CGFloat = 20

    /// „SW 3 Bft“ mit dem Windzeichen davor, genau unter seiner Uhrzeit.
    private func windNote(_ text: String, hasMark: Bool) -> some View {
        HStack(spacing: 4) {
            if hasMark { Image(systemName: "wind").font(.system(size: 12, weight: .semibold)).frame(width: 16) }
            Text(text).font(.system(size: 15, weight: .medium)).monospacedDigit().lineLimit(1)
        }
        .foregroundStyle(AppRecipe.caption)
        .fixedSize()
    }

    private func plainCaptions(_ scale: LightScale) -> some View {
        let changes = SeatText.windChanges(captioned)
        let texts: [Caption] = captioned.map { slot in
            Caption(id: slot.date, top: Self.title(slot), bottom: changes.contains(slot.date) ? T("map.wind", SeatText.wind(slot.direction, slot.strength)) : nil)
        }
        // Vorrang: gewählte Stunde, dann die Stunde, in der der Wind dreht (davon hängt die Wahl ab), jetzt, die übrigen.
        let first: [Date] = [chosen?.date, timeline.turn?.date].compactMap { $0 }
        let order: [Caption] = first.compactMap { id in texts.first { $0.id == id } } + texts.filter { !first.contains($0.id) }
        // Nur die Uhrzeiten brauchen Platz nebeneinander: Der Wind steht in der zweiten Zeile meist allein.
        let places = LightScale.labels(order.map { (id: $0.id, x: scale.x($0.id), width: Self.width($0.top, 17, .semibold)) }, in: scale.width, gap: 18, slack: 16)
        let notes = LightScale.labels(order.compactMap { text in
            text.bottom.map { (id: text.id, x: scale.x(text.id), width: Self.width($0, 14, .regular)) }
        }, in: scale.width, gap: 14)
        return ZStack(alignment: .topLeading) {
            ForEach(texts) { text in
                if let x = places[text.id] {
                    Text(text.top).font(.system(size: 17, weight: text.id == chosen?.date ? .semibold : .regular)).foregroundStyle(AppRecipe.ink)
                        .monospacedDigit().lineLimit(1).fixedSize()
                        .position(x: x, y: 11)
                    if let bottom = text.bottom, let below = notes[text.id] {
                        Text(bottom).font(.system(size: 14)).foregroundStyle(AppRecipe.muted)
                            .monospacedDigit().lineLimit(1).fixedSize()
                            .position(x: below, y: 32)
                    }
                }
            }
        }
    }

    /// Uhrzeit und darunter der Wind.
    private struct Caption: Identifiable {
        let id: Date
        let top: String
        /// `nil` = der Wind bleibt, wie er war.
        let bottom: String?
    }

    /// Jetzt, die Stunden in gleichem Abstand, die gewählte und die, in der der Wind dreht.
    private var captioned: [WindSlot] {
        var picks = timeline.picks
        for extra in [chosen, timeline.turn].compactMap({ $0 }) where !picks.contains(extra) { picks.append(extra) }
        return picks
    }

    /// Breite einer Beschriftung; Ziffern sind gleich breit.
    private static func width(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.monospacedDigitSystemFont(ofSize: size, weight: weight)]).width
    }
}

/// Lage der Tageszeiten auf dem Lichtband (0…1), von gut anderthalb Stunden vor der Dämmerung bis zwei Stunden danach.
struct DaylightScale {
    private let start: TimeInterval
    private let length: TimeInterval
    let dawn: CGFloat
    let sunrise: CGFloat
    let sunset: CGFloat
    let dusk: CGFloat

    init?(_ day: Astro.Day) {
        guard let first = day.civilDawn, let up = day.sunrise, let down = day.sunset, let last = day.civilDusk,
              first < up, up < down, down < last else { return nil }
        let from = first.timeIntervalSince1970 - 100 * 60
        let to = last.timeIntervalSince1970 + 120 * 60
        start = from
        length = to - from
        func at(_ d: Date) -> CGFloat { CGFloat((d.timeIntervalSince1970 - from) / (to - from)) }
        dawn = at(first)
        sunrise = at(up)
        sunset = at(down)
        dusk = at(last)
    }

    func position(_ d: Date) -> CGFloat { min(max(CGFloat((d.timeIntervalSince1970 - start) / length), 0), 1) }
}
