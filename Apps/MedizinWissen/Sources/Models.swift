import Foundation
import SwiftData

/// Antwort der KI (Format im Proxy unter recipes/medizinwissen.ts): Karteikarten und Prüfungsfragen aus eigenen Lernfotos.
struct StudyAnalysis: Codable, Equatable {
    var isStudyMaterial: Bool
    var refusal: String
    var subject: String
    var topic: String
    var sourceTitle: String
    var cards: [CardDraft]
    var questions: [QuestionDraft]
    var keyTerms: [KeyTerm]
    var note: String

    enum CodingKeys: String, CodingKey {
        case isStudyMaterial = "is_study_material", refusal, subject, topic, sourceTitle = "source_title"
        case cards, questions, keyTerms = "key_terms", note
    }

    /// Zählt als verbrauchtes Foto nur, wenn wirklich Lernstoff erkannt wurde.
    var isUsable: Bool { isStudyMaterial && refusal == "none" && !(cards.isEmpty && questions.isEmpty) }

    /// Warum nichts erzeugt wurde (nil = alles in Ordnung). Schlüssel für `T()`.
    var refusalKey: String? {
        switch refusal {
        case "patient_data": return "refusal.patient_data"
        case "personal_symptoms": return "refusal.personal_symptoms"
        case "not_medical": return "refusal.not_medical"
        case "unreadable": return "refusal.unreadable"
        default: return isUsable ? nil : "refusal.not_medical"
        }
    }

    struct CardDraft: Codable, Equatable {
        var front: String
        var back: String
        var sourcePhoto: Int
        var sourceHint: String
        var sourceQuote: String
        var fromMaterial: Bool
        var certainty: String
        /// Stelle auf dem Foto, auf dem iPhone gesucht (siehe `Place`); kommt nicht vom Vermittler.
        var place: Place? = nil
        /// Die Suche auf dem iPhone hat den Beleg nicht bestätigt (siehe `Evidence`).
        var isUnproven = false

        var needsCheck: Bool { certainty != "sure" || !fromMaterial || isUnproven }

        enum CodingKeys: String, CodingKey {
            case front, back, sourcePhoto = "source_photo", sourceHint = "source_hint", sourceQuote = "source_quote"
            case fromMaterial = "from_material", certainty
        }
    }

    struct QuestionDraft: Codable, Equatable {
        var vignette: String
        var question: String
        var options: [String]
        var correctIndex: Int
        var explanation: String
        var wrongExplanations: [String]
        var sourcePhoto: Int
        var sourceHint: String
        /// Wörtliche Stelle im Skript. Ältere Antworten des Vermittlers hatten sie bei Fallfragen nicht.
        var sourceQuote: String?
        var fromMaterial: Bool
        var certainty: String
        var place: Place? = nil
        var isUnproven = false

        var needsCheck: Bool { certainty != "sure" || !fromMaterial || isUnproven }

        enum CodingKeys: String, CodingKey {
            case vignette, question, options, correctIndex = "correct_index", explanation
            case wrongExplanations = "wrong_explanations", sourcePhoto = "source_photo", sourceHint = "source_hint"
            case sourceQuote = "source_quote", fromMaterial = "from_material", certainty
        }
    }

    struct KeyTerm: Codable, Equatable {
        var term: String
        var short: String
    }
}

/// Ein Skript (eine Fotoreihe). Fotos bleiben nur auf dem Gerät (als JPEG-Daten).
@Model
final class Deck {
    var id: UUID = UUID()
    var title: String = ""
    var subject: String = "other"
    var created: Date = Date.now
    /// Verkleinerte Fotos des Skripts (für „Quelle zeigen“); bleiben auf dem Gerät.
    @Attribute(.externalStorage) var photos: [Data] = []
    var note: String = ""
    /// Fachbegriffe mit Kurzerklärung aus der Auswertung (gleich lange Listen).
    var termNames: [String] = []
    var termShorts: [String] = []
    @Relationship(deleteRule: .cascade, inverse: \StudyCard.deck) var cards: [StudyCard] = []

    init(title: String, subject: String, photos: [Data] = [], note: String = "") {
        self.title = title
        self.subject = subject
        self.photos = photos
        self.note = note
    }

    /// Karte anhängen, nie doppelt: Bei schon gespeicherten Skripten trägt SwiftData die Gegenseite selbst ein.
    func add(_ card: StudyCard) {
        card.deck = self
        if !cards.contains(where: { $0.id == card.id }) { cards.append(card) }
    }
}

/// Eine Lernkarte: Karteikarte (front/back) oder Fallfrage (options gesetzt).
@Model
final class StudyCard {
    var id: UUID = UUID()
    var deck: Deck?
    var front: String = ""
    var back: String = ""
    /// Nur bei Fallfragen: Fallbeschreibung, 5 Antworten, richtige Antwort, Begründungen.
    var vignette: String = ""
    var options: [String] = []
    var correctIndex: Int = 0
    var wrongExplanations: [String] = []
    var sourcePhoto: Int = 1
    /// Seitennummer im PDF, aus dem das Foto stammt; 0 = Kamerafoto oder ältere Karte.
    var pdfPage: Int = 0
    var sourceHint: String = ""
    var sourceQuote: String = ""
    var fromMaterial: Bool = true
    var needsCheck: Bool = false
    /// Von Hand angelegt: keine Quelle im Foto, keine Prüf-Markierung.
    var isOwn: Bool = false
    /// Stelle auf dem Foto als Zahlen (siehe `Place.numbers`); leer = keine gefunden.
    var placeNumbers: [Double] = []
    /// Wurde die Stelle schon gesucht? Ältere Karten holen das beim ersten Öffnen nach.
    var placeSearched: Bool = false
    /// Wurde der Beleg schon mit dem Foto verglichen (Zeile da, gleiche Zahlen)? Ältere Karten holen das einmal nach.
    var evidenceChecked: Bool = false
    // Wiederholung (siehe `Repetition`)
    var box: Int = 0
    var due: Date = Date.now
    /// Zeitzone, in der `due` gesetzt wurde; leer bei älteren Karten (siehe `dueDay`).
    var dueZone: String = ""
    var lastSeen: Date?
    var timesRight: Int = 0
    var timesWrong: Int = 0
    /// Letzte Antwort (für „Gezielt üben“): -1 = noch nie, 0 = nochmal, 1 = unsicher, 2 = sicher.
    var lastAnswer: Int = -1

    var isQuestion: Bool { options.count == 5 }

    var place: Place? {
        get { Place(numbers: placeNumbers) }
        set {
            placeNumbers = newValue?.numbers ?? []
            placeSearched = true
        }
    }

    init(front: String, back: String) {
        self.front = front
        self.back = back
    }
}

/// Eine gegebene Antwort. Das Protokoll trägt die Fehlerspur; an der Karte allein stünde nur die letzte Antwort.
@Model
final class Review {
    var id: UUID = UUID()
    var date: Date = Date.now
    var subject: String = "other"
    /// 0 = nochmal, 1 = unsicher, 2 = sicher.
    var answer: Int = 0

    init(date: Date, subject: String, answer: Repetition.Answer) {
        self.date = date
        self.subject = subject
        self.answer = answer.code
    }
}

/// Ergebnis einer Prüfung auf Zeit.
@Model
final class ExamRecord {
    var id: UUID = UUID()
    var date: Date = Date.now
    /// Leer = alle Fächer.
    var subject: String = ""
    var correct: Int = 0
    var total: Int = 0
    var seconds: Int = 0

    init(date: Date, subject: String, correct: Int, total: Int, seconds: Int) {
        self.date = date
        self.subject = subject
        self.correct = correct
        self.total = total
        self.seconds = seconds
    }
}

extension StudyAnalysis {
    /// Neues Skript mit allen Karten und Fragen anlegen (noch nicht gespeichert).
    func makeDeck(photos: [Data], pdfPages: [Int] = [], now: Date = .now) -> Deck {
        let deck = Deck(title: sourceTitle.isEmpty ? topic : sourceTitle, subject: subject, note: note)
        append(to: deck, photos: photos, pdfPages: pdfPages, now: now)
        return deck
    }

    /// Karten, Fragen, Fachbegriffe und Fotos an ein Skript anhängen. Die Fotonummern zählen dort weiter.
    /// `pdfPages` = Seitennummer im PDF je Foto dieses Durchgangs, leer bei Kamerafotos.
    func append(to deck: Deck, photos: [Data], pdfPages: [Int] = [], now: Date = .now) {
        let offset = deck.photos.count
        deck.photos.append(contentsOf: photos)
        // Der Hinweis der KI gilt auch für Karten, die in ein vorhandenes Skript kommen.
        if !note.isEmpty, !deck.note.contains(note) { deck.note = deck.note.isEmpty ? note : deck.note + "\n" + note }
        for term in keyTerms where !deck.termNames.contains(term.term) {
            deck.termNames.append(term.term)
            deck.termShorts.append(term.short)
        }
        for draft in cards {
            let card = StudyCard(front: draft.front, back: draft.back)
            card.sourcePhoto = Self.photoNumber(draft.sourcePhoto, of: photos.count, after: offset)
            card.pdfPage = Self.pdfPage(draft.sourcePhoto, in: pdfPages)
            card.sourceHint = draft.sourceHint
            card.sourceQuote = draft.sourceQuote
            card.fromMaterial = draft.fromMaterial
            card.needsCheck = draft.needsCheck
            card.takeEvidence(draft.place, isUnproven: draft.isUnproven)
            card.due = now
            deck.add(card)
        }
        for draft in questions where draft.isValid {
            let card = StudyCard(front: draft.question, back: draft.explanation)
            card.vignette = draft.vignette
            card.options = draft.options
            card.correctIndex = draft.correctIndex
            card.wrongExplanations = draft.wrongExplanations
            card.sourcePhoto = Self.photoNumber(draft.sourcePhoto, of: photos.count, after: offset)
            card.pdfPage = Self.pdfPage(draft.sourcePhoto, in: pdfPages)
            card.sourceHint = draft.sourceHint
            card.sourceQuote = draft.sourceQuote ?? ""
            card.fromMaterial = draft.fromMaterial
            card.needsCheck = draft.needsCheck
            card.takeEvidence(draft.place, isUnproven: draft.isUnproven)
            card.due = now
            deck.add(card)
        }
    }

    private static func pdfPage(_ number: Int, in pages: [Int]) -> Int {
        pages.indices.contains(number - 1) ? pages[number - 1] : 0
    }

    /// Fotonummer im Skript. Nennt die KI ein Foto, das es nicht gibt, bleibt 0: Sonst zeigte die Karte später auf ein fremdes Foto.
    private static func photoNumber(_ number: Int, of count: Int, after offset: Int) -> Int {
        number < 1 || (count > 0 && number > count) ? 0 : number + offset
    }

    /// Antworten jeder Fallfrage mischen: KI-Dienste setzen die richtige Antwort auffällig oft an die erste Stelle.
    func shufflingOptions<G: RandomNumberGenerator>(using generator: inout G) -> StudyAnalysis {
        var copy = self
        for i in copy.questions.indices where copy.questions[i].isValid {
            let old = copy.questions[i]
            let order = Array(0..<5).shuffled(using: &generator)
            copy.questions[i].options = order.map { old.options[$0] }
            copy.questions[i].correctIndex = order.firstIndex(of: old.correctIndex) ?? 0
            if old.wrongExplanations.count == 5 {
                copy.questions[i].wrongExplanations = order.map { old.wrongExplanations[$0] }
            }
        }
        return copy
    }

    func shufflingOptions() -> StudyAnalysis {
        var generator = SystemRandomNumberGenerator()
        return shufflingOptions(using: &generator)
    }
}

extension StudyAnalysis.QuestionDraft {
    var isValid: Bool { options.count == 5 && (0..<5).contains(correctIndex) }
}

/// Alles, was die App selbst gespeichert hat, wieder entfernen.
enum StudyStore {
    /// Einzeln löschen statt gesammelt: Das gesammelte Löschen von SwiftData scheitert an der Verbindung Skript–Karte
    /// und hätte die Karten stillschweigend stehen lassen.
    static func wipe(_ context: ModelContext) throws {
        for deck in try context.fetch(FetchDescriptor<Deck>()) { context.delete(deck) }
        try context.save()
        for card in try context.fetch(FetchDescriptor<StudyCard>()) { context.delete(card) }
        for review in try context.fetch(FetchDescriptor<Review>()) { context.delete(review) }
        for exam in try context.fetch(FetchDescriptor<ExamRecord>()) { context.delete(exam) }
        try context.save()
    }

    /// Ein Skript mit seinen Karten und Fotos löschen, auch aus dem Zwischenspeicher der Auswertungen. Andere Skripte bleiben.
    /// `false`: Das Löschen ließ sich nicht sichern, alles ist noch da.
    @discardableResult
    static func delete(_ deck: Deck, in context: ModelContext, cache: URL = AnalysisCache.folder,
                       saving: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        context.delete(deck)
        guard keepOrUndo(context, saving: saving) else { return false }
        AnalysisCache.clear(in: cache)
        return true
    }

    /// Von Hand Geschriebenes sofort sichern. `false`, wenn das iPhone nicht speichern konnte.
    static func keep(_ context: ModelContext, saving: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        do {
            try saving(context)
            return true
        } catch {
            return false
        }
    }

    /// Sichern; geht es nicht, steht alles wieder wie davor.
    static func keepOrUndo(_ context: ModelContext, saving: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        if keep(context, saving: saving) { return true }
        context.rollback()
        return false
    }

    /// Eine Karte löschen; zurück kommt alles, was sie ausmachte, für „Rückgängig“. `nil`: Es ließ sich nicht sichern, die Karte ist noch da.
    static func remove(_ card: StudyCard, in context: ModelContext, saving: (ModelContext) throws -> Void = { try $0.save() }) -> CardBackup? {
        // Zweimal schnell getippt: Die Karte ist schon weg, und einen gelöschten Datensatz darf niemand mehr lesen.
        guard !card.isGone else { return nil }
        let backup = CardBackup(card)
        context.delete(card)
        return keepOrUndo(context, saving: saving) ? backup : nil
    }

    /// Antwort eintragen: Karte weiterschieben und im Protokoll festhalten.
    static func record(_ answer: Repetition.Answer, for card: StudyCard, in context: ModelContext, now: Date = .now) {
        Repetition.apply(answer, to: card, now: now, exam: StudyPlan.exam())
        context.insert(Review(date: now, subject: card.deck?.subject ?? "other", answer: answer))
    }
}

/// Eine gelöschte Karte samt Lernstand und Fundstelle, nur im Arbeitsspeicher.
struct CardBackup {
    let deck: Deck?
    private let id: UUID
    private let front, back, vignette, sourceHint, sourceQuote, dueZone: String
    private let options, wrongExplanations: [String]
    private let correctIndex, sourcePhoto, pdfPage, box, timesRight, timesWrong, lastAnswer: Int
    private let fromMaterial, needsCheck, isOwn, placeSearched, evidenceChecked: Bool
    private let placeNumbers: [Double]
    private let due: Date
    private let lastSeen: Date?

    init(_ card: StudyCard) {
        deck = card.deck
        id = card.id
        front = card.front
        back = card.back
        vignette = card.vignette
        sourceHint = card.sourceHint
        sourceQuote = card.sourceQuote
        dueZone = card.dueZone
        options = card.options
        wrongExplanations = card.wrongExplanations
        correctIndex = card.correctIndex
        sourcePhoto = card.sourcePhoto
        pdfPage = card.pdfPage
        box = card.box
        timesRight = card.timesRight
        timesWrong = card.timesWrong
        lastAnswer = card.lastAnswer
        fromMaterial = card.fromMaterial
        needsCheck = card.needsCheck
        isOwn = card.isOwn
        placeSearched = card.placeSearched
        evidenceChecked = card.evidenceChecked
        placeNumbers = card.placeNumbers
        due = card.due
        lastSeen = card.lastSeen
    }

    /// Dieselbe Karte zurück in ihr Skript. `false`, wenn es das Skript nicht mehr gibt oder nicht gespeichert werden konnte.
    @discardableResult
    func restore(in context: ModelContext) -> Bool {
        guard let deck, !deck.isDeleted, deck.modelContext != nil else { return false }
        let card = StudyCard(front: front, back: back)
        card.id = id
        card.vignette = vignette
        card.sourceHint = sourceHint
        card.sourceQuote = sourceQuote
        card.dueZone = dueZone
        card.options = options
        card.wrongExplanations = wrongExplanations
        card.correctIndex = correctIndex
        card.sourcePhoto = sourcePhoto
        card.pdfPage = pdfPage
        card.box = box
        card.timesRight = timesRight
        card.timesWrong = timesWrong
        card.lastAnswer = lastAnswer
        card.fromMaterial = fromMaterial
        card.needsCheck = needsCheck
        card.isOwn = isOwn
        card.placeSearched = placeSearched
        card.evidenceChecked = evidenceChecked
        card.placeNumbers = placeNumbers
        card.due = due
        card.lastSeen = lastSeen
        context.insert(card)
        deck.add(card)
        // Sonst stünde die Karte nach einem zweiten Versuch doppelt da.
        return StudyStore.keepOrUndo(context)
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
/// Ein Eintrag, der noch nie gespeichert war, gilt nicht als gelöscht: Seine Felder lassen sich lesen.
extension PersistentModel {
    var isGone: Bool { isDeleted || (modelContext == nil && persistentModelID.storeIdentifier != nil) }
}
