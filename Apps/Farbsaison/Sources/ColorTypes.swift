import SwiftUI

// MARK: - Die zwölf Farbtypen (feste, kuratierte Paletten auf dem Gerät)

enum Season: String, CaseIterable, Identifiable {
    case spring, summer, autumn, winter
    var id: String { rawValue }
    var title: String { T("season.\(rawValue)") }
    var symbol: String {
        switch self {
        case .spring: return "camera.macro"
        case .summer: return "sun.max.fill"
        case .autumn: return "leaf.fill"
        case .winter: return "snowflake"
        }
    }
    /// Grundregeln der Jahreszeit (kurzer Text).
    var rules: String { T("season.\(rawValue).rules") }
}

/// Einer der zwölf Farbtypen. Die Rohwerte passen zum Proxy-Rezept `colortype`.
enum SeasonType: String, CaseIterable, Identifiable, Codable {
    case lightSpring = "light_spring", warmSpring = "warm_spring", brightSpring = "bright_spring"
    case lightSummer = "light_summer", coolSummer = "cool_summer", softSummer = "soft_summer"
    case softAutumn = "soft_autumn", warmAutumn = "warm_autumn", deepAutumn = "deep_autumn"
    case deepWinter = "deep_winter", coolWinter = "cool_winter", brightWinter = "bright_winter"

    var id: String { rawValue }
    var title: String { T("type.\(rawValue)") }
    var short: String { T("type.\(rawValue).short") }

    var season: Season {
        switch self {
        case .lightSpring, .warmSpring, .brightSpring: return .spring
        case .lightSummer, .coolSummer, .softSummer: return .summer
        case .softAutumn, .warmAutumn, .deepAutumn: return .autumn
        case .deepWinter, .coolWinter, .brightWinter: return .winter
        }
    }

    /// Kuratierte Palette: zwölf Farben, die diesem Typ stehen (gleich für alle Nutzer dieses Typs).
    var palette: [UInt32] {
        switch self {
        case .lightSpring: return [0xFFE5B4, 0xF9C9A0, 0xF7A08C, 0xF28C8C, 0xFFD966, 0xB5E1A5, 0x8FD3C1, 0x9CCBEB, 0xC3B1E1, 0xF5F0E1, 0xD8B48A, 0x7FA7C9]
        case .warmSpring: return [0xFF7F50, 0xFFA62B, 0xF4C430, 0xE9967A, 0x9ACD32, 0x3CB371, 0x40B5AD, 0x00A88F, 0xF5DEB3, 0xC68E3F, 0xFFF1D6, 0x8B5A2B]
        case .brightSpring: return [0xFF4F5E, 0xFF8C00, 0xFFD700, 0x00C08B, 0x00B7EB, 0x1F75FE, 0x7B68EE, 0xFF69B4, 0xFFFFF0, 0x1C2841, 0xF08080, 0x40E0D0]
        case .lightSummer: return [0xB0C4DE, 0xAEC6CF, 0xC8A2C8, 0xF4C2C2, 0xE6A8B8, 0x98D7C2, 0x87AFC7, 0xB39EB5, 0xF8F8FF, 0xC0C0C0, 0x8EA9C1, 0x9DB4A0]
        case .coolSummer: return [0x4682B4, 0x5B7DB1, 0x6A5ACD, 0xDB7093, 0xB03060, 0x9370DB, 0x708090, 0x5F9EA0, 0x2E5090, 0xE0B0FF, 0xF5F5F5, 0x3B7A78]
        case .softSummer: return [0x8C9DAD, 0x9AA59A, 0xA8888E, 0xB5838D, 0x7D8CA3, 0x6E7F80, 0xD8C3C1, 0x9C8DA6, 0x5E6A7A, 0xE8E4E0, 0x85A0A9, 0xA89F91]
        case .softAutumn: return [0xC8A27C, 0xA0785A, 0x8F9779, 0xB5A642, 0xD4A59A, 0x9C6B5E, 0x7B8C7D, 0x5F7470, 0xE6D5B8, 0x8B7765, 0xA67B5B, 0x6B7B5A]
        case .warmAutumn: return [0xCC5500, 0xB7410E, 0xDAA520, 0x808000, 0x556B2F, 0x8B4513, 0xC19A6B, 0x008080, 0xE2725B, 0xF3E5AB, 0x704214, 0xA0522D]
        case .deepAutumn: return [0x7B3F00, 0x8B0000, 0xA52A2A, 0x654321, 0x556B2F, 0x014D4E, 0xB8860B, 0xCC5500, 0x6B4226, 0x3B3C36, 0xEADDCA, 0x4B5320]
        case .deepWinter: return [0x000000, 0xFFFFFF, 0x800020, 0x0B3D91, 0x006A4E, 0x4B0082, 0x8B008B, 0xDC143C, 0x2F4F4F, 0x36454F, 0x191970, 0x5D3954]
        case .coolWinter: return [0x0047AB, 0x4169E1, 0x50C878, 0xC71585, 0xDE3163, 0x8A2BE2, 0x000000, 0xFFFFFF, 0x708090, 0x1C2841, 0xE0FFFF, 0x008B8B]
        case .brightWinter: return [0xE0115F, 0xFF1493, 0x0051BA, 0x00A86B, 0x00CED1, 0x7F00FF, 0xFFF700, 0x000000, 0xFFFFFF, 0x2E2E5C, 0xC0C0C0, 0x9400D3]
        }
    }

    /// Farben, die diesem Typ meist nicht stehen (vor allem nah am Gesicht).
    var avoid: [UInt32] {
        switch self {
        case .lightSpring: return [0x000000, 0x4B0082, 0x800020, 0x5A5A5A]
        case .warmSpring: return [0x000000, 0xB0C4DE, 0x8B008B, 0x2F4F4F]
        case .brightSpring: return [0xA9A9A9, 0xBC8F8F, 0x8B7D6B, 0x556B2F]
        case .lightSummer: return [0xFF8C00, 0x000000, 0x8B4513, 0xFFD700]
        case .coolSummer: return [0xFF7F50, 0xDAA520, 0x8B4513, 0xFF8C00]
        case .softSummer: return [0xFF4500, 0xFFD700, 0x000000, 0xFF1493]
        case .softAutumn: return [0x000000, 0xFF00FF, 0x00BFFF, 0xFFFFFF]
        case .warmAutumn: return [0xFF69B4, 0x87CEFA, 0xC0C0C0, 0xE6E6FA]
        case .deepAutumn: return [0xFFB6C1, 0xE0FFFF, 0xC0C0C0, 0xB0E0E6]
        case .deepWinter: return [0xF5DEB3, 0xFFDAB9, 0xD2B48C, 0xF0E68C]
        case .coolWinter: return [0xFF8C00, 0xDAA520, 0xD2B48C, 0x8B4513]
        case .brightWinter: return [0xBC8F8F, 0xC3B091, 0x8B7D6B, 0xD2B48C]
        }
    }

    /// Zwei Farben für Verläufe (Kopf der Palette, Teilen-Bild).
    var bannerColors: [Color] {
        let p = palette
        return [Color(hex: p[0]), Color(hex: p[2]), Color(hex: p[5])]
    }

    /// Palette als Text für die KI, z. B. "#FFE5B4, #F9C9A0, …".
    var paletteContext: String { palette.map(ColorMath.hexString).joined(separator: ", ") }
}

// MARK: - Farbrechnung (Lab-Abstand nach CIE76, reine Logik, getestet)

struct LabColor: Equatable {
    var l: Double
    var a: Double
    var b: Double
}

enum ColorMath {
    /// "#c0506a", "C0506A" oder "#FFF" → Zahl; `nil` bei Unsinn.
    static func parseHex(_ text: String) -> UInt32? {
        var s = text.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if s.hasPrefix("#") { s.removeFirst() }
        if s.count == 3 { s = s.map { "\($0)\($0)" }.joined() }
        guard s.count == 6, s.allSatisfy(\.isHexDigit) else { return nil }
        return UInt32(s, radix: 16)
    }

    static func hexString(_ value: UInt32) -> String { String(format: "#%06X", value & 0xFFFFFF) }

    static func rgb(_ value: UInt32) -> (Double, Double, Double) {
        (Double((value >> 16) & 0xFF) / 255, Double((value >> 8) & 0xFF) / 255, Double(value & 0xFF) / 255)
    }

    static func lab(_ value: UInt32) -> LabColor {
        func linear(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        let (r0, g0, b0) = rgb(value)
        let r = linear(r0), g = linear(g0), b = linear(b0)
        // sRGB → XYZ (D65), auf Weißpunkt normiert
        let x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
        let y = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 1.0
        let z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
        func f(_ t: Double) -> Double { t > 0.008856 ? cbrt(t) : (7.787 * t + 16.0 / 116.0) }
        let fx = f(x), fy = f(y), fz = f(z)
        return LabColor(l: 116 * fy - 16, a: 500 * (fx - fy), b: 200 * (fy - fz))
    }

    /// Farbabstand (0 = gleich, ab etwa 10 deutlich anders, über 50 sehr verschieden).
    static func distance(_ first: UInt32, _ second: UInt32) -> Double {
        let p = lab(first), q = lab(second)
        return ((p.l - q.l) * (p.l - q.l) + (p.a - q.a) * (p.a - q.a) + (p.b - q.b) * (p.b - q.b)).squareRoot()
    }

    /// Nächste Farbe aus einer Liste mit Abstand.
    static func nearest(to color: UInt32, in list: [UInt32]) -> (color: UInt32, distance: Double)? {
        list.map { ($0, distance(color, $0)) }.min { $0.1 < $1.1 }
    }

    /// Helligkeit 0 (schwarz) bis 1 (weiß), für lesbare Schrift auf Farbflächen.
    /// Mittlere Farbe eines kleinen Bereichs um einen Bildpunkt (Pixel-Koordinaten). Auf dem Gerät gerechnet.
    static func averageColor(of image: CGImage, around point: CGPoint, radius: Int = 6) -> UInt32? {
        let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        let r = CGFloat(radius)
        let area = CGRect(x: point.x - r, y: point.y - r, width: 2 * r, height: 2 * r).intersection(bounds)
        guard !area.isNull, area.width >= 1, area.height >= 1, let crop = image.cropping(to: area.integral) else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        let drawn: Bool = pixel.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(crop, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            return true
        }
        guard drawn else { return nil }
        return UInt32(pixel[0]) << 16 | UInt32(pixel[1]) << 8 | UInt32(pixel[2])
    }

    static func luminance(_ value: UInt32) -> Double {
        let (r, g, b) = rgb(value)
        return 0.299 * r + 0.587 * g + 0.114 * b
    }

    /// Grobes Farbwort für Bedienhilfen (VoiceOver), z. B. "Blau" oder "Helles Rosa".
    static func word(_ value: UInt32) -> String {
        let (r, g, b) = rgb(value)
        let maxV = max(r, g, b), minV = min(r, g, b)
        let delta = maxV - minV
        let light = (maxV + minV) / 2
        if delta < 0.08 {
            if light < 0.15 { return T("cw.black") }
            if light > 0.9 { return T("cw.white") }
            return T("cw.grey")
        }
        var hue: Double
        if maxV == r { hue = 60 * ((g - b) / delta).truncatingRemainder(dividingBy: 6) }
        else if maxV == g { hue = 60 * ((b - r) / delta + 2) }
        else { hue = 60 * ((r - g) / delta + 4) }
        if hue < 0 { hue += 360 }
        let base: String
        switch hue {
        case ..<15, 345...: base = light > 0.7 ? "pink" : "red"
        case 15..<40: base = light < 0.4 ? "brown" : "orange"
        case 40..<70: base = light < 0.35 ? "olive" : "yellow"
        case 70..<165: base = "green"
        case 165..<200: base = "teal"
        case 200..<255: base = "blue"
        case 255..<290: base = "violet"
        default: base = "pink"
        }
        let name = T("cw.\(base)")
        if light > 0.78 { return T("cw.light", name) }
        if light < 0.25 { return T("cw.dark", name) }
        return name
    }
}

// MARK: - Abstand einer Farbe zur eigenen Palette (auf dem Gerät gerechnet, immer gleich)

enum DistanceStage: String {
    case near, medium, far
    var title: String { T("distance.\(rawValue)") }

    /// Grenzen im Lab-Farbraum: bis 15 kaum zu unterscheiden, bis 30 verwandt, darüber deutlich anders.
    static func of(_ distance: Double) -> DistanceStage {
        switch distance {
        case ..<15: return .near
        case ..<30: return .medium
        default: return .far
        }
    }

    /// Liegt die Farbe näher an einer Meide-Farbe als an der Palette?
    static func closerToAvoid(_ color: UInt32, type: SeasonType) -> Bool {
        guard let own = ColorMath.nearest(to: color, in: type.palette),
              let avoid = ColorMath.nearest(to: color, in: type.avoid) else { return false }
        return avoid.distance < own.distance
    }

    /// Nächste Farbe der Palette und Stufe.
    static func evaluate(_ color: UInt32, against type: SeasonType) -> (nearest: UInt32, stage: DistanceStage) {
        guard let hit = ColorMath.nearest(to: color, in: type.palette) else { return (color, .far) }
        return (hit.color, of(hit.distance))
    }
}
