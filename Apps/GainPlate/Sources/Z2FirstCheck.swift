import Foundation

/// GP-0183 (GainPlate · Masterplan Nr. 1, E15): Zähler bis zum ersten Wochen-Abgleich auf „Fortschritt“ (Stufe 2).
/// Der Abgleich (`WeeklyCheck.evaluate`) braucht Wiegungen über mindestens `WeeklyCheck.minSpanDays` Tage. Der Zähler
/// sagt ruhig, wie viele Tage es noch dauert, und verschwindet, sobald der erste Abgleich möglich oder schon erledigt ist.
/// Nie im Schutzfall oder zahlenarm (dort gibt es auch keinen Abgleich-Vorschlag). Keine Wertung, kein Druck.
enum Z2FirstCheck {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Gesamtdauer bis zum ersten möglichen Abgleich in ganzen Tagen.
    static var totalDays: Int { Int(WeeklyCheck.minSpanDays.rounded(.up)) }

    enum State: Equatable {
        /// Noch keine Wiegung: der Zähler startet mit der ersten.
        case needsFirstWeighIn
        /// Noch so viele Tage (1…totalDays).
        case daysLeft(Int)
    }

    /// Zustand des Zählers; nil = nicht zeigen (Schutz, schon abgeglichen, kein Plan oder Abgleich schon möglich).
    static func state(hasPlan: Bool, weighIns: [Date], alreadyHandled: Bool, numberFree: Bool, now: Date,
                      calendar: Calendar = .current) -> State? {
        guard hasPlan, !alreadyHandled, !numberFree else { return nil }
        guard let first = weighIns.filter({ $0 <= now }).min() else { return .needsFirstWeighIn }
        let passed: Int = calendar.dateComponents([.day], from: calendar.startOfDay(for: first),
                                                  to: calendar.startOfDay(for: now)).day ?? 0
        let left: Int = totalDays - passed
        return left > 0 ? .daysLeft(left) : nil
    }

    /// Anteil für den ruhigen Balken (0…1).
    static func progress(_ state: State) -> Double {
        switch state {
        case .needsFirstWeighIn: return 0
        case .daysLeft(let n): return Double(totalDays - n) / Double(totalDays)
        }
    }

    static func line(_ state: State) -> String {
        switch state {
        case .needsFirstWeighIn: return T("gp183.first")
        case .daysLeft(let n): return n == 1 ? T("gp183.one") : T("gp183.days", n)
        }
    }

    static let keys: [String] = ["gp183.title", "gp183.first", "gp183.one", "gp183.days", "gp183.note"]
}
