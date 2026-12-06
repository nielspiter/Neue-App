import Foundation

/// GP-0109 (D279, Stufe 2): „Schnell“ im Blatt „Eintragen“ als eine Karte: großes Kalorienfeld, Eiweiß, Fett und
/// Kohlenhydrate (und Alkohol, wenn eingeschaltet) zum Aufklappen, Mahlzeit als Chips, Speichern unten.
/// Rein rechnend, ohne Oberfläche. Es gibt keinen zweiten Speicherweg: `meal(...)` baut den Eintrag für Stufe 1 und
/// Stufe 2 gleich, danach läuft die Buchung wie bisher (`QuickAddView.insert` und `Booking.commit`).
/// Schutzfall und zahlenarm: Stufe 1 zeigt die Eingabefelder dort unverändert (es sind die eigenen Zahlen der Person,
/// keine Ziele oder Summen); Stufe 2 hält sich daran und zeigt nichts zusätzlich.
enum Z2QuickEntry {
    /// Obergrenzen gegen Tippfehler (kcal immer als gespeicherte kcal, Makros in g).
    static let maxKcal: Double = 10_000
    static let maxGrams: Double = 1_000

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Ein Feld nach dem Tippen.
    enum Field: Equatable {
        case empty
        case value(Double)
        case invalid
    }

    /// Text eines Zahlenfelds: leer, eine Zahl (Komma oder Punkt) oder ungültig (Buchstaben, mehrere Trenner,
    /// negativ, unendlich).
    static func parse(_ text: String) -> Field {
        let trimmed: String = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return .empty }
        let normalized: String = trimmed.replacingOccurrences(of: ",", with: ".")
        let allowed: Set<Character> = Set("0123456789.")
        guard normalized.allSatisfy({ allowed.contains($0) }),
              normalized.filter({ $0 == "." }).count <= 1,
              let number = Double(normalized), number.isFinite, number >= 0 else { return .invalid }
        return .value(number)
    }

    /// Eingabe-Prüfung für „Speichern“.
    enum Check: Equatable {
        /// Noch keine Kalorien eingetragen: Knopf gesperrt, keine Fehlermeldung.
        case needsKcal
        /// Kalorien sind 0 oder kein gültiger Wert.
        case invalidKcal
        /// Ein Makro-Feld ist kein gültiger Wert.
        case invalidMacro
        /// Wert über der Obergrenze (Tippfehler).
        case tooLarge
        case ok
    }

    /// Prüft alle Felder. Kalorien sind Pflicht (größer 0), Makros und Alkohol sind leer erlaubt, ungültig nicht.
    static func check(kcal: String, protein: String, fat: String, carbs: String, alcohol: String = "",
                      tracksAlcohol: Bool = false, energy: Units.Energy = Units.energy) -> Check {
        let k: Field = parse(kcal)
        let macros: [Field] = [parse(protein), parse(fat), parse(carbs)] + (tracksAlcohol ? [parse(alcohol)] : [])
        switch k {
        case .empty: return macros.contains(.invalid) ? .invalidMacro : .needsKcal
        case .invalid: return .invalidKcal
        case .value(let shown):
            if shown <= 0 { return .invalidKcal }
            if macros.contains(.invalid) { return .invalidMacro }
            if Units.kcal(fromDisplay: shown, energy) > maxKcal { return .tooLarge }
            for field in macros {
                if case .value(let grams) = field, grams > maxGrams { return .tooLarge }
            }
            return .ok
        }
    }

    /// Darf gespeichert werden?
    static func canSave(kcal: String, protein: String, fat: String, carbs: String, alcohol: String = "",
                        tracksAlcohol: Bool = false, energy: Units.Energy = Units.energy) -> Bool {
        check(kcal: kcal, protein: protein, fat: fat, carbs: carbs, alcohol: alcohol, tracksAlcohol: tracksAlcohol,
              energy: energy) == .ok
    }

    /// Schlüssel der kurzen Meldung unter dem Feld; `nil`, wenn nichts zu sagen ist.
    static func messageKey(_ check: Check) -> String? {
        switch check {
        case .needsKcal, .ok: return nil
        case .invalidKcal: return "z2.quick.err.kcal"
        case .invalidMacro: return "z2.quick.err.macro"
        case .tooLarge: return "z2.quick.err.large"
        }
    }

    /// Der Eintrag, der gebucht wird: ein gemeinsamer Weg für Stufe 1 und Stufe 2 (`LogQuickTab` ruft dasselbe).
    /// Kalorien kommen in der angezeigten Einheit (kcal oder kJ) und werden in kcal gespeichert; Alkohol als eigener
    /// Wert nur, wenn das Feld eingeschaltet ist und eine Zahl dasteht (leer = nicht bekannt, nie 0).
    static func meal(date: Date, name: String, kcalShown: Double?, protein: Double?, carbs: Double?, fat: Double?,
                     alcohol: Double?, tracksAlcohol: Bool, defaultName: String, energy: Units.Energy = Units.energy) -> Meal {
        let title: String = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let meal = Meal(date: date, name: title.isEmpty ? defaultName : title,
                        kcal: Units.kcal(fromDisplay: kcalShown ?? 0, energy).rounded(),
                        protein: protein ?? 0, carbs: carbs ?? 0, fat: fat ?? 0, origin: .own)
        if tracksAlcohol, let grams = alcohol, grams >= 0 { meal.micros = [NutrientCatalog.alcohol.key: grams] }
        return meal
    }

    /// Bequemer Weg aus den Texten der Felder (nur nach `check == .ok` aufrufen; sonst leere Werte).
    static func meal(date: Date, name: String, kcal: String, protein: String, fat: String, carbs: String,
                     alcohol: String, tracksAlcohol: Bool, defaultName: String, energy: Units.Energy = Units.energy) -> Meal {
        meal(date: date, name: name, kcalShown: number(kcal), protein: number(protein), carbs: number(carbs),
             fat: number(fat), alcohol: number(alcohol), tracksAlcohol: tracksAlcohol, defaultName: defaultName,
             energy: energy)
    }

    private static func number(_ text: String) -> Double? {
        if case .value(let value) = parse(text) { return value }
        return nil
    }

    // MARK: Mahlzeit

    /// Ein Chip der Mahlzeit-Wahl.
    struct Chip: Equatable, Identifiable {
        let id: String
        let title: String
        let selected: Bool
    }

    /// Chips in der Reihenfolge des Tages (`MealSlots.sorted`); gewählt ist der Platz des Entwurfs.
    static func chips(slots: [MealSlotDef], selectedID: String) -> [Chip] {
        MealSlots.sorted(slots.isEmpty ? MealSlots.standard : slots).map {
            Chip(id: $0.id, title: MealSlots.title($0), selected: $0.id == selectedID)
        }
    }

    /// Chip antippen: ändert nur den Entwurf der Buchung (wie der Kopf „Für: Heute · Mittag“); der Eintrag selbst trägt
    /// den Platz erst beim Buchen. Gibt zurück, ob sich der Platz geändert hat.
    @discardableResult
    static func choose(_ slotID: String, in draft: BookingDraft, slots: [MealSlotDef] = MealSlots.load()) -> Bool {
        let before: String = draft.slotID
        draft.setSlot(slotID, slots: slots)
        return draft.slotID != before
    }
}
