import SwiftUI
import PhotoCore

// Dasselbe Tal zu drei Zeiten, nur hinter der Weckersonne: Einstieg, Nachtbildschirm und Wecken. Startseite, Tagebuch und Verlauf
// bleiben ohne Bild. Die drei Fotos sind deckungsgleich, deshalb blenden sie ineinander, ohne dass sich ein Hügel bewegt.

/// Ein Foto des Tals.
enum SkyPhoto: String {
    case night = "LichtNacht", dawn = "LichtAbend", morning = "LichtMorgen"

    /// Farbe der untersten Bildzeile: Darunter geht das Bild ohne Kante weiter.
    var foot: Color {
        switch self {
        case .night: return Color(hex: 0x00030E)
        case .dawn: return Color(hex: 0x2C3748)
        case .morning: return Color(hex: 0x494548)
        }
    }
}

/// Alles unterhalb des Hügelkamms, gemessen an den Fotos (1024 × 1536 Bildpunkte). Davon verdeckt, geht die Sonne wirklich hinter den Hügeln auf.
struct RidgeShape: Shape {
    static let photo = CGSize(width: 1024, height: 1536)
    /// Höhe des Kamms hinter der Sonne und die Stelle, an der das Morgenlicht am hellsten ist.
    static let horizon: CGFloat = 1312
    static let middle: CGFloat = 535
    static let points: [CGPoint] = [
        CGPoint(x: 0, y: 1327), CGPoint(x: 128, y: 1328), CGPoint(x: 205, y: 1322), CGPoint(x: 266, y: 1320), CGPoint(x: 358, y: 1323),
        CGPoint(x: 410, y: 1320), CGPoint(x: 461, y: 1314), CGPoint(x: 492, y: 1310.5), CGPoint(x: 558, y: 1313), CGPoint(x: 614, y: 1311.5),
        CGPoint(x: 660, y: 1311.5), CGPoint(x: 717, y: 1315.5), CGPoint(x: 748, y: 1321), CGPoint(x: 783, y: 1317.5), CGPoint(x: 845, y: 1314),
        CGPoint(x: 927, y: 1309.5), CGPoint(x: 973, y: 1309.5), CGPoint(x: 1024, y: 1314.5)
    ]

    /// So weit reicht der Kamm an seiner tiefsten Stelle unter den Horizont.
    static var dip: CGFloat { (points.map(\.y).max() ?? horizon) - horizon }

    /// `rect` ist so breit wie das Foto und beginnt an seinem oberen Rand.
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / Self.photo.width
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        let ridge = Self.points.map { CGPoint(x: rect.minX + $0.x * scale, y: rect.minY + $0.y * scale) }
        path.addLine(to: ridge[0])
        // Rund statt eckig: von Mitte zu Mitte, die Messpunkte ziehen die Kurve.
        for (point, next) in zip(ridge.dropFirst(), ridge.dropFirst(2)) {
            path.addQuadCurve(to: CGPoint(x: (point.x + next.x) / 2, y: (point.y + next.y) / 2), control: point)
        }
        path.addLine(to: ridge[ridge.count - 1])
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Weckersonne und Tonringe vor dem Himmel und hinter den Hügeln. Die Fläche reicht von ganz oben bis `room` unter den Horizont.
struct LightScene: View {
    struct Layer: Identifiable {
        let photo: SkyPhoto
        var opacity = 1.0
        var id: String { photo.rawValue }
    }

    /// Von unten nach oben; bei Deckkraft 0 steht die Sonne auf einer geraden Linie (`line`) wie auf der Startseite.
    let layers: [Layer]
    var visible: Double
    let radius: CGFloat
    var rings = 0
    var ringScale: CGFloat?
    var glow = 0.0
    var top: Color?
    var line: Color = .clear
    /// Höhe des Bildes mit Sonne und Ringen über dem Horizont.
    let height: CGFloat
    /// Platz unter dem Horizont.
    var room: CGFloat = LightScene.below

    static let below: CGFloat = 400

    /// Punkt je Bildpunkt: Der Himmel reicht immer bis ganz oben, das Bild immer über beide Seitenränder.
    static func scale(width: CGFloat, above: CGFloat) -> CGFloat {
        max(0.5, above / (RidgeShape.horizon - 8), (width / 2 + 2) / (RidgeShape.photo.width - RidgeShape.middle))
    }

    /// Sichtbarer Anteil, wenn die Sonne `drop` tiefer abgeschnitten wird, ihre Mitte aber bleibt, wo sie ist.
    static func lifted(_ visible: Double, drop: CGFloat, radius: CGFloat) -> Double {
        guard drop > 0, radius > 0 else { return visible }
        return min(0.99, visible + Double(drop / (2 * radius)))
    }

    var body: some View {
        GeometryReader { proxy in
            let above = proxy.size.height - room
            let scale = Self.scale(width: proxy.size.width, above: above)
            // Ohne Foto gibt es keinen Kamm, der den unteren Rand der Sonne verdeckt: Dann sitzt sie genau auf der Linie.
            let drop = (RidgeShape.dip + 1) * scale * CGFloat(layers.map(\.opacity).max() ?? 0)
            ZStack(alignment: .topLeading) {
                photos(scale: scale, size: proxy.size, above: above)
                SunScene(visible: Self.lifted(visible, drop: drop, radius: radius), radius: radius, rings: rings, ringScale: ringScale,
                         glow: glow, top: top, line: line, height: height + drop)
                    .frame(width: proxy.size.width)
                    .offset(y: above - height)
                photos(scale: scale, size: proxy.size, above: above, onlyHills: true)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func photos(scale: CGFloat, size: CGSize, above: CGFloat, onlyHills: Bool = false) -> some View {
        let full = CGSize(width: RidgeShape.photo.width * scale, height: RidgeShape.horizon * scale + room)
        return ZStack(alignment: .top) {
            ForEach(layers) { layer in
                Rectangle().fill(layer.photo.foot)
                    .overlay(alignment: .top) {
                        Image(layer.photo.rawValue).resizable()
                            .frame(width: full.width, height: RidgeShape.photo.height * scale)
                            .overlay(alignment: .bottom) {
                                LinearGradient(colors: [layer.photo.foot.opacity(0), layer.photo.foot], startPoint: .top, endPoint: .bottom)
                                    .frame(height: 60)
                            }
                    }
                    // Erst zusammen malen, dann durchscheinen lassen: Sonst deckt das Foto stärker als die Farbe darunter und es bleibt eine Kante.
                    .compositingGroup()
                    .opacity(layer.opacity)
            }
        }
        .frame(width: full.width, height: full.height)
        .clipShape(HillClip(onlyHills: onlyHills))
        .offset(x: size.width / 2 - RidgeShape.middle * scale, y: above - RidgeShape.horizon * scale)
    }

    /// Das ganze Foto oder nur, was vor der Sonne liegt.
    private struct HillClip: Shape {
        let onlyHills: Bool
        func path(in rect: CGRect) -> Path { onlyHills ? RidgeShape().path(in: rect) : Path(rect) }
    }
}

extension View {
    /// Legt das Licht hinter eine Fläche, deren unterer Rand der Horizont ist. Es reicht oben unter die Statusleiste, unten hinter die Knöpfe.
    func lightBehind<Light: View>(_ proxy: GeometryProxy, horizon: CGFloat? = nil, @ViewBuilder _ light: () -> Light) -> some View {
        let top = proxy.safeAreaInsets.top
        let content = light()
            .frame(width: proxy.size.width, height: top + (horizon ?? proxy.size.height) + LightScene.below)
            .offset(y: -top)
        return background(alignment: .top) { content }
    }
}
