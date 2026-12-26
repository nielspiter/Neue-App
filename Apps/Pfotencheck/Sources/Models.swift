import CoreGraphics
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

    /// Die Skala 1 bis 9 gibt es für Hund und Katze (WSAVA); bei anderen Tieren und bei Werten außerhalb zeigt die App nichts.
    func valid(for species: Species) -> Int {
        (species == .dog || species == .cat) && (1...9).contains(score) ? score : 0
    }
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

    /// Reihenfolge auf der Seite „Wo ist es?“: von Kopf bis Pfote, „Etwas anderes“ zuletzt.
    static let choices: [BodyArea] = [.eye, .ear, .mouth, .coat, .skin, .paw, .figure, .other]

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
    /// Foto des Tiers, daran werden Stellen gezeigt. Bleibt auf dem iPhone und geht nie an den KI-Dienst.
    @Attribute(.externalStorage) var portrait: Data?
    /// Dasselbe Foto freigestellt; `nil` = das ganze Foto zeigen.
    @Attribute(.externalStorage) var cutout: Data?
    /// Erkannte Punkte im Foto (`PetAnchors`).
    var anchorsJSON: String?
    /// Kennung des Fotos: Angetippte Stellen gelten nur für das Foto, auf dem getippt wurde.
    var portraitID: String = ""

    init(name: String, species: Species, ageGroup: AgeGroup, lastCheckup: Date? = nil) {
        self.name = name
        self.speciesRaw = species.rawValue
        self.ageGroupRaw = ageGroup.rawValue
        self.lastCheckup = lastCheckup
    }

    var species: Species { Species(raw: speciesRaw) }
    var ageGroup: AgeGroup { AgeGroup(raw: ageGroupRaw) }
    var anchors: PetAnchors? {
        guard portrait != nil else { return nil }
        return anchorsJSON.flatMap { try? JSONDecoder().decode(PetAnchors.self, from: Data($0.utf8)) }
    }

    /// Neues Foto: Punkte auf dem alten Foto gelten nicht mehr (siehe `photoPoint`), verschoben wird nichts.
    func apply(_ new: Portrait) {
        portrait = new.photo
        cutout = new.cutout
        anchorsJSON = (try? JSONEncoder().encode(new.anchors)).flatMap { String(data: $0, encoding: .utf8) }
        portraitID = UUID().uuidString
    }

    /// Wo ein Check auf dem heutigen Foto sitzt: der angetippte Punkt, wenn es noch dasselbe Foto ist, sonst der erkannte Punkt
    /// des Bereichs. `nil` = nicht sicher, dann gibt es keinen Ring.
    func photoPoint(area: BodyArea, side: BodySide?, spot: PhotoSpot?) -> PhotoPoint? {
        guard let anchors else { return nil }
        if let spot, spot.portrait == portraitID { return spot.point }
        return anchors.point(area, side: side)
    }

    func photoPoint(_ check: HealthCheck) -> PhotoPoint? { photoPoint(area: check.area, side: check.side, spot: check.photoSpot) }

    var checkIns: [CheckIn] {
        get { checkInsData.flatMap { try? JSONDecoder().decode([CheckIn].self, from: $0) } ?? [] }
        set { checkInsData = try? JSONEncoder().encode(Array(newValue.suffix(36))) }
    }
}

/// Gewicht aus dem Textfeld. Der Text wird erst beim Sichern gelesen; so geht nichts verloren, wenn die Tastatur noch offen ist.
enum Weight {
    /// Für Anzeige und Textfeld: Ein Hamster mit 40 Gramm steht als „0,04“ da, nie als „0“.
    static func text(_ kilos: Double) -> String {
        kilos.formatted(.number.precision(.fractionLength(0...decimals(kilos))).grouping(.never).locale(AppLang.locale))
    }

    /// Für die Auswertung, immer mit Punkt.
    static func plain(_ kilos: Double) -> String {
        String(format: "%.\(decimals(kilos))f", locale: Locale(identifier: "en_US_POSIX"), kilos)
    }

    private static func decimals(_ kilos: Double) -> Int { kilos < 1 ? 3 : (kilos < 10 ? 2 : 1) }

    /// „12,5“ und „12.5“, auch mit „kg“ dahinter. Unmögliche Werte (unter 5 Gramm, über 200 kg, Text) sind `nil`.
    static func parse(_ text: String) -> Double? {
        let plain = text.lowercased().replacingOccurrences(of: "kg", with: "").replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Double(plain), value.isFinite, value >= 0.005, value <= 200 else { return nil }
        return value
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
    /// `fragile`: Kaninchen, Kleintiere und Vögel; weniger Appetit ist bei ihnen sofort ein Grund anzurufen.
    static func findings(_ checkIns: [CheckIn], fragile: Bool = false) -> [String] {
        guard let latest = checkIns.last else { return [] }
        let previous = checkIns.dropLast().last
        var result: [String] = []
        if fragile, latest.appetite == "less" { return ["checkin.find.fragile"] + weightFindings(checkIns) }
        if latest.appetite == "less", latest.energy == "calmer" { result.append("checkin.find.both") }
        if latest.drinking == "more" { result.append("checkin.find.drinking") }
        if latest.appetite == "less", previous?.appetite == "less" { result.append("checkin.find.appetite") }
        if latest.energy == "calmer", previous?.energy == "calmer" { result.append("checkin.find.energy") }
        return result + weightFindings(checkIns)
    }

    private static func weightFindings(_ checkIns: [CheckIn]) -> [String] {
        guard let latest = checkIns.last else { return [] }
        if latest.weightKg > 0,
           let before = checkIns.dropLast().last(where: { $0.weightKg > 0 })?.weightKg,
           abs(latest.weightKg - before) / before >= 0.1 {
            return [latest.weightKg < before ? "checkin.find.weightDown" : "checkin.find.weightUp"]
        }
        return []
    }

    /// Neue Antwort anhängen. Ist die letzte keine drei Wochen her, ersetzt sie diese: Zweimal am selben Tag geantwortet
    /// ist kein „zwei Monate in Folge“. Ein früher gewogenes Gewicht bleibt dabei erhalten.
    static func adding(_ entry: CheckIn, to checkIns: [CheckIn]) -> [CheckIn] {
        guard let last = checkIns.last, entry.date.timeIntervalSince(last.date) < 21 * 24 * 3600 else { return checkIns + [entry] }
        var new = entry
        if new.weightKg == 0 { new.weightKg = last.weightKg }
        return Array(checkIns.dropLast()) + [new]
    }

    /// Nächster Monatsblick: 30 Tage nach dem letzten, beim neuen Tier nach einer Woche.
    static func nextDue(_ checkIns: [CheckIn], petCreated: Date) -> Date {
        checkIns.last?.date.addingTimeInterval(interval) ?? petCreated.addingTimeInterval(7 * 24 * 3600)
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
    /// Stelle am Tier: Seite ("left", "right", leer) und Punkt auf der früheren Körperlinie (-1 = keiner), aus dem die Gegend folgt.
    var sideRaw: String = ""
    var spotX: Double = -1
    var spotY: Double = -1
    /// Angetippter Punkt auf dem Foto des Tiers (`PhotoSpot`), leer = keiner.
    var photoSpotJSON: String = ""
    /// Dies ist das Kontrollfoto zu einem früheren Check.
    var followUpOfID: UUID?
    /// Ein neueres Kontrollfoto hat diesen Check abgelöst.
    var superseded: Bool = false
    /// Der Nutzer möchte an das Kontrollfoto erinnert werden.
    var wantsReminder: Bool = false

    init(date: Date = .now, pet: Pet?, area: BodyArea, urgency: Urgency, analysis: PetCheckAnalysis, photo: Data?) {
        self.date = date
        self.petID = pet?.id
        self.petName = pet?.name ?? ""
        self.areaRaw = area.rawValue
        self.urgencyRaw = urgency.rawValue
        self.headline = analysis.headline
        self.bodyScore = analysis.bodyCondition.valid(for: pet?.species ?? .other)
        self.followUpDate = Triage.followUpDate(from: date, days: analysis.followUpDays, urgency: urgency)
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var area: BodyArea { BodyArea(raw: areaRaw) }
    var urgency: Urgency { Urgency(raw: urgencyRaw) }
    var analysis: PetCheckAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(PetCheckAnalysis.self, from: $0) }
    }

    var side: BodySide? { BodySide(rawValue: sideRaw) }
    var spot: CGPoint? { spotX >= 0 && spotY >= 0 ? CGPoint(x: spotX, y: spotY) : nil }
    var photoSpot: PhotoSpot? {
        get { photoSpotJSON.isEmpty ? nil : try? JSONDecoder().decode(PhotoSpot.self, from: Data(photoSpotJSON.utf8)) }
        set { photoSpotJSON = newValue.flatMap { try? JSONEncoder().encode($0) }.flatMap { String(data: $0, encoding: .utf8) } ?? "" }
    }
    /// Das Kontrollfoto kann besser aussehen und der Rat trotzdem gelten: Dann sagt ein Satz, dass der Besuch empfohlen bleibt.
    var visitStaysAdvised: Bool { isOpen && followUpOfID != nil && urgency == .soon && !vetVisited }
    var spotKey: SpotKey { SpotKey(id: id, followUpOf: followUpOfID, area: area, side: side, point: spot, photo: photoSpot) }

    func place(_ session: CheckSession) {
        sideRaw = session.side?.rawValue ?? ""
        spotX = session.spot.map { Double($0.x) } ?? -1
        spotY = session.spot.map { Double($0.y) } ?? -1
        photoSpot = session.photoSpot
        followUpOfID = session.followUpOf
    }

    /// Kontrollfoto heute oder früher fällig (ganzer Kalendertag).
    func isFollowUpDue(now: Date = .now) -> Bool {
        guard let followUpDate, !followUpDone, !superseded else { return false }
        return Dates.days(from: now, to: followUpDate) <= 0
    }

    /// Noch etwas zu tun: Kontrollfoto offen oder Tierarzt empfohlen und noch nicht erledigt.
    var isOpen: Bool {
        if superseded { return false }
        if urgency >= .soon && !vetVisited { return true }
        return followUpDate != nil && !followUpDone
    }
}
