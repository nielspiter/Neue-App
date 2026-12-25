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

    /// Wie weit sich die Stange biegt: 0,10 leer, 1 ab 120 kg.
    static func bend(kg: Double) -> Double {
        0.10 + 0.90 * min(max(kg, 0) / 120, 1)
    }

    /// Höhe einer Scheibe als Anteil der größten.
    static func height(_ kg: Double) -> CGFloat {
        switch kg {
        case 20...: return 1
        case 15..<20: return 0.88
        case 10..<15: return 0.76
        case 5..<10: return 0.58
        case 2.5..<5: return 0.46
        default: return 0.38
        }
    }

    /// Größe der Scheiben auf kleinen Bildern nach dem Gesamtgewicht (`bend` von 0,10 leer bis 1): So sind 30, 55 und 90 kg
    /// auch daumennagelgroß auf einen Blick verschieden.
    static func mass(bend: Double) -> CGFloat {
        0.45 + 0.55 * CGFloat(min(max(bend, 0), 1))
    }

    /// Dicke einer Scheibe bei Grundgröße.
    static func width(_ kg: Double) -> CGFloat {
        switch kg {
        case 25...: return 21
        case 20..<25: return 18
        case 15..<20: return 15
        case 10..<15: return 13
        case 5..<10: return 11
        case 2.5..<5: return 9
        default: return 7
        }
    }
}

/// Die gebogene Stange als Parabel: höchster Punkt in der Mitte, beide Enden auf der Grundlinie.
struct LoadBarCurve: Equatable {
    var left: CGFloat
    var right: CGFloat
    var base: CGFloat
    /// Höhe der Mitte über den Enden.
    var rise: CGFloat

    private var middle: CGFloat { (left + right) / 2 }
    private var half: CGFloat { max((right - left) / 2, 1) }

    func point(_ x: CGFloat) -> CGPoint {
        let u = (x - middle) / half
        return CGPoint(x: x, y: base - rise * (1 - u * u))
    }

    /// Steigung an der Stelle x (nach rechts unten positiv).
    func slope(_ x: CGFloat) -> CGFloat { 2 * rise * (x - middle) / (half * half) }

    /// Stück der Stange von `a` bis `b`; eine quadratische Kurve trifft die Parabel genau.
    func path(from a: CGFloat, to b: CGFloat) -> Path {
        let start = point(a)
        let end = point(b)
        let control = CGPoint(x: (a + b) / 2, y: start.y + slope(a) * (b - a) / 2)
        var path = Path()
        path.move(to: start)
        path.addQuadCurve(to: end, control: control)
        return path
    }
}

/// Maße der Zeichnung. Alle Längen in Einheiten; eine Einheit ist die größte Scheibe geteilt durch `units`.
struct LoadBarStyle: Equatable {
    /// Höhe der größten Scheibe als Anteil der Bildhöhe.
    var plateShare: CGFloat
    /// Größe der größten Scheibe in Einheiten.
    var units: CGFloat
    /// Größte Biegung als Anteil der größten Scheibe.
    var sag: CGFloat
    /// Stück Stange außen neben den Scheiben.
    var tail: CGFloat
    /// Dicke der Stange innen; außen liegt die dickere Hülse.
    var bar: CGFloat
    /// Abstand der Enden vom Bildrand; negativ läuft die Stange über den Rand hinaus.
    var margin: CGFloat
    /// Anschlag vor den Scheiben.
    var collars = true
    /// Kleine Bilder: Die Scheiben wachsen mit dem Gesamtgewicht und sind etwas dicker (`LoadBarMath.mass`).
    var grows = false

    /// Über die ganze Breite des Bildschirms.
    static let large = LoadBarStyle(plateShare: 0.82, units: 150, sag: 0.42, tail: 16, bar: 5, margin: -4)
    /// Kachel und halbe Breite.
    static let tile = LoadBarStyle(plateShare: 0.76, units: 124, sag: 0.5, tail: 16, bar: 5, margin: 3, grows: true)
    /// Zeile in einer Liste.
    static let row = LoadBarStyle(plateShare: 0.76, units: 112, sag: 0.42, tail: 7, bar: 6, margin: 3, grows: true)
    /// Winziges Zeichen (Menüleiste, Sperrbildschirm).
    static let tiny = LoadBarStyle(plateShare: 0.86, units: 92, sag: 0.4, tail: 9, bar: 10, margin: 5, collars: false)
}

/// Farben der Zeichnung; App und Widget geben ihre eigenen.
struct LoadBarColors {
    var ink: Color
    var added: Color
    /// Umriss offener Scheiben.
    var open: Color
    /// Noch nicht gefüllter Teil in der Pause; ohne Angabe wie `open`.
    var idle: Color?
}

/// Die Stange mit Scheiben. In der Pause füllt sie sich von links nach rechts (`progress`). `seated` schiebt die neuen
/// Scheiben von außen auf die Stange (0 = noch außen, 1 = sitzt).
struct LoadBar: View, Animatable {
    var plates: [LoadPlate]
    var bend: Double
    var progress: Double = 1
    var seated: Double = 1
    var style: LoadBarStyle = .large
    let colors: LoadBarColors

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
        get { AnimatablePair(bend, AnimatablePair(progress, seated)) }
        set {
            bend = newValue.first
            progress = newValue.second.first
            seated = newValue.second.second
        }
    }

    var body: some View {
        let drawing = LoadBarDrawing(plates: plates, bend: bend, seated: seated, style: style)
        Canvas { context, size in
            guard progress < 1 else {
                drawing.draw(in: context, size: size, ink: colors.ink, added: colors.added, open: colors.open)
                return
            }
            let idle = colors.idle ?? colors.open
            drawing.draw(in: context, size: size, ink: idle, added: idle, open: idle)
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
    var seated: Double = 1
    let style: LoadBarStyle

    private static let gap: CGFloat = 2.6

    func draw(in context: GraphicsContext, size: CGSize, ink: Color, added: Color, open: Color) {
        guard size.width > 12, size.height > 6 else { return }
        let tallest = size.height * style.plateShare
        let unit = tallest / style.units
        let margin = style.margin * unit
        let rise = tallest * style.sag * CGFloat(min(max(bend, 0), 1.1))
        // Ohne Scheiben sitzt die Stange in der Mitte des Bildes.
        let base = plates.isEmpty ? size.height / 2 + rise / 2 : size.height - tallest / 2 - 3 * unit
        let curve = LoadBarCurve(left: margin, right: size.width - margin, base: base, rise: rise)

        func block(at x: CGFloat, width: CGFloat, height: CGFloat, radius: CGFloat, color: Color, outlined: Bool) {
            var tilted = context
            let point = curve.point(x)
            tilted.translateBy(x: point.x, y: point.y)
            tilted.rotate(by: .radians(Double(atan(curve.slope(x)))))
            let rect = CGRect(x: -width / 2, y: -height / 2, width: width, height: height)
            if outlined {
                let stroke = max(2 * unit, 1)
                let inner = rect.insetBy(dx: stroke / 2, dy: stroke / 2)
                tilted.stroke(Path(roundedRect: inner, cornerRadius: radius), with: .color(color), lineWidth: stroke)
            } else {
                tilted.fill(Path(roundedRect: rect, cornerRadius: radius), with: .color(color))
            }
        }

        // Sehr viele Scheiben werden schmaler, damit die Mitte der Stange frei bleibt.
        let mass = style.grows ? LoadBarMath.mass(bend: bend) : 1
        let broad: CGFloat = style.grows ? 1.25 : 1
        let natural = plates.reduce(CGFloat(0)) { $0 + (LoadBarMath.width($1.kg) * broad + Self.gap) * unit }
        let room = size.width * 0.32
        let squeeze = natural > room ? room / natural : 1
        let total = natural * squeeze
        let thin = max(style.bar * unit, 1.25)
        let thick = thin * 1.75
        let inner = style.tail * unit + total + 7 * unit
        let leftCollar = margin + inner
        let rightCollar = size.width - margin - inner

        // Innen dünn, außen ab dem Anschlag die dickere Hülse.
        context.stroke(curve.path(from: leftCollar, to: rightCollar), with: .color(ink), lineWidth: thin)
        let sleeve = StrokeStyle(lineWidth: thick, lineCap: .round)
        context.stroke(curve.path(from: margin, to: leftCollar), with: .color(ink), style: sleeve)
        context.stroke(curve.path(from: rightCollar, to: size.width - margin), with: .color(ink), style: sleeve)

        let away = CGFloat(1 - min(max(seated, 0), 1.04))
        for side in [CGFloat(-1), CGFloat(1)] {
            let collar = side < 0 ? leftCollar : rightCollar
            if style.collars {
                block(at: collar, width: 6 * unit, height: 26 * unit, radius: 2 * unit, color: ink, outlined: false)
            }
            var x = collar + side * 7 * unit
            for plate in plates {
                let width = LoadBarMath.width(plate.kg) * broad * unit * squeeze
                let height = LoadBarMath.height(plate.kg) * tallest * mass
                let color: Color
                switch plate.tone {
                case .base: color = ink
                case .added: color = added
                case .open: color = open
                }
                let shift = plate.tone == .added ? side * away * 60 * unit : 0
                block(at: x + side * width / 2 + shift, width: width, height: height, radius: min(5 * unit, width / 2),
                      color: color, outlined: plate.tone == .open)
                x += side * (width + Self.gap * unit * squeeze)
            }
        }
    }
}
