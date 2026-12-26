import Foundation

/// Ein GPS-Punkt einer Aufzeichnung (nur auf dem Gerät gespeichert).
struct GeoPoint: Codable, Hashable {
    var lat: Double
    var lon: Double
    var time: TimeInterval   // Sekunden seit Start der Einheit
    var altitude: Double?
    /// Erster Punkt nach einer Unterbrechung (Pause, App beendet): Der Weg dorthin wurde nicht aufgezeichnet und zählt nicht.
    var gap: Bool?

    init(lat: Double, lon: Double, time: TimeInterval = 0, altitude: Double? = nil, gap: Bool? = nil) {
        self.lat = lat; self.lon = lon; self.time = time; self.altitude = altitude; self.gap = gap
    }

    /// Aufgezeichneter Weg bis zum nächsten Punkt der Spur: 0 über eine Unterbrechung hinweg.
    func step(to next: GeoPoint) -> Double { next.gap == true ? 0 : distance(to: next) }

    /// Abstand in Metern (Haversine).
    func distance(to other: GeoPoint) -> Double {
        let r = 6_371_000.0
        let dLat = (other.lat - lat) * .pi / 180
        let dLon = (other.lon - lon) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat * .pi / 180) * cos(other.lat * .pi / 180) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * r * atan2(sqrt(a), sqrt(1 - a))
    }
}

enum RouteMath {
    /// Gesamtlänge einer Spur in Metern.
    static func length(_ pts: [GeoPoint]) -> Double {
        guard pts.count > 1 else { return 0 }
        var sum = 0.0
        for i in 1..<pts.count { sum += pts[i - 1].step(to: pts[i]) }
        return sum
    }

    /// So viele Meter lief jemand ungefähr (Schnitt des Laufs), bevor das GPS den ersten Ort hatte: Die Uhr lief schon.
    static func unseen(_ pts: [GeoPoint], length: Double? = nil) -> Double {
        guard let first = pts.first, let last = pts.last, first.time > 0, last.time > first.time else { return 0 }
        return first.time * (length ?? RouteMath.length(pts)) / (last.time - first.time)
    }

    /// Der Ort auf den ersten `limit` Metern der Spur, der `p` am nächsten liegt: Weg bis dorthin und Abstand zu ihm.
    static func foot(of p: GeoPoint, on pts: [GeoPoint], within limit: Double) -> (along: Double, beside: Double) {
        guard let first = pts.first else { return (along: 0, beside: .infinity) }
        var best = (along: 0.0, beside: first.distance(to: p)), passed = 0.0
        for i in pts.indices.dropFirst() where pts[i].gap != true {
            if passed > limit { break }
            let way = Step(from: pts[i - 1], to: pts[i]), long = way.length
            guard long > 0 else { continue }
            let to = Step(from: pts[i - 1], to: p), share = min(1, max(0, to.along(way) / (long * long)))
            let beside = hypot(to.x - way.x * share, to.y - way.y * share)
            if beside < best.beside { best = (along: passed + share * long, beside: beside) }
            passed += long
        }
        return best
    }

    /// Ort nach `meters` Metern auf der Spur (der nächste aufgezeichnete Punkt); nil hinter dem Ende.
    static func point(at meters: Double, on pts: [GeoPoint]) -> GeoPoint? {
        guard let first = pts.first else { return nil }
        guard meters > 0 else { return first }
        var sum = 0.0
        for i in 1..<pts.count {
            sum += pts[i - 1].step(to: pts[i])
            if sum >= meters { return pts[i] }
        }
        return nil
    }

    /// Punkte in gleichmäßigen Abständen (Meter) entlang der Spur.
    static func resample(_ pts: [GeoPoint], every step: Double) -> [GeoPoint] {
        guard pts.count > 1, step > 0 else { return pts }
        var out = [pts[0]]
        var carry = 0.0
        for i in 1..<pts.count {
            let a = pts[i - 1], b = pts[i]
            if b.gap == true {
                // Auch der letzte Ort vor der Pause: Sonst sähe die Lücke bis zu 25 m größer aus, als sie war.
                if let last = out.last, last.distance(to: a) > 0 { out.append(a) }
                out.append(b)
                carry = 0
                continue
            }
            let seg = a.distance(to: b)
            guard seg > 0 else { continue }
            var pos = step - carry
            while pos <= seg {
                let f = pos / seg
                out.append(GeoPoint(lat: a.lat + (b.lat - a.lat) * f,
                                    lon: a.lon + (b.lon - a.lon) * f,
                                    time: a.time + (b.time - a.time) * f))
                pos += step
            }
            carry = seg - (pos - step)
        }
        if let last = pts.last, out.last != last { out.append(last) }
        return out
    }

    /// Dieselbe Spur vom Ziel zum Start. Eine Unterbrechung bleibt an ihrem Wegstück.
    static func reversed(_ pts: [GeoPoint]) -> [GeoPoint] {
        var out = Array(pts.reversed())
        for i in out.indices { out[i].gap = i == 0 ? nil : pts[pts.count - i].gap }
        return out
    }

    /// Kilometer-Abschnitte: Dauer in Sekunden je volle Teilstrecke (z. B. 1000 m).
    static func splits(_ pts: [GeoPoint], every meters: Double = 1000) -> [TimeInterval] {
        guard pts.count > 1 else { return [] }
        var result: [TimeInterval] = []
        var dist = 0.0, mark = meters, lastTime = pts[0].time
        for i in 1..<pts.count {
            let a = pts[i - 1], b = pts[i]
            let seg = a.step(to: b)
            // 0,5 m Toleranz gegen Rundungsfehler (sonst fehlt der letzte volle Abschnitt).
            while seg > 0 && dist + seg >= mark - 0.5 {
                let f = min(1, (mark - dist) / seg)
                let t = a.time + (b.time - a.time) * f
                result.append(t - lastTime)
                lastTime = t
                mark += meters
            }
            dist += seg
        }
        return result
    }

    /// Abstand zweier Zeiten aus den angezeigten Sekunden: 40:19 gegen 39:43 sind +36 s, nie +35 s.
    static func shownGap(_ time: TimeInterval, _ best: TimeInterval) -> TimeInterval { time.rounded() - best.rounded() }

    /// Tempo als „m:ss“ je Kilometer (Lauf) – nil, wenn keine Strecke.
    static func paceText(seconds: TimeInterval, meters: Double, per unit: Double = 1000) -> String? {
        guard meters > 0, seconds > 0 else { return nil }
        let s = Int((seconds / meters * unit).rounded())
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    /// Dauer als „h:mm:ss“ oder „m:ss“.
    static func durationText(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds.rounded()))
        if s >= 3600 { return String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60) }
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

/// Erkennt, ob zwei Spuren dieselbe Hausrunde sind (alles auf dem Gerät).
/// Regeln: Start und Ende je ≤ 150 m entfernt, Länge ±10 %, und ≥ 90 % der Punkte
/// (alle 25 m) liegen ≤ 60 m an der anderen Spur – in beide Richtungen geprüft.
enum RouteMatcher {
    static let endpointTolerance = 150.0
    static let lengthTolerance = 0.10
    static let corridor = 60.0
    static let requiredShare = 0.90

    static func isSameRoute(_ a: [GeoPoint], _ b: [GeoPoint]) -> Bool {
        guard a.count > 1, b.count > 1 else { return false }
        let la = RouteMath.length(a), lb = RouteMath.length(b)
        guard la > 300, lb > 300 else { return false }
        guard abs(la - lb) / max(la, lb) <= lengthTolerance else { return false }
        guard a[0].distance(to: b[0]) <= endpointTolerance,
              a[a.count - 1].distance(to: b[b.count - 1]) <= endpointTolerance else { return false }
        let ra = RouteMath.resample(a, every: 25)
        let rb = RouteMath.resample(b, every: 25)
        return share(ra, near: rb) >= requiredShare && share(rb, near: ra) >= requiredShare
    }

    enum Direction { case same, reversed }

    /// In welcher Reihenfolge ein Lauf an den Orten der anderen Spur vorbeikam: Verglichen wird an 39 Stellen, vorwärts und rückwärts.
    /// nil: weder noch, zum Beispiel eine Acht mit vertauschten Schleifen. Dann liegt „Kilometer 2“ woanders, und nichts lässt sich je Kilometer vergleichen.
    static func direction(_ run: [GeoPoint], _ other: [GeoPoint]) -> Direction? {
        let mine = RouteMath.length(run), length = RouteMath.length(other)
        guard mine > 0, length > 0 else { return .same }
        let parts = (1..<40).map { Double($0) / 40 }
        let a = places(on: run, at: parts.map { $0 * mine }), b = places(on: other, at: parts.map { $0 * length })
        let ahead = mean(a, b), back = mean(a, b.reversed())
        guard min(ahead, back) <= max(min(endpointTolerance, 0.08 * length), 0.04 * length) else { return nil }
        // Hin und zurück auf demselben Weg passt beides; dann zählt die Richtung der Aufzeichnung.
        return back + min(corridor, 0.03 * length) < ahead ? .reversed : .same
    }

    static func isReversed(_ run: [GeoPoint], _ other: [GeoPoint]) -> Bool { direction(run, other) == .reversed }

    /// Unterwegs: Wird die Runde gerade andersherum gelaufen? Es zählt die Stelle, an der der bisherige Weg am weitesten daneben läge. So fällt
    /// es auch auf, wenn Hin- und Rückweg ein langes Stück gemeinsam haben, und auf halber Strecke kippt es nicht.
    static func startsReversed(_ track: [GeoPoint], _ shape: [GeoPoint]) -> Bool {
        let total = RouteMath.length(shape), done = min(RouteMath.length(track), total)
        guard done > 0 else { return false }
        let count = max(2, Int(done / 50))
        let meters = (1...count).map { done * Double($0) / Double(count) }
        let mine = places(on: track, at: meters), ahead = places(on: shape, at: meters)
        let back = Array(places(on: shape, at: meters.reversed().map { total - $0 }).reversed())
        return farthest(mine, back) + corridor < farthest(mine, ahead)
    }

    /// Die Orte nach diesen Strecken (aufsteigend), in einem Durchgang; hinter dem Ende der letzte.
    private static func places(on pts: [GeoPoint], at meters: [Double]) -> [GeoPoint] {
        var out: [GeoPoint] = []
        var i = 0, sum = 0.0
        for wanted in meters {
            while i < pts.count - 1, sum < wanted {
                sum += pts[i].step(to: pts[i + 1])
                i += 1
            }
            out.append(pts[i])
        }
        return out
    }

    private static func mean(_ a: [GeoPoint], _ b: [GeoPoint]) -> Double {
        zip(a, b).reduce(0.0) { $0 + $1.0.distance(to: $1.1) } / Double(max(a.count, 1))
    }

    private static func farthest(_ a: [GeoPoint], _ b: [GeoPoint]) -> Double {
        zip(a, b).map { $0.0.distance(to: $0.1) }.max() ?? 0
    }

    /// Anteil der Punkte von `a`, die näher als `corridor` an einem Punkt von `b` liegen.
    static func share(_ a: [GeoPoint], near b: [GeoPoint]) -> Double {
        guard !a.isEmpty, !b.isEmpty else { return 0 }
        var hits = 0
        for p in a where b.contains(where: { $0.distance(to: p) <= corridor }) { hits += 1 }
        return Double(hits) / Double(a.count)
    }

    /// Live-Abstand zur Bestzeit: Sekunden (positiv = langsamer) an der aktuellen Strecke.
    static func gap(elapsed: TimeInterval, meters: Double, best: [GeoPoint]) -> TimeInterval? {
        guard best.count > 1, meters > 0 else { return nil }
        var dist = 0.0
        for i in 1..<best.count {
            let seg = best[i - 1].step(to: best[i])
            if dist + seg >= meters, seg > 0 {
                let f = (meters - dist) / seg
                let t = best[i - 1].time + (best[i].time - best[i - 1].time) * f
                return elapsed - t
            }
            dist += seg
        }
        return nil
    }
}

extension RouteMatcher {
    /// Wie `gap`, wenn die Bestzeit nur nach eigener Angabe die ganze Runde ist: Dann fehlt ihr vielleicht ein Stück, und dieselbe Strecke ist nicht derselbe
    /// Ort. Verglichen wird, wann sie hier war. `behind`: So viele Meter ihrer Spur war sie da schon gelaufen. nil: Hier war sie nicht.
    static func gapByPlace(elapsed: TimeInterval, meters: Double, at place: GeoPoint, best: [GeoPoint]) -> (gap: TimeInterval, behind: Double)? {
        let window = max(200, meters * 0.1)
        var dist = 0.0
        var found: (cost: Double, time: TimeInterval, meters: Double)?
        for i in best.indices {
            if i > 0 { dist += best[i - 1].step(to: best[i]) }
            if dist > meters + window { break }
            guard dist >= meters - window else { continue }
            let beside = best[i].distance(to: place)
            guard beside <= RouteFit.corridor else { continue }
            // Auf hin und zurück kommt sie zweimal hier vorbei: Es zählt das Mal, das zur Strecke passt.
            let cost = beside + 0.2 * abs(dist - meters)
            if cost < found?.cost ?? .infinity { found = (cost: cost, time: best[i].time, meters: dist) }
        }
        return found.map { (gap: elapsed - $0.time, behind: $0.meters) }
    }
}

/// Wochenband: Kilometer je Tag (Mo–So) und Anteil am Wochenziel.
struct WeekBand: Equatable {
    var kmPerDay: [Double]   // genau 7 Werte, Montag zuerst
    var goalKm: Double

    var total: Double { kmPerDay.reduce(0, +) }
    /// Fehlende Strecke bis zum Wochenziel (0 = geschafft).
    var missing: Double { max(0, goalKm - total) }
    var goalShare: Double { goalKm > 0 ? min(total / goalKm, 1) : 0 }
    /// Höhe der Säule je Tag, 0…1 relativ zum stärksten Tag.
    var thickness: [Double] {
        let m = kmPerDay.max() ?? 0
        return kmPerDay.map { m > 0 ? $0 / m : 0 }
    }

    static func make(entries: [(date: Date, km: Double)], weekOf day: Date, goalKm: Double,
                     calendar: Calendar = WeekBand.isoCalendar) -> WeekBand {
        var days = Array(repeating: 0.0, count: 7)
        guard let start = calendar.dateInterval(of: .weekOfYear, for: day)?.start else {
            return WeekBand(kmPerDay: days, goalKm: goalKm)
        }
        for e in entries {
            let idx = calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: e.date)).day ?? -1
            if (0..<7).contains(idx) { days[idx] += e.km }
        }
        return WeekBand(kmPerDay: days, goalKm: goalKm)
    }

    static var isoCalendar: Calendar {
        var c = Calendar(identifier: .iso8601)
        c.timeZone = .current
        return c
    }
}
