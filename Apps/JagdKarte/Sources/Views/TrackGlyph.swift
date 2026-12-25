import SwiftUI

/// Trittsiegel der Wildarten, eigens gezeichnet (Raster 48 × 48, Laufrichtung oben).
/// Rehwild: zwei schmale, spitze Schalen. Schwarzwild: breiter und stumpfer, dahinter seitlich das Geäfter. Fuchs: schmales Oval, die zwei vorderen
/// Zehen weit vor den äußeren. Dachs: fünf Zehen fast in einer Reihe, lange Krallen, breiter Ballen. Feldhase: die Hinterläufe vor den Vorderläufen.
/// Rotwild trägt ein Geweih, kein Siegel: Die Form seines Tritts hat noch keine Jägerin und kein Jäger bestätigt. Alle übrigen Arten zeigen einen
/// neutralen Punkt, nie das Siegel einer anderen Art: Dam-, Sika-, Muffel- und Gamswild, Vögel und die kleinen Räuber kommen erst nach Bestätigung dazu.
enum TrackGlyph: String, CaseIterable {
    case roe, boar, fox, badger, hare

    struct Part {
        /// Die Form steht rechts der Mitte und wird nach links gespiegelt.
        let mirrored: Bool
        /// Pfad aus M, L, C und Z mit absoluten Punkten.
        let data: String
    }

    static let grid: CGFloat = 48
    /// Einmal gelesen, dann gemerkt.
    private static let all: [TrackGlyph: Path] = Dictionary(uniqueKeysWithValues: allCases.map { ($0, build($0.parts)) })

    var path: Path { Self.all[self] ?? Path() }

    /// Geweih von vorn: zwei Stangen mit Aug- und Mittelspross und Krone.
    static let antlers = build([
        Part(mirrored: true, data: "M25.4 44C25.4 39.5 26.6 36.4 29.6 33.6C26.9 32.2 25.8 29.6 25.6 25.8C27.2 28.6 29.2 30 32.2 30.6"
            + "C34.7 27.6 36.3 24.6 36.9 21.2C34 20.6 31.6 18.6 30.4 15.2C32.6 17 34.8 17.6 37.3 17.3C37.3 12.8 36 8.6 32.8 4.2C36.6 6.6 38.8 9.2 40 12.2"
            + "C40.8 9.4 40.9 6.6 40.2 3.2C43 7.6 43.5 12 42.4 16.2C44.2 15 45.3 13.4 46 11C46.3 15.6 44.8 19 41.5 21.6C40.6 27.4 38 32 33.7 36"
            + "C31.3 38.2 30.4 40.4 30.4 44C28.8 45.2 27 45.2 25.4 44Z")
    ])

    private static func build(_ parts: [Part]) -> Path {
        var result = Path()
        for part in parts {
            let shape = read(part.data)
            result.addPath(shape)
            if part.mirrored { result.addPath(shape, transform: CGAffineTransform(translationX: grid, y: 0).scaledBy(x: -1, y: 1)) }
        }
        return result
    }

    /// Liest „M x y L x y C x y x y x y Z“. Unvollständiges wird ausgelassen.
    static func read(_ data: String) -> Path {
        var path = Path()
        var command: Character = " "
        var number = ""
        var values: [CGFloat] = []
        func finish() {
            if let v = Double(number) { values.append(CGFloat(v)) }
            number = ""
            let p = stride(from: 0, to: values.count - 1, by: 2).map { CGPoint(x: values[$0], y: values[$0 + 1]) }
            switch command {
            case "M": if let a = p.first { path.move(to: a) }
            case "L": if let a = p.first { path.addLine(to: a) }
            case "C": if p.count == 3 { path.addCurve(to: p[2], control1: p[0], control2: p[1]) }
            case "Z": path.closeSubpath()
            default: break
            }
            values = []
        }
        for c in data {
            if c.isLetter {
                finish()
                command = c
            } else if c == " " {
                if let v = Double(number) { values.append(CGFloat(v)) }
                number = ""
            } else {
                number.append(c)
            }
        }
        finish()
        return path
    }

    var parts: [Part] {
        switch self {
        case .roe: return [
            Part(mirrored: true, data: "M26.3 4.5C31.2 9 36 19 36 29.5C36 38 34.2 43 30.8 43C27.4 43 25.5 39 25.3 33.5C25 25 25.2 14 26.3 4.5Z")
        ]
        case .boar: return [
            Part(mirrored: true, data: "M26 4C31.5 5 38 12.5 38.6 21.5C39 28 36.2 32 32 32C27.8 32 25.4 28.8 25.2 24C24.9 17 25.1 10 26 4Z"),
            Part(mirrored: true, data: "M34.6 35.6C37.6 34.4 41.8 36.2 43.2 39.8C44.2 42.6 42.6 44.6 40 43.6C36.8 42.3 34.3 39.4 34.6 35.6Z")
        ]
        case .fox: return [
            Part(mirrored: true, data: "M28.7 8.6C31.6 8.6 33 12 32.6 15.6C32.2 19 30.6 21.2 28.5 21.2C26.3 21.2 25.2 18.6 25.5 15.2C25.8 11.6 26.8 8.6 28.7 8.6Z"),
            Part(mirrored: true, data: "M37.3 18.6C39.7 19.4 40.2 22.6 39.2 26C38.2 29.2 36 31.2 34 30.5C32 29.8 31.9 27 32.9 24C33.9 20.9 35.4 18 37.3 18.6Z"),
            Part(mirrored: true, data: "M29.3 2.6L30.5 7L28.3 7Z"),
            Part(mirrored: true, data: "M39.6 12.8L39.3 17.3L37.3 16.5Z"),
            Part(mirrored: false, data: "M24 28.5C27.2 28.5 29.2 31 31 34C33 37.3 32.8 41.8 29.4 42.3C27.2 42.6 26 41 24 41C22 41 20.8 42.6 18.6 42.3C15.2 41.8 15 37.3 17 34C18.8 31 20.8 28.5 24 28.5Z")
        ]
        case .badger: return [
            Part(mirrored: true, data: "M31.6 11.9C33.2 12.2 34.2 14.2 33.9 16.4C33.6 18.6 32 20.3 30.4 20.1C28.8 19.8 27.8 17.8 28.1 15.6C28.4 13.4 30 11.7 31.6 11.9Z"),
            Part(mirrored: true, data: "M38.9 16.8C40.2 17.3 40.8 19.3 40 21.3C39.3 23.3 37.6 24.5 36.3 24C35 23.5 34.4 21.5 35.2 19.5C35.9 17.5 37.6 16.3 38.9 16.8Z"),
            Part(mirrored: true, data: "M31.6 4L33.4 10.2L30.4 10Z"),
            Part(mirrored: true, data: "M40.4 9.4L40.6 15.2L37.9 14.2Z"),
            Part(mirrored: false, data: "M24 10.4C25.6 10.4 26.9 12.3 26.9 14.6C26.9 16.9 25.6 18.8 24 18.8C22.4 18.8 21.1 16.9 21.1 14.6C21.1 12.3 22.4 10.4 24 10.4Z"),
            Part(mirrored: false, data: "M24 1.8L25.5 8.4L22.5 8.4Z"),
            Part(mirrored: false, data: "M24 24.5C31 24.5 37 28.5 38.4 33.6C39.6 38.4 36.6 42 32 41.4C29 41 26.6 40 24 40C21.4 40 19 41 16 41.4C11.4 42 8.4 38.4 9.6 33.6C11 28.5 17 24.5 24 24.5Z")
        ]
        case .hare: return [
            Part(mirrored: false, data: "M14.8 4C17 3.9 19.1 8 19.5 13.2C19.9 18.5 18.4 22.8 16.2 23C14 23.1 11.9 19 11.5 13.8C11.1 8.5 12.6 4.2 14.8 4Z"),
            Part(mirrored: false, data: "M33.2 2C35.4 2.2 36.9 6.5 36.5 11.8C36.1 17 34 21.1 31.8 21C29.6 20.8 28.1 16.5 28.5 11.2C28.9 6 31 1.9 33.2 2Z"),
            Part(mirrored: false, data: "M23.2 26.1C24.9 26.1 26.2 28.1 26.2 30.5C26.2 32.9 24.9 34.9 23.2 34.9C21.5 34.9 20.2 32.9 20.2 30.5C20.2 28.1 21.5 26.1 23.2 26.1Z"),
            Part(mirrored: false, data: "M25.2 38C26.9 38 28.2 40 28.2 42.4C28.2 44.8 26.9 46.8 25.2 46.8C23.5 46.8 22.2 44.8 22.2 42.4C22.2 40 23.5 38 25.2 38Z")
        ]
        }
    }
}

extension Species {
    /// Trittsiegel der Art, `nil` = Form nicht bestätigt, dann steht ein neutraler Punkt.
    var track: TrackGlyph? {
        switch self {
        case .reh: return .roe
        case .schwarzwild: return .boar
        case .fuchs: return .fox
        case .dachs: return .badger
        case .feldhase: return .hare
        case .rotwild, .damwild, .sikawild, .muffelwild, .gamswild, .waschbaer, .marderhund, .steinmarder, .iltis, .nutria,
             .kaninchen, .fasan, .rebhuhn, .stockente, .wildgans, .ringeltaube, .waldschnepfe, .sonstige: return nil
        }
    }

    /// Was in Listen und auf Bildern steht: Trittsiegel, beim Rotwild das Geweih, sonst `nil` = Punkt.
    var sign: Path? { track?.path ?? (self == .rotwild ? TrackGlyph.antlers : nil) }
}

/// Zeichnet Trittsiegel und Orte der Strecke.
enum TrackArt {
    /// Zeichen der Art um einen Punkt, `size` ist die Höhe des Rasters; `turn` dreht die Laufrichtung (0° = Norden).
    static func mark(_ ctx: GraphicsContext, _ species: Species, at p: CGPoint, size: CGFloat, color: Color, turn: Double = 0) {
        guard let sign = species.sign else {
            let r = size * 0.17
            ctx.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)), with: .color(color))
            return
        }
        let half = TrackGlyph.grid / 2, scale = size / TrackGlyph.grid
        var c = ctx
        c.translateBy(x: p.x, y: p.y)
        c.rotate(by: .degrees(turn))
        c.scaleBy(x: scale, y: scale)
        c.translateBy(x: -half, y: -half)
        c.fill(sign, with: .color(color))
    }

    /// Runder Punkt mit Trittsiegel: weiß, das jüngste Stück schwarz und größer.
    static func disc(_ ctx: GraphicsContext, _ species: Species, at p: CGPoint, radius r: CGFloat, isLatest: Bool) {
        func circle(_ r: CGFloat, _ dy: CGFloat = 0) -> Path { Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r + dy, width: 2 * r, height: 2 * r)) }
        ctx.fill(circle(r + 1, 1), with: .color(.black.opacity(0.18)))
        ctx.fill(circle(r), with: .color(isLatest ? AppRecipe.ink : AppRecipe.card))
        mark(ctx, species, at: p, size: r * 1.5, color: isLatest ? AppRecipe.onInk : AppRecipe.ink)
    }
}

/// Trittsiegel in einer Farbe; ohne Wildart drei Punkte („Mehr“).
struct TrackIcon: View {
    let species: Species?
    var size: CGFloat = 44
    var color = AppRecipe.ink

    var body: some View {
        Group {
            if let species {
                Canvas { ctx, area in
                    TrackArt.mark(ctx, species, at: CGPoint(x: area.width / 2, y: area.height / 2), size: size, color: color)
                }
            } else {
                Image(systemName: "ellipsis").font(.system(size: size * 0.45, weight: .semibold)).foregroundStyle(color)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
