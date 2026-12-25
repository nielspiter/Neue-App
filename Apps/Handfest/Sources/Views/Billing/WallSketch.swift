import SwiftUI
import PhotoCore

/// Die Skizze zum Aufmaß, maßstäblich: Wände in Limette, Abzüge ausgespart, links und unten die Skala (ein Strich = 10 cm).
/// Das Ergebnis steht in der Wand; passt es nicht hinein, darüber.
struct WallSketch: View {
    /// Breite und Höhe in Metern.
    let walls: [CGSize]
    var openings: [CGSize] = []
    var mode: SiteMeasurement.Mode = .wall
    /// Fertige Menge in Tausendsteln; `nil`, solange Maße fehlen.
    var quantityMilli: Int?
    var background: Color = Palette.soft
    @Environment(\.dynamicTypeSize) private var typeSize

    init(walls: [CGSize], openings: [CGSize] = [], mode: SiteMeasurement.Mode = .wall, quantityMilli: Int? = nil, background: Color = Palette.soft) {
        self.walls = walls
        self.openings = openings
        self.mode = mode
        self.quantityMilli = quantityMilli
        self.background = background
    }

    init(_ measurement: SiteMeasurement) {
        self.init(walls: measurement.sizes(measurement.walls), openings: measurement.sizes(measurement.deductions),
                  mode: measurement.mode, quantityMilli: measurement.quantityMilli)
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var labelSize: CGFloat { isLarge ? 17 : 13 }
    private static let gap: CGFloat = 6

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
            if mode == .length { drawLength(context, size: size) } else { drawArea(context, size: size) }
        }
        .accessibilityElement()
        .accessibilityLabel(spoken)
        .accessibilityHidden(quantityMilli == nil)
    }

    private var unit: String { DocumentPDF.unitText(mode.unit) }
    private var result: String? { quantityMilli.map { Self.quantity($0) } }
    private var spoken: String { T("measure.title") + ": " + (result ?? "") + " " + unit }

    /// „10,11“, immer mit zwei Stellen.
    static func quantity(_ milli: Int) -> String { SiteMeasurement.metres(milli) }

    // MARK: Fläche

    private func drawArea(_ context: GraphicsContext, size: CGSize) {
        let isExample = walls.isEmpty
        let shown = isExample ? [CGSize(width: 4.8, height: 2.5)] : walls
        let left: CGFloat = isLarge ? 74 : 58
        let top: CGFloat = isLarge ? 34 : 29
        let below: CGFloat = 50
        let gaps = CGFloat(shown.count - 1) * Self.gap
        let total = shown.reduce(CGFloat(0)) { $0 + $1.width }
        let tallest = shown.map(\.height).max() ?? 1
        guard total > 0, tallest > 0, size.width > left + 60 + gaps, size.height > top + below + 10 else { return }
        let free = size.width - left - 25
        let scale = min((free - gaps) / total, (size.height - top - below) / tallest)
        let width = total * scale + gaps
        let startX = left + (free - width) / 2
        let floor = size.height - below

        var rects: [CGRect] = []
        var x = startX
        for wall in shown {
            rects.append(CGRect(x: x, y: floor - wall.height * scale, width: wall.width * scale, height: wall.height * scale))
            x += wall.width * scale + Self.gap
        }
        var holes: [CGRect] = []
        for rect in rects {
            if isExample {
                context.stroke(Path(rect), with: .color(Palette.faint), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
            } else {
                context.fill(Path(rect), with: .color(Palette.lime))
            }
        }
        if !isExample {
            holes = place(openings, in: rects, scale: scale)
            for (hole, opening) in zip(holes, openings) {
                context.fill(Path(hole), with: .color(background))
                drawDeduction(context, in: hole, opening: opening, wall: rects.first { $0.intersects(hole) } ?? hole)
            }
            drawResult(context, walls: rects, holes: holes)
        }
        drawScales(context, walls: rects, sizes: shown, scale: scale, floor: floor, canvasWidth: size.width, showsNumbers: !isExample)
    }

    /// Öffnungen stehen am Boden der Wand, von rechts nach links; bei mehreren Wänden reihum.
    private func place(_ openings: [CGSize], in walls: [CGRect], scale: CGFloat) -> [CGRect] {
        var used = Array(repeating: CGFloat(0), count: walls.count)
        return openings.enumerated().map { number, opening in
            let index = number % walls.count
            let wall = walls[index]
            let width = min(opening.width * scale, wall.width)
            let height = min(opening.height * scale, wall.height)
            let margin = min(0.45 * scale, max(0, wall.width - width) / 2)
            let x = max(wall.minX, wall.maxX - margin - used[index] - width)
            used[index] += width + Self.gap
            let y = mode == .floor ? wall.midY - height / 2 : wall.maxY - height
            return CGRect(x: x, y: y, width: width, height: height)
        }
    }

    /// „− 1,89 m²“ in einer Zeile: in der Öffnung, ist sie zu schmal, in der Wand darüber; sonst gar nicht.
    private func drawDeduction(_ context: GraphicsContext, in hole: CGRect, opening: CGSize, wall: CGRect) {
        let milli = Money.roundDiv(Int((opening.width * 1000).rounded()) * Int((opening.height * 1000).rounded()), 10_000) * 10
        let text = "−\u{00A0}" + Self.quantity(milli) + "\u{00A0}" + unit
        let sizes: [CGFloat] = isLarge ? [20, 17] : [15, 14, 13]
        if let size = sizes.first(where: { ScalePen.width(text, size: $0) + 4 <= hole.width && $0 * 1.4 <= hole.height }) {
            context.draw(Text(verbatim: text).font(.appFixed(size)).foregroundColor(Palette.muted), at: CGPoint(x: hole.midX, y: hole.midY), anchor: .center)
            return
        }
        let size: CGFloat = isLarge ? 17 : 13
        let half = ScalePen.width(text, size: size) / 2
        guard hole.minY - wall.minY >= size + 4, half * 2 + 8 <= wall.width else { return }
        let x = min(max(hole.midX, wall.minX + half + 4), wall.maxX - half - 4)
        context.draw(Text(verbatim: text).font(.appFixed(size)).foregroundColor(Palette.onLime), at: CGPoint(x: x, y: hole.minY - size * 0.7), anchor: .center)
    }

    /// Das Ergebnis steht im freien Teil links der Öffnungen, so groß, wie es dort passt.
    private func drawResult(_ context: GraphicsContext, walls: [CGRect], holes: [CGRect]) {
        guard let result else { return }
        let spaces = walls.map { wall -> CGRect in
            let edge = holes.filter { $0.intersects(wall) }.map(\.minX).min() ?? wall.maxX
            return CGRect(x: wall.minX, y: wall.minY, width: edge - wall.minX, height: wall.height)
        }
        guard let best = spaces.max(by: { $0.width < $1.width }), let last = walls.last, let first = walls.first else { return }
        let sizes: [CGFloat] = isLarge ? [50, 40, 30] : [52, 42, 32, 24]
        for size in sizes {
            let text = resultText(result, size: size, color: Palette.onLime)
            let measured = context.resolve(text).measure(in: CGSize(width: 2000, height: 200))
            if measured.width + 16 <= best.width, size * 1.05 <= best.height {
                context.draw(text, at: CGPoint(x: best.midX, y: best.midY), anchor: .center)
                return
            }
        }
        let top = min(first.minY, last.minY)
        context.draw(resultText(result, size: 22, color: Palette.ink), at: CGPoint(x: last.maxX, y: top - 4), anchor: .bottomTrailing)
    }

    private func resultText(_ result: String, size: CGFloat, color: Color) -> Text {
        let number = Text(verbatim: result).font(.appFixed(size, .light)).monospacedDigit()
        let unitText = Text(verbatim: "\u{00A0}" + unit).font(.appFixed(size * 0.46))
        return (number + unitText).foregroundColor(color)
    }

    // MARK: Skalen

    private func drawScales(_ context: GraphicsContext, walls: [CGRect], sizes: [CGSize], scale: CGFloat, floor: CGFloat, canvasWidth: CGFloat, showsNumbers: Bool) {
        let tenth = scale / 10
        let every = Self.tickStep(tenth)
        for (rect, size) in zip(walls, sizes) {
            var index = 0
            while CGFloat(index) / 10 <= size.width + 0.001 {
                ScalePen.tick(context, x: rect.minX + CGFloat(index) * tenth, y: floor + 6, length: Self.tickLength(index), color: Palette.muted)
                index += every
            }
        }
        guard let first = walls.first, let last = walls.last, let height = sizes.first?.height else { return }
        var index = 0
        while CGFloat(index) / 10 <= height + 0.001 {
            let length = Self.tickLength(index)
            let y = floor - CGFloat(index) * tenth
            context.fill(Path(CGRect(x: first.minX - 6 - length, y: y - 0.5, width: length, height: 1)), with: .color(Palette.muted))
            index += every
        }
        guard showsNumbers else { return }
        let total = sizes.reduce(CGFloat(0)) { $0 + $1.width }
        drawMetreNumbers(context, first: first, last: last, isSingle: walls.count == 1, length: total, height: height, scale: scale,
                         floor: floor, canvasWidth: canvasWidth)
    }

    private func drawMetreNumbers(_ context: GraphicsContext, first: CGRect, last: CGRect, isSingle: Bool, length: CGFloat, height: CGFloat,
                                  scale: CGFloat, floor: CGFloat, canvasWidth: CGFloat) {
        let every = max(1, Int((26 / max(scale, 0.01)).rounded(.up)))
        let y = floor + 30
        // Das Endmaß steht mittig unter der Kante, damit auch der letzte volle Meter seine Zahl behält.
        let endHalf = ScalePen.width(Self.metresText(length), size: labelSize, weight: .semibold) / 2
        let endX = min(last.maxX, canvasWidth - 4 - endHalf)
        // Bei mehreren Wänden steht unten nur die ganze Länge, sonst wären die Zahlen durch die Lücken verschoben.
        if isSingle {
            let free = endX - endHalf - first.minX
            for metre in Self.metreNumbers(scale: scale, every: every, free: free, digit: ScalePen.width("0", size: labelSize)) {
                context.draw(number("\(metre)"), at: CGPoint(x: first.minX + CGFloat(metre) * scale, y: y), anchor: .center)
            }
        }
        var metre = every
        while CGFloat(metre) * scale < first.height - 12 {
            context.draw(number("\(metre)"), at: CGPoint(x: first.minX - 27, y: floor - CGFloat(metre) * scale), anchor: .trailing)
            metre += every
        }
        context.draw(endMark(length), at: CGPoint(x: endX, y: y), anchor: .center)
        context.draw(endMark(height), at: CGPoint(x: max(12, first.minX - 38), y: first.minY - 6), anchor: .bottomLeading)
    }

    /// Volle Meter, deren Zahl vor dem Endmaß Platz hat. `free`: Punkte vom Anfang bis zum Endmaß, `digit`: Breite einer Ziffer.
    nonisolated static func metreNumbers(scale: CGFloat, every: Int, free: CGFloat, digit: CGFloat) -> [Int] {
        guard scale > 0, every > 0 else { return [] }
        var numbers: [Int] = []
        var metre = every
        while CGFloat(metre) * scale + CGFloat(String(metre).count) * digit / 2 + 5 <= free {
            numbers.append(metre)
            metre += every
        }
        return numbers
    }

    private static func metresText(_ metres: CGFloat) -> String { SiteMeasurement.metres(Int((metres * 1000).rounded())) + "\u{00A0}m" }

    private func number(_ text: String) -> Text { Text(verbatim: text).font(.appFixed(labelSize)).foregroundColor(Palette.muted) }

    private func endMark(_ metres: CGFloat) -> Text {
        Text(verbatim: Self.metresText(metres)).font(.appFixed(labelSize, .semibold)).foregroundColor(Palette.ink)
    }

    /// Große Wände: Striche ausdünnen, damit sie zählbar bleiben.
    static func tickStep(_ tenth: CGFloat) -> Int {
        if tenth >= 3.5 { return 1 }
        if tenth * 5 >= 3.5 { return 5 }
        return tenth * 10 >= 3.5 ? 10 : 100
    }

    private static func tickLength(_ index: Int) -> CGFloat { index % 10 == 0 ? 14 : (index % 5 == 0 ? 9 : 5) }

    // MARK: Strecke

    private func drawLength(_ context: GraphicsContext, size: CGSize) {
        let isExample = walls.isEmpty
        let total = isExample ? 4.8 : walls.reduce(CGFloat(0)) { $0 + $1.width }
        guard total > 0 else { return }
        let scale = (size.width - 40) / total
        let strip = CGRect(x: 20, y: size.height * 0.6, width: total * scale, height: 14)
        if isExample {
            context.stroke(Path(strip), with: .color(Palette.faint), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        } else {
            context.fill(Path(strip), with: .color(Palette.lime))
        }
        let every = Self.tickStep(scale / 10)
        var index = 0
        while CGFloat(index) / 10 <= total + 0.001 {
            ScalePen.tick(context, x: strip.minX + CGFloat(index) * scale / 10, y: strip.maxY + 6, length: Self.tickLength(index), color: Palette.muted)
            index += every
        }
        guard !isExample else { return }
        context.draw(endMark(total), at: CGPoint(x: strip.maxX, y: strip.maxY + 30), anchor: .trailing)
        if let result {
            context.draw(resultText(result, size: 52, color: Palette.ink), at: CGPoint(x: size.width / 2, y: strip.minY - 44), anchor: .center)
        }
    }
}

/// Dieselbe Wand in klein neben der Position.
struct WallMini: View {
    let measurement: SiteMeasurement
    var background: Color = Palette.canvas
    var size = CGSize(width: 50, height: 34)

    var body: some View {
        Canvas { context, size in
            let walls = measurement.sizes(measurement.walls)
            let total = walls.reduce(CGFloat(0)) { $0 + $1.width }
            let tallest = walls.map(\.height).max() ?? 0
            guard total > 0, tallest > 0 else { return }
            let gaps = CGFloat(walls.count - 1) * 2
            let scale = min((size.width - 2 - gaps) / total, (size.height - 9) / tallest)
            let floor = size.height - 7
            var x: CGFloat = 1
            var rects: [CGRect] = []
            for wall in walls {
                let rect = CGRect(x: x, y: floor - wall.height * scale, width: wall.width * scale, height: wall.height * scale)
                context.fill(Path(rect), with: .color(Palette.lime))
                rects.append(rect)
                x = rect.maxX + 2
            }
            for (number, opening) in measurement.sizes(measurement.deductions).enumerated() {
                let wall = rects[number % rects.count]
                let width = min(opening.width * scale, wall.width), height = min(opening.height * scale, wall.height)
                let shift = CGFloat(number / rects.count) * (width + 2)
                let hole = CGRect(x: max(wall.minX, wall.maxX - 0.45 * scale - width - shift), y: floor - height, width: width, height: height)
                context.fill(Path(hole), with: .color(background))
            }
            // Ein Strich je Meter, je Wand ab ihrer linken Kante; sehr lange Wände je 5 oder 10 m.
            let every = Self.metreStep(scale)
            for (rect, wall) in zip(rects, walls) {
                for metre in stride(from: 0, through: Int(wall.width + 0.001), by: every) {
                    ScalePen.tick(context, x: rect.minX + CGFloat(metre) * scale, y: floor + 3, length: 4, color: Palette.muted)
                }
            }
        }
        .frame(width: size.width, height: size.height)
        .accessibilityHidden(true)
    }

    /// Meter je Strich, sodass die Striche mindestens 3 pt auseinander liegen. `scale`: Punkte je Meter.
    nonisolated static func metreStep(_ scale: CGFloat) -> Int {
        var step = 1
        while scale * CGFloat(step) < 3, step < 1_000_000 { step *= String(step).hasPrefix("1") ? 5 : 2 }
        return step
    }
}
