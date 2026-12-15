import Foundation
import SwiftData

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
    static func instant(day: Date, time: Date?, timeZoneID: String) -> Date {
        var local = Calendar(identifier: .gregorian)
        local.timeZone = .current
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
    /// Beispiel für Bildschirmfotos und Demo (erfundene Person).
    static let demo = BirthData(name: "Mara", instant: Date(timeIntervalSince1970: 717_000_000), timeKnown: true,
                                latitude: 48.2082, longitude: 16.3738, placeName: "Wien", timeZoneID: "Europe/Vienna")
}

/// Ein Tagebuch-Tag: Stimmung 1…5, Satz, optional Foto und was die KI darin gelesen hat; dazu die Transite dieses Tages
/// (auf dem Gerät berechnet, für den Muster-Bericht).
@Model
final class DiaryEntry {
    var createdAt: Date
    var mood: Int
    var text: String
    @Attribute(.externalStorage) var photo: Data?
    var keywords: [String]
    var reflection: String
    /// Schlüssel wie "moon.square.sun" (Transit-Planet, Aspekt, Geburts-Planet).
    var transitKeys: [String]

    init(createdAt: Date = .now, mood: Int, text: String, photo: Data? = nil, keywords: [String] = [], reflection: String = "", transitKeys: [String]) {
        self.createdAt = createdAt
        self.mood = mood
        self.text = text
        self.photo = photo
        self.keywords = keywords
        self.reflection = reflection
        self.transitKeys = transitKeys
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

    /// Vorschlag für die Stimmungs-Stufe (der Nutzer entscheidet).
    var suggestedMood: Int {
        switch moodGuess {
        case "low": return 2
        case "good": return 4
        default: return 3
        }
    }
}
