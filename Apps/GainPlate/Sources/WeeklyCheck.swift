import Foundation
import PhotoCore

/// Wochen-Abgleich: passt das Kalorienziel an das echte Gewicht an (Funktionsvergleich: MacroFactor, BULKR).
/// Gerechnet wird nur auf dem iPhone aus den eigenen Gewichtseinträgen; nichts davon geht an die KI.
struct WeeklyCheck: Equatable {
    enum Kind: Equatable { case raise, lower, keep }

    let kind: Kind
    /// Tatsächliche Zunahme in kg pro Woche (Trend aus den Einträgen).
    let actualPerWeek: Double
    let plannedPerWeek: Double
    /// Änderung des Tagesziels in kcal (mit Vorzeichen, auf 50 gerundet).
    let deltaKcal: Double
    let newTarget: Double

    /// Faustwert: 1 kg Körpergewicht entspricht etwa 7.700 kcal (Hall, Int J Obes 2008: grobe Näherung).
    static let kcalPerKg = 7700.0
    /// Ab dieser Abweichung pro Woche wird etwas vorgeschlagen.
    static let tolerance = 0.1
    static let maxRaise = 250.0
    static let maxLower = 200.0
    static let window = 28
    static let minSpanDays = 10.0

    /// Vorschlag aus den Gewichtseinträgen der letzten vier Wochen oder nil, wenn es zu wenige sind.
    static func evaluate(plan: GainPlan, weights: [(date: Date, kg: Double)], now: Date = .now) -> WeeklyCheck? {
        let start = Calendar.current.date(byAdding: .day, value: -window, to: now) ?? now
        let recent = weights.filter { $0.date >= start && $0.date <= now && $0.kg > 0 }.sorted { $0.date < $1.date }
        guard let first = recent.first, let last = recent.last, recent.count >= 2 else { return nil }
        let span = last.date.timeIntervalSince(first.date) / 86_400
        guard span >= minSpanDays else { return nil }

        // Trend per kleinster Quadrate, damit ein einzelner Ausreißer (Wasser, Uhrzeit) wenig zählt.
        let xs = recent.map { $0.date.timeIntervalSince(first.date) / 86_400 }
        let ys = recent.map(\.kg)
        let mx = xs.reduce(0, +) / Double(xs.count)
        let my = ys.reduce(0, +) / Double(ys.count)
        let sxx = zip(xs, xs).map { ($0 - mx) * ($1 - mx) }.reduce(0, +)
        let sxy = zip(xs, ys).map { ($0 - mx) * ($1 - my) }.reduce(0, +)
        guard sxx > 0 else { return nil }
        let perWeek = (sxy / sxx * 7 * 100).rounded() / 100

        let planned = plan.weeklyGainKg
        let diff = planned - perWeek
        var delta = 0.0
        if abs(diff) >= tolerance {
            delta = diff * kcalPerKg / 7
            delta = min(max(delta, -maxLower), maxRaise)
            delta = (delta / 50).rounded() * 50
        }
        // Bei Essstörung in der Vorgeschichte schlägt die App nie vor, weniger zu essen.
        if delta < 0, plan.edCaution { delta = 0 }

        // Untergrenze: nie unter den 1,2-fachen Grundumsatz beim aktuellen Gewicht.
        let floor = (GainPlan.bmr(sex: plan.sex, weight: last.kg, heightCm: plan.heightCm, age: plan.age) * 1.2 / 10).rounded() * 10
        let target = max(plan.kcalTarget + delta, floor)
        delta = target - plan.kcalTarget
        let kind: Kind = delta > 0 ? .raise : delta < 0 ? .lower : .keep
        return WeeklyCheck(kind: kind, actualPerWeek: perWeek, plannedPerWeek: planned, deltaKcal: delta, newTarget: target)
    }

    /// Plan mit neuem Ziel; Eiweiß und Fett bleiben, die Änderung geht in die Kohlenhydrate.
    func applied(to plan: GainPlan) -> GainPlan {
        var p = plan
        p.kcalTarget = newTarget
        p.carbsTarget = max(((newTarget - p.proteinTarget * 4 - p.fatTarget * 9) / 4).rounded(), 0)
        return p
    }

    /// Wann zuletzt übernommen oder weggeklickt; danach eine Woche Ruhe.
    static let storageKey = "gain.weeklyCheck.last"

    static func isDue(lastHandled: Double, now: Date = .now) -> Bool {
        lastHandled <= 0 || now.timeIntervalSince1970 - lastHandled >= 7 * 86_400
    }
}

/// Gewichts-Trend statt Tageszahl (Vorlage MacroFactor): exponentielle Glättung, Abstand in Tagen berücksichtigt.
/// Wasser und Uhrzeit lassen einzelne Wiegungen um 1 kg springen; der Trend bleibt ruhig.
enum WeightTrend {
    /// Halbwertszeit der Glättung in Tagen.
    static let halfLifeDays = 5.0

    static func smooth(_ entries: [(date: Date, kg: Double)]) -> [(date: Date, kg: Double)] {
        let sorted = entries.filter { $0.kg > 0 }.sorted { $0.date < $1.date }
        guard var last = sorted.first else { return [] }
        var value = last.kg
        var out: [(date: Date, kg: Double)] = [(date: last.date, kg: value)]
        for entry in sorted.dropFirst() {
            let days = max(entry.date.timeIntervalSince(last.date) / 86_400, 0)
            let keep = pow(0.5, days / halfLifeDays)
            value = keep * value + (1 - keep) * entry.kg
            out.append((date: entry.date, kg: (value * 10).rounded() / 10))
            last = entry
        }
        return out
    }
}
