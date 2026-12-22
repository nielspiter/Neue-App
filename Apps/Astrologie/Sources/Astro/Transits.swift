import Foundation

/// Tagesdeutung: Transite (laufende Planeten zum Geburtshoroskop). Texte kommen aus Textbausteinen auf dem Gerät.
public struct TransitHit: Equatable, Sendable {
    public var transiting: Body, natal: Body, kind: AspectKind
    /// Abstand zum genauen Winkel in Grad (um 12 Uhr; beim Mond 0, weil er an diesem Tag genau wird).
    public var exactness: Double
    public var weight: Double
    /// Sextil, Quadrat und Trigon gibt es je Umlauf zweimal: davor (false) und danach (true).
    public var isSecond = false
    /// Nur beim Mond: der Augenblick, in dem der Winkel genau ist.
    public var exactAt: Date?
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
            .map { a -> TransitHit in
                let tight = 1 - a.exactness / (a.kind.orb * 0.5)
                return TransitHit(transiting: a.a, natal: a.b, kind: a.kind, exactness: a.exactness,
                                  weight: speedWeight(a.a) * natalWeight(a.b) * (0.4 + 0.6 * tight),
                                  isSecond: a.kind.isDouble && Ephemeris.norm((now[a.a]?.longitude ?? 0) - (natal[a.b]?.longitude ?? 0)) > 180)
            }
            .sorted { $0.weight > $1.weight }
            .prefix(limit).map { $0 }
    }

    /// Alle Transite eines Kalendertags, vollständig: Der Mond (etwa 13° am Tag) zählt an dem Tag, an dem sein Winkel genau wird,
    /// alle anderen, wenn sie um 12 Uhr im Orbis stehen. Zuerst der Mond nach Uhrzeit, dann die übrigen nach Gewicht.
    public static func day(natal: [Body: EclipticPosition], start: Date, noon: Date, end: Date) -> [TransitHit] {
        moonHits(natal: natal, from: start, to: end) + today(natal: natal, at: noon, limit: .max).filter { $0.transiting != .moon }
    }

    /// Jeder Winkel des Mondes zum Geburtshoroskop, der zwischen `from` (eingeschlossen) und `to` (ausgeschlossen) genau wird.
    static func moonHits(natal: [Body: EclipticPosition], from: Date, to: Date) -> [TransitHit] {
        func moon(_ t: Double) -> Double {
            Ephemeris.position(of: .moon, jdUT: Ephemeris.julianDay(Date(timeIntervalSinceReferenceDate: t))).longitude
        }
        let first = from.timeIntervalSinceReferenceDate, last = to.timeIntervalSinceReferenceDate
        let begin = moon(first), sweep = Ephemeris.norm(moon(last) - begin)
        guard last > first, sweep > 0 else { return [] }
        var out: [TransitHit] = []
        for (body, position) in natal {
            for kind in AspectKind.allCases {
                for second in kind.isDouble ? [false, true] : [false] {
                    let target = Ephemeris.norm(position.longitude + (second ? 360 - kind.rawValue : kind.rawValue))
                    let ahead = Ephemeris.norm(target - begin)
                    guard ahead < sweep else { continue }
                    // Der Mond läuft fast gleichmäßig: Drei Schritte genügen für wenige Sekunden.
                    var t = first + ahead / sweep * (last - first)
                    for _ in 0..<3 {
                        var off = Ephemeris.norm(target - moon(t))
                        if off > 180 { off -= 360 }
                        t = min(last, max(first, t + off / sweep * (last - first)))
                    }
                    out.append(TransitHit(transiting: .moon, natal: body, kind: kind, exactness: 0, weight: speedWeight(.moon) * natalWeight(body),
                                          isSecond: second, exactAt: Date(timeIntervalSinceReferenceDate: t)))
                }
            }
        }
        return out.sorted { ($0.exactAt ?? from, $0.natal.rawValue) < ($1.exactAt ?? from, $1.natal.rawValue) }
    }

    /// Wie lange ein Transit wirkt: vom Eintritt in den Orbis bis zum Austritt (auf etwa ein Hundertstel der Schrittweite genau).
    /// Sucht höchstens 400 Schritte in jede Richtung; nil, wenn der Transit zum Zeitpunkt gar nicht gilt.
    public static func window(_ hit: TransitHit, natal: [Body: EclipticPosition], at date: Date) -> DateInterval? {
        guard let target = natal[hit.natal]?.longitude else { return nil }
        let orb = hit.kind.orb * 0.5
        func active(_ t: Double) -> Bool {
            let p = Ephemeris.position(of: hit.transiting, jdUT: Ephemeris.julianDay(Date(timeIntervalSinceReferenceDate: t)))
            return abs(Aspects.separation(p.longitude, target) - hit.kind.rawValue) <= orb
        }
        let step: Double
        switch hit.transiting {
        case .moon: step = 1800
        case .sun, .mercury, .venus, .mars, .node: step = 6 * 3600
        case .jupiter, .saturn: step = 24 * 3600
        case .uranus, .neptune, .pluto: step = 5 * 24 * 3600
        }
        let now = date.timeIntervalSinceReferenceDate
        guard active(now) else { return nil }
        func edge(_ direction: Double) -> Double {
            var inside = now
            for _ in 0..<400 {
                let next = inside + direction * step
                if active(next) { inside = next; continue }
                var outside = next
                for _ in 0..<7 {
                    let mid = (inside + outside) / 2
                    if active(mid) { inside = mid } else { outside = mid }
                }
                return inside
            }
            return inside
        }
        return DateInterval(start: Date(timeIntervalSinceReferenceDate: edge(-1)), end: Date(timeIntervalSinceReferenceDate: edge(1)))
    }
}
