import Foundation
import PhotoCore

/// Absicht im Steckbrief (SOLL.md P5).
enum Intent: String, Codable, CaseIterable, Identifiable, Hashable {
    case serious, open
    var id: String { rawValue }
    var titleKey: String { "intent.\(rawValue)" }
}

/// Eine andere Person, wie andere sie sehen: Vorname, Alter, Stadt, Beruf, Absicht, drei Sätze, Echtheits-Zeichen.
/// Nie ein genauer Ort, nie ein Nachname.
struct Person: Codable, Identifiable, Hashable {
    var id: UUID
    var firstName: String
    var age: Int
    var cityID: String
    var job: String
    var intent: Intent
    var sentences: [String]
    var verifiedAt: Date?
}

enum PlanStatus: String, Codable, Hashable {
    /// Ausgehängt, Bewerbungen möglich.
    case open
    /// Eine Bewerbung ist angenommen: Treffen steht.
    case agreed
    /// Vom Ersteller zurückgezogen.
    case withdrawn
}

/// Ein Treffen-Vorschlag: Hauptobjekt der App (erst der Plan, dann die Person).
struct DatePlan: Codable, Identifiable, Hashable {
    var id: UUID
    var ownerID: UUID
    var what: String
    var start: Date
    var cityID: String
    var district: String
    var durationMinutes: Int
    var createdAt: Date
    var status: PlanStatus
}

enum ApplicationStatus: String, Codable, Hashable {
    case pending, accepted, declined
}

/// Bewerbung auf einen Plan: genau ein Satz (höchstens 200 Zeichen, `ApplicationText`).
struct PlanApplication: Codable, Identifiable, Hashable {
    var id: UUID
    var planID: UUID
    var applicantID: UUID
    var sentence: String
    var sentAt: Date
    var status: ApplicationStatus
}

enum MeetingStatus: String, Codable, Hashable {
    case agreed, cancelled
}

struct ChatMessage: Codable, Identifiable, Hashable {
    var id: UUID
    var fromMe: Bool
    var text: String
    var sentAt: Date
}

/// Zugesagtes Treffen. Nur hier gibt es ein Gespräch (`ChatRule`).
struct Meeting: Codable, Identifiable, Hashable {
    var id: UUID
    var planID: UUID
    var partnerID: UUID
    var start: Date
    var status: MeetingStatus
    var cancelledAt: Date?
    /// Verlängern geht nur, wenn beide wollen.
    var extensionByMe: Bool
    var extensionByPartner: Bool
    var messages: [ChatMessage]
}

enum ReportReason: String, Codable, CaseIterable, Identifiable, Hashable {
    case fakeProfile, harassment, minor, noShow, other
    var id: String { rawValue }
    var titleKey: String { "report.\(rawValue)" }
}

struct SafetyReport: Codable, Hashable {
    var personID: UUID
    var reason: ReportReason
    var at: Date
}

/// Ergebnis der Echtheits-Prüfung (gilt 6 Monate). Das Selfie selbst wird nie gespeichert.
struct Verification: Codable, Equatable {
    var checkedAt: Date
    var validUntil: Date
    var confirmed: Bool
    /// Beispiel-Ergebnis (Vermittlungs-Dienst noch nicht eingerichtet): wird als „Beispiel“ gekennzeichnet.
    var isDemo: Bool

    func isValid(at now: Date) -> Bool { confirmed && now < validUntil }

    static func make(confirmed: Bool, isDemo: Bool, now: Date, calendar: Calendar = .current) -> Verification {
        let until = calendar.date(byAdding: .month, value: 6, to: now) ?? now.addingTimeInterval(182 * 86_400)
        return Verification(checkedAt: now, validUntil: until, confirmed: confirmed, isDemo: isDemo)
    }
}

/// Ein Rat des Foto-Rats zu einem eigenen Profilfoto.
struct StoredAdvice: Codable, Equatable, Identifiable {
    var id: String { photoFile + kind }
    var photoFile: String
    var kind: String
    var advice: String
    var because: String
}

/// Eigener Steckbrief (SOLL.md P5). Liegt bis zum Server nur auf dem iPhone.
struct MyProfile: Codable, Equatable {
    var firstName: String = ""
    var birthDate: Date?
    var cityID: String = Cities.vienna.id
    var job: String = ""
    var sentences: [String] = ["", "", ""]
    var intent: Intent = .serious
    var photoFiles: [String] = []
    var verification: Verification?
    var advice: [StoredAdvice] = []

    static let minPhotos = 2
    static let maxPhotos = 6

    /// Was noch fehlt, damit der Steckbrief vollständig ist (Schlüssel der Hinweise).
    func missing(now: Date = .now, calendar: Calendar = .current) -> [String] {
        var out: [String] = []
        if photoFiles.count < Self.minPhotos { out.append("profile.missing.photos") }
        if firstName.trimmingCharacters(in: .whitespaces).isEmpty { out.append("profile.missing.name") }
        if let birthDate {
            if !AgeRule.isAdult(birthDate: birthDate, now: now, calendar: calendar) { out.append("profile.missing.adult") }
        } else {
            out.append("profile.missing.birth")
        }
        if sentences.filter({ !$0.trimmingCharacters(in: .whitespaces).isEmpty }).count < 3 { out.append("profile.missing.sentences") }
        return out
    }

    func age(now: Date = .now, calendar: Calendar = .current) -> Int? {
        birthDate.map { AgeRule.age(birthDate: $0, now: now, calendar: calendar) }
    }
}

/// Antwort der Foto-KI (`proxy/src/recipes/verabredet.ts`, Schema `verabredet_check`).
struct CheckOutput: Codable, Equatable {
    struct Compared: Codable, Equatable, Identifiable {
        var id: Int { photo }
        let photo: Int
        let match: String
        let reason: String

        var isSame: Bool { match == "same_person" }
        var isDifferent: Bool { match == "different_person" }
    }

    struct VerificationPart: Codable, Equatable {
        let status: String
        let confidence: Confidence
        let compared: [Compared]
        let strongFilter: Bool
        let lightOk: Bool
        let retakeTip: String

        enum CodingKeys: String, CodingKey {
            case status, confidence, compared
            case strongFilter = "strong_filter"
            case lightOk = "light_ok"
            case retakeTip = "retake_tip"
        }

        var isConfirmed: Bool { status == "confirmed" }
    }

    struct Advice: Codable, Equatable, Identifiable {
        var id: String { "\(photo)-\(kind)" }
        let photo: Int
        let kind: String
        let advice: String
        let because: String

        var isOK: Bool { kind == "ok" }
    }

    let mode: String
    let usable: Bool
    let verification: VerificationPart
    let photoAdvice: [Advice]
    let note: String

    enum CodingKeys: String, CodingKey {
        case mode, usable, verification, note
        case photoAdvice = "photo_advice"
    }
}

