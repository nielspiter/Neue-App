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
    /// Steht in der freien Notiz ein Notfall ("yes", "no", "unclear", "none")? Fehlt bei älteren Checks und heißt dann „unklar“.
    var noteEmergency: String?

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
        case confidence, confidenceReason = "confidence_reason", noteEmergency = "note_emergency"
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
    /// Neutral, nie grün. `noted`: Die Notiz hat die App nicht verstanden. `unsure`: ein Gefahrenwort darin, das auf Nachfrage nicht zutraf.
    case watch, noted, unsure, soon, today, emergency

    var rank: Int {
        switch self {
        case .watch: return 0
        case .noted: return 1
        case .unsure: return 2
        case .soon: return 3
        case .today: return 4
        case .emergency: return 5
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
    /// Verstorben am; `nil` = lebt. Akte und Fotos bleiben, Erinnerungen und Vorschläge hören auf.
    var passedAt: Date?
    /// Impfungen, Wurmkuren und Termine (`CareDate`).
    var careData: Data?

    init(name: String, species: Species, ageGroup: AgeGroup, lastCheckup: Date? = nil) {
        self.name = name
        self.speciesRaw = species.rawValue
        self.ageGroupRaw = ageGroup.rawValue
        self.lastCheckup = lastCheckup
    }

    var species: Species { Species(raw: speciesRaw) }
    var ageGroup: AgeGroup { AgeGroup(raw: ageGroupRaw) }
    var hasPassed: Bool { passedAt != nil }

    /// Auffälliges im Monatsblick, passend zu Tierart und Alter. Hamster und Vögel sind lange vor dem ersten Geburtstag ausgewachsen,
    /// deshalb wird ausbleibende Zunahme nur bei Hund, Katze und Kaninchen gemeldet.
    func findings(_ entries: [CheckIn]) -> [String] {
        let isYoung = ageGroup == .young
        return MonthlyCheck.findings(entries, fragile: species.isFragile, isYoung: isYoung, expectsGain: isYoung && [.dog, .cat, .rabbit].contains(species))
    }

    var careDates: [CareDate] {
        get { careData.flatMap { try? JSONDecoder().decode([CareDate].self, from: $0) } ?? [] }
        set { careData = try? JSONEncoder().encode(newValue.sorted { $0.sortDate > $1.sortDate }) }
    }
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

    /// Wer jede Woche wiegt, behält damit über zehn Jahre. Früher waren es 36 Einträge, danach fielen alte Gewichte still weg.
    static let checkInLimit = 600

    var checkIns: [CheckIn] {
        get { checkInsData.flatMap { try? JSONDecoder().decode([CheckIn].self, from: $0) } ?? [] }
        set { checkInsData = try? JSONEncoder().encode(Array(newValue.suffix(Self.checkInLimit))) }
    }
}

/// Gewicht aus dem Textfeld. Der Text wird erst beim Sichern gelesen; so geht nichts verloren, wenn die Tastatur noch offen ist.
enum Weight {
    /// Für Anzeige und Textfeld: Ein Hamster mit 40 Gramm steht als „0,04“ da, nie als „0“.
    static func text(_ kilos: Double) -> String {
        kilos.formatted(.number.precision(.fractionLength(0...decimals(kilos))).grouping(.never).locale(AppLang.locale))
    }

    /// Nur ein geändertes Feld ändert den Wert.
    static func edited(_ text: String, loaded: String, stored: Double) -> Double { text == loaded ? stored : parse(text) ?? 0 }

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
    /// Ab diesem Abstand gelten zwei Antworten als zwei Monate.
    private static let month: TimeInterval = 21 * 24 * 3600

    /// Fällig, wenn es noch keinen Monatsblick gab (Tier seit mindestens einer Woche angelegt) oder der letzte 30 Tage her ist.
    static func isDue(_ checkIns: [CheckIn], petCreated: Date, now: Date = .now) -> Bool {
        if let last = checkIns.last { return now.timeIntervalSince(last.date) >= interval }
        return now.timeIntervalSince(petCreated) >= 7 * 24 * 3600
    }

    /// Einmalige Abweichungen: Sie werden benannt, aber erst ein Anhalten ist ein Grund für den Anruf.
    static let mild: Set<String> = ["checkin.find.less", "checkin.find.more", "checkin.find.drinkingLess", "checkin.find.calmer", "checkin.find.restless", "checkin.find.weightSlight", "checkin.find.weightTwice",
                                    "checkin.find.youngFlat"]

    /// Jede Abweichung als Text-Schlüssel, die wichtigste zuerst. Leer heißt: Alles war wie sonst.
    /// `fragile`: Kaninchen, Kleintiere und Vögel; weniger Appetit ist bei ihnen sofort ein Grund anzurufen.
    /// `isYoung`: Zunahme gehört zum Wachsen. `expectsGain`: Bleibt sie aus, wird das gemeldet.
    static func findings(_ checkIns: [CheckIn], fragile: Bool = false, isYoung: Bool = false, expectsGain: Bool = false) -> [String] {
        guard let latest = checkIns.last else { return [] }
        // Nachwiegen nach ein bis zwei Wochen ist kein neuer Monat: „zwei Monate in Folge“ zählt ab drei Wochen Abstand.
        let previous = checkIns.dropLast().last { latest.date.timeIntervalSince($0.date) >= Self.month }
        var result: [String] = []
        let weight = weightFindings(checkIns, isYoung: isYoung, expectsGain: expectsGain)
        if fragile, latest.appetite == "less" { return ["checkin.find.fragile"] + weight }
        if latest.appetite == "less", latest.energy == "calmer" { result.append("checkin.find.both") }
        if latest.drinking == "more" { result.append("checkin.find.drinking") }
        if latest.appetite == "less", previous?.appetite == "less" { result.append("checkin.find.appetite") }
        if latest.energy == "calmer", previous?.energy == "calmer" { result.append("checkin.find.energy") }
        if latest.appetite == "less", latest.energy != "calmer", previous?.appetite != "less" { result.append("checkin.find.less") }
        if latest.energy == "calmer", latest.appetite != "less", previous?.energy != "calmer" { result.append("checkin.find.calmer") }
        if latest.drinking == "less" { result.append("checkin.find.drinkingLess") }
        if latest.appetite == "more" { result.append("checkin.find.more") }
        if latest.energy == "restless" { result.append("checkin.find.restless") }
        result += weight
        return result.filter { !mild.contains($0) } + result.filter { mild.contains($0) }
    }

    /// Eine Küchen- oder Personenwaage schwankt um zwei bis drei Prozent, bei einem Hamster um mehr. Deshalb:
    /// ein Sprung um 10 Prozent gegen den Schnitt der letzten beiden Monatswerte, oder zwei Wägungen in Folge 10 Prozent unter dem früheren Gewicht
    /// führen zum Anruf (10 Prozent ungewollten Verlust nennt die Leitlinie der AAHA als Warnzeichen). Ab 7 Prozent bittet die App ums Nachwiegen.
    /// Unter 200 g gilt ein einzelner Sprung erst ab 30 Prozent, sonst zählt die Bestätigung durch eine zweite Wägung.
    /// Verglichen wird mit Wägungen, die mindestens drei Wochen alt sind: Nachwiegen verdrängt den alten Wert nicht.
    private static func weightFindings(_ checkIns: [CheckIn], isYoung: Bool, expectsGain: Bool) -> [String] {
        let day: TimeInterval = 24 * 3600
        guard let latest = checkIns.last, latest.weightKg > 0 else { return [] }
        let earlier = checkIns.dropLast().filter { $0.weightKg > 0 }
        guard let first = earlier.first, let before = earlier.last else { return [] }
        func age(_ entry: CheckIn) -> TimeInterval { latest.date.timeIntervalSince(entry.date) }
        func mean(_ values: [Double]) -> Double { values.reduce(0, +) / Double(max(values.count, 1)) }
        // Kleiner Spielraum gegen Rundung: 4,5 statt 5,0 kg sind genau 10 Prozent.
        func isBelow(_ value: Double, _ reference: Double, _ share: Double) -> Bool { value <= reference * (1 - share + 0.0001) }

        let now = latest.weightKg
        var old = earlier.filter { age($0) >= Self.month && age($0) <= 366 * day }
        if old.isEmpty { old = age(before) > 366 * day ? [before] : [first] }
        // Wer beim ersten Wiegen jung war, ist nach einem Jahr ausgewachsen, auch wenn das Alter nicht nachgetragen ist.
        let grows = isYoung && age(first) < 365 * day
        let base = grows ? max(before.weightKg, old.last?.weightKg ?? 0) : mean(old.suffix(2).map(\.weightKg))
        let isTiny = now < 0.2
        let jump = isTiny ? 0.3 : 0.1, steady = isTiny ? 0.15 : 0.1, slight = isTiny ? 0.15 : 0.07, gain = isTiny ? 0.3 : 0.12

        if isBelow(now, base, jump) { return ["checkin.find.weightDown"] }
        let confirmed = max(now, before.weightKg)
        let older = old.filter { $0 != before }.map(\.weightKg)
        if !older.isEmpty {
            // Bei kleinen Tieren der Schnitt: Die höchsten Werte wären dort vor allem Ausreißer der Waage.
            let reference = mean(isTiny ? Array(older.suffix(6)) : Array(older.sorted(by: >).prefix(3)))
            if isBelow(confirmed, reference, steady) { return ["checkin.find.weightDown"] }
            if isBelow(confirmed, reference, slight) { return ["checkin.find.weightTwice"] }
        }
        if isBelow(now, base, slight) { return ["checkin.find.weightSlight"] }
        if grows {
            // Nur in den ersten fünf Monaten nach dem ersten Wiegen: Danach ist vor allem ein kleines Tier vielleicht schon ausgewachsen.
            let isFlat = age(first) >= Self.month && now <= base * 1.01
            return expectsGain && isFlat && age(first) <= 150 * day ? ["checkin.find.youngFlat"] : []
        }
        return now >= base * (1 + gain - 0.0001) ? ["checkin.find.weightUp"] : []
    }

    /// Neue Antwort anhängen. Nur am selben Tag ersetzt sie die letzte (eine Korrektur); ein dort gewogenes Gewicht bleibt dabei erhalten.
    /// Es zählt der Kalendertag: Abends um elf und am nächsten Morgen sind zwei Antworten.
    static func adding(_ entry: CheckIn, to checkIns: [CheckIn], calendar: Calendar = TextLanguage.calendar) -> [CheckIn] {
        guard let last = checkIns.last, calendar.isDate(entry.date, inSameDayAs: last.date) else { return checkIns + [entry] }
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
    /// Eigene Worte vor dem Foto („Was ist dir aufgefallen?“).
    var ownNote: String = ""
    /// Das Tier ist verstorben: Der Eintrag bleibt lesbar, nichts steht mehr an. Rückgängig setzt es zurück.
    var isResting: Bool = false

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

    /// Ein gelöschter Check kommt mit allen Angaben und derselben Kennung zurück.
    init(_ saved: CheckBackup) {
        id = saved.id
        date = saved.date
        petID = saved.petID
        petName = saved.petName
        areaRaw = saved.areaRaw
        urgencyRaw = saved.urgencyRaw
        headline = saved.headline
        bodyScore = saved.bodyScore
        followUpDate = saved.followUpDate
        followUpDone = saved.followUpDone
        vetVisited = saved.vetVisited
        note = saved.note
        analysisData = saved.analysisData
        photo = saved.photo
        sinceRaw = saved.sinceRaw
        generalRaw = saved.generalRaw
        flagsRaw = saved.flagsRaw
        sideRaw = saved.sideRaw
        spotX = saved.spotX
        spotY = saved.spotY
        photoSpotJSON = saved.photoSpotJSON
        followUpOfID = saved.followUpOfID
        superseded = saved.superseded
        wantsReminder = saved.wantsReminder
        ownNote = saved.ownNote
        isResting = saved.isResting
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
        guard let followUpDate, !followUpDone, !superseded, !isResting else { return false }
        return Dates.days(from: now, to: followUpDate) <= 0
    }

    /// Noch etwas zu tun: Kontrollfoto offen oder Tierarzt empfohlen und noch nicht erledigt.
    var isOpen: Bool {
        if superseded || isResting { return false }
        if urgency >= .soon && !vetVisited { return true }
        return followUpDate != nil && !followUpDone
    }
}

/// Alles, was einen Check ausmacht, für „Rückgängig machen“. Ein neues Feld in `HealthCheck` gehört auch hierher.
struct CheckBackup: Equatable {
    let id: UUID
    let date: Date
    let petID: UUID?
    let petName: String
    let areaRaw: String
    let urgencyRaw: String
    let headline: String
    let bodyScore: Int
    let followUpDate: Date?
    let followUpDone: Bool
    let vetVisited: Bool
    let note: String
    let analysisData: Data?
    let photo: Data?
    let sinceRaw: String
    let generalRaw: String
    let flagsRaw: String
    let sideRaw: String
    let spotX: Double
    let spotY: Double
    let photoSpotJSON: String
    let followUpOfID: UUID?
    let superseded: Bool
    let wantsReminder: Bool
    let ownNote: String
    let isResting: Bool

    init(_ check: HealthCheck) {
        id = check.id
        date = check.date
        petID = check.petID
        petName = check.petName
        areaRaw = check.areaRaw
        urgencyRaw = check.urgencyRaw
        headline = check.headline
        bodyScore = check.bodyScore
        followUpDate = check.followUpDate
        followUpDone = check.followUpDone
        vetVisited = check.vetVisited
        note = check.note
        analysisData = check.analysisData
        photo = check.photo
        sinceRaw = check.sinceRaw
        generalRaw = check.generalRaw
        flagsRaw = check.flagsRaw
        sideRaw = check.sideRaw
        spotX = check.spotX
        spotY = check.spotY
        photoSpotJSON = check.photoSpotJSON
        followUpOfID = check.followUpOfID
        superseded = check.superseded
        wantsReminder = check.wantsReminder
        ownNote = check.ownNote
        isResting = check.isResting
    }
}

/// Impfung, Wurmkur oder Termin: was war, und wann laut Praxis das Nächste ansteht. Die App schlägt selbst keine Abstände vor.
struct CareDate: Codable, Equatable, Identifiable {
    enum Kind: String, Codable, CaseIterable { case vaccination, worming, visit }

    var id = UUID()
    var kind: Kind
    /// Eigener Zusatz, z. B. „Tollwut“.
    var name: String = ""
    /// Zuletzt gegeben; `nil` = nicht eingetragen.
    var last: Date?
    /// Nächste Fälligkeit laut Praxis oder Termin.
    var next: Date?
    var reminds: Bool = false

    var sortDate: Date { next ?? last ?? .distantPast }
    var title: String { name.isEmpty ? T("care.kind.\(kind.rawValue)") : T("care.kind.\(kind.rawValue)") + ": " + name }
    /// Brauchbar nur mit mindestens einem Datum.
    var isUsable: Bool { last != nil || next != nil }

    var detail: String {
        var parts: [String] = []
        if let last { parts.append(T("care.last", Dates.medium(last))) }
        if let next { parts.append(T(kind == .visit ? "care.on" : "care.next", Dates.medium(next))) }
        return parts.joined(separator: ", ")
    }

    /// Eine Zeile für den Bericht an die Praxis.
    var line: String { title + ", " + detail }
}

/// Löschen und Verstorben: reine Regeln ohne Datenbank, damit sie prüfbar sind.
enum RecordRules {
    /// Ein Kontrollfoto wird gelöscht: Der frühere Check ist wieder offen, wenn ihn kein anderes Kontrollfoto abgelöst hat.
    static func reopen(afterDeleting check: HealthCheck, in checks: [HealthCheck]) {
        guard let original = check.followUpOfID, let earlier = checks.first(where: { $0.id == original }),
              !checks.contains(where: { $0.id != check.id && $0.followUpOfID == original }) else { return }
        earlier.followUpDone = false
        earlier.superseded = false
    }

    /// „Ist gestorben“ und zurück. Es wird nichts gelöscht und nichts als erledigt markiert.
    static func setPassed(_ date: Date?, pet: Pet, checks: [HealthCheck]) {
        pet.passedAt = date
        for check in checks where check.petID == pet.id { check.isResting = date != nil }
    }

    /// Ausgewählt ist das gewählte Tier, wenn es noch lebt, sonst das erste lebende.
    static func selected(_ raw: String, of pets: [Pet]) -> Pet? {
        let living = pets.filter { !$0.hasPassed }
        return living.first { $0.id.uuidString == raw } ?? living.first
    }
}
