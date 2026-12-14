import Foundation
import SwiftData

/// Eine Messung: oberer und unterer Wert (mmHg), Puls, optional Gewicht, Stichworte und Notiz.
/// Gespeichert nur auf dem iPhone (SwiftData).
@Model
final class Reading {
    var id: UUID = UUID()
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

    init(date: Date = .now, systolic: Int, diastolic: Int, pulse: Int, weightKg: Double? = nil,
         tags: Set<ReadingTag> = [], note: String = "", person: String = "") {
        self.date = date
        self.systolic = systolic
        self.diastolic = diastolic
        self.pulse = pulse
        self.weightKg = weightKg
        self.tagsRaw = ReadingTag.encode(tags)
        self.note = note
        self.person = person
    }

    var tags: Set<ReadingTag> {
        get { ReadingTag.decode(tagsRaw) }
        set { tagsRaw = ReadingTag.encode(newValue) }
    }

    var value: ReadingValue {
        ReadingValue(date: date, systolic: systolic, diastolic: diastolic, pulse: pulse, weightKg: weightKg, tags: tags, note: note)
    }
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

    var daypart: Daypart { Daypart(date: date) }
    /// Pulsdruck = oberer minus unterer Wert.
    var pulsePressure: Int { systolic - diastolic }
    /// Mittlerer arterieller Druck (Näherung: unterer Wert + ein Drittel des Pulsdrucks).
    var meanArterialPressure: Double { Double(diastolic) + Double(pulsePressure) / 3 }
}

/// Stichworte zur Messung (wie beim Leitbild: Arm, Körperlage, Medikament).
enum ReadingTag: String, CaseIterable, Identifiable, Sendable, Codable {
    case leftArm, rightArm, sitting, lying, standing, medication, afterActivity, stressed

    var id: String { rawValue }

    var title: String { T("tag.\(rawValue)") }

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

    init(date: Date, calendar: Calendar = .current) {
        switch calendar.component(.hour, from: date) {
        case 4..<12: self = .morning
        case 12..<17: self = .daytime
        case 17..<24: self = .evening
        default: self = .night
        }
    }

    var title: String { T("daypart.\(rawValue)") }
}
