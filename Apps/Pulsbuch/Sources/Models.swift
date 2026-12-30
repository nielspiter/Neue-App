import Foundation
import SwiftData
import PhotoCore

/// Eine Messung: oberer und unterer Wert (mmHg), optional Puls (0 = nicht angegeben), Gewicht, Stichworte und Notiz.
/// Gespeichert nur auf dem iPhone (SwiftData).
@Model
final class Reading {
    var date: Date = Date()
    var systolic: Int = 0
    var diastolic: Int = 0
    var pulse: Int = 0
    var weightKg: Double?
    /// Stichworte als Komma-Liste der `ReadingTag`-Kennungen.
    var tagsRaw: String = ""
    var note: String = ""
    /// Für wen gemessen wurde (Abo: mehrere Personen). Leer = Hauptperson.
    var person: String = ""
    /// Abstand zur Weltzeit in Sekunden am Ort der Messung. So bleibt „7:30 morgens“ auch nach einer Reise 7:30.
    var utcOffset: Int?
    /// Kennung der Messung in Apple Health, wenn sie von dort übernommen wurde.
    var healthID: String = ""
    /// Eigene Kennung, unter der TensiNote die Messung in Apple Health ablegt (leer = nie abgelegt).
    var exportID: String = ""

    init(date: Date = AppClock.now, systolic: Int, diastolic: Int, pulse: Int, weightKg: Double? = nil,
         tags: Set<ReadingTag> = [], note: String = "", person: String = "",
         utcOffset: Int? = nil, healthID: String = "") {
        self.date = date
        self.systolic = systolic
        self.diastolic = diastolic
        self.pulse = pulse
        self.weightKg = weightKg
        self.tagsRaw = ReadingTag.encode(tags)
        self.note = note
        self.person = person
        self.utcOffset = utcOffset ?? TimeZone.current.secondsFromGMT(for: date)
        self.healthID = healthID
    }

    /// Datum und Uhrzeit, wie sie am Ort der Messung auf der Uhr standen.
    var wallDate: Date { Self.wall(date, offset: utcOffset) }

    static func wall(_ date: Date, offset: Int?, zone: TimeZone = .current) -> Date {
        guard let offset else { return date }
        // Die Uhrzeit dort, gelesen auf der Uhr hier. Es zählt, wie die Uhr hier zu DIESER Uhrzeit steht, nicht zum Augenblick der Messung:
        // Dazwischen kann die Zeitumstellung liegen.
        let there = date.addingTimeInterval(TimeInterval(offset))
        let near = there.addingTimeInterval(-TimeInterval(zone.secondsFromGMT(for: date)))
        return there.addingTimeInterval(-TimeInterval(zone.secondsFromGMT(for: near)))
    }

    var tags: Set<ReadingTag> {
        get { ReadingTag.decode(tagsRaw) }
        set { tagsRaw = ReadingTag.encode(newValue) }
    }

    var value: ReadingValue {
        ReadingValue(date: wallDate, systolic: systolic, diastolic: diastolic, pulse: pulse, weightKg: weightKg, tags: tags, note: note,
                     moment: date)
    }
}

extension Sequence where Element == Reading {
    /// Ohne gerade gelöschte Messungen. Eine Liste aus der Datenbank kann sie noch einen Augenblick enthalten; ihre Werte zu lesen,
    /// bricht die App ab.
    var alive: [Reading] { filter { !$0.isDeleted && $0.modelContext != nil } }
}

/// Reine Werte einer Messung (für Rechnungen und Tests ohne Datenbank).
struct ReadingValue: Equatable, Sendable {
    var date: Date
    var systolic: Int
    var diastolic: Int
    var pulse: Int
    var weightKg: Double? = nil
    var tags: Set<ReadingTag> = []
    var note: String = ""
    /// Der echte Zeitpunkt, wenn `date` die Uhrzeit am Ort der Messung ist.
    var moment: Date? = nil

    var instant: Date { moment ?? date }
    var daypart: Daypart { Daypart(date: date) }
    /// „132/84“
    var pressure: String { "\(systolic)/\(diastolic)" }
    /// 0 steht für „nicht angegeben“ (manche Geräte und Apple Health liefern keinen Puls).
    var hasPulse: Bool { pulse > 0 }
    /// Pulsdruck = oberer minus unterer Wert.
    var pulsePressure: Int { systolic - diastolic }
}

/// Stichworte zur Messung (wie beim Leitbild: Arm, Körperlage, Medikament).
enum ReadingTag: String, CaseIterable, Identifiable, Sendable, Codable {
    case leftArm, rightArm, sitting, lying, standing, medication, afterActivity, stressed

    var id: String { rawValue }

    var title: String { T("tag.\(rawValue)") }

    static let arms: [ReadingTag] = [.leftArm, .rightArm]
    static let postures: [ReadingTag] = [.sitting, .lying, .standing]
    static let circumstances: [ReadingTag] = [.medication, .afterActivity, .stressed]

    /// Stichworte, die sich gegenseitig ausschließen (nur ein Arm, nur eine Körperlage).
    var group: Int? {
        switch self {
        case .leftArm, .rightArm: return 1
        case .sitting, .lying, .standing: return 2
        default: return nil
        }
    }

    static func encode(_ tags: Set<ReadingTag>) -> String {
        allCases.filter(tags.contains).map(\.rawValue).joined(separator: ",")
    }

    static func decode(_ raw: String) -> Set<ReadingTag> {
        Set(raw.split(separator: ",").compactMap { ReadingTag(rawValue: String($0)) })
    }

    /// Stichwort an- oder abwählen; aus derselben Gruppe bleibt nur eines.
    static func toggle(_ tag: ReadingTag, in tags: Set<ReadingTag>) -> Set<ReadingTag> {
        var result = tags
        if result.contains(tag) {
            result.remove(tag)
        } else {
            if let group = tag.group { result = result.filter { $0.group != group } }
            result.insert(tag)
        }
        return result
    }
}

/// Tageszeit der Messung: morgens (4–11:59 Uhr), abends (17–23:59 Uhr), sonst tagsüber/nachts.
enum Daypart: String, CaseIterable, Sendable {
    case morning, daytime, evening, night

    init(date: Date, calendar: Calendar = TextLanguage.calendar) {
        switch calendar.component(.hour, from: date) {
        case 4..<12: self = .morning
        case 12..<17: self = .daytime
        case 17..<24: self = .evening
        default: self = .night
        }
    }

    var title: String { T("daypart.\(rawValue)") }
}
