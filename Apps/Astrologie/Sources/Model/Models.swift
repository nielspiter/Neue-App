import Foundation
import SwiftData
import UIKit
import PhotoCore

/// Eigene Geburtsdaten: nur auf dem Gerät (UserDefaults, Datenblatt SOLL.md 8). Nie Teil eines KI-Kontexts.
enum BirthStore {
    static let key = "aspekta.birth"

    static func load() -> BirthData? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(BirthData.self, from: data)
    }

    static func save(_ birth: BirthData) {
        if let data = try? JSONEncoder().encode(birth) { UserDefaults.standard.set(data, forKey: key) }
    }

    static func clear() { UserDefaults.standard.removeObject(forKey: key) }

    /// Ort und Zeit aus Ortszeit-Angaben des Geburtsorts zu einem echten Zeitpunkt machen (Sommerzeit-Geschichte aus iOS).
    /// `local`: Kalender, in dem `day` und `time` gemeint sind.
    static func instant(day: Date, time: Date?, timeZoneID: String, local: Calendar = .gregorianHere) -> Date {
        let d = local.dateComponents([.year, .month, .day], from: day)
        let t = time.map { local.dateComponents([.hour, .minute], from: $0) }
        var place = Calendar(identifier: .gregorian)
        place.timeZone = TimeZone(identifier: timeZoneID) ?? .gmt
        var c = DateComponents()
        c.year = d.year; c.month = d.month; c.day = d.day
        c.hour = t?.hour ?? 12; c.minute = t?.minute ?? 0
        return place.date(from: c) ?? day
    }
}

extension BirthData {
    static let demoFriend = BirthData(name: "Lena", instant: Date(timeIntervalSince1970: 772_300_800), timeKnown: true,
                                      latitude: 53.5511, longitude: 9.9937, placeName: "Hamburg", timeZoneID: "Europe/Berlin")
    /// Beispiel für Bildschirmfotos und Demo (erfundene Person).
    static let demo = BirthData(name: "Mara", instant: Date(timeIntervalSince1970: 717_000_000), timeKnown: true,
                                latitude: 48.2082, longitude: 16.3738, placeName: "Wien", timeZoneID: "Europe/Vienna")
}

/// Ort aus der Suche. Ohne Zeitzone ist er nicht brauchbar: Die Uhrzeit ließe sich nicht umrechnen.
struct PlaceChoice: Identifiable, Equatable {
    var id: String { "\(name)|\(latitude)|\(longitude)" }
    var name: String
    var detail: String
    var latitude: Double
    var longitude: Double
    var timeZoneID: String?
}

extension Calendar {
    /// Gregorianisch in der Zeitzone des iPhones, auch wenn dort ein anderer Kalender eingestellt ist.
    static var gregorianHere: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    static func gregorian(in zone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar
    }
}

/// Zu welchem Tag ein Eintrag gehört.
enum DiaryDay {
    /// Wer nachts bis 4 Uhr schreibt, meint fast immer den Tag, der gerade zu Ende ging. Der Tag steht sichtbar im Eintrag und ist änderbar.
    static func suggested(now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        guard calendar.component(.hour, from: now) < 4 else { return now }
        return calendar.date(byAdding: .day, value: -1, to: now) ?? now
    }
}

/// Eingaben der Geburtsdaten-Seite (eigene Daten und Personen zum Vergleich). Datum und Uhrzeit sind reine Wanduhr-Angaben: Sie liegen in
/// `wall` (gregorianisch, ohne Sommerzeit), damit keine Uhrzeit in eine Zeitumstellung des iPhones fällt.
struct BirthDraft: Equatable {
    static let wall: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    static func date(_ year: Int?, _ month: Int?, _ day: Int?, _ hour: Int? = 12, _ minute: Int? = 0) -> Date? {
        wall.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))
    }

    /// Der Geburtstag als Tag im Kalender des iPhones (für die Altersgrenze).
    var localDay: Date {
        let c = Self.wall.dateComponents([.year, .month, .day], from: day)
        return Calendar.gregorianHere.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: 12)) ?? day
    }

    var name = ""
    var day: Date
    var time: Date
    var timeKnown: Bool
    var place: PlaceChoice?

    init(timeKnown: Bool = true) {
        day = Self.date(1995, 6, 15) ?? .now
        time = day
        self.timeKnown = timeKnown
    }

    /// Gespeicherte Daten wieder zeigen: Ortszeit des Geburtsorts als Wanduhr-Zeit.
    init(birth: BirthData) {
        self.init(timeKnown: birth.timeKnown)
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: birth.timeZoneID) ?? .gmt
        let c = cal.dateComponents([.year, .month, .day, .hour, .minute], from: birth.instant)
        name = birth.name
        day = Self.date(c.year, c.month, c.day) ?? day
        time = Self.date(c.year, c.month, c.day, c.hour, c.minute) ?? time
        if !birth.placeName.isEmpty {
            place = PlaceChoice(name: birth.placeName, detail: "", latitude: birth.latitude, longitude: birth.longitude, timeZoneID: birth.timeZoneID)
        }
    }

    /// nil, solange etwas Nötiges fehlt. Ohne Ort geht es nur ohne Uhrzeit (Personen zum Vergleich): Mittag in Weltzeit,
    /// kein Aszendent, keine Häuser.
    func birthData(needsPlace: Bool) -> BirthData? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if let place, let zone = place.timeZoneID {
            let instant = BirthStore.instant(day: day, time: timeKnown ? time : nil, timeZoneID: zone, local: Self.wall)
            return BirthData(name: trimmed, instant: instant, timeKnown: timeKnown, latitude: place.latitude, longitude: place.longitude,
                             placeName: place.name, timeZoneID: zone)
        }
        guard !needsPlace, !timeKnown else { return nil }
        return BirthData(name: trimmed, instant: BirthStore.instant(day: day, time: nil, timeZoneID: "GMT", local: Self.wall), timeKnown: false,
                         latitude: 0, longitude: 0, placeName: "", timeZoneID: "GMT")
    }
}

/// Wie die eingegebene Ortszeit verstanden wird: mit welchem Zeitversatz, und ob es die Uhrzeit an diesem Tag zweimal oder gar nicht gab.
/// Beides verschiebt den Aszendenten deutlich, deshalb steht es unter dem Ort und passiert nicht still.
struct BirthClock: Equatable {
    enum Kind { case normal, twice, missing }

    let kind: Kind
    let instant: Date
    let zone: TimeZone

    /// nil ohne Uhrzeit oder ohne Ort mit Zeitzone.
    init?(_ draft: BirthDraft) {
        guard draft.timeKnown, let birth = draft.birthData(needsPlace: true), let zone = TimeZone(identifier: birth.timeZoneID) else { return nil }
        let calendar = Calendar.gregorian(in: zone), parts: Set<Calendar.Component> = [.day, .hour, .minute]
        let day = BirthDraft.wall.dateComponents([.day], from: draft.day), time = BirthDraft.wall.dateComponents([.hour, .minute], from: draft.time)
        let used = calendar.dateComponents(parts, from: birth.instant)
        self.zone = zone
        instant = birth.instant
        if [used.day, used.hour, used.minute] != [day.day, time.hour, time.minute] {
            kind = .missing
        } else {
            // Uhren wurden um 20 Minuten bis 2 Stunden zurückgestellt: Steht dieselbe Uhrzeit in der Nähe noch einmal da?
            let again = stride(from: 10, through: 180, by: 10).contains { minutes in
                [-1.0, 1.0].contains { calendar.dateComponents(parts, from: birth.instant.addingTimeInterval($0 * Double(minutes) * 60)) == used }
            }
            kind = again ? .twice : .normal
        }
    }

    /// „UTC+2“, „UTC−3“, „UTC+5:30“.
    var offset: String {
        let seconds = zone.secondsFromGMT(for: instant), minutes = abs(seconds) / 60
        return "UTC" + (seconds < 0 ? "−" : "+") + String(minutes / 60) + (minutes % 60 == 0 ? "" : String(format: ":%02d", minutes % 60))
    }

    /// 24. Mai bis 24. September 1945: UTC+3 galt nur in Berlin und der sowjetischen Zone, das iPhone nimmt es für ganz Deutschland.
    var isSummer1945: Bool {
        zone.identifier == "Europe/Berlin" && zone.secondsFromGMT(for: instant) == 3 * 3600
            && Calendar.gregorian(in: zone).component(.year, from: instant) == 1945
    }

    /// Erste Zeile: Zeitzone mit Versatz. Weitere nur bei doppelter oder fehlender Uhrzeit und im Sommer 1945.
    var lines: [String] {
        var lines = [T("birth.zone.then", zone.identifier, offset)]
        switch kind {
        case .normal: break
        case .twice: lines.append(T("birth.zone.twice", offset))
        case .missing: lines.append(T("birth.zone.missing", DateText.time(instant, zone: zone)))
        }
        if isSummer1945 { lines.append(T("birth.zone.1945")) }
        return lines
    }
}

/// Tagebuch sichern, ändern, löschen. Meldet Fehler weiter, statt sie zu verschlucken.
@MainActor
enum DiaryStore {
    @discardableResult
    static func add(mood: Int, text: String, photo: UIImage?, reading: DiaryReading?, birth: BirthData?, date: Date = .now, zone: TimeZone = .current, fits: Bool? = nil, context: ModelContext) throws -> DiaryEntry {
        let entry = DiaryEntry(createdAt: date, zoneID: zone.identifier, mood: mood, text: text.trimmingCharacters(in: .whitespacesAndNewlines),
                               photo: photo.flatMap(jpeg), keywords: reading?.keywords ?? [], reflection: reading?.reflection ?? "",
                               transitKeys: birth.map { transitKeys(birth: $0, date: date, calendar: .gregorian(in: zone)) } ?? [])
        entry.fits = fits
        context.insert(entry)
        do { try context.save() } catch {
            // Sonst stünde nach „Das hat nicht geklappt“ und einem zweiten Versuch der Tag doppelt da.
            context.delete(entry)
            throw error
        }
        return entry
    }

    /// `date`: neuer Tag; nil = der Tag bleibt.
    static func update(_ entry: DiaryEntry, mood: Int, text: String, date: Date? = nil, fits: Bool? = nil, context: ModelContext) throws {
        let before = (date: entry.createdAt, zone: entry.zoneID, mood: entry.mood, fits: entry.fits, text: entry.text)
        if let date {
            entry.createdAt = date
            entry.zoneID = TimeZone.current.identifier
        }
        entry.mood = mood
        entry.fits = fits
        entry.text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        do { try context.save() } catch {
            // Nichts sieht geändert aus, das nicht gesichert ist. Das Getippte bleibt im offenen Blatt.
            entry.createdAt = before.date
            entry.zoneID = before.zone
            entry.mood = before.mood
            entry.fits = before.fits
            entry.text = before.text
            throw error
        }
    }

    /// Tage mit mindestens einem Eintrag.
    static func countDays(context: ModelContext) -> Int {
        let entries = (try? context.fetch(FetchDescriptor<DiaryEntry>())) ?? []
        return Set(entries.map(\.day)).count
    }

    static func delete(_ entry: DiaryEntry, context: ModelContext) throws {
        context.delete(entry)
        do { try context.save() } catch {
            context.rollback()
            throw error
        }
        // „Endgültig gelöscht“ gilt auch für das Vorschaubild und die KI-Stichworte im Zwischenspeicher.
        Thumbnails.clear()
        AnalysisCache.clear()
    }

    /// Alle Transite dieses Tages, der wichtigste zuerst – dieselben wie auf „Heute“.
    nonisolated static func transitKeys(birth: BirthData, date: Date, calendar: Calendar = TextLanguage.calendar) -> [String] {
        DailyReading(natal: NatalChart(birth: birth).reliable, date: date, calendar: calendar).hits.map(\.key)
    }

    /// Transite zu einem gespeicherten Eintrag. Immer neu gerechnet: Ältere Fassungen haben nur sechs je Tag gespeichert, und nach einer
    /// berichtigten Geburtszeit wären die gespeicherten falsch. Ohne Geburtsdaten bleibt nur das Gespeicherte.
    nonisolated static func transitKeys(of entry: DiaryEntry, birth: BirthData?) -> [String] {
        birth.map { transitKeys(birth: $0, date: entry.createdAt, calendar: .gregorian(in: entry.zone)) } ?? entry.transitKeys
    }

    /// Längste Seite 1600 Punkte; neu gezeichnet, also ohne Aufnahmeort und Kameradaten.
    static func jpeg(_ image: UIImage) -> Data? {
        let scale = min(1, 1600 / max(image.size.width, image.size.height, 1))
        let size = CGSize(width: (image.size.width * scale).rounded(), height: (image.size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format)
            .image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
            .jpegData(compressionQuality: 0.7)
    }
}

/// Monatsrückblick „Traf es zu?“: an welchen Tagen der Satz als passend oder unpassend markiert wurde. Ohne Quote und ohne Deutung.
struct FitReview: Equatable {
    static let minimumEntries = 10

    let month: Date
    let yes: [Date]
    let no: [Date]

    /// Der neueste Monat mit einer Antwort; je Tag zählt die zuletzt geschriebene. nil vor `minimumEntries` Einträgen oder ohne Antwort.
    static func make(_ entries: [(day: Date, written: Date, fits: Bool?)], calendar: Calendar = TextLanguage.calendar) -> FitReview? {
        guard entries.count >= minimumEntries else { return nil }
        var answers: [Date: Bool] = [:]
        for entry in entries.sorted(by: { $0.written < $1.written }) {
            if let fits = entry.fits { answers[calendar.startOfDay(for: entry.day)] = fits }
        }
        guard let newest = answers.keys.max(), let month = calendar.dateInterval(of: .month, for: newest) else { return nil }
        let days: [Date] = answers.keys.filter { $0 >= month.start && $0 < month.end }.sorted()
        return FitReview(month: month.start, yes: days.filter { answers[$0] == true }, no: days.filter { answers[$0] == false })
    }
}

/// Zwischenspeicher der Foto-Auswertungen (Ordner des Kerns, `ResultCache`). Er enthält die KI-Stichworte und lässt sich keinem Eintrag
/// zuordnen, deshalb wird er beim Löschen eines Eintrags ganz geleert.
enum AnalysisCache {
    static var directory: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
    }

    static func clear() {
        if let directory { try? FileManager.default.removeItem(at: directory) }
    }
}

/// Ein Tagebuch-Tag: Stimmung 1…5, Satz, optional Foto und was die KI darin gelesen hat; dazu die Transite dieses Tages
/// (auf dem Gerät berechnet, für den Muster-Bericht).
@Model
final class DiaryEntry {
    var createdAt: Date
    /// Zeitzone, in der geschrieben wurde: Nach einer Reise bleibt der Eintrag an seinem Tag. nil bei Einträgen aus älteren Fassungen.
    var zoneID: String?
    var mood: Int
    var text: String
    @Attribute(.externalStorage) var photo: Data?
    var keywords: [String]
    var reflection: String
    /// Schlüssel wie "moon.square.sun" (Transit-Planet, Aspekt, Geburts-Planet), Stand beim Sichern. Gezeigt und ausgewertet wird die
    /// Neuberechnung (`DiaryStore.transitKeys(of:birth:)`).
    var transitKeys: [String]
    /// Passte der Satz zu diesem Tag? Freiwillig angegeben; nil = nicht beantwortet.
    var fits: Bool?

    init(createdAt: Date = .now, zoneID: String? = nil, mood: Int, text: String, photo: Data? = nil, keywords: [String] = [], reflection: String = "", transitKeys: [String]) {
        self.createdAt = createdAt
        self.zoneID = zoneID
        self.mood = mood
        self.text = text
        self.photo = photo
        self.keywords = keywords
        self.reflection = reflection
        self.transitKeys = transitKeys
    }

    var zone: TimeZone { zoneID.flatMap(TimeZone.init(identifier:)) ?? .current }

    /// Der Kalendertag des Eintrags als Mittag in der Zeitzone des iPhones, zum Anzeigen, Sortieren in Monate und Zählen.
    var day: Date {
        let c = Calendar.gregorian(in: zone).dateComponents([.year, .month, .day], from: createdAt)
        return Calendar.gregorianHere.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: 12)) ?? createdAt
    }
}

/// Person zum Vergleich: Daten eingetippt, nur auf dem Gerät.
@Model
final class Companion {
    var name: String
    var birthJSON: Data
    var createdAt: Date

    init(name: String, birth: BirthData, createdAt: Date = .now) {
        self.name = name
        self.birthJSON = (try? JSONEncoder().encode(birth)) ?? Data()
        self.createdAt = createdAt
    }

    var birth: BirthData? { try? JSONDecoder().decode(BirthData.self, from: birthJSON) }

    /// Angaben ändern; das Horoskop wird bei jeder Anzeige aus ihnen gerechnet. Klappt das Sichern nicht, bleibt alles, wie es war.
    @MainActor func update(_ birth: BirthData, context: ModelContext) throws {
        let before = (name: name, json: birthJSON)
        birthJSON = try JSONEncoder().encode(birth)
        name = birth.name
        do { try context.save() } catch {
            name = before.name
            birthJSON = before.json
            throw error
        }
    }
}

/// Antwort des Proxy-Rezepts `astrologie` (proxy/src/recipes/astrologie.ts): was im Tagebuch-Foto und -Satz steht.
/// Keine Geburtsdaten im Kontext.
struct DiaryReading: Codable, Equatable {
    var isUsable: Bool
    var keywords: [String]
    var scene: String
    var moodGuess: String
    var reflection: String
    var needsSupport: Bool
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isUsable = "is_usable", keywords, scene, moodGuess = "mood_guess", reflection, needsSupport = "needs_support", tip
    }

    init(isUsable: Bool, keywords: [String], scene: String, moodGuess: String, reflection: String, needsSupport: Bool, tip: String) {
        self.isUsable = isUsable
        self.keywords = keywords
        self.scene = scene
        self.moodGuess = moodGuess
        self.reflection = reflection
        self.needsSupport = needsSupport
        self.tip = tip
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isUsable = (try? c.decode(Bool.self, forKey: .isUsable)) ?? false
        keywords = Array(((try? c.decode([String].self, forKey: .keywords)) ?? []).prefix(6))
        scene = (try? c.decode(String.self, forKey: .scene)) ?? "other"
        moodGuess = (try? c.decode(String.self, forKey: .moodGuess)) ?? "mixed"
        reflection = (try? c.decode(String.self, forKey: .reflection)) ?? ""
        needsSupport = (try? c.decode(Bool.self, forKey: .needsSupport)) ?? false
        tip = (try? c.decode(String.self, forKey: .tip)) ?? ""
    }

    /// Wie das Bild wirkt, als Satz unter der Frage; nil, wenn es nichts hergibt. Vorausgewählt wird nie etwas: Eine geratene Stimmung würde
    /// den Muster-Bericht verfälschen.
    var guessKey: String? {
        switch moodGuess {
        case "low": return "diary.guess.low"
        case "good": return "diary.guess.good"
        default: return nil
        }
    }
}
