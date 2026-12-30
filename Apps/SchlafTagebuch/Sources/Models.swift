import Foundation
import SwiftData
import PhotoCore

/// Abend-Notiz: was vor dem Schlafen war. Nur zum eigenen Vergleich, keine Bewertung.
/// Sechs feste und beliebige eigene. Eine eigene trägt ihren Namen im Rohwert: Sie bleibt in alten Nächten lesbar, auch wenn sie nicht mehr
/// zur Auswahl steht.
struct EveningNote: Hashable, Identifiable, Sendable {
    let rawValue: String

    static let coffee = EveningNote(fixed: "coffee")
    static let alcohol = EveningNote(fixed: "alcohol")
    static let sport = EveningNote(fixed: "sport")
    static let stress = EveningNote(fixed: "stress")
    static let lateMeal = EveningNote(fixed: "lateMeal")
    static let screen = EveningNote(fixed: "screen")
    static let fixed: [EveningNote] = [.coffee, .alcohol, .sport, .stress, .lateMeal, .screen]

    private static let ownPrefix = "own:"
    static let maxLength = 24

    private init(fixed: String) { rawValue = fixed }

    /// Aus gespeicherten Daten; Unbekanntes fällt weg.
    init?(rawValue: String) {
        let isFixed = Self.fixed.contains { $0.rawValue == rawValue }
        guard isFixed || (rawValue.hasPrefix(Self.ownPrefix) && rawValue.count > Self.ownPrefix.count) else { return nil }
        self.rawValue = rawValue
    }

    /// Eigene Notiz. Der Name steht verschlüsselt im Rohwert, damit Komma und Strich die gespeicherten Listen nicht zerteilen.
    init?(own name: String) {
        let clean = name.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        let short = clean.prefix(Self.maxLength).trimmingCharacters(in: .whitespaces)
        guard !short.isEmpty, let coded = short.addingPercentEncoding(withAllowedCharacters: .alphanumerics) else { return nil }
        rawValue = Self.ownPrefix + coded
    }

    var id: String { rawValue }
    var isOwn: Bool { rawValue.hasPrefix(Self.ownPrefix) }

    var title: String {
        switch self {
        case .coffee: return T("note.coffee")
        case .alcohol: return T("note.alcohol")
        case .sport: return T("note.sport")
        case .stress: return T("note.stress")
        case .lateMeal: return T("note.lateMeal")
        case .screen: return T("note.screen")
        default:
            let coded = String(rawValue.dropFirst(Self.ownPrefix.count))
            return coded.removingPercentEncoding ?? coded
        }
    }

    /// Feste zuerst in ihrer Reihenfolge, dann die eigenen nach Namen.
    static func ordered(_ notes: Set<EveningNote>) -> [EveningNote] {
        fixed.filter { notes.contains($0) }
            + notes.filter(\.isOwn).sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    static func decode(_ raw: some StringProtocol) -> [EveningNote] { raw.split(separator: ",").compactMap { EveningNote(rawValue: String($0)) } }
    static func encode(_ notes: [EveningNote]) -> String { notes.map(\.rawValue).joined(separator: ",") }
}

/// Eigene Notizen, die zur Auswahl stehen (`AlarmSettings.ownNotesKey`). Nur auf dem iPhone.
enum OwnNotes {
    static let limit = 12

    /// Legt eine an. Gibt es sie schon (auch als feste), kommt die vorhandene zurück; `nil` = kein Name oder die Liste ist voll.
    static func add(_ name: String, to raw: inout String) -> EveningNote? {
        guard let note = EveningNote(own: name) else { return nil }
        let list = EveningNote.decode(raw)
        if let known = (EveningNote.fixed + list).first(where: { $0.title.localizedCaseInsensitiveCompare(note.title) == .orderedSame }) { return known }
        guard list.count < limit else { return nil }
        raw = EveningNote.encode(list + [note])
        return note
    }

    /// Nimmt sie aus der Auswahl. Nächte, in denen sie steht, bleiben unverändert.
    static func remove(_ note: EveningNote, from raw: inout String) { raw = EveningNote.encode(EveningNote.decode(raw).filter { $0 != note }) }

    /// Was zur Auswahl steht, dazu alles, was in dieser Nacht schon gewählt ist.
    static func choices(_ raw: String, selected: Set<EveningNote>) -> [EveningNote] {
        let known = EveningNote.fixed + EveningNote.decode(raw)
        return known + EveningNote.ordered(selected).filter { !known.contains($0) }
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

/// Hauptschlaf oder Schläfchen. Ein Schläfchen steht im Tagebuch, zählt aber nie in Schnitt, Vergleich und Protokoll.
enum SleepKind: Int, Sendable {
    /// `night` ist der Hauptschlaf des Tages, bei Schichtarbeit auch mittags.
    case night = 1, nap = 2
}

/// Was von den Einträgen eines Tages der Hauptschlaf ist. Eine feste Uhrzeit taugt dafür nicht: Es zählt, was sonst an dem Tag steht.
enum SleepDays {
    /// Ab vier Stunden ist es immer der Hauptschlaf.
    static let long: TimeInterval = 4 * 3600
    /// Der einzige Schlaf des Tages ist der Hauptschlaf. Nur ein ganz kurzer am hellen Tag nicht: Dann fehlt eher der Eintrag der Nacht.
    static let short: TimeInterval = 2 * 3600

    /// Je Eintrag: Ist es ein Schläfchen? Selbst Gewähltes gilt immer. Sonst: neben einem langen (oder selbst gewählten) Hauptschlaf ist jeder
    /// kurze ein Schläfchen; ohne langen ist der längste der Hauptschlaf. Immer mit allen Einträgen aufrufen.
    static func naps(_ all: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> [Bool] {
        var result = all.map { $0.chosenKind == .nap }
        let days = Dictionary(grouping: all.indices.filter { all[$0].wakeTime != nil && !result[$0] }) { day(all[$0], calendar) }
        for indices in days.values {
            let open = indices.filter { all[$0].chosenKind == nil && all[$0].length < long }
            let rest = indices.filter { all[$0].chosenKind != nil || all[$0].length >= long }.map { all[$0] }
            guard let longest = open.max(by: { (all[$0].length, all[$1].bedtime) < (all[$1].length, all[$0].bedtime) }) else { continue }
            // Unterbrochene Nacht: Wer den kürzeren Teil selbst mitzählt, verliert den längeren dadurch nicht.
            let isMain = rest.allSatisfy { $0.length < long && $0.length <= all[longest].length && gap($0, all[longest]) <= short }
            for index in open { result[index] = !isMain || index != longest || isTiny(all[index], calendar) }
        }
        return result
    }

    /// Hauptschläfe: alles ohne die Schläfchen.
    static func main(_ all: [NightFacts]) -> [NightFacts] { zip(all, naps(all)).filter { !$0.1 }.map(\.0) }

    /// Der Tag, zu dem ein Schlaf gehört: der des Aufstehens. Wer nach 20 Uhr einnickt und noch am Abend aufwacht, gehört zur kommenden Nacht.
    static func day(_ night: NightFacts, _ calendar: Calendar) -> Date {
        let day = night.wakeDay(calendar), bed = night.bedCalendar(calendar)
        guard let wake = night.wakeTime, bed.component(.hour, from: night.bedtime) >= 20, bed.isDate(night.bedtime, inSameDayAs: wake) else { return day }
        return calendar.date(byAdding: .day, value: 1, to: day) ?? day
    }

    /// Zeit zwischen zwei Schläfen.
    private static func gap(_ one: NightFacts, _ two: NightFacts) -> TimeInterval {
        guard let first = one.wakeTime, let second = two.wakeTime else { return .infinity }
        return max(one.bedtime.timeIntervalSince(second), two.bedtime.timeIntervalSince(first))
    }

    /// Unter zwei Stunden, nach 6 Uhr begonnen und am selben Tag vorbei.
    private static func isTiny(_ night: NightFacts, _ calendar: Calendar) -> Bool {
        let bed = night.bedCalendar(calendar)
        guard let wake = night.wakeTime, night.length < short else { return false }
        return bed.component(.hour, from: night.bedtime) >= 6 && bed.isDate(night.bedtime, inSameDayAs: wake)
    }
}

extension Array where Element == Night {
    /// Die Schläfchen unter diesen Einträgen. Nur mit allen Einträgen richtig, nie mit einer Auswahl.
    var napIDs: Set<UUID> { Set(zip(self, SleepDays.naps(map(\.facts))).filter { $0.1 }.map { $0.0.id }) }

    /// Was in Schnitt, Vergleich und Protokoll zählt: bestätigte Hauptschläfe.
    var counted: [Night] {
        let naps = napIDs
        return filter { $0.isUsable && !naps.contains($0.id) }
    }

    /// Tage, die schon einen Hauptschlaf haben.
    func mainDays(_ calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let naps = napIDs
        return filter { $0.wakeTime != nil && !naps.contains($0.id) }.map { SleepDays.day($0.facts, calendar) }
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
    /// Selbst gewählte Art (`SleepKind`); 0 = nicht gewählt, dann gilt `SleepDays`.
    var kindRaw: Int = 0
    /// Zeitzonen beim Zubettgehen und Aufstehen. Leer in alten Einträgen, bis `NightZones.adopt` sie festhält.
    var bedZoneID: String = ""
    var wakeZoneID: String = ""

    init(bedtime: Date, alarmTime: Date? = nil, windowMinutes: Int = 0, notes: [EveningNote] = []) {
        self.id = UUID()
        self.bedtime = bedtime
        self.alarmTime = alarmTime
        self.windowMinutes = windowMinutes
        self.notesRaw = EveningNote.encode(notes)
    }

    var notes: [EveningNote] {
        get { EveningNote.decode(notesRaw) }
        set { notesRaw = EveningNote.encode(newValue) }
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

    /// Aufgestanden und beide Zeiten bestätigt. Ob der Eintrag auch zählt, hängt von den anderen ab: `counted`.
    var isUsable: Bool { wakeTime != nil && !isOpen }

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
                   wakeZone: Self.zone(wakeZoneID), chosenKind: chosenKind, alarm: alarmTime)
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

    /// Gestellte Weckzeit, falls es eine gab.
    var alarm: Date?

    /// Länge für die Art des Schlafs. Kurz nach dem Wecker zählt die Weckzeit: Schlummern macht aus einem Schläfchen keine Nacht.
    var length: TimeInterval {
        guard let wakeTime else { return 0 }
        var end = wakeTime
        if let alarm, alarm > bedtime, wakeTime > alarm, wakeTime.timeIntervalSince(alarm) <= 3600 { end = alarm }
        return max(0, end.timeIntervalSince(bedtime))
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
