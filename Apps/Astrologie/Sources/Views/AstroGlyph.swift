import SwiftUI

/// Eigene Planeten- und Tierkreiszeichen, gezeichnet auf einem Raster von 24 × 24 (keine Schriftzeichen, keine Emojis).
/// Kürzel: M/L/C/Z wie bei SVG, „O x y r“ = Kreis als Linie, „D x y r“ = gefüllter Punkt.
enum GlyphData {
    static let planets: [Planet: String] = [
        .sun: "O 12 12 8 D 12 12 1.8",
        .moon: "M 15.8 4 C 9 2.6 4.8 7.4 4.8 12 C 4.8 16.6 9 21.4 15.8 20 C 11.8 18.2 9.9 15.2 9.9 12 C 9.9 8.8 11.8 5.8 15.8 4 Z",
        .mercury: "O 12 10.4 4.2 M 7.8 2.4 C 8 4.9 9.7 6.2 12 6.2 C 14.3 6.2 16 4.9 16.2 2.4 M 12 14.6 L 12 22 M 8.8 18.4 L 15.2 18.4",
        .venus: "O 12 8.4 5.2 M 12 13.6 L 12 22 M 8.4 17.8 L 15.6 17.8",
        .mars: "O 9.8 14.2 5.6 M 13.8 10.2 L 20 4 M 14.8 4 L 20 4 L 20 9.2",
        .jupiter: "M 5.6 7.6 C 6 3.6 12 2.8 12.4 7.4 C 12.7 11.4 9 14 5.2 16.2 L 19 16.2 M 15.4 4.4 L 15.4 21",
        .saturn: "M 8.8 3 L 8.8 16 M 5.6 6.4 L 13 6.4 M 8.8 11.6 C 11 8 16.8 8.6 16.5 13 C 16.3 15.8 13.4 17 13.7 19.4 C 13.9 21.2 16 21.4 17.4 20",
        .uranus: "M 6.4 4 L 6.4 13 M 17.6 4 L 17.6 13 M 6.4 8.5 L 17.6 8.5 M 12 4 L 12 15.2 O 12 18 2.8",
        .neptune: "M 5.4 4.6 C 5.4 11.6 8 13.6 12 13.6 C 16 13.6 18.6 11.6 18.6 4.6 M 12 3.4 L 12 21.6 M 8.6 17.8 L 15.4 17.8",
        .pluto: "O 12 6.4 3.2 M 5.4 6 C 5.4 11.4 8.4 13.6 12 13.6 C 15.6 13.6 18.6 11.4 18.6 6 M 12 13.6 L 12 21.6 M 8.6 17.8 L 15.4 17.8",
        .node: "O 6.4 16.8 2.5 O 17.6 16.8 2.5 M 8.2 15 C 4.6 11 5.4 4.4 12 4.4 C 18.6 4.4 19.4 11 15.8 15"
    ]

    static let signs: [Sign: String] = [
        .aries: "M 12 21 L 12 10 C 12 2.6 4 2.6 4 7.8 C 4 10 5.2 11.2 7 11 M 12 10 C 12 2.6 20 2.6 20 7.8 C 20 10 18.8 11.2 17 11",
        .taurus: "O 12 15.2 5.4 M 4.4 3.4 C 6.6 3.6 6.8 9.8 12 9.8 C 17.2 9.8 17.4 3.6 19.6 3.4",
        .gemini: "M 5 3.8 C 9 6.2 15 6.2 19 3.8 M 5 20.2 C 9 17.8 15 17.8 19 20.2 M 9 5.4 L 9 18.6 M 15 5.4 L 15 18.6",
        .cancer: "O 7.4 10 2.6 O 16.6 14 2.6 M 4.8 10 C 5 5 14.6 3.8 20 7.4 M 19.2 14 C 19 19 9.4 20.2 4 16.6",
        .leo: "O 7.6 14.4 2.8 M 9.9 12.8 C 8.4 8.6 7.8 3.6 12.6 3.6 C 17.6 3.6 16.6 8.8 15 12.4 C 13.6 15.6 13 20.4 16.6 20.4 C 18.2 20.4 19 19.4 19.2 18",
        .virgo: "M 3.6 5 C 5.2 5 5.6 6 5.6 7.6 L 5.6 18 M 5.6 7.6 C 6.6 4.4 10.1 4.4 10.1 7.6 L 10.1 18 M 10.1 7.6 C 11.1 4.4 14.6 4.4 14.6 7.6 L 14.6 16.8 C 14.6 19.4 16.4 21 18.6 21 M 14.6 10.6 C 16.6 7.4 20.4 8.6 20 12 C 19.6 15.4 15.4 18.4 12 20.4",
        .libra: "M 4 20 L 20 20 M 4 15.8 L 9.4 15.8 C 5.6 12 7.2 6 12 6 C 16.8 6 18.4 12 14.6 15.8 L 20 15.8",
        .scorpio: "M 3 5 C 4.6 5 5 6 5 7.6 L 5 18 M 5 7.6 C 6 4.4 9.5 4.4 9.5 7.6 L 9.5 18 M 9.5 7.6 C 10.5 4.4 14 4.4 14 7.6 L 14 16.4 C 14 19.4 16.6 20 20 18.4 M 17.6 15.8 L 20.4 18.3 L 18.4 21.2",
        .sagittarius: "M 5 19 L 19 5 M 11.6 5 L 19 5 L 19 12.4 M 6.8 11.6 L 12.4 17.2",
        .capricorn: "M 3.8 5 C 6.2 5 6.8 7 6.8 9.4 L 6.8 16 M 6.8 9.4 C 7.8 4.6 12.4 4.6 12.4 9 L 12.4 17 C 12.4 19.6 11 21 8.8 21 M 12.4 15.4 C 13.4 12 19.6 12 19.6 15.8 C 19.6 19.6 13.6 19.6 12.4 15.4",
        .aquarius: "M 3.6 10.4 L 7.4 7.2 L 10.4 10.4 L 14.2 7.2 L 17.2 10.4 L 20.6 7.2 M 3.6 17 L 7.4 13.8 L 10.4 17 L 14.2 13.8 L 17.2 17 L 20.6 13.8",
        .pisces: "M 6 3.8 C 10.6 8.4 10.6 15.6 6 20.2 M 18 3.8 C 13.4 8.4 13.4 15.6 18 20.2 M 5 12 L 19 12"
    ]

    /// Zerlegt ein Kürzel in Linien und gefüllte Punkte (Raster 24, verschoben und skaliert auf `rect`).
    static func paths(_ code: String, in rect: CGRect) -> (stroke: Path, fill: Path) {
        let scale = min(rect.width, rect.height) / 24
        let origin = CGPoint(x: rect.midX - 12 * scale, y: rect.midY - 12 * scale)
        let parts = code.split(separator: " ")
        var stroke = Path(), fill = Path()
        var i = 0
        func number() -> CGFloat {
            defer { i += 1 }
            return i < parts.count ? CGFloat(Double(parts[i]) ?? 0) : 0
        }
        func point() -> CGPoint {
            let x = number(), y = number()
            return CGPoint(x: origin.x + x * scale, y: origin.y + y * scale)
        }
        while i < parts.count {
            let command = parts[i]
            i += 1
            switch command {
            case "M": stroke.move(to: point())
            case "L": stroke.addLine(to: point())
            case "C":
                let a = point(), b = point(), end = point()
                stroke.addCurve(to: end, control1: a, control2: b)
            case "Z": stroke.closeSubpath()
            case "O", "D":
                let c = point(), r = number() * scale
                let circle = CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)
                if command == "O" { stroke.addEllipse(in: circle) } else { fill.addEllipse(in: circle) }
            default: break
            }
        }
        return (stroke, fill)
    }

    /// Zeichnet ein Zeichen in eine Leinwand.
    static func draw(_ code: String, in context: GraphicsContext, at center: CGPoint, size: CGFloat, color: Color, weight: CGFloat = 1.6) {
        let rect = CGRect(x: center.x - size / 2, y: center.y - size / 2, width: size, height: size)
        let p = paths(code, in: rect)
        context.stroke(p.stroke, with: .color(color), style: StrokeStyle(lineWidth: weight, lineCap: .round, lineJoin: .round))
        context.fill(p.fill, with: .color(color))
    }
}

/// Ein Zeichen als eigene Ansicht (Listen, Legenden).
struct AstroGlyph: View {
    let code: String
    var size: CGFloat = 18
    var color: Color = Ink.midnight

    init(planet: Planet, size: CGFloat = 18, color: Color = Ink.midnight) {
        code = GlyphData.planets[planet] ?? ""
        self.size = size
        self.color = color
    }

    init(sign: Sign, size: CGFloat = 18, color: Color = Ink.midnight) {
        code = GlyphData.signs[sign] ?? ""
        self.size = size
        self.color = color
    }

    var body: some View {
        Canvas { context, canvas in
            GlyphData.draw(code, in: context, at: CGPoint(x: canvas.width / 2, y: canvas.height / 2), size: size - 2, color: color, weight: max(1.2, size / 13))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
