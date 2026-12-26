import SwiftUI

/// Beispielbild einer Station: So soll das Foto aussehen.
enum PhotoGuide: CaseIterable {
    case front, rear, corner, side, quarter, engine, interior, tires, trunk

    /// Flächen und Linien; nur die Seite zeigt die Form des Autos.
    func layers(_ form: CarForm) -> [StationLayer] {
        switch self {
        case .front: return StationDrawing.front
        case .rear: return StationDrawing.rear
        case .corner: return StationDrawing.corner
        case .side:
            switch form {
            case .compact: return StationDrawing.sideCompact
            case .wagon: return StationDrawing.sideWagon
            case .suv: return StationDrawing.sideSUV
            }
        case .quarter: return StationDrawing.quarter
        case .engine: return StationDrawing.engine
        case .interior: return StationDrawing.interior
        case .tires: return StationDrawing.tires
        case .trunk: return StationDrawing.trunk
        }
    }

    /// Vergrößerung, mit der die Zeichnung den runden Ausschnitt füllt. Von der Seite ist ein Auto flach: Hier reicht der
    /// Ausschnitt von Rad zu Rad, beide bleiben ganz.
    var zoom: CGFloat { self == .side ? 1.35 : 1 }

    /// Mitte des Ausschnitts im Feld 200 × 200.
    var focus: CGPoint { CGPoint(x: 100, y: self == .side ? 114 : 100) }
}

extension StationID {
    var guide: PhotoGuide {
        switch self {
        case .front: return .front
        case .fenderFR, .fenderFL: return .corner
        case .sideR, .sideL: return .side
        case .rearR, .rearL: return .quarter
        case .rear: return .rear
        case .engine: return .engine
        case .interior: return .interior
        case .tires: return .tires
        case .trunk: return .trunk
        }
    }

    /// Die Zeichnungen zeigen die rechte Seite; links ist alles gespiegelt.
    var isGuideMirrored: Bool { [StationID.fenderFL, .sideL, .rearL].contains(self) }

    /// Seite vom Fahrersitz aus; `nil` vorn, hinten, innen und bei den Reifen.
    var sideKey: String? {
        switch self {
        case .fenderFR, .sideR, .rearR: return "walk.side.right"
        case .fenderFL, .sideL, .rearL: return "walk.side.left"
        default: return nil
        }
    }

    /// Auf Fotos dieser Station ist der Lack zu sehen, also auch seine Farbe.
    var showsPaint: Bool { ![StationID.engine, .interior, .tires, .trunk].contains(self) }
}

/// Das Beispielbild als großer runder Ausschnitt, in der Lackfarbe des geprüften Autos.
struct StationPicture: View {
    let station: StationID
    let paint: CarPaint?
    var form: CarForm = .compact
    let size: CGFloat
    /// Türspalten und Schweller farbig nachziehen: nur im Rundgang, wo das Bild sagt, worauf es ankommt.
    var showsMarks = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let isDark = scheme == .dark
        let colors = CarColors(paint: paint, isDark: isDark)
        let guide = station.guide
        let layers = guide.layers(form).filter { showsMarks || $0.role != .mark }
        let line = station.showsPaint ? colors.edge : colors.ink
        Canvas { context, area in
            let scale: CGFloat = area.width / StationDrawing.side * guide.zoom
            context.translateBy(x: area.width / 2, y: area.height / 2)
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: -guide.focus.x, y: -guide.focus.y)
            for layer in layers { Self.draw(layer, colors, line: line, isDark: isDark, in: context) }
        }
        .frame(width: size, height: size)
        .scaleEffect(x: station.isGuideMirrored ? -1 : 1, y: 1)
        .background(Lupe.soft)
        .clipShape(Circle())
        .padding(3)
        .background(Lupe.bg, in: Circle())
        .padding(3)
        .background(Lupe.btn, in: Circle())
        .accessibilityHidden(true)
    }

    private static func draw(_ layer: StationLayer, _ colors: CarColors, line: Color, isDark: Bool, in context: GraphicsContext) {
        let fill = layer.role == .ink ? line : color(layer.role, colors, isDark: isDark)
        guard layer.style != .line else {
            if layer.role == .mark {
                // Heller Saum, damit die Linie auf jedem Lack zu sehen ist, auch auf grünem.
                let seam = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                context.stroke(layer.path, with: .color(Lupe.bg), style: seam)
            }
            let style = StrokeStyle(lineWidth: lineWidth(layer.role), lineCap: .round, lineJoin: .round)
            context.stroke(layer.path, with: .color(fill), style: style)
            return
        }
        context.fill(layer.path, with: .color(fill))
        guard layer.style != .plain else { return }
        let style = StrokeStyle(lineWidth: layer.style == .strong ? 1.7 : 1, lineCap: .round, lineJoin: .round)
        // Im Dunkeln hebt ein ruhiger grauer Rand den Reifen vom Radhaus und vom Boden ab.
        let outline = isDark && layer.role == .tyre ? LupeHex(0x93A1A8).color : line
        context.stroke(layer.path, with: .color(outline), style: style)
    }

    private static func lineWidth(_ role: StationLayer.Role) -> CGFloat {
        switch role {
        case .steer: return 7
        case .spoke: return 6
        case .groove: return 1.3
        case .mark: return 1.6
        default: return 1.1
        }
    }

    private static func color(_ role: StationLayer.Role, _ colors: CarColors, isDark: Bool) -> Color {
        switch role {
        case .ink: return colors.ink
        case .body: return colors.body
        case .light: return colors.roof
        case .shade: return colors.shade
        case .glass: return colors.glass
        case .shine: return Color.white.opacity(0.5)
        case .lamp, .paper: return colors.lamp
        case .tail: return colors.taillight
        case .tyre: return colors.tyre
        case .mark: return Lupe.btn
        case .groove: return LupeHex(isDark ? 0xA3B0B7 : 0x9AA7AE).color
        case .rim: return LupeHex(isDark ? 0x9DAAB0 : 0xDDE4E7).color
        case .dark: return LupeHex(isDark ? 0x080D0F : 0x2B363D).color
        case .steer, .spoke: return LupeHex(isDark ? 0x5B6A72 : 0x11191E).color
        case .floor: return LupeHex(isDark ? 0x253136 : 0xDBE3E6).color
        case .shadow: return LupeHex(isDark ? 0x0A1012 : 0xB7C3C8).color
        }
    }
}
