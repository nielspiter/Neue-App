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

    /// Die Orte nach einem und nach drei Vierteln der Strecke.
    static func quarters(_ pts: [GeoPoint]) -> (GeoPoint, GeoPoint)? {
        let total = length(pts)
        guard total > 0, let first = point(at: total / 4, on: pts), let second = point(at: total * 3 / 4, on: pts) else { return nil }
        return (first, second)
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

    /// Dieselbe Runde andersherum: Bei einem und bei drei Vierteln liegt die Einheit dort, wo die andere beim jeweils anderen Viertel war.
    static func isReversed(_ run: [GeoPoint], _ other: [GeoPoint]) -> Bool {
        guard let a = RouteMath.quarters(run), let b = RouteMath.quarters(other) else { return false }
        return a.0.distance(to: b.1) + a.1.distance(to: b.0) + 2 * corridor < a.0.distance(to: b.0) + a.1.distance(to: b.1)
    }

    /// Unterwegs: Wird die Runde gerade andersherum gelaufen? Verglichen wird der Ort nach dem bisherigen Weg, höchstens nach einem Viertel
    /// der Runde: Danach steht die Richtung fest, und auf halber Strecke lägen beide Orte wieder beieinander.
    static func startsReversed(_ track: [GeoPoint], _ shape: [GeoPoint]) -> Bool {
        let total = RouteMath.length(shape), meters = min(RouteMath.length(track), total / 4)
        guard meters > 0, let me = RouteMath.point(at: meters - 1, on: track), let ahead = RouteMath.point(at: meters, on: shape),
              let back = RouteMath.point(at: total - meters, on: shape) else { return false }
        return me.distance(to: back) + corridor < me.distance(to: ahead)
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
