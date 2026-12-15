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
        var fromMaterial: Bool
        var certainty: String

        enum CodingKeys: String, CodingKey {
            case vignette, question, options, correctIndex = "correct_index", explanation
            case wrongExplanations = "wrong_explanations", sourcePhoto = "source_photo", sourceHint = "source_hint"
            case fromMaterial = "from_material", certainty
        }
    }

    struct KeyTerm: Codable, Equatable {
        var term: String
        var short: String
    }
}

/// Ein Stapel = ein Skript (eine Fotoreihe). Fotos bleiben nur auf dem Gerät (als JPEG-Daten).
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
    var sourceHint: String = ""
    var sourceQuote: String = ""
    var fromMaterial: Bool = true
    var needsCheck: Bool = false
    // Wiederholung (siehe `Repetition`)
    var box: Int = 0
    var due: Date = Date.now
    var lastSeen: Date?
    var timesRight: Int = 0
    var timesWrong: Int = 0
    /// Letzte Antwort (für die Fehlerspur): -1 = noch nie, 0 = nochmal, 1 = unsicher, 2 = sicher.
    var lastAnswer: Int = -1

    var isQuestion: Bool { options.count == 5 }

    init(front: String, back: String) {
        self.front = front
        self.back = back
    }
}

extension StudyAnalysis {
    /// Neuen Stapel mit allen Karten und Fragen anlegen (noch nicht gespeichert).
    func makeDeck(photos: [Data], now: Date = .now) -> Deck {
        let title = sourceTitle.isEmpty ? topic : sourceTitle
        let deck = Deck(title: title, subject: subject, photos: photos, note: note)
        deck.termNames = keyTerms.map(\.term)
        deck.termShorts = keyTerms.map(\.short)
        for draft in cards {
            let card = StudyCard(front: draft.front, back: draft.back)
            card.sourcePhoto = draft.sourcePhoto
            card.sourceHint = draft.sourceHint
            card.sourceQuote = draft.sourceQuote
            card.fromMaterial = draft.fromMaterial
            card.needsCheck = draft.certainty != "sure" || !draft.fromMaterial
            card.due = now
            card.deck = deck
            deck.cards.append(card)
        }
        for draft in questions where draft.options.count == 5 && (0..<5).contains(draft.correctIndex) {
            let card = StudyCard(front: draft.question, back: draft.explanation)
            card.vignette = draft.vignette
            card.options = draft.options
            card.correctIndex = draft.correctIndex
            card.wrongExplanations = draft.wrongExplanations
            card.sourcePhoto = draft.sourcePhoto
            card.sourceHint = draft.sourceHint
            card.fromMaterial = draft.fromMaterial
            card.needsCheck = draft.certainty != "sure" || !draft.fromMaterial
            card.due = now
            card.deck = deck
            deck.cards.append(card)
        }
        return deck
    }
}
