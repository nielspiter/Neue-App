import Foundation
import PhotoCore

/// Absicht im Steckbrief (SOLL.md P5).
enum Intent: String, Codable, CaseIterable, Identifiable, Hashable {
    case serious, open
    var id: String { rawValue }
    var titleKey: String { "intent.\(rawValue)" }
    /// Erklärt die Wahl: „Ich suche eine Beziehung.“
    var subKey: String { "intent.\(rawValue).sub" }
    /// Hinter dem Beruf: „sucht etwas Ernstes“, „ist offen“.
    var lineKey: String { "intent.line.\(rawValue)" }
}

/// Für den Filter „Wen möchten Sie treffen?“.
enum Gender: String, Codable, Hashable {
    case woman, man
}

/// Eine andere Person, wie andere sie sehen: Vorname, Alter, Stadt, Beruf, Absicht, drei Sätze, Echtheits-Zeichen.
/// Nie ein Nachname.
struct Person: Codable, Identifiable, Hashable {
    var id: UUID
    var firstName: String
    var age: Int
    var cityID: String
    var job: String
    var intent: Intent
    var sentences: [String]
    /// Datum einer bestandenen Echtheits-Prüfung. Beispielpersonen haben nie eine (sie sind erfunden).
    var verifiedAt: Date?
    var gender: Gender
    /// Erfundene Person des Beispiel-Dienstes: trägt überall die Marke „Beispiel“.
    var isSample: Bool

    /// „Sophie, 29“ mit geschütztem Leerzeichen, damit das Alter nie allein in die nächste Zeile rutscht.
    var nameAge: String { "\(firstName),\u{00A0}\(age)" }

    /// Gezeichnetes Porträt in `Assets.xcassets/Menschen`. Nur erfundene Personen haben eins; echte bringen später Fotos mit.
    var portrait: String? { isSample ? "mensch-" + firstName.lowercased() : nil }

    /// „Tischler, sucht etwas Ernstes“
    var about: String { [job, T(intent.lineKey)].filter { !$0.isEmpty }.joined(separator: ", ") }
}

/// Wen man treffen möchte.
enum Seeking: String, Codable, CaseIterable, Identifiable, Hashable {
    case everyone, women, men
    var id: String { rawValue }
    var titleKey: String { "seeking.\(rawValue)" }

    func matches(_ gender: Gender) -> Bool {
        switch self {
        case .everyone: return true
        case .women: return gender == .woman
        case .men: return gender == .man
        }
    }
}

/// Filter des Wochenblatts. Alle Bedingungen gelten zusammen.
struct PlanFilter: Codable, Equatable {
    static let ages = 18...80

    var seeking: Seeking = .everyone
    var minAge = PlanFilter.ages.lowerBound
    /// `ages.upperBound` heißt „80 und älter“.
    var maxAge = PlanFilter.ages.upperBound
    /// Leer = alle Stadtteile. Stadtteile einer anderen Stadt zählen nicht.
    var districts: [String] = []
    var intent: Intent?

    func matches(_ plan: DatePlan, owner: Person) -> Bool {
        guard seeking.matches(owner.gender), owner.age >= minAge else { return false }
        if maxAge < Self.ages.upperBound, owner.age > maxAge { return false }
        if let intent, owner.intent != intent { return false }
        let here = districts(in: plan.cityID)
        return here.isEmpty || here.contains(plan.district)
    }

    func districts(in cityID: String) -> [String] {
        let known = Cities.city(cityID).districts
        return districts.filter(known.contains)
    }

    /// Zahl der gesetzten Bedingungen (steht am Filter-Knopf).
    func activeCount(cityID: String) -> Int {
        var n = 0
        if seeking != .everyone { n += 1 }
        if minAge > Self.ages.lowerBound || maxAge < Self.ages.upperBound { n += 1 }
        if !districts(in: cityID).isEmpty { n += 1 }
        if intent != nil { n += 1 }
        return n
    }

    /// Eine gesetzte Bedingung. Auf der leeren Seite steht jede als Kapsel und lässt sich einzeln wegnehmen.
    enum Part: Hashable {
        case seeking(Seeking)
        case ages(Int, Int)
        case district(String)
        case intent(Intent)
    }

    func parts(cityID: String) -> [Part] {
        var out: [Part] = []
        if seeking != .everyone { out.append(.seeking(seeking)) }
        out += districts(in: cityID).map(Part.district)
        if minAge > Self.ages.lowerBound || maxAge < Self.ages.upperBound { out.append(.ages(minAge, maxAge)) }
        if let intent { out.append(.intent(intent)) }
        return out
    }

    /// Nimmt nur diese eine Bedingung weg.
    func removing(_ part: Part) -> PlanFilter {
        var copy = self
        switch part {
        case .seeking: copy.seeking = .everyone
        case .ages:
            copy.minAge = Self.ages.lowerBound
            copy.maxAge = Self.ages.upperBound
        case .district(let name): copy.districts.removeAll { $0 == name }
        case .intent: copy.intent = nil
        }
        return copy
    }
}

enum PlanStatus: String, Codable, Hashable {
    /// Veröffentlicht, Anfragen möglich.
    case open
    /// Eine Anfrage ist angenommen: Treffen steht.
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

    var time: DateInterval { DateInterval(start: start, duration: TimeInterval(max(0, durationMinutes) * 60)) }
}

enum ApplicationStatus: String, Codable, Hashable {
    case pending, accepted, declined
    /// Von der Person zurückgezogen, die angefragt hat.
    case withdrawn
}

/// Anfrage zu einem Plan: genau ein Satz (höchstens 200 Zeichen, `ApplicationText`).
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
    /// Beispiel-Ergebnis aus älteren Fassungen. Zählt nie als bestanden; neue werden nicht mehr gespeichert.
    var isDemo: Bool
    /// Profilfotos zum Zeitpunkt der Prüfung.
    var photos: [String]?
    /// Davon als dieselbe Person bestätigt.
    var matched: [String]?

    /// Gilt nur für genau die geprüften Fotos: Kommt ein Foto dazu oder wird ein nicht bestätigtes zum ersten Foto,
    /// muss neu geprüft werden. Löschen ist erlaubt.
    func isValid(at now: Date, photoFiles: [String]) -> Bool { standing(at: now, photoFiles: photoFiles) == .valid }

    /// Stand der Prüfung. Ergebnisseite, Steckbrief-Zeile und das Zeichen „echt“ nutzen dieselbe Regel.
    enum Standing: Equatable {
        case valid, notConfirmed
        /// Zeit abgelaufen oder Fotos geändert: neu prüfen.
        case outdated
        /// Bestätigt, aber das erste Foto ließ sich nicht vergleichen. Dieses Foto (Nummer ab 1) nach vorn stellen genügt.
        case moveToFront(Int)
    }

    func standing(at now: Date, photoFiles: [String]) -> Standing {
        guard !isDemo else { return .outdated }
        guard confirmed else { return .notConfirmed }
        guard now < validUntil, let first = photoFiles.first, Set(photoFiles).isSubset(of: Set(photos ?? [])) else { return .outdated }
        let good = matched ?? []
        if good.contains(first) { return .valid }
        return photoFiles.firstIndex(where: good.contains).map { Standing.moveToFront($0 + 1) } ?? .outdated
    }

    /// Welche Fotos (Nummer ab 1) wirklich verglichen und bestätigt sind. Verglichen werden höchstens drei; für die anderen gilt „echt“ nicht.
    func comparedNumbers(in photoFiles: [String]) -> [Int] {
        photoFiles.indices.filter { (matched ?? []).contains(photoFiles[$0]) }.map { $0 + 1 }
    }

    /// „Nicht verglichen: Foto 4, 5“; `nil`, wenn „echt“ für alle gilt.
    func uncomparedNote(photoFiles: [String]) -> String? { 
        let compared = comparedNumbers(in: photoFiles)
        return Self.note(uncompared: photoFiles.indices.map { $0 + 1 }.filter { !compared.contains($0) })
    }

    static func note(uncompared numbers: [Int]) -> String? {
        numbers.isEmpty ? nil : T("verified.uncompared", numbers.map(String.init).joined(separator: ", "))
    }

    static func until(from now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .month, value: 6, to: now) ?? now.addingTimeInterval(182 * 86_400)
    }

    /// `nil` bei einem Beispiel-Ergebnis: Es wurde nichts geprüft, also wird nichts gemerkt.
    static func make(from output: CheckOutput, isDemo: Bool, checked: [String], allPhotos: [String], now: Date) -> Verification? {
        guard !isDemo else { return nil }
        let same = output.verification.compared.filter(\.isSame).compactMap { c in
            checked.indices.contains(c.photo - 1) ? checked[c.photo - 1] : nil
        }
        return Verification(checkedAt: now, validUntil: until(from: now),
                            confirmed: output.canCompare && output.verification.isConfirmed && !same.isEmpty
                                && !output.verification.compared.contains(where: \.isDifferent),
                            isDemo: false, photos: allPhotos, matched: same)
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
    /// `nil` = noch nicht gewählt. Dann sagt der Steckbrief dazu nichts, statt etwas zu behaupten.
    var intent: Intent?
    /// Im Steckbrief selbst gewählt. Fehlt bei Gespeichertem früherer Fassungen.
    var intentChosen: Bool?
    var photoFiles: [String] = []
    var verification: Verification?
    var advice: [StoredAdvice] = []

    static let minPhotos = 2
    static let maxPhotos = 6

    /// Was noch fehlt, damit der Steckbrief vollständig ist (Schlüssel der Hinweise).
    func missing(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [String] {
        var out: [String] = []
        if photoFiles.count < Self.minPhotos { out.append("profile.missing.photos") }
        if firstName.trimmingCharacters(in: .whitespaces).isEmpty { out.append("profile.missing.name") }
        if let birthDate {
            if !AgeRule.isAdult(birthDate: birthDate, now: now, calendar: calendar) { out.append("profile.missing.adult") }
        } else {
            out.append("profile.missing.birth")
        }
        if sentences.filter({ !$0.trimmingCharacters(in: .whitespaces).isEmpty }).count < 3 { out.append("profile.missing.sentences") }
        if intent == nil { out.append("profile.missing.intent") }
        return out
    }

    /// Vorname und Volljährigkeit: ohne beides keine Foto-Prüfung, keine Zusage und kein Gespräch.
    func isReady(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let birthDate, AgeRule.isAdult(birthDate: birthDate, now: now, calendar: calendar) else { return false }
        return !firstName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Für einen Plan oder eine Anfrage muss auch gewählt sein, was man sucht: Andere lesen es im Steckbrief.
    func canMeet(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        isReady(now: now, calendar: calendar) && intent != nil
    }

    /// Noch nichts Eigenes eingetragen; Stadt und Absicht zählen nicht, sie kamen früher schon aus dem Fragebogen.
    var isUntouched: Bool {
        var blank = MyProfile()
        blank.cityID = cityID
        blank.intent = intent
        return self == blank
    }

    /// „Daniel, 37“; ohne Vornamen „Vorname fehlt“.
    var displayName: String {
        firstName.isEmpty ? T("me.noName") : firstName + (age().map { ",\u{00A0}\($0)" } ?? "")
    }

    /// Nur die Felder der Seite „Bearbeiten“ übernehmen: Was sich währenddessen geändert hat (Fotos, Echtheit, Foto-Rat), bleibt.
    func withBasics(of edited: MyProfile) -> MyProfile {
        var out = self
        out.firstName = edited.firstName
        out.birthDate = edited.birthDate
        out.job = edited.job
        out.cityID = edited.cityID
        out.intent = edited.intent
        if edited.intent != nil { out.intentChosen = true }
        out.sentences = edited.sentences
        return out
    }

    /// Ein gelöschtes Foto mit Platz und Foto-Rat, damit „Rückgängig“ es genau dorthin zurücklegt.
    struct RemovedPhoto: Equatable {
        let file: String
        let index: Int
        let advice: [StoredAdvice]
    }

    mutating func removePhoto(_ file: String) -> RemovedPhoto? {
        guard let index = photoFiles.firstIndex(of: file) else { return nil }
        let removed = RemovedPhoto(file: file, index: index, advice: advice.filter { $0.photoFile == file })
        photoFiles.remove(at: index)
        advice.removeAll { $0.photoFile == file }
        return removed
    }

    /// `false`, wenn das Foto schon wieder da ist oder inzwischen kein Platz mehr frei ist.
    @discardableResult
    mutating func restorePhoto(_ removed: RemovedPhoto) -> Bool {
        guard !photoFiles.contains(removed.file), photoFiles.count < Self.maxPhotos else { return false }
        photoFiles.insert(removed.file, at: min(removed.index, photoFiles.count))
        advice += removed.advice
        return true
    }

    /// So viele Fotos fehlen noch bis zum vollständigen Steckbrief.
    var missingPhotos: Int { max(0, Self.minPhotos - photoFiles.count) }

    /// „Koch in Wien, sucht etwas Ernstes“; ohne Beruf „Wien, sucht etwas Ernstes“; ohne gewählte Absicht nur „Koch in Wien“.
    var about: String {
        let city = Cities.city(cityID).name
        let job = self.job.trimmingCharacters(in: .whitespaces)
        return [job.isEmpty ? city : T("me.jobInCity", job, city), intent.map { T($0.lineKey) }].compactMap { $0 }.joined(separator: ", ")
    }

    /// Die drei Sätze als ein Absatz.
    var paragraph: String { SentenceText.paragraph(sentences) }

    func isVerified(at now: Date = .now) -> Bool { verification?.isValid(at: now, photoFiles: photoFiles) ?? false }

    func age(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int? {
        birthDate.map { AgeRule.age(birthDate: $0, now: now, calendar: calendar) }
    }
}

enum SentenceText {
    /// Die Sätze einer Person als ein Absatz. Fehlt am Ende das Satzzeichen, kommt ein Punkt dazu.
    static func paragraph(_ sentences: [String]) -> String {
        sentences.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { s in s.last.map { ".!?…".contains($0) } == true ? s : s + "." }
            .joined(separator: " ")
    }
}

/// Gesprächsanlass auf Plan-Karte und Plan-Seite: eine der drei Profilfragen mit der Antwort der Person. Nur ihre eigenen
/// Sätze aus dem Steckbrief, nichts Erfundenes. Die Fragen sind dieselben wie beim Ausfüllen (`me.sentence.placeholder.*`).
struct ProfilePrompt: Equatable {
    /// 1 bis 3, wie die Felder im Steckbrief.
    let number: Int
    let answer: String
    /// Die übrigen Sätze als Absatz.
    let rest: String

    var questionKey: String { "prompt.\(number)" }

    /// Die erste beantwortete Frage; `nil`, wenn die Person noch nichts geschrieben hat.
    init?(sentences: [String]) {
        guard let index = sentences.prefix(3).firstIndex(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else { return nil }
        number = index + 1
        answer = SentenceText.paragraph([sentences[index]])
        rest = SentenceText.paragraph(Array(sentences.dropFirst(index + 1)))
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

    /// War das Selfie überhaupt brauchbar? Sonst sagt das Ergebnis nichts über die Person.
    var canCompare: Bool { usable && verification.status != "not_checked" }

    enum CodingKeys: String, CodingKey {
        case mode, usable, verification, note
        case photoAdvice = "photo_advice"
    }
}

