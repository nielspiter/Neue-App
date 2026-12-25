import SwiftUI

/// Das Zeichen der App: eine geschlossene Fläche, die zu Krümeln zerbricht. Fest = enthält, Krümel = Spuren, weiß = nichts davon gefunden.
/// Die Bruchstücke sind Voronoi-Zellen: Oben sitzen sie fugenlos, nach unten schrumpfen, drehen und fallen sie.
enum Crumbs {
    /// Fester Zufall je Startwert: Dieselbe Seite sieht immer gleich aus.
    struct Dice {
        var state: UInt32
        mutating func roll() -> CGFloat {
            state = state &+ 0x6D2B79F5
            var t: UInt32 = (state ^ (state >> 15)) &* (state | 1)
            let mixed: UInt32 = (t ^ (t >> 7)) &* (t | 61)
            t = (t &+ mixed) ^ t
            return CGFloat(Double(t ^ (t >> 14)) / 4_294_967_296)
        }
    }

    struct Recipe: Hashable {
        /// Höhe der Zone, in der die Fläche zerfällt.
        var fall: CGFloat
        var seed: UInt32
        /// Abstand der Bruchstücke.
        var cell: CGFloat = 13
        /// Größer = weniger Krümel weit unten.
        var keep: CGFloat = 1.05
        /// So weit fallen die letzten Krümel zusätzlich.
        var drop: CGFloat = 26
        /// Über 0: nur lose Krümel ohne Fläche darüber.
        var loose: CGFloat = 0
        /// Stücke enden am seitlichen Rand (für Flächen, die nicht bis zum Bildschirmrand gehen).
        var clampsSides = false

        /// Lange Zone im Ergebnis und auf der Begrüßung.
        static func long(_ fall: CGFloat, seed: UInt32) -> Recipe { Recipe(fall: fall, seed: seed) }
        /// Kurze Kante auf den ruhigen Seiten.
        static func short(seed: UInt32) -> Recipe { Recipe(fall: 42, seed: seed, cell: 9, keep: 0.8, drop: 8) }
    }

    /// Umriss aller Bruchstücke; y = 0 ist die Unterkante der Fläche. `clear`: Rechtecke, in denen Text steht.
    static func path(width: CGFloat, recipe: Recipe, clear: [CGRect] = []) -> Path {
        var path = Path()
        guard width > 1, recipe.fall > 1 else { return path }
        var dice = Dice(state: recipe.seed)
        let c = recipe.cell
        let columns = Int((width / c).rounded(.up)) + 3
        let rows = Int((recipe.fall / c).rounded(.up)) + 2
        var seeds: [[CGPoint]] = []
        for j in 0..<rows {
            var row: [CGPoint] = []
            for i in 0..<columns {
                let x = (CGFloat(i) - 1 + dice.roll() * 0.95) * c
                let y = (CGFloat(j) - 0.5 + dice.roll() * 0.95) * c
                row.append(CGPoint(x: x, y: y))
            }
            seeds.append(row)
        }
        // Lose Krümel ohne die oberste Reihe: Ihr fehlen die Nachbarn darüber, sie reichte in die Zeile davor.
        for j in (recipe.loose > 0 ? 1 : 0)..<rows {
            for i in 0..<columns {
                let center = seeds[j][i]
                let depth = Self.depth(at: center, recipe: recipe)
                let spread = 0.22 * min(1, max(0, depth) * 3)
                let u = min(1, max(0, depth + (dice.roll() - 0.5) * spread))
                let luck = dice.roll()
                let gap = dice.roll()
                if depth > 0.2, luck > CGFloat(pow(Double(1 - u), Double(recipe.keep))) * 1.25 { continue }
                let angle = (dice.roll() - 0.5) * max(0, u - 0.12) * 2.9
                let sideways = (dice.roll() - 0.5) * u * 14
                let target = CGPoint(x: center.x + sideways, y: center.y + u * u * recipe.drop)
                let scale = Self.scale(u: u, gap: gap)
                var shard = cell(row: j, column: i, seeds: seeds, size: c)
                    .map { place($0, from: center, to: target, scale: scale, angle: angle) }
                if recipe.clampsSides {
                    shard = shard.map { CGPoint(x: min(width, max(0, $0.x)), y: $0.y) }
                }
                // Nichts ragt nach oben in die Fläche: Dort stehen Knöpfe und Sätze.
                shard = shard.map { CGPoint(x: $0.x, y: max(-1, $0.y)) }
                guard shard.count > 2, isFree(shard, clear: clear) else { continue }
                path.addLines(shard)
                path.closeSubpath()
            }
        }
        return path
    }

    /// Wie weit der Zerfall an dieser Stelle ist (0 = Fläche, 1 = letzter Krümel). Eine leichte Welle nimmt der Kante die gerade Linie.
    private static func depth(at point: CGPoint, recipe: Recipe) -> CGFloat {
        guard recipe.loose == 0 else { return recipe.loose + (1 - recipe.loose) * point.y / recipe.fall }
        let phase = CGFloat(recipe.seed)
        let wave = 7 + 4 * sin(point.x / 23 + phase) + 3 * sin(point.x / 9 + 2 * phase)
        return (point.y - wave * min(1, recipe.fall / 100)) / recipe.fall
    }

    private static func scale(u: CGFloat, gap: CGFloat) -> CGFloat {
        guard u > 0 else { return 1.12 }
        let shrink = 1 - u * 0.95
        let joint = 1 - min(1, u * 4.5) * (0.28 - gap * 0.28)
        let seam = 1.12 - min(1, u * 4) * 0.12
        return max(0.13, shrink * joint * seam)
    }

    /// Voronoi-Zelle: ein Quadrat, an jedem Nachbarn auf halbem Weg abgeschnitten.
    private static func cell(row: Int, column: Int, seeds: [[CGPoint]], size: CGFloat) -> [CGPoint] {
        let p = seeds[row][column]
        let r = 2 * size
        var polygon = [CGPoint(x: p.x - r, y: p.y - r), CGPoint(x: p.x + r, y: p.y - r),
                       CGPoint(x: p.x + r, y: p.y + r), CGPoint(x: p.x - r, y: p.y + r)]
        for b in -2...2 {
            for a in -2...2 {
                if a == 0 && b == 0 { continue }
                guard seeds.indices.contains(row + b), seeds[row + b].indices.contains(column + a) else { continue }
                polygon = cut(polygon, between: p, and: seeds[row + b][column + a])
            }
        }
        return polygon
    }

    private static func cut(_ polygon: [CGPoint], between p: CGPoint, and n: CGPoint) -> [CGPoint] {
        guard !polygon.isEmpty else { return [] }
        let middle = CGPoint(x: (p.x + n.x) / 2, y: (p.y + n.y) / 2)
        let direction = CGPoint(x: n.x - p.x, y: n.y - p.y)
        func side(_ k: CGPoint) -> CGFloat {
            (k.x - middle.x) * direction.x + (k.y - middle.y) * direction.y
        }
        var out: [CGPoint] = []
        for k in polygon.indices {
            let from = polygon[k]
            let to = polygon[(k + 1) % polygon.count]
            let sFrom = side(from)
            let sTo = side(to)
            if sFrom <= 0 { out.append(from) }
            if (sFrom < 0 && sTo > 0) || (sFrom > 0 && sTo < 0) {
                let t = sFrom / (sFrom - sTo)
                out.append(CGPoint(x: from.x + (to.x - from.x) * t, y: from.y + (to.y - from.y) * t))
            }
        }
        return out
    }

    private static func place(_ v: CGPoint, from center: CGPoint, to target: CGPoint, scale: CGFloat, angle: CGFloat) -> CGPoint {
        let x = (v.x - center.x) * scale
        let y = (v.y - center.y) * scale
        return CGPoint(x: target.x + x * cos(angle) - y * sin(angle), y: target.y + x * sin(angle) + y * cos(angle))
    }

    /// Bruchstück liegt in keinem gesperrten Rechteck und ist nicht zu schmal.
    private static func isFree(_ shard: [CGPoint], clear: [CGRect]) -> Bool {
        let xs = shard.map(\.x)
        let ys = shard.map(\.y)
        guard let left = xs.min(), let right = xs.max(), let top = ys.min(), let bottom = ys.max(), right - left >= 1 else { return false }
        return !clear.contains { right > $0.minX && left < $0.maxX && bottom > $0.minY && top < $0.maxY }
    }
}

/// Einmal gerechnete Umrisse, damit Rollen und Blättern nichts neu rechnen.
@MainActor
private enum CrumbStore {
    struct Key: Hashable {
        let width: Int
        let recipe: Crumbs.Recipe
        let clear: [Int]
    }

    private static var paths: [Key: Path] = [:]

    static func path(width: CGFloat, recipe: Crumbs.Recipe, clear: [CGRect]) -> Path {
        let numbers = clear.flatMap { [Int($0.minX), Int($0.minY), Int($0.width), Int($0.height)] }
        let key = Key(width: Int(width), recipe: recipe, clear: numbers)
        if let known = paths[key] { return known }
        let made = Crumbs.path(width: width, recipe: recipe, clear: clear)
        if paths.count > 40 { paths.removeAll() }
        paths[key] = made
        return made
    }
}

/// Bruchkante zum Anlegen unter eine Beeren-Fläche. Reine Zeichnung, VoiceOver überspringt sie.
struct CrumbleEdge: View {
    let recipe: Crumbs.Recipe
    var clear: [CGRect] = []
    /// Grau nur, wo Spuren bloß ein Hinweis sind (`SeveritySign`).
    var color: Color = Palette.berry

    var body: some View {
        GeometryReader { geo in
            CrumbStore.path(width: geo.size.width, recipe: recipe, clear: clear).fill(color)
        }
        .frame(height: recipe.fall + recipe.drop)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct ClearKey: PreferenceKey {
    static var defaultValue: [Anchor<CGRect>] = []
    static func reduce(value: inout [Anchor<CGRect>], nextValue: () -> [Anchor<CGRect>]) { value.append(contentsOf: nextValue()) }
}

extension View {
    /// Text, über dem keine Krümel liegen dürfen (innerhalb von `crumbsBehind`).
    func keepsCrumbsAway() -> some View {
        anchorPreference(key: ClearKey.self, value: .bounds) { [$0] }
    }

    /// Krümel hinter dem Inhalt, vom oberen Rand abwärts. `shown` = false: noch nicht zerbrochen (für die Bewegung im Ergebnis).
    func crumbsBehind(_ recipe: Crumbs.Recipe, shown: Bool = true) -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .backgroundPreferenceValue(ClearKey.self, alignment: .top) { anchors in
                GeometryReader { geo in
                    CrumbleEdge(recipe: recipe, clear: anchors.map { geo[$0].insetBy(dx: -6, dy: -3) })
                        .mask(alignment: .top) {
                            Rectangle()
                                .frame(height: recipe.fall + recipe.drop + 40)
                                .offset(y: -20)
                                .scaleEffect(x: 1, y: shown ? 1 : 0.001, anchor: .top)
                        }
                }
            }
    }

    /// Beeren-Fläche hinter dem Inhalt; reicht beim Ziehen nach unten weiter bis unter die Leiste.
    func berryPlane() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(.white)
            .background { Palette.berry.padding(.top, -1200).padding(.bottom, -0.5).accessibilityHidden(true) }
    }

    /// Leiste oben passend zur Seite: auf der Fläche Beere mit heller Uhr, sonst wie die Seite.
    func pageBar(onBerry: Bool) -> some View { modifier(PageBar(onBerry: onBerry)) }
}

private struct PageBar: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    let onBerry: Bool

    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            // Fester Ton: Die Leiste ist auf der Fläche immer dunkel gestellt (helle Uhr) und nähme sonst auch hell die dunkle Beere.
            .toolbarBackground(onBerry ? Palette.berry(dark: scheme == .dark) : Palette.page, for: .navigationBar)
            .toolbarBackground(onBerry ? Visibility.visible : Visibility.automatic, for: .navigationBar)
            .toolbarColorScheme(onBerry ? ColorScheme.dark : nil, for: .navigationBar)
    }
}

extension ToolbarContent {
    /// Schrift in der Leiste ohne Knopfkapsel des Systems.
    @ToolbarContentBuilder
    func withoutCapsule() -> some ToolbarContent {
        if #available(iOS 26.0, *) { sharedBackgroundVisibility(.hidden) } else { self }
    }
}
