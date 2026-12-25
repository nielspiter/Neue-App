import SwiftUI

/// Die Frucht der Woche im Bauch, womit der Text daneben vergleicht. Ein Satz für alle Wochen: nur Malvetöne,
/// jedes Teil bekommt dasselbe Licht von links oben. Zeichnungen in `FruitPaths`.
enum Fruit {
    /// Wie ein Teil gefärbt wird.
    enum Tone: String {
        /// Runder Körper mit Licht.
        case part = "P"
        /// Stiel, Blatt, Schale.
        case dark = "K"
        /// Helles Fruchtfleisch.
        case flesh = "H"
        /// Vertiefung.
        case dent = "D"
        /// Glanz.
        case shine = "W"
        /// Feine Linie.
        case line = "L"
    }

    struct Layer {
        let tone: Tone
        let path: Path
    }

    /// Jede Zeichnung einmal gelesen.
    static let all: [String: [Layer]] = parse(FruitPaths.text)

    static func parse(_ text: String) -> [String: [Layer]] {
        var found: [String: [Layer]] = [:]
        var name = ""
        for line in text.split(separator: "\n") {
            let words: [Substring] = line.split(separator: " ")
            guard let first = words.first else { continue }
            if first == "#", words.count > 1 {
                name = String(words[1])
            } else if let tone = Tone(rawValue: String(first)), let path = curve(words.dropFirst()) {
                found[name, default: []].append(Layer(tone: tone, path: path))
            }
        }
        return found
    }

    /// Nur M, C und Z, absolut; `nil`, wenn etwas nicht stimmt.
    private static func curve(_ words: ArraySlice<Substring>) -> Path? {
        var path = Path()
        var rest = words
        func point() -> CGPoint? {
            guard let first = rest.popFirst(), let x = Double(String(first)),
                  let second = rest.popFirst(), let y = Double(String(second)) else { return nil }
            return CGPoint(x: x, y: y)
        }
        while let command = rest.popFirst() {
            switch command {
            case "M":
                guard let start = point() else { return nil }
                path.move(to: start)
            case "C":
                guard let one = point(), let two = point(), let end = point() else { return nil }
                path.addCurve(to: end, control1: one, control2: two)
            case "Z": path.closeSubpath()
            default: return nil
            }
        }
        return path.isEmpty ? nil : path
    }

    /// Durchmesser im Bauch: wächst gleichmäßig mit der Woche.
    static func diameter(girth: CGFloat, unit: CGFloat) -> CGFloat { (2.8 + 51.2 * girth) * unit }
}

/// Zeichnet eine Frucht in ihr Feld. Schmuck für VoiceOver: Der Vergleich steht als Text daneben.
struct FruitView: View {
    let key: String

    private static let round = Gradient(stops: [
        Gradient.Stop(color: Color(hex: 0xF9E1ED), location: 0),
        Gradient.Stop(color: Color(hex: 0xE3A9CA), location: 0.5),
        Gradient.Stop(color: Color(hex: 0xC66DA1), location: 1)
    ])
    private static let dark = Gradient(colors: [Color(hex: 0xB04A82), Color(hex: 0x7A2452)])
    private static let flesh = Color(hex: 0xFAE7F0)
    private static let deep = Color(hex: 0xA83672)

    var body: some View {
        Canvas { context, size in
            let side: CGFloat = min(size.width, size.height) / 100
            var field = context
            field.scaleBy(x: side, y: side)
            for layer in Fruit.all[key] ?? [] { Self.draw(layer, in: field) }
        }
        .accessibilityHidden(true)
    }

    private static func draw(_ layer: Fruit.Layer, in field: GraphicsContext) {
        switch layer.tone {
        case .part: light(layer.path, round, in: field)
        case .dark: light(layer.path, dark, in: field)
        case .flesh: field.fill(layer.path, with: .color(flesh))
        case .dent: field.fill(layer.path, with: .color(deep.opacity(0.42)))
        case .shine: field.fill(layer.path, with: .color(Color.white.opacity(0.5)))
        case .line: field.stroke(layer.path, with: .color(deep.opacity(0.5)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        }
    }

    /// Licht im eigenen Maß des Teils: Auch eine schmale Rippe hat eine helle und eine dunkle Seite.
    private static func light(_ path: Path, _ gradient: Gradient, in field: GraphicsContext) {
        let box: CGRect = path.boundingRect
        guard box.width > 0, box.height > 0 else { return }
        let toUnit = CGAffineTransform(scaleX: 1 / box.width, y: 1 / box.height).translatedBy(x: -box.minX, y: -box.minY)
        var part = field
        part.translateBy(x: box.minX, y: box.minY)
        part.scaleBy(x: box.width, y: box.height)
        part.fill(path.applying(toUnit), with: .radialGradient(gradient, center: CGPoint(x: 0.34, y: 0.26), startRadius: 0, endRadius: 0.86))
    }
}
