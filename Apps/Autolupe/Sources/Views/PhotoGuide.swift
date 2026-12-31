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
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let isDark = scheme == .dark
        let colors = CarColors(paint: paint, isDark: isDark)
        let layers = station.guide.layers(form)
        let line = station.showsPaint ? colors.edge : colors.ink
        Canvas { context, area in
            context.scaleBy(x: area.width / StationDrawing.side, y: area.height / StationDrawing.side)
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

    fileprivate static func draw(_ layer: StationLayer, _ colors: CarColors, line: Color, isDark: Bool, in context: GraphicsContext) {
        let fill = layer.role == .ink ? line : color(layer.role, colors, isDark: isDark)
        guard layer.style != .line else {
            let style = StrokeStyle(lineWidth: lineWidth(layer.role), lineCap: .round, lineJoin: .round)
            context.stroke(layer.path, with: .color(fill), style: style)
            return
        }
        context.fill(layer.path, with: .color(fill))
        guard layer.style != .plain else { return }
        let style = StrokeStyle(lineWidth: layer.style == .strong ? 1.7 : 1, lineCap: .round, lineJoin: .round)
        // Im Dunkeln bekäme der Reifen sonst einen hellen Ring.
        let outline = isDark && layer.role == .tyre ? color(.dark, colors, isDark: true) : line
        context.stroke(layer.path, with: .color(outline), style: style)
    }

    private static func lineWidth(_ role: StationLayer.Role) -> CGFloat {
        switch role {
        case .steer: return 7
        case .spoke: return 6
        case .groove: return 1.3
        default: return 1.1
        }
    }

    fileprivate static func color(_ role: StationLayer.Role, _ colors: CarColors, isDark: Bool) -> Color {
        switch role {
        case .ink: return colors.ink
        case .body: return colors.body
        case .light: return colors.roof
        case .shade: return colors.shade
        case .glass: return colors.glass
        case .shine: return Color.white.opacity(0.5)
        case .lamp, .paper: return colors.lamp
        case .tail: return colors.taillight
        case .tyre: return isDark ? LupeHex(0x3A464D).color : colors.tyre
        case .groove: return LupeHex(isDark ? 0x74828A : 0x9AA7AE).color
        case .rim: return LupeHex(isDark ? 0x9DAAB0 : 0xDDE4E7).color
        case .dark: return LupeHex(isDark ? 0x080D0F : 0x2B363D).color
        case .steer, .spoke: return LupeHex(isDark ? 0x5B6A72 : 0x11191E).color
        case .floor: return LupeHex(isDark ? 0x253136 : 0xDBE3E6).color
        case .shadow: return LupeHex(isDark ? 0x0A1012 : 0xB7C3C8).color
        }
    }
}

/// Dasselbe Beispielbild als eckige Kachel: Es füllt die Fläche und steht unten auf, damit oben eine Ecke für das Zeichen frei bleibt.
struct StationSketch: View {
    let station: StationID
    let paint: CarPaint?
    var form: CarForm = .compact
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let isDark = scheme == .dark
        let colors = CarColors(paint: paint, isDark: isDark)
        let layers = station.guide.layers(form)
        let line = station.showsPaint ? colors.edge : colors.ink
        let crop = Self.crop(station.guide)
        Canvas { context, area in
            let scale = Self.scale(station.guide, area)
            context.translateBy(x: Self.left(station.guide, area), y: area.height - crop.maxY * scale)
            context.scaleBy(x: scale, y: scale)
            // In breiten Kacheln läuft der Boden bis zum Rand weiter.
            if let floor = layers.first(where: { $0.role == .floor }) {
                let wide = CGRect(x: -300, y: floor.path.boundingRect.minY, width: 800, height: 300)
                context.fill(Path(wide), with: .color(StationPicture.color(.floor, colors, isDark: isDark)))
            }
            for layer in layers { StationPicture.draw(layer, colors, line: line, isDark: isDark, in: context) }
        }
        .scaleEffect(x: station.isGuideMirrored ? -1 : 1, y: 1)
        .accessibilityHidden(true)
    }

    /// Außen richtet sich die Größe nach der Höhe, damit das Dach ganz zu sehen ist; innen füllt die Zeichnung die Kachel.
    static func scale(_ guide: PhotoGuide, _ area: CGSize) -> CGFloat {
        let crop = Self.crop(guide)
        let byHeight: CGFloat = area.height / crop.height
        switch guide {
        case .front, .rear, .corner, .side, .quarter: return byHeight
        case .engine, .interior, .tires, .trunk: return max(byHeight, area.width / crop.width)
        }
    }

    /// Waagerechte Lage: meist mittig. Kotflügel und Heckecke sind auf einer Seite abgeschnitten und liegen dort am Rand an.
    static func left(_ guide: PhotoGuide, _ area: CGSize) -> CGFloat {
        let scale = Self.scale(guide, area)
        let slack: CGFloat = area.width - StationDrawing.side * scale
        if slack > 0, guide == .corner { return 0 }
        if slack > 0, guide == .quarter { return slack }
        return area.width / 2 - Self.crop(guide).midX * scale
    }

    /// Ausschnitt der Zeichnung im Quadrat von 200 Punkten.
    static func crop(_ guide: PhotoGuide) -> CGRect {
        switch guide {
        case .front, .rear: return CGRect(x: 0, y: 24, width: 200, height: 136)
        case .corner: return CGRect(x: 0, y: 24, width: 200, height: 148)
        case .quarter: return CGRect(x: 0, y: 24, width: 200, height: 142)
        case .side: return CGRect(x: 4, y: 45, width: 192, height: 112)
        case .engine: return CGRect(x: 0, y: 20, width: 200, height: 150)
        case .interior: return CGRect(x: 0, y: 30, width: 200, height: 150)
        case .tires: return CGRect(x: 20, y: 35, width: 170, height: 150)
        case .trunk: return CGRect(x: 0, y: 10, width: 200, height: 165)
        }
    }
}
