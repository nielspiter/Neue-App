import SwiftUI

/// Das Maskottchen als Sticker: sitzender Fuchs aus festen Umrissen mit weißem Schnittrand (dieselbe Zeichnung wie das App-Symbol).
struct FoxView: View {
    var size: CGFloat = 150
    /// Augen zu, z. B. wenn die Gratis-Entdeckungen für heute verbraucht sind.
    var sleeping = false
    /// Neigt den Kopf, solange der Fuchs nachdenkt.
    var thinking = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tilt = false

    var body: some View {
        Canvas { context, area in
            let scale = min(area.width, area.height) / 220
            context.translateBy(x: 6 * scale, y: 10 * scale)
            context.scaleBy(x: scale, y: scale)
            // Weißer Schnittrand mit zartem Schatten, wie bei jedem Sticker der App.
            context.drawLayer { layer in
                layer.addFilter(.shadow(color: Color(uiColor: UIColor(rgb: 0x1B1F3B)).opacity(0.22), radius: 4, x: 0, y: 3))
                layer.drawLayer { inner in
                    for part in FoxArt.parts {
                        inner.fill(part.path, with: .color(.white))
                        inner.stroke(part.path, with: .color(.white), style: StrokeStyle(lineWidth: 13, lineJoin: .round))
                    }
                }
            }
            for part in FoxArt.parts { context.fill(part.path, with: .color(part.color.value)) }
            for x in [66.0, 134.0] { drawEye(at: x, in: context) }
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(thinking && tilt ? 5 : 0), anchor: .bottom)
        .animation(thinking && !reduceMotion ? Animation.easeInOut(duration: 0.7).repeatForever(autoreverses: true) : nil, value: tilt)
        .onAppear { if thinking, !reduceMotion { tilt = true } }
        .accessibilityHidden(true)
    }

    private func drawEye(at x: CGFloat, in context: GraphicsContext) {
        let ink = GraphicsContext.Shading.color(FoxArt.Tone.ink.value)
        if sleeping {
            var lid = Path()
            lid.move(to: CGPoint(x: x - 10, y: 82))
            lid.addQuadCurve(to: CGPoint(x: x + 10, y: 82), control: CGPoint(x: x, y: 92))
            context.stroke(lid, with: ink, style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
        } else {
            context.fill(Path(ellipseIn: CGRect(x: x - 8.5, y: 72, width: 17, height: 20)), with: ink)
            context.fill(Path(ellipseIn: CGRect(x: x, y: 75, width: 6, height: 6)), with: .color(.white))
        }
    }
}

/// Umrisse des Fuchses in einem Feld von 200 × 200 (Vorlage: `icon.svg`).
enum FoxArt {
    enum Tone {
        case orange, white, ink
        var value: Color {
            switch self {
            case .orange: return Color(uiColor: UIColor(rgb: 0xF0672A))
            case .white: return .white
            case .ink: return Color(uiColor: UIColor(rgb: 0x1B1F3B))
            }
        }
    }

    struct Part {
        let path: Path
        let color: Tone
        init(d: String, color: Tone) {
            path = FoxArt.path(d)
            self.color = color
        }
    }

    static let parts: [Part] = [
        Part(d: "M128 168 C158 176 190 160 188 126 C187 108 178 96 170 90 C170 108 160 120 146 126 C134 131 126 146 128 168 Z", color: .orange),
        Part(d: "M170 90 C178 96 187 108 188 126 C180 122 172 122 165 116 C169 109 170 100 170 90 Z", color: .white),
        Part(d: "M62 184 C54 160 66 122 100 122 C134 122 146 160 138 184 C136 191 64 191 62 184 Z", color: .orange),
        Part(d: "M82 128 C82 150 90 166 100 166 C110 166 118 150 118 128 Z", color: .white),
        Part(d: "M76 190 C72 178 78 168 87 168 C96 168 99 178 97 190 Z", color: .ink),
        Part(d: "M103 190 C101 178 104 168 113 168 C122 168 128 178 124 190 Z", color: .ink),
        Part(d: "M36 74 C28 46 32 20 42 14 C52 14 74 32 84 50 Z", color: .orange),
        Part(d: "M164 74 C172 46 168 20 158 14 C148 14 126 32 116 50 Z", color: .orange),
        Part(d: "M44 58 C39 42 41 30 45 27 C52 30 62 40 68 48 Z", color: .ink),
        Part(d: "M156 58 C161 42 159 30 155 27 C148 30 138 40 132 48 Z", color: .ink),
        Part(d: "M100 38 C140 38 172 58 176 84 C178 96 166 104 152 112 C136 121 118 144 100 144 C82 144 64 121 48 112 C34 104 22 96 24 84 C28 58 60 38 100 38 Z", color: .orange),
        Part(d: "M24 86 C40 78 66 84 78 98 C88 109 94 112 100 112 C106 112 112 109 122 98 C134 84 160 78 176 86 C177 97 166 104 152 112 C136 121 118 144 100 144 C82 144 64 121 48 112 C34 104 23 97 24 86 Z", color: .white),
        Part(d: "M88 122 C88 116 94 114 100 114 C106 114 112 116 112 122 C112 129 105 134 100 134 C95 134 88 129 88 122 Z", color: .ink)
    ]

    /// Liest die Umriss-Sprache der Vorlage: M (Start), L (Linie), C (Kurve), Z (schließen), alles in festen Koordinaten.
    static func path(_ text: String) -> Path {
        var path = Path()
        var numbers: [CGFloat] = []
        var command = ""
        func finish() {
            let points = stride(from: 0, to: numbers.count - 1, by: 2).map { CGPoint(x: numbers[$0], y: numbers[$0 + 1]) }
            switch command {
            case "M": if let p = points.first { path.move(to: p) }
            case "L": points.forEach { path.addLine(to: $0) }
            case "C":
                for start in stride(from: 0, to: points.count - 2, by: 3) {
                    path.addCurve(to: points[start + 2], control1: points[start], control2: points[start + 1])
                }
            case "Z": path.closeSubpath()
            default: break
            }
            numbers = []
        }
        for token in text.replacingOccurrences(of: "([A-Z])", with: " $1 ", options: .regularExpression).split(separator: " ") {
            if let value = Double(token) {
                numbers.append(CGFloat(value))
            } else {
                finish()
                command = String(token)
            }
        }
        finish()
        return path
    }
}

/// Sprechblase des Fuchses am Himmel; die Spitze zeigt nach unten zum Fuchs.
struct FoxBubble<Content: View>: View {
    var pointsDown = true
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(Color.foxBubble, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay(alignment: pointsDown ? .bottom : .topLeading) {
                BubbleTip()
                    .fill(Color.foxBubble)
                    .frame(width: 30, height: 16)
                    .rotationEffect(.degrees(pointsDown ? 0 : 180))
                    .offset(x: pointsDown ? 0 : 34, y: pointsDown ? 15 : -15)
            }
    }
}

private struct BubbleTip: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.midX - 5, y: rect.minY + 3))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.midX + 5, y: rect.minY + 3))
        path.closeSubpath()
        return path
    }
}
