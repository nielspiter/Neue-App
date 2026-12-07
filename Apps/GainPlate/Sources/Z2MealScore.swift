import Foundation
import PhotoCore

/// DA-Z2-0016 (Cal-AI-Gleichstand, YouTube-Recherche PR 265, G1): Gesundheitswert 1 bis 10 je Mahlzeit, eigene Regel
/// aus den Nährwerten, die der Eintrag schon hat. Keine neue Abfrage, nichts wird gespeichert oder gesendet.
///
/// Regel (in einem Satz): Start bei 5; ein höherer Eiweiß-Anteil an der Energie hebt um bis zu 3, ein niedriger
/// Fett-Anteil um 1 (sehr hoher senkt um 1); nur wenn bekannt: viele Ballaststoffe je 100 kcal heben um bis zu 2
/// (sehr wenige senken um 1), viel Zucker senkt um bis zu 2, viel gesättigtes Fett um 1; Ergebnis auf 1 bis 10 begrenzt.
///
/// Alles hängt nur an Anteilen und Dichten, nie an der Menge: weniger essen macht den Wert nicht besser (Messlatte G-A6,
/// kein Lob für wenig Essen, gilt für jedes Ziel). Ein Verarbeitungsgrad steht nicht im Datenmodell und zählt nicht.
/// Fehlen Werte, ist etwas ungültig oder die Mahlzeit sehr klein: keine Zahl (nil), nie eine erfundene.
/// Nur Stufe 2 der neuen Oberfläche; im Schutzfall und in der zahlenarmen Ansicht nie (`ProtectionGate`).
enum Z2MealScore {
    static let lowest: Int = 1
    static let highest: Int = 10
    static let start: Int = 5
    /// Unter dieser Energie aus Eiweiß, Kohlenhydraten und Fett (kcal) sind Anteile nicht aussagekräftig: keine Zahl.
    static let minEnergy: Double = 15

    /// Nährwerte einer Mahlzeit; die drei optionalen nur, wenn wirklich bekannt (Datenbank, eigene Eingabe).
    struct Input: Equatable {
        var kcal: Double
        var protein: Double
        var carbs: Double
        var fat: Double
        var fiber: Double? = nil
        var sugars: Double? = nil
        var saturatedFat: Double? = nil
    }

    struct Result: Equatable {
        let value: Int
        /// Ballaststoffe, Zucker oder gesättigtes Fett sind eingeflossen (sonst nur Eiweiß, Kohlenhydrate, Fett).
        let usesDetails: Bool
    }

    // MARK: Regel

    static func score(_ input: Input) -> Result? {
        let base: [Double] = [input.kcal, input.protein, input.carbs, input.fat]
        guard base.allSatisfy({ $0.isFinite && $0 >= 0 }), input.kcal > 0 else { return nil }
        let energy: Double = 4 * input.protein + 4 * input.carbs + 9 * input.fat
        guard energy >= minEnergy else { return nil }

        var points: Int = proteinPoints(share: 4 * input.protein / energy) + fatPoints(share: 9 * input.fat / energy)
        let fiber: Double? = known(input.fiber)
        let sugars: Double? = known(input.sugars)
        let saturated: Double? = known(input.saturatedFat)
        if let fiber { points += fiberPoints(perHundredKcal: fiber * 100 / energy) }
        if let sugars { points += sugarPoints(share: min(4 * sugars / energy, 1)) }
        if let saturated { points += saturatedPoints(share: min(9 * saturated / energy, 1)) }
        let value: Int = min(max(start + points, lowest), highest)
        return Result(value: value, usesDetails: fiber != nil || sugars != nil || saturated != nil)
    }

    /// Eiweiß-Anteil an der Energie: ab 30 % +3, ab 20 % +2, ab 12 % +1, darunter 0 (Obst wird nicht bestraft).
    static func proteinPoints(share: Double) -> Int {
        if share >= 0.30 { return 3 }
        if share >= 0.20 { return 2 }
        if share >= 0.12 { return 1 }
        return 0
    }

    /// Fett-Anteil an der Energie: bis 35 % +1, über 55 % −1, dazwischen 0.
    static func fatPoints(share: Double) -> Int {
        if share <= 0.35 { return 1 }
        if share > 0.55 { return -1 }
        return 0
    }

    /// Ballaststoffe je 100 kcal: ab 1,5 g +2, ab 0,8 g +1, unter 0,3 g −1.
    static func fiberPoints(perHundredKcal value: Double) -> Int {
        if value >= 1.5 { return 2 }
        if value >= 0.8 { return 1 }
        if value < 0.3 { return -1 }
        return 0
    }

    /// Zucker-Anteil an der Energie: über 25 % −2, über 12 % −1.
    static func sugarPoints(share: Double) -> Int {
        if share > 0.25 { return -2 }
        if share > 0.12 { return -1 }
        return 0
    }

    /// Anteil gesättigter Fette an der Energie: über 12 % −1.
    static func saturatedPoints(share: Double) -> Int { share > 0.12 ? -1 : 0 }

    private static func known(_ value: Double?) -> Double? {
        guard let value, value.isFinite, value >= 0 else { return nil }
        return value
    }

    // MARK: Eingaben

    /// Foto-Ergebnis: nur die drei Hauptnährwerte (die Auswertung liefert keine weiteren).
    static func input(_ nutrients: Nutrients) -> Input {
        Input(kcal: nutrients.kcal, protein: nutrients.protein, carbs: nutrients.carbs, fat: nutrients.fat)
    }

    /// Eintrag: Hauptnährwerte und, falls bekannt, Ballaststoffe, Zucker und gesättigtes Fett. Tages-Summen sind keine
    /// Mahlzeit: dafür gibt es keinen Wert.
    static func input(_ meal: Meal) -> Input? {
        guard !meal.isDaySummary, !meal.isFastingDay else { return nil }
        let micros: [String: Double] = meal.micros
        return Input(kcal: meal.kcal, protein: meal.protein, carbs: meal.carbs, fat: meal.fat,
                     fiber: micros["fiber"], sugars: micros["sugars"], saturatedFat: micros["saturated-fat"])
    }

    // MARK: Zugang

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie über den rohen Schlüssel.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Sichtbar nur in Stufe 2 und nur, wenn der Schutz Zahlen erlaubt: nie im Schutzfall, nie zahlenarm.
    /// `output`: `.photoResult` (Ergebnis nach dem Foto) oder `.entryValues` (Eintrag-Detail).
    static func isAvailable(_ output: GatedOutput, gate: GateState, defaults: UserDefaults = .standard,
                            fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        isOn(defaults: defaults, fallback: fallback)
            && !gate.protection
            && !gate.numberFree
            && ProtectionGate.showsNumbers(output, gate)
    }

    // MARK: Texte

    static func valueText(_ value: Int) -> String { T("z2.mealscore.value", value) }
    static func spoken(_ value: Int) -> String { T("z2.mealscore.a11y", value) }
    static func basisKey(_ result: Result) -> String {
        result.usesDetails ? "z2.mealscore.basis.details" : "z2.mealscore.basis.macros"
    }

    /// Zeilen der Erklärseite, je Satz eine Zeile.
    static let explainKeys: [String] = [
        "z2.mealscore.ex.what", "z2.mealscore.ex.start", "z2.mealscore.ex.protein", "z2.mealscore.ex.fat",
        "z2.mealscore.ex.fiber", "z2.mealscore.ex.sugar", "z2.mealscore.ex.satfat", "z2.mealscore.ex.amount",
        "z2.mealscore.ex.photo", "z2.mealscore.ex.missing"
    ]

    /// Alle Schlüssel dieses Pakets (für Tests).
    static let allKeys: [String] = [
        "z2.mealscore.title", "z2.mealscore.value", "z2.mealscore.a11y", "z2.mealscore.basis.macros",
        "z2.mealscore.basis.details", "z2.mealscore.how", "z2.mealscore.how.hint", "z2.mealscore.ex.title",
        "z2.mealscore.ex.note", "z2.mealscore.done"
    ] + explainKeys
}
