import Foundation
import SwiftData

// MARK: - Antwort der KI (Format im Proxy unter recipes/pregnancy.ts)

struct FoodCheckAnalysis: Codable, Equatable {
    var isFood: Bool
    var photoKind: String
    var photoQuality: String
    var dishName: String
    var verdict: String
    var verdictReason: String
    var confidence: String
    var labelText: String
    var items: [FoodItem]
    var caffeineMg: Int
    var containsAlcohol: Bool
    var makeItSafe: [String]
    var checkYourself: [String]
    var goodForYou: [NutrientNote]
    var note: String

    enum CodingKeys: String, CodingKey {
        case isFood = "is_food", photoKind = "photo_kind", photoQuality = "photo_quality", dishName = "dish_name"
        case verdict, verdictReason = "verdict_reason", confidence, labelText = "label_text", items, caffeineMg = "caffeine_mg"
        case containsAlcohol = "contains_alcohol", makeItSafe = "make_it_safe", checkYourself = "check_yourself"
        case goodForYou = "good_for_you", note
    }

    /// Kein Essen erkannt, Foto unbrauchbar oder Etikett nicht vollständig lesbar: kein Urteil,
    /// sondern "bitte neu fotografieren". Kostet keine Gratis-Prüfung.
    var isUsable: Bool {
        guard isFood, photoQuality != "poor", !items.isEmpty, verdict != "unclear", !isRemedy else { return false }
        return !(isPackage && confidence == "low")
    }

    var isPackage: Bool { photoKind == "label" || photoKind == "packaged" }

    /// Medikament, Nahrungsergänzung, Heilkraut oder Kosmetik: Das prüft die App selbst, gleich was die KI meldet. Kein Urteil.
    /// Der Dienst meldet dann oft „kein Essen“; Name und Zutaten kommen trotzdem mit.
    var isRemedy: Bool {
        Remedies.isRemedy(dishName) || items.contains { Remedies.isRemedy($0.name) } || Remedies.isDeclared(onLabel: labelText)
    }

    /// Zutatenliste nicht ganz gelesen. Der Dienst meldet „high“ nur, wenn die ganze Liste lesbar war. Solange etwas fehlt,
    /// kann keine Antwort zu einer einzelnen Zutat das Ergebnis Grün machen.
    var isListIncomplete: Bool {
        let text = labelText.trimmingCharacters(in: .whitespacesAndNewlines)
        // Eine Packung ohne ganz gelesene Zutatenliste passt nie, auch wenn die KI „ok“ meldet.
        if isPackage { return confidence != "high" || text.isEmpty || text.hasSuffix("…") || text.hasSuffix("...") }
        return confidence != "high" && Verdict(raw: verdict) != .ok && !text.isEmpty
    }

    /// Was auf dem Etikett steht und nicht in der geprüften Liste.
    var unknownOnLabel: [String] { isPackage ? KnownFoods.unknownOnLabel(labelText) : [] }

    /// Ein Foto vom Gericht zeigt nie alles (Garstufe, Rohmilch): höchstens "mittel".
    var shownConfidence: String {
        let known = ["high", "medium", "low"].contains(confidence) ? confidence : "low"
        return photoKind != "label" && photoKind != "packaged" && known == "high" ? "medium" : known
    }
}

struct FoodItem: Codable, Equatable, Hashable, Identifiable {
    var id: String { name }
    var name: String
    var status: String
    var risk: String
    var reason: String
    var saferOption: String
    /// Bei Gelb: die eine Ja/Nein-Frage, die entscheidet, und die Stufe je Antwort.
    var question: String
    var ifYes: String
    var ifNo: String

    enum CodingKeys: String, CodingKey {
        case name, status, risk, reason, saferOption = "safer_option", question, ifYes = "if_yes", ifNo = "if_no"
    }
}

struct NutrientNote: Codable, Equatable, Hashable, Identifiable {
    var id: String { nutrient }
    var nutrient: String
    var note: String
}

// MARK: - Ampel

/// Ampel-Stufe. Reihenfolge = Strenge; `unclear` gilt wie Rot ("lieber nicht, bis geklärt").
enum Verdict: String, CaseIterable, Codable, Comparable {
    case ok, caution, avoid, unclear

    var rank: Int {
        switch self {
        case .ok: return 0
        case .caution: return 1
        case .avoid: return 2
        case .unclear: return 3
        }
    }

    static func < (lhs: Verdict, rhs: Verdict) -> Bool { lhs.rank < rhs.rank }

    /// Unbekannte Werte gelten vorsichtshalber als "Vorsicht".
    init(raw: String) { self = Verdict(rawValue: raw) ?? .caution }

    var symbol: String {
        switch self {
        case .ok: return "checkmark.circle.fill"
        case .caution: return "exclamationmark.triangle.fill"
        case .avoid: return "xmark.octagon.fill"
        case .unclear: return "questionmark.circle.fill"
        }
    }
}

// MARK: - Gespeichert auf dem iPhone

/// Eine Prüfung im Verlauf.
@Model
final class FoodCheck {
    var id: UUID = UUID()
    var date: Date = Date.now
    var dishName: String = ""
    var verdictRaw: String = Verdict.caution.rawValue
    var week: Int = 0
    var caffeineMg: Int = 0
    var analysisData: Data?
    /// Antworten auf die Entscheidungsfragen (Zutat → ja/nein).
    var answersData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(date: Date = .now, analysis: FoodCheckAnalysis, verdict: Verdict, week: Int, photo: Data?) {
        self.id = UUID()
        self.date = date
        self.dishName = analysis.dishName
        self.verdictRaw = verdict.rawValue
        self.week = week
        self.caffeineMg = analysis.caffeineMg
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var verdict: Verdict { Verdict(raw: verdictRaw) }

    var answers: [String: Bool] {
        get { answersData.flatMap { try? JSONDecoder().decode([String: Bool].self, from: $0) } ?? [:] }
        set { answersData = try? JSONEncoder().encode(newValue) }
    }

    var analysis: FoodCheckAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(FoodCheckAnalysis.self, from: $0) }
    }
}

/// Ein Getränk oder Essen mit Koffein (für den Tageszähler).
@Model
final class CaffeineEntry {
    var id: UUID = UUID()
    var date: Date = Date.now
    var mg: Int = 0
    var kindRaw: String = "coffee"

    init(date: Date = .now, mg: Int, kind: String) {
        self.id = UUID()
        self.date = date
        self.mg = mg
        self.kindRaw = kind
    }
}
