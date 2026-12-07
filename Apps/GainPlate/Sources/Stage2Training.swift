import Foundation

/// GP-0035 (D206, Nr. 24, D155 Nr. 3): Blatt „Training“ in Stufe 2. Reine Regeln ohne Oberfläche.
/// Gilt nur, wenn die neue Oberfläche und `surfaceStage2` an sind (`isActive`); sonst bleibt das Blatt wie in Stufe 1.
///
/// Ehrlichkeit zum Tagesziel: Bewegung ändert das Tagesziel nie (`ExerciseRules.changesDailyTarget == false`; das Ziel
/// kommt aus dem Plan, `ExerciseEntry` wird nur in der Liste „Heute“ gelesen). Darum darf der Satz „dein Tagesziel bleibt
/// gleich“ stehen. Würde diese Regel einmal `true`, entfällt der Satz (`resultLine` liefert dann nur den Richtwert).
enum Stage2Training {
    /// Schnellwahl für die Dauer in Minuten (D155 Nr. 3).
    static let durationChoices: [Int] = [15, 30, 45, 60, 90]

    /// Anzahl der großen Knöpfe für häufige Arten.
    static let bigButtonCount = 3

    /// Mindesthöhe der Knöpfe in pt (Abnahme: mindestens 44).
    static let minButtonHeight: Double = 44

    /// Stufe 2 und neue Oberfläche an.
    /// Ohne gespeicherte Wahl gilt der Ab-Werk-Wert (D202), darum über `SurfaceStyle.current(defaults:)`.
    static func isActive(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.current(defaults: defaults, fallback: fallback) == .stage2
    }

    /// Arten nach Häufigkeit in den bisherigen Einträgen (viel zuerst); gleiche Häufigkeit bleibt in der festen
    /// Reihenfolge von `NewQuickSheetsLogic.trainingKinds`. Ohne Einträge ist das genau diese feste Reihenfolge.
    /// Unbekannte Arten in den Einträgen werden ignoriert.
    static func orderedKinds(history: [String]) -> [ExerciseKind] {
        let base = NewQuickSheetsLogic.trainingKinds
        var counts: [ExerciseKind: Int] = [:]
        for raw in history {
            if let kind = ExerciseKind(rawValue: raw), base.contains(kind) { counts[kind, default: 0] += 1 }
        }
        return base.enumerated()
            .sorted { a, b in
                let ca = counts[a.element] ?? 0, cb = counts[b.element] ?? 0
                return ca != cb ? ca > cb : a.offset < b.offset
            }
            .map(\.element)
    }

    /// Die großen Knöpfe oben: die häufigsten Arten.
    static func bigKinds(history: [String]) -> [ExerciseKind] {
        Array(orderedKinds(history: history).prefix(bigButtonCount))
    }

    /// Die übrigen Arten für die kleine Reihe darunter, in der Häufigkeits-Reihenfolge.
    static func otherKinds(history: [String]) -> [ExerciseKind] {
        Array(orderedKinds(history: history).dropFirst(bigButtonCount))
    }

    /// Ist die Dauer eine der Schnellwahlen (für die Hervorhebung)?
    static func isQuickChoice(_ minutes: Int) -> Bool { durationChoices.contains(minutes) }

    /// Schlüssel der Ergebniszeile. Mit Zahl: „Etwa N kcal, dein Tagesziel bleibt gleich.“ Ohne Zahl (zahlenarm):
    /// „Dein Tagesziel bleibt gleich.“ Ändert Bewegung das Ziel, steht kein Satz dazu (nur der Richtwert).
    static func resultKey(kcal: Int?, changesTarget: Bool = ExerciseRules.changesDailyTarget) -> String? {
        switch (kcal, changesTarget) {
        case (.some, false): return "s2.training.result"
        case (.some, true): return "np14.training.kcal"
        case (.none, false): return "s2.training.resultNoNumber"
        case (.none, true): return nil
        }
    }

    /// Die Zeile als Text; `nil`, wenn nichts zu sagen ist. kcal sind ein Richtwert (MET-Schätzung oder eigener Wert).
    static func resultLine(kcal: Int?, changesTarget: Bool = ExerciseRules.changesDailyTarget) -> String? {
        guard let key = resultKey(kcal: kcal, changesTarget: changesTarget) else { return nil }
        return kcal.map { T(key, $0) } ?? T(key)
    }
}
