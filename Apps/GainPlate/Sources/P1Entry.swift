import Foundation

// Paket P1 „Eintragen“ (Restliste 3.12.2026, Nr. 1–9): reine Rechnung und Einstellungen ohne Ansicht, damit alles
// getestet werden kann (`Tests/P1EntryTests.swift`). Alles bleibt auf dem iPhone; hier wird nichts gesendet.

// MARK: - Einstellungen fürs Eintragen (Nr. 7)

/// Einstellungen unter Plan › App und Daten › Eintragen (`AD-EIN`). Nur in den App-Einstellungen dieses iPhones.
enum EntryPrefs {
    /// Nr. 1: beim Teller-Foto bis zu drei weitere Fotos anbieten (ab Werk aus).
    static let extraPhotosKey = "gain.p1.extraPhotos"
    /// Nr. 8: eigener Mikrofon-Knopf beim Beschreiben (ab Werk an, nur wenn das iPhone auf dem Gerät erkennen kann).
    static let micKey = "gain.p1.mic"
    /// Nr. 7: Blatt „Eintragen“ startet mit „Auf den Teller sammeln“ statt „sofort eintragen“ (ab Werk aus).
    static let plateFirstKey = "gain.p1.plateFirst"
    /// Nr. 3: zwei angeheftete Haushaltsmaße, als Text „tablespoon,cup“.
    static let pinnedUnitsKey = "gain.p1.pinnedUnits"
    /// Nr. 9: Stil der Eingabeleiste auf „Heute“ (`EntryBarStyle`).
    static let barStyleKey = "gain.p1.barStyle"

    static let allKeys = [extraPhotosKey, micKey, plateFirstKey, pinnedUnitsKey, barStyleKey]

    static func extraPhotos(_ defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: extraPhotosKey) }

    static func showsMic(_ defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: micKey) == nil ? true : defaults.bool(forKey: micKey)
    }

    static func plateFirst(_ defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: plateFirstKey) }

    static func pinnedUnits(_ defaults: UserDefaults = .standard) -> [HouseholdUnit] {
        HouseholdUnit.pinned(from: defaults.string(forKey: pinnedUnitsKey) ?? "")
    }
}

// MARK: - Mehrere Fotos je Mahlzeit (Nr. 1)

/// Die Texte der Zusatzfotos (der Kern nimmt höchstens drei nach dem Hauptfoto). Alle Fotos zeigen dieselbe Mahlzeit.
enum MealExtraPhotos {
    static let maxExtra = 3

    /// Titel- und Hinweis-Schlüssel der Zusatzfotos, in der Reihenfolge der Aufnahme.
    static let textKeys: [(title: String, hint: String)] = [
        ("p1.photo.extra1", "p1.photo.extra1.hint"),
        ("p1.photo.extra2", "p1.photo.extra2.hint"),
        ("p1.photo.extra3", "p1.photo.extra3.hint")
    ]

    /// Wie viele Fotos höchstens hinausgehen: 1 ohne, 4 mit der Einstellung.
    static func maxPhotos(enabled: Bool) -> Int { enabled ? 1 + maxExtra : 1 }
}

// MARK: - Haushaltsmaße (Nr. 3)

/// Haushaltsmaß beim Eintragen einer Packung, eines Etiketts oder eines Suchtreffers. Gerechnet wird mit festen
/// Näherungen (1 ml ≈ 1 g, wie bei Getränken schon üblich); gespeichert wird weiter die Grammzahl.
enum HouseholdUnit: String, CaseIterable, Identifiable {
    case serving, piece, tablespoon, teaspoon, cup, glass

    var id: String { rawValue }

    /// Text-Schlüssel des Namens („EL“, „Tasse“ …).
    var titleKey: String { "p1.unit.\(rawValue)" }

    /// Feste Menge je Einheit in Gramm bzw. ml; Portion und Stück hängen vom Produkt ab (nil). Messlatte Nr. 38:
    /// - EL: USDA FoodData Central, food_portion „1 tbsp“ Vollmilch = 15 g (`Ingredients.json`, „milk.tbsp“).
    /// - TL: 5 ml nach der US-Kennzeichnungsregel der FDA, 21 CFR 101.9(b)(5)(viii) (1 tsp = 5 mL); USDA führt in der
    ///   Auswahl kein Teelöffel-Maß, deshalb bleibt die feste Zahl.
    /// - Tasse: USDA food_portion „1 cup“ Leitungswasser = 237 g (`Ingredients.json`, „water.cup“).
    /// - Glas: 200 ml ist keine amtliche Größe, nur eine Vorgabe. Die Mengen-Auswahl setzt damit nur die Grammzahl
    ///   darüber; die kann der Nutzer danach frei ändern (`P1AmountTools`).
    /// Die Zahlen hinter `??` gelten nur, wenn `Ingredients.json` nicht lesbar ist, und sind dieselben USDA-Werte.
    var fixedGrams: Double? {
        switch self {
        case .tablespoon: return USDATables.portionGrams("milk.tbsp") ?? 15
        case .teaspoon: return 5
        case .cup: return USDATables.portionGrams("water.cup") ?? 237
        case .glass: return 200
        case .serving, .piece: return nil
        }
    }

    /// Ab Werk angeheftet: EL und Tasse.
    static let defaultPinned: [HouseholdUnit] = [.tablespoon, .cup]

    /// Genau zwei verschiedene angeheftete Einheiten aus dem gespeicherten Text; Fehlendes kommt aus `defaultPinned`.
    static func pinned(from raw: String) -> [HouseholdUnit] {
        var out: [HouseholdUnit] = []
        for part in raw.split(separator: ",") {
            if let unit = HouseholdUnit(rawValue: String(part).trimmingCharacters(in: .whitespaces)), !out.contains(unit) {
                out.append(unit)
            }
            if out.count == 2 { break }
        }
        for unit in defaultPinned where out.count < 2 && !out.contains(unit) { out.append(unit) }
        return out
    }

    /// Text zum Speichern; zwei gleiche Einheiten werden zu einer plus der nächsten Vorgabe.
    static func storage(_ units: [HouseholdUnit]) -> String {
        pinned(from: units.map(\.rawValue).joined(separator: ",")).map(\.rawValue).joined(separator: ",")
    }

    /// Welche Einheiten für dieses Produkt gehen: „Portion“ nur, wenn die Packung eine nennt.
    static func available(servingGrams: Double?) -> [HouseholdUnit] {
        allCases.filter { $0 != .serving || (servingGrams ?? 0) > 0 }
    }

    /// Reihenfolge der Auswahl: die zwei angehefteten zuerst (soweit möglich), dann der Rest.
    static func ordered(available: [HouseholdUnit], pinned: [HouseholdUnit]) -> [HouseholdUnit] {
        let first = pinned.filter { available.contains($0) }
        return first + available.filter { !first.contains($0) }
    }

    /// Gramm (bzw. ml) für eine Anzahl: auf 1 g gerundet; nil, wenn die Einheit hier kein Gewicht hat.
    static func grams(quantity: Double, unit: HouseholdUnit, servingGrams: Double?, pieceGrams: Double?) -> Double? {
        guard quantity > 0, quantity.isFinite else { return nil }
        let each: Double?
        switch unit {
        case .serving: each = servingGrams
        case .piece: each = pieceGrams
        default: each = unit.fixedGrams
        }
        guard let each, each > 0 else { return nil }
        let grams = (quantity * each).rounded()
        return grams > 0 ? grams : nil
    }
}

/// Gewicht eines Stücks je Produkt, wie es der Nutzer einmal eingetragen hat. Nur in den App-Einstellungen.
enum PieceWeights {
    static let storageKey = "gain.p1.pieceWeights"

    static func grams(for productID: String, _ defaults: UserDefaults = .standard) -> Double? {
        let all = defaults.dictionary(forKey: storageKey) as? [String: Double] ?? [:]
        return all[productID]
    }

    static func save(_ grams: Double, for productID: String, _ defaults: UserDefaults = .standard) {
        guard grams > 0, grams.isFinite, !productID.isEmpty else { return }
        var all = defaults.dictionary(forKey: storageKey) as? [String: Double] ?? [:]
        all[productID] = grams
        defaults.set(all, forKey: storageKey)
    }
}

// MARK: - Nach Makros eintragen (Nr. 4)

/// „30 g Eiweiß davon“: Welcher Wert vorgegeben wird.
enum MacroTarget: String, CaseIterable, Identifiable {
    case protein, carbs, fat, kcal
    var id: String { rawValue }
    var titleKey: String { "p1.macro.\(rawValue)" }
    var unitSymbol: String { self == .kcal ? "kcal" : "g" }
}

enum MacroAmount {
    /// Menge in Gramm, die den gewünschten Wert liefert: Ziel / Wert je 100 × 100, auf 1 g gerundet.
    /// nil, wenn das Lebensmittel diesen Wert nicht hat oder die Menge unsinnig groß würde (über 5 kg).
    static func grams(target: Double, kind: MacroTarget, product: FoodProduct) -> Double? {
        grams(target: target, kind: kind,
              per100: Nutrients(kcal: product.kcal100, protein: product.protein100, carbs: product.carbs100, fat: product.fat100))
    }

    /// Dasselbe für Werte je 100 g eines eigenen Lebensmittels oder Gerichts.
    static func grams(target: Double, kind: MacroTarget, per100 values: Nutrients) -> Double? {
        let per100: Double
        switch kind {
        case .protein: per100 = values.protein
        case .carbs: per100 = values.carbs
        case .fat: per100 = values.fat
        case .kcal: per100 = values.kcal
        }
        guard target > 0, target.isFinite, per100 > 0 else { return nil }
        let grams = (target / per100 * 100).rounded()
        guard grams >= 1, grams <= 5000 else { return nil }
        return grams
    }
}

// MARK: - Gramm je Zutat im Foto-Ergebnis (Nr. 2)

enum ItemGrams {
    /// Dieselbe Zutat mit anderer Grammzahl: alle Werte anteilig, die Alltagsangabe („1 Tasse“) fällt weg, weil sie
    /// nicht mehr stimmt. Ohne Grammzahl der KI bleibt die Zutat, wie sie ist.
    static func scaled(_ item: MealItem, toGrams grams: Double) -> MealItem {
        guard item.grams > 0, grams >= 0, grams.isFinite else { return item }
        let f = grams / item.grams
        guard abs(f - 1) > 0.0001 else { return item }
        var out = item
        out.grams = grams
        out.kcal = item.kcal * f
        out.protein = item.protein * f
        out.carbs = item.carbs * f
        out.fat = item.fat * f
        out.household = nil
        out.micros = item.micros?.mapValues { $0 * f }
        return out
    }

    /// Gezeigt wird die Menge mal Portion und gegessenem Anteil; gespeichert wird die Grammzahl je ganzer Portion.
    static func baseGrams(shown: Double, amount: Double) -> Double? {
        guard amount > 0, amount.isFinite, shown >= 0, shown.isFinite else { return nil }
        return shown / amount
    }

    /// Die Zutaten mit den geänderten Grammzahlen (Index → Gramm je ganzer Portion).
    static func apply(_ edits: [Int: Double], to items: [MealItem]) -> [MealItem] {
        items.enumerated().map { index, item in
            guard let grams = edits[index] else { return item }
            return scaled(item, toGrams: grams)
        }
    }

    /// Zahl aus dem Eingabefeld: „120“, „120,5“, „120 g“. Leer, negativ oder über 5 kg: nil.
    static func parse(_ text: String) -> Double? {
        let cleaned = text.lowercased()
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: "g", with: "")
            .trimmingCharacters(in: .whitespaces)
        guard let value = Double(cleaned), value.isFinite, value >= 0, value <= 5000 else { return nil }
        return value
    }
}

// MARK: - Dieselbe Mahlzeit als weiterer Favorit (Nr. 5)

enum FavoriteAmounts {
    /// Eine geänderte Menge darf als eigener Favorit gemerkt werden, wenn sie wirklich anders ist und ihr Name
    /// (z. B. „Haferflocken (60 g)“ oder „Müsli × 1,5“) noch kein Favorit ist.
    static func canAdd(_ meal: Meal, factor: Double, favoriteKeys: Set<String>) -> Bool {
        guard factor > 0, factor.isFinite, abs(factor - 1) > 0.001 else { return false }
        return !favoriteKeys.contains(Favorites.key(meal.name))
    }
}

// MARK: - Eingabeleiste (Nr. 9)

/// Stil der Eingabeleiste auf „Heute“.
enum EntryBarStyle: String, CaseIterable, Identifiable {
    /// Wie bisher: Feld mit Knöpfen.
    case full
    /// Schmal: nur Symbole mit kurzem Wort, weniger Platz auf „Heute“.
    case compact

    var id: String { rawValue }
    var titleKey: String { "p1.bar.\(rawValue)" }

    static func current(_ defaults: UserDefaults = .standard) -> EntryBarStyle {
        EntryBarStyle(rawValue: defaults.string(forKey: EntryPrefs.barStyleKey) ?? "") ?? .full
    }
}
