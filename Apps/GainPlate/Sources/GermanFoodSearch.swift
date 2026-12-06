import Foundation

// Deutsche Lebensmittel-Datenbank (Paket P9): Format und Suchlogik, ohne Oberfläche und ohne Daten.
//
// JSON-Format (eine Liste, Werte je 100 g essbarer Anteil, "null" oder fehlender Schlüssel = unbekannt, NICHT 0):
//   [
//     { "id": "B100000", "name": "Gouda", "en": "Gouda cheese", "lang": "de", "basic": true,
//       "n": { "kcal": 356, "protein": 25, "fat": 27.5, "carbs": 0, "fibre": null, "sugar": null, "salt": 1.9 } }
//   ]
// Pflicht sind nur "id" und "name". "en" = englischer Name, "lang" = Sprache des Eintrags ("en" wird beim Suchen
// ausgeblendet), "basic" = verbreitetes Grundlebensmittel, "n" = Kernwerte (alle einzeln optional).
// Erzeugt wird die Datei von scripts/bls_umwandeln.py aus dem BLS 4.0 (Daten liegen nicht im Repo).
// Quelle: Max Rubner-Institut, Bundeslebensmittelschlüssel 4.0 (Text: Schlüssel "bls.source").

/// Kernwerte je 100 g. `nil` = unbekannt (etwas anderes als 0).
struct GermanFoodNutrients: Codable, Equatable {
    var kcal: Double?
    var protein: Double?
    var fat: Double?
    var carbs: Double?
    var fibre: Double?
    var sugar: Double?
    var salt: Double?

    init(kcal: Double? = nil, protein: Double? = nil, fat: Double? = nil, carbs: Double? = nil,
         fibre: Double? = nil, sugar: Double? = nil, salt: Double? = nil) {
        self.kcal = kcal
        self.protein = protein
        self.fat = fat
        self.carbs = carbs
        self.fibre = fibre
        self.sugar = sugar
        self.salt = salt
    }
}

struct GermanFood: Codable, Equatable {
    var id: String
    var name: String
    var englishName: String?
    var language: String?
    var nutrients: GermanFoodNutrients?
    var isBasic: Bool?

    init(id: String, name: String, englishName: String? = nil, language: String? = nil,
         nutrients: GermanFoodNutrients? = nil, isBasic: Bool? = nil) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.language = language
        self.nutrients = nutrients
        self.isBasic = isBasic
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case englishName = "en"
        case language = "lang"
        case nutrients = "n"
        case isBasic = "basic"
    }
}

enum GermanFoodSearch {
    /// Liest die JSON-Liste (Format siehe oben).
    static func load(from data: Data) throws -> [GermanFood] {
        try JSONDecoder().decode([GermanFood].self, from: data)
    }

    /// Reihenfolge der Treffer:
    /// 1. genau gleich, 2. ein Wort beginnt mit der Eingabe (Grundlebensmittel zuerst),
    /// 3. enthält die Eingabe, Grundlebensmittel vor anderen. Innerhalb gleich: kürzerer Name zuerst, dann alphabetisch.
    /// Groß/Klein, Akzente, ß = ss und ä = ae (auch ä = a) werden gleichgesetzt. Leere Eingabe: keine Treffer.
    static func rank(_ query: String, in foods: [GermanFood], limit: Int = 30) -> [GermanFood] {
        guard limit > 0 else { return [] }
        let queryKeys = keys(for: query)
        if queryKeys.contains(where: { $0.isEmpty }) { return [] }

        var scored: [ScoredFood] = []
        for food in foods {
            if (food.language ?? "").lowercased() == "en" { continue }
            let nameKeys = keys(for: food.name)
            var best: Int? = nil
            for index in 0..<queryKeys.count {
                guard let found = tier(query: queryKeys[index], name: nameKeys[index], basic: food.isBasic == true) else { continue }
                if let current = best {
                    if found < current { best = found }
                } else {
                    best = found
                }
            }
            guard let tierValue = best else { continue }
            scored.append(ScoredFood(food: food, tier: tierValue, length: food.name.count, sortName: nameKeys[0]))
        }

        scored.sort { a, b in
            if a.tier != b.tier { return a.tier < b.tier }
            if a.length != b.length { return a.length < b.length }
            if a.sortName != b.sortName { return a.sortName < b.sortName }
            return a.food.id < b.food.id
        }
        return scored.prefix(limit).map { $0.food }
    }

    // MARK: - Intern

    private struct ScoredFood {
        let food: GermanFood
        let tier: Int
        let length: Int
        let sortName: String
    }

    /// 0 genau, 1 Wortanfang Grundlebensmittel, 2 Wortanfang sonst, 3 enthält Grundlebensmittel, 4 enthält sonst.
    private static func tier(query: String, name: String, basic: Bool) -> Int? {
        if name == query { return 0 }
        if (" " + name).contains(" " + query) { return basic ? 1 : 2 }
        if name.contains(query) { return basic ? 3 : 4 }
        return nil
    }

    /// Zwei Schreibweisen: [0] mit ä→ae, ö→oe, ü→ue, ß→ss; [1] nur Akzente entfernt (ä→a). So findet "kase" und "kaese" "Käse".
    /// Alles, was kein Buchstabe oder keine Ziffer ist, wird zu einem Leerzeichen (Kommas, Klammern, Bindestriche).
    private static func keys(for text: String) -> [String] {
        let base = text.precomposedStringWithCanonicalMapping.lowercased()
        let expanded = base
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "ä", with: "ae")
            .replacingOccurrences(of: "ö", with: "oe")
            .replacingOccurrences(of: "ü", with: "ue")
        let stripped = base.replacingOccurrences(of: "ß", with: "ss")
        return [normalize(expanded), normalize(stripped)]
    }

    private static func normalize(_ text: String) -> String {
        let plain = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        var out = ""
        var lastWasSpace = true
        for scalar in plain.unicodeScalars {
            if CharacterSet.alphanumerics.contains(scalar) {
                out.unicodeScalars.append(scalar)
                lastWasSpace = false
            } else if !lastWasSpace {
                out.append(" ")
                lastWasSpace = true
            }
        }
        if out.hasSuffix(" ") { out.removeLast() }
        return out
    }
}
