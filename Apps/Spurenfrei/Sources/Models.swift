import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/allergy.ts)

enum FindingStatus: String, Codable, CaseIterable, Comparable {
    case possible, traces, contains

    /// Reihenfolge der Schwere: enthält > Spuren > möglich.
    var weight: Int {
        switch self {
        case .contains: return 3
        case .traces: return 2
        case .possible: return 1
        }
    }
    static func < (lhs: FindingStatus, rhs: FindingStatus) -> Bool { lhs.weight < rhs.weight }

    var title: String { T("status.\(rawValue)") }
}

enum CheckKind: String, Codable {
    case label, dish, menu, other
}

enum Readability: String, Codable {
    case full, partial, none
}

struct AllergenAnalysis: Codable, Equatable {
    var isFood: Bool
    var kind: CheckKind
    var product: ProductInfo
    var listReadable: Readability
    var labelLanguage: String
    /// Der gelesene Text der Zutatenliste, Zutat für Zutat, mit Übersetzung.
    var ingredients: [Ingredient]
    /// Was die KI selbst vermutet (alle 14 Allergene). Nur Rückfall, wenn der Abgleich im Text nichts findet.
    var findings: [Finding]
    /// Der Spuren-Satz im Original und übersetzt.
    var tracesOriginal: String
    var tracesStatement: String
    var dishes: [MenuDish]
    var note: String
    var tip: String
    /// Angaben des Herstellers wie "glutenfrei" oder "laktosefrei" (nur Information, ändert kein Urteil).
    var claims: [String]?
    /// Nach einer Berichtigung: geänderte Zeilen eines fremdsprachigen Etiketts, für die es keine Übersetzung gibt.
    /// Solange es sie gibt, heißt das Urteil nie "nichts gefunden" (die App versteht diese Zeilen nicht sicher).
    var untranslated: [String]?
    /// Der Spuren-Satz auf Englisch, nur fürs Abgleichen (fehlt in älteren Prüfungen).
    var tracesEN: String?
    /// Beispiel-Ergebnis statt einer echten Auswertung (Fassung ohne Dienst-Adresse): nie "nichts gefunden", denn das
    /// Beispiel gehört nicht zum eigenen Foto (Lauf 4, N9). Wird nicht gespeichert.
    var isExample: Bool? = nil

    enum CodingKeys: String, CodingKey {
        case isFood = "is_food", kind, product, listReadable = "list_readable", labelLanguage = "label_language"
        case ingredients, findings, tracesOriginal = "traces_original", tracesStatement = "traces_statement"
        case dishes, note, tip, claims, untranslated, tracesEN = "traces_en"
    }

    /// Höchstzahl der Zutaten, die die App abgleicht. Mehr gelesene Zutaten werden abgeschnitten, die Liste gilt dann
    /// nur als teilweise gelesen.
    static let maxIngredients = 80

    /// Sprachen, die der Abgleich auf dem iPhone selbst mit allen Decknamen kennt. Für alle anderen braucht jede Zutat
    /// ihre englische Fassung (`Ingredient.matchEN`), sonst gibt es kein "nichts gefunden".
    static let matchedLanguages: Set<String> = ["de", "en"]

    /// Sprache des Etiketts als zweistelliger Code ("" = unbekannt).
    var labelCode: String { String(labelLanguage.trimmingCharacters(in: .whitespaces).prefix(2)).lowercased() }

    /// Etikett in einer Sprache, die der Abgleich nicht selbst kennt (unbekannte Sprache zählt dazu).
    var needsMatchText: Bool { !AllergenAnalysis.matchedLanguages.contains(labelCode) }

    /// Zeilen eines solchen Etiketts ohne englische Fassung (ältere Prüfungen, berichtigte Zeilen, Fehler der KI).
    /// Gibt es welche, heißt das Urteil nie "nichts gefunden".
    /// Eine englische Fassung, die nur den fremden Text wiederholt ("besciamella" → "besciamella"), zählt wie keine
    /// (Prüfrunde 26.12., Lauf 3, G5). Ausgenommen sind E-Nummern, die in allen Sprachen gleich heißen.
    /// Ebenfalls ausgenommen sind Zutaten, die auf Englisch genauso heißen (`isSameInEnglish`, Lauf 4, N3).
    var linesWithoutMatchText: [String] {
        guard needsMatchText else { return [] }
        var lines = ingredients.filter { AllergenAnalysis.lacksMatchText($0.matchEN, $0.text) }.map(\.text)
        if !Matching.key(tracesOriginal).isEmpty && AllergenAnalysis.lacksMatchText(tracesEN, tracesOriginal) {
            lines.append(tracesOriginal)
        }
        return lines
    }

    /// Fehlt die englische Fassung einer Zeile (leer oder nur das Original wiederholt)?
    static func lacksMatchText(_ english: String?, _ original: String) -> Bool {
        let key = Matching.key(english ?? "")
        if key.isEmpty { return true }
        return key == Matching.key(original) && !isENumber(original) && !isSameInEnglish(original)
    }

    /// Lauf 9 (T3): Zeilen, in denen eigene Einträge nicht sicher gesucht werden können. Eigene Einträge stehen in der
    /// Sprache der App; ein Etikett in einer anderen (oder unbekannten) Sprache wird über die Übersetzung je Zeile
    /// geprüft. Fehlt sie, bleibt die Zeile ungeprüft ("fragole" ohne Übersetzung für "Erdbeere"), außer jeder eigene
    /// Eintrag hat andere Namen in allen Sprachen (`Detector.customSynonyms`) und die Zeile hat ihre englische Fassung.
    /// Gruppen (Laktose, Histamin …) suchen auch auf Englisch und zählen nicht. E-Nummern heißen überall gleich.
    func linesUncheckedForCustom(_ custom: [String], appLanguage: String) -> [String] {
        guard kind == .label, labelCode.isEmpty || isForeignLabel(appLanguage: appLanguage) else { return [] }
        let entries = custom.filter { IntoleranceGroup.group(for: $0) == nil && !Detector.normalize($0).isEmpty }
        guard !entries.isEmpty else { return [] }
        let allKnown = entries.allSatisfy { Detector.synonyms(for: Detector.normalize($0)) != nil }
        // Ein englisches Etikett ist selbst seine englische Fassung.
        let english = labelCode == "en"
        func unchecked(_ original: String, translation: String, matchEN: String?) -> Bool {
            guard !Matching.key(original).isEmpty, Matching.key(translation).isEmpty,
                  !AllergenAnalysis.isENumber(original) else { return false }
            let hasEnglish = english || !AllergenAnalysis.lacksMatchText(matchEN, original)
            return !(allKnown && hasEnglish)
        }
        var lines = ingredients.filter { unchecked($0.text, translation: $0.translation, matchEN: $0.matchEN) }.map(\.text)
        if unchecked(tracesOriginal, translation: tracesStatement, matchEN: tracesEN) { lines.append(tracesOriginal) }
        return lines
    }

    /// Nur eine E-Nummer ("E 330", "E330", "E-471a").
    static func isENumber(_ text: String) -> Bool {
        let compact = Matching.key(text).replacingOccurrences(of: " ", with: "")
        guard compact.count >= 4, compact.count <= 6, compact.first == "e" else { return false }
        let rest = compact.dropFirst()
        let digits = rest.prefix(while: { $0.isNumber })
        return digits.count == 3 && rest.dropFirst(3).allSatisfy { $0.isLetter }
    }

    /// Zutaten, die auf Englisch genauso geschrieben werden wie in anderen Sprachen ("water" auf Niederländisch,
    /// "chocolate" auf Spanisch, "dextrose" auf Französisch, "paprika" auf Polnisch). Wiederholt die englische Fassung
    /// eine solche Zutat, ist sie trotzdem übersetzt; vorher blieb fast jedes niederländische Etikett dauerhaft "unklar"
    /// (Lauf 4, N3). Nur Wörter, hinter denen sich kein Allergen verbirgt, das der Abgleich nicht selbst kennt
    /// (also nicht "pasta", "pesto", "hummus", "curry", "wasabi").
    static let sameInEnglish: Set<String> = [
        "water", "chocolate", "cacao", "caramel", "dextrose", "glucose", "fructose", "sucrose", "maltose", "lactose",
        "sorbitol", "xylitol", "mannitol", "maltitol", "erythritol", "isomalt", "sucralose", "aspartame", "stevia",
        "gelatine", "agar", "taurine", "inositol", "aroma", "aromas", "paprika", "chili", "oregano", "ginseng", "guarana",
        "banana", "bananas", "mango", "papaya", "kiwi", "avocado", "melon", "orange", "olive", "olives", "cranberry",
        "cranberries", "quinoa", "tapioca", "polenta", "chia", "goji", "acai", "matcha", "spirulina", "chlorella", "nori",
        "cola", "tofu", "tempeh", "miso", "tahini", "couscous", "bulgur", "mozzarella", "ricotta", "mascarpone",
        "gorgonzola", "parmesan", "gouda", "feta", "brie", "camembert", "cheddar", "yoghurt", "yogurt", "kefir", "skyr"
    ]

    /// Besteht die Zutat nur aus solchen Wörtern (Zahlen und Prozentangaben zählen nicht)?
    static func isSameInEnglish(_ text: String) -> Bool {
        let words: [String] = Matching.key(text).split(separator: " ").map { String($0) }
        let content = words.filter { word in !word.allSatisfy { $0.isNumber } }
        guard !content.isEmpty else { return false }
        return content.allSatisfy { sameInEnglish.contains($0) }
    }

    /// Brauchbar = Lebensmittel erkannt. Sonst kostet das Foto keine Gratis-Analyse.
    var isUsable: Bool { isFood && kind != .other && !isWrongSide }

    /// Packung, aber keine Zutatenliste zu sehen (z. B. Vorderseite): zählt nicht als Prüfung, die App bittet um die Rückseite.
    var isWrongSide: Bool { kind == .label && listReadable == .none && ingredients.isEmpty && tracesOriginal.isEmpty }

    /// Aufgeräumt: je Allergen nur der stärkste KI-Befund, leere Einträge entfernt, Listen begrenzt.
    var cleaned: AllergenAnalysis {
        var copy = self
        var best: [Allergen: Finding] = [:]
        for finding in findings {
            if let existing = best[finding.allergen], existing.status >= finding.status { continue }
            best[finding.allergen] = finding
        }
        copy.findings = Allergen.allCases.compactMap { best[$0] }
        let filled = ingredients.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }
        copy.ingredients = Array(filled.prefix(AllergenAnalysis.maxIngredients))
        // Abgeschnitten: Der Rest der Liste wurde nicht abgeglichen, also nie "ganz gelesen".
        if filled.count > AllergenAnalysis.maxIngredients && copy.listReadable == .full { copy.listReadable = .partial }
        copy.dishes = Array(dishes.filter { !$0.name.isEmpty }.prefix(12))
        copy.labelLanguage = labelLanguage.lowercased()
        return copy
    }

    func aiStatus(of allergen: Allergen) -> FindingStatus? {
        findings.first { $0.allergen == allergen }?.status
    }

    /// Gelesener Text, eine Zutat pro Zeile (zum Berichtigen).
    var ingredientText: String { ingredients.map(\.text).joined(separator: "\n") }

    /// Spuren-Satz im Feld "Berichtigen" (Lauf 6, M7): die Übersetzung, sonst das Original. Vorher stand bei leerer
    /// Übersetzung nichts im Feld, obwohl ein Spuren-Satz gelesen war.
    var tracesForEditing: String { tracesStatement.isEmpty ? tracesOriginal : tracesStatement }

    /// Sprache, in die der Dienst übersetzt, als zweistelliger Code. Der Kern schickt die erste Sprache des Geräts
    /// (`AppLanguage.current`), nicht die Sprache der App: Auf einem japanischen iPhone kommt die Übersetzung auf Japanisch.
    static var appLanguage: String {
        String(AppLanguage.current.prefix(2)).lowercased()
    }

    /// Etikett in einer anderen Sprache als die Übersetzung (dann braucht jede Zeile eine Übersetzung).
    func isForeignLabel(appLanguage: String) -> Bool {
        !labelCode.isEmpty && labelCode != appLanguage.prefix(2).lowercased()
    }

    /// Verliert eine geänderte Zeile beim Berichtigen ihre Prüfbarkeit? Ja bei fremder Sprache und bei jeder Sprache,
    /// die der Abgleich nicht selbst kennt (auch wenn App und Etikett beide Italienisch sind).
    func correctionNeedsCare(appLanguage: String) -> Bool {
        isForeignLabel(appLanguage: appLanguage) || (!labelCode.isEmpty && needsMatchText)
    }

    /// Nach einer Berichtigung: neue Zutaten aus dem Text, danach prüft das iPhone neu.
    /// - Die Liste gilt nur dann als ganz gelesen, wenn der Nutzer das ausdrücklich bestätigt (`checkedWhole`).
    ///   Sonst bleibt der Lesestand, wie er war: Eine teilweise gelesene Liste wird durch Tippen nicht vollständig.
    /// - Die Vermutungen der KI bleiben erhalten; ohne Beleg im Text zählen sie bei Packungen ohnehin nur als "möglich".
    /// - Geänderte Zeilen eines fremdsprachigen Etiketts haben keine Übersetzung mehr: Sie werden vermerkt, das Urteil
    ///   bleibt dann "unklar" statt "nichts gefunden" (Beispiel: "latte scremato" würde sonst nicht als Milch erkannt).
    func corrected(text: String, traces: String, checkedWhole: Bool, appLanguage: String = AllergenAnalysis.appLanguage) -> AllergenAnalysis {
        var copy = self
        let old = Dictionary(ingredients.map { ($0.text, $0) }, uniquingKeysWith: { a, _ in a })
        let foreign = correctionNeedsCare(appLanguage: appLanguage)
        var lost: [String] = self.untranslated ?? []
        copy.ingredients = text.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { (line: String) -> Ingredient in
                // Unveränderte Zeile: Übersetzung und englische Fassung bleiben.
                if let kept = old[line] { return kept }
                if foreign && !lost.contains(line) { lost.append(line) }
                return Ingredient(text: line, translation: "")
            }
        let newTraces = traces.trimmingCharacters(in: .whitespacesAndNewlines)
        // Lauf 6 (M7): Verglichen wird mit dem, was im Feld stand (`tracesForEditing`). Das Original bleibt erhalten,
        // wenn das Feld die Übersetzung zeigte (der Nutzer hat das Original nicht gesehen, es wird weiter abgeglichen);
        // stand das Original selbst im Feld, ersetzt die Berichtigung es. Ein geleertes Feld heißt: kein Spuren-Satz.
        if newTraces != tracesForEditing.trimmingCharacters(in: .whitespacesAndNewlines) {
            let originalShown = tracesStatement.isEmpty
            if originalShown || newTraces.isEmpty { copy.tracesOriginal = "" }
            copy.tracesStatement = newTraces
            copy.tracesEN = nil
            if foreign && !newTraces.isEmpty && !lost.contains(newTraces) { lost.append(newTraces) }
        }
        let lines = Set(copy.ingredients.map(\.text))
        lost = lost.filter { lines.contains($0) || (!copy.tracesStatement.isEmpty && $0 == copy.tracesStatement) }
        copy.untranslated = lost.isEmpty ? nil : lost
        if checkedWhole {
            copy.listReadable = .full
        } else if copy.listReadable == .none && !copy.ingredients.isEmpty {
            copy.listReadable = .partial
        }
        if copy.kind == .other { copy.kind = .label }
        return copy
    }

    /// Umstellung für Prüfungen aus älteren Fassungen (Lauf 3, G9). Bis Lauf 1 setzte das Berichtigen die Liste immer auf
    /// "ganz gelesen" und löschte die Vermutungen der KI; ein so berichtigtes Etikett zeigte "nichts gefunden", auch wenn
    /// eine Zeile ohne Übersetzung blieb. Eine solche Prüfung ist nicht mehr von einer unberichtigten zu unterscheiden:
    /// Jede ältere, ganz gelesene Packung ohne KI-Befund gilt deshalb nur als teilweise gelesen, also "unklar" statt
    /// "nichts gefunden". Treffer bleiben, wie sie sind.
    /// Lauf 4 (N10): Ältere Fassungen schnitten lange Listen bei 80 Zutaten ab, ohne sie als teilweise gelesen zu
    /// vermerken. Eine ältere Prüfung mit 80 oder mehr Zutaten gilt deshalb immer als teilweise gelesen, auch mit KI-Befund.
    var migratedLegacy: AllergenAnalysis {
        guard kind == .label, listReadable == .full else { return self }
        let cut = ingredients.count >= AllergenAnalysis.maxIngredients
        guard cut || (findings.isEmpty && untranslated == nil) else { return self }
        var copy = self
        copy.listReadable = .partial
        return copy
    }
}

struct ProductInfo: Codable, Equatable {
    var name: String
    var brand: String
}

struct Ingredient: Codable, Equatable, Hashable {
    var text: String
    var translation: String
    /// Dieselbe Zutat auf Englisch, nur fürs Abgleichen (Prüfrunde 26.12., Lauf 2). Fehlt in älteren Prüfungen und in
    /// berichtigten Zeilen.
    var matchEN: String? = nil

    enum CodingKeys: String, CodingKey {
        case text, translation, matchEN = "match_en"
    }

    /// Übersetzung nur zeigen, wenn sie sich vom Original unterscheidet.
    var shownTranslation: String? {
        let t = translation.trimmingCharacters(in: .whitespaces)
        return t.isEmpty || Matching.key(t) == Matching.key(text) ? nil : t
    }
}

struct Finding: Codable, Equatable, Hashable {
    var allergen: Allergen
    var status: FindingStatus
    var evidence: String
}

struct MenuDish: Codable, Equatable, Hashable {
    var name: String
    var allergens: [Allergen]
    var note: String
}

// MARK: - Bewertung für das eigene Profil (läuft auf dem Gerät, getestet)

/// Ein Treffer für das eigene Profil: Hauptallergen oder eigener Eintrag.
struct Hit: Identifiable, Equatable, Hashable {
    var id: String { key }
    let key: String
    let title: String
    let status: FindingStatus
    /// Begründung, z. B. "„Molke“ gehört zu Milch".
    let reason: String
    let allergen: Allergen?
    let fromText: Bool
    /// Zutat, in der der Treffer steht, und das gefundene Wort (Lauf 6, D25: Begründung entfällt, wenn die Zutat das
    /// Allergen selbst ist).
    var source: String = ""
    var term: String = ""
}

/// Gesamturteil. Es gibt bewusst kein "sicher": Das beste Ergebnis ist "nichts gefunden".
enum VerdictLevel: Int, Comparable {
    case nothingFound = 0, unclear, traces, contains

    static func < (lhs: VerdictLevel, rhs: VerdictLevel) -> Bool { lhs.rawValue < rhs.rawValue }
}

struct Verdict: Equatable {
    let level: VerdictLevel
    /// Eigene Treffer, stärkster zuerst.
    let hits: [Hit]
    /// Spuren zählen bei schwerer Allergie als "meiden".
    let tracesMatter: Bool
    let readable: Readability
    let kind: CheckKind
    /// Berichtigte Zeilen eines fremdsprachigen Etiketts ohne Übersetzung (dann nie "nichts gefunden").
    var untranslated: [String] = []
    /// Zeilen eines Etiketts in einer Sprache, die der Abgleich nicht selbst kennt, ohne englische Fassung
    /// (dann nie "nichts gefunden").
    var unmatched: [String] = []
    /// Noch keine Allergene gewählt: dann gibt es auch kein "keine deiner Allergene gefunden".
    var profileEmpty = false

    var contains: [Hit] { hits.filter { $0.status == .contains } }
    var traces: [Hit] { hits.filter { $0.status == .traces } }
    var possible: [Hit] { hits.filter { $0.status == .possible } }

    /// Soll man es meiden? (enthält, oder Spuren bei schwerer Allergie)
    var avoid: Bool { level == .contains || (level == .traces && tracesMatter) }
}

/// Befund für ein Allergen aus Text-Abgleich und KI-Vermutung.
struct Detection: Equatable {
    let status: FindingStatus
    let reason: String
    let fromText: Bool
    var source: String = ""
    var term: String = ""
}

/// Allergen im Produkt, das nicht im eigenen Profil steht.
struct OtherFinding: Identifiable {
    let allergen: Allergen
    let detection: Detection
    var id: String { allergen.rawValue }
}

enum AllergenCheck {
    /// Befund für ein Hauptallergen. Der Text-Abgleich auf dem Gerät hat Vorrang. Findet er nichts, gilt die
    /// Vermutung der KI (bei Packungen höchstens als "möglich", weil sie im Text nicht belegt ist).
    /// Lauf 8 (R3): `tracesMatter` (schwere Allergie) lässt einen sicheren Spuren-Fund vor einem möglichen Zutaten-Fund stehen.
    static func detect(_ allergen: Allergen, in analysis: AllergenAnalysis, tracesMatter: Bool = false) -> Detection? {
        if analysis.kind == .label || !analysis.ingredients.isEmpty,
           let match = Detector.match(allergen, in: analysis, tracesMatter: tracesMatter) {
            let reason: String
            switch match.status {
            // D14: Anzeigenamen statt des gefundenen Wortstamms ("Haselnüsse zählt zu Schalenfrüchte (Nüsse)").
            case .contains: reason = T("reason.contains", shownName(match.source), allergen.title)
            case .traces: reason = T("reason.traces", allergen.title)
            case .possible: reason = T("reason.unsure", shownName(match.source), allergen.title)
            }
            return Detection(status: match.status, reason: reason, fromText: true, source: match.source, term: match.term)
        }
        guard let finding = analysis.findings.first(where: { $0.allergen == allergen }) else { return nil }
        switch analysis.kind {
        case .label:
            // Nicht im Text belegt: nie stärker als "möglich" (Fehler der KI beim Lesen bleiben sichtbar, ohne zu übertreiben).
            return Detection(status: .possible, reason: T("reason.ai.label", finding.evidence), fromText: false)
        default:
            // Gericht oder Speisekarte: Allergene sieht man auf einem Foto nicht sicher. Nie mehr als "möglich",
            // der Hauptschritt wird eine Frage an das Personal.
            return Detection(status: .possible, reason: T("reason.ai.dish", finding.evidence), fromText: false)
        }
    }

    /// Zutat, wie sie in einer Begründung steht: ohne Prozentangabe ("Haselnüsse (8 %)" → "Haselnüsse").
    static func shownName(_ ingredient: String) -> String {
        let cleaned = ingredient.replacingOccurrences(of: "\\s*\\(?\\s*\\d+(?:[.,]\\d+)?\\s*%\\s*\\)?", with: "",
                                                      options: .regularExpression)
            .trimmingCharacters(in: CharacterSet.whitespaces.union(CharacterSet(charactersIn: ",;:")))
        return cleaned.isEmpty ? ingredient : cleaned
    }

    /// Befund für einen eigenen Eintrag (nur im gelesenen Text, die KI kennt das Profil nicht).
    static func detectCustom(_ entry: String, in analysis: AllergenAnalysis, tracesMatter: Bool = false) -> Detection? {
        guard let match = Detector.matchCustom(entry, in: analysis, tracesMatter: tracesMatter) else { return nil }
        let reason: String
        switch match.status {
        case .traces: reason = T("reason.traces", AllergyProfile.displayName(entry))
        // Lauf 4 (N1): Grundform nur als Wortteil gefunden.
        case .possible: reason = T("reason.custom.possible", shownName(match.source))
        case .contains: reason = T("reason.custom", shownName(match.source))
        }
        return Detection(status: match.status, reason: reason, fromText: true, source: match.source, term: match.term)
    }

    /// Lauf 6 (M4): Steht ein Allergen nur im Spuren-Satz, die KI hat es aber als Zutat gelesen ("enthält"), ist das
    /// kein beruhigendes "Spuren möglich", sondern "möglich" (Urteil "unklar"): Die KI kann eine Zutat gesehen haben,
    /// die der gelesene Text nicht enthält. Bei schwerer Allergie bleibt die Spur stehen, sie heißt dort schon "meiden".
    static func tracesOverruledByAI(_ detection: Detection, allergen: Allergen, in analysis: AllergenAnalysis,
                                    tracesMatter: Bool) -> Detection {
        guard detection.status == .traces, detection.fromText, !tracesMatter,
              let finding = analysis.findings.first(where: { $0.allergen == allergen && $0.status == .contains }) else {
            return detection
        }
        return Detection(status: .possible, reason: T("reason.traces.ai", allergen.title, finding.evidence), fromText: true,
                         source: detection.source, term: detection.term)
    }

    /// Eigene Treffer heraussuchen und das Urteil bilden.
    /// Lauf 9 (T3): `appLanguage` ist die Sprache der Übersetzung je Zeile (wie beim Berichtigen).
    static func verdict(for analysis: AllergenAnalysis, profile: AllergyProfile,
                        appLanguage: String = AllergenAnalysis.appLanguage) -> Verdict {
        let tracesMatter = profile.severity.tracesMatter
        var hits: [Hit] = profile.allergens.compactMap { allergen in
            detect(allergen, in: analysis, tracesMatter: tracesMatter).map { found -> Hit in
                let d = tracesOverruledByAI(found, allergen: allergen, in: analysis, tracesMatter: tracesMatter)
                return Hit(key: allergen.rawValue, title: allergen.title, status: d.status, reason: d.reason, allergen: allergen,
                           fromText: d.fromText, source: d.source, term: d.term)
            }
        }
        for entry in profile.custom {
            if let d = detectCustom(entry, in: analysis, tracesMatter: tracesMatter) {
                hits.append(Hit(key: "custom:" + Matching.key(entry), title: AllergyProfile.displayName(entry), status: d.status,
                                reason: d.reason, allergen: nil, fromText: true, source: d.source, term: d.term))
            }
        }
        if analysis.kind == .menu {
            for dish in analysis.dishes {
                for name in personalHits(dish, profile: profile) where !hits.contains(where: { $0.title == name }) {
                    let allergen = Allergen.allCases.first { $0.title == name }
                    hits.append(Hit(key: allergen?.rawValue ?? "custom:" + Matching.key(name), title: name, status: .possible,
                                    reason: T("reason.menu", dish.name), allergen: allergen, fromText: false))
                }
            }
        }
        hits.sort { $0.status == $1.status ? $0.title < $1.title : $0.status > $1.status }

        var level: VerdictLevel
        switch hits.first?.status {
        case .contains: level = .contains
        case .traces: level = .traces
        case .possible: level = .unclear
        case nil:
            // "Nichts gefunden" gibt es nur bei vollständig gelesener Zutatenliste einer Packung.
            level = (analysis.kind == .label && analysis.listReadable == .full && !analysis.ingredients.isEmpty) ? .nothingFound : .unclear
        }
        // Gerichte und Speisekarten: Zutaten sind nie vollständig sichtbar, also nie "nichts gefunden".
        if level == .nothingFound && analysis.kind != .label { level = .unclear }
        // Berichtigte fremdsprachige Zeilen ohne Übersetzung versteht der Abgleich nicht sicher.
        let untranslated = analysis.untranslated ?? []
        if level == .nothingFound && !untranslated.isEmpty { level = .unclear }
        // Etikett in einer Sprache, die der Abgleich nicht selbst kennt, ohne englische Fassung: keine Entwarnung.
        var unmatched = analysis.kind == .label ? analysis.linesWithoutMatchText.filter { !untranslated.contains($0) } : []
        // Lauf 9 (T3): Zeilen ohne Übersetzung, in denen eigene Einträge nicht gesucht werden können: keine Entwarnung.
        let customLines = analysis.linesUncheckedForCustom(profile.custom, appLanguage: appLanguage)
        for line in customLines where !untranslated.contains(line) && !unmatched.contains(line) { unmatched.append(line) }
        if level == .nothingFound && !unmatched.isEmpty { level = .unclear }
        // Ohne gewählte Allergene gibt es nichts, wonach gesucht wurde: keine Entwarnung.
        if level == .nothingFound && profile.isEmpty { level = .unclear }
        // Beispiel-Ergebnis zum eigenen Foto: keine Entwarnung (Lauf 4, N9).
        if level == .nothingFound && analysis.isExample == true { level = .unclear }
        // Lauf 5 (K2): Nur Spuren gefunden, aber die Liste ist nicht ganz geprüft (teilweise gelesen, Zeilen ohne
        // Übersetzung oder Abgleich-Fassung, Gericht): kein beruhigendes "Spuren möglich", sondern "unklar". Im
        // ungeprüften Teil kann das Allergen als Zutat stehen. Bei schwerer Allergie bleibt es "meiden" (rot).
        if level == .traces && !profile.severity.tracesMatter
            && listIncomplete(analysis, untranslated: untranslated, unmatched: unmatched) {
            level = .unclear
        }
        return Verdict(level: level, hits: hits, tracesMatter: profile.severity.tracesMatter,
                       readable: analysis.listReadable, kind: analysis.kind,
                       untranslated: untranslated, unmatched: unmatched, profileEmpty: profile.isEmpty)
    }

    /// Ist die Zutatenliste nicht vollständig geprüft? (Lauf 5, K2) Der Spuren-Satz selbst zählt nicht: Aus ihm stammt
    /// der Spuren-Fund schon.
    static func listIncomplete(_ analysis: AllergenAnalysis, untranslated: [String], unmatched: [String]) -> Bool {
        if analysis.kind != .label || analysis.listReadable != .full || analysis.ingredients.isEmpty { return true }
        let tracesLines: Set<String> = [analysis.tracesOriginal, analysis.tracesStatement]
        let open = (untranslated + unmatched).filter { !tracesLines.contains($0) }
        return !open.isEmpty
    }

    /// Weitere Allergene im Produkt, die nicht im eigenen Profil stehen (z. B. wenn man für andere einkauft).
    static func others(in analysis: AllergenAnalysis, profile: AllergyProfile) -> [OtherFinding] {
        Allergen.allCases.filter { !profile.contains($0) }.compactMap { a in
            detect(a, in: analysis).map { OtherFinding(allergen: a, detection: $0) }
        }
    }

    /// Zutat enthält eines der eigenen Allergene oder einen eigenen Eintrag (für die Markierung im gelesenen Text).
    static func isPersonal(_ ingredient: Ingredient, profile: AllergyProfile) -> Bool {
        let text = Detector.texts(of: ingredient)
        if profile.allergens.contains(where: { Detector.find($0, in: text) != nil }) { return true }
        return profile.custom.contains { Detector.findCustom($0, in: text) }
    }

    /// Gericht auf der Speisekarte mit eigenen Allergenen? (KI-Vermutung und Text-Abgleich im Namen)
    /// Auch offene Wörter zählen („Meeresfrüchte“, „Pesto“), sonst stünde das Gericht unter „Nichts erkannt“.
    static func personalHits(_ dish: MenuDish, profile: AllergyProfile) -> [String] {
        let fromAI = dish.allergens.filter(profile.contains)
        let fromText = profile.allergens.filter { Detector.find($0, in: dish.name + " " + dish.note) != nil }
        let allergens = Allergen.allCases.filter { fromAI.contains($0) || fromText.contains($0) }
        return allergens.map(\.title) + profile.custom.filter { Detector.findCustom($0, in: dish.name + " " + dish.note) }
            .map { AllergyProfile.displayName($0) }
    }

    /// Ein Hauptschritt, der sagt, was jetzt zu tun ist.
    static func nextStep(_ verdict: Verdict, personName: String?) -> String {
        let who = personName ?? T("person.you")
        let names = verdict.hits.prefix(2).map(\.title).joined(separator: ", ")
        switch verdict.level {
        case .contains: return T("next.contains", who, names)
        case .traces: return verdict.tracesMatter ? T("next.traces.severe", who, names) : T("next.traces", names)
        case .unclear:
            switch verdict.kind {
            case .dish, .menu: return verdict.hits.isEmpty ? T("next.ask.general") : T("next.ask", names)
            default:
                // Lauf 9 (K3-Rest2): bei einer anderen Person mit ihrem Namen.
                if verdict.hits.isEmpty && verdict.profileEmpty {
                    if let name = personName, !name.isEmpty { return T("next.profile.for", name) }
                    return T("next.profile")
                }
                if verdict.hits.isEmpty && !verdict.untranslated.isEmpty {
                    return T("next.untranslated", verdict.untranslated.prefix(2).joined(separator: ", "))
                }
                if verdict.hits.isEmpty && !verdict.unmatched.isEmpty { return T("next.unmatched") }
                if verdict.readable != .full { return T("next.retake") }
                return verdict.hits.isEmpty ? T("next.retake") : T("next.check", names)
            }
        case .nothingFound: return T("next.none")
        }
    }
}

// MARK: - Gespeicherte Prüfung (nur auf dem iPhone)

@Model
final class Check {
    var date: Date = Date()
    var kindRaw: String = CheckKind.label.rawValue
    var productName: String = ""
    var brand: String = ""
    var labelLanguage: String = ""
    /// Auf der Merkliste "passt für mich" von "Ich".
    var isFavorite: Bool = false
    /// Merkliste der weiteren Personen: ihre Kennungen, durch Komma getrennt.
    var favoritePeople: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    /// Stand der gespeicherten Prüfung. Fehlt bei Prüfungen aus älteren Fassungen der App (Prüfrunde 26.12., Lauf 3, G9).
    var formatVersion: Int? = nil
    /// Lauf 12 (Y8): Für wen die Prüfung gelesen wurde (Kennung und Name der damals gewählten Person). Leer bei
    /// Prüfungen aus älteren Fassungen; dann nennt der Vermerk keinen Namen.
    /// Lauf 13 (Daten): optional mit Standard nil wie `formatVersion` (sicherere Umstellung älterer Datenbanken);
    /// gelesen wird immer mit `?? ""`.
    var readForID: String? = nil
    var readForName: String? = nil
    /// Lauf 13 (Z3): mittlere Packungsfarbe der Vorschau als 0xRRGGBB, beim Sichern berechnet (`PackColor`).
    /// nil = noch nicht berechnet (ältere Prüfungen, die Zeile rechnet einmal nach), -1 = kein Foto.
    var packColorRGB: Int? = nil

    /// Seit Lauf 3 bekommt jede neue Prüfung diesen Stand.
    static let currentFormat = 3

    init(analysis: AllergenAnalysis, photo: Data?) {
        self.kindRaw = analysis.kind.rawValue
        self.productName = analysis.product.name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.brand = analysis.product.brand.trimmingCharacters(in: .whitespacesAndNewlines)
        self.labelLanguage = analysis.labelLanguage
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.formatVersion = Check.currentFormat
    }

    /// Die gespeicherte Auswertung. Ältere Prüfungen werden beim Laden umgestellt (`AllergenAnalysis.migratedLegacy`).
    var analysis: AllergenAnalysis? {
        guard let decoded = analysisData.flatMap({ try? JSONDecoder().decode(AllergenAnalysis.self, from: $0) }) else { return nil }
        return formatVersion == nil ? decoded.migratedLegacy : decoded
    }

    /// Nach einer Berichtigung des gelesenen Texts.
    func update(_ analysis: AllergenAnalysis) {
        kindRaw = analysis.kind.rawValue
        analysisData = try? JSONEncoder().encode(analysis)
        formatVersion = Check.currentFormat
    }

    var kind: CheckKind { CheckKind(rawValue: kindRaw) ?? .label }

    /// Merkliste je Person.
    func isFavorite(for personID: String) -> Bool {
        personID == Person.meID ? isFavorite : favoritePeople.split(separator: ",").contains { $0 == personID }
    }

    func toggleFavorite(for personID: String) {
        if personID == Person.meID {
            isFavorite.toggle()
            return
        }
        var ids = favoritePeople.split(separator: ",").map(String.init)
        if let index = ids.firstIndex(of: personID) { ids.remove(at: index) } else { ids.append(personID) }
        favoritePeople = ids.joined(separator: ",")
    }

    /// Merkliste einer Zeile (alle Prüfungen eines Produkts): gemerkt, sobald eine davon gemerkt ist.
    static func isSaved(_ group: [Check], for personID: String) -> Bool {
        group.contains { $0.isFavorite(for: personID) }
    }

    /// Merken gilt für die gezeigte (erste) Prüfung, „Von der Merkliste nehmen“ für die ganze Zeile. Vorher blieb der
    /// Stern der älteren Prüfung unsichtbar stehen, und das Produkt ließ sich nicht mehr von der Merkliste nehmen.
    static func setSaved(_ on: Bool, group: [Check], for personID: String) {
        if on {
            guard let shown = group.first, !shown.isFavorite(for: personID) else { return }
            shown.toggleFavorite(for: personID)
        } else {
            for check in group where check.isFavorite(for: personID) { check.toggleFavorite(for: personID) }
        }
    }

    var displayName: String {
        if !productName.isEmpty { return productName }
        switch kind {
        case .dish: return T("check.unnamed.dish")
        case .menu: return T("check.unnamed.menu")
        default: return T("check.unnamed.label")
        }
    }

    var productKey: String { ShelfInsights.productKey(name: productName, brand: brand) }

    /// Lauf 12 (Y5): Marke gelesen?
    var hasBrand: Bool { !Matching.key(brand).isEmpty }

    /// Lauf 12 (Y8): Person merken, für die gerade gelesen wird.
    func noteReadFor(_ person: Person) {
        readForID = person.id
        readForName = person.isMe ? "" : person.name
    }

    /// "Alle Daten löschen": jede Prüfung einzeln, damit SwiftData auch die außerhalb gespeicherten Fotos
    /// (`externalStorage`) sicher mitlöscht (Lauf 4, N8; `delete(model:)` löscht in einem Zug an der Datenbank vorbei).
    /// Gibt die Zahl der gelöschten Prüfungen zurück.
    @discardableResult
    static func deleteAll(in context: ModelContext) throws -> Int {
        let all = try context.fetch(FetchDescriptor<Check>())
        for check in all {
            check.photo = nil
            context.delete(check)
        }
        try context.save()
        return all.count
    }
}

// MARK: - Auswertungen über alle Prüfungen (reine Rechenlogik, getestet)

/// Was sich zwischen zwei Prüfungen desselben Produkts geändert hat.
struct RecipeChange: Equatable, Identifiable {
    var id: String { key }
    let key: String
    let title: String
    let before: FindingStatus?
    let after: FindingStatus?

    var isWorse: Bool { (after?.weight ?? 0) > (before?.weight ?? 0) }
}

enum ShelfInsights {
    /// Nach so vielen Tagen sollte man ein Produkt erneut prüfen: Hersteller ändern Rezepturen.
    static let recheckDays = 90

    static func productKey(name: String, brand: String) -> String {
        Matching.key(brand + " " + name)
    }

    /// Die letzte frühere Prüfung desselben Produkts (nur Etiketten mit Namen).
    /// Lauf 12 (Y6): Bei gelesener Marke zählt jede frühere Prüfung mit gleicher Marke und gleichem Namen, auch aus
    /// einer anderen Zeile (Sorte). Vorher wurde eine Rezeptur mit mehr als der Hälfte neuer Zutaten als „neue Sorte“
    /// ohne „Rezeptur geändert“ gezeigt – falsch beruhigend. Ohne Marke bleibt es bei der Zeile (Y5: dort gilt die
    /// strengere Regel aus `ShelfGroup.sameRecipe(_:_:branded:)`).
    static func previous(of check: Check, in checks: [Check]) -> Check? {
        guard check.kind == .label, !Matching.key(check.productName).isEmpty else { return nil }
        let candidates: [Check]
        if check.hasBrand {
            let key = check.productKey
            candidates = checks.filter { $0 !== check && $0.kind == .label && $0.hasBrand && $0.productKey == key }
        } else {
            candidates = ShelfGroup.others(of: check, in: checks)
        }
        return candidates
            .filter { $0.date < check.date }
            .max { $0.date < $1.date }
    }

    /// Unterschiede der Allergene zwischen zwei Prüfungen (alle 14 und die eigenen Einträge).
    static func changes(from old: AllergenAnalysis, to new: AllergenAnalysis, custom: [String] = []) -> [RecipeChange] {
        var out: [RecipeChange] = []
        for allergen in Allergen.allCases {
            let before = AllergenCheck.detect(allergen, in: old)?.status, after = AllergenCheck.detect(allergen, in: new)?.status
            if before != after {
                out.append(RecipeChange(key: allergen.rawValue, title: allergen.title, before: before, after: after))
            }
        }
        for entry in custom {
            let before = AllergenCheck.detectCustom(entry, in: old)?.status, after = AllergenCheck.detectCustom(entry, in: new)?.status
            if before != after {
                out.append(RecipeChange(key: "custom:" + Matching.key(entry), title: AllergyProfile.displayName(entry), before: before, after: after))
            }
        }
        return out.sorted { $0.isWorse && !$1.isWorse }
    }

    /// Je Produkt nur die neueste Prüfung (Etiketten mit Namen), älteste zuerst, die erneut geprüft werden sollten.
    /// Lauf 14 (AB1): Die Frist zählt ab `recheckBase` (bei einer älteren Zeile gleicher Marke und gleichen Namens ab
    /// der neuesten solchen Prüfung). Vorher blieb „Erneut prüfen“ nach einer Rezepturänderung für immer an der alten Zeile.
    static func dueForRecheck(_ checks: [Check], now: Date = .now) -> [Check] {
        recheckRows(checks)
            .filter { daysSince($0.base, now: now) >= recheckDays }
            .map(\.check)
            .sorted { $0.date < $1.date }
    }

    /// Lauf 14 (AB1): Ab wann die 90 Tage einer Prüfung zählen: ihr Datum, oder – wurde dieselbe Ware (gleiche Marke,
    /// gleicher Name) später in einer anderen Zeile geprüft (`recheckedLater`) – das Datum der neuesten solchen Prüfung.
    /// Die ältere Zeile wird so erst wieder erinnert, wenn auch die neueste Prüfung dieser Ware alt ist.
    static func recheckBase(_ check: Check, in checks: [Check]) -> Date {
        max(check.date, recheckedLater(check, in: checks) ?? check.date)
    }

    /// Lauf 14 (AB1): Hinweis „alte Prüfung“ in der Detailansicht (Etiketten, nach `recheckBase`).
    static func isDue(_ check: Check, in checks: [Check], now: Date = .now) -> Bool {
        check.kind == .label && daysSince(recheckBase(check, in: checks), now: now) >= recheckDays
    }

    /// Lauf 14 (AB1): Je Zeile die neueste Prüfung mit Kennung und Beginn der Frist (einmal gruppiert, für Liste und
    /// Mitteilungen; `ShelfGroup.recheckedLater(_:among:)` rechnet wie `recheckedLater(_:in:)` auf den fertigen Zeilen).
    static func recheckRows(_ checks: [Check]) -> [(id: String, check: Check, base: Date)] {
        let labels = checks.filter { $0.kind == .label && !Matching.key($0.productName).isEmpty }
        let groups = ShelfGroup.make(labels)
        return groups.map { group -> (id: String, check: Check, base: Date) in
            let latest = group.latest
            let later = ShelfGroup.recheckedLater(group, among: groups) ?? latest.date
            return (id: group.id.storageID ?? latest.productKey, check: latest, base: max(latest.date, later))
        }
    }

    /// Je Zeile der Produktliste (Produkt und Sorte, `ShelfGroup`) die neueste Prüfung (Lauf 5, K6).
    static func latestPerProduct(_ checks: [Check]) -> [Check] {
        latestPerVariant(checks).map(\.check)
    }

    /// Wie `latestPerProduct`, mit fester Kennung der Zeile (für Mitteilungen: zwei Sorten dürfen sich nicht ersetzen).
    /// Lauf 13 (Z7): Jede Zeile erinnert. Lauf 12 (Y6) meldete bei gleicher Marke und gleichem Namen nur die Zeile mit der
    /// neuesten Prüfung; zwei echte Sorten (weniger als die Hälfte gleicher Zutaten, also zwei Zeilen) mit gleichem
    /// gelesenem Namen verloren so die Erinnerung der älteren. Die ältere Zeile trägt stattdessen den Hinweis „Gleicher
    /// Name, andere Zutaten – zuletzt am … geprüft“ (`recheckedLater`, Z1, Lauf 14 AB4) und zeigt kein ruhiges Urteil.
    /// Lauf 14 (AB1): Ihre Frist zählt ab der neuesten Prüfung dieser Ware (`recheckRows`).
    static func latestPerVariant(_ checks: [Check]) -> [(id: String, check: Check)] {
        let labels = checks.filter { $0.kind == .label && !Matching.key($0.productName).isEmpty }
        return ShelfGroup.make(labels).map { group -> (id: String, check: Check) in
            (id: group.id.storageID ?? group.latest.productKey, check: group.latest)
        }
    }

    /// Lauf 13 (Z1): Wurde dieselbe Ware (gleiche Marke, gleicher Name) später in einer anderen Zeile geprüft
    /// (weniger als die Hälfte gleicher Zutaten)? Dann das Datum der neuesten solchen Prüfung, sonst `nil`.
    /// Ohne Marke `nil` (gleicher Name allein kann ein anderer Hersteller sein, Y5).
    static func recheckedLater(_ check: Check, in checks: [Check]) -> Date? {
        guard check.kind == .label, check.hasBrand, !Matching.key(check.productName).isEmpty else { return nil }
        let row: [Check] = ShelfGroup.group(of: check, in: checks)?.checks ?? [check]
        let key = check.productKey
        let newer: [Date] = checks.filter { other in
            other.kind == .label && other.hasBrand && other.productKey == key && other.date > check.date
                && !row.contains { $0 === other }
        }.map(\.date)
        return newer.max()
    }

    static func daysSince(_ date: Date, now: Date = .now) -> Int {
        // Volle Kalendertage wie in der Mitteilung (`RecheckReminder.plans`). Vorher zählten volle 24 Stunden: Die
        // Mitteilung kam um 10 Uhr, „Produkte“ zeigte das am Nachmittag geprüfte Produkt aber noch als nicht fällig.
        let calendar: Calendar = TextLanguage.calendar
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0
    }

    /// Wie oft wurde ein Produkt erneut geprüft? (Produkte mit mindestens zwei Prüfungen)
    static func recheckedProducts(_ checks: [Check]) -> Int {
        let labels = checks.filter { $0.kind == .label && !Matching.key($0.productName).isEmpty }
        return ShelfGroup.make(labels).filter { $0.count >= 2 }.count
    }

    /// Zutatenliste in einer anderen Sprache als der des iPhones.
    static func isForeign(_ check: Check, deviceLanguage: String = Locale.current.language.languageCode?.identifier ?? "de") -> Bool {
        let code = check.labelLanguage.prefix(2)
        return !code.isEmpty && code != deviceLanguage.prefix(2)
    }
}
