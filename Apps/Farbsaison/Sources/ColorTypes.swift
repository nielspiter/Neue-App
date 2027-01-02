import SwiftUI

/// Eine Farbe mit Namen (Schlüssel `c.<name>` in den Texten).
struct NamedColor: Hashable, Identifiable {
    let key: String
    let hex: UInt32
    var id: String { "\(key)-\(hex)" }
    var name: String { T("c.\(key)") }

    init(_ key: String, _ hex: UInt32) {
        self.key = key
        self.hex = hex
    }
}

/// Eine passende und eine unpassende Farbe für dasselbe Gesicht.
struct FacePair: Equatable {
    let own: NamedColor
    let avoid: NamedColor

    /// „Rechts ist die Farbe kräftiger und kühler als links.“ Aus den Farbwerten gerechnet, kein Urteil über das Gesicht.
    var text: String {
        let words = ColorMath.differences(avoid.hex, own.hex).map { T("diff.\($0)") }
        switch words.count {
        case 0: return ""
        case 1: return T("pair.one", words[0])
        default: return T("pair.two", words[0], words[1])
        }
    }
}

// MARK: - Die zwölf Farbtypen (feste, kuratierte Paletten auf dem Gerät)

enum Season: String, CaseIterable, Identifiable {
    case spring, summer, autumn, winter
    var id: String { rawValue }
    var title: String { T("season.\(rawValue)") }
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

    /// Fester Schmuck-Rat der Jahreszeit, überall derselbe. Die Einschätzung der KI könnte ihm widersprechen und wird nicht gezeigt.
    var metal: String { T("season.\(season.rawValue).metal") }

    /// Englischer Fachname, wie ihn die KI manchmal trotz anderer Sprache schreibt („Soft Summer“).
    var englishName: String { rawValue.split(separator: "_").map { $0.capitalized }.joined(separator: " ") }

    /// Ersetzt englische Typnamen in Texten der KI durch den Namen, den die App überall zeigt.
    static func localized(_ text: String) -> String {
        allCases.reduce(text) { result, type in
            result.replacingOccurrences(of: type.englishName, with: type.title, options: .caseInsensitive)
        }
    }

    /// Je Typ eine typische Farbe, für Beispiele vor dem ersten Selfie.
    static var overview: [NamedColor] {
        allCases.map { type in
            NamedColor(type.rawValue, type.signature)
        }
    }

    var signature: UInt32 {
        switch self {
        case .lightSpring: return 0xFFCBA4
        case .warmSpring: return 0xFF9A3C
        case .brightSpring: return 0xFF6F61
        case .lightSummer: return 0xE3A6B8
        case .coolSummer: return 0x9A92D0
        case .softSummer: return 0x8C9DAD
        case .softAutumn: return 0x8F9A78
        case .warmAutumn: return 0xD9A022
        case .deepAutumn: return 0x7A1F2B
        case .deepWinter: return 0x191E4F
        case .coolWinter: return 0x0B47B8
        case .brightWinter: return 0xFF1F8F
        }
    }

    /// Kuratierte Palette: genau zwölf Farben (gleich für alle Menschen dieses Typs), hell nach dunkel gemischt.
    var palette: [NamedColor] {
        switch self {
        case .lightSpring:
            return [
                NamedColor("ivory", 0xFFF6DF), NamedColor("peach", 0xFFCBA4), NamedColor("apricot", 0xF9B27C), NamedColor("coral", 0xF7A08C),
                NamedColor("butter", 0xFBE08A), NamedColor("apple", 0xBFDC8A), NamedColor("mint", 0xA9DFC2), NamedColor("aqua", 0x93D6D2),
                NamedColor("sky", 0x9CCBEB), NamedColor("periwinkle", 0xB5B6E8), NamedColor("honey", 0xD9B27C), NamedColor("pebble", 0xCFC7BB)
            ]
        case .warmSpring:
            return [
                NamedColor("cream", 0xFFF1D6), NamedColor("salmon", 0xF58F76), NamedColor("coral", 0xFF7F50), NamedColor("tomato", 0xE2492F),
                NamedColor("mandarin", 0xFF9A3C), NamedColor("sun", 0xF9C432), NamedColor("may", 0x8CC63F), NamedColor("grass", 0x3FA55B),
                NamedColor("turquoise", 0x26B5A8), NamedColor("aquablue", 0x2E93B8), NamedColor("camel", 0xC68E4A), NamedColor("cognac", 0x9A5B2C)
            ]
        case .brightSpring:
            return [
                NamedColor("warmwhite", 0xFFFDF3), NamedColor("poppy", 0xF5333F), NamedColor("coral", 0xFF6F61), NamedColor("orange", 0xFF8A1F),
                NamedColor("sun", 0xFFD400), NamedColor("jade", 0x00B37A), NamedColor("turquoise", 0x1FCFC4), NamedColor("cyan", 0x00A9E0),
                NamedColor("cobalt", 0x2463EB), NamedColor("violet", 0x7A5CE0), NamedColor("pink", 0xFF5FA2), NamedColor("navy", 0x1D2B53)
            ]
        case .lightSummer:
            return [
                NamedColor("pearl", 0xF4F5FA), NamedColor("rose", 0xF2C4CE), NamedColor("oldrose", 0xE3A6B8), NamedColor("raspberry", 0xE07A93),
                NamedColor("lilac", 0xCDB4DB), NamedColor("lavender", 0xAFA8D6), NamedColor("powder", 0xB7CDE6), NamedColor("sky", 0x8FB8DC),
                NamedColor("dove", 0x7D9CC0), NamedColor("seagreen", 0x84BDB2), NamedColor("mint", 0xB2DECF), NamedColor("silver", 0xC3C8D0)
            ]
        case .coolSummer:
            return [
                NamedColor("pearl", 0xF3F5F8), NamedColor("iceblue", 0xCFE3F0), NamedColor("rose", 0xE3A0BC), NamedColor("raspberry", 0xC2416C),
                NamedColor("mauve", 0xA873A5), NamedColor("lavender", 0x9A92D0), NamedColor("cornflower", 0x5E7FC6), NamedColor("steel", 0x4479A8),
                NamedColor("navy", 0x2E4272), NamedColor("bluegreen", 0x3B7F86), NamedColor("slate", 0x708090), NamedColor("plum", 0x6E3F6B)
            ]
        case .softSummer:
            return [
                NamedColor("mist", 0xE7E6E8), NamedColor("pearlrose", 0xD9C1C4), NamedColor("oldrose", 0xB5838D), NamedColor("grape", 0x7E4F63),
                NamedColor("mauve", 0x9C7F99), NamedColor("smokeblue", 0x8C9DAD), NamedColor("dove", 0x6F86A6), NamedColor("slate", 0x5E6A7A),
                NamedColor("eucalyptus", 0x7FA39E), NamedColor("sage", 0x9CAF9F), NamedColor("greygreen", 0x6E8583), NamedColor("stone", 0xA5A3A6)
            ]
        case .softAutumn:
            return [
                NamedColor("cream", 0xF0E6D2), NamedColor("sand", 0xD8C3A0), NamedColor("camel", 0xC19A6B), NamedColor("mustard", 0xC2A14D),
                NamedColor("salmon", 0xD4A08E), NamedColor("terracotta", 0xC07D62), NamedColor("hazel", 0x916D51), NamedColor("cocoa", 0x75574A),
                NamedColor("sage", 0x8F9A78), NamedColor("olive", 0x76774D), NamedColor("moss", 0x5F6B4A), NamedColor("petrol", 0x597B7C)
            ]
        case .warmAutumn:
            return [
                NamedColor("vanilla", 0xF3E3B3), NamedColor("camel", 0xC79A5B), NamedColor("mustard", 0xD9A022), NamedColor("pumpkin", 0xD9691E),
                NamedColor("terracotta", 0xD2694B), NamedColor("rust", 0xB7410E), NamedColor("brick", 0x9C3324), NamedColor("chestnut", 0x8A4518),
                NamedColor("chocolate", 0x5C3A1E), NamedColor("olive", 0x797900), NamedColor("moss", 0x5A6B2A), NamedColor("petrol", 0x0F7C7A)
            ]
        case .deepAutumn:
            return [
                NamedColor("champagne", 0xEADDCA), NamedColor("amber", 0xC98A1B), NamedColor("copper", 0xB25F29), NamedColor("chili", 0xB3261E),
                NamedColor("bordeaux", 0x7A1F2B), NamedColor("mahogany", 0x6B2F1C), NamedColor("espresso", 0x3B2A20), NamedColor("bronze", 0x8A6A2F),
                NamedColor("darkolive", 0x4B5320), NamedColor("forest", 0x2C4A2E), NamedColor("darkpetrol", 0x0C4F54), NamedColor("aubergine", 0x4A2537)
            ]
        case .deepWinter:
            return [
                NamedColor("white", 0xFFFFFF), NamedColor("icerose", 0xF3DDE6), NamedColor("black", 0x0E0E12), NamedColor("anthracite", 0x36404A),
                NamedColor("midnight", 0x191E4F), NamedColor("royal", 0x1F3F9E), NamedColor("petrol", 0x0B5A6B), NamedColor("fir", 0x0C5440),
                NamedColor("burgundy", 0x6E1030), NamedColor("carmine", 0xC2143C), NamedColor("fuchsia", 0xA8186F), NamedColor("aubergine", 0x43204F)
            ]
        case .coolWinter:
            return [
                NamedColor("white", 0xFFFFFF), NamedColor("iceblue", 0xDCEFFB), NamedColor("silver", 0xA9B2BD), NamedColor("black", 0x000000),
                NamedColor("navy", 0x1B2550), NamedColor("cobalt", 0x0B47B8), NamedColor("royal", 0x3A5BD9), NamedColor("violet", 0x6A35B5),
                NamedColor("fuchsia", 0xC7187F), NamedColor("cherry", 0xC81E4A), NamedColor("emerald", 0x00875A), NamedColor("bluegreen", 0x007C84)
            ]
        case .brightWinter:
            return [
                NamedColor("white", 0xFFFFFF), NamedColor("iceviolet", 0xE5DDF8), NamedColor("lemon", 0xFFF044), NamedColor("turquoise", 0x00C2CF),
                NamedColor("emerald", 0x00A470), NamedColor("royal", 0x0A52D6), NamedColor("ink", 0x1C1F5C), NamedColor("violet", 0x7A1FE0),
                NamedColor("magenta", 0xD500A8), NamedColor("pink", 0xFF1F8F), NamedColor("ruby", 0xD9104A), NamedColor("black", 0x0A0A0C)
            ]
        }
    }

    /// Dieselben zwölf Farben nach Farbton geordnet: So hängen die Streifen in der ganzen App.
    var railOrder: [NamedColor] {
        let colors = palette
        return railKeys.split(separator: " ").compactMap { key in colors.first { $0.key == key } }
    }

    /// Zwei Farben aus derselben Farbfamilie für das Ergebnis: eine aus der Palette und eine zum Meiden. Am selben Gesicht
    /// sieht man daran den Unterschied, statt ihn nur zu lesen (getestet).
    var facePair: FacePair {
        let keys: (own: String, avoid: String)
        switch self {
        case .lightSpring: keys = ("coral", "burgundy")
        case .warmSpring: keys = ("coral", "mauve")
        case .brightSpring: keys = ("coral", "dustyrose")
        case .lightSummer, .coolSummer: keys = ("raspberry", "orange")
        case .softSummer: keys = ("oldrose", "orangered")
        case .softAutumn: keys = ("terracotta", "neonpink")
        case .warmAutumn: keys = ("terracotta", "pink")
        case .deepAutumn: keys = ("chili", "babypink")
        case .deepWinter: keys = ("carmine", "peach")
        case .coolWinter: keys = ("cherry", "orange")
        case .brightWinter: keys = ("ruby", "dustyrose")
        }
        return FacePair(own: palette.first { $0.key == keys.own } ?? palette[0], avoid: avoid.first { $0.key == keys.avoid } ?? avoid[0])
    }

    private var railKeys: String {
        switch self {
        case .lightSpring: return "ivory butter honey apricot peach coral periwinkle sky aqua mint apple pebble"
        case .warmSpring: return "cream camel cognac tomato salmon coral mandarin sun may grass turquoise aquablue"
        case .brightSpring: return "warmwhite pink poppy coral orange sun jade turquoise cyan cobalt violet navy"
        case .lightSummer: return "pearl rose oldrose raspberry lilac lavender dove sky powder seagreen mint silver"
        case .coolSummer: return "pearl rose raspberry plum mauve lavender cornflower navy steel bluegreen slate iceblue"
        case .softSummer: return "mist pearlrose oldrose grape mauve stone slate dove smokeblue eucalyptus greygreen sage"
        case .softAutumn: return "cream sand camel mustard salmon terracotta hazel cocoa olive moss sage petrol"
        case .warmAutumn: return "vanilla camel mustard pumpkin terracotta rust brick chestnut chocolate moss olive petrol"
        case .deepAutumn: return "champagne amber bronze copper chili bordeaux aubergine mahogany espresso darkolive forest darkpetrol"
        case .deepWinter: return "white icerose fuchsia carmine burgundy aubergine midnight royal petrol fir anthracite black"
        case .coolWinter: return "white iceblue silver emerald bluegreen cobalt royal violet fuchsia cherry navy black"
        case .brightWinter: return "white iceviolet lemon emerald turquoise royal violet magenta pink ruby ink black"
        }
    }

    /// Farben, die nach der Farbtyp-Lehre weit weg von diesem Typ liegen (vor allem nah am Gesicht).
    var avoid: [NamedColor] {
        switch self {
        case .lightSpring:
            return [
                NamedColor("black", 0x000000), NamedColor("darkviolet", 0x4B0082), NamedColor("burgundy", 0x800020), NamedColor("graphite", 0x5A5A5A)
            ]
        case .warmSpring:
            return [
                NamedColor("black", 0x000000), NamedColor("pigeon", 0xB0C4DE), NamedColor("burgundy", 0x6E1030), NamedColor("mauve", 0x9C7F99)
            ]
        case .brightSpring:
            return [
                NamedColor("ash", 0xA9A9A9), NamedColor("dustyrose", 0xBC8F8F), NamedColor("taupe", 0x8B7D6B), NamedColor("darkolive", 0x556B2F)
            ]
        case .lightSummer:
            return [
                NamedColor("orange", 0xFF8C00), NamedColor("gold", 0xDAA520), NamedColor("brown", 0x7A4419), NamedColor("black", 0x000000)
            ]
        case .coolSummer:
            return [
                NamedColor("orange", 0xFF7F1F), NamedColor("gold", 0xDAA520), NamedColor("brown", 0x8B4513), NamedColor("olive", 0x808000)
            ]
        case .softSummer:
            return [
                NamedColor("orangered", 0xFF4500), NamedColor("neonyellow", 0xFFE100), NamedColor("neonpink", 0xFF1493), NamedColor("black", 0x000000)
            ]
        case .softAutumn:
            return [
                NamedColor("neonpink", 0xFF1493), NamedColor("cyan", 0x00AEEF), NamedColor("royal", 0x0A3FD6), NamedColor("black", 0x000000)
            ]
        case .warmAutumn:
            return [
                NamedColor("pink", 0xFF69B4), NamedColor("babyblue", 0x87CEFA), NamedColor("silver", 0xC0C8D2), NamedColor("lavender", 0xD9D6F5)
            ]
        case .deepAutumn:
            return [
                NamedColor("babypink", 0xFFB6C1), NamedColor("babyblue", 0xB0E0F6), NamedColor("silver", 0xC0C8D2), NamedColor("lavender", 0xDAD6F8)
            ]
        case .deepWinter:
            return [
                NamedColor("peach", 0xFFCBA4), NamedColor("beige", 0xD2B48C), NamedColor("mustard", 0xDAA520), NamedColor("sage", 0x9CAF88)
            ]
        case .coolWinter:
            return [
                NamedColor("orange", 0xFF8C00), NamedColor("mustard", 0xDAA520), NamedColor("beige", 0xD2B48C), NamedColor("brown", 0x8B4513)
            ]
        case .brightWinter:
            return [
                NamedColor("dustyrose", 0xBC8F8F), NamedColor("beige", 0xC3B091), NamedColor("sage", 0x8F9779), NamedColor("mustard", 0xC9A227)
            ]
        }
    }
}

// MARK: - Farbrechnung (reine Logik, getestet)

struct LabColor: Equatable {
    var l: Double
    var a: Double
    var b: Double
    var chroma: Double { (a * a + b * b).squareRoot() }
}

enum ColorMath {
    static func hexString(_ value: UInt32) -> String { String(format: "#%06X", value & 0xFFFFFF) }

    static func rgb(_ value: UInt32) -> (Double, Double, Double) {
        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
        return (red, green, blue)
    }

    static func linear(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
    static func encoded(_ c: Double) -> Double {
        let v = min(max(c, 0), 1)
        return v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055
    }

    static func hex(red: Double, green: Double, blue: Double) -> UInt32 {
        func byte(_ v: Double) -> UInt32 { UInt32((min(max(v, 0), 1) * 255).rounded()) }
        let r: UInt32 = byte(red) << 16
        let g: UInt32 = byte(green) << 8
        return r | g | byte(blue)
    }

    static func lab(_ value: UInt32) -> LabColor {
        let (r0, g0, b0) = rgb(value)
        let r = linear(r0), g = linear(g0), b = linear(b0)
        // sRGB → XYZ (D65), auf Weißpunkt normiert
        let x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
        let y = 0.2126 * r + 0.7152 * g + 0.0722 * b
        let z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
        func f(_ t: Double) -> Double { t > 0.008856 ? cbrt(t) : (7.787 * t + 16.0 / 116.0) }
        let fx = f(x), fy = f(y), fz = f(z)
        return LabColor(l: 116 * fy - 16, a: 500 * (fx - fy), b: 200 * (fy - fz))
    }

    static func distance(_ first: UInt32, _ second: UInt32) -> Double { distance(lab(first), lab(second)) }

    /// Farbabstand nach CIEDE2000: passt besser zum Auge als der einfache Lab-Abstand (vor allem bei Blau und Grau).
    /// 0 = gleich, um 2 kaum zu sehen, ab etwa 10 deutlich anders.
    static func distance(_ p: LabColor, _ q: LabColor) -> Double {
        let meanC = (p.chroma + q.chroma) / 2
        let c7 = pow(meanC, 7)
        let g = 0.5 * (1 - (c7 / (c7 + 6_103_515_625)).squareRoot())
        let a1 = p.a * (1 + g), a2 = q.a * (1 + g)
        let c1 = (a1 * a1 + p.b * p.b).squareRoot(), c2 = (a2 * a2 + q.b * q.b).squareRoot()
        let h1 = hueAngle(a1, p.b), h2 = hueAngle(a2, q.b)
        let colourless = c1 * c2 == 0

        var dh = h2 - h1
        if colourless { dh = 0 } else if dh > 180 { dh -= 360 } else if dh < -180 { dh += 360 }
        let dL = q.l - p.l
        let dC = c2 - c1
        let dH = 2 * (c1 * c2).squareRoot() * sin(radians(dh / 2))

        let meanL = (p.l + q.l) / 2
        let meanCp = (c1 + c2) / 2
        var meanH = h1 + h2
        if !colourless {
            if abs(h1 - h2) <= 180 { meanH /= 2 } else if meanH < 360 { meanH = (meanH + 360) / 2 } else { meanH = (meanH - 360) / 2 }
        }
        var t = 1 - 0.17 * cos(radians(meanH - 30))
        t += 0.24 * cos(radians(2 * meanH))
        t += 0.32 * cos(radians(3 * meanH + 6))
        t -= 0.20 * cos(radians(4 * meanH - 63))
        let l50 = (meanL - 50) * (meanL - 50)
        let sL = 1 + 0.015 * l50 / (20 + l50).squareRoot()
        let sC = 1 + 0.045 * meanCp
        let sH = 1 + 0.015 * meanCp * t
        let cp7 = pow(meanCp, 7)
        let turn = (meanH - 275) / 25
        let rotation = 60 * exp(-(turn * turn))
        let rT = -2 * (cp7 / (cp7 + 6_103_515_625)).squareRoot() * sin(radians(rotation))
        let x = dL / sL, y = dC / sC, z = dH / sH
        return max(0, x * x + y * y + z * z + rT * y * z).squareRoot()
    }

    private static func radians(_ degrees: Double) -> Double { degrees * .pi / 180 }
    private static func hueAngle(_ a: Double, _ b: Double) -> Double {
        guard a != 0 || b != 0 else { return 0 }
        let degrees = atan2(b, a) * 180 / .pi
        return degrees < 0 ? degrees + 360 : degrees
    }

    /// Nächste Farbe aus einer Liste mit Abstand.
    static func nearest(to color: UInt32, in list: [NamedColor]) -> (color: NamedColor, distance: Double)? {
        list.map { ($0, distance(color, $0.hex)) }.min { $0.1 < $1.1 }
    }

    /// Worin sich eine Farbe von einer anderen unterscheidet, das Stärkste zuerst. Gewicht 1 = deutlich zu sehen.
    static func changes(_ color: UInt32, _ reference: UInt32) -> [(key: String, weight: Double)] {
        let p = lab(color), q = lab(reference)
        let lightness = p.l - q.l
        let strength = p.chroma - q.chroma
        let warmth = p.b - q.b
        let candidates: [(key: String, weight: Double)] = [
            (key: lightness > 0 ? "lighter" : "darker", weight: abs(lightness) / 10),
            (key: strength > 0 ? "stronger" : "softer", weight: abs(strength) / 14),
            (key: warmth > 0 ? "warmer" : "cooler", weight: abs(warmth) / 14)
        ]
        return candidates.sorted { $0.weight > $1.weight }
    }

    /// Höchstens zwei deutliche Unterschiede (Schlüssel, z. B. `lighter`).
    static func differences(_ color: UInt32, _ reference: UInt32) -> [String] {
        changes(color, reference).filter { $0.weight >= 1 }.prefix(2).map(\.key)
    }

    /// Helligkeit 0 (schwarz) bis 1 (weiß), für lesbare Schrift auf Farbflächen.
    static func luminance(_ value: UInt32) -> Double {
        let (r, g, b) = rgb(value)
        return 0.299 * r + 0.587 * g + 0.114 * b
    }

    /// `true`: Auf dieser Farbe ist weiße Schrift gut lesbar (Kontrast mindestens 4,5), sonst dunkle nehmen.
    static func carriesWhiteText(_ value: UInt32) -> Bool {
        let (r, g, b) = rgb(value)
        let light = 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        return 1.05 / (light + 0.05) >= 4.5
    }

    /// Helligkeit nach WCAG, 0 bis 1.
    static func brightness(_ value: UInt32) -> Double {
        let (r, g, b) = rgb(value)
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    /// Kontrast weißer oder schwarzer Schrift auf einer Farbe.
    static func contrast(white: Bool, on value: UInt32) -> Double {
        let light: Double = brightness(value)
        return white ? 1.05 / (light + 0.05) : (light + 0.05) / 0.05
    }

    /// Weiß oder Schwarz: was auf dieser Farbe den höheren Kontrast hat.
    static func prefersWhite(_ value: UInt32) -> Bool { contrast(white: true, on: value) >= contrast(white: false, on: value) }

    /// So viel Kontrast hat ein Name auf seiner Stofflage mindestens.
    static let nameContrast = 5.5

    /// Ruhiger Grund unter einem Namen: die Farbe selbst, auf mittleren Tönen wie Petrol oder Oliv einen Hauch dunkler (unter Weiß) oder heller
    /// (unter Schwarz). Dort haben beide Schriftfarben nur gut 4,5, und das Gewebe drückte es stellenweise auf 4,1.
    static func nameGround(_ value: UInt32) -> UInt32 {
        let white: Bool = prefersWhite(value)
        var result: UInt32 = value
        var step = 0
        while contrast(white: white, on: result) < nameContrast, step < 100 {
            step += 1
            result = mixed(value, toWhite: !white, share: Double(step) / 100)
        }
        return result
    }

    private static func mixed(_ value: UInt32, toWhite: Bool, share: Double) -> UInt32 {
        let (r, g, b) = rgb(value)
        let target: Double = toWhite ? 1 : 0
        func part(_ c: Double) -> UInt32 { UInt32(((c + (target - c) * share) * 255).rounded()) }
        return (part(r) << 16) | (part(g) << 8) | part(b)
    }

    /// Name einer gemessenen Farbe: ein Palettenname, wenn sie ihm sehr nahe kommt, sonst ein grobes Farbwort.
    static func word(_ value: UInt32) -> String {
        let known = SeasonType.allCases.flatMap { $0.palette + $0.avoid }
        if let hit = nearest(to: value, in: known), hit.distance < 5 { return hit.color.name }
        return roughWord(value)
    }

    static func roughWord(_ value: UInt32) -> String {
        let (r, g, b) = rgb(value)
        let maxV = max(r, g, b), minV = min(r, g, b)
        let delta = maxV - minV
        let light = (maxV + minV) / 2
        // Sehr dunkle Farben haben kleine RGB-Abstände, auch wenn das Auge einen Ton sieht: dort entscheidet die Buntheit in Lab.
        let isTintedDark = light > 0.1 && light < 0.35 && lab(value).chroma >= 6
        if delta < 0.08, !isTintedDark {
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

    // MARK: Messen im Foto

    /// Ergebnis einer Messung an einer Stelle im Foto.
    struct Sample: Equatable {
        let color: UInt32
        /// `true`, wenn an der Stelle deutlich verschiedene Farben liegen (Muster, Kante, Streifen).
        let isMixed: Bool
    }

    /// Farbe um einen Bildpunkt (Pixel-Koordinaten), auf dem Gerät gerechnet. Die hellsten und dunkelsten Punkte
    /// (Glanz, Falten) zählen nicht mit; liegen mehrere Farben an der Stelle, wird das gemeldet.
    static func sample(_ image: CGImage, at point: CGPoint, radius: Int? = nil) -> Sample? {
        let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        guard bounds.contains(point) else { return nil }
        let r = CGFloat(radius ?? max(6, min(image.width, image.height) / 40))
        let area = CGRect(x: point.x - r, y: point.y - r, width: 2 * r, height: 2 * r).intersection(bounds)
        guard !area.isNull, area.width >= 1, area.height >= 1, let crop = image.cropping(to: area.integral) else { return nil }
        let side = 16
        guard let dots = pixels(of: crop, side: side) else { return nil }
        let sorted = dots.map { (hex: $0, lab: lab($0)) }.sorted { $0.lab.l < $1.lab.l }
        let cut = sorted.count / 5
        let middle = Array(sorted[cut..<(sorted.count - cut)])
        guard !middle.isEmpty else { return nil }
        var red = 0.0, green = 0.0, blue = 0.0
        for item in middle {
            let (r0, g0, b0) = rgb(item.hex)
            red += linear(r0)
            green += linear(g0)
            blue += linear(b0)
        }
        let n = Double(middle.count)
        let color = hex(red: encoded(red / n), green: encoded(green / n), blue: encoded(blue / n))
        // Muster: Ein spürbarer Teil aller Punkte liegt weit weg vom Mittelwert.
        let mean = lab(color)
        let far = sorted.filter { distance($0.lab, mean) > 20 }.count
        return Sample(color: color, isMixed: Double(far) / Double(sorted.count) > 0.25)
    }

    /// Bildpunkte in sRGB auf ein kleines Quadrat gerechnet.
    private static func pixels(of image: CGImage, side: Int) -> [UInt32]? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        var data = [UInt8](repeating: 0, count: side * side * 4)
        let drawn: Bool = data.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8,
                                          bytesPerRow: side * 4, space: space,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return nil }
        var result: [UInt32] = []
        result.reserveCapacity(side * side)
        for index in stride(from: 0, to: data.count, by: 4) {
            let red = UInt32(data[index]) << 16
            let green = UInt32(data[index + 1]) << 8
            let blue = UInt32(data[index + 2])
            result.append(red | green | blue)
        }
        return result
    }

    /// Licht ausgleichen: `white` ist eine Stelle, die in Wirklichkeit weiß oder grau ist. Der Farbstich dieser Stelle
    /// wird aus `color` herausgerechnet, die Helligkeit bleibt.
    static func balanced(_ color: UInt32, white: UInt32) -> UInt32 {
        let (wr, wg, wb) = rgb(white)
        let w = (linear(wr), linear(wg), linear(wb))
        let grey = (w.0 + w.1 + w.2) / 3
        guard w.0 > 0.01, w.1 > 0.01, w.2 > 0.01 else { return color }
        let (r, g, b) = rgb(color)
        return hex(red: encoded(linear(r) * grey / w.0), green: encoded(linear(g) * grey / w.1), blue: encoded(linear(b) * grey / w.2))
    }

    /// Taugt die Stelle als Weiß oder Grau? Sehr dunkle oder kräftig bunte Stellen nicht.
    static func isUsableWhite(_ color: UInt32) -> Bool {
        let value = lab(color)
        return value.l > 45 && value.chroma < 32
    }
}

// MARK: - Abstand einer Farbe zur eigenen Palette (auf dem Gerät gerechnet, immer gleich)

enum DistanceStage: String, CaseIterable, Identifiable {
    case near, medium, far
    var id: String { rawValue }
    var title: String { T("distance.\(rawValue)") }

    /// Grenzen in CIEDE2000: bis 10 dieselbe Farbfamilie, bis 18 verwandt, darüber eine andere Farbe.
    static func of(_ distance: Double) -> DistanceStage {
        if distance <= 10 { return .near }
        return distance <= 18 ? .medium : .far
    }
}

/// Urteil über eine gemessene Farbe: nur Abstand zur Palette, nie über den Menschen.
struct ColorVerdict: Equatable {
    let color: UInt32
    let nearest: NamedColor
    let distance: Double
    let stage: DistanceStage
    /// Meide-Farbe, der die gemessene Farbe sehr nahe kommt. Nur gesetzt, wenn sie zugleich nicht nah an der Palette liegt.
    let avoid: NamedColor?
    /// Worin sie sich von der nächsten Palettenfarbe unterscheidet (höchstens zwei Schlüssel, z. B. `lighter`).
    let differences: [String]

    init(_ color: UInt32, for type: SeasonType) {
        self.color = color
        let own = ColorMath.nearest(to: color, in: type.palette) ?? (color: type.palette[0], distance: 100)
        nearest = own.color
        distance = own.distance
        let stage = DistanceStage.of(own.distance)
        self.stage = stage
        if stage != .near, let other = ColorMath.nearest(to: color, in: type.avoid), other.distance < 10, other.distance < own.distance {
            avoid = other.color
        } else {
            avoid = nil
        }
        differences = stage == .near ? [] : ColorMath.differences(color, own.color.hex)
    }

    /// Für eine passende Farbe: „Sehr nah an Sand.“ oder „Etwas heller als Sand.“ Gemessen, nicht geschätzt.
    var closeText: String {
        guard let main = ColorMath.changes(color, nearest.hex).first, main.weight >= 0.4 else { return T("near.very", nearest.name) }
        return T("near.bit", T("diff.\(main.key)"), nearest.name)
    }

    /// „Dunkler und kräftiger als Taubenblau.“
    var differenceText: String? {
        switch differences.count {
        case 0: return nil
        case 1: return T("diff.one", T("diff.\(differences[0])"), nearest.name)
        default: return T("diff.two", T("diff.\(differences[0])"), T("diff.\(differences[1])"), nearest.name)
        }
    }
}
