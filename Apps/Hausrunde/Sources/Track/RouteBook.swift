import Foundation

/// Ergebnis der Hausrunden-Erkennung nach einer Einheit.
enum RouteMatch: Equatable {
    /// Passt zu einer bestehenden Hausrunde.
    case route(UUID)
    /// Passt zu einer früheren Einheit ohne Runde: daraus wird eine neue Hausrunde.
    case newRoute(partner: UUID)
    /// Neue Strecke.
    case none
}

/// Hausrunden-Logik ohne Speicher (auf dem Gerät, testbar).
enum RouteBook {
    struct RouteRef {
        var id: UUID
        var sport: Sport
        var shape: [GeoPoint]
    }

    struct TrackRef {
        var id: UUID
        var sport: Sport
        var points: [GeoPoint]
    }

    /// Ordnet eine neue Spur zu: zuerst bestehende Runden, dann frühere Einheiten ohne Runde (neueste zuerst).
    static func classify(points: [GeoPoint], sport: Sport, routes: [RouteRef], loose: [TrackRef]) -> RouteMatch {
        guard RouteMath.length(points) > 300 else { return .none }
        for r in routes where r.sport == sport && RouteMatcher.isSameRoute(points, r.shape) {
            return .route(r.id)
        }
        for t in loose where t.sport == sport && RouteMatcher.isSameRoute(points, t.points) {
            return .newRoute(partner: t.id)
        }
        return .none
    }

    /// Bezugsspur für eine neue Runde: alle 25 m ein Punkt, Zeiten bleiben erhalten.
    static func shape(of points: [GeoPoint]) -> [GeoPoint] {
        RouteMath.resample(points, every: 25)
    }

    /// Erkennung während der Aufzeichnung: liegt der bisherige Weg (≥ 400 m) auf dem Anfang einer Runde?
    /// Start ≤ 150 m entfernt und ≥ 90 % der Punkte im 60-m-Band um die Runde.
    static func liveMatch(sofar: [GeoPoint], shape: [GeoPoint]) -> Bool {
        guard let first = sofar.first, let start = shape.first, shape.count > 1 else { return false }
        guard first.distance(to: start) <= RouteMatcher.endpointTolerance else { return false }
        let done = RouteMath.length(sofar)
        guard done >= 400 else { return false }
        // Nur den Anfang der Runde vergleichen (bisherige Strecke + 20 %).
        var prefix: [GeoPoint] = [shape[0]]
        var dist = 0.0
        for i in 1..<shape.count {
            dist += shape[i - 1].step(to: shape[i])
            prefix.append(shape[i])
            if dist > done * 1.2 + 100 { break }
        }
        let mine = RouteMath.resample(sofar, every: 25)
        return RouteMatcher.share(mine, near: prefix) >= RouteMatcher.requiredShare
    }

    /// Bestleistung über eine Teilstrecke (z. B. 5000 m): schnellste zusammenhängende Strecke dieser Länge in Sekunden.
    /// Nie über eine Unterbrechung hinweg: Zwei schnelle Stücke mit einer Pause dazwischen sind keine Bestleistung.
    static func bestEffort(_ pts: [GeoPoint], meters: Double) -> TimeInterval? {
        var parts: [[GeoPoint]] = [[]]
        for p in pts {
            if p.gap == true { parts.append([]) }
            parts[parts.count - 1].append(p)
        }
        return parts.compactMap { bestEffortInOnePiece($0, meters: meters) }.min()
    }

    private static func bestEffortInOnePiece(_ pts: [GeoPoint], meters: Double) -> TimeInterval? {
        guard pts.count > 1, meters > 0 else { return nil }
        var cum = [0.0]
        cum.reserveCapacity(pts.count)
        for i in 1..<pts.count { cum.append(cum[i - 1] + pts[i - 1].distance(to: pts[i])) }
        guard let total = cum.last, total >= meters - 0.5 else { return nil }
        var best: TimeInterval?
        var i = 0
        for j in 1..<pts.count where cum[j] >= meters - 0.5 {
            // Anfangspunkt so weit vorschieben, wie die Strecke noch reicht.
            while i + 1 < j && cum[j] - cum[i + 1] >= meters { i += 1 }
            // Zeit am genauen Anfang (zwischen i und i+1) einschätzen.
            let startDist = max(0, cum[j] - meters)
            let seg = cum[i + 1] - cum[i]
            let f = seg > 0 ? min(max((startDist - cum[i]) / seg, 0), 1) : 0
            let tStart = pts[i].time + (pts[i + 1].time - pts[i].time) * f
            let t = pts[j].time - tStart
            if t > 0, best == nil || t < best! { best = t }
        }
        return best
    }

    /// Anstieg in Metern: nur Änderungen ab 3 m zählen (glättet GPS-Rauschen).
    static func ascent(_ pts: [GeoPoint]) -> Double {
        var total = 0.0
        var anchor: Double?
        for p in pts {
            if p.gap == true { anchor = nil }
            guard let alt = p.altitude else { continue }
            guard let a = anchor else { anchor = alt; continue }
            if alt - a >= 3 { total += alt - a; anchor = alt } else if a - alt >= 3 { anchor = alt }
        }
        return total
    }

    /// Höhenprofil: (Strecke in m, Höhe in m), höchstens `samples` Punkte.
    static func elevationProfile(_ pts: [GeoPoint], samples: Int = 80) -> [(meters: Double, altitude: Double)] {
        var out: [(Double, Double)] = []
        var dist = 0.0
        for (i, p) in pts.enumerated() {
            if i > 0 { dist += pts[i - 1].step(to: p) }
            if let a = p.altitude { out.append((dist, a)) }
        }
        guard out.count > samples, samples > 1 else { return out.map { (meters: $0.0, altitude: $0.1) } }
        let step = Double(out.count - 1) / Double(samples - 1)
        return (0..<samples).map { k in
            let v = out[Int((Double(k) * step).rounded())]
            return (meters: v.0, altitude: v.1)
        }
    }

    /// Abschnitte heute gegen Bestzeit: je Abschnitt (Dauer heute, Dauer Bestzeit). Letzter Teilabschnitt eingeschlossen.
    static func compareSplits(today: [GeoPoint], best: [GeoPoint], every meters: Double) -> [(today: TimeInterval, best: TimeInterval?)] {
        let a = splitsWithRest(today, every: meters)
        let b = splitsWithRest(best, every: meters)
        var out: [(today: TimeInterval, best: TimeInterval?)] = []
        for i in 0..<a.count {
            out.append((today: a[i], best: i < b.count ? b[i] : nil))
        }
        return out
    }

    /// Wie `RouteMath.splits`, plus die Restzeit nach dem letzten vollen Abschnitt.
    static func splitsWithRest(_ pts: [GeoPoint], every meters: Double) -> [TimeInterval] {
        var s = RouteMath.splits(pts, every: meters)
        guard let last = pts.last else { return s }
        let used = s.reduce(0, +)
        let rest = last.time - (pts.first?.time ?? 0) - used
        if rest > 1 { s.append(rest) }
        return s
    }

    /// Zu welchem Abschnitt (0 = erster) das Wegstück ab jedem Punkt gehört, für die Farben auf der Runde.
    static func splitIndex(_ pts: [GeoPoint], every meters: Double) -> [Int] {
        var dist = 0.0
        return pts.indices.map { i in
            if i > 0 { dist += pts[i - 1].step(to: pts[i]) }
            return Int((dist + 0.5) / meters)
        }
    }

    /// Länge des letzten, unvollständigen Abschnitts in Metern (für die Zeile „0,4“).
    static func restMeters(_ pts: [GeoPoint], every meters: Double) -> Double {
        let total = RouteMath.length(pts)
        return total - floor(total / meters) * meters
    }

    /// Strecke (m), die eine Spur nach `time` Sekunden zurückgelegt hatte (für „Bestzeit-Ich“).
    static func distance(at time: TimeInterval, in pts: [GeoPoint]) -> Double {
        guard pts.count > 1 else { return 0 }
        var dist = 0.0
        for i in 1..<pts.count {
            let seg = pts[i - 1].step(to: pts[i])
            if pts[i].time >= time {
                let span = pts[i].time - pts[i - 1].time
                let f = span > 0 ? max(0, min(1, (time - pts[i - 1].time) / span)) : 1
                return dist + seg * f
            }
            dist += seg
        }
        return dist
    }
}
