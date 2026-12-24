import SwiftUI

/// Alle Zeichen der App, im Feld 24 × 24 gezeichnet (M, L, C mit festen Punkten, Z schließt). Eigene Linien statt Systemzeichen, damit
/// Leiste, Pfeile und Flugzeug überall gleich stark sind.
enum Glyph: String {
    case back = "M 15 5 L 8 12 L 15 19"
    case next = "M 9 5 L 16 12 L 9 19"
    case choose = "M 8 9.5 L 12 5.5 L 16 9.5 M 8 14.5 L 12 18.5 L 16 14.5"
    case plus = "M 12 5 L 12 19 M 5 12 L 19 12"
    case close = "M 6 6 L 18 18 M 18 6 L 6 18"
    case check = "M 5 12.5 L 9.5 17 L 19 7.5"
    case person = "M 8.2 8.3 C 8.2 6.201 9.901 4.5 12 4.5 C 14.099 4.5 15.8 6.201 15.8 8.3 C 15.8 10.399 14.099 12.1 12 12.1 C 9.901 12.1 8.2 10.399 8.2 8.3 Z M 4.8 20 C 5.6 16.2 8.5 14.4 12 14.4 C 15.5 14.4 18.4 16.2 19.2 20"
    case plane = "M 23 12 C 23 11 21.8 10.3 20.3 10.3 L 15.2 10.3 L 9.3 1.5 L 7.2 1.5 L 10.1 10.3 L 5.3 10.3 L 3.2 7.7 L 1.5 7.7 L 2.7 12 L 1.5 16.3 L 3.2 16.3 L 5.3 13.7 L 10.1 13.7 L 7.2 22.5 L 9.3 22.5 L 15.2 13.7 L 20.3 13.7 C 21.8 13.7 23 13 23 12 Z"
    case scales = "M 12 3.5 L 12 20 M 7.5 20.5 L 16.5 20.5 M 4.5 7.5 L 12 5.5 L 19.5 7.5 M 5 7.5 L 2 14 L 8 14 Z M 19 7.5 L 16 14 L 22 14 Z M 2 14 C 2 15.436 3.343 16.6 5 16.6 C 6.657 16.6 8 15.436 8 14 M 16 14 C 16 15.436 17.343 16.6 19 16.6 C 20.657 16.6 22 15.436 22 14"
    case book = "M 6.5 3.5 L 17.5 3.5 C 18.328 3.5 19 4.172 19 5 L 19 20.5 L 7 20.5 C 5.785 20.5 4.8 19.515 4.8 18.3 L 4.8 5.2 C 4.8 4.261 5.561 3.5 6.5 3.5 Z M 5 18.2 C 5.15 17.214 6.003 16.489 7 16.5 L 19 16.5 M 8.5 3.5 L 8.5 16.5"
    case calendar = "M 6.5 5.5 L 17.5 5.5 C 18.881 5.5 20 6.619 20 8 L 20 17.5 C 20 18.881 18.881 20 17.5 20 L 6.5 20 C 5.119 20 4 18.881 4 17.5 L 4 8 C 4 6.619 5.119 5.5 6.5 5.5 Z M 4 10 L 20 10 M 8.5 3.5 L 8.5 7 M 15.5 3.5 L 15.5 7"
    case share = "M 12 15 L 12 4 M 8 7.5 L 12 3.5 L 16 7.5 M 6.5 11 L 6 11 C 5.172 11 4.5 11.672 4.5 12.5 L 4.5 18.5 C 4.5 19.328 5.172 20 6 20 L 18 20 C 18.828 20 19.5 19.328 19.5 18.5 L 19.5 12.5 C 19.5 11.672 18.828 11 18 11 L 17.5 11"
    case ring = "M 3 12 C 3 7.029 7.029 3 12 3 C 16.971 3 21 7.029 21 12 C 21 16.971 16.971 21 12 21 C 7.029 21 3 16.971 3 12 Z"
    case disc = "M 2 12 C 2 6.477 6.477 2 12 2 C 17.523 2 22 6.477 22 12 C 22 17.523 17.523 22 12 22 C 6.477 22 2 17.523 2 12 Z"
    case tick = "M 7.5 12.3 L 10.5 15.3 L 16.5 9"
    case search = "M 5 11 C 5 7.686 7.686 5 11 5 C 14.314 5 17 7.686 17 11 C 17 14.314 14.314 17 11 17 C 7.686 17 5 14.314 5 11 Z M 15.5 15.5 L 20 20"

    var isFilled: Bool { self == .plane || self == .disc }
}

struct GlyphShape: Shape {
    let glyph: Glyph

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 24
        var p = Path()
        var parts = glyph.rawValue.split(separator: " ").makeIterator()
        func point() -> CGPoint {
            let x = Double(parts.next() ?? "") ?? 0, y = Double(parts.next() ?? "") ?? 0
            return CGPoint(x: rect.minX + CGFloat(x) * scale, y: rect.minY + CGFloat(y) * scale)
        }
        while let word = parts.next() {
            switch word {
            case "M": p.move(to: point())
            case "L": p.addLine(to: point())
            case "C":
                let one = point(), two = point(), end = point()
                p.addCurve(to: end, control1: one, control2: two)
            default: p.closeSubpath()
            }
        }
        return p
    }
}

/// Ein Zeichen in seiner Größe; `weight` ist die Strichstärke im Feld 24. Für VoiceOver spricht immer der Text daneben.
struct Icon: View {
    let glyph: Glyph
    var size: CGFloat = 24
    var weight: CGFloat = 1.75

    init(_ glyph: Glyph, size: CGFloat = 24, weight: CGFloat = 1.75) {
        self.glyph = glyph
        self.size = size
        self.weight = weight
    }

    var body: some View {
        Group {
            if glyph.isFilled { GlyphShape(glyph: glyph).fill() } else {
                GlyphShape(glyph: glyph).stroke(style: StrokeStyle(lineWidth: weight * size / 24, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Pfeil: Dahinter liegt eine Seite.
struct Arrow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var body: some View {
        Icon(.next, size: typeSize.isAccessibilitySize ? 22 : 13, weight: 2.6).foregroundStyle(Palette.muted)
    }
}

/// Wert mit Doppelpfeil: Dahinter liegt ein Menü.
struct ChoiceLabel: View {
    let text: String
    var schrift = Schrift.t17
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 4) {
            Text(text).schrift(schrift).multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .fixedSize(horizontal: false, vertical: true)
            Icon(.choose, size: typeSize.isAccessibilitySize ? 24 : 16)
        }
        .foregroundStyle(Palette.accent)
        .contentShape(Rectangle())
    }
}
