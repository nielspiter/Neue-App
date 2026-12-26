import SwiftUI
import PhotoCore

/// Die gemessene Wand beim Schreiben, über die ganze Breite und maßstäblich: unter der Wand ihre Länge, in der Wand ihre Höhe, in jedem
/// Abzug seine zwei Maße. So braucht die Position keine zweite Zeile mit dem Aufmaß.
struct WallPlan: View {
    let measurement: SiteMeasurement
    /// Breite der Zeile; bis zum ersten Messen die eines üblichen iPhones.
    @State private var width: CGFloat = 353
    @Environment(\.dynamicTypeSize) private var typeSize

    private var labelSize: CGFloat { typeSize.isAccessibilitySize ? 17 : 14 }

    var body: some View {
        let plan = Plan(measurement, width: width)
        Canvas { context, _ in draw(context, plan) }
            .frame(maxWidth: .infinity)
            .frame(height: plan.floor + Plan.foot)
            .background {
                GeometryReader { proxy in
                    Color.clear.onChange(of: proxy.size.width, initial: true) { _, new in if new > 0 { width = new } }
                }
            }
            .accessibilityElement()
            .accessibilityLabel(measurement.text)
    }

    /// Steht jedes Maß in der Zeichnung? Gerechnet für das schmalste iPhone; sonst bleibt das Aufmaß als Zeile stehen.
    static func tellsAll(_ measurement: SiteMeasurement) -> Bool {
        let plan = Plan(measurement, width: 280)
        guard !plan.walls.isEmpty else { return false }
        for index in plan.walls.indices {
            if plan.lengthLabel(index, labelSize: 14) == nil { return false }
            if plan.heightSpot(index, labelSize: 14) == .missing { return false }
        }
        return plan.holes.indices.allSatisfy { plan.holeFits($0, labelSize: 14) }
    }

    // MARK: Lage

    /// Wo Wände und Abzüge stehen und wo ihre Maße Platz haben.
    struct Plan {
        enum HeightSpot { case inside, beside, below, missing }

        /// So hoch wird die höchste Wand höchstens.
        static let tallest: CGFloat = 170
        /// Platz unter der Wand für die Skala und die Länge.
        static let foot: CGFloat = 42

        let width: CGFloat
        let sizes: [CGSize]
        let openings: [CGSize]
        let scale: CGFloat
        let walls: [CGRect]
        let holes: [CGRect]
        var floor: CGFloat { walls.map(\.maxY).max() ?? 0 }

        init(_ measurement: SiteMeasurement, width: CGFloat) {
            self.width = width
            let sizes = measurement.sizes(measurement.walls)
            let openings = measurement.sizes(measurement.deductions)
            let total = sizes.reduce(CGFloat(0)) { $0 + $1.width }
            let highest = sizes.map(\.height).max() ?? 0
            let free = width - CGFloat(max(0, sizes.count - 1)) * WallSketch.gap
            guard total > 0, highest > 0, free > 0 else {
                self.sizes = []
                self.openings = []
                scale = 0
                walls = []
                holes = []
                return
            }
            let scale = min(free / total, Self.tallest / highest)
            var rects: [CGRect] = []
            var x: CGFloat = 0
            for size in sizes {
                let wall = CGSize(width: size.width * scale, height: size.height * scale)
                rects.append(CGRect(x: x, y: highest * scale - wall.height, width: wall.width, height: wall.height))
                x += wall.width + WallSketch.gap
            }
            self.sizes = sizes
            self.openings = openings
            self.scale = scale
            walls = rects
            holes = WallSketch.place(openings, in: rects, scale: scale, mode: measurement.mode)
        }

        static func metres(_ value: CGFloat) -> String { SiteMeasurement.metres(Int((value * 1000).rounded())) }

        /// Die Länge unter der Wand; `nil`, wenn sie dort nicht hinpasst. Eine einzelne schmale Wand hat rechts daneben Platz.
        func lengthLabel(_ index: Int, labelSize: CGFloat) -> String? {
            var text = Self.metres(sizes[index].width)
            if heightSpot(index, labelSize: labelSize) == .below { text += "\u{00A0}×\u{00A0}" + Self.metres(sizes[index].height) }
            text += "\u{00A0}m"
            let room = walls.count == 1 ? width : walls[index].width
            return ScalePen.width(text, size: labelSize, weight: .semibold) <= room ? text : nil
        }

        func heightLabel(_ index: Int) -> String { Self.metres(sizes[index].height) + "\u{00A0}m" }

        /// Die Höhe steht links in der Wand; bei einer einzelnen schmalen Wand rechts daneben, bei einer flachen unter ihr.
        func heightSpot(_ index: Int, labelSize: CGFloat) -> HeightSpot {
            let wall = walls[index]
            let text = ScalePen.width(heightLabel(index), size: labelSize, weight: .semibold)
            let edge = holes.filter { $0.intersects(wall) }.map(\.minX).min() ?? wall.maxX
            if wall.height >= labelSize * 1.5, wall.minX + 10 + text + 6 <= edge { return .inside }
            guard walls.count == 1 else { return .missing }
            if wall.height >= labelSize * 1.5, wall.maxX + 10 + text <= width { return .beside }
            return .below
        }

        func holeLines(_ index: Int) -> [String] {
            [Self.metres(openings[index].width) + "\u{00A0}×", Self.metres(openings[index].height) + "\u{00A0}m"]
        }

        func holeFits(_ index: Int, labelSize: CGFloat) -> Bool {
            let widest = holeLines(index).map { ScalePen.width($0, size: labelSize) }.max() ?? 0
            return widest + 6 <= holes[index].width && labelSize * 2.8 <= holes[index].height
        }
    }

    // MARK: Zeichnen

    private func draw(_ context: GraphicsContext, _ plan: Plan) {
        for wall in plan.walls { context.fill(Path(wall), with: .color(Palette.lime)) }
        for index in plan.holes.indices { drawHole(context, plan, index) }
        for index in plan.walls.indices {
            drawScale(context, plan, index)
            drawLabels(context, plan, index)
        }
    }

    private func drawHole(_ context: GraphicsContext, _ plan: Plan, _ index: Int) {
        let hole = plan.holes[index]
        context.fill(Path(hole), with: .color(Palette.canvas))
        let edge = StrokeStyle(lineWidth: 1.2, dash: [4, 3])
        context.stroke(Path(hole.insetBy(dx: 0.6, dy: 0.6)), with: .color(Palette.bandTick), style: edge)
        guard plan.holeFits(index, labelSize: labelSize) else { return }
        for (line, text) in plan.holeLines(index).enumerated() {
            let y = hole.midY + (line == 0 ? -0.62 : 0.62) * labelSize
            context.draw(label(text, .regular, Palette.muted), at: CGPoint(x: hole.midX, y: y), anchor: .center)
        }
    }

    /// Ein Strich je 10 cm, länger bei jedem halben und ganzen Meter.
    private func drawScale(_ context: GraphicsContext, _ plan: Plan, _ index: Int) {
        let tenth = plan.scale / 10
        let every = WallSketch.tickStep(tenth)
        let wall = plan.walls[index]
        var count = 0
        while CGFloat(count) * tenth <= wall.width + 0.01 {
            let x = min(max(wall.minX + CGFloat(count) * tenth, 0.5), plan.width - 0.5)
            ScalePen.tick(context, x: x, y: plan.floor + 4, length: WallSketch.tickLength(count), color: Palette.muted)
            count += every
        }
    }

    private func drawLabels(_ context: GraphicsContext, _ plan: Plan, _ index: Int) {
        let wall = plan.walls[index]
        let y = plan.floor + 31
        if let length = plan.lengthLabel(index, labelSize: labelSize) {
            let isWide = ScalePen.width(length, size: labelSize, weight: .semibold) <= wall.width
            let point = CGPoint(x: isWide ? wall.midX : wall.minX, y: y)
            context.draw(label(length, .semibold, Palette.ink), at: point, anchor: isWide ? .center : .leading)
        }
        let height = plan.heightLabel(index)
        switch plan.heightSpot(index, labelSize: labelSize) {
        case .inside:
            context.draw(label(height, .semibold, Palette.onLime), at: CGPoint(x: wall.minX + 10, y: wall.midY), anchor: .leading)
        case .beside:
            context.draw(label(height, .semibold, Palette.ink), at: CGPoint(x: wall.maxX + 10, y: wall.midY), anchor: .leading)
        case .below, .missing: break
        }
    }

    private func label(_ text: String, _ weight: Font.Weight, _ color: Color) -> Text {
        Text(verbatim: text).font(.appFixed(labelSize, weight)).foregroundColor(color)
    }
}
