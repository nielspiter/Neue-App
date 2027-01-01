import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/menu.ts)

struct MenuAnalysis: Codable, Equatable {
    var isMenu: Bool
    var restaurant: RestaurantInfo
    var currency: String
    var top: [TopDish]
    var avoid: [AvoidDish]
    var allergenNote: String
    var tip: String
    /// Alle Gerichte, die die KI auf der Karte gelesen hat (so kann man prüfen, ob sie richtig gelesen hat).
    var dishesRead: [String]
    /// Passung jedes gelesenen Gerichts (gleiche Reihenfolge); leer bei älteren Auswertungen.
    var dishFits: [DishFit]
    /// Nachfrage zu den eigenen Allergien in der Sprache der Karte, dazu die Übersetzung. Leer ohne Allergie.
    var allergyQuestion: String
    var allergyQuestionTranslation: String
    /// Was auf dem Foto ist: "menu", "drinks_menu" oder "not_menu" (Fahrplan, Kassenbon, Rechnung …). Fehlt bei älteren.
    var documentType: String
    /// Legende der Kürzel, nur wenn sie auf dem Foto steht („H“ = „Schalenfrüchte“). Leer = nichts erklärt, dann keine Annahme.
    var legend: [Kuerzel]
    /// Allergien, die der übersetzte Satz wirklich nennt (Kennungen); `nil` bei älteren Auswertungen.
    var allergyQuestionNames: [String]?
    /// Notiz an der Kamera im Wortlaut (vom Vermittler zurückgegeben) und was der KI-Dienst darin gelesen hat; `nil` bei älteren Auswertungen.
    var userNote: String?
    var noteCheck: NoteCheck?

    enum CodingKeys: String, CodingKey {
        case isMenu = "is_menu", restaurant, currency, top, avoid, allergenNote = "allergen_note", tip
        case dishesRead = "dishes_read", dishFits = "dish_fits", allergyQuestion = "allergy_question"
        case allergyQuestionTranslation = "allergy_question_translation", documentType = "document_type"
        case legend, allergyQuestionNames = "allergy_question_names", userNote = "user_note", noteCheck = "note_check"
    }

    init(isMenu: Bool, restaurant: RestaurantInfo, currency: String, top: [TopDish], avoid: [AvoidDish],
         allergenNote: String, tip: String, dishesRead: [String] = [], allergyQuestion: String = "",
         allergyQuestionTranslation: String = "", documentType: String = "menu", dishFits: [DishFit] = [],
         legend: [Kuerzel] = [], allergyQuestionNames: [String]? = nil, userNote: String? = nil, noteCheck: NoteCheck? = nil) {
        self.isMenu = isMenu
        self.restaurant = restaurant
        self.currency = currency
        self.top = top
        self.avoid = avoid
        self.allergenNote = allergenNote
        self.tip = tip
        self.dishesRead = dishesRead
        self.dishFits = dishFits
        self.allergyQuestion = allergyQuestion
        self.allergyQuestionTranslation = allergyQuestionTranslation
        self.documentType = documentType
        self.legend = legend
        self.allergyQuestionNames = allergyQuestionNames
        self.userNote = userNote
        self.noteCheck = noteCheck
    }

    /// Neue Felder sind freiwillig, damit gespeicherte Besuche aus älteren Versionen weiter lesbar bleiben.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isMenu = try c.decode(Bool.self, forKey: .isMenu)
        restaurant = try c.decode(RestaurantInfo.self, forKey: .restaurant)
        currency = try c.decodeIfPresent(String.self, forKey: .currency) ?? "EUR"
        top = try c.decodeIfPresent([TopDish].self, forKey: .top) ?? []
        avoid = try c.decodeIfPresent([AvoidDish].self, forKey: .avoid) ?? []
        allergenNote = try c.decodeIfPresent(String.self, forKey: .allergenNote) ?? ""
        tip = try c.decodeIfPresent(String.self, forKey: .tip) ?? ""
        dishesRead = try c.decodeIfPresent([String].self, forKey: .dishesRead) ?? []
        dishFits = try c.decodeIfPresent([DishFit].self, forKey: .dishFits) ?? []
        allergyQuestion = try c.decodeIfPresent(String.self, forKey: .allergyQuestion) ?? ""
        allergyQuestionTranslation = try c.decodeIfPresent(String.self, forKey: .allergyQuestionTranslation) ?? ""
        documentType = try c.decodeIfPresent(String.self, forKey: .documentType) ?? "menu"
        legend = try c.decodeIfPresent([Kuerzel].self, forKey: .legend) ?? []
        allergyQuestionNames = try c.decodeIfPresent([String].self, forKey: .allergyQuestionNames)
        userNote = try c.decodeIfPresent(String.self, forKey: .userNote)
        noteCheck = try c.decodeIfPresent(NoteCheck.self, forKey: .noteCheck)
    }

    /// Brauchbar = eine Speisekarte mit mindestens einem Vorschlag. Sonst kostet das Foto keine Gratis-Analyse.
    var isUsable: Bool { isMenu && documentType != "not_menu" && !top.isEmpty }

    /// Die Karte wurde gelesen, aber alle Vorschläge widersprechen den eigenen Angaben.
    var hasNoFittingDish: Bool { isMenu && documentType != "not_menu" && top.isEmpty && !avoid.isEmpty }

    /// Zweite Prüfung auf dem Gerät: Ein Vorschlag, der laut KI-Dienst, laut Wortliste (`Allergenpruefung`) oder laut Kürzel der Karte
    /// einer Einschränkung widerspricht oder dessen Hauptzutat unter „Mag ich nicht“ steht, fliegt aus den Top 3 und landet unter
    /// „Lieber nicht“. Beide Prüfungen können etwas übersehen: Kein Treffer heißt nie „verträglich“, deshalb bleibt „nachfragen“.
    /// Die Notiz an der Kamera zählt dabei wie das Profil.
    func respecting(_ profil: DinerProfile) -> MenuAnalysis {
        let profile = profil.fuer(self)
        guard profile.hasRules else { return self }
        var copy = self
        var kept: [TopDish] = []
        var removedNames = Set<String>()
        for dish in top {
            guard let reason = objection(to: dish, profile: profile) else {
                kept.append(dish)
                continue
            }
            let hinweise = allergiehinweise(name: dish.originalName.isEmpty ? dish.dish : dish.originalName, dish: dish, profile: profile)
            copy.avoid.insert(AvoidDish(dish: dish.dish, reason: reason, karte: dish.originalName, hinweise: hinweise.isEmpty ? nil : hinweise), at: 0)
            removedNames.formUnion([dish.dish.lowercased(), dish.originalName.lowercased()])
        }
        copy.top = kept.enumerated().map { index, dish in
            var dish = dish
            dish.rank = index + 1
            return dish
        }
        // Auch in „Alle Gerichte“ steht ein aussortiertes Gericht nie mehr unter „Passt gut“.
        copy.dishFits = dishFits.map { item in
            var item = item
            if removedNames.contains(item.name.lowercased()) || objection(to: item, profile: profile) != nil { item.fit = "clash" } else if item.fit == "clash", profile.nurErnaehrung(angebot(item)) { item.fit = "ok" }
            return item
        }
        return copy
    }

    /// Namen aller Gerichte, die nach den heutigen Angaben nicht passen (auch bei gespeicherten Besuchen), klein geschrieben.
    func clashingNames(_ profile: DinerProfile) -> Set<String> {
        guard profile.hasRules else { return [] }
        var names = Set(dishFits.filter { objection(to: $0, profile: profile) != nil }.map { $0.name.lowercased() })
        for dish in top where objection(to: dish, profile: profile) != nil { names.formUnion([dish.dish.lowercased(), dish.originalName.lowercased()]) }
        names.formUnion(dishesRead.filter { objection(to: DishFit(name: $0, fit: "ok"), profile: profile) != nil }.map { $0.lowercased() })
        return names
    }

    /// Dieselbe Zeile aus der Liste aller Gerichte; dort stehen oft Beschreibung und Kürzel, die beim Vorschlag fehlen.
    func listEntry(for dish: TopDish) -> DishFit? {
        let names = Set([dish.originalName, dish.dish].map { $0.lowercased() }.filter { !$0.isEmpty })
        return dishFits.first { names.contains($0.name.lowercased()) }
    }

    /// Kürzel eines Vorschlags, die auf dem Foto nicht erklärt sind.
    func unexplainedCodes(_ dish: TopDish) -> [String] {
        Allergenpruefung.unerklaert(dish.codes + (listEntry(for: dish)?.codes ?? []), legende: legend)
    }

    /// Stehen auf der Karte irgendwo Kürzel ohne Erklärung?
    var hasUnexplainedCodes: Bool {
        !Allergenpruefung.unerklaert(top.flatMap(\.codes) + dishFits.flatMap(\.codes), legende: legend).isEmpty
    }

    /// Warum ein Vorschlag nicht zu den eigenen Angaben passt; `nil` = kein Einwand.
    func objection(to dish: TopDish, profile: DinerProfile) -> String? {
        // Bietet die Karte das Gericht vegan an, meldet der Dienst zu Recht Milch oder Fleisch der üblichen Fassung. Das zählt dann nur für Allergien.
        let angebot = angebot(dish)
        let forbidden = Set(profile.restrictions.filter { !$0.erfuellt(von: angebot) }.flatMap(\.forbiddenContents))
        if dish.contains.contains(where: { forbidden.contains($0) }) { return T("avoid.restriction") }
        let entry = listEntry(for: dish)
        let description = [dish.printedDescription, entry?.printedDescription ?? ""] + dish.watchOut
        if let found = Self.found(profile, names: [dish.dish, dish.originalName], description: description,
                                  codes: Allergenpruefung.kennungen(dish.codes + (entry?.codes ?? []), legende: legend),
                                  karte: Allergenpruefung.kartenwort(kuerzel: dish.codes + (entry?.codes ?? []), legende: legend)) { return found }
        let reported = dish.mainDislikes.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        let found = reported.isEmpty ? Dislikes.found(profile.dislikes, in: [dish.dish, dish.originalName]) : reported
        if !found.isEmpty { return T("avoid.dislike", found.joined(separator: ", ")) }
        // Der KI-Dienst nennt dasselbe Gericht in der Liste unpassend: Die Warnung gilt auch für den Vorschlag.
        return entry?.fit == "clash" && !profile.nurErnaehrung(angebot) ? T("avoid.restriction") : nil
    }

    private func objection(to item: DishFit, profile: DinerProfile) -> String? {
        if let found = Self.found(profile, names: [item.name], description: [item.printedDescription],
                                  codes: Allergenpruefung.kennungen(item.codes, legende: legend), karte: Allergenpruefung.kartenwort(kuerzel: item.codes, legende: legend)) { return found }
        let disliked = Dislikes.found(profile.dislikes, in: [item.name])
        return disliked.isEmpty ? nil : T("avoid.dislike", disliked.joined(separator: ", "))
    }

    /// Treffer der Wortliste oder der Kürzel, dazu Allergien, die man selbst eingetippt hat.
    private static func found(_ profile: DinerProfile, names: [String], description: [String], codes: Set<String>, karte: Allergenpruefung.Kartenwort) -> String? {
        if let restriction = Allergenpruefung.widerspruch(profile.restrictions, name: names, beschreibung: description, kuerzel: codes, karte: karte) {
            return restriction.usuallyContained
        }
        if profile.schwanger, Allergenpruefung.trifft("raw", in: Allergenpruefung.suchtext(name: names, beschreibung: description)) { return T("avoid.pregnancy") }
        let texte = Allergenpruefung.suchtext(name: names, beschreibung: description)
        let typed = profile.otherAllergies.filter { !Dislikes.found([$0], in: names + description, isAllergy: true).isEmpty || Zutat.steckt($0, in: texte) }
        return typed.isEmpty ? nil : T("avoid.usual", typed.joined(separator: ", "))
    }

    /// Aufgeräumt: höchstens drei Vorschläge nach Rang, Werte in sinnvollen Grenzen.
    var cleaned: MenuAnalysis {
        var copy = self
        copy.top = top
            .sorted { $0.rank < $1.rank }
            .prefix(3)
            .enumerated()
            .map { index, dish in
                var dish = dish
                dish.rank = index + 1
                dish.fitScore = min(max(dish.fitScore, 0), 100)
                dish.price = max(dish.price, 0)
                let low = max(dish.kcalLow, 0), high = max(dish.kcalHigh, 0)
                dish.kcalLow = min(low, high)
                dish.kcalHigh = max(low, high)
                dish.orderTips = Array(dish.orderTips.filter { !$0.isEmpty }.prefix(3))
                dish.tags = Array(dish.tags.filter { !$0.isEmpty }.prefix(4))
                return dish
            }
        copy.avoid = Array(avoid.prefix(3))
        var seen = Set<String>()
        copy.dishesRead = dishesRead
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
        // Die drei Vorschläge stehen immer in der Liste, auch wenn die KI sie dort vergessen hat.
        for dish in copy.top where !seen.contains((dish.showsOriginal ? dish.originalName : dish.dish).lowercased()) {
            let name = dish.showsOriginal ? dish.originalName : dish.dish
            seen.insert(name.lowercased())
            copy.dishesRead.append(name)
        }
        var fitSeen = Set<String>()
        copy.dishFits = dishFits
            .map { item in
                var item = item
                item.name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
                return item
            }
            .filter { !$0.name.isEmpty && fitSeen.insert($0.name.lowercased()).inserted }
        copy.allergyQuestion = allergyQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.allergyQuestionTranslation = allergyQuestionTranslation.trimmingCharacters(in: .whitespacesAndNewlines)
        return copy
    }
}

/// Findet „Mag ich nicht“-Einträge im Namen eines Gerichts: „Pilze“ in „Pilzrisotto“ und „Steinpilze“.
/// Übersetzen kann das iPhone nicht („funghi“); dafür meldet der KI-Dienst die Einträge in `main_dislikes`.
enum Dislikes {
    private static let without: Set<String> = ["ohne", "without", "no", "senza", "sans", "sin"]

    /// - Parameter isAllergy: Bei einer Allergie lieber einmal zu viel: Auch „Trüffelöl“ zählt als Trüffel und „Zuckermais“ als Mais.
    static func found(_ dislikes: [String], in names: [String], isAllergy: Bool = false) -> [String] {
        let texts = names.map(words)
        let prepared = Allergenpruefung.suchtext(name: [], beschreibung: names)
        return dislikes.filter { entry in
            let term = words(entry)
            guard !term.isEmpty else { return false }
            // „Nüsse“ steckt auch in „Walnusssoße“ und „Ei“ in „Rührei“: Dafür zählen die offenen Wörter der Wortliste, nicht die Gerichte.
            if term.count == 1, let code = categories[term[0]], Allergenpruefung.trifft(code, in: prepared, nurOffen: true) { return true }
            return texts.contains { term.count == 1 ? hasWord(term[0], in: $0, isAllergy: isAllergy) : hasPhrase(term, in: $0) }
        }
    }

    /// Sammelwörter in acht Sprachen und die Kennung dazu.
    private static let categories: [String: String] = {
        let lists = [
            "tree_nuts": "nusse nuss nuts nut noix noci noce nueces nuez nozes noz noten noot orzechy orzech",
            "egg": "ei eier egg eggs oeuf oeufs uovo uova huevo huevos ovo ovos eieren jajko jajka jaja",
            "fish": "fisch fish poisson pescado pesce peixe vis ryba ryby",
            "seafood": "meeresfruchte seafood marisco mariscos",
            "dairy": "milch milk lait leche latte leite melk mleko"
        ]
        var result: [String: String] = [:]
        for (code, list) in lists { for word in list.split(separator: " ") { result[String(word)] = code } }
        return result
    }()

    private static func words(_ text: String) -> [String] {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    /// Mehrzahl abschneiden, nie unter vier Buchstaben: „pilze“ wird „pilz“.
    private static func stem(_ word: String) -> String {
        for ending in ["en", "es", "e", "n", "s"] where word.hasSuffix(ending) && word.count - ending.count >= 4 {
            return String(word.dropLast(ending.count))
        }
        return word
    }

    /// Endet zufällig gleich: „Schwein“ ist kein Wein.
    private static let falseEnds: [String: String] = ["wein": "schwein", "reis": "preis", "rice": "price"]

    private static func isEnd(_ term: String, of word: String) -> Bool {
        guard term.count >= 4, word.hasSuffix(term) else { return false }
        return falseEnds[term].map { !word.hasSuffix($0) } ?? true
    }

    private static func hasWord(_ term: String, in text: [String], isAllergy: Bool) -> Bool {
        let root = stem(term)
        return text.indices.contains { index in
            let word = text[index]
            // Kurze Wörter nur ganz („Ei“ steckt sonst in „Wein“), lange auch in zusammengesetzten.
            let matches = word == term || (root.count >= 4 && word.hasPrefix(root)) || (term.count >= 5 && word.contains(term))
                || (isAllergy && isEnd(term, of: word))
            guard matches else { return false }
            if index > 0, without.contains(text[index - 1]) { return false }
            if isAllergy { return true }
            // „Olivenöl“ und „olive oil“ sind keine Oliven.
            let isOil = word.hasSuffix("ol") && !term.hasSuffix("ol")
            let oilFollows = index + 1 < text.count && ["oil", "ol"].contains(text[index + 1])
            return !isOil && !oilFollows
        }
    }

    private static func hasPhrase(_ term: [String], in text: [String]) -> Bool {
        guard text.count >= term.count else { return false }
        return (0...(text.count - term.count)).contains { start in
            Array(text[start..<(start + term.count)]) == term && !(start > 0 && without.contains(text[start - 1]))
        }
    }
}

/// Wie gut ein gelesenes Gericht passt („alle Gerichte nach Passung“).
struct DishFit: Codable, Equatable, Hashable {
    var name: String
    var fit: String
    /// Kürzel hinter dem Namen, wie gedruckt; leer = keine gelesen (nie „ohne Allergene“).
    var codes: [String]
    /// Gedruckte Zutaten unter dem Namen; leer, wenn die Karte nur den Namen nennt.
    var printedDescription: String

    enum CodingKeys: String, CodingKey { case name, fit, codes, printedDescription = "description" }

    init(name: String, fit: String, codes: [String] = [], printedDescription: String = "") {
        self.name = name
        self.fit = fit
        self.codes = codes
        self.printedDescription = printedDescription
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        fit = try c.decode(String.self, forKey: .fit)
        codes = try c.decodeIfPresent([String].self, forKey: .codes) ?? []
        printedDescription = try c.decodeIfPresent(String.self, forKey: .printedDescription) ?? ""
    }

    enum Group: String, CaseIterable {
        case top, good, ok, poor, clash
        var title: String { T("allDishes.\(rawValue)") }
        /// „Passt gut“ steht nie allein, solange etwas zu fragen ist.
        func title(asking: Bool) -> String { asking && (self == .good || self == .ok) ? title + ", " + T("result.askfirst") : title }
    }
}

extension MenuAnalysis {
    /// Alle gelesenen Gerichte, gruppiert nach Passung. Die Top 3 stehen immer oben, Gerichte,
    /// die auf dem iPhone gegen die Einschränkungen verstoßen, immer unten.
    func groupedDishes(clashing: Set<String> = []) -> [DishGroup] {
        guard !dishFits.isEmpty else { return [] }
        let topNames = Set(top.flatMap { [$0.dish.lowercased(), $0.originalName.lowercased()] })
        let avoidNames = Set(avoid.map { $0.dish.lowercased() })
        var groups: [DishFit.Group: [String]] = [:]
        for item in dishFits {
            let lower = item.name.lowercased()
            let group: DishFit.Group
            if clashing.contains(lower) { group = .clash }
            else if topNames.contains(lower) { group = .top }
            else if avoidNames.contains(lower) || item.fit == "clash" { group = .clash }
            else { group = DishFit.Group(rawValue: item.fit) ?? .ok }
            groups[group, default: []].append(item.name)
        }
        // Die Vorschläge in der Reihenfolge des Ergebnisses, der beste zuerst.
        groups[.top]?.sort { place($0) < place($1) }
        return DishFit.Group.allCases.compactMap { group in
            guard let names = groups[group], !names.isEmpty else { return nil }
            return DishGroup(group: group, names: names)
        }
    }

    private func place(_ name: String) -> Int {
        let lower = name.lowercased()
        return top.firstIndex { $0.dish.lowercased() == lower || $0.originalName.lowercased() == lower } ?? top.count
    }
}

struct DishGroup: Identifiable, Equatable {
    var group: DishFit.Group
    var names: [String]
    var id: String { group.rawValue }
}

struct RestaurantInfo: Codable, Equatable {
    var name: String
    var cuisine: String
    var menuLanguage: String

    enum CodingKeys: String, CodingKey {
        case name, cuisine, menuLanguage = "menu_language"
    }
}

struct TopDish: Codable, Equatable, Hashable, Identifiable {
    var id: Int { rank }
    var rank: Int
    var dish: String
    var originalName: String
    var price: Double
    var fitScore: Int
    var why: String
    var tags: [String]
    var kcalLow: Int
    var kcalHigh: Int
    var protein: String
    var orderTips: [String]
    var orderPhrase: String
    var orderPhraseTranslation: String
    var watchOut: [String]
    /// Wie sicher die Einschätzung ist: "high", "medium" oder "low" (z. B. bei unbekannter Soße).
    var certainty: String
    var certaintyReason: String
    /// Erkennbare Bestandteile laut Karte und Gerichtsname (z. B. "meat", "pork", "dairy"); leer = unbekannt.
    var contains: [String]
    /// Kurzer Name für Knopf und Teller, z. B. „Grillhähnchen“; leer, solange der Dienst ihn nicht liefert.
    var shortName: String
    /// Einträge aus „Mag ich nicht“, die hier eine Hauptzutat sind (meldet der KI-Dienst); leer bei älteren Auswertungen.
    var mainDislikes: [String]
    /// Beschreibung, wie sie auf der Karte steht; leer, wenn sie nur den Namen nennt.
    var printedDescription: String
    /// Kürzel hinter dem Gericht, wie gedruckt („A, C, G“); leer = keine gelesen (nie „ohne Allergene“).
    var codes: [String]

    enum CodingKeys: String, CodingKey {
        case rank, dish, price, why, tags, protein, certainty, contains
        case originalName = "original_name", fitScore = "fit_score", kcalLow = "kcal_low", kcalHigh = "kcal_high"
        case orderTips = "order_tips", orderPhrase = "order_phrase", orderPhraseTranslation = "order_phrase_translation"
        case watchOut = "watch_out", certaintyReason = "certainty_reason", shortName = "short_name"
        case mainDislikes = "main_dislikes", printedDescription = "description", codes
    }

    init(rank: Int, dish: String, originalName: String, price: Double, fitScore: Int, why: String, tags: [String],
         kcalLow: Int, kcalHigh: Int, protein: String, orderTips: [String], orderPhrase: String,
         orderPhraseTranslation: String, watchOut: [String], certainty: String = "medium", certaintyReason: String = "",
         contains: [String] = [], shortName: String = "", mainDislikes: [String] = [],
         printedDescription: String = "", codes: [String] = []) {
        self.rank = rank
        self.dish = dish
        self.originalName = originalName
        self.price = price
        self.fitScore = fitScore
        self.why = why
        self.tags = tags
        self.kcalLow = kcalLow
        self.kcalHigh = kcalHigh
        self.protein = protein
        self.orderTips = orderTips
        self.orderPhrase = orderPhrase
        self.orderPhraseTranslation = orderPhraseTranslation
        self.watchOut = watchOut
        self.certainty = certainty
        self.certaintyReason = certaintyReason
        self.contains = contains
        self.shortName = shortName
        self.mainDislikes = mainDislikes
        self.printedDescription = printedDescription
        self.codes = codes
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        rank = try c.decode(Int.self, forKey: .rank)
        dish = try c.decode(String.self, forKey: .dish)
        originalName = try c.decodeIfPresent(String.self, forKey: .originalName) ?? ""
        price = try c.decodeIfPresent(Double.self, forKey: .price) ?? 0
        fitScore = try c.decodeIfPresent(Int.self, forKey: .fitScore) ?? 0
        why = try c.decodeIfPresent(String.self, forKey: .why) ?? ""
        tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
        kcalLow = try c.decodeIfPresent(Int.self, forKey: .kcalLow) ?? 0
        kcalHigh = try c.decodeIfPresent(Int.self, forKey: .kcalHigh) ?? 0
        protein = try c.decodeIfPresent(String.self, forKey: .protein) ?? "medium"
        orderTips = try c.decodeIfPresent([String].self, forKey: .orderTips) ?? []
        orderPhrase = try c.decodeIfPresent(String.self, forKey: .orderPhrase) ?? ""
        orderPhraseTranslation = try c.decodeIfPresent(String.self, forKey: .orderPhraseTranslation) ?? ""
        watchOut = try c.decodeIfPresent([String].self, forKey: .watchOut) ?? []
        certainty = try c.decodeIfPresent(String.self, forKey: .certainty) ?? "medium"
        certaintyReason = try c.decodeIfPresent(String.self, forKey: .certaintyReason) ?? ""
        contains = try c.decodeIfPresent([String].self, forKey: .contains) ?? []
        shortName = try c.decodeIfPresent(String.self, forKey: .shortName) ?? ""
        mainDislikes = try c.decodeIfPresent([String].self, forKey: .mainDislikes) ?? []
        printedDescription = try c.decodeIfPresent(String.self, forKey: .printedDescription) ?? ""
        codes = try c.decodeIfPresent([String].self, forKey: .codes) ?? []
    }

    /// Kurzer Name, der auf eine Zeile oder einen Teller passt: vom Dienst, sonst der ganze Name, wenn er kurz ist. `nil` = zu lang.
    var buttonName: String? {
        for name in [shortName, dish] {
            let text = name.trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty, text.count <= 18 { return text }
        }
        return nil
    }

    /// Was auf dem Teller im Ergebnis steht: der Name, wie er auf der Karte gedruckt ist.
    var printedName: String { showsOriginal ? originalName : dish }

    /// Eine Zeile zur Einordnung: „Passt super, eher leicht, viel Eiweiß.“
    var summary: String { summary(asking: false) }
    func summary(asking: Bool) -> String {
        var parts = [MenuInsights.fitWord(fitScore)]
        if asking { parts.append(T("result.askfirst")) }
        if let heaviness { parts.append(heaviness.title.lowercasedFirst) }
        parts.append(T("protein.\(["low", "medium", "high"].contains(protein) ? protein : "medium")").lowercasedFirst)
        return parts.joined(separator: ", ") + "."
    }

    /// Nur die Eigenschaften, wenn das Lob schon oben steht: „Eher leicht, viel Eiweiß.“
    var traits: String {
        let eiweiss = T("protein.\(["low", "medium", "high"].contains(protein) ? protein : "medium")")
        guard let heaviness else { return eiweiss + "." }
        return heaviness.title + ", " + eiweiss.lowercasedFirst + "."
    }

    /// Lob und Eigenschaften über dem Teller: „Passt super: eher leicht, etwas Eiweiß“.
    var praise: String {
        let eiweiss = T("protein.\(["low", "medium", "high"].contains(protein) ? protein : "medium")")
        let teile = [heaviness?.title, eiweiss].compactMap { $0?.lowercasedFirst }
        return MenuInsights.fitWord(fitScore) + ": " + teile.joined(separator: ", ")
    }

    /// Was in der Zeile steht: „Passt super, erst fragen“ oder „Passt super, laut Karte vegan“.
    func shortReason(_ person: DinerProfile) -> String {
        if !person.mustAsk, let angabe = person.lautKarte { return MenuInsights.fitWord(fitScore) + ", " + T("result.card.says", angabe.short) }
        // Ist nur die Ernährung offen und bietet die Karte es an, steht da, was zu tun ist.
        if let angebot = person.moeglich, !person.fragtAmKnopf { return MenuInsights.fitWord(fitScore) + ", " + T("result.card.possible", angebot.short) }
        return shortReason(asking: person.mustAsk)
    }

    /// Kurzer Grund für die Zeilen unter dem Teller: „Passt super, viel Eiweiß“. Ohne viel Eiweiß zählt, wie schwer es ist.
    /// Muss gefragt werden, steht das statt der Eigenschaft: „Passt super, erst fragen“.
    var shortReason: String { shortReason(asking: false) }
    func shortReason(asking: Bool) -> String {
        if asking { return MenuInsights.fitWord(fitScore) + ", " + T("result.askfirst") }
        let eigenschaft = protein == "high" ? T("protein.high") : heaviness?.title
        return [MenuInsights.fitWord(fitScore), eigenschaft?.lowercasedFirst].compactMap { $0 }.joined(separator: ", ")
    }

    /// Lob und Allergie in einem Satz: „Passt super, aber erst fragen: Nüsse bei allen Gerichten unklar“.
    func verdict(asking allergies: [Restriction], and others: [String] = []) -> String {
        T(fitScore >= MenuInsights.goodFit ? "result.verdict" : "result.verdict.weak", MenuInsights.fitWord(fitScore), Restriction.list(allergies, and: others))
    }

    /// Grobe Stufe statt Scheinzahl: leicht, mittel oder schwer (aus der Mitte der Spanne).
    var heaviness: Heaviness? {
        guard kcalHigh > 0 else { return nil }
        let middle = kcalLow > 0 ? (kcalLow + kcalHigh) / 2 : kcalHigh
        switch middle {
        case ..<500: return .light
        case ..<850: return .medium
        default: return .heavy
        }
    }

    /// Name auf der Karte anzeigen, wenn er sich von der Übersetzung unterscheidet.
    var showsOriginal: Bool {
        !originalName.isEmpty && originalName.caseInsensitiveCompare(dish) != .orderedSame
    }
}

enum Heaviness: String {
    case light, medium, heavy
    var title: String { T("heaviness.\(rawValue)") }
}

struct AvoidDish: Codable, Equatable, Hashable {
    var dish: String
    var reason: String
    /// Nur bei hier aussortierten Vorschlägen: Name, wie er auf der Karte steht, und die Allergie-Gründe. Fehlt bei älteren.
    var karte: String?
    var hinweise: [Allergiehinweis]?
}

// MARK: - Profil aus dem Fragebogen

enum DinerGoal: String, CaseIterable, Identifiable {
    case lighter, muscle, balanced
    var id: String { rawValue }

    var title: String { T("goal.\(rawValue)") }
    var subtitle: String { T("goal.\(rawValue).sub") }
    /// Zwei, drei Worte auf dem Teller, damit man vor dem Tippen weiß, was gemeint ist.
    var shortReason: String { T("goal.\(rawValue).short") }
    var symbol: String {
        switch self {
        case .lighter: return "leaf.fill"
        case .muscle: return "dumbbell.fill"
        case .balanced: return "scalemass.fill"
        }
    }
    /// Begriff für die KI.
    var promptValue: String { rawValue }
}

enum Restriction: String, CaseIterable, Identifiable {
    case vegetarian, vegan, gluten, lactose, nuts, peanuts, seafood, egg, soy, sesame, celery, mustard, lupin, sulphites, pork
    var id: String { rawValue }

    /// Bestandteile (Kennungen aus `menu.ts`, Feld `contains`), die bei dieser Einschränkung nie in die Top 3 dürfen.
    var forbiddenContents: [String] {
        switch self {
        case .vegetarian: return ["meat", "pork", "poultry", "fish", "seafood", "animal_derived"]
        case .vegan: return ["meat", "pork", "poultry", "fish", "seafood", "animal_derived", "dairy", "egg", "honey"]
        case .gluten: return ["gluten"]
        case .lactose: return ["dairy"]
        case .nuts: return ["tree_nuts"]
        case .peanuts: return ["peanuts"]
        case .seafood: return ["fish", "seafood"]
        case .egg: return ["egg"]
        case .soy: return ["soy"]
        case .sesame: return ["sesame"]
        case .celery: return ["celery"]
        case .mustard: return ["mustard"]
        case .lupin: return ["lupin"]
        case .sulphites: return ["sulphites"]
        case .pork: return ["pork"]
        }
    }

    /// Echte Allergie oder Unverträglichkeit: dann fragt der Satz für das Personal immer nach.
    var isAllergy: Bool {
        switch self {
        case .vegetarian, .vegan, .pork: return false
        default: return true
        }
    }

    /// Reicht es dieser Ernährung, wenn das Gericht vegan oder vegetarisch ist? Für Allergien reicht es nie.
    func erfuellt(von angabe: Restriction?) -> Bool {
        guard angabe == .vegan || angabe == .vegetarian else { return false }
        return self == .pork || self == .vegetarian || (self == .vegan && angabe == .vegan)
    }

    /// Kennung für die Meldung zur Notiz (`needs`).
    var kennung: String { self == .vegetarian || self == .vegan ? rawValue : forbiddenContents[0] }

    var title: String { T("restriction.\(rawValue)") }
    /// Kurzes Wort für Sätze: „Nüsse“, „Gluten“; bei Ernährungsweisen „vegetarisch“.
    var short: String { T("restriction.short.\(rawValue)") }
    /// Kurze Wörter mit Komma, z. B. „Nüsse, Sesam“.
    static func list(_ items: [Restriction], and others: [String] = []) -> String { (items.map(\.short) + others).joined(separator: ", ") }

    /// Grund unter „Lieber nicht“, wenn die Prüfung am Gerät etwas findet: „Enthält üblicherweise Nüsse“.
    var usuallyContained: String {
        switch self {
        case .vegetarian, .vegan: return T("avoid.usual.animal")
        default: return T("avoid.usual", short)
        }
    }
    var symbol: String {
        switch self {
        case .vegetarian: return "carrot.fill"
        case .vegan: return "leaf.circle.fill"
        case .gluten: return "laurel.leading"
        case .lactose: return "drop.fill"
        case .nuts: return "allergens"
        case .peanuts: return "allergens.fill"
        case .seafood: return "fish.fill"
        case .egg: return "oval.portrait.fill"
        case .soy: return "leaf.arrow.triangle.circlepath"
        case .sesame: return "circle.grid.3x3.fill"
        case .celery: return "camera.macro"
        case .mustard: return "drop.halffull"
        case .lupin: return "camera.macro.circle"
        case .sulphites: return "wineglass"
        case .pork: return "nosign"
        }
    }
    var promptValue: String {
        switch self {
        case .vegetarian: return "vegetarian"
        case .vegan: return "vegan"
        case .gluten: return "gluten allergy/intolerance"
        case .lactose: return "lactose intolerance"
        case .nuts: return "tree nut allergy"
        case .peanuts: return "peanut allergy"
        case .seafood: return "no fish or seafood (allergy)"
        case .egg: return "egg allergy"
        case .soy: return "soy allergy"
        case .sesame: return "sesame allergy"
        case .celery: return "celery allergy"
        case .mustard: return "mustard allergy"
        case .lupin: return "lupin allergy"
        case .sulphites: return "sulphite intolerance (wine, dried fruit, some sauces)"
        case .pork: return "no pork"
        }
    }
}

/// Wie hungrig man gerade ist (auf dem Startbildschirm vor dem Foto einstellbar).
enum Hunger: String, CaseIterable, Identifiable {
    case light, normal, big
    var id: String { rawValue }
    var title: String { T("hunger.\(rawValue)") }
    /// Kurz für die Liste bei großer Schrift: „Groß“ statt „Großer Hunger“.
    var shortTitle: String { self == .big ? T("hunger.big.short") : title }
    /// Steht für sich allein, ohne Überschrift: „Normaler Hunger“ (neue Gestaltung).
    var zeilentext: String { T("hunger.line.\(rawValue)") }
    var promptValue: String {
        switch self {
        case .light: return "only a little hungry, a small dish or starter is fine"
        case .normal: return "normal"
        case .big: return "very hungry, wants a filling main dish"
        }
    }
    static let storageKey = "menuewahl.hunger"
}

struct DinerProfile: Equatable {
    var goal: DinerGoal
    var restrictions: [Restriction]
    /// Freie Einträge, was man nicht mag oder nicht verträgt (z. B. "Koriander", "Pilze").
    var dislikes: [String]
    /// Selbst eingetippte Allergien außerhalb der festen Liste (z. B. „Kiwi“): Danach wird immer gefragt.
    var otherAllergies: [String]
    // Nur für einen Besuch, aus der Notiz an der Kamera (`fuer`), nie im Profil gespeichert:
    var schwanger = false
    /// Wortlaut der Notiz, wenn die App ihn nicht ganz versteht: Dann steht er auf der Bestellkarte.
    var notiz = ""
    /// Der KI-Dienst stellt eine Rückfrage, nennt aber nicht, wonach.
    var frageOffen = false
    /// Der KI-Dienst hat nur den Anfang der Notiz gelesen.
    var notizZuLang = false
    /// „Vegan“ oder „vegetarisch“ steht beim Gericht auf der Karte und erledigt die Frage danach.
    var lautKarte: Restriction?
    /// Die Karte bietet das Gericht „vegan“ oder „vegetarisch“ nur an: Es bleibt bei der Nachfrage, und man bestellt es so.
    var moeglich: Restriction?

    init(goal: DinerGoal, restrictions: [Restriction], dislikes: [String] = [], otherAllergies: [String] = []) {
        self.otherAllergies = otherAllergies
        self.goal = goal
        self.restrictions = restrictions
        self.dislikes = dislikes
    }

    init(answers: OnboardingAnswers) {
        goal = DinerGoal(rawValue: answers["goal"] ?? "") ?? .balanced
        restrictions = answers.list("restrictions").compactMap(Restriction.init(rawValue:))
        dislikes = DinerProfile.parseDislikes(answers["dislikes"] ?? "")
        otherAllergies = DinerProfile.parseAllergies(answers["otherAllergies"] ?? "")
    }

    var allergies: [Restriction] { restrictions.filter(\.isAllergy) }
    /// Die eine Regel für jede Einschränkung: Allergie, Ernährung, kein Schwein, selbst Getipptes, Notiz. Was die Prüfung an einem Gericht
    /// findet, fliegt aus den Vorschlägen; was sie nicht findet, ist unklar, und dann heißt es „erst fragen“.
    var mustAsk: Bool { !zuFragen.isEmpty || !weiteresZuFragen.isEmpty }
    /// Allergie, Schwangerschaft oder Notiz: Danach fragt auch die Zeile über dem Knopf (Leitbild). Ernährung steht nur einmal, beim Lob.
    var fragtAmKnopf: Bool { !allergies.isEmpty || !weiteresZuFragen.isEmpty }
    /// Gibt es außer der Ernährung, die das Angebot der Karte erfüllt, keinen Grund gegen ein Gericht?
    func nurErnaehrung(_ angebot: Restriction?) -> Bool {
        !restrictions.isEmpty && restrictions.allSatisfy { $0.erfuellt(von: angebot) } && dislikes.isEmpty && weiteresZuFragen.isEmpty
    }
    /// Wonach gefragt wird; vegan schließt vegetarisch ein.
    var zuFragen: [Restriction] { restrictions.contains(.vegan) ? restrictions.filter { $0 != .vegetarian } : restrictions }
    var weiteresZuFragen: [String] {
        otherAllergies + (schwanger ? [T("ask.pregnancy")] : []) + (notiz.isEmpty ? [] : [T("ask.note")]) + (frageOffen ? [T("ask.allergies")] : [])
    }
    /// Alles, wonach gefragt wird, in Worten: „Nüsse, Sesam, Kiwi“.
    var allergyText: String { Restriction.list(zuFragen, and: weiteresZuFragen) }
    /// Vegan, vegetarisch oder kein Schwein; das Strengere geht vor.
    var diet: Restriction? { [.vegan, .vegetarian, .pork].first { restrictions.contains($0) } }
    var hasRules: Bool { !restrictions.isEmpty || !dislikes.isEmpty || !otherAllergies.isEmpty || schwanger }

    /// Alles, was wegbleiben soll, in Worten: „vegetarisch, ohne Nüsse, Sesam“. Leer ohne Einschränkung.
    var restrictionText: String {
        let diets = restrictions.filter { $0 == .vegetarian || $0 == .vegan }
        let without = restrictions.filter { $0 != .vegetarian && $0 != .vegan }
        var parts = diets.map(\.short)
        if !without.isEmpty || !otherAllergies.isEmpty { parts.append(T("profile.without", Restriction.list(without, and: otherAllergies))) }
        return parts.joined(separator: ", ")
    }

    /// Ziel und Einschränkungen in einer Zeile: „Leichter essen, ohne Nüsse“.
    var summary: String {
        restrictionText.isEmpty ? goal.title : goal.title + ", " + restrictionText
    }

    /// Alles, was wegbleiben soll, mit „Mag ich nicht“: „ohne Nüsse, lieber ohne Pilze“. Leer ohne Angaben.
    var limitText: String {
        let rather: String = dislikes.isEmpty ? "" : T("profile.rather", dislikes.joined(separator: ", "))
        return [restrictionText, rather].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Kommagetrennte Eingabe in saubere Einträge zerlegen (höchstens zehn, je höchstens 40 Zeichen).
    static func parseDislikes(_ text: String) -> [String] {
        Array(entries(text, letters: 40).prefix(10))
    }

    /// Selbst getippte Allergien: Hier fällt nichts weg und nichts wird gekürzt, sonst fragte der Satz fürs Personal nicht danach.
    /// „Kiwi und Mango“ sind zwei Allergien: Als ein Eintrag stünde im Satz fürs Personal nur die erste.
    static func parseAllergies(_ text: String) -> [String] {
        var rest: String = text
        for word in joiners { rest = rest.replacingOccurrences(of: word, with: ",", options: .caseInsensitive) }
        // „Kiwi. Mango“, aber nicht „z. B.“
        rest = rest.replacingOccurrences(of: "(?<=\\p{L}{3})\\.\\s", with: ",", options: .regularExpression)
        return entries(rest, letters: .max)
    }

    /// Bindewörter der acht Sprachen und Zeichen, mit denen man Allergien aufzählt.
    private static let joiners: [String] = [" und ", " oder ", " and ", " or ", " et ", " ou ", " y ", " o ", " e ", " en ", " i ", " lub ",
                                            "/", "+", "&", "•", "·"]

    private static func entries(_ text: String, letters: Int) -> [String] {
        var seen = Set<String>()
        return text.components(separatedBy: CharacterSet(charactersIn: ",;\n"))
            .map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(letters)) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
    }

    /// Angaben für die KI. Vegan schließt vegetarisch ein, doppelte Angaben fallen weg.
    func context(hunger: Hunger) -> [String: String] {
        var context: [String: String] = ["goal": goal.promptValue]
        var list = restrictions
        if list.contains(.vegan) { list.removeAll { $0 == .vegetarian } }
        if !list.isEmpty { context["restrictions"] = list.map(\.promptValue).joined(separator: ", ") }
        let allergies = list.filter(\.isAllergy)
        let named = allergies.map(\.promptValue) + otherAllergies.map { "allergy: " + $0 }
        if !named.isEmpty { context["allergies"] = named.joined(separator: ", ") }
        if !dislikes.isEmpty { context["dislikes"] = dislikes.joined(separator: ", ") }
        if hunger != .normal { context["hunger"] = hunger.promptValue }
        return context
    }

    /// Zurück in die Antworten schreiben (Änderung im Profil).
    func apply(to answers: inout OnboardingAnswers) {
        answers["goal"] = goal.rawValue
        answers["restrictions"] = restrictions.isEmpty ? "none" : restrictions.map(\.rawValue).joined(separator: ",")
        answers["dislikes"] = dislikes.joined(separator: ", ")
        answers["otherAllergies"] = otherAllergies.joined(separator: ", ")
    }
}

// MARK: - Gespeicherter Besuch (nur auf dem iPhone)

@Model
final class Visit {
    var date: Date = Date()
    var restaurantName: String = ""
    var cuisine: String = ""
    var menuLanguage: String = ""
    var currency: String = "EUR"
    /// Rang des gewählten Gerichts (1 bis 3), 0 = etwas anderes von der Karte, `nil` = noch nichts gewählt.
    var chosenRank: Int?
    var chosenDish: String = ""
    var chosenFit: Int = 0
    /// Den Namen des Restaurants hat man selbst eingetragen: Er bleibt, auch wenn ein neues Foto einen anderen liest.
    var hatEigenenNamen: Bool = false
    var usedWaiterCard: Bool = false
    var goalRaw: String = DinerGoal.balanced.rawValue
    /// Allergien, nach denen der gespeicherte Satz fragt (Kennungen mit Komma); `nil` = unbekannt (ältere Besuche).
    var askedAllergiesRaw: String?
    /// „liked“ oder „disliked“ nach dem Essen; leer = nicht bewertet. Fließt in die nächste Empfehlung.
    var tasteRaw: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    /// Weitere Seiten der Karte (JSON-Liste aus Bilddaten); `nil` = nur eine Seite.
    @Attribute(.externalStorage) var morePhotosData: Data?

    init(analysis: MenuAnalysis, goal: DinerGoal, photo: Data?, askedAllergies: [Restriction]? = nil, morePhotos: [Data] = []) {
        self.morePhotosData = morePhotos.isEmpty ? nil : try? JSONEncoder().encode(morePhotos)
        self.restaurantName = analysis.restaurant.name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.cuisine = analysis.restaurant.cuisine
        self.menuLanguage = analysis.restaurant.menuLanguage.lowercased()
        self.currency = analysis.currency.isEmpty ? "EUR" : analysis.currency
        self.goalRaw = goal.rawValue
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.askedAllergiesRaw = askedAllergies.map { $0.map(\.rawValue).joined(separator: ",") }
    }

    /// Alle Seiten der Karte in der Reihenfolge der Aufnahme.
    var photos: [Data] {
        [photo].compactMap { $0 } + (morePhotosData.flatMap { try? JSONDecoder().decode([Data].self, from: $0) } ?? [])
    }

    var askedAllergies: [Restriction]? {
        askedAllergiesRaw.map { $0.split(separator: ",").compactMap { Restriction(rawValue: String($0)) } }
    }

    /// Angaben für diesen Besuch: das heutige Profil und die Notiz von damals.
    func person(_ profil: DinerProfile) -> DinerProfile { analysis.map { profil.fuer($0, damals: askedAllergies) } ?? profil }

    /// Bestellkarte im Ergebnis und aus dem Verlauf: fragt nach allem, was heute im Profil steht und damals in der Notiz stand.
    func orderCard(for dish: TopDish, profile: DinerProfile) -> OrderCard {
        let alle = self.person(profile)
        let person = analysis?.person(alle, fuer: dish) ?? alle
        return OrderCard(dish: dish, language: menuLanguage, question: analysis?.allergyQuestion ?? "",
                         questionTranslation: analysis?.allergyQuestionTranslation ?? "",
                         askedAllergies: askedAllergies, allergies: person.allergies, named: analysis?.allergyQuestionNames,
                         otherAllergies: person.otherAllergies, diet: person.diet, schwanger: person.schwanger, notiz: person.notiz, frageOffen: person.frageOffen, moeglich: person.moeglich)
    }

    func orderCard(for dish: TopDish, allergies: [Restriction], otherAllergies: [String] = [], diet: Restriction? = nil) -> OrderCard {
        orderCard(for: dish, profile: DinerProfile(goal: .balanced, restrictions: allergies + [diet].compactMap { $0 }, otherAllergies: otherAllergies))
    }

    var analysis: MenuAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(MenuAnalysis.self, from: $0) }
    }

    var chosen: TopDish? {
        guard let chosenRank, chosenRank > 0 else { return nil }
        return analysis?.top.first { $0.rank == chosenRank }
    }

    /// Selbst eingetragener Name; ein leerer hebt den eigenen wieder auf.
    func umbenennen(_ name: String) {
        restaurantName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        hatEigenenNamen = !restaurantName.isEmpty
    }

    /// Dieser Besuch tritt an die Stelle eines älteren mit derselben Karte. Name, Wahl, Bewertung und Zeit bleiben; der ältere wird danach gelöscht.
    func ersetzt(_ alt: Visit) {
        if alt.hatEigenenNamen || restaurantName.isEmpty {
            restaurantName = alt.restaurantName
            hatEigenenNamen = alt.hatEigenenNamen
        }
        date = alt.date
        usedWaiterCard = alt.usedWaiterCard
        guard let rang = alt.chosenRank else { return }
        let namen = Set([alt.chosenDish, rang > 0 ? alt.chosen?.originalName ?? "" : ""].map { $0.lowercased() }.filter { !$0.isEmpty })
        // Steht das gewählte Gericht nicht mehr unter den Vorschlägen, bleibt es als selbst eingetragenes.
        if let gleiches = analysis?.top.first(where: { namen.contains($0.dish.lowercased()) || namen.contains($0.originalName.lowercased()) }), rang > 0 {
            choose(gleiches)
        } else {
            chooseOther(alt.chosenDish)
        }
        tasteRaw = alt.tasteRaw
    }

    func choose(_ dish: TopDish) {
        chosenRank = dish.rank
        chosenDish = dish.dish
        chosenFit = dish.fitScore
    }

    /// Etwas anderes von der Karte gegessen: zählt als Besuch mit Gericht, aber nicht zur Passung (dazu gibt es keine Schätzung).
    func chooseOther(_ name: String) {
        chosenRank = 0
        chosenDish = name
        chosenFit = 0
        tasteRaw = ""
    }

    /// Wahl zurücknehmen, z. B. wenn man nur den Satz angesehen hat.
    func clearChoice() {
        chosenRank = nil
        chosenDish = ""
        chosenFit = 0
        tasteRaw = ""
    }

    /// Name auf dem Teller: der kurze, sonst der ganze.
    var plateName: String { chosen?.buttonName ?? chosenDish }

    var displayName: String { restaurantName.isEmpty ? T("place.unknown") : restaurantName }
}

// MARK: - Bestellkarte

/// Inhalt der Bestellkarte. Ergebnis und Verlauf bauen sie auf demselben Weg, damit die Allergie-Nachfrage nirgends fehlt.
struct OrderCard: Identifiable, Equatable {
    let dish: TopDish
    /// Sprache der Speisekarte (z. B. „it“); leer = unbekannt.
    let language: String
    /// Nachfrage zu den Allergien in der Sprache der Karte, dazu die Übersetzung. Leer ohne eingestellte Allergie.
    let question: String
    let questionTranslation: String
    /// Eingestellte Allergien, nach denen die übersetzte Nachfrage nicht (oder nicht sicher) fragt: Sie stehen
    /// zusätzlich in der eigenen Sprache auf der Karte.
    let uncovered: [Restriction]
    let allergies: [Restriction]
    /// Selbst eingetippte Allergien; sie sind nicht übersetzt.
    let otherAllergies: [String]
    /// Vegetarisch, vegan oder kein Schwein: Dann fragt die Karte nach Brühe, Speck, Gelatine und Schmalz.
    let diet: Restriction?
    let schwanger: Bool
    /// Notiz im Wortlaut, wenn die App sie nicht ganz versteht; leer = nicht nötig.
    let notiz: String
    /// Die Karte bietet das Gericht so an („vegan erhältlich“): Dann bestellt der Satz diese Fassung.
    let moeglich: Restriction?

    var id: Int { dish.rank }

    /// - Parameter askedAllergies: Allergien, die bei der Auswertung eingestellt waren; `nil` = unbekannt.
    /// - Parameter named: Kennungen, die der übersetzte Satz laut KI-Dienst wirklich nennt; `nil` = nicht gemeldet.
    init(dish: TopDish, language: String, question: String, questionTranslation: String,
         askedAllergies: [Restriction]?, allergies: [Restriction], named: [String]? = nil, otherAllergies: [String] = [], diet: Restriction? = nil,
         schwanger: Bool = false, notiz: String = "", frageOffen: Bool = false, moeglich: Restriction? = nil) {
        self.moeglich = moeglich
        self.otherAllergies = otherAllergies
        self.diet = diet
        self.schwanger = schwanger
        self.notiz = notiz
        self.dish = dish
        self.language = language
        self.allergies = allergies
        let asked = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !allergies.isEmpty || !otherAllergies.isEmpty || schwanger || !notiz.isEmpty || frageOffen else {
            self.question = ""
            self.questionTranslation = ""
            uncovered = []
            return
        }
        // Bestellt die Karte eine andere Fassung, fragt der feste Satz nach dieser Fassung („Enthält diese Fassung …?“). Der übersetzte Satz des Dienstes meint
        // das normale Gericht; er bleibt nur, wenn er mehr nennt, als der feste Satz abdeckt.
        let sprachlich = AppLanguageChoice.supported.contains(String(language.prefix(2)).lowercased())
        if moeglich != nil, sprachlich, !allergies.isEmpty || !otherAllergies.isEmpty {
            let abgedeckt = Set(allergies.flatMap(\.forbiddenContents))
            let behalten = frageOffen || named.map { !abgedeckt.isSuperset(of: $0) } ?? true
            self.question = behalten ? asked : ""
            self.questionTranslation = self.question.isEmpty ? "" : questionTranslation.trimmingCharacters(in: .whitespacesAndNewlines)
            uncovered = allergies
            return
        }
        self.question = asked
        self.questionTranslation = asked.isEmpty ? "" : questionTranslation.trimmingCharacters(in: .whitespacesAndNewlines)
        if asked.isEmpty {
            uncovered = allergies
        } else {
            let known = Set(askedAllergies ?? [])
            uncovered = allergies.filter { allergy in
                // Meldet der KI-Dienst, was sein Satz nennt, zählt nur das; „Fisch“ allein deckt Meeresfrüchte nicht ab.
                named.map { !Set($0).isSuperset(of: allergy.forbiddenContents) } ?? !known.contains(allergy)
            }
        }
    }

    /// Der Satz zum Bestellen; ohne Satz der Name von der Karte.
    var sentence: String {
        if !dish.orderPhrase.isEmpty { return dish.orderPhrase }
        return dish.showsOriginal ? dish.originalName : dish.dish
    }

    /// Übersetzung des Satzes, wenn sie etwas Neues sagt.
    var translation: String? {
        let text = dish.orderPhraseTranslation
        return text.isEmpty || text == sentence ? nil : text
    }

    /// Nachfrage in der eigenen Sprache für Allergien, die der übersetzte Satz nicht nennt.
    var ownQuestion: String? {
        uncovered.isEmpty && otherAllergies.isEmpty ? nil : T(nachFassung("waiter.allergy.fallback"), Restriction.list(uncovered, and: otherAllergies))
    }

    /// Sprache der Karte, wenn die App sie spricht: Dann gibt es feste, geprüfte Sätze.
    private var fixedLanguage: String? {
        let code = String(language.prefix(2)).lowercased()
        return AppLanguageChoice.supported.contains(code) ? code : nil
    }

    /// Fester Satz in der Sprache der Karte für alles, was der übersetzte Satz nicht nennt. Eigene Einträge stehen darin, wie sie getippt wurden.
    /// Bekannte Zutaten stehen in der Sprache des Lokals, der Rest im Wortlaut.
    var fixedQuestion: String? {
        guard let fixedLanguage, ownQuestion != nil else { return nil }
        let names = uncovered.map { AppLanguageChoice.text("restriction.short.\($0.rawValue)", language: fixedLanguage) }
            + otherAllergies.map { Zutat.zu($0)?.name(fixedLanguage) ?? $0 }
        return AppLanguageChoice.text(nachFassung("waiter.allergy.fallback"), language: fixedLanguage, names.joined(separator: ", "))
    }

    /// Was unübersetzt auf der Karte steht und man selbst erklären muss.
    var unuebersetzt: String {
        guard fixedLanguage != nil else { return Restriction.list(uncovered, and: otherAllergies) }
        return otherAllergies.filter { Zutat.zu($0) == nil }.joined(separator: ", ")
    }

    /// Frage nach versteckten tierischen Zutaten: in der Sprache der Karte, wenn die App sie spricht, dazu in der eigenen.
    var dietQuestion: Frage? {
        diet.map { frage(moeglich.map { "waiter.diet.order.\($0.rawValue)" } ?? "waiter.diet.\($0.rawValue)") }
    }

    /// Steht vor allen Fragen: „Bitte in der veganen Variante …“. Danach fragt jeder feste Satz nach „dieser Fassung“; `nil` = das Gericht, wie es kommt.
    var fassung: Frage? { moeglich == nil ? nil : dietQuestion }

    private func nachFassung(_ schluessel: String) -> String { fassung == nil ? schluessel : schluessel + ".version" }

    /// Eine feste Frage in der Sprache der Karte und, wenn sie anders lautet, in der eigenen.
    struct Frage: Hashable {
        let text: String
        let own: String?
    }

    /// Fragen zu Ernährung, Schwangerschaft und Notiz, jede in der Sprache der Karte und in der eigenen.
    var weitereFragen: [Frage] {
        var fragen: [Frage] = []
        if fassung == nil, let dietQuestion { fragen.append(dietQuestion) }
        if schwanger { fragen.append(frage(nachFassung("waiter.pregnancy"))) }
        // Der Wortlaut ist nie übersetzt: Das steht in der Sprache des Lokals davor, und der Gast erfährt es auch.
        if !notiz.isEmpty {
            let fremd = fixedLanguage != AppLanguageChoice.current
            fragen.append(Frage(text: frage(nachFassung("waiter.note"), notiz).text, own: fremd ? T("waiter.note.own", notiz) : nil))
        }
        return fragen
    }

    private func frage(_ schluessel: String, _ einsatz: String...) -> Frage {
        func satz(_ vorlage: String) -> String { einsatz.isEmpty ? vorlage : String(format: vorlage, einsatz[0]) }
        let own = satz(T(schluessel))
        guard let fixedLanguage else { return Frage(text: own, own: nil) }
        let text = satz(AppLanguageChoice.text(schluessel, language: fixedLanguage))
        return Frage(text: text, own: text == own ? nil : own)
    }

    /// Zum Vorlesen: erst Satz und Nachfrage in der Sprache der Karte, dann der Rest in der eigenen Sprache (`nil`).
    var spoken: [(text: String, language: String?)] {
        var parts: [(text: String, language: String?)] = [
            (text: question.isEmpty || fassung != nil ? sentence : sentence + " " + question, language: language.isEmpty ? nil : language)
        ]
        if let fassung { parts.append((text: fassung.text, language: fixedLanguage)) }
        if let fixedQuestion {
            parts.append((text: fixedQuestion, language: language))
        } else if let ownQuestion {
            parts.append((text: ownQuestion, language: nil))
        }
        for frage in weitereFragen { parts.append((text: frage.text, language: fixedLanguage)) }
        if fassung != nil, !question.isEmpty { parts.append((text: question, language: language.isEmpty ? nil : language)) }
        return parts
    }
}

// MARK: - Auswertungen (reine Rechenlogik, getestet)

struct PlaceSummary: Identifiable, Equatable {
    var id: String { key }
    let key: String
    let name: String
    let cuisine: String
    let visits: Int
    let lastVisit: Date
    /// Am häufigsten gewähltes Gericht.
    let favourite: String?
}

enum MenuInsights {
    /// Ab dieser Passung gilt eine Wahl als "zielgerecht".
    static let goodFit = 70

    static func placeKey(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// Besuche nach Restaurant zusammengefasst, zuletzt besuchtes zuerst. Ohne Namen zählt jeder Besuch einzeln nicht mit.
    static func places(_ visits: [Visit]) -> [PlaceSummary] {
        let named = visits.filter { !placeKey($0.restaurantName).isEmpty }
        let groups = Dictionary(grouping: named) { placeKey($0.restaurantName) }
        return groups.map { key, group in
            let sorted = group.sorted { $0.date > $1.date }
            let dishes = group.compactMap { $0.chosenRank == nil ? nil : $0.chosenDish }.filter { !$0.isEmpty }
            let counts = Dictionary(dishes.map { ($0, 1) }, uniquingKeysWith: +)
            let favourite = counts.max { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }?.key
            return PlaceSummary(key: key, name: sorted[0].restaurantName, cuisine: sorted[0].cuisine,
                                visits: group.count, lastVisit: sorted[0].date, favourite: favourite)
        }
        .sorted { $0.lastVisit > $1.lastVisit }
    }

    static func chosen(_ visits: [Visit]) -> [Visit] { visits.filter { $0.chosenRank != nil } }

    /// Nur gewählte Vorschläge; für ein selbst eingetragenes Gericht gibt es keine Passung.
    static func rated(_ visits: [Visit]) -> [Visit] { chosen(visits).filter { ($0.chosenRank ?? 0) > 0 } }

    /// Durchschnittliche Passung der gewählten Gerichte (0 bis 100), `nil` ohne Wahl.
    static func averageFit(_ visits: [Visit]) -> Int? {
        let fits = rated(visits).map(\.chosenFit)
        guard !fits.isEmpty else { return nil }
        return Int((Double(fits.reduce(0, +)) / Double(fits.count)).rounded())
    }

    static func goodChoices(_ visits: [Visit]) -> Int {
        chosen(visits).filter { $0.chosenFit >= goodFit }.count
    }

    /// Überschrift der Bilanz über die letzten Wahlen, mit Einzahl und Mehrzahl.
    static func recordTitle(good: Int, of total: Int) -> String {
        if total <= 0 { return T("record.empty.title") }
        if total == 1 { return T(good == 1 ? "record.title.single.good" : "record.title.single.bad") }
        if good <= 0 { return T("record.title.none", total) }
        return good == 1 ? T("record.title.one", total) : T("record.title.many", good, total)
    }

    /// „Noch 2 Speisekarten gratis“, mit Einzahl und Null.
    static func freeText(_ left: Int) -> String {
        switch left {
        case ..<1: return T("table.free.none")
        case 1: return T("table.free.one")
        default: return T("table.free.many", left)
        }
    }

    /// Tag eines Besuchs: „Heute“, „Gestern“ oder „5. Januar“, bei älteren mit Jahr.
    static func dayText(_ date: Date, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> String {
        if calendar.isDate(date, inSameDayAs: now) { return T("date.today") }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(date, inSameDayAs: yesterday) {
            return T("date.yesterday")
        }
        let isOld = now.timeIntervalSince(date) > 300 * 86_400
        let style = dateStyle(calendar: calendar).day().month(.wide)
        return date.formatted(isOld ? style.year() : style)
    }

    /// Schreibweise für Daten: Sprache der App, Zählung gregorianisch. Ohne den Kalender stünde auf einem iPhone mit Region
    /// Saudi-Arabien ein islamisches Datum da, auch beim Tag der ersten Abbuchung.
    static func dateStyle(calendar: Calendar = TextLanguage.calendar) -> Date.FormatStyle {
        Date.FormatStyle(locale: AppLanguageChoice.locale, calendar: calendar)
    }

    /// Wie oft die Empfehlung Nummer 1 genommen wurde (Anteil 0 bis 1).
    static func topPickShare(_ visits: [Visit]) -> Double {
        let picks = rated(visits)
        guard !picks.isEmpty else { return 0 }
        return Double(picks.filter { $0.chosenRank == 1 }.count) / Double(picks.count)
    }

    /// Speisekarte in einer anderen Sprache als der des iPhones.
    static func isForeign(_ visit: Visit, deviceLanguage: String = AppLanguageChoice.current) -> Bool {
        let code = visit.menuLanguage.prefix(2)
        return !code.isEmpty && code != deviceLanguage.prefix(2)
    }

    /// Geschätzte Kalorien immer als Spanne, z. B. "ca. 450–600 kcal". Nie eine einzelne Zahl:
    /// fehlt die Untergrenze oder ist sie gleich, wird die Spanne um etwa ein Viertel aufgemacht.
    static func kcalText(_ dish: TopDish) -> String {
        guard dish.kcalHigh > 0 else { return T("dish.kcal.unknown") }
        var low = dish.kcalLow, high = dish.kcalHigh
        if low <= 0 || high - low < high / 8 {
            let middle = low > 0 ? (low + high) / 2 : high
            low = roundTen(Double(middle) * 0.85)
            high = roundTen(Double(middle) * 1.15)
        }
        return T("dish.kcal.range", low, high)
    }

    private static func roundTen(_ value: Double) -> Int { Int((value / 10).rounded()) * 10 }

    static func priceText(_ price: Double, currency: String) -> String? {
        guard price > 0 else { return nil }
        return price.formatted(.currency(code: currency.isEmpty ? "EUR" : currency).locale(AppLanguageChoice.locale))
    }

    /// Einordnung der Passung in Worte.
    static func fitWord(_ score: Int) -> String {
        switch score {
        case 85...: return T("fit.great")
        case goodFit..<85: return T("fit.good")
        case 50..<goodFit: return T("fit.ok")
        default: return T("fit.low")
        }
    }
}

extension String {
    var uppercasedFirst: String { self.prefix(1).uppercased() + self.dropFirst() }
    /// Nur der erste Buchstabe klein: „Viel Eiweiß“ wird „viel Eiweiß“.
    var lowercasedFirst: String { self.prefix(1).lowercased() + self.dropFirst() }
}

/// Was geschmeckt hat (und was nicht), als kurze Liste für die nächste Empfehlung. Bleibt auf dem iPhone,
/// nur die Gerichtnamen gehen mit der nächsten Auswertung an den KI-Dienst.
enum TasteMemory {
    static func context(visits: [Visit], limit: Int = 6) -> [String: String] {
        // Dasselbe Gericht einmal gern und einmal ungern: Es zählt nur die letzte Bewertung.
        var seen = Set<String>()
        let rated = visits.sorted { $0.date > $1.date }.filter { !$0.chosenDish.isEmpty && !$0.tasteRaw.isEmpty }
            .filter { seen.insert($0.chosenDish.lowercased()).inserted }
        let liked = names(rated.filter { $0.tasteRaw == "liked" }, limit: limit)
        let disliked = names(rated.filter { $0.tasteRaw == "disliked" }, limit: limit)
        var context: [String: String] = [:]
        if !liked.isEmpty { context["liked_before"] = liked.joined(separator: "; ") }
        if !disliked.isEmpty { context["not_liked_before"] = disliked.joined(separator: "; ") }
        return context
    }

    private static func names(_ visits: [Visit], limit: Int) -> [String] {
        var seen = Set<String>()
        return visits.map(\.chosenDish).filter { seen.insert($0.lowercased()).inserted }.prefix(limit).map { $0 }
    }
}
