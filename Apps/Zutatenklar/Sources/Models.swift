import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/halal.ts)
// Die KI liest nur und ordnet die Herkunft ein. Das Urteil rechnet die App selbst (siehe Rules.swift).

struct LabelReading: Codable, Equatable {
    var isIngredientList: Bool
    var readable: Readability
    var product: ProductInfo
    var rawText: String
    var ingredients: [ReadIngredient]
    var seals: [Seal]
    var mayContain: [String]
    var photoTip: String
    /// Ein weiteres Foto wurde angehängt („Rest fotografieren“).
    var joined: Bool? = nil
    /// Der Nutzer hat mit der Packung verglichen und die Liste für vollständig erklärt.
    var confirmed: Bool? = nil
    /// Sagt die Auswertung, ob Anfang und Ende der Liste zu sehen sind und ob mehrere Fotos lückenlos aneinander anschließen;
    /// `nil` bei älteren Prüfungen.
    var showsStart: Bool? = nil
    var showsEnd: Bool? = nil
    var gapless: Bool? = nil
    /// Was die Person ausdrücklich zurückgenommen hat („Steht nicht als Zutat auf der Packung“), so wie es gedruckt war. Steht am Ergebnis.
    var notIngredients: [String]? = nil
    /// Dieselben Zutaten mit allem, was gelesen wurde (Herkunft, Alkohol), falls sie „doch draufstehen“.
    var takenBackItems: [ReadIngredient]? = nil
    /// Verlesene Textstellen des Volltextes, die die Person berichtigt hat („Sa1z“ → „Salz“). Der Volltext selbst bleibt, wie er gelesen wurde.
    var corrected: [String]? = nil
    /// Wie oft schon ein Rest derselben Packung dazukam.
    var restPhotos: Int? = nil

    enum CodingKeys: String, CodingKey {
        case isIngredientList = "is_ingredient_list", readable, product, rawText = "raw_text", ingredients, seals
        case mayContain = "may_contain", photoTip = "photo_tip", joined, confirmed
        case showsStart = "shows_start", showsEnd = "shows_end", gapless
        case notIngredients = "not_ingredients", takenBackItems = "taken_back", corrected, restPhotos = "rest_photos"
    }

    /// Wie gut die Liste gelesen ist, in Worten.
    var readableTitle: String { confirmed == true && readable == .full ? T("readable.confirmed") : readable.title }

    /// Der Nutzer hat verglichen: Die Liste gilt als vollständig (und das steht so dabei).
    var confirmedComplete: LabelReading {
        var copy = self
        copy.readable = .full
        copy.confirmed = true
        return copy
    }

    /// Hängt den Rest der Liste an. Was schon da ist, kommt nicht doppelt; gestrichen wird nie etwas (ein abgeschnittenes
    /// Wort bleibt stehen und gilt als fraglich, bis der Nutzer es berichtigt).
    /// Ob zwischen zwei Fotos etwas fehlt, sieht die App nicht. Die Liste bleibt darum immer „nicht vollständig“, auch wenn das
    /// zweite Foto für sich scharf ist, bis die Person mit der Packung verglichen und bestätigt hat (Nachprüfung N1).
    func appending(_ rest: LabelReading) -> LabelReading {
        var copy = self
        var known = Set(ingredients.map { Lexicon.fold($0.printed) })
        for item in rest.ingredients where known.insert(Lexicon.fold(item.printed)).inserted { copy.ingredients.append(item) }
        for seal in rest.seals where !copy.seals.contains(seal) { copy.seals.append(seal) }
        for trace in rest.mayContain where !copy.mayContain.contains(trace) { copy.mayContain.append(trace) }
        copy.rawText = [rawText, rest.rawText].filter { !$0.isEmpty }.joined(separator: "\n")
        copy.readable = .partial
        copy.confirmed = nil
        copy.showsStart = nil
        copy.showsEnd = nil
        copy.gapless = nil
        copy.photoTip = rest.photoTip
        copy.joined = true
        copy.restPhotos = (restPhotos ?? 0) + 1
        if copy.product.name.isEmpty { copy.product = rest.product }
        return copy
    }

    /// Brauchbar = eine Zutatenliste, die wenigstens teilweise lesbar ist. Sonst kostet das Foto keine Gratis-Prüfung.
    var isUsable: Bool { isIngredientList && readable != .unreadable && !ingredients.isEmpty }

    /// Frisch von der Kamera: vollständig nur, wenn Anfang und Ende der Liste belegt sind, bei mehreren Fotos („Rest der Liste“) auch die
    /// Überlappung. Sonst fragt die App, ob alles da ist.
    func fromPhotos(_ count: Int) -> LabelReading {
        guard readable == .full, confirmed != true else { return self }
        if showsStart == true, showsEnd == true, count < 2 || gapless == true { return self }
        var copy = self
        copy.readable = .partial
        copy.joined = true
        return copy
    }

    /// Übernimmt Zutaten, die nur im Volltext stehen, in die Aufzählung.
    func adding(_ missing: [ReadIngredient]) -> LabelReading {
        var copy = self
        copy.ingredients += missing
        return copy
    }

    /// „Steht nicht als Zutat auf der Packung“: Nur diese Warnung ist zurückgenommen, und das bleibt am Ergebnis sichtbar.
    func ignoring(_ missing: [ReadIngredient]) -> LabelReading {
        guard !missing.isEmpty else { return self }
        var copy = self
        var known = Set((notIngredients ?? []).map(Lexicon.fold))
        copy.notIngredients = (notIngredients ?? []) + missing.map(\.printed).filter { known.insert(Lexicon.fold($0)).inserted }
        let kept = Set((takenBackItems ?? []).map { Lexicon.fold($0.printed) })
        copy.takenBackItems = (takenBackItems ?? []) + missing.filter { !kept.contains(Lexicon.fold($0.printed)) }
        return copy
    }

    /// Eine zurückgenommene Zutat, wie sie gelesen wurde.
    func takenBackItem(_ printed: String) -> ReadIngredient? {
        takenBackItems?.first { Lexicon.fold($0.printed) == Lexicon.fold(printed) }
    }

    /// „Steht doch drauf“: Die zurückgenommene Zutat kommt in die Liste und zählt wieder.
    func restoring(_ printed: String) -> LabelReading {
        var copy = self
        copy.notIngredients = (notIngredients ?? []).filter { Lexicon.fold($0) != Lexicon.fold(printed) }
        copy.takenBackItems = takenBackItems?.filter { Lexicon.fold($0.printed) != Lexicon.fold(printed) }
        return copy.adding([takenBackItem(printed) ?? ReadIngredient.typed(printed)])
    }

    /// Zurückgenommenes, das nicht wieder in der Liste steht.
    var takenBack: [String] {
        let listed = Set(ingredients.map { Lexicon.fold($0.printed) })
        return (notIngredients ?? []).filter { !listed.contains(Lexicon.fold($0)) }
    }

    /// Stellen des Volltextes, die sich nicht mehr melden: zurückgenommen oder berichtigt.
    var settledTexts: [String] { (notIngredients ?? []) + (corrected ?? []) }

    /// Aufgeräumt: leere Einträge weg, E-Nummern einheitlich ("e 471" → "E471").
    var cleaned: LabelReading {
        var copy = self
        copy.ingredients = ingredients.compactMap { item in
            var item = item
            item.printed = item.printed.trimmingCharacters(in: .whitespacesAndNewlines)
            item.name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
            item.eNumber = Lexicon.normalizedENumber(item.eNumber)
            if item.printed.isEmpty && item.name.isEmpty { return nil }
            if item.printed.isEmpty { item.printed = item.name }
            if item.name.isEmpty { item.name = item.printed }
            return item
        }
        copy.seals = seals.filter { !$0.label.trimmingCharacters(in: .whitespaces).isEmpty }
        // „Vollständig“ gilt nur, wenn Anfang und Ende der Liste zu sehen sind.
        if copy.readable == .full, confirmed != true, showsStart == false || showsEnd == false { copy.readable = .partial }
        copy.mayContain = mayContain.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return copy
    }
}

enum Readability: String, Codable, CaseIterable {
    case full, partial, unreadable
    var title: String { T("readable.\(rawValue)") }
}

struct ProductInfo: Codable, Equatable {
    var name: String
    var brand: String
    var labelLanguage: String

    enum CodingKeys: String, CodingKey {
        case name, brand, labelLanguage = "label_language"
    }
}

/// Woher eine Zutat stammt (gleiche Liste wie `SOURCES` im Proxy).
enum Source: String, Codable, CaseIterable {
    case plant
    case syntheticOrMineral = "synthetic_or_mineral"
    case microbial, dairy, egg, bee, fish, shellfish, insect, pork, beef, poultry
    case otherMeat = "other_meat"
    case animalUnspecified = "animal_unspecified"
    case alcohol, unknown

    var title: String { T("source.\(rawValue)") }

    /// Unbekannte Werte (neue Proxy-Fassung) werden zu "unbekannt" statt die ganze Antwort zu verwerfen.
    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = Source(rawValue: raw) ?? .unknown
    }

    var isLandMeat: Bool { [.beef, .poultry, .otherMeat].contains(self) }
    var isMeat: Bool { isLandMeat || self == .pork }
}

struct ReadIngredient: Codable, Equatable, Hashable {
    var printed: String
    var name: String
    var eNumber: String
    var source: Source
    var sourceStated: Bool
    var alcohol: Bool
    var note: String

    enum CodingKeys: String, CodingKey {
        case printed, name, eNumber = "e_number", source, sourceStated = "source_stated", alcohol, note
    }

    /// Eine Zutat, die der Nutzer selbst eingetippt hat (die KI hat sie nicht gesehen).
    static func typed(_ text: String) -> ReadIngredient {
        let e = Lexicon.normalizedENumber(text)
        let plant = Lexicon.statesPlant(text)
        return ReadIngredient(printed: text, name: text, eNumber: e, source: plant ? .plant : .unknown,
                              sourceStated: plant, alcohol: false, note: "")
    }
}

enum SealKind: String, Codable, CaseIterable {
    case halal, kosher, vegan, vegetarian, other

    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = SealKind(rawValue: raw) ?? .other
    }
}

struct Seal: Codable, Equatable, Hashable {
    var label: String
    var kind: SealKind
}

// MARK: - Profil (bleibt auf dem iPhone, wird nie verschickt)

enum Diet: String, CaseIterable, Identifiable, Codable {
    case halal, kosher, vegetarian, vegan
    var id: String { rawValue }
    var title: String { T("diet.\(rawValue)") }
    var subtitle: String { T("diet.\(rawValue).sub") }
    /// Neutrale Zeichen, für alle vier gleich gewählt (keine religiösen Symbole).
    var symbol: String {
        switch self {
        case .halal: return "h.square.fill"
        case .kosher: return "k.square.fill"
        case .vegetarian: return "carrot.fill"
        case .vegan: return "leaf.fill"
        }
    }
}

enum Strictness: String, CaseIterable, Identifiable, Codable {
    case normal, strict
    var id: String { rawValue }
    var title: String { T("strict.\(rawValue)") }
    var subtitle: String { T("strict.\(rawValue).sub") }
    var symbol: String { self == .strict ? "checkmark.shield.fill" : "scalemass.fill" }
}

/// Strittige Punkte, die Auslegungen unterschiedlich sehen. Statt Rechtsschulen zu nennen, entscheidet jeder selbst
/// (Funktionsvergleich Nr. 4). Gilt nur für Einstufungen, die in der Tabelle als strittig markiert sind.
enum Topic: String, CaseIterable, Identifiable, Codable {
    case alcoholCarrier = "alcohol", insect, shellfish
    var id: String { rawValue }
    var title: String { T("topic.\(rawValue)") }
    var subtitle: String { T("topic.\(rawValue).sub") }
    /// Für welche Ernährungsweisen der Punkt überhaupt strittig ist.
    var diets: [Diet] {
        switch self {
        case .alcoholCarrier, .shellfish: return [.halal]
        case .insect: return [.halal, .kosher, .vegetarian]
        }
    }
}

enum TopicChoice: String, CaseIterable, Identifiable, Codable {
    /// Wie die allgemeine Strenge.
    case auto, acceptable = "ok", avoid
    var id: String { rawValue }
    var title: String { T("topic.choice.\(rawValue)") }
}

struct DietProfile: Equatable {
    var diets: [Diet]
    var strictness: Strictness
    /// Nur abweichende Wahl; fehlt ein Punkt, gilt die Strenge.
    var topics: [Topic: TopicChoice]

    init(diets: [Diet], strictness: Strictness, topics: [Topic: TopicChoice] = [:]) {
        self.diets = diets.isEmpty ? [.halal] : Diet.allCases.filter { diets.contains($0) }
        self.strictness = strictness
        self.topics = topics.filter { $0.value != .auto }
    }

    func choice(_ topic: Topic) -> TopicChoice { topics[topic] ?? .auto }

    /// Strittige Punkte, die zu den gewählten Ernährungsweisen passen.
    var relevantTopics: [Topic] { Topic.allCases.filter { topic in topic.diets.contains { diets.contains($0) } } }

    init(answers: OnboardingAnswers) {
        let diets = answers.list("diets").compactMap(Diet.init(rawValue:))
        self.init(diets: diets, strictness: Strictness(rawValue: answers["strictness"] ?? "") ?? .normal)
    }

    /// Eigene Schlüssel, damit Ansichten über `@AppStorage` sofort neu abgleichen, wenn sich das Profil ändert.
    static let dietsKey = "zutatenklar.diets"
    static let strictKey = "zutatenklar.strictness"

    static func load() -> DietProfile {
        let defaults = UserDefaults.standard
        return from(dietsRaw: defaults.string(forKey: dietsKey) ?? "", strictRaw: defaults.string(forKey: strictKey) ?? "")
    }

    static func from(dietsRaw: String, strictRaw: String) -> DietProfile {
        guard !dietsRaw.isEmpty else { return DietProfile(answers: OnboardingStore.load()) }
        let diets = dietsRaw.split(separator: ",").compactMap { Diet(rawValue: String($0)) }
        // Strenge und strittige Punkte teilen sich einen Schlüssel ("normal;alcohol=ok;insect=avoid"),
        // damit jede Ansicht mit einem einzigen @AppStorage sofort neu abgleicht.
        let parts = strictRaw.split(separator: ";").map(String.init)
        var topics: [Topic: TopicChoice] = [:]
        for part in parts.dropFirst() {
            let pair = part.split(separator: "=").map(String.init)
            if pair.count == 2, let topic = Topic(rawValue: pair[0]), let choice = TopicChoice(rawValue: pair[1]) {
                topics[topic] = choice
            }
        }
        return DietProfile(diets: diets, strictness: Strictness(rawValue: parts.first ?? "") ?? .normal, topics: topics)
    }

    var strictRaw: String {
        ([strictness.rawValue] + Topic.allCases.compactMap { topic in
            topics[topic].map { "\(topic.rawValue)=\($0.rawValue)" }
        }).joined(separator: ";")
    }

    func save() {
        UserDefaults.standard.set(diets.map(\.rawValue).joined(separator: ","), forKey: Self.dietsKey)
        UserDefaults.standard.set(strictRaw, forKey: Self.strictKey)
        var answers = OnboardingStore.load()
        answers["diets"] = diets.map(\.rawValue).joined(separator: ",")
        answers["strictness"] = strictness.rawValue
        OnboardingStore.save(answers)
    }

    var summary: String { diets.map(\.title).joined(separator: " · ") }
}

// MARK: - Geprüftes Produkt (nur auf dem iPhone)

@Model
final class Check {
    var date: Date = Date()
    var productName: String = ""
    var brand: String = ""
    var readingData: Data?
    /// Eigene Angaben des Nutzers je Zutat (z. B. "Hersteller sagt: pflanzlich"), als JSON.
    var overridesData: Data?
    var onShelf: Bool = false
    var askedMakerAt: Date?
    var makerAnswered: Bool = false
    /// Einkaufsliste aus gemerkten Produkten (nur auf dem iPhone).
    var onList: Bool = false
    var listDone: Bool = false
    @Attribute(.externalStorage) var photo: Data?
    /// Feste Kennung für die Erinnerung (die Kennung der Datenbank ist nach einem Neustart eine andere).
    var reminderID: String = ""
    /// Art des Produkts (`ProductKind`), freiwillig gewählt. Optional: Ältere Prüfungen bleiben lesbar.
    var kindRaw: String?
    /// Großes Foto der Zutatenliste für die Ansicht mit Strichen, nur auf dem iPhone. Fehlt bei älteren Prüfungen.
    @Attribute(.externalStorage) var labelPhoto: Data?
    /// Wörter dieses Fotos mit ihrer Lage (`LabelWord`), als JSON. `nil` = noch nicht gesucht.
    var labelWordsData: Data?

    init(reading: LabelReading, photo: Data?) {
        self.productName = reading.product.name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.brand = reading.product.brand.trimmingCharacters(in: .whitespacesAndNewlines)
        self.readingData = try? JSONEncoder().encode(reading)
        self.photo = photo
    }

    var reading: LabelReading? {
        get { readingData.flatMap { try? JSONDecoder().decode(LabelReading.self, from: $0) } }
        set { readingData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }

    var labelWords: [LabelWord]? {
        get { labelWordsData.flatMap { try? JSONDecoder().decode([LabelWord].self, from: $0) } }
        set { labelWordsData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }

    var overrides: [String: Override] {
        get { overridesData.flatMap { try? JSONDecoder().decode([String: Override].self, from: $0) } ?? [:] }
        set { overridesData = try? JSONEncoder().encode(newValue) }
    }

    var displayName: String {
        let name = productName.isEmpty ? T("product.unknown") : productName
        return brand.isEmpty ? name : "\(name) · \(brand)"
    }
}

/// Was der Nutzer über eine Zutat besser weiß (z. B. Antwort des Herstellers).
struct Override: Codable, Equatable, Hashable {
    var source: Source
    var alcoholFree: Bool
}

// MARK: - Rückfrage zu einer Zutat (ohne Foto, Rezept "halal-frage")

/// Antwort der KI auf eine Rückfrage. Ändert die Einstufung nie; die rechnet weiter das Gerät.
struct IngredientAnswer: Codable, Equatable {
    enum Needs: String, Codable { case none, maker, photo }
    var answer: String
    var needs: Needs

    init(answer: String, needs: Needs) {
        self.answer = answer
        self.needs = needs
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        answer = try c.decode(String.self, forKey: .answer)
        needs = (try? c.decode(Needs.self, forKey: .needs)) ?? .none
    }
}

enum IngredientQuestion {
    static let recipeID = "halal-frage"

    /// Was zur Rückfrage übertragen wird (steht so im Datenblatt): nur Angaben zur Zutat und ein Ausschnitt der
    /// gelesenen Liste. Nie das Profil, nie eine Einstufung (die verriete die Ernährungsweise).
    static func summary(for ingredient: ReadIngredient, reading: LabelReading) -> String {
        var parts = ["Ingredient as printed: \(ingredient.printed)", "Common name: \(ingredient.name)"]
        if !ingredient.eNumber.isEmpty { parts.append("E-number: \(ingredient.eNumber)") }
        parts.append(ingredient.sourceStated
                     ? "Source stated on the label: \(ingredient.source.rawValue)"
                     : "Source not stated on the label")
        if ingredient.alcohol { parts.append("Label mentions alcohol for this ingredient") }
        if !reading.product.name.isEmpty { parts.append("Product: \(reading.product.name)") }
        if !reading.rawText.isEmpty { parts.append("Ingredient list (excerpt): \(reading.rawText.prefix(900))") }
        return String(parts.joined(separator: "; ").prefix(2000))
    }

    /// Vorschläge, damit niemand tippen muss (Messlatte Nr. 33).
    static func suggestions(for ingredient: ReadIngredient) -> [String] {
        var list = [T("followup.s.source"), T("followup.s.label")]
        if ingredient.alcohol { list.append(T("followup.s.alcohol")) } else { list.append(T("followup.s.alternative")) }
        return list
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
/// Ein Eintrag, der noch nie gespeichert war, gilt nicht als gelöscht: Seine Felder lassen sich lesen.
extension PersistentModel {
    var isGone: Bool { isDeleted || (modelContext == nil && persistentModelID.storeIdentifier != nil) }
}
