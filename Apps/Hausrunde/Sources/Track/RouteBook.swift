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

    /// Abschnitte heute gegen Bestzeit: je Abschnitt (Dauer heute, Dauer Bestzeit) in ganzen Sekunden. Letzter Teilabschnitt eingeschlossen; er wird
    /// immer mit der Bestzeit auf derselben Strecke verglichen (400 m gegen 400 m, nicht gegen einen ganzen Kilometer).
    ///
    /// Gerundet wird die Zwischenzeit, nicht der einzelne Abschnitt: So ergeben die Zeilen zusammen genau die Zeit, die groß darüber steht.
    /// `total`: die Gesamtzeit dieses Laufs. Die Uhr läuft ab „Start“, der erste Ort kommt oft erst Sekunden später: Diese Zeit gehört bei beiden Läufen in den
    /// ersten Abschnitt, und die Zeilen ergeben genau `total`.
    /// Verglichen wird am selben Ort (`headStart`): Kam das GPS bei einem der beiden später, beginnt sein erster gemessener Kilometer weiter vorn. Ist der
    /// Startort nicht sicher, hat der erste Abschnitt keinen Vergleich.
    /// `bestTotal`: die Gesamtzeit der Bestzeit, nur wenn beide ganze Läufe sind. Dann endet auch sie genau am Ziel. Misst das GPS beide verschieden lang,
    /// verteilt sich der Unterschied über den Weg, statt ganz im letzten Stück zu stecken.
    static func compareSplits(today: [GeoPoint], best: [GeoPoint], every meters: Double, total: TimeInterval? = nil,
                              bestTotal: TimeInterval? = nil) -> [(today: TimeInterval, best: TimeInterval?)] {
        let a = splitsWithRest(today, every: meters)
        guard !a.isEmpty else { return [] }
        let whole = RouteMath.splits(today, every: meters).count, length = RouteMath.length(today)
        let rest = length - Double(whole) * meters
        // Zwischenzeit am Ende jedes Abschnitts.
        var marks: [TimeInterval] = [], sum = total == nil ? 0 : today.first?.time ?? 0
        for split in a {
            sum += split
            marks.append(sum.rounded())
        }
        // Nie vor der Zwischenzeit davor (übernommene Trainings, deren Dauer kürzer ist als ihre Spur).
        if let total { marks[marks.count - 1] = max(total.rounded(), marks.count > 1 ? marks[marks.count - 2] : 0) }

        // Strecke bis zu jedem Punkt der Bestzeit, nur einmal gerechnet (die Auswertung zeichnet beim Ziehen laufend neu).
        var reached = [0.0]
        reached.reserveCapacity(best.count)
        for i in best.indices.dropFirst() { reached.append(reached[i - 1] + best[i - 1].step(to: best[i])) }
        let far = reached[reached.count - 1], start = total == nil ? best.first?.time ?? 0 : 0
        let head = total == nil ? HeadStart() : headStart(today: today, best: best)
        let scale = bestTotal != nil && length > 0 && far > max(0, head.meters) ? (far - head.meters) / length : 1
        return a.indices.map { i in
            let mine = marks[i] - (i == 0 ? 0 : marks[i - 1])
            if i == 0, a.count > 1, !head.isSure { return (today: mine, best: nil) }
            // Orte auf der Spur der Bestzeit. Der erste Abschnitt beginnt für beide mit „Start“.
            let from = i == 0 ? 0 : Double(i) * meters * scale + head.meters
            let wanted = (Double(i) * meters + (i < whole ? meters : rest)) * scale + head.meters - from
            // Die Bestzeit-Spur kann durch das GPS etwas früher enden: dann auf die volle Teilstrecke gerechnet.
            let covered = min(wanted, far - from)
            guard wanted > 1, covered >= wanted * 0.5 else { return (today: mine, best: nil) }
            let begin = i == 0 ? 0 : time(at: from, in: best, reached: reached) - start
            var end = begin + (time(at: from + covered, in: best, reached: reached) - start - begin) / covered * wanted
            if let bestTotal, i == a.count - 1 { end = bestTotal }
            return (today: mine, best: end.rounded() - begin.rounded())
        }
    }

    /// Wo die Spur eines Laufs auf der Spur der Bestzeit beginnt.
    struct HeadStart: Equatable {
        /// So viele Meter weiter vorn liegt der erste Ort von heute (negativ: weiter hinten).
        var meters = 0.0
        /// false: Das GPS kam spät, und beide liefen wohl nicht am selben Ort los. Dann weiß niemand, wie viel Weg vor dem ersten Ort lag.
        var isSure = true
    }

    /// Bis zu so vielen Sekunden ohne GPS gilt der Startort als bekannt.
    static let lateStart = 5.0

    /// Die Uhr läuft ab „Start“, der erste Ort kommt oft später. Wer dabei schon läuft, beginnt seine Spur weiter vorn; wer steht, nicht. Das zeigt der
    /// Vergleich der ersten Orte, aber nur so viel, wie sich vor dem ersten Ort laufen ließ. Alles darüber heißt: woanders gestartet, dann zählt die Strecke.
    static func headStart(today: [GeoPoint], best: [GeoPoint]) -> HeadStart {
        guard let a = today.first, let b = best.first, let end = today.last, let bestEnd = best.last, max(a.time, b.time) >= 1 else { return HeadStart() }
        let length = RouteMath.length(today), other = RouteMath.length(best)
        // So weit kam jeder höchstens, bevor es einen Ort gab (ein Viertel schneller als im Schnitt).
        let mine = 1.25 * RouteMath.unseen(today, length: length), theirs = 1.25 * RouteMath.unseen(best, length: other)
        func within(_ way: Double) -> Double { min(mine, max(-theirs, way)) }
        let limit = min(max(mine, theirs) + 150, length / 3, other / 3)
        let ahead = RouteMath.foot(of: a, on: best, within: limit), behind = RouteMath.foot(of: b, on: today, within: limit)
        var way = ahead.along - behind.along
        // Wenige Sekunden: Der erste Ort ist oft ungenauer als der Weg davor lang, und falsch werden können nur diese Sekunden.
        guard max(a.time, b.time) > lateStart else { return HeadStart(meters: within(way)) }
        var isSure = abs(way - within(way)) <= 18 && (way >= 0 ? ahead.beside : behind.beside) <= RouteFit.corridor
        // Ein Rundweg endet, wo er begann: Liegen die Ziele auseinander, lagen wohl auch die Starts auseinander, und zwar um dasselbe Stück.
        if a.distance(to: end) <= 75 + mine, b.distance(to: bestEnd) <= 75 + theirs, end.distance(to: bestEnd) > 30 {
            isSure = false
            way += RouteMath.foot(of: end, on: RouteMath.reversed(best), within: limit).along - RouteMath.foot(of: bestEnd, on: RouteMath.reversed(today), within: limit).along
        }
        return HeadStart(meters: within(way), isSure: isSure)
    }

    /// So viele Abschnitte vom Start an liegen auf demselben Weg wie die Bestzeit. Nach einer Abkürzung oder einem Umweg liegt „Kilometer 5“
    /// woanders, ein Vergleich wäre dort falsch.
    static func sharedSplits(today: [GeoPoint], best: [GeoPoint], every meters: Double) -> Int {
        var shared = 0
        while let a = RouteMath.point(at: Double(shared + 1) * meters, on: today), let b = RouteMath.point(at: Double(shared + 1) * meters, on: best),
              a.distance(to: b) <= RouteMatcher.endpointTolerance { shared += 1 }
        return shared
    }

    /// Farbe je Punkt der Referenz: die Wertung des Kilometers, in dem der Lauf dort war. `reversed`: Er lief der Referenz entgegen, dann
    /// zählen seine Kilometer von ihrem Ende. `scale`: Referenz geteilt durch gemessene Länge des Laufs.
    static func verdicts<Mark>(_ sections: [Mark], along shape: [GeoPoint], reversed: Bool, scale: Double, every meters: Double) -> [Mark] {
        guard let last = sections.last, shape.count > 1 else { return [] }
        let index = splitIndex(reversed ? RouteMath.reversed(shape) : shape, every: meters * scale)
        let run = index.map { $0 < sections.count ? sections[$0] : last }
        guard reversed else { return run }
        // Ein Eintrag gilt für das Wegstück ab seinem Punkt; rückwärts ist das Stück ab Punkt i das vor dem gespiegelten Punkt.
        return shape.indices.map { run[max(0, shape.count - 2 - $0)] }
    }

    /// Zeit (s seit dem Start), zu der eine Spur `meters` Meter zurückgelegt hatte; `reached` = Strecke bis zu jedem Punkt.
    private static func time(at meters: Double, in pts: [GeoPoint], reached: [Double]) -> TimeInterval {
        guard let first = pts.first, let last = pts.last else { return 0 }
        guard meters > 0 else { return first.time }
        // Erster Punkt, an dem die Strecke erreicht ist (halbierende Suche).
        var low = 1, high = pts.count
        while low < high {
            let mid = (low + high) / 2
            if reached[mid] < meters { low = mid + 1 } else { high = mid }
        }
        guard low < pts.count else { return last.time }
        let seg = reached[low] - reached[low - 1]
        guard seg > 0 else { return pts[low].time }
        return pts[low - 1].time + (pts[low].time - pts[low - 1].time) * (meters - reached[low - 1]) / seg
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
