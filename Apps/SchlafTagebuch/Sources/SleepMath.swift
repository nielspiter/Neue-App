import Foundation
import PhotoCore

/// Rechnungen für Tagebuch und Verlauf. Die App misst nichts: alles beruht auf den Einträgen und auf Start und Stopp der Nacht.
enum SleepMath {
    /// Zeit von „Bettzeit merken“ bis zum Aufstehen, abzüglich der geschätzten Einschlafdauer. Nie negativ.
    static func sleepDuration(bed: Date, wake: Date, latencyMinutes: Int = 0) -> TimeInterval {
        max(0, wake.timeIntervalSince(bed) - Double(latencyMinutes) * 60)
    }

    /// Uhrzeit als Minuten ab 18:00 (Zubettgehzeiten nach Mitternacht zählen weiter, z. B. 00:30 = 390).
    static func minutesAfterEvening(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        let fromSix = minutes - 18 * 60
        return fromSix >= 0 ? fromSix : fromSix + 24 * 60
    }

    /// Uhrzeit als Minuten ab Mitternacht (für Aufstehzeiten).
    static func minutesOfDay(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// Mittelwert und Streuung (Standardabweichung, gerundet) einer Reihe von Minutenwerten.
    static func meanAndSpread(_ values: [Int]) -> (mean: Int, spread: Int)? {
        guard !values.isEmpty else { return nil }
        let mean = Double(values.reduce(0, +)) / Double(values.count)
        let variance = values.reduce(0.0) { $0 + pow(Double($1) - mean, 2) } / Double(values.count)
        return (Int(mean.rounded()), Int(variance.squareRoot().rounded()))
    }

    /// Mittel und Streuung von Uhrzeiten (Minuten ab Mitternacht) auf dem Zifferblatt: 17:50 und 18:10 ergeben 18:00,
    /// 23:50 und 0:10 ergeben 0:00. Egal, um welche Uhrzeit jemand schlafen geht, es gibt keine Bruchstelle.
    static func meanClock(_ minutes: [Int]) -> (mean: Int, spread: Int)? {
        guard !minutes.isEmpty else { return nil }
        let angles = minutes.map { Double($0) / 1440 * 2 * Double.pi }
        let x = angles.reduce(0.0) { $0 + cos($1) }
        let y = angles.reduce(0.0) { $0 + sin($1) }
        let middle = Int((atan2(y, x) / (2 * Double.pi) * 1440).rounded())
        // Abstände zur Mitte, höchstens zwölf Stunden in jede Richtung, dann wie gewohnt mitteln.
        let distances = minutes.map { value -> Int in
            let turn = (((value - middle) % 1440) + 1440) % 1440
            return turn > 720 ? turn - 1440 : turn
        }
        guard let result = meanAndSpread(distances) else { return nil }
        return ((((middle + result.mean) % 1440) + 1440) % 1440, result.spread)
    }

    /// Durchschnittliche Zubettgehzeit (Minuten ab 18:00) mit Streuung in Minuten.
    static func bedtimeRegularity(_ nights: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> (eveningMinutes: Int, spread: Int)? {
        guard let result = meanClock(nights.map { minutesOfDay($0.bedtime, calendar: $0.bedCalendar(calendar)) }) else { return nil }
        return ((result.mean - 18 * 60 + 1440) % 1440, result.spread)
    }

    /// Mittleres Gefühl der Nächte mit Eintrag.
    static func averageFeeling(_ nights: [NightFacts]) -> Double? {
        let values = nights.map(\.feeling).filter { (1...5).contains($0) }
        guard !values.isEmpty else { return nil }
        return Double(values.reduce(0, +)) / Double(values.count)
    }

    /// Nächte, in denen Aufstehzeit und Einschlafdauer eingetragen sind. Nur sie zählen für die Schlafzeit.
    static func nightsWithDuration(_ nights: [NightFacts]) -> Int { nights.filter { $0.duration != nil }.count }

    /// Mittlere Schlafzeit der Nächte mit Angabe zum Einschlafen.
    static func averageDuration(_ nights: [NightFacts]) -> TimeInterval? {
        let values = nights.compactMap(\.duration)
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    /// Mittlere Zeit im Bett (von „Bettzeit merken“ bis zum Aufstehen, ohne Abzug).
    static func averageInBed(_ nights: [NightFacts]) -> TimeInterval? {
        let values = nights.compactMap(\.inBed)
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    struct NoteComparison: Equatable {
        let note: EveningNote
        let withNote: Double
        let withoutNote: Double
        let nightsWith: Int
        let nightsWithout: Int
    }

    /// Gefühl in Nächten mit und ohne Notiz. Erst ab je zwei Nächten, sonst sagt der Vergleich nichts.
    static func compare(_ nights: [NightFacts], note: EveningNote, minimum: Int = 2) -> NoteComparison? {
        let rated = nights.filter { (1...5).contains($0.feeling) }
        let with = rated.filter { $0.notes.contains(note) }
        let without = rated.filter { !$0.notes.contains(note) }
        guard with.count >= minimum, without.count >= minimum,
              let a = averageFeeling(with), let b = averageFeeling(without) else { return nil }
        return NoteComparison(note: note, withNote: a, withoutNote: b, nightsWith: with.count, nightsWithout: without.count)
    }

    /// So viele bewertete Nächte fehlen mindestens noch, bis ein Vergleich möglich ist: je zwei mit und ohne Notiz.
    static func nightsUntilComparison(_ nights: [NightFacts]) -> Int {
        let rated = nights.filter { (1...5).contains($0.feeling) }.count
        return max(0, 4 - rated)
    }

    /// Alle Vergleiche, größter Unterschied zuerst.
    static func comparisons(_ nights: [NightFacts]) -> [NoteComparison] {
        EveningNote.ordered(nights.reduce(into: []) { $0.formUnion($1.notes) }).compactMap { compare(nights, note: $0) }
            .sorted { abs($0.withNote - $0.withoutNote) > abs($1.withNote - $1.withoutNote) }
    }

    /// Nächte in Folge mit Eintrag bis heute (eine Nacht gehört zum Tag, an dem man aufsteht).
    static func streak(_ wakeDates: [Date], today: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let days = Set(wakeDates.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: today)
        if !days.contains(day) { day = calendar.date(byAdding: .day, value: -1, to: day) ?? day }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    /// „7 h 42“.
    static func durationText(_ seconds: TimeInterval) -> String {
        let minutes = Int((seconds / 60).rounded())
        return T("duration.hm", minutes / 60, minutes % 60)
    }

    /// Uhrzeit so, wie sie der Nutzer schreibt: „07:00“ oder „7:00 AM“.
    static func clockLabel(minutesOfDay: Int, calendar: Calendar = TextLanguage.calendar) -> String {
        let m = ((minutesOfDay % 1440) + 1440) % 1440
        guard let date = AppSprache.calendar(device: calendar).date(from: DateComponents(year: 2026, month: 1, day: 15, hour: m / 60, minute: m % 60)) else {
            return clockText(minutesOfDay: m)
        }
        return date.local(date: .omitted, time: .shortened)
    }

    /// Minuten ab 18:00 als Uhrzeit, z. B. 327 → „23:27“.
    static func clockText(eveningMinutes: Int) -> String {
        clockText(minutesOfDay: (eveningMinutes + 18 * 60) % (24 * 60))
    }

    static func clockText(minutesOfDay: Int) -> String {
        let m = ((minutesOfDay % 1440) + 1440) % 1440
        return String(format: "%02d:%02d", m / 60, m % 60)
    }
}

/// Plan des sanften Weckers: Im Fenster vor der Weckzeit wird der Ton langsam lauter, ab der Weckzeit ist er voll laut.
enum AlarmPlan {
    /// Nächster Zeitpunkt mit dieser Uhrzeit nach `now` (heute, sonst morgen).
    static func nextAlarm(hour: Int, minute: Int, after now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        // Erst der Tag, dann die Uhrzeit: Sonst verschiebt eine Uhrzeit, die es am Tag der Zeitumstellung nicht gibt, auch den Folgetag.
        func time(on day: Date) -> Date? {
            var parts = calendar.dateComponents([.year, .month, .day], from: day)
            parts.hour = hour
            parts.minute = minute
            parts.second = 0
            return calendar.date(from: parts)
        }
        if let today = time(on: now), today > now { return today }
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now.addingTimeInterval(86_400)
        return time(on: tomorrow) ?? tomorrow
    }

    /// Letzter Zeitpunkt mit dieser Uhrzeit vor `moment` (derselbe Tag, sonst der davor).
    static func lastTime(hour: Int, minute: Int, before moment: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        func time(daysBack: Int) -> Date? {
            guard let day = calendar.date(byAdding: .day, value: -daysBack, to: calendar.startOfDay(for: moment)) else { return nil }
            var parts = calendar.dateComponents([.year, .month, .day], from: day)
            parts.hour = hour
            parts.minute = minute
            parts.second = 0
            return calendar.date(from: parts)
        }
        if let today = time(daysBack: 0), today < moment { return today }
        return time(daysBack: 1) ?? moment.addingTimeInterval(-8 * 3600)
    }

    /// Diese Uhrzeit so nah wie möglich an `suggestion`, nach `bed` und nicht nach `now`; `nil`, wenn es keine solche gibt.
    static func nearest(hour: Int, minute: Int, to suggestion: Date, after bed: Date?, now: Date, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let start = calendar.startOfDay(for: suggestion)
        let times = [-1, 0, 1].compactMap { back -> Date? in
            guard let day = calendar.date(byAdding: .day, value: back, to: start) else { return nil }
            var parts = calendar.dateComponents([.year, .month, .day], from: day)
            parts.hour = hour
            parts.minute = minute
            return calendar.date(from: parts)
        }
        return times.filter { $0 <= now && (bed == nil || $0 > bed!) }
            .min { abs($0.timeIntervalSince(suggestion)) < abs($1.timeIntervalSince(suggestion)) }
    }

    /// Ende des Schlummerns: jetzt plus Schlummerzeit, aber nie vor der gestellten Weckzeit. Wer um 6:42 im leisen Vorlauf
    /// tippt, wird also um 7:00 voll geweckt und nicht schon um 6:51.
    static func snoozeEnd(now: Date, minutes: Int, alarm: Date?) -> Date {
        let next = now.addingTimeInterval(Double(minutes) * 60)
        return alarm.map { max(next, $0) } ?? next
    }

    /// Anlauf nach dem Schlummern: höchstens zwei Minuten; ohne sanftes Fenster gar keiner, dann klingelt es genau zur neuen Zeit.
    static func snoozeWindow(minutes: Int, window: Int) -> Int { window > 0 ? min(2, max(0, minutes)) : 0 }

    /// Längste Zeit, die der Wecker am Stück klingelt.
    static let ringMinutes = 30

    static func silentAfter(alarm: Date) -> Date { alarm.addingTimeInterval(Double(ringMinutes) * 60) }

    /// Wer sich erst kurz vor der Weckzeit hinlegt, soll nicht sofort geweckt werden: Das sanfte Fenster nimmt dann
    /// höchstens die Hälfte der verbleibenden Zeit ein.
    static func effectiveWindow(_ window: Int, alarm: Date, now: Date) -> Int {
        let left = Int(alarm.timeIntervalSince(now) / 60)
        return max(0, min(window, left / 2))
    }

    /// Anteil des Anstiegs, der schon erklungen ist (0…1).
    static func progress(at now: Date, alarm: Date, windowMinutes: Int) -> Double {
        let start = windowStart(alarm: alarm, windowMinutes: windowMinutes)
        if now >= alarm { return 1 }
        guard windowMinutes > 0, now > start else { return 0 }
        return now.timeIntervalSince(start) / alarm.timeIntervalSince(start)
    }

    static func windowStart(alarm: Date, windowMinutes: Int) -> Date {
        alarm.addingTimeInterval(-Double(max(0, windowMinutes)) * 60)
    }

    /// Lautstärke 0…1 zum Zeitpunkt `now`: vor dem Fenster still, im Fenster von leise (0,05) bis voll, danach voll.
    static func volume(at now: Date, alarm: Date, windowMinutes: Int) -> Float {
        let start = windowStart(alarm: alarm, windowMinutes: windowMinutes)
        if now < start { return 0 }
        if now >= alarm || windowMinutes <= 0 { return 1 }
        let share = now.timeIntervalSince(start) / alarm.timeIntervalSince(start)
        return Float(0.05 + 0.95 * min(1, max(0, share)))
    }

    /// Klingelt der Wecker zu diesem Zeitpunkt (Fenster begonnen)?
    static func isRinging(at now: Date, alarm: Date, windowMinutes: Int) -> Bool {
        now >= windowStart(alarm: alarm, windowMinutes: windowMinutes)
    }
}

extension AlarmPlan {
    /// Ab 30 Minuten vor dem ersten leisen Ton steht „Ich bin wach“ auch auf dem matten Bildschirm.
    static func isNearlyMorning(at now: Date, alarm: Date, windowMinutes: Int) -> Bool {
        now >= windowStart(alarm: alarm, windowMinutes: windowMinutes).addingTimeInterval(-30 * 60)
    }

    /// Der Ton wird noch lauter; ab der Weckzeit ist er voll laut.
    static func isRising(at now: Date, alarm: Date, windowMinutes: Int) -> Bool {
        now < alarm && isRinging(at: now, alarm: alarm, windowMinutes: windowMinutes)
    }
}

/// Rechnung des sanften Anstiegs am Griff: gerade Minuten von 0 bis 40.
enum WindowScale {
    static let step = 2

    /// Fenster, wenn der Griff bei `share` steht (0 = ganz links, 1 = Weckzeit).
    static func window(atShare share: Double) -> Int {
        let steps = Double(AlarmSettings.maxWindow / step)
        return Int(((1 - min(1, max(0, share))) * steps).rounded()) * step
    }
}

/// Was mit einer Nacht geschieht, die beim Öffnen der App noch offen ist (App oder iPhone wurde nachts neu gestartet).
enum NightRecovery: Equatable {
    /// Weiter mit dem Nachtbildschirm.
    case resume(NightState)
    /// Nacht abschließen und nach dem Gefühl fragen. `isGuess`: Niemand hat „Aufstehen“ getippt, die Zeit ist nur ein Vorschlag, und
    /// die Nacht zählt erst, wenn sie bestätigt ist.
    case finish(wake: Date, isGuess: Bool = false)

    /// Kurz nach der Weckzeit = jetzt aufgestanden, viel später = Weckzeit als bester Anhalt.
    static func wakeTime(now: Date, alarm: Date) -> Date { now.timeIntervalSince(alarm) < 3 * 3600 ? now : alarm }

    /// Aufgestanden getippt. Liegt die Weckzeit Stunden zurück (App stand noch offen), ist der Tipp kein Beleg für die Uhrzeit: Dann ist sie
    /// ein Vorschlag wie nach einem Neustart.
    static func gotUp(bedtime: Date, alarm: Date?, tapped: Date) -> (wake: Date, isGuess: Bool) {
        if let alarm {
            let wake = wakeTime(now: tapped, alarm: alarm)
            return (max(wake, bedtime), wake != tapped)
        }
        guard tapped.timeIntervalSince(bedtime) >= 14 * 3600 else { return (tapped, false) }
        return (bedtime.addingTimeInterval(8 * 3600), true)
    }

    /// Wecker gestellt, „Bettzeit merken“ nie getippt: weiter bis zur Weckzeit oder den Morgen öffnen. `nil` = nicht dieser Fall.
    static func decide(set state: NightState?, now: Date = .now) -> NightRecovery? {
        guard let state, state.isOnlySet, let alarm = state.alarm else { return nil }
        if let stopped = state.stoppedAt { return .finish(wake: stopped) }
        return now < alarm ? .resume(state) : .finish(wake: wakeTime(now: now, alarm: alarm), isGuess: true)
    }

    static func decide(bedtime: Date, storedAlarm: Date?, state: NightState?, now: Date = .now) -> NightRecovery {
        if let stopped = state?.stoppedAt { return .finish(wake: max(stopped, bedtime)) }
        let alarm = state?.alarm ?? storedAlarm
        if let alarm {
            if now < alarm {
                var night = state ?? NightState(startedAt: bedtime, alarm: alarm, window: 0)
                night.startedAt = bedtime
                return .resume(night)
            }
            return .finish(wake: wakeTime(now: now, alarm: alarm), isGuess: true)
        }
        if now.timeIntervalSince(bedtime) < 14 * 3600 {
            return .resume(NightState(startedAt: bedtime, alarm: nil, window: 0))
        }
        return .finish(wake: bedtime.addingTimeInterval(8 * 3600), isGuess: true)
    }
}
