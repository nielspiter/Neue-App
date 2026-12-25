import Foundation

// Alltag: Wasser und Schritte (Navigationskarte Fassung 4.1, F10, Zeilen E-33, E-34, 167; Entscheidung des Inhabers
// 2.12.2026). Nur zum Ansehen und Eintragen, ohne Kalorien-Gutschrift:
// - Wasser: ab Werk aus. Eingeschaltet „+1 Glas“ auf Heute und unter Fortschritt › Alltag.
// - Schritte: aus Apple Health, wenn dort schon eingeschaltet, sonst von Hand.
// - Trinkziel und Schrittziel: ab Werk aus, nur auf eigenen Wunsch. Im Schutzfall keine Ziele und keine Aufforderungen
//   (`ProtectionGate.mayTrigger(.enableWaterGoal / .enableStepGoal)`), bei wenig Appetit kein Trinkziel (V3).
// Alles liegt in den App-Einstellungen unter „gain.“ auf diesem iPhone und kommt mit der Sicherung mit; nichts wird gesendet.

enum EverydaySettings {
    static let waterOnKey = "gain.water.on"
    static let waterGoalOnKey = "gain.water.goalOn"
    static let waterGoalKey = "gain.water.goal"
    static let glassMlKey = "gain.water.glassMl"
    static let waterLogKey = "gain.water.log"
    static let stepGoalOnKey = "gain.steps.goalOn"
    static let stepGoalKey = "gain.steps.goal"
    static let manualStepsKey = "gain.steps.manual"

    /// Werkseinstellungen: Wasser aus, beide Ziele aus (`ProtectionDefaults`).
    static let waterOn = false
    static let waterGoalOn = ProtectionDefaults.waterGoal
    static let stepGoalOn = ProtectionDefaults.stepGoal
    /// Vorschläge, falls jemand ein Ziel einschaltet.
    static let waterGoal = 8
    static let glassMl = 250
    static let stepGoal = 8000

    static let waterGoalRange: ClosedRange<Int> = 1...20
    static let stepGoalRange: ClosedRange<Int> = 1000...30000
    static let glassRange: ClosedRange<Int> = 100...500
    /// Höchstens so viele Gläser je Tag (Schutz vor Tippfehlern).
    static let maxGlasses = 40
    /// Höchstens so viele Schritte je Tag von Hand.
    static let maxSteps = 100_000

    static var allKeys: [String] {
        [waterOnKey, waterGoalOnKey, waterGoalKey, glassMlKey, waterLogKey, stepGoalOnKey, stepGoalKey, manualStepsKey]
    }
}

/// Wasser und Schritte je Tag (Schlüssel „yyyy-MM-dd“), gespeichert in den App-Einstellungen dieses iPhones.
struct EverydayLog {
    static let standard = EverydayLog(defaults: .standard)

    let defaults: UserDefaults
    var calendar: Calendar = .current

    private func key(_ date: Date) -> String { HealthMerge.dayKey(date, calendar: calendar) }

    private func table(_ name: String) -> [String: Int] {
        guard let raw = defaults.dictionary(forKey: name) else { return [:] }
        var out: [String: Int] = [:]
        for (k, v) in raw {
            if let n = v as? Int { out[k] = n } else if let n = v as? NSNumber { out[k] = n.intValue }
        }
        return out
    }

    private func store(_ value: Int, for date: Date, in name: String) {
        var all: [String: Int] = table(name)
        if value <= 0 { all[key(date)] = nil } else { all[key(date)] = value }
        defaults.set(all, forKey: name)
    }

    // MARK: Wasser

    func glasses(on date: Date) -> Int { table(EverydaySettings.waterLogKey)[key(date)] ?? 0 }

    func setGlasses(_ count: Int, on date: Date) {
        let clamped: Int = min(max(count, 0), EverydaySettings.maxGlasses)
        store(clamped, for: date, in: EverydaySettings.waterLogKey)
    }

    /// „+1 Glas“ bzw. „−1“.
    func addGlass(_ delta: Int = 1, on date: Date) {
        setGlasses(glasses(on: date) + delta, on: date)
    }

    // MARK: Schritte von Hand

    func manualSteps(on date: Date) -> Int { table(EverydaySettings.manualStepsKey)[key(date)] ?? 0 }

    func setManualSteps(_ steps: Int, on date: Date) {
        let clamped: Int = min(max(steps, 0), EverydaySettings.maxSteps)
        store(clamped, for: date, in: EverydaySettings.manualStepsKey)
    }

    /// Schritte von Hand der letzten `days` Tage (ältester zuerst), Tage ohne Eintrag als 0.
    func manualHistory(days: Int, now: Date = .now) -> [HealthMerge.Reading] {
        let all: [String: Int] = table(EverydaySettings.manualStepsKey)
        let today: Date = calendar.startOfDay(for: now)
        var out: [HealthMerge.Reading] = []
        for offset in stride(from: days - 1, through: 0, by: -1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let value: Int = all[key(day)] ?? 0
            out.append(HealthMerge.Reading(date: day, value: Double(value)))
        }
        return out
    }
}

/// Regeln für Ziele und Anzeige (rein, für Tests).
enum EverydayRules {
    /// Trinkziel sichtbar: selbst eingeschaltet, nicht im Schutzfall, nicht bei wenig Appetit, nicht zahlenarm (V3).
    static func showsWaterGoal(stored: Bool, _ state: GateState) -> Bool {
        guard stored, ProtectionGate.mayTrigger(.enableWaterGoal, state) else { return false }
        return ProtectionGate.display(.waterSteps, state) == .full
    }

    /// Schrittziel sichtbar: selbst eingeschaltet, nicht im Schutzfall, nicht zahlenarm.
    static func showsStepGoal(stored: Bool, _ state: GateState) -> Bool {
        guard stored, ProtectionGate.mayTrigger(.enableStepGoal, state) else { return false }
        return ProtectionGate.showsNumbers(.waterSteps, state)
    }

    /// Darf ein Ziel eingeschaltet werden? Im Schutzfall nie (der Schalter erscheint nicht).
    static func mayOfferWaterGoal(_ state: GateState) -> Bool {
        ProtectionGate.mayTrigger(.enableWaterGoal, state) && !state.littleAppetite
    }

    static func mayOfferStepGoal(_ state: GateState) -> Bool { ProtectionGate.mayTrigger(.enableStepGoal, state) }

    /// Menge in ml aus Gläsern.
    static func milliliters(glasses: Int, glassMl: Int) -> Int { max(glasses, 0) * max(glassMl, 0) }

    /// Anteil am Ziel (0 bis 1), ohne Ziel nil.
    static func progress(_ value: Int, goal: Int) -> Double? {
        guard goal > 0 else { return nil }
        return min(Double(max(value, 0)) / Double(goal), 1)
    }
}
