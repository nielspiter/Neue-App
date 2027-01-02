import SwiftUI
import PhotoCore

/// Die Skizze zum Aufmaß, maßstäblich: Wände in Limette, Abzüge ausgespart, links und unten die Skala (ein Strich = 10 cm).
/// Das Ergebnis steht in der Wand; passt es nicht hinein, daneben oder darüber. Die genauen Maße stehen in
/// den Feldern, an der Skala nur ganze Meter.
struct WallSketch: View {
    /// Breite und Höhe in Metern.
    let walls: [CGSize]
    var openings: [CGSize] = []
    var mode: SiteMeasurement.Mode = .wall
    /// Fertige Menge in Tausendsteln; `nil`, solange Maße fehlen.
    var quantityMilli: Int?
    var background: Color = Palette.soft
    /// Beim Aufmaß stehen Länge, Höhe und die Maße der Abzüge in der Zeichnung statt ganzer Meter und „Abzug“.
    var showsMeasures = false
    /// Steht über der Wand und sagt, was die Zeichnung zeigt.
    var caption: String?
    /// Nur gestrichelt, ohne Farbe und Zahlen: Es ist noch nichts gemessen.
    var isOutline = false
    @Environment(\.dynamicTypeSize) private var typeSize

    init(walls: [CGSize], openings: [CGSize] = [], mode: SiteMeasurement.Mode = .wall, quantityMilli: Int? = nil, background: Color = Palette.soft) {
        self.walls = walls
        self.openings = openings
        self.mode = mode
        self.quantityMilli = quantityMilli
        self.background = background
    }

    init(_ measurement: SiteMeasurement, showsMeasures: Bool = false, caption: String? = nil, isOutline: Bool = false) {
        self.init(walls: measurement.sizes(measurement.walls), openings: measurement.sizes(measurement.deductions),
                  mode: measurement.mode, quantityMilli: measurement.quantityMilli)
        self.showsMeasures = showsMeasures
        self.caption = caption
        self.isOutline = isOutline
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var labelSize: CGFloat { isLarge ? 17 : 13 }
    nonisolated private static let gap: CGFloat = 6
    /// Platz über der Wand (ohne und mit Beschriftung), darunter und links für die Skalen, rechts der Rand.
    nonisolated private static let above: CGFloat = 22
    nonisolated private static let aboveCaption: CGFloat = 32
    nonisolated private static let below: CGFloat = 46
    nonisolated private static let leftEdge: CGFloat = 46
    nonisolated private static let rightEdge: CGFloat = 20

    /// Höhen, zwischen denen die Zeichnung mit Beschriftung gut aussieht: von gerade noch lesbar bis zur Wand in ganzer Breite. Höher
    /// stünde darüber nur leerer Raum. `top`: Platz für Uhr und Titel darüber.
    nonisolated static func heights(_ measurement: SiteMeasurement, width: CGFloat, top: CGFloat) -> ClosedRange<CGFloat> {
        if measurement.mode == .length { return (top + 190)...(top + 190) }
        let walls: [CGSize] = measurement.sizes(measurement.walls)
        let total: CGFloat = walls.reduce(0) { $0 + $1.width }
        let tallest: CGFloat = walls.map(\.height).max() ?? 0
        let gaps: CGFloat = CGFloat(max(walls.count - 1, 0)) * gap
        let free: CGFloat = max(width - leftEdge - rightEdge - gaps, 0)
        let frame: CGFloat = top + aboveCaption + below
        guard total > 0, free > 0 else { return (frame + 50)...(frame + 160) }
        let wall: CGFloat = tallest * free / total
        // In eine sehr flache Wand passt die Zahl nicht, sie steht darüber.
        let full: CGFloat = frame + wall + (wall < 26 ? 36 : 0)
        return min(frame + 50, full)...full
    }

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
        let isExample: Bool = walls.isEmpty || isOutline
        let shown = walls.isEmpty ? [CGSize(width: 4.8, height: 2.5)] : walls
        // „2,50“ braucht links mehr Platz als „2“.
        let normalLeft: CGFloat = isLarge ? 54 : Self.leftEdge
        let left: CGFloat = showsMeasures && !isExample ? normalLeft + 14 : normalLeft
        let top: CGFloat = caption == nil ? Self.above : Self.aboveCaption
        let below: CGFloat = Self.below
        let gaps = CGFloat(shown.count - 1) * Self.gap
        let total = shown.reduce(CGFloat(0)) { $0 + $1.width }
        let tallest = shown.map(\.height).max() ?? 1
        guard total > 0, tallest > 0, size.width > left + 60 + gaps, size.height > top + below + 10 else { return }
        let free = size.width - left - Self.rightEdge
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
            for (hole, opening) in zip(holes, openings) { drawDeduction(context, in: hole, opening: opening) }
            let isAbove: Bool = drawResult(context, walls: rects, holes: holes, canvas: size)
            drawCaption(context, walls: rects, isResultAbove: isAbove)
        } else if isOutline {
            for hole in place(openings, in: rects, scale: scale) {
                context.stroke(Path(hole), with: .color(Palette.faint), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
            }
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

    /// Gestrichelt mit dem Wort „Abzug“: Die Größe stimmt, die Lage in der Wand ist nicht gemessen.
    private func drawDeduction(_ context: GraphicsContext, in hole: CGRect, opening: CGSize) {
        context.fill(Path(hole), with: .color(background))
        context.stroke(Path(hole.insetBy(dx: 0.6, dy: 0.6)), with: .color(Palette.bandTick), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
        if showsMeasures {
            let lines = [Self.plainMetres(opening.width) + "\u{00A0}×", Self.metresText(opening.height)]
            let widest = lines.map { ScalePen.width($0, size: labelSize) }.max() ?? 0
            if widest + 6 <= hole.width, labelSize * 2.8 <= hole.height {
                context.draw(number(lines[0]), at: CGPoint(x: hole.midX, y: hole.midY - labelSize * 0.62), anchor: .center)
                context.draw(number(lines[1]), at: CGPoint(x: hole.midX, y: hole.midY + labelSize * 0.62), anchor: .center)
                return
            }
        }
        let word = T("measure.minus")
        guard ScalePen.width(word, size: labelSize) + 6 <= hole.width, labelSize * 1.4 <= hole.height else { return }
        context.draw(number(word), at: CGPoint(x: hole.midX, y: hole.midY), anchor: .center)
    }

    /// Über der linken Ecke der Wand, sonst über der Zahl, die dort steht.
    private func drawCaption(_ context: GraphicsContext, walls: [CGRect], isResultAbove: Bool) {
        guard let caption, let first = walls.first else { return }
        let top: CGFloat = walls.map(\.minY).min() ?? first.minY
        let raised: CGFloat = isResultAbove ? (top > 40 ? 36 : 20) : 0
        context.draw(captionText(caption), at: CGPoint(x: first.minX, y: max(top - 8 - raised, 17)), anchor: .bottomLeading)
    }

    private func captionText(_ caption: String) -> Text {
        Text(verbatim: caption).font(.appFixed(isLarge ? 17 : 15, .semibold)).foregroundColor(Palette.ink)
    }

    /// Das Ergebnis steht im freien Teil links der Öffnungen, so groß, wie es dort passt. `true`: Es steht über der Wand.
    private func drawResult(_ context: GraphicsContext, walls: [CGRect], holes: [CGRect], canvas: CGSize) -> Bool {
        guard let result else { return false }
        let spaces = walls.map { wall -> CGRect in
            let edge = holes.filter { $0.intersects(wall) }.map(\.minX).min() ?? wall.maxX
            return CGRect(x: wall.minX, y: wall.minY, width: edge - wall.minX, height: wall.height)
        }
        guard let best = spaces.max(by: { $0.width < $1.width }), let last = walls.last, let first = walls.first else { return false }
        let sizes: [CGFloat] = isLarge ? [64, 52, 40, 30] : [64, 52, 42, 32, 24]
        for size in sizes {
            let text = resultText(result, size: size, color: Palette.onLime)
            let measured = context.resolve(text).measure(in: CGSize(width: 2000, height: 200))
            if measured.width + 28 <= best.width, size * 1.05 <= best.height {
                context.draw(text, at: CGPoint(x: best.minX + 16, y: best.midY), anchor: .leading)
                return false
            }
        }
        // Schmal und hoch: rechts daneben ist Platz. Lang und flach: darüber.
        for size in [CGFloat(42), 28] {
            let text = resultText(result, size: size, color: Palette.ink)
            let measured = context.resolve(text).measure(in: CGSize(width: 2000, height: 200))
            if last.maxX + 14 + measured.width <= canvas.width - 12 {
                context.draw(text, at: CGPoint(x: last.maxX + 14, y: last.midY), anchor: .leading)
                return false
            }
        }
        let top = walls.map(\.minY).min() ?? first.minY
        context.draw(resultText(result, size: top > 40 ? 28 : 15, color: Palette.ink), at: CGPoint(x: first.minX, y: top - 3), anchor: .bottomLeading)
        return true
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
        guard let first = walls.first, let height = sizes.first?.height else { return }
        var index = 0
        while CGFloat(index) / 10 <= height + 0.001 {
            let length = Self.tickLength(index)
            let y = floor - CGFloat(index) * tenth
            context.fill(Path(CGRect(x: first.minX - 6 - length, y: y - 0.5, width: length, height: 1)), with: .color(Palette.muted))
            index += every
        }
        guard showsNumbers else { return }
        let step = max(1, Int((26 / max(scale, 0.01)).rounded(.up)))
        for (index, (rect, size)) in zip(walls, sizes).enumerated() {
            if showsMeasures, drawLength(of: index, context, wall: rect, sizes: sizes, floor: floor, canvasWidth: canvasWidth) { continue }
            let metres = Self.metreNumbers(size.width, every: step)
            for metre in metres {
                let text = metre == metres.last ? "\(metre)\u{00A0}m" : "\(metre)"
                let half = ScalePen.width(text, size: labelSize) / 2
                context.draw(number(text), at: CGPoint(x: min(rect.minX + CGFloat(metre) * scale, canvasWidth - half - 3), y: floor + 30), anchor: .center)
            }
        }
        if showsMeasures {
            let y = floor - height * scale
            context.draw(measure(Self.plainMetres(height)), at: CGPoint(x: first.minX - 24, y: y), anchor: .trailing)
            return
        }
        for metre in Self.metreNumbers(height, every: step) {
            context.draw(number("\(metre)"), at: CGPoint(x: first.minX - 24, y: floor - CGFloat(metre) * scale), anchor: .trailing)
        }
    }

    /// Unter jeder Wand ihre Länge. `false`, wenn sie dort nicht hinpasst; dann bleiben die ganzen Meter stehen.
    private func drawLength(of index: Int, _ context: GraphicsContext, wall: CGRect, sizes: [CGSize], floor: CGFloat, canvasWidth: CGFloat) -> Bool {
        let text = Self.lengthLabel(index, sizes: sizes)
        let width = ScalePen.width(text, size: labelSize, weight: .semibold)
        // Eine einzelne schmale Wand hat rechts daneben Platz.
        let room: CGFloat = sizes.count == 1 ? canvasWidth - wall.minX - 3 : wall.width
        guard width <= room else { return false }
        let isCentred = width <= wall.width
        let point = CGPoint(x: isCentred ? wall.midX : wall.minX, y: floor + 30)
        context.draw(measure(text), at: point, anchor: isCentred ? .center : .leading)
        return true
    }

    /// „4,80 m“. Links steht nur die Höhe der ersten Wand; ist eine weitere anders hoch, steht ihre Höhe mit dabei: „2,40 × 1,20 m“.
    static func lengthLabel(_ index: Int, sizes: [CGSize]) -> String {
        let size = sizes[index]
        guard index > 0, size.height != sizes[0].height else { return metresText(size.width) }
        return plainMetres(size.width) + "\u{00A0}×\u{00A0}" + metresText(size.height)
    }

    /// Alle ganzen Meter bis zum Ende der Kante, bei sehr langen Wänden nur jeder zweite, dritte …
    nonisolated static func metreNumbers(_ length: CGFloat, every: Int) -> [Int] {
        guard every > 0, length >= CGFloat(every) - 0.001 else { return [] }
        return Array(stride(from: every, through: Int(length + 0.001), by: every))
    }

    private static func plainMetres(_ metres: CGFloat) -> String { SiteMeasurement.metres(Int((metres * 1000).rounded())) }

    private static func metresText(_ metres: CGFloat) -> String { plainMetres(metres) + "\u{00A0}m" }

    private func number(_ text: String) -> Text { Text(verbatim: text).font(.appFixed(labelSize)).foregroundColor(Palette.muted) }

    private func measure(_ text: String) -> Text { Text(verbatim: text).font(.appFixed(labelSize, .semibold)).foregroundColor(Palette.ink) }

    /// Große Wände: Striche ausdünnen, damit sie zählbar bleiben.
    static func tickStep(_ tenth: CGFloat) -> Int {
        if tenth >= 3.5 { return 1 }
        if tenth * 5 >= 3.5 { return 5 }
        return tenth * 10 >= 3.5 ? 10 : 100
    }

    private static func tickLength(_ index: Int) -> CGFloat { index % 10 == 0 ? 14 : (index % 5 == 0 ? 9 : 5) }

    // MARK: Strecke

    private func drawLength(_ context: GraphicsContext, size: CGSize) {
        let isExample: Bool = walls.isEmpty || isOutline
        let total: CGFloat = walls.isEmpty ? 4.8 : walls.reduce(CGFloat(0)) { $0 + $1.width }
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
        context.draw(measure(Self.metresText(total)), at: CGPoint(x: strip.maxX, y: strip.maxY + 30), anchor: .trailing)
        if let result {
            context.draw(resultText(result, size: 52, color: Palette.ink), at: CGPoint(x: size.width / 2, y: strip.minY - 44), anchor: .center)
        }
        if let caption { context.draw(captionText(caption), at: CGPoint(x: strip.minX, y: 6), anchor: .topLeading) }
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
