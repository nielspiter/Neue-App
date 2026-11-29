import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/pethealth.ts)

struct PetCheckAnalysis: Codable, Equatable {
    var isAnimal: Bool
    var speciesSeen: String
    var areaSeen: String
    var photoQuality: String
    var urgency: String
    var urgencyReason: String
    var headline: String
    var observations: [String]
    var possibleCauses: [PossibleCause]
    var warningSigns: [String]
    var untilVet: [String]
    var vetQuestions: [String]
    var followUpDays: Int
    var bodyCondition: BodyCondition
    var note: String
    /// Wie sicher die Einschätzung ist ("high", "medium", "low") und warum. Fehlt bei älteren Checks.
    var confidence: String?
    var confidenceReason: String?

    /// Sicherheitsstufe für die Anzeige: nie sicherer, als das Foto hergibt.
    var confidenceLevel: Confidence {
        let fromPhoto: Confidence = photoQuality == "good" ? .medium : .low
        guard let confidence else { return fromPhoto }
        let level = Confidence(confidence)
        if photoQuality == "poor" { return .low }
        if photoQuality == "limited" && level == .high { return .medium }
        return level
    }

    enum CodingKeys: String, CodingKey {
        case isAnimal = "is_animal", speciesSeen = "species_seen", areaSeen = "area_seen"
        case photoQuality = "photo_quality", urgency, urgencyReason = "urgency_reason", headline, observations
        case possibleCauses = "possible_causes", warningSigns = "warning_signs", untilVet = "until_vet"
        case vetQuestions = "vet_questions", followUpDays = "follow_up_days", bodyCondition = "body_condition", note
        case confidence, confidenceReason = "confidence_reason"
    }

    /// Unbrauchbare Fotos (kein Tier) kosten keine Gratis-Analyse.
    var isUsable: Bool { isAnimal && !headline.isEmpty }
}

struct PossibleCause: Codable, Equatable, Hashable, Identifiable {
    var id: String { name }
    var name: String
    var likelihood: String
    var explanation: String
}

struct BodyCondition: Codable, Equatable {
    /// 1 bis 9 (4 bis 5 ideal), 0 = nicht beurteilt.
    var score: Int
    var summary: String
}

// MARK: - Feste Auswahl

enum Urgency: String, CaseIterable, Comparable, Codable {
    case watch, soon, today, emergency

    var rank: Int {
        switch self {
        case .watch: return 0
        case .soon: return 1
        case .today: return 2
        case .emergency: return 3
        }
    }

    static func < (lhs: Urgency, rhs: Urgency) -> Bool { lhs.rank < rhs.rank }

    /// Unbekannte Werte gelten vorsichtshalber als "in den nächsten Tagen".
    init(raw: String) { self = Urgency(rawValue: raw) ?? .soon }
}

enum Species: String, CaseIterable, Identifiable {
    case dog, cat, rabbit, small_pet, bird, other
    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .dog: return "dog.fill"
        case .cat: return "cat.fill"
        case .rabbit: return "hare.fill"
        case .small_pet: return "pawprint.circle.fill"
        case .bird: return "bird.fill"
        case .other: return "pawprint.fill"
        }
    }

    /// Kaninchen, Kleintiere und Vögel verbergen Schmerzen und werden schneller ernsthaft krank.
    var isFragile: Bool { self == .rabbit || self == .small_pet || self == .bird }

    init(raw: String?) { self = Species(rawValue: raw ?? "") ?? .other }
}

enum AgeGroup: String, CaseIterable {
    case young, adult, senior
    init(raw: String?) { self = AgeGroup(rawValue: raw ?? "") ?? .adult }
}

enum BodyArea: String, CaseIterable, Identifiable {
    case skin, eye, ear, mouth, coat, figure, paw, other
    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .skin: return "bandage.fill"
        case .eye: return "eye.fill"
        case .ear: return "ear.fill"
        case .mouth: return "mouth.fill"
        case .coat: return "comb.fill"
        case .figure: return "scalemass.fill"
        case .paw: return "pawprint.fill"
        case .other: return "questionmark.circle.fill"
        }
    }

    init(raw: String?) { self = BodyArea(rawValue: raw ?? "") ?? .other }
}

// MARK: - Gespeicherte Daten (nur auf dem iPhone)

@Model
final class Pet {
    var id: UUID = UUID()
    var name: String = ""
    var speciesRaw: String = "dog"
    var ageGroupRaw: String = "adult"
    var createdAt: Date = Date()
    /// Letzte Vorsorge beim Tierarzt (Impfung, Gesundheits-Check); `nil` = unbekannt.
    var lastCheckup: Date?
    /// Gewicht in Kilogramm, 0 = unbekannt.
    var weightKg: Double = 0
    /// Bekannte Vorerkrankungen oder Dauer-Behandlungen in eigenen Worten (z. B. "Allergie, Nierenwerte erhöht").
    var conditions: String = ""
    /// Monatsblick „Wie geht es …?“ (Appetit, Trinken, Energie, Gewicht), neueste zuletzt.
    var checkInsData: Data?

    init(name: String, species: Species, ageGroup: AgeGroup, lastCheckup: Date? = nil) {
        self.name = name
        self.speciesRaw = species.rawValue
        self.ageGroupRaw = ageGroup.rawValue
        self.lastCheckup = lastCheckup
    }

    var species: Species { Species(raw: speciesRaw) }
    var ageGroup: AgeGroup { AgeGroup(raw: ageGroupRaw) }

    var checkIns: [CheckIn] {
        get { checkInsData.flatMap { try? JSONDecoder().decode([CheckIn].self, from: $0) } ?? [] }
        set { checkInsData = try? JSONEncoder().encode(Array(newValue.suffix(36))) }
    }
}

/// Eine Antwort auf den Monatsblick. Werte: Appetit/Trinken "less" | "normal" | "more", Energie "calmer" | "normal" | "restless".
struct CheckIn: Codable, Equatable {
    var date: Date
    var appetite: String
    var drinking: String
    var energy: String
    /// 0 = nicht gewogen.
    var weightKg: Double
}

/// Monatsblick: drei Fragen im Monat, verglichen mit den eigenen früheren Antworten des Tiers (wie eine Akte, nur kürzer).
enum MonthlyCheck {
    static let interval: TimeInterval = 30 * 24 * 3600

    /// Fällig, wenn es noch keinen Monatsblick gab (Tier seit mindestens einer Woche angelegt) oder der letzte 30 Tage her ist.
    static func isDue(_ checkIns: [CheckIn], petCreated: Date, now: Date = .now) -> Bool {
        if let last = checkIns.last { return now.timeIntervalSince(last.date) >= interval }
        return now.timeIntervalSince(petCreated) >= 7 * 24 * 3600
    }

    /// Auffälligkeiten als Text-Schlüssel, die wichtigste zuerst. Leer = nichts Auffälliges.
    static func findings(_ checkIns: [CheckIn]) -> [String] {
        guard let latest = checkIns.last else { return [] }
        let previous = checkIns.dropLast().last
        var result: [String] = []
        if latest.drinking == "more" { result.append("checkin.find.drinking") }
        if latest.appetite == "less", previous?.appetite == "less" { result.append("checkin.find.appetite") }
        if latest.energy == "calmer", previous?.energy == "calmer" { result.append("checkin.find.energy") }
        if latest.weightKg > 0,
           let before = checkIns.dropLast().last(where: { $0.weightKg > 0 })?.weightKg,
           abs(latest.weightKg - before) / before >= 0.1 {
            result.append(latest.weightKg < before ? "checkin.find.weightDown" : "checkin.find.weightUp")
        }
        return result
    }
}

@Model
final class HealthCheck {
    var id: UUID = UUID()
    var date: Date = Date()
    var petID: UUID?
    var petName: String = ""
    var areaRaw: String = "other"
    var urgencyRaw: String = "soon"
    var headline: String = ""
    var bodyScore: Int = 0
    var followUpDate: Date?
    var followUpDone: Bool = false
    var vetVisited: Bool = false
    var note: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    /// Antworten der Kurz-Abfrage, für den Praxis-Bericht ("today", "days", "week" / "normal", "quiet", "ill").
    var sinceRaw: String = ""
    var generalRaw: String = ""
    /// Angekreuzte Warnzeichen, kommagetrennt.
    var flagsRaw: String = ""

    init(date: Date = .now, pet: Pet?, area: BodyArea, urgency: Urgency, analysis: PetCheckAnalysis, photo: Data?) {
        self.date = date
        self.petID = pet?.id
        self.petName = pet?.name ?? ""
        self.areaRaw = area.rawValue
        self.urgencyRaw = urgency.rawValue
        self.headline = analysis.headline
        self.bodyScore = analysis.bodyCondition.score
        self.followUpDate = Triage.followUpDate(from: date, days: analysis.followUpDays, urgency: urgency)
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var area: BodyArea { BodyArea(raw: areaRaw) }
    var urgency: Urgency { Urgency(raw: urgencyRaw) }
    var analysis: PetCheckAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(PetCheckAnalysis.self, from: $0) }
    }

    /// Messlatte Nr. 37: dieselbe Sicherheitsstufe wie im Ergebnis, auch in Akte, Liste und Praxis-Bericht.
    /// Ältere Checks ohne gespeicherte Auswertung gelten als unsicher (nie sicherer als belegt).
    var confidence: Confidence { analysis?.confidenceLevel ?? .low }

    /// Kopfzeile im Praxis-Bericht: Datum, Bereich, Dringlichkeit und Sicherheitsstufe.
    var reportHeader: String {
        "\(date.formatted(date: .abbreviated, time: .omitted)) · \(T("area.\(areaRaw)")) · \(T("urgency.\(urgencyRaw).short")) · \(confidence.title)"
    }

    /// Noch etwas zu tun: Kontrollfoto offen oder Tierarzt empfohlen und noch nicht erledigt.
    var isOpen: Bool {
        if urgency >= .soon && !vetVisited { return true }
        return followUpDate != nil && !followUpDone
    }
}
