import Foundation

/// Tagesdeutung: stärkste Transite (laufende Planeten zum Geburtshoroskop). Texte kommen aus Textbausteinen
/// (Localizable: transit.<planet>.<aspekt>.<geburtsplanet>.*), nicht vom Server.
public struct TransitHit: Equatable, Sendable {
    public var transiting: Body, natal: Body, kind: AspectKind
    public var exactness: Double
    public var weight: Double
}

public enum Transits {
    /// Gewicht: langsame Planeten und persönliche Geburtspunkte zählen mehr, genaue Winkel mehr.
    static func speedWeight(_ b: Body) -> Double {
        switch b {
        case .moon: return 0.6
        case .sun, .mercury, .venus: return 1.0
        case .mars: return 1.3
        case .jupiter, .saturn: return 1.8
        case .uranus, .neptune, .pluto: return 2.0
        case .node: return 0.8
        }
    }
    static func natalWeight(_ b: Body) -> Double {
        switch b {
        case .sun, .moon: return 1.5
        case .mercury, .venus, .mars: return 1.2
        case .node: return 0.5
        default: return 0.8
        }
    }

    public static func today(natal: [Body: EclipticPosition], at date: Date, limit: Int = 5) -> [TransitHit] {
        let now = Ephemeris.positions(at: date)
        return Aspects.between(now, natal, orbFactor: 0.5)
            .filter { $0.a != .node }
            .map { a in
                let tight = 1 - a.exactness / (a.kind.orb * 0.5)
                return TransitHit(transiting: a.a, natal: a.b, kind: a.kind, exactness: a.exactness,
                                  weight: speedWeight(a.a) * natalWeight(a.b) * (0.4 + 0.6 * tight))
            }
            .sorted { $0.weight > $1.weight }
            .prefix(limit).map { $0 }
    }

    /// Ton des Tages: harmonisch (Trigon/Sextil) gegen fordernd (Quadrat/Opposition); Konjunktion neutral.
    public static func tone(_ hits: [TransitHit]) -> Double {
        var s = 0.0, w = 0.0
        for h in hits {
            let v: Double
            switch h.kind { case .trine, .sextile: v = 1; case .square, .opposition: v = -1; case .conjunction: v = 0 }
            s += v * h.weight; w += h.weight
        }
        return w > 0 ? s / w : 0
    }
}
