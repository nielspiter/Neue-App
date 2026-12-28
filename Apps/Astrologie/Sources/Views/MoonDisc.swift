import SwiftUI

/// Der „Jetzt“-Zeitpunkt der App. Nur in Debug-Bauten verschiebbar (`-shotNow <Sekunden seit 1970>`), damit Bildschirmfotos
/// jeden Tag denselben Himmel zeigen.
enum SkyClock {
    static var now: Date {
        #if DEBUG
        let fixed = UserDefaults.standard.double(forKey: "shotNow")
        if fixed > 0 { return Date(timeIntervalSince1970: fixed) }
        #endif
        return .now
    }
}

/// Nur für Bildschirmfotos (`-shotBottom YES`): Seite beginnt am unteren Ende.
enum ShotArgs {
    static var anchor: UnitPoint? {
        if UserDefaults.standard.bool(forKey: "shotBottom") { return .bottom }
        // Die Hilfe steht im Profil in der Mitte der Seite.
        return UserDefaults.standard.bool(forKey: "shotHelp") ? .center : nil
    }
}

/// Wie der Mond gerade aussieht: Anteil im Licht, Richtung der hellen Seite und Neigung der Scheibe.
struct MoonLook: Equatable {
    var illuminated: Double
    /// Richtung der hellen Seite, Grad im Uhrzeigersinn ab „oben“.
    var brightSide: Double
    /// Richtung des Mond-Nordpols, Grad im Uhrzeigersinn ab „oben“.
    var north: Double

    /// Am Himmel eines Orts, so geneigt wie draußen.
    init(at date: Date, place: SkyPlace) {
        illuminated = MoonPhase(at: date).illuminated
        brightSide = MoonPhase.brightSide(at: date, latitude: place.latitude, longitude: place.longitude)
        north = Self.north(at: date, latitude: place.latitude, longitude: place.longitude)
    }

    /// Ohne Ort: Norden oben. Die Phase ist überall auf der Erde dieselbe.
    init(at date: Date) {
        let phase = MoonPhase(at: date)
        illuminated = phase.illuminated
        brightSide = phase.isWaxing ? 90 : 270
        north = 0
    }

    /// Die Mondachse steht bis auf 1,5° senkrecht auf der Ekliptik: Ihr Nordpol zeigt vom Mond aus zum Ekliptik-Nordpol.
    static func north(at date: Date, latitude: Double, longitude: Double) -> Double {
        let jd = Ephemeris.julianDay(date), rad = Double.pi / 180
        let moon = Ephemeris.position(of: .moon, jdUT: jd)
        var above = moon
        above.latitude += 1
        let a = Sky.horizontal(moon, jdUT: jd, latitude: latitude, longitude: longitude)
        let b = Sky.horizontal(above, jdUT: jd, latitude: latitude, longitude: longitude)
        let turn = (b.azimuth - a.azimuth) * rad, ha = a.altitude * rad, hb = b.altitude * rad
        let right = cos(hb) * sin(turn)
        let up = sin(hb) * cos(ha) - cos(hb) * sin(ha) * cos(turn)
        return Ephemeris.norm(atan2(right, up) / rad)
    }
}

/// Mondscheibe in echter Phase: gezeichnete Oberfläche (Bild „Mondscheibe“, selbst gerechnet), Schatten mit weicher Lichtkante.
struct MoonDisc: View {
    let look: MoonLook

    var body: some View {
        Canvas { context, size in
            Self.draw(in: context, center: CGPoint(x: size.width / 2, y: size.height / 2), radius: min(size.width, size.height) / 2 - 0.5, look: look)
        }
        .accessibilityHidden(true)
    }

    private static func place(_ x: Double, _ y: Double, _ center: CGPoint, _ r: CGFloat, _ brightSide: Double) -> CGPoint {
        let turn = (brightSide - 90) * .pi / 180
        let rx = x * cos(turn) - y * sin(turn), ry = x * sin(turn) + y * cos(turn)
        return CGPoint(x: center.x + CGFloat(rx) * r, y: center.y + CGFloat(ry) * r)
    }

    /// Umriss des beleuchteten Teils; ohne Drehung liegt die helle Seite rechts.
    static func litPath(center: CGPoint, radius r: CGFloat, illuminated k: Double, brightSide: Double) -> Path {
        var path = Path()
        let steps = 40
        for i in 0...steps {
            let a = -Double.pi / 2 + Double.pi * Double(i) / Double(steps)
            let p = place(cos(a), sin(a), center, r, brightSide)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        for i in 0...steps {
            let a = Double.pi / 2 - Double.pi * Double(i) / Double(steps)
            path.addLine(to: place((1 - 2 * k) * cos(a), sin(a), center, r, brightSide))
        }
        path.closeSubpath()
        return path
    }

    /// Der Schatten: die andere Seite der Lichtkante, außen über den Rand hinaus, damit nur die Lichtkante weich wird.
    static func shadePath(center: CGPoint, radius r: CGFloat, illuminated k: Double, brightSide: Double) -> Path {
        var path = Path()
        let steps = 40
        for i in 0...steps {
            let a = -Double.pi / 2 + Double.pi * Double(i) / Double(steps)
            let p = place((1 - 2 * k) * cos(a), sin(a), center, r, brightSide)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        for i in 0...steps {
            let a = Double.pi / 2 + Double.pi * Double(i) / Double(steps)
            path.addLine(to: place(1.3 * cos(a), 1.3 * sin(a), center, r, brightSide))
        }
        path.closeSubpath()
        return path
    }

    static func draw(in context: GraphicsContext, center: CGPoint, radius: CGFloat, look: MoonLook) {
        let box = CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius)
        let shade = Color(hex: 0x12193E)
        var disc = context
        disc.clip(to: Path(ellipseIn: box))
        disc.fill(Path(box), with: .color(shade))
        disc.drawLayer { layer in
            layer.translateBy(x: center.x, y: center.y)
            layer.rotate(by: .degrees(look.north))
            layer.draw(layer.resolve(Image("Mondscheibe")), in: CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius))
        }
        disc.drawLayer { layer in
            layer.addFilter(.blur(radius: max(0.4, radius * 0.036)))
            layer.fill(shadePath(center: center, radius: radius, illuminated: look.illuminated, brightSide: look.brightSide), with: .color(shade.opacity(0.93)))
        }
        // Feiner Rand: Auch ein Neumond bleibt auf dem dunklen Himmel als Scheibe zu sehen.
        context.stroke(Path(ellipseIn: box.insetBy(dx: 0.5, dy: 0.5)), with: .color(Color(hex: 0xB9C2E6).opacity(0.4)), lineWidth: 1)
    }
}
