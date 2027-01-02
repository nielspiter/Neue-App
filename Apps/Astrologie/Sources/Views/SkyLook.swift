import SwiftUI

/// Farben des Himmels nach dem echten Sonnenstand: Nacht, Dämmerung, Tag. Weiße Schrift bleibt überall lesbar. Die Dämmerung ist
/// rosa statt orange, denn Orange gehört der Geburt.
struct SkyTone: Equatable {
    struct Shade: Equatable {
        var red: Double, green: Double, blue: Double

        init(_ hex: UInt32) {
            red = Double((hex >> 16) & 0xFF) / 255
            green = Double((hex >> 8) & 0xFF) / 255
            blue = Double(hex & 0xFF) / 255
        }

        func mixed(with other: Shade, _ t: Double) -> Shade {
            var out = self
            out.red += (other.red - red) * t
            out.green += (other.green - green) * t
            out.blue += (other.blue - blue) * t
            return out
        }

        var color: Color { Color(.sRGB, red: red, green: green, blue: blue, opacity: 1) }
    }

    /// Oben, Mitte, am Horizont, Boden.
    let shades: [Shade]

    private static let night: [Shade] = [Shade(0x0D1335), Shade(0x1B2656), Shade(0x3F5296), Shade(0x0A0E26)]
    private static let dusk: [Shade] = [Shade(0x18204F), Shade(0x3D4482), Shade(0x9A6A94), Shade(0x1A1B3C)]
    private static let day: [Shade] = [Shade(0x234488), Shade(0x3A62A8), Shade(0x4F78B8), Shade(0x1F3158)]

    init(sunAltitude: Double) {
        func step(_ from: Double, _ to: Double) -> Double { min(1, max(0, (sunAltitude - from) / (to - from))) }
        if sunAltitude < -5 {
            let t = step(-15, -5)
            shades = zip(Self.night, Self.dusk).map { $0.mixed(with: $1, t) }
        } else {
            let t = step(-5, 6)
            shades = zip(Self.dusk, Self.day).map { $0.mixed(with: $1, t) }
        }
    }

    init(at date: Date, place: SkyPlace) {
        let jd = Ephemeris.julianDay(date)
        let sun = Ephemeris.position(of: .sun, jdUT: jd)
        self.init(sunAltitude: Sky.horizontal(sun, jdUT: jd, latitude: place.latitude, longitude: place.longitude).altitude)
    }

    var top: Color { shades[0].color }
    var ground: Color { shades[3].color }
    var gradient: LinearGradient {
        let stops: [Gradient.Stop] = [
            Gradient.Stop(color: shades[0].color, location: 0.1),
            Gradient.Stop(color: shades[1].color, location: 0.55),
            Gradient.Stop(color: shades[2].color, location: 1)
        ]
        return LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
    }
}

/// Planeten als kleine Kugeln in ihrer Farbe. Mit bloßem Auge zu sehen: groß, mit Lichthof. Sonst: klein in einem Ring.
enum PlanetBall {
    /// Helle und dunkle Seite.
    static func colors(_ body: Planet) -> (light: UInt32, dark: UInt32) {
        switch body {
        case .mercury: return (0xF0EDE8, 0x8E8A88)
        case .venus: return (0xFFFFFF, 0xCFC6A8)
        case .mars: return (0xF2A79B, 0x9E3F3C)
        case .jupiter: return (0xFFF3E2, 0xB08A72)
        case .saturn: return (0xFFF1CF, 0xB99A66)
        case .uranus: return (0xBFE6EA, 0x5E9FB0)
        case .neptune: return (0xA9C2FF, 0x3F62C4)
        default: return (0xE6D8CC, 0x8B7466)
        }
    }

    private static func circle(_ c: CGPoint, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    }

    /// Weicher Lichtschein um einen Körper.
    static func glow(_ context: GraphicsContext, at c: CGPoint, radius: CGFloat, color: Color, strength: Double) {
        let fade = Gradient(colors: [color.opacity(strength), color.opacity(0)])
        context.fill(circle(c, radius), with: .radialGradient(fade, center: c, startRadius: 0, endRadius: radius))
    }

    static func draw(_ body: Planet, in context: GraphicsContext, at c: CGPoint, isNaked: Bool, hasGlow: Bool = true) {
        let r: CGFloat = isNaked ? 8 : 5
        if isNaked {
            if hasGlow { glow(context, at: c, radius: 22, color: Color(hex: 0xDDE5FF), strength: 0.45) }
        } else {
            context.stroke(circle(c, 9), with: .color(Ink.skyMute.opacity(0.8)), lineWidth: 1.2)
        }
        let tint = colors(body)
        let shade = Gradient(colors: [Color(hex: tint.light), Color(hex: tint.dark)])
        let light = CGPoint(x: c.x - r * 0.3, y: c.y - r * 0.36)
        if body == .saturn { ring(context, at: c, radius: r, isFront: false) }
        context.fill(circle(c, r), with: .radialGradient(shade, center: light, startRadius: 0, endRadius: r * 1.5))
        if body == .saturn { ring(context, at: c, radius: r, isFront: true) }
    }

    /// Saturns Ring, hinten und vorn getrennt, damit die Kugel dazwischen steht.
    private static func ring(_ context: GraphicsContext, at c: CGPoint, radius r: CGFloat, isFront: Bool) {
        let tilt = -20 * Double.pi / 180
        var path = Path()
        for i in 0...20 {
            let a = Double.pi * Double(i) / 20
            let x = Double(r) * 1.75 * cos(a), y = Double(r) * (isFront ? 0.55 : -0.55) * sin(a)
            let p = CGPoint(x: c.x + CGFloat(x * cos(tilt) - y * sin(tilt)), y: c.y + CGFloat(x * sin(tilt) + y * cos(tilt)))
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        context.stroke(path, with: .color(Color(hex: isFront ? 0xFFF1CF : 0xCDB98E)), lineWidth: r * 0.22)
    }
}
