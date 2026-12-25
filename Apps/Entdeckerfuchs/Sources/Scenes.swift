import SwiftUI

// Bildmotiv der App: Alles spielt auf einem Hügel. Der Fuchs steht auf seiner Wiese, jedes Album-Thema ist eine kleine
// Landschaft, auf die die Sticker geklebt werden, und jedes Bild geht unten mit einer Hügelkante in die Seite über.

extension Color {
    static let meadowSky = adaptive(light: 0xDDF0FF, dark: 0x14243A)
    static let meadowFar = adaptive(light: 0xC4E6C3, dark: 0x1D3B3A)
    static let meadowNear = adaptive(light: 0x9FD49A, dark: 0x24503F)
    /// Sprechblase auf dem Himmel.
    static let foxBubble = adaptive(light: 0xFFFFFF, dark: 0x25405F)
    static let moonlight = Color(uiColor: UIColor(rgb: 0xFFE9A8))
    /// Umriss eines freien Platzes auf einem Bild.
    static let slotOnScene = adaptive(light: 0xFFFFFF, dark: 0x8FA3B8)
}

/// Die Wiese: tagsüber Wolken, im Dunkeln Mond und Sterne.
struct Meadow: View {
    /// Höhe der vorderen Kuppe in der Mitte, gemessen von oben.
    let horizon: CGFloat
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let night = scheme == .dark
        Canvas { context, size in
            if night { Self.drawNight(context, size, horizon) } else { Self.drawClouds(context, size) }
            context.fill(Self.farHill(size, horizon), with: .color(.meadowFar))
            context.fill(Self.nearHill(size, horizon), with: .color(.meadowNear))
        }
        .background(Color.meadowSky)
        .accessibilityHidden(true)
    }

    private static func drawClouds(_ context: GraphicsContext, _ size: CGSize) {
        let places: [(x: CGFloat, y: CGFloat, scale: CGFloat)] = [(0.2, 84, 1), (0.68, 106, 0.75)]
        for place in places {
            let x = size.width * place.x
            let k = place.scale
            var cloud = Path()
            cloud.addRoundedRect(in: CGRect(x: x - 34 * k, y: place.y, width: 68 * k, height: 18 * k), cornerSize: CGSize(width: 9 * k, height: 9 * k))
            context.fill(cloud, with: .color(.white))
            context.fill(Path(ellipseIn: CGRect(x: x - 23 * k, y: place.y - 13 * k, width: 26 * k, height: 26 * k)), with: .color(.white))
            context.fill(Path(ellipseIn: CGRect(x: x, y: place.y - 8 * k, width: 20 * k, height: 20 * k)), with: .color(.white))
        }
    }

    private static func drawNight(_ context: GraphicsContext, _ size: CGSize, _ horizon: CGFloat) {
        let x = size.width * 0.2
        context.fill(Path(ellipseIn: CGRect(x: x - 24, y: 66, width: 48, height: 48)), with: .color(.moonlight))
        context.fill(Path(ellipseIn: CGRect(x: x - 10, y: 62, width: 42, height: 42)), with: .color(.meadowSky))
        let stars: [(x: CGFloat, y: CGFloat)] = [(0.1, 0.3), (0.36, 0.2), (0.52, 0.14), (0.66, 0.34), (0.16, 0.58), (0.92, 0.52), (0.8, 0.24)]
        for star in stars {
            let dot = CGRect(x: size.width * star.x, y: max(horizon * star.y, 60), width: 3.6, height: 3.6)
            context.fill(Path(ellipseIn: dot), with: .color(.moonlight))
        }
    }

    private static func farHill(_ size: CGSize, _ y: CGFloat) -> Path {
        let w = size.width
        var path = Path()
        path.move(to: CGPoint(x: 0, y: y + 4))
        path.addCurve(to: CGPoint(x: w * 0.62, y: y - 14), control1: CGPoint(x: w * 0.18, y: y - 48), control2: CGPoint(x: w * 0.42, y: y - 52))
        path.addCurve(to: CGPoint(x: w, y: y - 34), control1: CGPoint(x: w * 0.82, y: y + 24), control2: CGPoint(x: w * 0.9, y: y - 46))
        return closed(path, size)
    }

    private static func nearHill(_ size: CGSize, _ y: CGFloat) -> Path {
        let w = size.width
        var path = Path()
        path.move(to: CGPoint(x: 0, y: y + 34))
        path.addCurve(to: CGPoint(x: w, y: y + 26), control1: CGPoint(x: w * 0.3, y: y - 14), control2: CGPoint(x: w * 0.66, y: y - 8))
        return closed(path, size)
    }

    private static func closed(_ start: Path, _ size: CGSize) -> Path {
        var path = start
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.addLine(to: CGPoint(x: 0, y: size.height))
        path.closeSubpath()
        return path
    }
}

/// Untere Kante eines Bildes: Die Seite beginnt mit einer Kuppe.
struct HillEdge: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.75))
        path.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.6),
                      control1: CGPoint(x: rect.minX + rect.width * 0.28, y: rect.minY - rect.height * 0.15),
                      control2: CGPoint(x: rect.minX + rect.width * 0.7, y: rect.minY - rect.height * 0.1))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY + 1))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY + 1))
        path.closeSubpath()
        return path
    }
}

/// Farben der neun Album-Landschaften.
extension FindCategory {
    var sky: Color {
        switch self {
        case .animals: return .adaptive(light: 0xDDF0FF, dark: 0x17304A)
        case .plants: return .adaptive(light: 0xFFF3C9, dark: 0x3A3420)
        case .vehicles: return .adaptive(light: 0xE6EEF8, dark: 0x1D2B40)
        case .nature: return .adaptive(light: 0xDCEBFA, dark: 0x182C48)
        case .home: return .adaptive(light: 0xFFE9DC, dark: 0x3B2A26)
        case .food: return .adaptive(light: 0xFFF1CC, dark: 0x3D331C)
        case .tech: return .adaptive(light: 0xE4E6FA, dark: 0x262A4A)
        case .buildings: return .adaptive(light: 0xFCE6D6, dark: 0x38272B)
        case .toys: return .adaptive(light: 0xEEE3FC, dark: 0x30264A)
        }
    }

    var ground: Color {
        switch self {
        case .animals: return .adaptive(light: 0xA9DBA2, dark: 0x2A5A47)
        case .plants: return .adaptive(light: 0xB9DD93, dark: 0x45602F)
        case .vehicles: return .adaptive(light: 0xBDC8DB, dark: 0x3A4B66)
        case .nature: return .adaptive(light: 0xAFD8C9, dark: 0x275449)
        case .home: return .adaptive(light: 0xEDBFA2, dark: 0x6B4838)
        case .food: return .adaptive(light: 0xF7BBA8, dark: 0x74443A)
        case .tech: return .adaptive(light: 0xBFC4EC, dark: 0x3B4176)
        case .buildings: return .adaptive(light: 0xDDB9A6, dark: 0x65474A)
        case .toys: return .adaptive(light: 0xCDB4F0, dark: 0x53407E)
        }
    }

    /// Farbe von Berg, Fenster, Häusern und Wimpeln.
    var backdrop: Color {
        switch self {
        case .animals: return .adaptive(light: 0xC9E9C4, dark: 0x214A40)
        case .plants: return .adaptive(light: 0xD9EBB0, dark: 0x3B4A2A)
        case .vehicles: return .adaptive(light: 0xFFFFFF, dark: 0x6E7F99)
        case .nature: return .adaptive(light: 0xB9CBE6, dark: 0x2F4668)
        case .home: return .adaptive(light: 0xF7D3BE, dark: 0x573B31)
        case .food: return .adaptive(light: 0xFFFFFF, dark: 0x8A5D50)
        case .tech: return .adaptive(light: 0xCDD1F3, dark: 0x363C6C)
        case .buildings: return .adaptive(light: 0xF2CDB6, dark: 0x53383A)
        case .toys: return .adaptive(light: 0xD9C4F6, dark: 0x4B3A72)
        }
    }
}

/// Landschaft eines Themas: Himmel oder Wand, ein ruhiges Motiv und der Hügel, auf dem die Sticker stehen.
struct ThemeScene: View {
    let theme: FindCategory
    /// Höhe des Bodens in Punkten.
    var groundHeight: CGFloat = 54
    /// Weitere Reihen desselben Themas zeigen nur Himmel und Boden.
    var showsMotif = true
    /// Beim Wechsel zwischen hell und dunkel neu zeichnen.
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let _ = scheme
        Canvas { context, size in
            let line = size.height - groundHeight
            if showsMotif { drawMotif(context, size, line) }
            if theme == .food { context.fill(Self.hill(size, line), with: .color(theme.backdrop)) }
            context.fill(Self.hill(size, theme == .food ? line + 8 : line), with: .color(theme.ground))
            if theme == .vehicles { drawRoad(context, size, line) }
        }
        .background(theme.sky)
        .accessibilityHidden(true)
    }

    private static func hill(_ size: CGSize, _ y: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: y + 4))
        path.addCurve(to: CGPoint(x: size.width, y: y),
                      control1: CGPoint(x: size.width * 0.3, y: y - 16), control2: CGPoint(x: size.width * 0.66, y: y - 14))
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.addLine(to: CGPoint(x: 0, y: size.height))
        path.closeSubpath()
        return path
    }

    private func drawMotif(_ context: GraphicsContext, _ size: CGSize, _ line: CGFloat) {
        switch theme {
        case .animals: drawFarHill(context, size, line)
        case .plants: drawGarden(context, size, line)
        case .nature: drawMountains(context, size, line)
        case .home: drawWindow(context, size)
        case .tech: drawPegboard(context, size, line)
        case .buildings: drawHouses(context, size, line)
        case .toys: drawBunting(context, size)
        case .vehicles, .food: break
        }
    }

    private func drawFarHill(_ context: GraphicsContext, _ size: CGSize, _ line: CGFloat) {
        let w = size.width
        var path = Path()
        path.move(to: CGPoint(x: 0, y: line - 6))
        path.addCurve(to: CGPoint(x: w * 0.6, y: line - 22), control1: CGPoint(x: w * 0.25, y: line - 60), control2: CGPoint(x: w * 0.42, y: line - 44))
        path.addCurve(to: CGPoint(x: w, y: line - 38), control1: CGPoint(x: w * 0.78, y: line), control2: CGPoint(x: w * 0.9, y: line - 50))
        path.addLine(to: CGPoint(x: w, y: size.height))
        path.addLine(to: CGPoint(x: 0, y: size.height))
        path.closeSubpath()
        context.fill(path, with: .color(theme.backdrop))
    }

    private func drawGarden(_ context: GraphicsContext, _ size: CGSize, _ line: CGFloat) {
        let sun = CGRect(x: size.width - 78, y: 24, width: 44, height: 44)
        context.fill(Path(ellipseIn: sun), with: .color(Color.adaptive(light: 0xFFD75E, dark: 0x8A7430)))
        drawFarHill(context, size, line)
    }

    private func drawMountains(_ context: GraphicsContext, _ size: CGSize, _ line: CGFloat) {
        let snow = Color.adaptive(light: 0xFFFFFF, dark: 0x6F83A3)
        let peaks: [(x: CGFloat, width: CGFloat, height: CGFloat)] = [(0.28, 150, 0.6), (0.72, 190, 0.76)]
        for peak in peaks {
            let x = size.width * peak.x
            let half = peak.width / 2
            let height = line * peak.height
            let top = line - height
            // Punkt auf der Bergflanke, `depth` Punkte unter dem Gipfel.
            func flank(_ depth: CGFloat, _ side: CGFloat) -> CGPoint {
                CGPoint(x: x + side * half * depth / height, y: top + depth)
            }
            var mountain = Path()
            mountain.move(to: CGPoint(x: x - half, y: line + 10))
            mountain.addLine(to: flank(10, -1))
            mountain.addQuadCurve(to: flank(10, 1), control: CGPoint(x: x, y: top))
            mountain.addLine(to: CGPoint(x: x + half, y: line + 10))
            mountain.closeSubpath()
            context.fill(mountain, with: .color(theme.backdrop))
            var cap = Path()
            let depth = height * 0.27
            cap.move(to: flank(depth, -1))
            cap.addLine(to: flank(10, -1))
            cap.addQuadCurve(to: flank(10, 1), control: CGPoint(x: x, y: top))
            cap.addLine(to: flank(depth, 1))
            cap.addQuadCurve(to: CGPoint(x: x, y: top + depth), control: CGPoint(x: x + 8, y: top + depth + 12))
            cap.addQuadCurve(to: flank(depth, -1), control: CGPoint(x: x - 8, y: top + depth + 12))
            cap.closeSubpath()
            context.fill(cap, with: .color(snow))
        }
    }

    private func drawWindow(_ context: GraphicsContext, _ size: CGSize) {
        let origin = CGPoint(x: size.width - 96, y: 18)
        let frame = CGRect(x: origin.x, y: origin.y, width: 72, height: 72)
        context.fill(Path(roundedRect: frame, cornerRadius: 12), with: .color(theme.backdrop))
        for column in 0..<2 {
            for row in 0..<2 {
                let pane = CGRect(x: origin.x + 7 + CGFloat(column) * 31, y: origin.y + 7 + CGFloat(row) * 31, width: 27, height: 27)
                context.fill(Path(roundedRect: pane, cornerRadius: 5), with: .color(theme.sky))
            }
        }
    }

    private func drawPegboard(_ context: GraphicsContext, _ size: CGSize, _ line: CGFloat) {
        var dots = Path()
        for x in stride(from: CGFloat(20), to: size.width - 8, by: 29) {
            for y in stride(from: CGFloat(58), to: line - 8, by: 24) {
                dots.addEllipse(in: CGRect(x: x - 2.5, y: y - 2.5, width: 5, height: 5))
            }
        }
        context.fill(dots, with: .color(theme.backdrop))
    }

    private func drawHouses(_ context: GraphicsContext, _ size: CGSize, _ line: CGFloat) {
        let houses: [(x: CGFloat, width: CGFloat, height: CGFloat)] = [
            (0.02, 0.14, 0.41), (0.17, 0.1, 0.63), (0.29, 0.155, 0.3), (0.5, 0.12, 0.71), (0.63, 0.165, 0.46), (0.82, 0.13, 0.6)
        ]
        for house in houses {
            let height = line * house.height
            let box = CGRect(x: size.width * house.x, y: line - height, width: size.width * house.width, height: height + 20)
            context.fill(Path(roundedRect: box, cornerRadius: 6), with: .color(theme.backdrop))
        }
    }

    private func drawBunting(_ context: GraphicsContext, _ size: CGSize) {
        let start = CGPoint(x: 0, y: 38)
        let end = CGPoint(x: size.width, y: 38)
        let sag = CGPoint(x: size.width / 2, y: 76)
        var string = Path()
        string.move(to: start)
        string.addQuadCurve(to: end, control: sag)
        context.stroke(string, with: .color(theme.backdrop), lineWidth: 3)
        for index in 1...8 {
            let t = CGFloat(index) / 9
            let x = size.width * t
            let y = (1 - t) * (1 - t) * start.y + 2 * t * (1 - t) * sag.y + t * t * end.y
            var flag = Path()
            flag.move(to: CGPoint(x: x - 10, y: y))
            flag.addLine(to: CGPoint(x: x + 10, y: y))
            flag.addLine(to: CGPoint(x: x, y: y + 20))
            flag.closeSubpath()
            context.fill(flag, with: .color(theme.backdrop))
        }
    }

    private func drawRoad(_ context: GraphicsContext, _ size: CGSize, _ line: CGFloat) {
        var middle = Path()
        middle.move(to: CGPoint(x: 0, y: line + 16))
        middle.addCurve(to: CGPoint(x: size.width, y: line + 12),
                        control1: CGPoint(x: size.width * 0.3, y: line - 4), control2: CGPoint(x: size.width * 0.66, y: line - 2))
        context.stroke(middle, with: .color(theme.backdrop), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [18, 14]))
    }
}

/// Bild oben auf einer Seite: die Landschaft des Themas, ein Sticker darauf, unten die Hügelkante.
struct StickerStage<Content: View>: View {
    let theme: FindCategory
    let height: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        ThemeScene(theme: theme, groundHeight: 84)
            .frame(height: height)
            .overlay(alignment: .bottom) { HillEdge().fill(Color.foxPaper).frame(height: 36) }
            .overlay { content.padding(.bottom, 34) }
    }
}

/// Ganze Seite auf der Wiese: der Fuchs steht auf dem Hügel, darunter Überschrift, Text und Knöpfe.
struct MessagePage<Top: View, Extra: View, Buttons: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var message: String?
    var sleeping = false
    /// Anteil der Höhe, auf dem der Fuchs steht.
    var stand: CGFloat = 0.44
    @ViewBuilder var top: Top
    @ViewBuilder var extra: Extra
    @ViewBuilder var buttons: Buttons

    var body: some View {
        GeometryReader { proxy in
            let foot = proxy.size.height * (typeSize.isAccessibilitySize ? 0.26 : stand)
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 16) {
                        FoxView(size: min(205, foot * 0.62), sleeping: sleeping)
                            .frame(height: foot, alignment: .bottom)
                        Text(title)
                            .font(.fox(.title, .heavy))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        if let message {
                            Text(message)
                                .font(.fox(.title3, .medium))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        extra
                    }
                    .foregroundStyle(Color.foxInk)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 16)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                VStack(spacing: 4) { buttons }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .topBar(.meadowSky)
            .overlay(alignment: .top) { top }
            .background { Meadow(horizon: foot + proxy.safeAreaInsets.top - 24).ignoresSafeArea() }
        }
    }
}
