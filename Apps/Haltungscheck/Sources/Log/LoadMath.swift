import SwiftUI

/// Eine Scheibe der echten Beladung von heute. Orange ist jede Scheibe, die beim letzten Mal nicht auf der Stange lag, und immer ganz.
struct LoadPlate: Equatable {
    /// Aufdruck in der gewählten Einheit: 20 kg oder 45 lb.
    var weight: Double
    /// Gleich große kg-Scheibe; sie bestimmt Durchmesser und Dicke im Bild.
    var size: Double
    /// 1, wenn die Scheibe heute neu ist, sonst 0.
    var fresh: Double

    init(_ weight: Double, size: Double? = nil, fresh: Double = 0) {
        self.weight = weight
        self.size = size ?? weight
        self.fresh = fresh
    }
}

/// Rechnung hinter dem Zeichen von Setfolio. Gezeichnet wird, was heute wirklich auf der Stange liegt: immer die größte
/// Scheibe zuerst, bei 20 kg beginnend, wie man im Studio lädt.
enum LoadBarMath {
    /// Übliche Scheiben. 25er fehlen bewusst: In den meisten Studios ist 20 die größte, und das Bild muss zum Regal passen.
    static let sizes: [Double] = [20, 15, 10, 5, 2.5, 1.25]
    /// Mehr Scheiben je Seite passen auf keine Hülse. Neun braucht schon 277,5 kg: 6 × 20, 5, 2,5 und 1,25.
    static let mostPlates = 9

    /// Gewicht einer Seite in Scheiben, schwerste zuerst.
    static func split(_ perSide: Double, sizes: [Double] = LoadBarMath.sizes) -> [Double] {
        var left = perSide
        var result: [Double] = []
        for size in sizes where size > 0 {
            while left + 0.006 >= size, result.count < mostPlates {
                result.append(size)
                left -= size
            }
        }
        return result
    }

    /// Scheiben je Seite für `load`, innen die schwerste. Orange ist eine Scheibe, die beim letzten Mal nicht auf der Stange lag; gleiche
    /// Scheiben zählen gegeneinander auf. Bei gleich viel oder weniger Gewicht ist nichts orange. Lässt sich der Unterschied nicht
    /// laden (1 kg mehr), kommt keine erfundene Scheibe dazu.
    static func plates(load: Double, previous: Double?, bar: Double, sizes: [Double] = LoadBarMath.sizes,
                       look: (Double) -> Double = { $0 }) -> [LoadPlate] {
        guard load > 0 else { return [] }
        let today = split(max(0, load - bar) / 2, sizes: sizes)
        guard let previous, load > previous + 0.01 else { return today.map { LoadPlate($0, size: look($0)) } }
        var before = split(max(0, previous - bar) / 2, sizes: sizes)
        return today.map { size in
            if let index = before.firstIndex(of: size) {
                before.remove(at: index)
                return LoadPlate(size, size: look(size))
            }
            return LoadPlate(size, size: look(size), fresh: 1)
        }
    }

    /// Anteil von `load`, der über `previous` liegt, für Geräte mit einem einzigen Gewicht (Kurzhantel, Kettlebell).
    static func share(load: Double, previous: Double?) -> Double {
        guard load > 0, let previous, load > previous + 0.01 else { return 0 }
        return (load - max(previous, 0)) / load
    }

    /// Wie weit sich die gehobene Stange biegt: Die leere ist gerade, ab 120 kg ist es das volle Maß.
    static func bend(kg: Double) -> Double {
        min(max(kg - 20, 0) / 100, 1)
    }

    /// Durchmesser einer Scheibe in Millimetern.
    static func diameter(_ size: Double) -> CGFloat {
        switch size {
        case 20...: return 450
        case 15..<20: return 400
        case 10..<15: return 325
        case 5..<10: return 230
        case 2.5..<5: return 190
        default: return 160
        }
    }

    /// Dicke einer Scheibe in Millimetern.
    static func width(_ size: Double) -> CGFloat {
        switch size {
        case 20...: return 52
        case 15..<20: return 46
        case 10..<15: return 38
        case 5..<10: return 32
        case 2.5..<5: return 26
        default: return 20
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

/// Womit eine Übung gemacht wird, so wie es im Bild steht. Eine Langhantel sieht man nur, wo auch eine bewegt wird.
enum Gear: Equatable {
    /// Langhantel und SZ-Stange mit ihren Scheiben.
    case barbell
    case dumbbell
    case kettlebell
    /// Gewichtsblock an Maschine und Kabelzug.
    case stack
    /// Zusatzgewicht am Körper: Scheiben am Gurt.
    case pin
    /// Sonstiges Gerät mit Gewicht: eine Scheibe ohne Zahl, weil die Beladung unbekannt ist.
    case disc
    /// Übungen mit dem eigenen Körper.
    case mat
    /// Ausdauer.
    case watch

    static func of(_ lift: Lift, kg: Double?) -> Gear {
        if lift.muscle == .cardio { return .watch }
        let isLoaded = (kg ?? 0) > 0
        switch lift.equipment {
        case .barbell, .ezBar: return .barbell
        case .dumbbell: return .dumbbell
        case .kettlebell: return .kettlebell
        case .machine, .cable: return .stack
        case .bodyweight: return isLoaded ? .pin : .mat
        case .other: return isLoaded ? .disc : .mat
        }
    }
}

/// Gewichtsblock: Schritt der Platten und wie viele davon der Stift hebt.
enum StackMath {
    static let plates = 10

    static func step(_ kg: Double) -> Double { kg > 100 ? 20 : kg > 50 ? 10 : 5 }

    /// Gehobene Platten, von 1 bis 9: Eine bleibt immer liegen, sonst sähe man den Block nicht.
    static func raised(_ kg: Double) -> Int {
        min(plates - 1, max(1, Int((kg / step(kg) - 0.000001).rounded(.up))))
    }

    /// Oranger Teil in Platten. Ein kleiner Zuwachs bleibt sichtbar (mindestens ein Drittel einer Platte).
    static func fresh(_ kg: Double, previous: Double?) -> Double {
        guard kg > 0, let previous, kg > previous + 0.01 else { return 0 }
        return min(max((kg - max(previous, 0)) / step(kg), 0.35), Double(raised(kg)))
    }
}
