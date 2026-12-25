import SwiftUI

/// Eine Scheibe auf der gezeichneten Stange (Größe nach der kg-Scheibe, siehe `LoadBarMath`).
struct LoadPlate: Equatable {
    enum Tone: Equatable {
        /// So viel wie beim letzten Mal.
        case base
        /// Dazugekommen seit dem letzten Mal.
        case added
        /// Noch offen (Wochenziel).
        case open
    }

    var kg: Double
    var tone: Tone = .base
}

/// Rechnung hinter dem Zeichen von Setfolio: eine Stange mit echten Scheiben. Dunkel ist das Gewicht vom letzten Mal,
/// orange das, was dazugekommen ist. Mehr Gewicht biegt die Stange stärker.
enum LoadBarMath {
    static let sizes: [Double] = [25, 20, 15, 10, 5, 2.5, 1.25]
    /// Mehr Scheiben je Seite werden nicht gezeichnet, sonst wäre von der Stange nichts mehr zu sehen.
    static let mostPlates = 8

    /// Gewicht einer Seite in Scheiben, schwerste zuerst.
    static func split(_ perSide: Double, sizes: [Double] = LoadBarMath.sizes) -> [Double] {
        var left = perSide
        var result: [Double] = []
        for size in sizes where size > 0 {
            while left + 0.0001 >= size, result.count < mostPlates {
                result.append(size)
                left -= size
            }
        }
        return result
    }

    /// Scheiben je Seite für `load`, verglichen mit `previous` (beide in derselben Einheit wie `sizes`).
    /// Reicht der Unterschied nicht für die kleinste Scheibe (Kurzhantel + 1 kg), steht sie trotzdem für „mehr“.
    static func plates(load: Double, previous: Double?, bar: Double, sizes: [Double] = LoadBarMath.sizes,
                       look: (Double) -> Double = { $0 }) -> [LoadPlate] {
        guard load > 0 else { return [] }
        let before = min(previous ?? load, load)
        let smallest = sizes.last ?? 1.25
        var base = split(max(0, before - bar) / 2, sizes: sizes)
        if base.isEmpty, before > bar { base = [smallest] }
        var added: [Double] = []
        let more = load - max(before, min(bar, load))
        if load > before + 0.01, more > 0 {
            added = split(more / 2, sizes: sizes)
            if added.isEmpty { added = [smallest] }
        }
        let room = max(mostPlates - added.count, 0)
        let dark = base.prefix(room).map { LoadPlate(kg: look($0), tone: .base) }
        let fresh = added.prefix(mostPlates).map { LoadPlate(kg: look($0), tone: .added) }
        return dark + fresh
    }

    /// Wie weit sich die Stange biegt: 0,12 leer, 1 ab 120 kg.
    static func bend(kg: Double) -> Double {
        0.12 + 0.88 * min(max(kg, 0) / 120, 1)
    }

    /// Höhe einer Scheibe als Anteil der größten.
    static func height(_ kg: Double) -> CGFloat {
        switch kg {
        case 20...: return 1
        case 15..<20: return 0.86
        case 10..<15: return 0.72
        case 5..<10: return 0.54
        case 2.5..<5: return 0.42
        default: return 0.34
        }
    }

    /// Dicke einer Scheibe bei Grundgröße.
    static func width(_ kg: Double) -> CGFloat {
        switch kg {
        case 25...: return 13
        case 20..<25: return 11
        case 15..<20: return 9
        case 10..<15: return 8
        case 5..<10: return 6
        case 2.5..<5: return 5
        default: return 4
        }
    }
}

/// Maße der Zeichnung: groß als Hauptbild, klein als Zeichen in einer Zeile.
struct LoadBarStyle: Equatable {
    /// Höhe, bei der Scheiben und Striche ihre Grundgröße haben.
    var unitHeight: CGFloat
    /// Höhe der größten Scheibe als Anteil der Bildhöhe.
    var plateShare: CGFloat
    /// Stück Stange außen neben den Scheiben (Grundgröße).
    var tail: CGFloat
    /// Strichdicke der Stange (Grundgröße).
    var bar: CGFloat
    /// Größte Biegung als Anteil der Bildhöhe.
    var sag: CGFloat
    /// Kleine Hülse innen vor den Scheiben.
    var collars = true

    static let large = LoadBarStyle(unitHeight: 146, plateShare: 0.62, tail: 26, bar: 5, sag: 0.24)
    static let row = LoadBarStyle(unitHeight: 88, plateShare: 0.86, tail: 5, bar: 5.5, sag: 0.24)
    static let tiny = LoadBarStyle(unitHeight: 74, plateShare: 0.88, tail: 8, bar: 8, sag: 0.24, collars: false)
}

/// Farben der Zeichnung; App und Widget geben ihre eigenen.
struct LoadBarColors {
    var ink: Color
    var added: Color
    var open: Color
}

/// Die Stange mit Scheiben. In der Pause füllt sie sich von links nach rechts (`progress`).
struct LoadBar: View, Animatable {
    var plates: [LoadPlate]
    var bend: Double
    var progress: Double = 1
    var style: LoadBarStyle = .large
    let colors: LoadBarColors

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(bend, progress) }
        set {
            bend = newValue.first
            progress = newValue.second
        }
    }

    var body: some View {
        let drawing = LoadBarDrawing(plates: plates, bend: bend, style: style)
        Canvas { context, size in
            guard progress < 1 else {
                drawing.draw(in: context, size: size, ink: colors.ink, added: colors.added, open: colors.open)
                return
            }
            drawing.draw(in: context, size: size, ink: colors.open, added: colors.open, open: colors.open)
            guard progress > 0 else { return }
            var filled = context
            filled.clip(to: Path(CGRect(x: 0, y: 0, width: size.width * CGFloat(progress), height: size.height)))
            drawing.draw(in: filled, size: size, ink: colors.ink, added: colors.added, open: colors.open)
        }
        .accessibilityHidden(true)
    }
}

/// Zeichnet Stange, Hülsen und Scheiben. Alles spiegelbildlich, die Scheiben stehen senkrecht auf der gebogenen Stange.
struct LoadBarDrawing {
    let plates: [LoadPlate]
    let bend: Double
    let style: LoadBarStyle

    private static let gap: CGFloat = 2.5

    func draw(in context: GraphicsContext, size: CGSize, ink: Color, added: Color, open: Color) {
        guard size.width > 20, size.height > 8 else { return }
        let unit = size.height / style.unitHeight
        let inset = max(4 * unit, 1.5)
        let tallest = size.height * style.plateShare
        let base = size.height - tallest / 2 - 3 * unit
        let sag = size.height * style.sag
        let depth = sag * CGFloat(min(max(bend, 0), 1))
        let half = (size.width - 2 * inset) / 2
        let middle = size.width / 2

        let line = CGRect(x: 0, y: base - sag - inset, width: size.width, height: sag + 2 * inset)
        let curve = MotionArcShape(height: bend, inset: inset).path(in: line)
        context.stroke(curve, with: .color(ink), style: StrokeStyle(lineWidth: max(style.bar * unit, 1.5), lineCap: .round))

        // Punkt und Neigung auf der Stange.
        func spot(_ x: CGFloat) -> CGPoint {
            let u = (x - middle) / half
            return CGPoint(x: x, y: base - depth * (1 - u * u))
        }
        func angle(_ x: CGFloat) -> Angle {
            let u = (x - middle) / half
            return .radians(Double(atan(2 * depth * u / half)))
        }
        func block(at x: CGFloat, width: CGFloat, height: CGFloat, radius: CGFloat, color: Color, outlined: Bool) {
            var tilted = context
            let point = spot(x)
            tilted.translateBy(x: point.x, y: point.y)
            tilted.rotate(by: angle(x))
            let stroke = 2 * unit
            let rect = CGRect(x: -width / 2, y: -height / 2, width: width, height: height)
            if outlined {
                let inner = rect.insetBy(dx: stroke / 2, dy: stroke / 2)
                tilted.stroke(Path(roundedRect: inner, cornerRadius: radius), with: .color(color), lineWidth: max(stroke, 1))
            } else {
                tilted.fill(Path(roundedRect: rect, cornerRadius: radius), with: .color(color))
            }
        }

        // Sehr viele Scheiben werden schmaler, damit die Mitte der Stange frei bleibt.
        let natural = plates.reduce(CGFloat(0)) { $0 + (LoadBarMath.width($1.kg) + Self.gap) * unit }
        let room = size.width * 0.3
        let squeeze = natural > room ? room / natural : 1
        let total = natural * squeeze
        for side in [CGFloat(-1), CGFloat(1)] {
            let outer = side < 0 ? inset : size.width - inset
            var x = outer - side * (style.tail * unit + total)
            if style.collars {
                block(at: x - side * 6 * unit, width: 4 * unit, height: 18 * unit, radius: 1.5 * unit, color: ink, outlined: false)
            }
            for plate in plates {
                let width = LoadBarMath.width(plate.kg) * unit * squeeze
                let height = LoadBarMath.height(plate.kg) * tallest
                let color: Color
                switch plate.tone {
                case .base: color = ink
                case .added: color = added
                case .open: color = open
                }
                block(at: x + side * width / 2, width: width, height: height, radius: min(3.5 * unit, width / 2),
                      color: color, outlined: plate.tone == .open)
                x += side * (width + Self.gap * unit * squeeze)
            }
        }
    }
}
