import SwiftUI
import UIKit
import PhotoCore

// Der Rasen aus einzelnen Halmen: eine Bahn ist ein Monat. Gemäht = gemacht, hoch = noch dran, grau = vorbei und nicht abgehakt.
// Die Halme sind zufällig, aber immer gleich (feste Startzahl). Gezeichnet wird einmal je Größe, danach aus dem Zwischenspeicher.

/// Kleiner Zufallsgenerator mit fester Startzahl.
struct GrassRandom {
    private var state: UInt32

    init(_ seed: Int) { state = UInt32(truncatingIfNeeded: seed) }

    mutating func next() -> CGFloat {
        state = state &+ 0x6D2B79F5
        var t = (state ^ (state >> 15)) &* (state | 1)
        t = (t &+ ((t ^ (t >> 7)) &* (t | 61))) ^ t
        return CGFloat(t ^ (t >> 14)) / 4_294_967_296
    }
}

enum GrassKind: Int, Hashable {
    /// Gemäht, vom Betrachter weg gelegt (hell) oder zu ihm hin (dunkel).
    case light, dark
    /// Noch nicht gemäht.
    case tall
    /// Stehen geblieben: der Monat ist vorbei, der Schritt nicht abgehakt.
    case faded

    var isLong: Bool { self == .tall || self == .faded }

    func palette(_ night: Bool) -> [UInt32] {
        switch self {
        case .light: return night ? [0x86BE45, 0x75AD35, 0x9ACF5B, 0x689E2B] : [0xCDEB9E, 0xB6DF7B, 0xA2D25D, 0xC2E68E]
        case .dark: return night ? [0x467E1B, 0x538D24, 0x3A6D14, 0x5F9A2D] : [0x86C240, 0x74B22F, 0x98CE57, 0x65A226]
        case .tall: return night ? [0x2F5F10, 0x3D7517, 0x549026, 0x254D0B, 0x6FAA38] : [0x4F9120, 0x66A92C, 0x83C043, 0x3E7A17, 0xA3D45F]
        case .faded: return night ? [0x3B423A, 0x465046, 0x30362F, 0x525C50, 0x2A302A] : [0xC3CABD, 0xD3D9CD, 0xB2BBAA, 0xDEE3D9, 0xA6B09E]
        }
    }

    func ground(_ night: Bool) -> UInt32 {
        switch self {
        case .light: return night ? 0x5F9428 : 0xAFDA74
        case .dark: return night ? 0x386A13 : 0x70AE2F
        case .tall: return night ? 0x1F450A : 0x4C8C1D
        case .faded: return night ? 0x2B312B : 0xB9C1B2
        }
    }
}

/// Die senkrechte Bahn der Startseite.
enum LaneGeometry {
    /// Breite des Grases, etwa ein Fünftel des Bildschirms.
    static let grass: CGFloat = 76
}

/// Lage der zwölf Bahnen: die des laufenden Monats ist breiter.
enum YearGeometry {
    static let gap: CGFloat = 1.5

    /// `current` 13 = Jahr vorbei, alle Bahnen gleich breit.
    static func lanes(width: CGFloat, current: Int, wide: CGFloat) -> [(x: CGFloat, width: CGFloat)] {
        let hasCurrent = (1...12).contains(current)
        let narrow = hasCurrent ? (width - wide - gap * 11) / 11 : (width - gap * 11) / 12
        var x: CGFloat = 0
        return (1...12).map { month in
            let lane = (x: x, width: month == current ? wide : narrow)
            x += lane.width + gap
            return lane
        }
    }
}

/// Was gezeichnet wird; zugleich der Schlüssel für den Zwischenspeicher.
struct GrassSpec: Hashable {
    enum Shape: Hashable {
        /// Senkrechte Bahn am linken Rand (`LaneGeometry.grass` breit, dazu 6 außerhalb).
        case lane(GrassKind)
        /// Waagerechte Bahn über die ganze Breite.
        case strip(GrassKind)
        /// Zwölf Bahnen; `current` 13 = ganzes Jahr gemäht. `shares` = gemähter Anteil je Monat (0…1);
        /// leer = alles Vergangene gemäht, alles Kommende hoch. Monate vor `first` (erster Start) bleiben leere Flächen.
        case year(current: Int, progress: CGFloat, wide: CGFloat, shares: [CGFloat] = [], first: Int = 1)
    }

    let shape: Shape
    let width: CGFloat
    let height: CGFloat
    let blade: CGFloat
    let night: Bool
    /// Rand ringsum, in den Halme hineinragen dürfen (nur Rasenjahr); in Breite und Höhe enthalten.
    var bleed: CGFloat = 0

    var key: NSString { "\(shape)|\(Int(width))|\(Int(height))|\(blade)|\(night)|\(Int(bleed))" as NSString }
}

enum GrassPainter {
    static let cache = NSCache<NSString, UIImage>()

    static func image(_ spec: GrassSpec) -> UIImage {
        if let known = cache.object(forKey: spec.key) { return known }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let size = CGSize(width: max(spec.width, 1), height: max(spec.height, 1))
        let image = UIGraphicsImageRenderer(size: size, format: format).image { draw(spec, in: $0.cgContext) }
        cache.setObject(image, forKey: spec.key)
        return image
    }

    private static func draw(_ spec: GrassSpec, in c: CGContext) {
        let w = spec.width, h = spec.height, night = spec.night, k = spec.blade
        switch spec.shape {
        case .lane(let kind):
            // Ausgefranste Kante nur unten; oben läuft die Bahn aus dem Bild.
            let bottom: CGFloat = kind == .tall ? 18 : 10
            piece(c, CGRect(x: -6, y: -10, width: LaneGeometry.grass + 6, height: h + 10 - bottom), kind, seed: kind == .tall ? 4 : 5, k: k, night: night, ears: 1500)
        case .strip(let kind):
            c.saveGState()
            c.translateBy(x: 0, y: h)
            c.rotate(by: -.pi / 2)
            let inset: CGFloat = 12
            piece(c, CGRect(x: inset, y: -10, width: h - 2 * inset, height: w + 24), kind, seed: kind.isLong ? 6 : 5, k: k, night: night, ears: kind == .tall ? 1300 : 0)
            c.restoreGState()
        case .year(let current, let progress, let wide, let shares, let first):
            let bleed = spec.bleed
            c.translateBy(x: bleed, y: bleed)
            year(c, w - 2 * bleed, h - 8 - 2 * bleed, current: current, progress: progress, wide: wide, shares: shares, first: first, k: k, night: night)
        }
    }

    private static func year(_ c: CGContext, _ w: CGFloat, _ h: CGFloat, current: Int, progress: CGFloat, wide: CGFloat, shares: [CGFloat], first: Int, k: CGFloat, night: Bool) {
        let lanes = YearGeometry.lanes(width: w, current: current, wide: wide)
        let y: CGFloat = 4
        for month in stride(from: 12, through: 1, by: -1) where month != current {
            let lane = lanes[month - 1]
            let isPast = month < current
            let share: CGFloat = shares.indices.contains(month - 1) ? min(max(shares[month - 1], 0), 1) : (isPast ? 1 : 0)
            let cut = h * share
            // Grund auch unter der Fuge, damit zwischen den Bahnen kein Weiß durchscheint.
            let ground = CGRect(x: lane.x + 1, y: y, width: lane.width + (month < 12 ? YearGeometry.gap : -2), height: h)
            if share < 1, month < first {
                // Vor dem ersten Start: weder gemacht noch versäumt.
                let top: CGFloat = share > 0 ? cut : 6
                c.setFillColor(Rasen.ui(night ? 0x1B1E23 : 0xEEF0F3).cgColor)
                c.fill(CGRect(x: lane.x + 1, y: y + top, width: max(lane.width - 2, 0), height: max(h - top - 6, 0)))
            } else if share < 1 {
                let rest: GrassKind = isPast ? .faded : .tall
                let top: CGFloat = share > 0 ? cut : 6
                fill(c, ground, from: top + 6, to: h - 6, isPast ? (night ? 0x2B312B : 0xB9C1B2) : (night ? 0x2F5F10 : 0x6FAE33))
                piece(c, CGRect(x: lane.x, y: y + top, width: lane.width, height: h - top), rest, seed: month, k: k, night: night, ears: isPast ? 0 : 1400)
            }
            if share > 0 {
                fill(c, ground, from: 4, to: cut - 4, night ? 0x2F5F10 : 0x6FAE33)
                piece(c, CGRect(x: lane.x, y: y, width: lane.width, height: cut), month % 2 == 1 ? .dark : .light, seed: month, k: k, night: night)
            }
        }
        guard current <= 12 else { return }
        let lane = lanes[current - 1]
        let cut = h * min(max(progress, 0), 1)
        // Auch hier Grund bis unter die Fuge zum nächsten Monat, sonst blitzt dort Weiß durch.
        let ground = CGRect(x: lane.x + 1, y: y, width: lane.width + (current < 12 ? YearGeometry.gap : -2), height: h)
        fill(c, ground, from: 6, to: h - 6, night ? 0x2F5F10 : 0x6FAE33)
        if progress < 1 {
            piece(c, CGRect(x: lane.x, y: y + cut, width: lane.width, height: h - cut), .tall, seed: 77, k: k, night: night, ears: 1400)
        }
        piece(c, CGRect(x: lane.x, y: y, width: lane.width, height: cut), current % 2 == 1 ? .dark : .light, seed: 78, k: k, night: night)
    }

    /// Fläche zwischen zwei Höhen eines Rechtecks.
    private static func fill(_ c: CGContext, _ rect: CGRect, from: CGFloat, to: CGFloat, _ color: UInt32) {
        guard to > from else { return }
        c.setFillColor(Rasen.ui(color).cgColor)
        c.fill(CGRect(x: rect.minX, y: rect.minY + from, width: rect.width, height: to - from))
    }

    /// Ein Stück Bahn, senkrecht. `k` = Maßstab der Halme, `ears` = Fläche je Ähre im hohen Gras.
    private static func piece(_ c: CGContext, _ rect: CGRect, _ kind: GrassKind, seed: Int, k: CGFloat, night: Bool, ears: CGFloat = 0) {
        guard rect.width > 4, rect.height > 4 else { return }
        var r = GrassRandom(seed)
        let colors = kind.palette(night).map { Rasen.ui($0).cgColor }
        let tall = kind.isLong
        let root = k.squareRoot()
        let length: CGFloat = (tall ? 20 : 8) * k
        let thick: CGFloat = (tall ? 2.1 : 1.6) * root
        let stepY: CGFloat = (tall ? 2.3 : 1.7) * root
        let stepX: CGFloat = (tall ? 2.6 : 1.55) * root
        c.setFillColor(Rasen.ui(kind.ground(night)).cgColor)
        c.fill(CGRect(x: rect.minX + 1.5, y: rect.minY + (tall ? 6 : 3), width: rect.width - 3, height: max(0, rect.height - (tall ? 9 : 6))))
        let rows = Int((rect.height / stepY).rounded(.up))
        let perRow = Int((rect.width / stepX).rounded(.up))
        for i in 0..<rows {
            let row = kind == .dark ? rows - 1 - i : i
            let y0 = rect.minY + CGFloat(row) * stepY
            for _ in 0..<perRow {
                let x = rect.minX + r.next() * rect.width
                let y = y0 + r.next() * stepY
                if tall {
                    let l = length * (0.6 + r.next() * 0.75)
                    let angle = (r.next() - 0.5) * 1.15 + 0.12
                    let edge = min(x - rect.minX, rect.maxX - x)
                    let bend = (r.next() - 0.5) * 0.9
                    let w = thick * (0.7 + r.next() * 0.6)
                    blade(c, x, y + l * 0.35, edge < 5 ? l * 0.75 : l, angle, bend, w, pick(colors, r.next()))
                } else {
                    let l = length * (0.7 + r.next() * 0.6)
                    let angle = (kind == .light ? 0 : CGFloat.pi) + (r.next() - 0.5) * 0.55
                    let bend = (r.next() - 0.5) * 0.4
                    let w = thick * (0.8 + r.next() * 0.5)
                    blade(c, x, y + (kind == .light ? l * 0.4 : -l * 0.4), l, angle, bend, w, pick(colors, r.next()))
                }
            }
        }
        guard tall, ears > 0 else { return }
        let grain = Rasen.ui(night ? 0xA9C46A : 0xC7DB86).cgColor
        for _ in 0..<Int(rect.width * rect.height / ears) {
            let x = rect.minX + 3 + r.next() * (rect.width - 6)
            let y = rect.minY + rect.height * 0.03 + r.next() * rect.height * 0.95
            let l = 26 * k * (0.8 + r.next() * 0.5)
            let angle = (r.next() - 0.5) * 0.7 + 0.12
            blade(c, x, y, l, angle, 0.3, 1.1 * k, colors[2])
            let tipX = x + sin(angle) * l, tipY = y - cos(angle) * l
            for q in 0..<5 {
                let t = CGFloat(q) / 5 * 8 * k
                blade(c, tipX - sin(angle) * t, tipY + cos(angle) * t, 4.4 * k, angle + (q % 2 == 1 ? 0.55 : -0.55), 0, 1.9 * k, grain)
            }
        }
    }

    private static func pick(_ colors: [CGColor], _ value: CGFloat) -> CGColor {
        colors[min(Int(value * CGFloat(colors.count)), colors.count - 1)]
    }

    /// Ein Halm: am Fuß breit, an der Spitze spitz, leicht gebogen.
    private static func blade(_ c: CGContext, _ x: CGFloat, _ y: CGFloat, _ l: CGFloat, _ angle: CGFloat, _ bend: CGFloat, _ w: CGFloat, _ color: CGColor) {
        let tip = CGPoint(x: x + sin(angle) * l, y: y - cos(angle) * l)
        let mx = x + sin(angle - bend) * l * 0.55, my = y - cos(angle - bend) * l * 0.55
        let nx = cos(angle) * w / 2, ny = sin(angle) * w / 2
        c.setFillColor(color)
        c.beginPath()
        c.move(to: CGPoint(x: x - nx, y: y - ny))
        c.addQuadCurve(to: tip, control: CGPoint(x: mx - nx, y: my - ny))
        c.addQuadCurve(to: CGPoint(x: x + nx, y: y + ny), control: CGPoint(x: mx + nx, y: my + ny))
        c.fillPath()
    }
}

/// Gezeichneter Rasen als Bild. Rechnet im Hintergrund; bis dahin bleibt das vorige Bild stehen.
struct GrassImage: View {
    let shape: GrassSpec.Shape
    let width: CGFloat
    let height: CGFloat
    var blade: CGFloat = 1
    var bleed: CGFloat = 0
    @Environment(\.colorScheme) private var scheme
    @State private var drawn: UIImage?

    private var spec: GrassSpec { GrassSpec(shape: shape, width: width.rounded(), height: height.rounded(), blade: blade, night: scheme == .dark, bleed: bleed) }

    var body: some View {
        let spec = spec
        Group {
            if let image = GrassPainter.cache.object(forKey: spec.key) ?? drawn {
                Image(uiImage: image).resizable()
            } else {
                Color.clear
            }
        }
        .frame(width: max(width, 0), height: max(height, 0))
        .task(id: spec) {
            guard spec.width > 1, spec.height > 1 else { return }
            drawn = await Task.detached(priority: .userInitiated) { GrassPainter.image(spec) }.value
        }
        .accessibilityHidden(true)
    }
}

/// Rasenmäher von oben. `body` = Breite des Gehäuses; `center` sitzt in der Mitte des Gehäuses.
struct MowerImage: View {
    /// Breite des Mähwerks (im Bild 100 von 150 pt).
    let deck: CGFloat
    var sideways = false

    var body: some View {
        let k = deck / 100
        Image(sideways ? "MaeherQuer" : "Maeher")
            .resizable()
            .frame(width: (sideways ? 250 : 150) * k, height: (sideways ? 150 : 250) * k)
            // Im Bild liegt die Gehäusemitte bei (75, 170) bzw. (170, 75).
            .offset(x: sideways ? -45 * k : 0, y: sideways ? 0 : -45 * k)
            .accessibilityHidden(true)
    }
}

/// Die Bahn dieses Monats am linken Rand: oben gemäht, unten hoch, der Mäher steht beim jetzigen Schritt.
struct LaneView: View {
    let height: CGFloat
    /// Höhe des Mähers; `nil` = alles gemäht, der Mäher steht am Ende.
    let mower: CGFloat?
    let isDarkLane: Bool

    /// Mit Platz für überhängende Halme.
    private static let drawn: CGFloat = 112
    private static let blade: CGFloat = 1.2

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var canMove = false

    /// Halme nur in groben Höhenstufen neu zeichnen.
    private var drawnHeight: CGFloat { max((height / 80).rounded(.up) * 80, 160) }
    private var stop: CGFloat { mower ?? max(height - 50, 0) }
    /// Bis hierher reicht das gemähte Gras; darunter schaut es sonst als heller Rand unter dem hohen hervor.
    private var mown: CGFloat { mower == nil ? height : stop + 8 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            GrassImage(shape: .lane(isDarkLane ? .dark : .light), width: Self.drawn, height: drawnHeight, blade: Self.blade)
                .frame(height: height, alignment: .bottom)
                .mask(alignment: .top) { Color.black.frame(height: max(mown, 0)) }
            GrassImage(shape: .lane(.tall), width: Self.drawn, height: drawnHeight, blade: Self.blade)
                .frame(height: height, alignment: .bottom)
                .mask(alignment: .top) {
                    VStack(spacing: 0) {
                        Color.clear.frame(height: max(stop - 6, 0))
                        LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 14)
                        Color.black
                    }
                }
                .opacity(mower == nil ? 0 : 1)
            MowerImage(deck: 60)
                .position(x: LaneGeometry.grass / 2, y: stop)
        }
        .frame(width: Self.drawn, height: height, alignment: .topLeading)
        .animation(canMove ? (reduceMotion ? .easeInOut(duration: 0.2) : .easeInOut(duration: 0.9)) : nil, value: stop)
        .task {
            // Erst nach dem ersten Aufbau fahren, sonst rollt der Mäher beim Öffnen von oben herein.
            try? await Task.sleep(nanoseconds: 700_000_000)
            canMove = true
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Waagerechte Bahn über die ganze Breite, für große Schrift und die Schritt-Seite.
struct StripView: View {
    let height: CGFloat
    /// Anteil der Fahrt (0…1); `nil` = ganz gemäht, ohne Mäher.
    var progress: CGFloat?
    /// Was hinter der gemähten Strecke steht; `nil` = leere Fläche (vor dem ersten Start).
    var rest: GrassKind? = .tall
    /// Der Mäher steht nur dort, wo gerade gearbeitet wird.
    var showsMower = true

    /// Breite des Übergangs von gemäht zu hoch.
    private static let softness: CGFloat = 36

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            ZStack(alignment: .topLeading) {
                GrassImage(shape: .strip(.dark), width: w, height: height, blade: 1.4)
                    .mask(alignment: .leading) { mownMask(width: w) }
                if let progress {
                    let x = w * progress
                    restImage(width: w)
                        .mask(alignment: .leading) {
                            HStack(spacing: 0) {
                                // Weicher Übergang, die Halme greifen ineinander. Ganz am Anfang ist noch nichts gemäht.
                                Color.clear.frame(width: max(x - Self.softness / 2, 0))
                                if x > 0 {
                                    LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing).frame(width: Self.softness)
                                }
                                Color.black
                            }
                        }
                    if showsMower {
                        MowerImage(deck: (height - 24) * 0.95, sideways: true)
                            .position(x: x, y: height / 2)
                    }
                }
            }
        }
        .frame(height: height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Gemähtes Gras endet mit dem Übergang; sonst schaut am Rand Grün hinter dem grauen Gras hervor.
    @ViewBuilder private func mownMask(width: CGFloat) -> some View {
        if let progress {
            let x = width * progress
            HStack(spacing: 0) {
                Color.black.frame(width: max(x, 0))
                if x > 0 {
                    LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: Self.softness / 2)
                }
                Color.clear
            }
        } else {
            Color.black
        }
    }

    @ViewBuilder private func restImage(width: CGFloat) -> some View {
        if let rest {
            GrassImage(shape: .strip(rest), width: width, height: height, blade: 1.4)
        } else {
            ZStack {
                Rasen.bg
                Rasen.empty.padding(.vertical, 12)
            }
            .frame(width: max(width, 0), height: height)
        }
    }
}

/// Das Rasenjahr: zwölf Bahnen, die des laufenden Monats breit und mit Mäher, darunter die Monate.
struct YearField: View {
    /// 1…12, 13 = alles gemäht (ohne Mäher und ohne Monate).
    let current: Int
    /// Anteil der gemähten Bahn im laufenden Monat.
    var progress: CGFloat = 0.5
    /// Gemähter Anteil je Monat; leer = alles Vergangene gemäht.
    var shares: [CGFloat] = []
    /// Erster Monat mit der App; davor sind die Bahnen leer.
    var first: Int = 1
    let height: CGFloat
    var wide: CGFloat = 72
    var deck: CGFloat = 58
    var blade: CGFloat = 1
    var showsMonths = true
    /// Angetippter Monat; sein Buchstabe ist hervorgehoben.
    var selected: Int?
    /// Stand des angetippten Monats, steht direkt unter seiner Bahn („3 von 4 gemacht“).
    var note: String?
    /// Tipp auf eine Bahn. Ohne Aktion ist das Feld ein Bild.
    var onMonth: ((Int) -> Void)?
    /// VoiceOver-Text je Monat.
    var label: (Int) -> String = { MonthName.long($0) }

    /// So weit dürfen Halme über den Rand ragen, statt gerade abgeschnitten zu sein.
    private static let bleed: CGFloat = 16
    /// Abstand zu den Monatsnamen: Die Halme hängen unten über und dürfen kein Wort berühren.
    private var monthGap: CGFloat { (9 * blade).rounded(.up) }
    private static let noteRoom: CGFloat = 20

    /// Der Mäher steht nie so weit oben, dass sein Griff in die Zeile darüber ragt (Griff 1,47 × Breite über der Mitte).
    private var shown: CGFloat {
        let least = (deck * 1.47 - 4) / max(height, 1)
        return min(max(progress, least), 1)
    }

    private var roomBelow: CGFloat {
        guard showsMonths else { return 0 }
        return 18 + monthGap + (note == nil ? 0 : Self.noteRoom)
    }

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let lanes = YearGeometry.lanes(width: w, current: current, wide: wide)
            VStack(spacing: monthGap) {
                ZStack(alignment: .topLeading) {
                    GrassImage(shape: shape, width: w + 2 * Self.bleed, height: height + 8 + 2 * Self.bleed, blade: blade, bleed: Self.bleed)
                        .offset(x: -Self.bleed, y: -Self.bleed)
                        .allowsHitTesting(false)
                    if (1...12).contains(current) {
                        MowerImage(deck: deck)
                            .position(x: lanes[current - 1].x + wide / 2, y: 4 + height * shown)
                            .allowsHitTesting(false)
                    }
                    if let onMonth { taps(lanes, onMonth) }
                }
                .frame(width: w, height: height + 8, alignment: .topLeading)
                if showsMonths {
                    VStack(spacing: 2) {
                        months(lanes)
                        if let note { noteLine(note, lanes) }
                    }
                }
            }
        }
        .frame(height: height + 8 + roomBelow)
    }

    private func noteLine(_ text: String, _ lanes: [(x: CGFloat, width: CGFloat)]) -> some View {
        let month = min(max(selected ?? current, 1), 12)
        let lane = lanes[month - 1]
        return CenteredUnder(center: lane.x + lane.width / 2) {
            Text(text).font(.footnote.weight(.semibold)).foregroundStyle(Rasen.ink).lineLimit(1)
        }
        .frame(height: 18)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityHidden(true)
    }

    private var shape: GrassSpec.Shape {
        .year(current: current, progress: Self.rounded(shown), wide: wide, shares: shares.map(Self.rounded), first: first)
    }

    private static func rounded(_ value: CGFloat) -> CGFloat { (value * 100).rounded() / 100 }

    private func taps(_ lanes: [(x: CGFloat, width: CGFloat)], _ action: @escaping (Int) -> Void) -> some View {
        HStack(spacing: YearGeometry.gap) {
            ForEach(1...12, id: \.self) { month in
                Button { action(month) } label: {
                    Color.clear.frame(width: max(lanes[month - 1].width, 0)).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(label(month))
                .accessibilityAddTraits(month == selected ? .isSelected : [])
            }
        }
    }

    private func months(_ lanes: [(x: CGFloat, width: CGFloat)]) -> some View {
        HStack(spacing: YearGeometry.gap) {
            ForEach(1...12, id: \.self) { month in
                let isStrong = month == (selected ?? current)
                Text(month == current ? MonthName.long(month) : MonthName.letter(month))
                    .font(.caption.weight(isStrong ? .semibold : .medium))
                    .foregroundStyle(isStrong ? Rasen.ink : Rasen.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: max(lanes[month - 1].width, 0), height: 18)
                    .background { if month == selected { Capsule().fill(Rasen.line) } }
            }
        }
        .frame(height: 18)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityHidden(true)
    }
}

/// Setzt einen kurzen Text mittig unter eine Stelle, ohne dass er am Rand übersteht.
private struct CenteredUnder: Layout {
    let center: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let own = subviews.first?.sizeThatFits(.unspecified) ?? .zero
        return CGSize(width: proposal.width ?? own.width, height: own.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let text = subviews.first else { return }
        let own = text.sizeThatFits(.unspecified)
        let limit = max(bounds.width - own.width, 0)
        let x = min(max(center - own.width / 2, 0), limit)
        text.place(at: CGPoint(x: bounds.minX + x, y: bounds.minY), proposal: .unspecified)
    }
}

/// Saat oder Dünger auf einer gemähten Bahn, von links nach rechts dichter. Mehr je m² = mehr Körner (Bild, keine Stückzahl).
struct SpreadView: View {
    let material: Material
    let perSquareMeter: Double
    let height: CGFloat

    private static let limit = 640
    /// Lage der Körner auf 393 × 176, einmal gerechnet; die ersten n gelten.
    private static let grains: [(x: CGFloat, y: CGFloat, size: CGFloat, angle: CGFloat)] = {
        var r = GrassRandom(3)
        var result: [(x: CGFloat, y: CGFloat, size: CGFloat, angle: CGFloat)] = []
        var tries = 0
        while result.count < limit, tries < 12_000 {
            tries += 1
            let x = r.next() * 393, y = r.next() * 176
            guard y > 12, y < 164 else { continue }
            let edge: CGFloat = y < 24 || y > 152 ? 0.12 : 1
            let wave: CGFloat = 26 * sin(y / 19) + 14 * sin(y / 7 + x / 40)
            let depth: CGFloat = min(1, max(0, ((x + wave) / 393 - 0.12) * 1.35))
            guard r.next() < edge * pow(max(depth, 0.02), 1.7) else { continue }
            guard !result.contains(where: { hypot($0.x - x, $0.y - y) < 6.5 }) else { continue }
            result.append((x: x, y: y, size: 0.8 + r.next() * 0.4, angle: r.next() * 6.283))
        }
        return result
    }()

    private var count: Int {
        let share = perSquareMeter / material.perSquareMeter
        return min(max(Int(420 * share), 40), Self.grains.count)
    }

    var body: some View {
        ZStack {
            StripView(height: height)
            Canvas { context, size in
                let k = size.width / 393
                let seed = context.resolve(Image("Korn"))
                let isSeed = material == .seedRepair || material == .seedNew
                for grain in Self.grains.prefix(count) {
                    var c = context
                    c.translateBy(x: grain.x * k, y: grain.y / 176 * size.height)
                    if isSeed {
                        c.rotate(by: .radians(Double(grain.angle)))
                        let w: CGFloat = 17.6 * grain.size
                        c.draw(seed, in: CGRect(x: -w / 2, y: -w * 0.25, width: w, height: w * 14 / 24))
                    } else {
                        let d: CGFloat = 5 * grain.size
                        c.fill(Path(ellipseIn: CGRect(x: -d / 2 + 1, y: -d / 2 + 1.5, width: d, height: d)), with: .color(.black.opacity(0.28)))
                        c.fill(Path(ellipseIn: CGRect(x: -d / 2, y: -d / 2, width: d, height: d)), with: .color(Color(hex: 0xF2F4F6)))
                    }
                }
            }
        }
        .frame(height: height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
