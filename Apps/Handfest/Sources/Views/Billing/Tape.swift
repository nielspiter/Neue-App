import SwiftUI
import PhotoCore

/// Bildmotiv der App: das Maßband. Es misst überall etwas Echtes: Geld (Rechnungen, Auftrag), Meter (Aufmaß),
/// Dokumente (Bezahlseite) und den Verlauf eines Auftrags.
enum TapeScale {
    /// Abstand der beschrifteten Striche in Cent: 1, 2 oder 5 mal eine Zehnerpotenz, so dass die Zahlen Platz haben.
    static func step(total: Int, width: CGFloat, minGap: CGFloat) -> Int {
        guard total > 0, width > 0 else { return 100 }
        let needed = Double(total) * Double(minGap / width)
        var magnitude = 100
        while magnitude < 1_000_000_000_000 {
            for factor in [1, 2, 5] where Double(factor * magnitude) >= needed { return factor * magnitude }
            magnitude *= 10
        }
        return magnitude
    }

    /// Eine Zahl steht nur da, wenn sie ganz auf einer Farbe liegt.
    static func hasRoom(at x: CGFloat, textWidth: CGFloat, edges: [CGFloat]) -> Bool {
        edges.allSatisfy { abs($0 - x) > textWidth / 2 + 3 }
    }
}

/// Geld als Maßband: Jeder Teil hat seine Farbe, die Zahlen sind Euro, der Haken sitzt genau beim Gesamtbetrag.
struct MoneyTape: View {
    struct Segment: Identifiable {
        let id: String
        let cents: Int
        let color: Color
        let ink: Color
    }

    let segments: [Segment]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .subheadline) private var scaledLabel: CGFloat = 15
    @State private var isPulled = false

    private static let hook: CGFloat = 5
    private var label: CGFloat { min(scaledLabel, 22) }
    private var bandHeight: CGFloat { label + 31 }

    var body: some View {
        Canvas { context, size in
            draw(in: context, size: size)
        }
        .frame(height: bandHeight + 10)
        .mask(alignment: .leading) {
            Rectangle().scaleEffect(x: isPulled || reduceMotion ? 1 : 0.02, anchor: .leading)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.55)) { isPulled = true }
        }
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let parts = segments.filter { $0.cents > 0 }
        let total = parts.reduce(0) { $0 + $1.cents }
        let width = size.width - Self.hook
        guard total > 0, width > 0 else { return }
        let widths = RulerBar.widths(parts.map(\.cents), width: width)
        var edges: [CGFloat] = [0]
        for (part, partWidth) in zip(parts, widths) {
            let x = edges.last ?? 0
            context.fill(Path(CGRect(x: x, y: 0, width: partWidth, height: bandHeight)), with: .color(part.color))
            edges.append(x + partWidth)
        }
        func ink(at x: CGFloat) -> Color {
            for (index, part) in parts.enumerated() where x < edges[index + 1] { return part.ink }
            return parts[parts.count - 1].ink
        }
        // Platzbedarf nach der längsten Zahl.
        let digits = CGFloat(Self.number(total).count)
        let textWidth = digits * label * 0.52
        let step = TapeScale.step(total: total, width: width, minGap: max(50, textWidth + 12))
        let minor = width * CGFloat(step) / CGFloat(total) / 10
        guard minor > 1 else { return }
        var index = 1
        while CGFloat(index) * minor < width - 1 {
            let x = CGFloat(index) * minor
            let isMajor = index % 10 == 0
            let length: CGFloat = isMajor ? 20 : (index % 5 == 0 ? 15 : 9)
            let color = ink(at: x)
            context.fill(Path(CGRect(x: x - 0.6, y: 0, width: isMajor ? 1.8 : 1.1, height: length)), with: .color(color))
            if isMajor, TapeScale.hasRoom(at: x, textWidth: textWidth, edges: edges) {
                let text = Text(Self.number(index / 10 * step)).font(.appFixed(label, .semibold)).foregroundColor(color)
                context.draw(text, at: CGPoint(x: x, y: bandHeight - label / 2 - 5), anchor: .center)
            }
            index += 1
        }
        context.fill(TapeHook.path(x: width, height: bandHeight), with: .color(Palette.hook))
    }

    static func number(_ cents: Int) -> String {
        (cents / 100).formatted(.number.locale(LanguageSettings.shared.locale))
    }
}

/// Der Metallhaken am Ende des Bands.
enum TapeHook {
    static func path(x: CGFloat, height: CGFloat) -> Path {
        var path = Path()
        path.addRect(CGRect(x: x, y: 0, width: 4, height: height + 9))
        path.addRect(CGRect(x: x - 5, y: height + 5.5, width: 5, height: 3.5))
        return path
    }
}

/// Eingerolltes Band: Es steht nichts aus (oder es gibt noch nichts).
struct TapeStub: View {
    var body: some View {
        Canvas { context, size in
            let width = size.width - 5
            context.fill(Path(CGRect(x: 0, y: 0, width: width, height: 46)), with: .color(Palette.tape))
            var index = 1
            while CGFloat(index) * 6 < width {
                let length: CGFloat = index % 5 == 0 ? 15 : 9
                context.fill(Path(CGRect(x: CGFloat(index) * 6, y: 0, width: 1.1, height: length)), with: .color(Palette.tapeInk))
                index += 1
            }
            context.fill(TapeHook.path(x: width, height: 46), with: .color(Palette.hook))
        }
        .frame(width: 74, height: 56)
        .accessibilityHidden(true)
    }
}

/// Senkrechtes Band neben einem Verlauf: läuft hinter allen Schritten durch.
struct TapeColumn: View {
    static let width: CGFloat = 30

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.tape))
            var index = 1
            while CGFloat(index) * 8 < size.height {
                let length: CGFloat = index % 5 == 0 ? 12 : 7
                context.fill(Path(CGRect(x: 0, y: CGFloat(index) * 8, width: length, height: 1.1)), with: .color(Palette.tapeInk))
                index += 1
            }
        }
        .frame(width: Self.width)
        .accessibilityHidden(true)
    }
}

/// Kurzes Stück Band über dem gewählten Bereich der Menüleiste.
struct TapeTab: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.tape))
            for index in 1..<8 {
                let length: CGFloat = index == 4 ? 7 : 4
                context.fill(Path(CGRect(x: CGFloat(index) * 5 - 0.5, y: 0, width: 1.1, height: length)), with: .color(Palette.tapeInk))
            }
        }
        .frame(width: 40, height: 9)
        .accessibilityHidden(true)
    }
}

/// Dokumente zählen: 1, 2, 3 ohne Abo auf Weiß, danach läuft das Band ohne Ende weiter.
struct CountTape: View {
    let free: Int
    static let start: CGFloat = 20
    static let unit: CGFloat = 58

    /// Hier wechselt das Band die Farbe, mitten zwischen der letzten freien und der nächsten Zahl.
    static func boundary(free: Int) -> CGFloat { start + unit * (CGFloat(free) + 0.5) }

    var body: some View {
        Canvas { context, size in
            let boundary = Self.boundary(free: free)
            context.fill(Path(CGRect(x: 0, y: 0, width: boundary, height: size.height)), with: .color(.white))
            context.fill(Path(CGRect(x: boundary, y: 0, width: max(0, size.width - boundary), height: size.height)), with: .color(Palette.tape))
            var index = 0
            while Self.start + CGFloat(index) * Self.unit / 10 < size.width {
                let x = Self.start + CGFloat(index) * Self.unit / 10
                let isMajor = index % 10 == 0
                let length: CGFloat = isMajor ? 22 : (index % 5 == 0 ? 15 : 9)
                context.fill(Path(CGRect(x: x - 0.6, y: 0, width: isMajor ? 1.8 : 1.1, height: length)), with: .color(Palette.tapeInk))
                if isMajor, index > 0 {
                    let text = Text(verbatim: "\(index / 10)").font(.appFixed(20, .bold)).foregroundColor(Palette.tapeInk)
                    context.draw(text, at: CGPoint(x: x, y: size.height - 14), anchor: .center)
                }
                index += 1
            }
        }
        .frame(height: 50)
        .accessibilityHidden(true)
    }
}

/// Die Skizze zum Aufmaß: Wände maßstäblich nebeneinander, Abzüge gestrichelt, darunter das Maßband in Metern.
struct WallSketch: View {
    /// Breite und Höhe in Metern.
    let walls: [CGSize]
    var openings: [CGSize] = []
    /// Nur Strecke (Leisten, Rohre): ohne Wand, nur das Band.
    var isLength = false
    var showsLabels = true

    var body: some View {
        Canvas { context, size in
            draw(in: context, size: size)
        }
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let isExample = walls.isEmpty
        let shown = isExample ? [CGSize(width: 4, height: 2.5)] : walls
        let total = shown.reduce(CGFloat(0)) { $0 + $1.width }
        let top = shown.map(\.height).max() ?? 1
        let left: CGFloat = showsLabels && !isLength ? 46 : 6
        let band: CGFloat = showsLabels ? 30 : 20
        let below = band + 18
        guard total > 0, top > 0, size.width > left + 30, size.height > below + 20 else { return }
        let freeWidth = size.width - left - 14
        let scale = isLength ? freeWidth / total : min(freeWidth / total, (size.height - below - 8) / top)
        let width = total * scale
        let startX = left + (freeWidth - width) / 2
        let floor = isLength ? size.height / 2 - band / 2 : size.height - below
        let ink = Palette.ink

        if !isLength {
            var x = startX
            for (index, wall) in shown.enumerated() {
                let rect = CGRect(x: x, y: floor - wall.height * scale, width: wall.width * scale, height: wall.height * scale)
                drawWall(rect, scale: scale, isExample: isExample, in: context)
                for (number, opening) in openings.enumerated() where number % shown.count == index && !isExample {
                    drawOpening(opening, number: number / shown.count, in: rect, scale: scale, context: context)
                }
                x += rect.width
            }
            if showsLabels, !isExample, let first = shown.first {
                drawHeight(first.height, x: startX - 14, floor: floor, scale: scale, context: context)
            }
        }
        // Band mit Metern.
        let tape = CGRect(x: startX, y: floor + 5, width: width, height: band)
        context.fill(Path(tape), with: .color(isExample && showsLabels ? Palette.line : Palette.tape))
        let tenth = scale / 10
        let every = tenth >= 3.5 ? 1 : (tenth * 5 >= 3.5 ? 5 : 10)
        let labelEvery = max(1, Int((26 / max(scale, 0.01)).rounded(.up)))
        var index = every
        while CGFloat(index) * tenth < width - 1, index < 4000 {
            let x = startX + CGFloat(index) * tenth
            let length: CGFloat = index % 10 == 0 ? band * 0.5 : (index % 5 == 0 ? band * 0.36 : band * 0.2)
            context.fill(Path(CGRect(x: x - 0.5, y: tape.minY, width: 1.1, height: length)), with: .color(Palette.tapeInk))
            if showsLabels, !isExample, index % (10 * labelEvery) == 0, x < tape.maxX - 12 {
                let text = Text(verbatim: "\(index / 10)").font(.appFixed(12, .semibold)).foregroundColor(Palette.tapeInk)
                context.draw(text, at: CGPoint(x: x, y: tape.maxY - 8), anchor: .center)
            }
            index += every
        }
        var hook = context
        hook.translateBy(x: 0, y: tape.minY)
        hook.fill(TapeHook.path(x: tape.maxX, height: band), with: .color(Palette.hook))
        if isLength { return }
        var line = Path()
        line.move(to: CGPoint(x: startX, y: floor))
        line.addLine(to: CGPoint(x: startX + width, y: floor))
        context.stroke(line, with: .color(ink), lineWidth: 1.6)
    }

    private func drawWall(_ rect: CGRect, scale: CGFloat, isExample: Bool, in context: GraphicsContext) {
        context.fill(Path(rect), with: .color(Palette.card))
        // Feines Raster von 30 cm, damit die Größe spürbar wird.
        let cell = scale * 0.3
        if cell > 5 {
            var grid = Path()
            var x = rect.minX + cell
            while x < rect.maxX { grid.move(to: CGPoint(x: x, y: rect.minY)); grid.addLine(to: CGPoint(x: x, y: rect.maxY)); x += cell }
            var y = rect.maxY - cell
            while y > rect.minY { grid.move(to: CGPoint(x: rect.minX, y: y)); grid.addLine(to: CGPoint(x: rect.maxX, y: y)); y -= cell }
            context.stroke(grid, with: .color(Palette.line), lineWidth: 1)
        }
        let style = StrokeStyle(lineWidth: 1.6, dash: isExample && showsLabels ? [5, 4] : [])
        context.stroke(Path(rect), with: .color(isExample && showsLabels ? Palette.faint : Palette.ink), style: style)
    }

    private func drawOpening(_ opening: CGSize, number: Int, in wall: CGRect, scale: CGFloat, context: GraphicsContext) {
        let width = min(opening.width * scale, wall.width)
        let height = min(opening.height * scale, wall.height)
        // Von rechts nach links, ohne aus der Wand zu laufen.
        let x = max(wall.minX, wall.maxX - wall.width * 0.12 - width - CGFloat(number) * (width + 8))
        let rect = CGRect(x: x, y: wall.maxY - height, width: width, height: height)
        context.fill(Path(rect), with: .color(Palette.canvas))
        context.stroke(Path(rect), with: .color(Palette.ink), style: StrokeStyle(lineWidth: 1.4, dash: [5, 4]))
    }

    private func drawHeight(_ metres: CGFloat, x: CGFloat, floor: CGFloat, scale: CGFloat, context: GraphicsContext) {
        let top = floor - metres * scale
        var path = Path()
        path.move(to: CGPoint(x: x, y: top))
        path.addLine(to: CGPoint(x: x, y: floor))
        for y in [top, floor] {
            path.move(to: CGPoint(x: x - 5, y: y))
            path.addLine(to: CGPoint(x: x + 5, y: y))
        }
        context.stroke(path, with: .color(Palette.ink), lineWidth: 1.2)
        var turned = context
        turned.translateBy(x: x - 14, y: (top + floor) / 2)
        turned.rotate(by: .degrees(-90))
        let label = SiteMeasurement.metres(Int((metres * 1000).rounded())) + "\u{00A0}m"
        turned.draw(Text(verbatim: label).font(.appFixed(14, .semibold)).foregroundColor(Palette.ink), at: .zero, anchor: .center)
    }
}

/// Echtes Papier: weiß in Hell und Dunkel, weicher Schatten, Falz- und Lochmarken wie auf einem Geschäftsbrief (DIN 5008).
struct PaperSurface: ViewModifier {
    var marks = true

    func body(content: Content) -> some View {
        content
            .background(Color.white, in: RoundedRectangle(cornerRadius: 3, style: .continuous))
            .overlay {
                if marks { FoldMarks() }
            }
            .shadow(color: .black.opacity(0.05), radius: 0.5, y: 0.5)
            .shadow(color: .black.opacity(0.10), radius: 13, y: 8)
            .environment(\.colorScheme, .light)
    }
}

private struct FoldMarks: View {
    var body: some View {
        Canvas { context, size in
            // Lage auf A4: Falz bei 105 und 210 mm, Lochmarke bei 148,5 mm.
            let page = size.width * 297 / 210
            let marks: [(share: CGFloat, length: CGFloat)] = [(105 / 297, 8), (148.5 / 297, 13), (210 / 297, 8)]
            for (share, length) in marks {
                let y = page * share
                guard y < size.height - 4 else { continue }
                context.fill(Path(CGRect(x: 0, y: y, width: length, height: 0.8)), with: .color(Color(hex: 0xB7BCB0)))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

extension View {
    func paperSurface(marks: Bool = true) -> some View { modifier(PaperSurface(marks: marks)) }
}

extension String {
    /// Datum, Zahl und Einheit bleiben in einer Zeile.
    var unbroken: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
}
