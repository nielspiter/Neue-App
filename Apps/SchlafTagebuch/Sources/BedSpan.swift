import Foundation
import PhotoCore

/// Eine Linie im Verlaufsbild: eine Nacht, oder in der Gesamtansicht der Schnitt eines Monats. Stunden ab 18:00 des Abends.
struct BedSpan: Identifiable, Equatable {
    let id: Date
    let label: String
    let start: Double
    let end: Double
    let isLast: Bool
    /// Gefühl am Morgen 1…5, bei Monaten der Schnitt; 0 = keine Angabe.
    var feeling: Double = 0

    /// Vor Mitternacht ins Bett.
    var isEarly: Bool { start < 6 }
    var length: TimeInterval { (end - start) * 3600 }

    /// 18:00 des Abends, zu dem eine Zubettgehzeit gehört. Wer zwischen Mittag und 18:00 ins Bett geht (Schichtarbeit),
    /// bekommt den Abend desselben Tages; die Linie beginnt dann vor der Achse.
    static func evening(for bed: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let day = calendar.startOfDay(for: bed)
        let six = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) ?? day
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
        return bed < noon ? (calendar.date(byAdding: .day, value: -1, to: six) ?? six) : six
    }

    static func nights(_ nights: [NightFacts], short: Bool, calendar: Calendar = TextLanguage.calendar) -> [BedSpan] {
        let finished = nights.filter { $0.wakeTime != nil }.sorted { $0.bedtime < $1.bedtime }
        return finished.enumerated().map { index, night in
            // Abend am Ort des Zubettgehens; das Ende folgt der echten Dauer, auch wenn man woanders aufwacht.
            let evening = evening(for: night.bedtime, calendar: night.bedCalendar(calendar))
            let wake = night.wakeTime ?? night.bedtime
            let zone = night.wakeZone
            return BedSpan(id: night.bedtime,
                           label: short ? wake.local(.dateTime.weekday(.abbreviated), zone: zone, device: calendar)
                               : wake.local(.dateTime.day().month(.defaultDigits), zone: zone, device: calendar),
                           start: night.bedtime.timeIntervalSince(evening) / 3600,
                           end: wake.timeIntervalSince(evening) / 3600,
                           isLast: index == finished.count - 1,
                           feeling: Double(night.feeling))
        }
    }

    /// „Fr/Sa“: der Abend und der Morgen einer Nacht. Wer nach Mitternacht ins Bett geht, meint trotzdem die Nacht von Freitag auf Samstag.
    static func nightDays(_ night: NightFacts, isNap: Bool = false, calendar: Calendar = TextLanguage.calendar) -> String {
        let wake = night.wakeTime ?? night.bedtime
        let calendar = night.wakeCalendar(calendar)
        let before = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: wake)) ?? wake
        // „Sa.“ und „sam.“ ohne Punkt, sonst stehen drei Zeichen zwischen zwei Buchstaben.
        func short(_ date: Date) -> String {
            var style = Date.FormatStyle.dateTime.weekday(.abbreviated)
            style.timeZone = calendar.timeZone
            let word = date.local(style, device: calendar).replacingOccurrences(of: ".", with: "")
            // Sieben Nächte nebeneinander: „sob/niedz“ und „domingo/segunda“ wären dort abgeschnitten. „nd“ ist die übliche polnische Kürzung.
            return word == "niedz" ? "nd" : String(word.prefix(3))
        }
        // Ein Schläfchen liegt an einem einzigen Tag.
        return isNap ? short(wake) : short(before) + "/" + short(wake)
    }

    /// Je Monat die mittlere Zubettgeh- und Aufstehzeit.
    static func months(_ facts: [NightFacts], calendar device: Calendar = .current) -> [BedSpan] {
        let calendar = AppSprache.calendar(device: device)
        let groups = Dictionary(grouping: facts.filter { $0.wakeTime != nil }) { night in
            calendar.dateInterval(of: .month, for: night.wakeDay(calendar))?.start ?? night.bedtime
        }
        let keys = groups.keys.sorted()
        return keys.map { key in
            let spans = nights(groups[key] ?? [], short: true, calendar: calendar)
            let count = Double(max(spans.count, 1))
            return BedSpan(id: key, label: key.local(.dateTime.month(.abbreviated).year(.twoDigits)),
                           start: spans.map(\.start).reduce(0, +) / count,
                           end: spans.map(\.end).reduce(0, +) / count,
                           isLast: key == keys.last,
                           feeling: SleepMath.averageFeeling(groups[key] ?? []) ?? 0)
        }
    }

    /// Als Sonne im Verlauf (Monat).
    var item: SunItem { SunItem(id: id, feeling: feeling, label: label, detail: "", spoken: spoken, day: id) }

    /// Für VoiceOver: Gefühl, Dauer, von und bis.
    var spoken: String {
        func clock(_ hour: Double) -> String { SleepMath.clockLabel(minutesOfDay: Int((hour * 60).rounded()) + 18 * 60) }
        let mood = feeling > 0 ? Feeling.title(Int(feeling.rounded())) + ", " : ""
        return mood + SleepMath.durationText(length) + ", " + clock(start) + "–" + clock(end)
    }
}

/// Der eine Satz über dem Verlauf. Er sagt nur, was die Einträge hergeben, und nennt nie eine Ursache.
enum TrendStatement: Equatable {
    /// Nach Nächten, die vor Mitternacht begannen, ging es morgens besser; Zahl der verglichenen Nächte.
    case earlyBetter(Int)
    case lateBetter(Int)
    /// Mittlere Zubettgehzeit, auf zehn Minuten gerundet (Minuten ab Mitternacht).
    case typical(Int)
    case tooFew

    /// Unterschied im Gefühl, ab dem der Vergleich etwas sagt.
    static let minimumDifference = 0.5

    /// Vor Mitternacht ins Bett gegangen.
    static func isEarly(_ night: NightFacts, calendar: Calendar = TextLanguage.calendar) -> Bool {
        night.bedtime.timeIntervalSince(BedSpan.evening(for: night.bedtime, calendar: night.bedCalendar(calendar))) < 6 * 3600
    }

    /// Mittleres Gefühl nach Nächten vor und ab Mitternacht; `nil`, wenn der Unterschied nichts sagt.
    static func halves(_ nights: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> (early: Double, late: Double)? {
        let rated = nights.filter { Feeling.range.contains($0.feeling) }
        let early = rated.filter { isEarly($0, calendar: calendar) }
        let late = rated.filter { !isEarly($0, calendar: calendar) }
        guard early.count >= 2, late.count >= 2,
              let a = SleepMath.averageFeeling(early), let b = SleepMath.averageFeeling(late),
              abs(a - b) >= minimumDifference else { return nil }
        return (a, b)
    }

    static func make(_ nights: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> TrendStatement {
        if let sides = halves(nights, calendar: calendar) {
            let count = nights.filter { Feeling.range.contains($0.feeling) }.count
            return sides.early > sides.late ? .earlyBetter(count) : .lateBetter(count)
        }
        if nights.count >= 3, let bed = SleepMath.bedtimeRegularity(nights, calendar: calendar) {
            let minutes = Int((Double(bed.eveningMinutes) / 10).rounded()) * 10 + 18 * 60
            return .typical(minutes % 1440)
        }
        return .tooFew
    }

    var text: String {
        switch self {
        case .earlyBetter: return T("trend.say.early")
        case .lateBetter: return T("trend.say.late")
        case let .typical(minutes): return T("trend.say.typical", SleepMath.clockLabel(minutesOfDay: minutes))
        case .tooFew: return T("trend.say.few")
        }
    }

    /// Nächte im Vergleich; `nil`, wenn der Satz nichts vergleicht.
    var compared: Int? {
        switch self {
        case let .earlyBetter(count), let .lateBetter(count): return count
        default: return nil
        }
    }
}
