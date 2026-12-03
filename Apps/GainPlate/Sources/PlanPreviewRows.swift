import Foundation

/// Vorschau auf dem Reiter „Plan“ (Kopf „Mein Ziel“ und Zeile „Ziel und Tempo“) nach der zentralen Schutzprüfung.
/// Gleiche Regel wie auf den Zielseiten selbst (`planHeader`, V3): Zahlen zu Ziel und Tempo nur, wenn der Zustand sie
/// erlaubt. Ohne Zahlen steht ein Satz, der nichts über den Verlauf behauptet: kein „wie geplant“, keine Wertung.
/// Urteil Aufgaben-1 (2.12.2026), Abschnitt 3: Im Schutzfall stand auf Plan noch „74 kg · 0,3 kg/Woche“ und
/// „Du nimmst langsam zu, wie geplant“. Reine Regeln ohne Ansicht, damit die Tests sie festhalten.
enum PlanPreviewRows {
    /// Stand rechts in der Zeile „Ziel und Tempo“, z. B. „74 kg · 0,3 kg/Woche“; `nil`, wenn keine Zahlen erlaubt sind.
    static func goalValue(targetKg: Double, weeklyGainKg: Double, state: GateState) -> String? {
        guard ProtectionGate.showsNumbers(.planHeader, state) else { return nil }
        // Beim Abnehmen kommt ein negatives Tempo: mit echtem Minuszeichen.
        let magnitude: String = abs(weeklyGainKg).formatted(.number.precision(.fractionLength(0...2)))
        let pace: String = weeklyGainKg < 0 ? "−" + magnitude : magnitude
        let target: String = targetKg.oneDecimal
        return T("gx.goal.rowValue", target, pace)
    }

    /// Zeigt der Kopf Zielgewicht, Tempo und Säulen der Woche?
    static func headShowsNumbers(_ state: GateState) -> Bool {
        ProtectionGate.showsNumbers(.planHeader, state)
    }

    /// Satz im Kopf, wenn keine Zahlen erlaubt sind. Schutzfall: neutral, ohne Trend und ohne Ziel-Wertung.
    /// Zahlenarm: das gewählte Ziel in Worten (was du willst, nicht wie es läuft).
    static func headWordsKey(state: GateState, maintaining: Bool, defining: Bool, losing: Bool = false) -> String {
        if state.protection { return "astra1.plan.words.protected" }
        if defining { return "dec5.plan.words.define" }
        if losing { return "all1.plan.words.lose" }
        return maintaining ? "prot4.plan.words.hold" : "prot4.plan.words.gain"
    }
}
