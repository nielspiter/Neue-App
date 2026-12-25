import SwiftUI
import UIKit
import PhotoCore

// Bildwelt „Schichtglas“: jedes Rezept steht als Glas im Regal, die Schichten sind seine echten Zutaten.
// Rechnung der Schichten: Logic/JarLayers.swift. Gezeichnet wird in 100 × 130 Einheiten.

/// Schichten je Rezept merken: Listen zeichnen oft, die Zutaten ändern sich selten.
@MainActor
enum JarCache {
    private static var stored: [Int: [JarLayer]] = [:]

    private static var tones: [String: LayerTone] = [:]

    static func tone(_ name: String) -> LayerTone {
        if let known = tones[name] { return known }
        if tones.count > 800 { tones.removeAll() }
        let made = JarLayers.tone(for: name)
        tones[name] = made
        return made
    }

    static func layers(ingredients: [String], steps: [String]) -> [JarLayer] {
        var hasher = Hasher()
        hasher.combine(ingredients)
        hasher.combine(steps)
        let key = hasher.finalize()
        if let known = stored[key] { return known }
        if stored.count > 400 { stored.removeAll() }
        let made = JarLayers.make(ingredients: ingredients.map(IngredientParser.parse), steps: steps)
        stored[key] = made
        return made
    }
}

extension SavedRecipe {
    @MainActor
    var jarLayers: [JarLayer] { JarCache.layers(ingredients: ingredients, steps: steps) }

    var jarSeed: UInt64 { DishArt.stableHash(id.uuidString) }
}

/// Ein Glas. `level` = Zahl der gefüllten Schichten (auch Zwischenwerte, dann wächst die oberste).
struct JarView: View, Animatable {
    enum Look { case full, open, outline }

    var layers: [JarLayer]
    var seed: UInt64
    var width: CGFloat
    var look: Look
    var level: Double
    @Environment(\.colorScheme) private var scheme

    init(layers: [JarLayer], seed: UInt64 = 7, width: CGFloat, look: Look = .full, level: Int? = nil) {
        self.layers = layers
        self.seed = seed
        self.width = width
        self.look = look
        self.level = Double(level ?? layers.count)
    }

    /// Noch kein Rezept: gestricheltes Glas.
    static func empty(width: CGFloat) -> JarView { JarView(layers: [], width: width, look: .outline) }

    var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    var body: some View {
        let dark = scheme == .dark
        let layers = self.layers
        let seed = self.seed
        let look = self.look
        let level = self.level
        Canvas { context, size in
            JarPainter.draw(layers, seed: seed, look: look, level: level, dark: dark, in: &context, size: size)
        }
        .frame(width: width, height: width * JarPainter.ratio)
        .accessibilityHidden(true)
    }
}

/// Bild eines Rezepts im Regal: das Glas oder, wenn vorhanden, das eigene Foto mit feiner Kante.
struct RecipeJar: View {
    let recipe: SavedRecipe
    var width: CGFloat

    var body: some View {
        if let data = recipe.imageData, let image = UIImage(data: data) {
            PhotoStand(image: image, width: width, height: width * 1.2)
        } else {
            JarView(layers: recipe.jarLayers, seed: recipe.jarSeed, width: width)
        }
    }
}

/// Echtes Foto, steht wie ein Bild auf dem Brett.
struct PhotoStand: View {
    let image: UIImage
    var width: CGFloat
    var height: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: min(16, width * 0.14), style: .continuous)
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: width, height: height)
            .clipShape(shape)
            .overlay(shape.strokeBorder(Color.primary.opacity(0.14), lineWidth: 1))
            .accessibilityHidden(true)
    }
}

/// Ein Rezept groß auf dem Brett: das beschriftete Glas oder das eigene Foto (Start, Kochmodus-Ende, Prüfen).
struct RecipeStage: View {
    let recipe: SavedRecipe
    var bleed: CGFloat = 20

    var body: some View {
        VStack(spacing: 0) {
            if let data = recipe.imageData, let image = UIImage(data: data) {
                PhotoStage(image: image)
            } else {
                JarDiagram(layers: recipe.jarLayers, seed: recipe.jarSeed)
            }
            ShelfBoard(bleed: bleed)
        }
    }
}

/// Eigenes Foto über die ganze Breite.
struct PhotoStage: View {
    let image: UIImage
    var height: CGFloat = 230

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipShape(shape)
            .overlay(shape.strokeBorder(Color.primary.opacity(0.14), lineWidth: 1))
            .accessibilityHidden(true)
    }
}

/// Regalbrett: geht von Rand zu Rand (`bleed` = Seitenrand der Umgebung).
struct ShelfBoard: View {
    var bleed: CGFloat = 0

    var body: some View {
        Rectangle()
            .fill(Palette.board)
            .frame(height: 5)
            .padding(.horizontal, -bleed)
            .accessibilityHidden(true)
    }
}

/// Farbprobe einer Zutat: dieselbe Farbe und Oberfläche wie ihre Schicht im Glas.
struct LayerChip: View {
    let name: String
    var faded: Bool
    @Environment(\.colorScheme) private var scheme

    init(_ name: String, faded: Bool = false) {
        self.name = name
        self.faded = faded
    }

    var body: some View {
        let dark = scheme == .dark
        let tone = JarCache.tone(name)
        let shape = RoundedRectangle(cornerRadius: 7, style: .continuous)
        Canvas { context, size in
            JarPainter.chip(tone, dark: dark, in: &context, size: size)
        }
        .frame(width: 30, height: 22)
        .clipShape(shape)
        .overlay(shape.strokeBorder(Color.primary.opacity(0.12), lineWidth: 1))
        .opacity(faded ? 0.45 : 1)
        .accessibilityHidden(true)
    }
}

/// Großes Glas mit Beschriftung: feine Linien führen von den Namen zu den Schichten.
struct JarDiagram: View {
    let layers: [JarLayer]
    let seed: UInt64
    var width: CGFloat = 178
    @ScaledMetric(relativeTo: .subheadline) private var labelHeight: CGFloat = 21
    @Environment(\.dynamicTypeSize) private var typeSize

    private var height: CGFloat { width * JarPainter.ratio }

    private struct Label: Identifiable {
        let id: Int
        let name: String
        /// Mitte der Schicht und Mitte des Namens.
        let target: CGFloat
        var y: CGFloat
    }

    private var labels: [Label] {
        let scale = width / 100
        let space = height - 22 * scale
        let count = min(7, max(1, Int(space / labelHeight)))
        let chosen = Set(layers.sorted { $0.share > $1.share }.prefix(count).map(\.id))
        var bottom = JarPainter.floor
        var out: [Label] = []
        for layer in layers {
            let thickness = CGFloat(layer.share) * JarPainter.depth
            if chosen.contains(layer.id) {
                let middle = (bottom - thickness / 2) * scale
                out.append(Label(id: layer.id, name: layer.name, target: middle, y: middle))
            }
            bottom -= thickness
        }
        // Von unten nach oben Platz schaffen, danach oben begrenzen.
        var limit = height - labelHeight / 2
        for index in out.indices {
            out[index].y = min(out[index].y, limit)
            limit = out[index].y - labelHeight
        }
        var top = labelHeight / 2
        for index in out.indices.reversed() {
            out[index].y = max(out[index].y, top)
            top = out[index].y + labelHeight
        }
        return out
    }

    var body: some View {
        if typeSize.isAccessibilitySize {
            JarView(layers: layers, seed: seed, width: width)
                .frame(maxWidth: .infinity, alignment: .trailing)
        } else {
            GeometryReader { geo in
                let left = geo.size.width - width
                let textWidth = max(60, left - 26)
                let marks = labels
                ZStack(alignment: .topLeading) {
                    ForEach(marks) { mark in
                        Text(mark.name)
                            .font(Typo.note())
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .frame(width: textWidth, alignment: .trailing)
                            .position(x: textWidth / 2, y: mark.y)
                    }
                    Path { path in
                        for mark in marks {
                            path.move(to: CGPoint(x: textWidth + 6, y: mark.y))
                            path.addLine(to: CGPoint(x: textWidth + 20, y: mark.y))
                            path.addLine(to: CGPoint(x: left + width * 0.12, y: mark.target))
                        }
                    }
                    .stroke(Palette.sub, lineWidth: 1)
                    JarView(layers: layers, seed: seed, width: width)
                        .offset(x: left)
                }
            }
            .frame(height: height)
            .accessibilityHidden(true)
        }
    }
}

// MARK: - Die Woche als Regal

/// Sieben Plätze auf einem Brett: ein Glas je geplantem Tag, freie Tage gestrichelt.
struct WeekShelf: View {
    struct Jar: Identifiable {
        let id: UUID
        /// `nil` = freier Eintrag („Reste“): leeres, offenes Glas.
        var recipe: SavedRecipe?
    }

    struct Day: Identifiable {
        let id: Date
        var isToday = false
        var jars: [Jar] = []
        var spoken = ""
    }

    let days: [Day]
    var action: ((Date) -> Void)?

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(days) { day in
                    stand(day)
                        .frame(maxWidth: .infinity, minHeight: 53, alignment: .bottom)
                }
            }
            .padding(.bottom, -6)
            ShelfBoard(bleed: 8)
            HStack(alignment: .top, spacing: 0) {
                ForEach(days) { day in name(day).frame(maxWidth: .infinity) }
            }
        }
        .overlay {
            if let action {
                HStack(spacing: 0) {
                    ForEach(days) { day in
                        Button { action(day.id) } label: {
                            Color.clear.contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(day.spoken)
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    @ViewBuilder
    private func stand(_ day: Day) -> some View {
        if day.jars.isEmpty {
            JarView.empty(width: 40)
        } else {
            let several = day.jars.count > 1
            HStack(alignment: .bottom, spacing: -10) {
                ForEach(Array(day.jars.prefix(2))) { jar in
                    if let recipe = jar.recipe {
                        RecipeJar(recipe: recipe, width: several ? 29 : 40)
                    } else {
                        JarView(layers: [], width: several ? 29 : 40, look: .open)
                    }
                }
            }
        }
    }

    private func name(_ day: Day) -> some View {
        VStack(spacing: 3) {
            Text(Self.short(day.id))
                .font(Typo.small().weight(day.isToday ? .bold : .regular))
                .foregroundStyle(day.isToday ? Palette.ink : Palette.sub)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Capsule()
                .fill(day.isToday ? Palette.accent : Color.clear)
                .frame(width: 18, height: 3)
        }
        .accessibilityHidden(true)
    }

    static func short(_ day: Date) -> String {
        day.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale)).replacingOccurrences(of: ".", with: "")
    }
}

/// Leerer Platz im Regal mit einer Aussage und höchstens einem Knopf (leere Seiten).
struct EmptyShelf<Actions: View>: View {
    let title: String
    let text: String
    var bleed: CGFloat = 20
    @ViewBuilder let actions: () -> Actions
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom, spacing: 18) {
                JarView.empty(width: typeSize.isAccessibilitySize ? 64 : 108)
                JarView.empty(width: typeSize.isAccessibilitySize ? 64 : 108)
                if !typeSize.isAccessibilitySize { JarView.empty(width: 72) }
            }
            .frame(maxWidth: .infinity)
            ShelfBoard(bleed: bleed)
            Text(title)
                .titleStyle()
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 22)
            Text(text)
                .font(Typo.body())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            actions()
                .padding(.top, 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Beispiele

/// Beispielrezepte für Begrüßung und Bezahlseite (dieselben Texte wie die Beispieldaten).
enum SampleJars {
    @MainActor
    static func layers(_ key: String) -> [JarLayer] {
        func list(_ name: String) -> [String] {
            T(name).components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
        return JarCache.layers(ingredients: list("demo.\(key).ing"), steps: list("demo.\(key).steps"))
    }
}

/// Begrüßung: ein beschriftetes Glas zeigt, was die App aus einem Rezept macht.
struct WelcomeShelf: View {
    var body: some View {
        VStack(spacing: 0) {
            JarDiagram(layers: SampleJars.layers("risotto"), seed: 7, width: 190)
            ShelfBoard(bleed: 24)
            Text(T("demo.risotto.title"))
                .font(Typo.section())
                .foregroundStyle(Palette.ink)
                .padding(.top, 12)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Zeichnen

enum JarPainter {
    static let ratio: CGFloat = 1.3
    /// Unterkante und Höhe der Füllung in Zeichen-Einheiten.
    static let floor: CGFloat = 124
    static let depth: CGFloat = 92

    private static func mixed(_ hex: UInt32, toward target: Double, _ amount: Double) -> Color {
        func part(_ shift: UInt32) -> Double {
            let value = Double((hex >> shift) & 0xFF)
            return (value + (target - value) * amount) / 255
        }
        return Color(.sRGB, red: part(16), green: part(8), blue: part(0), opacity: 1)
    }

    private static func base(_ hex: UInt32, dark: Bool) -> Color {
        mixed(hex, toward: 20, dark ? 0.1 : 0)
    }

    /// Umriss des Glases, um `inset` verkleinert.
    private static func glass(_ inset: CGFloat) -> Path {
        let left = 12 + inset, right = 88 - inset
        let top = 17 + inset * 0.6, bottom = 128 - inset
        let round = 15 - inset
        var p = Path()
        p.move(to: CGPoint(x: 27 + inset, y: top))
        p.addCurve(to: CGPoint(x: left, y: 37), control1: CGPoint(x: 27 + inset, y: 24), control2: CGPoint(x: left, y: 24))
        p.addLine(to: CGPoint(x: left, y: bottom - round))
        p.addQuadCurve(to: CGPoint(x: left + round, y: bottom), control: CGPoint(x: left, y: bottom))
        p.addLine(to: CGPoint(x: right - round, y: bottom))
        p.addQuadCurve(to: CGPoint(x: right, y: bottom - round), control: CGPoint(x: right, y: bottom))
        p.addLine(to: CGPoint(x: right, y: 37))
        p.addCurve(to: CGPoint(x: 73 - inset, y: top), control1: CGPoint(x: right, y: 24), control2: CGPoint(x: 73 - inset, y: 24))
        p.closeSubpath()
        return p
    }

    private static func band(top: CGFloat, bottom: CGFloat, left: CGFloat, right: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: bottom + 4))
        p.addLine(to: CGPoint(x: 0, y: top + left))
        p.addCurve(to: CGPoint(x: 100, y: top + right),
                   control1: CGPoint(x: 30, y: top + left - 2.2), control2: CGPoint(x: 62, y: top + right + 2.4))
        p.addLine(to: CGPoint(x: 100, y: bottom + 4))
        p.closeSubpath()
        return p
    }

    static func draw(_ layers: [JarLayer], seed: UInt64, look: JarView.Look, level: Double, dark: Bool,
                     in context: inout GraphicsContext, size: CGSize) {
        guard size.width > 0 else { return }
        let scale = size.width / 100
        var c = context
        c.scaleBy(x: scale, y: scale)
        let line = max(1.6, 1.1 / scale)
        let edge = Palette.glassEdge

        if look == .outline {
            c.stroke(glass(1), with: .color(edge), style: StrokeStyle(lineWidth: line, lineCap: .round, dash: [5, 6]))
            return
        }

        c.fill(glass(0), with: .color(Color.white.opacity(dark ? 0.06 : 0.85)))
        fill(layers, seed: seed, level: level, dark: dark, detailed: size.width >= 52, in: c)
        c.stroke(glass(0), with: .color(edge), lineWidth: line)

        if size.width >= 52 {
            var shine = Path()
            shine.move(to: CGPoint(x: 21, y: 44))
            shine.addLine(to: CGPoint(x: 21, y: 96))
            shine.move(to: CGPoint(x: 21, y: 104))
            shine.addLine(to: CGPoint(x: 21, y: 108))
            c.stroke(shine, with: .color(Color.white.opacity(dark ? 0.28 : 0.75)), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
        }

        if look == .full {
            let lid = Path(roundedRect: CGRect(x: 23, y: 4, width: 54, height: 13), cornerRadius: 3.5)
            c.fill(lid, with: .color(Palette.lid))
            c.fill(Path(CGRect(x: 23, y: 9.5, width: 54, height: 1.4)), with: .color(Color.white.opacity(0.16)))
        } else {
            let mouth = Path(roundedRect: CGRect(x: 26, y: 12, width: 48, height: 6), cornerRadius: 3)
            c.stroke(mouth, with: .color(edge), lineWidth: line)
        }
    }

    private struct Slab {
        let layer: JarLayer
        let top: CGFloat
        let bottom: CGFloat
        let path: Path
    }

    private static func fill(_ layers: [JarLayer], seed: UInt64, level: Double, dark: Bool, detailed: Bool, in context: GraphicsContext) {
        guard !layers.isEmpty, level > 0 else { return }
        var rng = SplitMix64(seed: seed)
        var bottom = floor
        var slabs: [Slab] = []
        for (index, layer) in layers.enumerated() {
            let left = CGFloat(rng.between(-2, 2))
            let right = CGFloat(rng.between(-2, 2))
            let part = min(1, max(0, level - Double(index)))
            guard part > 0 else { break }
            let top = bottom - CGFloat(layer.share) * depth * CGFloat(part)
            slabs.append(Slab(layer: layer, top: top, bottom: bottom, path: band(top: top, bottom: bottom, left: left, right: right)))
            bottom = top
        }
        var c = context
        c.clip(to: glass(4.5))
        // Von oben nach unten malen: Die untere Schicht deckt die Unterkante der oberen sauber ab.
        for slab in slabs.reversed() {
            c.fill(slab.path, with: .color(base(slab.layer.tone.hex, dark: dark)))
            guard detailed else { continue }
            var inner = c
            inner.clip(to: slab.path)
            let area = CGRect(x: 6, y: slab.top, width: 88, height: slab.bottom - slab.top + 1)
            texture(slab.layer.tone, area: area, seed: seed &+ UInt64(slab.layer.id + 1), in: inner)
        }
    }

    /// Stücke, Körner oder Blätter, etwas heller und dunkler als die Schicht.
    private static func texture(_ tone: LayerTone, area: CGRect, seed: UInt64, in context: GraphicsContext) {
        let perUnit: Double
        switch tone.texture {
        case .chunk: perUnit = 0.0114
        case .grain: perUnit = 0.036
        case .leaf: perUnit = 0.025
        case .smooth: return
        }
        let count = min(160, Int(Double(area.width * area.height) * perUnit))
        guard count > 0 else { return }
        let red = (tone.hex >> 16) & 0xFF
        let light = mixed(tone.hex, toward: 255, red < 130 ? 0.13 : 0.24)
        let shade = mixed(tone.hex, toward: 40, 0.11)
        var rng = SplitMix64(seed: seed)
        for _ in 0..<count {
            let x = Double(area.minX) + rng.unit() * Double(area.width)
            let y = Double(area.minY) + rng.unit() * Double(area.height)
            let color = rng.unit() > 0.45 ? shade : light
            let angle = rng.between(0, 360)
            let bit: Path
            switch tone.texture {
            case .chunk:
                let q = rng.between(3, 7)
                bit = Path(roundedRect: CGRect(x: -q, y: -q * 0.62, width: q * 2, height: q * 1.24), cornerRadius: q * 0.5)
            case .grain:
                bit = Path(ellipseIn: CGRect(x: -1.7, y: -0.8, width: 3.4, height: 1.6))
            default:
                bit = Path(ellipseIn: CGRect(x: -3.6, y: -1.3, width: 7.2, height: 2.6))
            }
            let place = CGAffineTransform(translationX: CGFloat(x), y: CGFloat(y)).rotated(by: CGFloat(angle * .pi / 180))
            context.fill(bit.applying(place), with: .color(color))
        }
    }

    static func chip(_ tone: LayerTone, dark: Bool, in context: inout GraphicsContext, size: CGSize) {
        let area = CGRect(origin: .zero, size: size)
        context.fill(Path(area), with: .color(base(tone.hex, dark: dark)))
        texture(tone, area: area, seed: UInt64(tone.hex), in: context)
    }
}
