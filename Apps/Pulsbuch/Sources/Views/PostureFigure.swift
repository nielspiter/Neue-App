import SwiftUI

/// Die richtige Messhaltung: eine Frau mit freundlichem Gesicht sitzt am Tisch, der Rücken ist angelehnt, beide Füße stehen flach, der Arm liegt
/// auf dem Tisch, die Manschette sitzt am Oberarm auf Herzhöhe. Das Messgerät zeigt den Strich der App. In Worten steht die Haltung unter
/// „So messen Sie richtig“, darum bleibt das Bild für VoiceOver still.
struct PostureFigure: View {
    /// Maße, in denen gezeichnet ist.
    static let size = CGSize(width: 340, height: 262)
    let width: CGFloat

    var body: some View {
        let scale = width / Self.size.width
        Canvas { context, _ in
            var field = context
            field.scaleBy(x: scale, y: scale)
            for piece in FigurePiece.person {
                if let style = piece.style {
                    field.stroke(piece.path, with: .color(piece.color), style: style)
                } else {
                    field.fill(piece.path, with: .color(piece.color))
                }
            }
        }
        .frame(width: width, height: Self.size.height * scale)
        .accessibilityHidden(true)
    }
}

/// Ein Teil der Zeichnung: gefüllte Fläche oder, mit `style`, eine Linie.
private struct FigurePiece {
    let path: Path
    let color: Color
    var style: StrokeStyle?

    /// Von hinten nach vorn: Boden, Möbel, hinteres Bein, Rumpf, Kopf, Tisch, Arm mit Manschette, Messgerät.
    static let person: [FigurePiece] = [
        line(Praxis.Figure.floor, 2.5, "M 30 252 L 316 252"),
        line(Praxis.Figure.chairDark, 7, "M 92 196 L 88 247"),
        line(Praxis.Figure.chairDark, 7, "M 146 197 L 150 247"),
        line(Praxis.Figure.chair, 8, "M 80 96 C 78 126 79 160 84 194"),
        line(Praxis.Figure.chair, 9, "M 84 196 L 156 196"),
        line(Praxis.Figure.wood, 7, "M 174 150 L 174 248"),
        line(Praxis.Figure.wood, 7, "M 306 150 L 306 248"),
        line(Praxis.Figure.trousersDark, 23, "M 136 180 L 202 180 C 213 180 218 186 219 195 L 225 232"),
        fill(Praxis.Figure.shoeDark, "M 213 236 L 237 236 C 247 238 256 241 257 251 L 213 251 Z"),
        fill(Praxis.Figure.hairDark, "M 101 44 C 97 60 98 72 104 79 C 111 83 121 82 126 77 L 126 44 Z"),
        line(Praxis.Figure.trousers, 26, "M 112 178.5 L 183 178.5 C 194 178.5 199 184 200 194 L 203.5 230"),
        fill(Praxis.Figure.sock, "M 192 229 L 215.5 229 L 215.5 240 L 192 240 Z"),
        fill(Praxis.Figure.shoe, "M 191 236 L 217 236 C 227 238 237 241 238 251 L 191 251 Z"),
        fill(Praxis.Figure.skinDark, "M 111 60 L 132 60 L 132 84 C 132 96 110 96 109 84 Z"),
        fill(Praxis.Figure.shirt, "M 107 84 C 97 87 90 94 88 107 C 85 130 85 158 87 181 C 88 188 92 191.5 98 191.5 L 139 191.5 C 145 191.5 148 188 147.5 182 C 146 160 148 134 146.5 112 C 145.5 97 141 88 132 84 C 126 90 113 90 107 84 Z"),
        fill(Praxis.Figure.skin, "M 106 44 C 106 28 115 20 128 20 C 141 20 149 30 149 44 C 149 61 141 72 129 72 C 116 72 106 61 106 44 Z"),
        fill(Praxis.Figure.hair, "M 101 51 C 94 26 107 10 128 10 C 144 10 154 20 153 34 C 152 37 149 38 146 37 C 139 35 134 31 131 26 C 128 35 121 40 113 42 C 112 47 111.5 51 110 54 C 110 64 110 72 107 79 C 100 73 99 62 101 51 Z"),
        fill(Praxis.Figure.skin, "M 108.5 50 C 104.5 47 101.5 50 102.5 55 C 103.5 60 107 62 110 60 Z"),
        oval(Praxis.Figure.cheek, x: 121, y: 57, width: 8, height: 5.2),
        oval(Praxis.Figure.cheek, x: 142.5, y: 56.5, width: 6, height: 4.8),
        oval(Praxis.Figure.features, x: 125.8, y: 48, width: 3.4, height: 4.4),
        oval(Praxis.Figure.features, x: 140.8, y: 48, width: 3.4, height: 4.4),
        line(Praxis.Figure.hairDark, 1.5, "M 122.5 41.8 C 124.3 40.4 127 40.2 129 41"),
        line(Praxis.Figure.hairDark, 1.5, "M 138.5 40.8 C 140.3 40 142.5 40.2 144 41.3"),
        line(Praxis.Figure.skinDark, 1.5, "M 134.5 49 C 135.8 51.5 136.5 53 134.8 54"),
        line(Praxis.Figure.features, 1.7, "M 129 60.5 C 131.5 63.3 136 63.3 138.5 60.2"),
        line(Praxis.Figure.wood, 8, "M 160 146 L 318 146"),
        line(Praxis.Figure.skin, 17, "M 116 105 L 158 132 L 206 134.5"),
        fill(Praxis.Figure.skin, "M 200 126 C 210 125.3 217 127 223 130 C 230 132 236 134 236 138 C 236 141.5 231 142.5 224 142.5 L 200 143 Z"),
        line(Praxis.Figure.skinDark, 1.3, "M 223 136.5 L 232 137.3"),
        line(Praxis.Figure.sleeve, 27, "M 112 101 L 113.7 102.1"),
        line(Praxis.Figure.sleeve, 27, "M 112 101 L 130.5 113", cap: .butt),
        line(Praxis.Figure.cuff, 27, "M 130 112.7 L 149.5 125.5", cap: .butt),
        line(Praxis.Figure.cuffEdge, 27, "M 144 121.9 L 146 123.2", cap: .butt),
        line(Praxis.data, 2.5, "M 147 113 C 166 98 188 128 214 119 C 226 114 236 118 250 122"),
        box(Praxis.shellEdge, CGRect(x: 248, y: 98, width: 56, height: 44), corner: 11),
        box(Praxis.shellTop, CGRect(x: 249.5, y: 99.5, width: 53, height: 41), corner: 9.5),
        box(Praxis.screenTop, CGRect(x: 256, y: 105.5, width: 40, height: 26), corner: 5.5),
        box(Praxis.data, CGRect(x: 273, y: 109, width: 6, height: 19), corner: 3)
    ]

    private static func fill(_ color: Color, _ outline: String) -> FigurePiece {
        FigurePiece(path: parse(outline), color: color)
    }

    private static func line(_ color: Color, _ width: CGFloat, _ course: String, cap: CGLineCap = .round) -> FigurePiece {
        FigurePiece(path: parse(course), color: color, style: StrokeStyle(lineWidth: width, lineCap: cap, lineJoin: .round))
    }

    private static func oval(_ color: Color, x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> FigurePiece {
        FigurePiece(path: Path(ellipseIn: CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height)), color: color)
    }

    private static func box(_ color: Color, _ rect: CGRect, corner: CGFloat) -> FigurePiece {
        FigurePiece(path: Path(roundedRect: rect, cornerRadius: corner), color: color)
    }

    /// Umriss in der Kurzschreibweise von SVG, nur mit festen Punkten: M = Anfang, L = Gerade, C = Kurve, Z = Schluss.
    private static func parse(_ text: String) -> Path {
        var path = Path()
        var command = ""
        var numbers: [CGFloat] = []
        func point(_ index: Int) -> CGPoint { CGPoint(x: numbers[index], y: numbers[index + 1]) }
        for word in text.split(separator: " ") {
            if let value = Double(word) {
                numbers.append(CGFloat(value))
            } else {
                command = String(word)
                numbers = []
                if command == "Z" { path.closeSubpath() }
            }
            if command == "M", numbers.count == 2 {
                path.move(to: point(0))
                numbers = []
            } else if command == "L", numbers.count == 2 {
                path.addLine(to: point(0))
                numbers = []
            } else if command == "C", numbers.count == 6 {
                path.addCurve(to: point(4), control1: point(0), control2: point(2))
                numbers = []
            }
        }
        return path
    }
}
