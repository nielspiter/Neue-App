import Foundation

/// Nächte für die Vorschau von Tintono Plus: die eigenen, sobald es ältere als sieben Tage gibt, sonst ein klar benanntes Beispiel.
struct PlusPreview {
    let facts: [NightFacts]
    let isExample: Bool
    /// Bis hierher zeigt die Gratis-Ansicht die Nächte.
    let freeFrom: Date

    /// So viele ältere Nächte braucht es, damit die eigene Vorschau etwas zeigt.
    static let minimumOlder = 5

    static func freeStart(now: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) ?? now
    }

    /// Eigene Nächte der letzten `days` Tage (`nil` = alle) oder ein Beispiel für denselben Zeitraum.
    @MainActor
    static func make(_ nights: [NightFacts], days: Int?, now: Date = .now, calendar: Calendar = .current) -> PlusPreview {
        let start = freeStart(now: now, calendar: calendar)
        let own = TrendView.select(nights, days: days, now: now, calendar: calendar)
        let older = own.filter { ($0.wakeTime ?? .distantPast) < start }
        if older.count >= minimumOlder { return PlusPreview(facts: own, isExample: false, freeFrom: start) }
        return PlusPreview(facts: example(days: days ?? 120, step: days == nil ? 3 : 1, now: now, calendar: calendar),
                           isExample: true, freeFrom: start)
    }

    /// Beispielnächte; Tage ohne Eintrag bleiben auch hier leer.
    static func example(days: Int, step: Int, now: Date = .now, calendar: Calendar = .current) -> [NightFacts] {
        let samples = Array(DemoNights.month.reversed())
        return stride(from: 0, to: days, by: max(1, step)).compactMap { back -> NightFacts? in
            guard let sample = samples[(back / max(1, step)) % samples.count],
                  let bed = DemoNights.bedtime(back: back, minute: sample.bed, now: now, calendar: calendar) else { return nil }
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(Double(sample.length) * 60), feeling: sample.feeling,
                              latencyMinutes: sample.latency.rawValue, wakeups: sample.wakeups, notes: Set(sample.notes))
        }
    }

    /// Beispiel der Bezahlseite: immer erfunden und so benannt, damit sie keine eigene Auswertung vorwegnimmt.
    static func paywallExample(now: Date = .now, calendar: Calendar = .current) -> (facts: [NightFacts], comparison: SleepMath.NoteComparison?) {
        let facts = example(days: 30, step: 1, now: now, calendar: calendar)
        return (facts, SleepMath.compare(facts, note: .sport))
    }

    /// Der deutlichste Vergleich; fehlt er in den eigenen Einträgen, `nil`.
    var comparison: SleepMath.NoteComparison? { SleepMath.comparisons(facts).first }
}
