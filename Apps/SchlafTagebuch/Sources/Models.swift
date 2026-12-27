import Foundation
import SwiftData

/// Abend-Notiz: was vor dem Schlafen war. Nur zum eigenen Vergleich, keine Bewertung.
enum EveningNote: String, CaseIterable, Identifiable, Codable, Sendable {
    case coffee, alcohol, sport, stress, lateMeal, screen

    var id: String { rawValue }

    var title: String {
        switch self {
        case .coffee: return T("note.coffee")
        case .alcohol: return T("note.alcohol")
        case .sport: return T("note.sport")
        case .stress: return T("note.stress")
        case .lateMeal: return T("note.lateMeal")
        case .screen: return T("note.screen")
        }
    }
}

/// Wie lange das Einschlafen gefühlt gedauert hat (Stufen wie im Papier-Schlaftagebuch).
enum Latency: Int, CaseIterable, Identifiable, Sendable {
    case unknown = 0, under15 = 10, to30 = 22, to60 = 45, over60 = 75

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .unknown: return T("latency.unknown")
        case .under15: return T("latency.under15")
        case .to30: return T("latency.to30")
        case .to60: return T("latency.to60")
        case .over60: return T("latency.over60")
        }
    }
}

/// Gefühl am Morgen, 1 (schlecht) bis 5 (sehr gut).
enum Feeling {
    static let range = 1...5

    static func title(_ value: Int) -> String {
        switch value {
        case 1: return T("feeling.1")
        case 2: return T("feeling.2")
        case 3: return T("feeling.3")
        case 4: return T("feeling.4")
        case 5: return T("feeling.5")
        default: return T("feeling.0")
        }
    }

    /// Zwei Mittelwerte als Wörter; ergeben beide dasselbe Wort, als Zahl, damit der Unterschied lesbar bleibt.
    static func contrast(_ a: Double, _ b: Double) -> (String, String) {
        let words = (title(Int(a.rounded())), title(Int(b.rounded())))
        return words.0 == words.1 ? (a.oneDecimal + "/5", b.oneDecimal + "/5") : words
    }

    /// Gefühle, nach denen die beiden Sonnen gezeichnet werden: Steht ein Wort daran, hat es überall dieselbe Höhe; stehen Zahlen daran,
    /// zeigen die Sonnen deren kleinen Unterschied.
    static func heights(_ a: Double, _ b: Double) -> (Double, Double) {
        a.rounded() == b.rounded() ? (a, b) : (a.rounded(), b.rounded())
    }
}

/// Nacht oder Mittagsschlaf. Ein Mittagsschlaf steht im Tagebuch, zählt aber nie in Schnitt, Vergleich und Protokoll.
enum SleepKind: Int, Sendable {
    case night = 1, nap = 2

    /// Beginnt der Schlaf zwischen 9 und 18 Uhr und dauert er weniger als vier Stunden, ist es ein Mittagsschlaf.
    static let napHours = 9..<18
    static let napLimit: TimeInterval = 4 * 3600

    /// Was die Zeiten nahelegen. Im Eintrag lässt es sich ändern, etwa bei Schichtarbeit.
    static func suggested(bed: Date, wake: Date, calendar: Calendar = .current) -> SleepKind {
        napHours.contains(calendar.component(.hour, from: bed)) && wake.timeIntervalSince(bed) < napLimit ? .nap : .night
    }
}

/// Eine Nacht im Tagebuch. Bleibt auf dem iPhone (SwiftData, keine Übertragung).
@Model
final class Night {
    var id: UUID = UUID()
    var bedtime: Date = Date.now
    var wakeTime: Date?
    var alarmTime: Date?
    var windowMinutes: Int = 0
    var notesRaw: String = ""
    var feeling: Int = 0
    var latencyRaw: Int = 0
    /// Rohwert: 0 = keine Angabe (so auch in alten Einträgen, dort war 0 die Vorgabe), -1 = kein Mal wach, sonst die Anzahl.
    var wakeups: Int = 0
    var memo: String = ""
    /// „Bettzeit merken“ war vergessen: `bedtime` ist nur ein Vorschlag. Mit Vorgabewert, damit alte Einträge ohne Eingriff lesbar bleiben.
    var bedtimeIsOpen: Bool = false
    /// Die App war beim Aufstehen nicht offen: `wakeTime` ist nur ein Vorschlag.
    var wakeTimeIsOpen: Bool = false
    /// Selbst gewählte Art (`SleepKind`); 0 = nicht gewählt, dann gilt, was die Zeiten nahelegen.
    var kindRaw: Int = 0
    /// Zeitzonen beim Zubettgehen und Aufstehen. Leer in alten Einträgen, bis `NightZones.adopt` sie festhält.
    var bedZoneID: String = ""
    var wakeZoneID: String = ""

    init(bedtime: Date, alarmTime: Date? = nil, windowMinutes: Int = 0, notes: [EveningNote] = []) {
        self.id = UUID()
        self.bedtime = bedtime
        self.alarmTime = alarmTime
        self.windowMinutes = windowMinutes
        self.notesRaw = notes.map(\.rawValue).joined(separator: ",")
    }

    var notes: [EveningNote] {
        get { notesRaw.split(separator: ",").compactMap { EveningNote(rawValue: String($0)) } }
        set { notesRaw = newValue.map(\.rawValue).joined(separator: ",") }
    }

    var latency: Latency {
        get { Latency(rawValue: latencyRaw) ?? .unknown }
        set { latencyRaw = newValue.rawValue }
    }

    /// Wie oft nachts wach; `nil` = keine Angabe.
    var wakeupCount: Int? {
        get { wakeups == 0 ? nil : max(0, wakeups) }
        set { wakeups = newValue.map { $0 > 0 ? $0 : -1 } ?? 0 }
    }

    /// Schlafzeit grob: von „Bettzeit merken“ bis „Aufgestanden“, minus geschätzte Einschlafdauer. Ohne diese Angabe `nil`.
    var duration: TimeInterval? { facts.duration }

    /// Zeit im Bett ohne Abzug.
    var inBed: TimeInterval? { wakeTime.map { max(0, $0.timeIntervalSince(bedtime)) } }

    /// Eine der beiden Zeiten hat die App nur vermutet.
    var isOpen: Bool { bedtimeIsOpen || wakeTimeIsOpen }

    var chosenKind: SleepKind? {
        get { SleepKind(rawValue: kindRaw) }
        set { kindRaw = newValue?.rawValue ?? 0 }
    }

    var isNap: Bool { facts.isNap }

    /// Aufgestanden, beide Zeiten bestätigt und kein Mittagsschlaf. Nur solche Nächte zählen in Verlauf und Protokoll.
    var isUsable: Bool { wakeTime != nil && !isOpen && !isNap }

    /// Aufgestanden; hält auch fest, in welcher Zeitzone. `isGuess` = die App vermutet die Zeit nur.
    func getUp(at wake: Date, isGuess: Bool = false, zone: TimeZone = .current) {
        wakeTime = wake
        wakeTimeIsOpen = isGuess
        wakeZoneID = zone.identifier
    }

    var isComplete: Bool { wakeTime != nil && Feeling.range.contains(feeling) }

    private static func zone(_ id: String) -> TimeZone? { id.isEmpty ? nil : TimeZone(identifier: id) }

    var facts: NightFacts {
        NightFacts(bedtime: bedtime, wakeTime: wakeTime, feeling: feeling, latencyMinutes: latency.rawValue,
                   wakeups: wakeupCount, notes: Set(notes), bedZone: Self.zone(bedZoneID),
                   wakeZone: Self.zone(wakeZoneID), chosenKind: chosenKind)
    }
}

/// Werte einer Nacht ohne SwiftData (für Rechnungen und Tests).
struct NightFacts: Equatable, Sendable {
    var bedtime: Date
    var wakeTime: Date?
    var feeling: Int
    /// 0 = keine Angabe.
    var latencyMinutes: Int = 0
    /// `nil` = keine Angabe.
    var wakeups: Int?
    var notes: Set<EveningNote> = []
    /// Zeitzonen der Nacht; `nil` = die des übergebenen Kalenders.
    var bedZone: TimeZone?
    var wakeZone: TimeZone?
    var chosenKind: SleepKind?

    /// Mittagsschlaf: selbst gewählt, sonst nach den Zeiten.
    var isNap: Bool {
        guard let wakeTime else { return chosenKind == .nap }
        return (chosenKind ?? .suggested(bed: bedtime, wake: wakeTime, calendar: bedCalendar(.current))) == .nap
    }

    /// Kalender am Ort des Zubettgehens und des Aufstehens: 23 Uhr in Tokio bleibt überall 23 Uhr.
    func bedCalendar(_ base: Calendar) -> Calendar { base.moved(to: bedZone) }
    func wakeCalendar(_ base: Calendar) -> Calendar { base.moved(to: wakeZone) }

    /// Tag des Aufstehens, wie er dort im Kalender stand, als Tagesbeginn in `base`.
    func wakeDay(_ base: Calendar) -> Date {
        let local = wakeTime == nil ? bedCalendar(base) : wakeCalendar(base)
        let date = wakeTime ?? bedtime
        guard local.timeZone != base.timeZone else { return base.startOfDay(for: date) }
        let parts = local.dateComponents([.era, .year, .month, .day], from: date)
        return base.startOfDay(for: base.date(from: parts) ?? date)
    }

    var inBed: TimeInterval? { wakeTime.map { max(0, $0.timeIntervalSince(bedtime)) } }

    /// Geschätzter Schlaf; `nil`, wenn die Einschlafdauer fehlt. Zeit im Bett ist kein Schlaf.
    var duration: TimeInterval? {
        guard let wakeTime, latencyMinutes > 0 else { return nil }
        return SleepMath.sleepDuration(bed: bedtime, wake: wakeTime, latencyMinutes: latencyMinutes)
    }
}

extension Calendar {
    func moved(to zone: TimeZone?) -> Calendar {
        guard let zone else { return self }
        var calendar = self
        calendar.timeZone = zone
        return calendar
    }
}

/// Einträge aus der Zeit, als die App noch keine Zeitzone kannte.
enum NightZones {
    /// Hält die Zeitzone fest, in der sie bisher zu lesen waren: Ihre Uhrzeiten bleiben auch auf der nächsten Reise dieselben.
    static func adopt(in context: ModelContext, zone: TimeZone = .current) {
        let old = FetchDescriptor<Night>(predicate: #Predicate { $0.bedZoneID == "" || ($0.wakeZoneID == "" && $0.wakeTime != nil) })
        guard let nights = try? context.fetch(old), !nights.isEmpty else { return }
        for night in nights {
            if night.bedZoneID.isEmpty { night.bedZoneID = zone.identifier }
            if night.wakeTime != nil, night.wakeZoneID.isEmpty { night.wakeZoneID = night.bedZoneID }
        }
        try? context.save()
    }
}
