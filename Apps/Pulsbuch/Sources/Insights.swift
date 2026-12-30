import Foundation
import PhotoCore

/// Mittelwert mehrerer Messungen. Gerechnet und mit dem Ziel verglichen wird ungerundet, gerundet wird erst für die Anzeige.
struct Average: Equatable, Sendable {
    let exactSystolic: Double
    let exactDiastolic: Double
    /// 0 = zu keiner Messung wurde ein Puls eingetragen.
    let pulse: Int
    let count: Int

    init(exactSystolic: Double, exactDiastolic: Double, pulse: Int, count: Int) {
        self.exactSystolic = exactSystolic
        self.exactDiastolic = exactDiastolic
        self.pulse = pulse
        self.count = count
    }

    init(systolic: Int, diastolic: Int, pulse: Int = 0, count: Int = 1) {
        self.init(exactSystolic: Double(systolic), exactDiastolic: Double(diastolic), pulse: pulse, count: count)
    }

    /// Auf ganze mmHg gerundet, nur für Skalen und Mittel ohne Ziel. Nie mit dem Ziel vergleichen.
    var systolic: Int { Int(exactSystolic.rounded()) }
    var diastolic: Int { Int(exactDiastolic.rounded()) }
    var text: String { shown(nil).text }

    /// So steht das Mittel überall, auf dem Bildschirm und im PDF: in ganzen mmHg. Rundete es auf das Ziel, obwohl es darunter liegt,
    /// steht die Zahl eins tiefer: 134,6 bei „unter 135“ ist 134, nie 135. So widersprechen sich Zahl und Urteil nie.
    func shown(_ target: TargetRange?) -> ShownMean {
        ShownMean(systolic: Self.shown(exactSystolic, below: target?.systolicBelow),
                  diastolic: Self.shown(exactDiastolic, below: target?.diastolicBelow))
    }

    private static func shown(_ exact: Double, below goal: Int?) -> Int {
        let whole = Int(exact.rounded())
        guard let goal, exact < Double(goal) else { return whole }
        return min(whole, goal - 1)
    }
}

/// Die beiden Zahlen eines Mittels genau so, wie sie auf dem Bildschirm und im PDF stehen.
struct ShownMean: Equatable, Sendable {
    let systolic: Int
    let diastolic: Int

    var text: String { "\(systolic)/\(diastolic)" }
}

/// Ergebnis des Vergleichs mit dem eigenen Ziel, je Wert.
struct TargetCheck: Equatable, Sendable {
    var isUpperOver = false
    var isLowerOver = false
    /// Unter dem Ziel ist eine Messung nur, wenn beide Werte darunter liegen.
    var isUnder: Bool { !isUpperOver && !isLowerOver }
}

/// Eigenes Ziel, das der Arzt genannt hat: zwei Obergrenzen (z. B. „unter 135/85“), kein Bereich. Ab Werk leer. Gespeichert je Person (`People`).
struct TargetRange: Equatable, Codable, Sendable {
    var systolicBelow: Int
    var diastolicBelow: Int
    /// `true`: Die Person hat bestätigt, dass ihre Praxis genau diese Zahlen für zu Hause genannt hat. Nur über 135/85 nötig; sonst und
    /// bei früher gespeicherten Zielen leer.
    var forHome: Bool?

    /// Die EINE Regel der App für „unter dem Ziel“: ein Wert ist erst darunter, wenn er kleiner ist als die Zahl vom Arzt.
    /// Strich, Farbe, Satz, Zählung, Bericht und PDF fragen alle hier; nirgends sonst wird mit dem Ziel verglichen.
    func check(systolic: Int, diastolic: Int) -> TargetCheck { check(Average(systolic: systolic, diastolic: diastolic)) }

    /// Dieselbe Regel für ein Mittel, ungerundet: 134,5 liegt unter 135.
    func check(_ mean: Average) -> TargetCheck {
        TargetCheck(isUpperOver: mean.exactSystolic >= Double(systolicBelow), isLowerOver: mean.exactDiastolic >= Double(diastolicBelow))
    }

    func contains(_ reading: ReadingValue) -> Bool { check(systolic: reading.systolic, diastolic: reading.diastolic).isUnder }

    var text: String { T("target.below", numbers) }
    /// „140/90“
    var numbers: String { "\(systolicBelow)/\(diastolicBelow)" }

    /// Ab 135/85 gilt ein Mittel zu Hause als erhöht (`guide.threshold`). Ein höheres Ziel gilt nur, wenn die Person bestätigt, dass es für
    /// zu Hause genannt wurde. Sonst stünde „Im Ziel“ an Werten, die die eigene Anleitung erhöht nennt.
    static let homeLimit = TargetRange(systolicBelow: 135, diastolicBelow: 85)
    var isAboveHomeLimit: Bool { systolicBelow > Self.homeLimit.systolicBelow || diastolicBelow > Self.homeLimit.diastolicBelow }

    /// Höher gilt kein Ziel für zu Hause, auch nicht bestätigt: das höchste, das eine Leitlinie für Messungen zu Hause nennt
    /// (NICE NG136, ab 80 Jahren unter 145/85). Darüber stünde „Im Ziel“ an klar zu hohen Werten.
    static let homeMost = TargetRange(systolicBelow: 145, diastolicBelow: 85)
    /// Über 135/85, aber noch bis 145/85: Hier darf die Person bestätigen, dass die Praxis es für zu Hause genannt hat.
    var canConfirm: Bool { isAboveHomeLimit && systolicBelow <= Self.homeMost.systolicBelow && diastolicBelow <= Self.homeMost.diastolicBelow }

    /// Die EINE Stelle, die entscheidet, ob mit einem Ziel verglichen wird. `nil`: Es bleibt gespeichert, wird aber nicht verglichen
    /// (z. B. „unter 140/90“ aus der Praxis). Eine gespeicherte Bestätigung über 145/85 zählt nicht.
    var compared: TargetRange? { !isAboveHomeLimit || (canConfirm && forHome == true) ? self : nil }

    /// Dasselbe Ziel mit oder ohne die Bestätigung. Sie gibt es nur, wo sie zählt.
    func confirmed(_ isConfirmed: Bool) -> TargetRange {
        TargetRange(systolicBelow: systolicBelow, diastolicBelow: diastolicBelow, forHome: isConfirmed && canConfirm ? true : nil)
    }

    /// Was beim Ziel dazu steht. Bis 135/85 nichts; bestätigt, dass zu Hause trotzdem ab 135/85 als erhöht gilt; sonst, warum nicht
    /// verglichen wird und ob sich das bestätigen lässt.
    var explanation: String? {
        guard isAboveHomeLimit else { return nil }
        if compared != nil { return T("goal.home.raised") }
        return T("goal.practice") + " " + T(canConfirm ? "goal.practice.confirm" : "goal.practice.most")
    }

    /// Frühere Ablage aus der Zeit vor mehreren Personen; wird beim ersten Start übernommen.
    static let legacyKey = "pulsbuch.target"

    static func loadLegacy(_ defaults: UserDefaults) -> TargetRange? {
        guard let data = defaults.data(forKey: legacyKey) else { return nil }
        return try? JSONDecoder().decode(TargetRange.self, from: data)
    }
}

/// Zeitraum für Verlauf und Bericht.
enum Period: String, CaseIterable, Identifiable, Sendable {
    case week, month, quarter, all

    var id: String { rawValue }
    var days: Int? {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 90
        case .all: return nil
        }
    }
    var title: String { T("period.\(rawValue)") }
    /// Gratis: 7 und 30 Tage im Diagramm; 90 Tage und alles mit Premium (Liste, PDF und Tabelle immer vollständig).
    var needsPremiumForChart: Bool { self == .quarter || self == .all }
}

/// Was eine Eingabe noch braucht, bevor sie gespeichert werden kann.
enum EntryCheck: Equatable, Sendable {
    case ok
    case missing
    /// Zahl außerhalb des möglichen Bereichs oder oberer nicht über unterem Wert: „Bitte prüfen“.
    case implausible
}

/// Ein Tag der Messwoche: wie viele Werte morgens und abends eingetragen sind.
struct WeekDay: Equatable, Identifiable, Sendable {
    var day: Date
    var morning: Int
    var evening: Int
    var id: Date { day }
}

/// Ein Tag der Messwoche mit seinen Messungen, früheste zuerst.
struct WeekColumn: Equatable, Identifiable, Sendable {
    var day: Date
    var readings: [ReadingValue]
    var id: Date { day }
}

/// Eine fehlende Messung der Messwoche.
struct WeekGap: Equatable, Sendable {
    var day: Date
    var part: Daypart
}

/// Mittel eines Zeitraums neben dem gleich langen Zeitraum davor.
struct PeriodComparison: Equatable, Sendable {
    var current: Average
    var previous: Average
    /// Damit die Zahlen hier dieselben sind wie im Bericht darüber.
    var target: TargetRange?
    /// Unterschied der gezeigten Zahlen, damit man ihn nachrechnen kann.
    var systolicChange: Int { current.shown(target).systolic - previous.shown(target).systolic }
    var diastolicChange: Int { current.shown(target).diastolic - previous.shown(target).diastolic }
}

enum Insights {
    static let systolicRange = 50...300
    static let diastolicRange = 30...200
    static let pulseRange = 30...250
    static let weightRange = 20.0...400.0

    /// Messwoche der Deutschen Hochdruckliga: 7 Tage, je 2 Werte morgens und abends, mindestens 1 Minute Abstand.
    /// Quelle: hochdruckliga.de, Ausstellung 2026, Poster 3; gleich in der ESC-Leitlinie 2024 (1–2 Minuten, 3 bis 7 Tage).
    static let readingsPerSitting = 2
    static let secondReadingPause: TimeInterval = 60
    /// Danach ist es keine zweite Messung derselben Sitzung mehr.
    static let sittingLength: TimeInterval = 10 * 60

    static func check(systolic: Int?, diastolic: Int?, pulse: Int?) -> EntryCheck {
        guard let systolic, let diastolic else { return .missing }
        guard systolicRange.contains(systolic), diastolicRange.contains(diastolic), systolic > diastolic else { return .implausible }
        // Der Puls ist freiwillig. Steht einer da, muss er möglich sein.
        if let pulse, !pulseRange.contains(pulse) { return .implausible }
        return .ok
    }

    /// Gewicht aus der Eingabe: `nil` = leer, `.failure` = steht da, ist aber nicht brauchbar.
    static func weight(_ text: String) -> Result<Double?, WeightError> {
        let clean = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        if clean.isEmpty { return .success(nil) }
        guard let value = Double(clean), weightRange.contains(value) else { return .failure(WeightError()) }
        return .success(value)
    }

    struct WeightError: Error, Equatable {}

    /// Sehr hoher Wert: nur ein neutraler Hinweis, was zu tun ist. Schwelle 180 oder 110 nach dem Patientenblatt der
    /// Nationalen VersorgungsLeitlinie Hypertonie (leitlinien.de, „Bluthochdruck: Verhalten im Notfall“).
    static func isVeryHigh(systolic: Int, diastolic: Int) -> Bool {
        systolic >= 180 || diastolic >= 110
    }

    static func average(_ readings: [ReadingValue]) -> Average? {
        guard !readings.isEmpty else { return nil }
        func mean(_ values: [Int]) -> Double {
            guard !values.isEmpty else { return 0 }
            return Double(values.reduce(0, +)) / Double(values.count)
        }
        let pulse = mean(readings.filter(\.hasPulse).map(\.pulse))
        return Average(exactSystolic: mean(readings.map(\.systolic)), exactDiastolic: mean(readings.map(\.diastolic)),
                       pulse: Int(pulse.rounded()), count: readings.count)
    }

    /// Erster Tag eines Zeitraums von `days` Tagen, heute eingeschlossen.
    static func start(days: Int, now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: now)) ?? now
    }

    /// Messungen der letzten `days` Tage (heute eingeschlossen). `nil` = alle.
    /// Keine Obergrenze: Nach einem Flug nach Westen liegt die Uhrzeit einer frischen Messung scheinbar in der Zukunft.
    static func within(_ readings: [ReadingValue], days: Int?, now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [ReadingValue] {
        guard let days else { return readings }
        let first = start(days: days, now: now, calendar: calendar)
        return readings.filter { $0.date >= first }
    }

    /// Mittel getrennt nach Tageszeit der Messung.
    static func average(_ readings: [ReadingValue], _ daypart: Daypart) -> Average? {
        average(readings.filter { $0.daypart == daypart })
    }

    /// Dieselbe Zahl von Tagen direkt vor dem Zeitraum (für den Vergleich). `nil` = „Alles“ hat kein Davor.
    static func comparison(_ readings: [ReadingValue], days: Int?, daypart: Daypart? = nil, target: TargetRange? = nil,
                           now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> PeriodComparison? {
        guard let days else { return nil }
        let end = start(days: days, now: now, calendar: calendar)
        guard let begin = calendar.date(byAdding: .day, value: -days, to: end) else { return nil }
        let matching = readings.filter { daypart == nil || $0.daypart == daypart }
        guard let current = average(matching.filter { $0.date >= end }),
              let previous = average(matching.filter { $0.date >= begin && $0.date < end }) else { return nil }
        return PeriodComparison(current: current, previous: previous, target: target)
    }

    /// „+4“, „−3“ (echtes Minuszeichen) oder „±0“.
    static func signed(_ value: Int) -> String {
        if value == 0 { return "±0" }
        return value > 0 ? "+\(value)" : "−\(-value)"
    }

    /// Die neueste Tageszeit, in der gemessen wurde, mit allen ihren Messungen.
    struct Sitting: Equatable, Sendable {
        let part: Daypart
        let readings: [ReadingValue]
        let mean: Average
        /// Zeitpunkt der letzten Messung.
        let date: Date
    }

    static func newestSitting(_ readings: [ReadingValue], calendar: Calendar = TextLanguage.calendar) -> Sitting? {
        // Nach einem Flug nach Westen steht die neueste Messung auf der Uhr vor der davor: Es zählt der echte Zeitpunkt.
        guard let last = readings.max(by: { $0.instant < $1.instant }) else { return nil }
        let same = readings.filter { $0.daypart == last.daypart && calendar.isDate($0.date, inSameDayAs: last.date) }
        guard let mean = average(same) else { return nil }
        return Sitting(part: last.daypart, readings: same.sorted { $0.instant < $1.instant }, mean: mean, date: last.date)
    }

    /// So lange nach einem sehr hohen Wert gilt eine weitere Messung noch nicht als die Wiederholung nach etwa 30 Minuten.
    static let repeatAfter: TimeInterval = 20 * 60

    /// Ein sehr hoher Wert, auf den noch keine Wiederholung nach der Ruhezeit folgte. Geprüft wird jede einzelne Messung, nie das Mittel;
    /// eine zweite gleich danach ändert nichts. Solange gibt es kein Urteil „Im Ziel“ und keine Pause von einer Minute. Wie lange der
    /// Hinweis selbst steht, regelt `VeryHighNotes`: bis er geschlossen wird.
    static func veryHigh(_ readings: [ReadingValue], now: Date = AppClock.now) -> ReadingValue? {
        guard let last = readings.map(\.instant).max(), now.timeIntervalSince(last) < 24 * 3600 else { return nil }
        return readings.filter { last.timeIntervalSince($0.instant) < repeatAfter && isVeryHigh(systolic: $0.systolic, diastolic: $0.diastolic) }
            .max { $0.instant < $1.instant }
    }

    /// Fehlt hier eine Messung, die noch kommen kann? Sonst wurde sie ausgelassen.
    static func isOpen(_ part: Daypart, on day: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        if calendar.isDate(day, inSameDayAs: now) { return part != .morning || calendar.component(.hour, from: now) < 12 }
        return day > now
    }

    /// Die letzten sieben Tage, ältester zuerst.
    static func week(_ readings: [ReadingValue], now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [WeekDay] {
        let first = start(days: 7, now: now, calendar: calendar)
        return (0..<7).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: first) else { return nil }
            let that = readings.filter { calendar.isDate($0.date, inSameDayAs: day) }
            return WeekDay(day: day, morning: that.filter { $0.daypart == .morning }.count,
                           evening: that.filter { $0.daypart == .evening }.count)
        }
    }

    /// Die letzten sieben Tage mit allen Messungen, ältester Tag zuerst.
    static func weekColumns(_ readings: [ReadingValue], now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [WeekColumn] {
        week(readings, now: now, calendar: calendar).map { item in
            let that = readings.filter { calendar.isDate($0.date, inSameDayAs: item.day) }
            return WeekColumn(day: item.day, readings: that.sorted { $0.date < $1.date })
        }
    }

    /// Die ersten sieben Tage, bevor es eine Messung gibt: heute und die sechs danach.
    static func firstWeek(now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [WeekColumn] {
        let first = calendar.startOfDay(for: now)
        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: first).map { WeekColumn(day: $0, readings: []) }
        }
    }

    /// Die erste Messwoche, vom Tag der ersten Messung an sieben Tage, nur morgens und abends. Vor der ersten Messung beginnt sie heute.
    /// `nil` = Sie ist vorbei, dann gelten die letzten sieben Tage.
    static func firstWeekColumns(_ readings: [ReadingValue], now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [WeekColumn]? {
        let start = min(readings.map(\.date).min() ?? now, now)
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: now)).day ?? 0
        guard days < 7 else { return nil }
        let counted = readings.filter { $0.daypart == .morning || $0.daypart == .evening }.sorted { $0.date < $1.date }
        return firstWeek(now: start, calendar: calendar).map { column in
            WeekColumn(day: column.day, readings: counted.filter { calendar.isDate($0.date, inSameDayAs: column.day) })
        }
    }

    /// Die laufende Messwoche auf „Heute“, nur morgens und abends. Sie beginnt mit der ersten Messung, auch neu nach sieben
    /// Tagen ohne eine; was noch kommt, ist offen. `nil` = Sie ist vorbei, dann gelten die letzten sieben Tage (`weekColumns`).
    static func measuringWeek(_ readings: [ReadingValue], now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [WeekColumn]? {
        let counted = readings.filter { $0.daypart == .morning || $0.daypart == .evening }.sorted { $0.date < $1.date }
        func days(_ from: Date, _ to: Date) -> Int {
            calendar.dateComponents([.day], from: calendar.startOfDay(for: from), to: calendar.startOfDay(for: to)).day ?? 0
        }
        var current: [ReadingValue] = []
        for item in counted {
            if let last = current.last, days(last.date, item.date) >= 7 { current.removeAll() }
            current.append(item)
        }
        if let last = current.last, days(last.date, now) >= 7 { current.removeAll() }
        return firstWeekColumns(current, now: now, calendar: calendar)
    }

    /// Letzter Tag einer vollen Messwoche (sieben Tage am Stück morgens und abends gemessen): heute, sonst gestern. `nil` = nicht voll.
    static func fullWeekEnd(_ readings: [ReadingValue], now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        [0, 1].compactMap { calendar.date(byAdding: .day, value: -$0, to: now) }.first { end in
            week(readings, now: end, calendar: calendar).allSatisfy { $0.morning > 0 && $0.evening > 0 }
        }
    }

    static func hasFullWeek(_ readings: [ReadingValue], now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        fullWeekEnd(readings, now: now, calendar: calendar) != nil
    }

    /// Zwei Messungen morgens und zwei abends an sieben Tagen.
    static let weekGoal = 7 * 2 * readingsPerSitting

    /// Wie viele dieser 28 Messungen da sind. Mehr als zwei je Tageszeit zählen nicht doppelt.
    static func weekCount(_ columns: [WeekColumn]) -> Int {
        var count = 0
        for day in columns {
            for part in [Daypart.morning, .evening] {
                count += min(day.readings.filter { $0.daypart == part }.count, readingsPerSitting)
            }
        }
        return count
    }

    /// Was zu den 28 Messungen noch fehlt, in der Reihenfolge der Woche: Tag und Tageszeit, je fehlender Messung einmal.
    static func missing(_ columns: [WeekColumn]) -> [WeekGap] {
        columns.flatMap { day in
            [Daypart.morning, .evening].flatMap { part -> [WeekGap] in
                let found = day.readings.filter { $0.daypart == part }.count
                return Array(repeating: WeekGap(day: day.day, part: part), count: max(readingsPerSitting - found, 0))
            }
        }
    }

    /// Messungen unter dem eigenen Ziel, als Anzahl.
    static func countInTarget(_ readings: [ReadingValue], target: TargetRange) -> Int { readings.filter(target.contains).count }

    /// Wie viele Messungen nicht unter dem Ziel liegen, wenn das Mittel allein es nicht sagt: weil es selbst darunter liegt, oder weil
    /// nicht alle Messungen darüber sind. 0 = Das Mittel und jede Messung sagen dasselbe. Morgens und abends dieselbe Regel.
    static func hiddenByMean(_ readings: [ReadingValue], mean: Average, target: TargetRange) -> Int {
        let missed = readings.count - countInTarget(readings, target: target)
        return missed == readings.count && !target.check(mean).isUnder ? 0 : missed
    }

    /// Alle Messungen eines Tages, früheste zuerst, nach Tageszeit zusammengefasst.
    static func dayparts(_ readings: [ReadingValue]) -> [(part: Daypart, readings: [ReadingValue])] {
        [Daypart.night, .morning, .daytime, .evening].compactMap { part in
            let found = readings.filter { $0.daypart == part }.sorted { $0.date < $1.date }
            guard !found.isEmpty else { return nil }
            return (part: part, readings: found)
        }
    }

    /// Mittel je Tag für die letzten `days` Tage, ältester zuerst; `nil` = an dem Tag nicht gemessen.
    static func dailyAverages(_ readings: [ReadingValue], days: Int, now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [Average?] {
        let first = start(days: days, now: now, calendar: calendar)
        let grouped = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        return (0..<days).map { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: first) else { return nil }
            return average(grouped[calendar.startOfDay(for: day)] ?? [])
        }
    }

    /// Die Tage eines Zeitraums für das Diagramm: erster Tag und Anzahl. Liegt eine Messung nach einer Reise scheinbar in der Zukunft,
    /// gehört ihr Tag dazu. „Alles“ beginnt mit der ersten Messung.
    static func chartDays(_ readings: [ReadingValue], period: Period, now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> (first: Date, count: Int) {
        let today = calendar.startOfDay(for: now)
        let dates = readings.map(\.date)
        let first = period.days.map { start(days: $0, now: now, calendar: calendar) } ?? min(calendar.startOfDay(for: dates.min() ?? now), today)
        let last = max(today, calendar.startOfDay(for: dates.max() ?? now))
        return (first, max((calendar.dateComponents([.day], from: first, to: last).day ?? 0) + 1, 1))
    }

    /// Das Mittel EINER Tageszeit je Tag, ältester Tag zuerst; `nil` = nicht gemessen. Bericht und PDF zeichnen daraus denselben Strich.
    static func dailyMeans(_ readings: [ReadingValue], _ part: Daypart, first: Date, count: Int, calendar: Calendar = TextLanguage.calendar) -> [Average?] {
        let grouped = Dictionary(grouping: readings.filter { $0.daypart == part }) { calendar.startOfDay(for: $0.date) }
        return (0..<count).map { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: first)) else { return nil }
            return average(grouped[calendar.startOfDay(for: day)] ?? [])
        }
    }

    static func hasVeryHigh(_ readings: [ReadingValue]) -> Bool {
        readings.contains { isVeryHigh(systolic: $0.systolic, diastolic: $0.diastolic) }
    }

    /// Ist eine Tageszeit im Ziel? Ihr Mittel liegt darunter, und keine einzelne Messung war sehr hoch: 182/84, 110/70, 110/70 ist es nicht.
    static func isInTarget(_ sitting: [ReadingValue], target: TargetRange) -> Bool {
        guard let mean = average(sitting) else { return false }
        return target.check(mean).isUnder && !hasVeryHigh(sitting)
    }

    /// Das Urteil über die neueste Tageszeit. `nil` = keines: Das Mittel läge im Ziel, aber eine Messung darin war sehr hoch.
    static func verdict(_ sitting: Sitting, target: TargetRange) -> Bool? {
        guard target.check(sitting.mean).isUnder else { return false }
        return hasVeryHigh(sitting.readings) ? nil : true
    }

    /// Gibt es eine Tageszeit, deren Mittel im Ziel läge, die wegen einer sehr hohen Messung aber nicht zählt? Dann steht ein Satz dabei,
    /// sonst widersprächen sich Bild und Zählung.
    static func hidesVeryHigh(_ readings: [ReadingValue], target: TargetRange?, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let target, hasVeryHigh(readings) else { return false }
        return Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }.values.contains { day in
            dayparts(day).contains { part in
                hasVeryHigh(part.readings) && (average(part.readings).map { target.check($0).isUnder } ?? false)
            }
        }
    }

    /// An wie vielen Tagen diese Tageszeit im Ziel lag, von wie vielen gemessenen. Verglichen wird ungerundet, wie überall.
    static func daysInTarget(_ readings: [ReadingValue], _ part: Daypart, target: TargetRange, calendar: Calendar = TextLanguage.calendar) -> (hits: Int, days: Int) {
        let grouped = Dictionary(grouping: readings.filter { $0.daypart == part }) { calendar.startOfDay(for: $0.date) }
        return (grouped.values.filter { isInTarget($0, target: target) }.count, grouped.count)
    }

    /// „20 von 28 Tagen im Ziel“. Auf dem Bildschirm in zwei Zeilen, im PDF in einer.
    static func daysText(_ found: (hits: Int, days: Int)) -> String {
        T("report.days.\(Plural(found.days).rawValue)", found.hits, found.days)
    }

    /// Ab wann die zweite Messung derselben Sitzung möglich ist. `nil`, wenn keine offen ist. Echte Zeitpunkte, keine Ortszeit.
    static func secondReadingDue(dates: [Date], now: Date = AppClock.now) -> Date? {
        guard let last = dates.max(), now >= last.addingTimeInterval(-60), now < last.addingTimeInterval(sittingLength) else { return nil }
        let sitting = dates.filter { last.timeIntervalSince($0) < sittingLength }
        guard sitting.count < readingsPerSitting else { return nil }
        return last.addingTimeInterval(secondReadingPause)
    }

    /// Anteil der Messungen im eigenen Ziel (0…1), `nil` ohne Ziel oder ohne Messungen.
    static func shareInTarget(_ readings: [ReadingValue], target: TargetRange?) -> Double? {
        guard let target, !readings.isEmpty else { return nil }
        return Double(countInTarget(readings, target: target)) / Double(readings.count)
    }

    /// Anteil in ganzen Prozent. 100 heißt alle und 0 heißt keine: 249 von 250 sind 99.
    static func percent(_ hits: Int, of count: Int) -> Int {
        guard count > 0, hits > 0 else { return 0 }
        guard hits < count else { return 100 }
        return min(max(Int((Double(hits) / Double(count) * 100).rounded()), 1), 99)
    }

    /// Stichworte, Gewicht und Notiz in einer Zeile.
    static func details(_ reading: ReadingValue) -> String { line(reading, ReadingTag.allCases) }

    /// Nur, was an dieser Messung besonders war. Arm und Haltung bleiben meist gleich und stehen in der Messung selbst.
    static func remarks(_ reading: ReadingValue) -> String { line(reading, ReadingTag.circumstances) }

    private static func line(_ reading: ReadingValue, _ shown: [ReadingTag]) -> String {
        var parts = shown.filter(reading.tags.contains).map(\.title)
        if let weight = reading.weightKg { parts.append("\(weight.oneDecimal)\u{00A0}kg") }
        if !reading.note.isEmpty { parts.append(reading.note) }
        return parts.joined(separator: " · ")
    }

    // MARK: Tabelle

    /// Messungen einer Person für die Tabelle.
    struct ExportGroup {
        var name: String
        var readings: [ReadingValue]
    }

    /// Tabelle zum Teilen (CSV mit Semikolon, Datum ISO). Bei mehreren Personen steht der Name in der ersten Spalte.
    static func csv(_ groups: [ExportGroup], calendar: Calendar = TextLanguage.calendar) -> String {
        let withName = groups.count > 1
        // ISO heißt gregorianisch, gleich welchen Kalender das iPhone führt.
        let own = LanguageChoice.calendar(device: calendar)
        let day = formatter("yyyy-MM-dd", own)
        let time = formatter("HH:mm", own)
        var lines = [(withName ? T("report.name") + ";" : "") + T("csv.header")]
        for group in groups {
            for r in group.readings.sorted(by: { $0.date < $1.date }) {
                let tags = ReadingTag.allCases.filter(r.tags.contains).map(\.title).joined(separator: ", ")
                var cells = [day.string(from: r.date), time.string(from: r.date), "\(r.systolic)", "\(r.diastolic)",
                             r.hasPulse ? "\(r.pulse)" : "", r.weightKg?.oneDecimal ?? "", field(tags), field(r.note)]
                if withName { cells.insert(field(group.name), at: 0) }
                lines.append(cells.joined(separator: ";"))
            }
        }
        // Kennung am Anfang: Ohne sie zeigt Excel Umlaute falsch an.
        return "\u{FEFF}" + lines.joined(separator: "\n") + "\n"
    }

    /// Freier Text für eine Tabellenzelle: Trennzeichen und Umbrüche in Anführungszeichen; Text, der wie eine Formel beginnt,
    /// bekommt ein Hochkomma davor, damit Tabellenprogramme ihn nicht ausrechnen.
    static func field(_ text: String) -> String {
        var value = text
        if let first = value.first, "=+-@\t\r".contains(first) { value = "'" + value }
        guard value.contains(where: { $0 == ";" || $0 == "\"" || $0.isNewline }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    private static func formatter(_ format: String, _ calendar: Calendar) -> DateFormatter {
        let result = DateFormatter()
        result.calendar = calendar
        result.locale = Locale(identifier: "en_US_POSIX")
        result.timeZone = calendar.timeZone
        result.dateFormat = format
        return result
    }
}
