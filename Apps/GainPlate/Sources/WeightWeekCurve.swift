import Foundation

/// GP-0037 (D208, Nr. 18, nur Stufe 2): Gewichtskurve als geglätteter Wochenwert mit hellem Band für die
/// Tagesschwankung und einem ruhigen Satz zur Richtung. Reine Rechnung ohne SwiftUI, damit ohne Bildschirm testbar.
///
/// Rechnung:
/// - Mehrere Wiegungen an einem Tag zählen als ein Tageswert (ihr Mittel).
/// - Wochenwert eines Tages mit Wiegung: Mittel der Tageswerte in den 7 Kalendertagen bis zu diesem Tag
///   (der Tag selbst und die 6 Tage davor). Tage ohne Wiegung werden nicht erfunden.
/// - Ausreißer (z. B. Tippfehler): Tageswerte, die mehr als `outlierKg` vom Median des Fensters abweichen, zählen
///   weder für den Wochenwert noch für das Band. Mit nur zwei Werten im Fenster gibt es keinen Median-Vergleich.
/// - Band: kleinster bis größter (nicht ausgeschlossener) Tageswert im selben Fenster. Ein Wert allein: kein Band.
/// - Lücke: Liegen mehr als `gapDays` zwischen zwei Wiegungen, beginnt ein neues Kurvenstück (keine Linie über die Lücke).
/// - Richtung: Wochenwert der letzten Wiegung gegen den Wochenwert der jüngsten Wiegung, die mindestens 7 und höchstens
///   28 Tage davor liegt, umgerechnet auf eine Woche. Unter `steadyKgPerWeek` (0,2 kg je Woche) heißt es „etwa gleich“.
///   Sonst „eher nach oben“ bzw. „eher nach unten“. Ohne solche Bezugs-Wiegung: „noch zu wenig“.
///   Der Satz wertet nicht, nennt kein Ziel und verspricht nichts; er gilt in beide Richtungen gleich.
/// Im Schutzfall und zahlenarm gibt es keine Punkte (`NewProgressSummary.weightPoints` ist leer) und damit weder Kurve,
/// Band noch Satz.
enum WeightWeekCurve {
    /// Fenster des Wochenwerts in Kalendertagen.
    static let windowDays = 7
    /// Abweichung vom Median des Fensters, ab der ein Tageswert als Ausreißer gilt.
    static let outlierKg = 2.5
    /// Mehr Tage ohne Wiegung als hier trennen die Kurve.
    static let gapDays = 14
    /// Bezug für die Richtung: mindestens so viele Tage vor der letzten Wiegung …
    static let directionMinDays = 7
    /// … und höchstens so viele.
    static let directionMaxDays = 28
    /// Unter dieser Veränderung je Woche (Betrag) gilt der Wochenwert als etwa gleich.
    static let steadyKgPerWeek = 0.2

    struct Point: Equatable, Identifiable {
        /// Tag der Wiegung (Tagesanfang).
        var date: Date
        /// Geglätteter Wochenwert in kg.
        var weekKg: Double
        /// Untere und obere Kante des Bands (Tagesschwankung im Fenster) in kg.
        var lowKg: Double
        var highKg: Double
        /// Kurvenstück; nach einer Lücke von mehr als `gapDays` Tagen beginnt ein neues.
        var segment: Int
        var id: Date { date }
    }

    enum Direction: Equatable {
        case notEnough, steady, up, down

        var textKey: String {
            switch self {
            case .notEnough: return "s2.weightCurve.dir.notEnough"
            case .steady: return "s2.weightCurve.dir.steady"
            case .up: return "s2.weightCurve.dir.up"
            case .down: return "s2.weightCurve.dir.down"
            }
        }
    }

    /// Tageswerte: ein Wert je Kalendertag (Mittel mehrerer Wiegungen), älteste zuerst; ungültige Werte fallen weg.
    static func dailyValues(_ entries: [(date: Date, kg: Double)],
                            calendar: Calendar = .current) -> [(day: Date, kg: Double)] {
        var byDay: [Date: [Double]] = [:]
        for entry in entries where entry.kg > 0 && entry.kg.isFinite {
            byDay[calendar.startOfDay(for: entry.date), default: []].append(entry.kg)
        }
        return byDay.keys.sorted().map { day in
            let values: [Double] = byDay[day] ?? []
            return (day: day, kg: values.reduce(0, +) / Double(max(values.count, 1)))
        }
    }

    static func median(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        let s = values.sorted()
        let mid = s.count / 2
        return s.count % 2 == 1 ? s[mid] : (s[mid - 1] + s[mid]) / 2
    }

    /// Werte ohne Ausreißer. Erst ab drei Werten wird gegen den Median geprüft; bleibt nichts übrig, gilt der Median.
    static func withoutOutliers(_ values: [Double]) -> [Double] {
        guard values.count >= 3, let m = median(values) else { return values }
        let kept = values.filter { abs($0 - m) <= outlierKg }
        return kept.isEmpty ? [m] : kept
    }

    /// Kurve mit Band für alle Wiegungen, älteste zuerst. Leer ohne gültige Wiegung.
    static func make(_ entries: [(date: Date, kg: Double)], calendar: Calendar = .current) -> [Point] {
        let days = dailyValues(entries, calendar: calendar)
        var out: [Point] = []
        var segment = 0
        var previous: Date?
        for (index, current) in days.enumerated() {
            if let previous, dayDistance(previous, current.day, calendar: calendar) > gapDays { segment += 1 }
            previous = current.day
            let window: [Double] = days[...index]
                .filter { dayDistance($0.day, current.day, calendar: calendar) < windowDays }
                .map { $0.kg }
            let kept = withoutOutliers(window)
            let mean = kept.reduce(0, +) / Double(max(kept.count, 1))
            out.append(Point(date: current.day, weekKg: mean, lowKg: kept.min() ?? mean, highKg: kept.max() ?? mean,
                             segment: segment))
        }
        return out
    }

    /// Richtung des Wochenwerts zuletzt (siehe oben). Arbeitet auf der fertigen Kurve.
    static func direction(_ curve: [Point], calendar: Calendar = .current) -> Direction {
        guard let last = curve.last else { return .notEnough }
        let reference = curve.last(where: { point in
            let d = dayDistance(point.date, last.date, calendar: calendar)
            return d >= directionMinDays && d <= directionMaxDays
        })
        guard let reference else { return .notEnough }
        let days = Double(dayDistance(reference.date, last.date, calendar: calendar))
        let perWeek = (last.weekKg - reference.weekKg) / days * 7
        if abs(perWeek) < steadyKgPerWeek { return .steady }
        return perWeek > 0 ? .up : .down
    }

    /// Ganze Kalendertage von `from` bis `to`.
    static func dayDistance(_ from: Date, _ to: Date, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: from), to: calendar.startOfDay(for: to)).day ?? 0
    }
}

extension NewProgressSummary {
    /// GP-0037: Wochenwert-Kurve über die ganze Vorgeschichte, gezeigt wird der gewählte Zeitraum.
    /// Leer, wenn Gewichtszahlen nicht gezeigt werden (Schutzfall, zahlenarm).
    func weekCurve(_ range: WeightRange, now: Date = .now, calendar: Calendar = .current) -> [WeightWeekCurve.Point] {
        guard showsWeightNumbers else { return [] }
        let all = WeightWeekCurve.make(weightPoints.map { (date: $0.date, kg: $0.kg) }, calendar: calendar)
        guard let days = range.days,
              let since = calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: now)) else { return all }
        return all.filter { $0.date >= since }
    }

    /// GP-0037: Richtung des Wochenwerts für den Satz unter der Kurve; `nil` ohne Gewichtszahlen (kein Satz).
    func weekDirection(calendar: Calendar = .current) -> WeightWeekCurve.Direction? {
        guard showsWeightNumbers else { return nil }
        let all = WeightWeekCurve.make(weightPoints.map { (date: $0.date, kg: $0.kg) }, calendar: calendar)
        return WeightWeekCurve.direction(all, calendar: calendar)
    }
}
