import Foundation

/// Einstellungen des Tagebuchs (Zahnrad oben rechts). Liegen nur auf dem iPhone (`UserDefaults` über `@AppStorage`).
/// Vorlage: MacroFactor „Ernährungstagebuch“ (Zeitleistenoptionen, „Keine Überschreitungen“).
/// Das Tagebuch öffnet auf heute, auch wenn die App über Mitternacht offen blieb (Durchklick 4.12.: Heute zeigte den 4.12.,
/// das Tagebuch noch den 27.11.). Nur wenn sich der Kalendertag geändert hat, springt es auf heute; wer am selben Tag
/// in einem früheren Tag blättert, bleibt dort.
enum DiaryDayRollover {
    static func shouldJump(openedToday: Date, now: Date, calendar: Calendar = .current) -> Bool {
        !calendar.isDate(openedToday, inSameDayAs: now)
    }
}

enum DiaryPrefs {
    static let viewKey = "gain.diary.view"
    static let startHourKey = "gain.diary.startHour"
    static let endHourKey = "gain.diary.endHour"
    static let timestampsKey = "gain.diary.timestamps"
    static let hourSumsKey = "gain.diary.hourSums"
    static let noNegativeKey = "gain.diary.noNegative"

    /// Ansicht: nach Tagen gruppierte Liste (Standard) oder Zeitleiste nach Stunden.
    static let meals = "meals"
    static let timeline = "timeline"

    static let defaultStartHour = 6
    static let defaultEndHour = 23
}

/// Zeitleiste nach Stunden: welche Stunden gezeigt werden und welche Einträge in welche Stunde fallen.
enum DiaryTimeline {
    /// Stundenbereich aus den Einstellungen, auf 0–23 begrenzt; vertauschte Enden werden getauscht.
    static func clampedRange(start: Int, end: Int) -> ClosedRange<Int> {
        let s = min(max(start, 0), 23)
        let e = min(max(end, 0), 23)
        return s <= e ? s...e : e...s
    }

    /// Gezeigte Stunden: der eingestellte Bereich und zusätzlich jede Stunde mit einem Eintrag (nichts verschwindet,
    /// nur weil es um 2 Uhr nachts gegessen wurde).
    static func hours(range: ClosedRange<Int>, entryHours: [Int]) -> [Int] {
        Array(Set(range).union(entryHours.filter { (0...23).contains($0) })).sorted()
    }

    /// Stunde → Positionen der Einträge in `dates`, in der Reihenfolge der Liste.
    static func buckets(dates: [Date], calendar: Calendar = .current) -> [Int: [Int]] {
        var out: [Int: [Int]] = [:]
        for (index, date) in dates.enumerated() {
            out[calendar.component(.hour, from: date), default: []].append(index)
        }
        return out
    }

    /// Zeitpunkt „Tag um Stunde:00“ für das „+“ einer Stunde.
    static func date(on day: Date, hour: Int, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: day)
        return calendar.date(bySettingHour: min(max(hour, 0), 23), minute: 0, second: 0, of: start) ?? start
    }

    /// Rest bis zum Ziel. „Keine negativen Restzahlen“ (Standard): über dem Ziel steht 0 statt einer Minuszahl.
    static func rest(target: Double, total: Double, noNegative: Bool) -> Double {
        let rest = target - total
        return noNegative ? max(rest, 0) : rest
    }
}

/// Eintrag verschieben. Wer nach Mitternacht noch isst, meint meist den Vortag: Für Einträge zwischen 0 und 3 Uhr
/// bietet das Tagebuch „Zu gestern?“ an.
enum DiaryMove {
    /// Bis zu dieser Stunde (ausschließlich) gilt ein Eintrag als „nach Mitternacht“.
    static let afterMidnightUntilHour = 3

    static func suggestsYesterday(_ date: Date, calendar: Calendar = .current) -> Bool {
        calendar.component(.hour, from: date) < afterMidnightUntilHour
    }

    /// Neuer Zeitpunkt: letzter Moment des Vortags (23:59), damit der Eintrag dort am Ende des Abends steht.
    static func toYesterday(_ date: Date, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: date).addingTimeInterval(-60)
    }
}

/// Tagesleiste Mo–So oben im Tagebuch.
enum DiaryWeek {
    /// Woche beginnt immer am Montag (Leiste „Mo–So“), unabhängig von der Spracheinstellung.
    static var calendar: Calendar {
        var c = Calendar.current
        c.firstWeekday = 2
        return c
    }

    /// Die sieben Tage (Montag bis Sonntag) der Woche, in der `date` liegt, jeweils um 0 Uhr.
    static func days(containing date: Date, calendar: Calendar = DiaryWeek.calendar) -> [Date] {
        let start = calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    /// Füllstand eines Tags für den kleinen Balken unter dem Datum: 0…1, nie über voll.
    static func fillShare(total: Double, target: Double) -> Double {
        guard target > 0, total > 0 else { return 0 }
        return min(total / target, 1)
    }

    /// Eine Woche vor oder zurück; nie über heute hinaus, oder mit `latest` nie über diesen Tag (Vorplanen).
    static func shift(_ day: Date, weeks: Int, now: Date = .now, latest: Date? = nil, calendar: Calendar = DiaryWeek.calendar) -> Date {
        let moved = calendar.date(byAdding: .day, value: 7 * weeks, to: calendar.startOfDay(for: day)) ?? day
        let limit = calendar.startOfDay(for: latest ?? now)
        return min(moved, limit)
    }
}

/// „Tag nachträglich als Summe eintragen“ (Vorlage MacroFactor „Nährwertdatenverwaltung“): eine Zahl für den ganzen Tag,
/// Eiweiß, Fett und Kohlenhydrate freiwillig. Dazu zwei Schalter:
/// - „Fastentag“: ein bewusst niedriger Tag. Er ist bekannt und vollständig, zählt also im Wochen-Abgleich mit
///   (sonst würde ein echter niedriger Tag den Abgleich schönen). Angezeigt wird er neutral, ohne „unter Ziel“.
/// - „Tag unvollständig“: wie „Nein, nicht alles“ bei der Frage zu gestern; der Tag zählt im Abgleich nicht.
struct DaySummaryEntry: Equatable {
    var day: Date
    var kcal: Double
    var protein: Double = 0
    var fat: Double = 0
    var carbs: Double = 0
    var fasting = false
    var incomplete = false

    /// Speichern geht mit einer Kalorienzahl, oder als Fastentag auch mit 0.
    var isValid: Bool { kcal >= 0 && (kcal > 0 || fasting) }

    /// Antwort für `DayCompleteness`: Fastentag = vollständig, sonst nach dem Schalter „Tag unvollständig“.
    var completeMark: Bool { fasting ? true : !incomplete }

    /// Fastentag anbieten? Bei Essstörung in der Vorgeschichte nicht (G-14): kein Wort, das Weglassen normal macht.
    static func offersFasting(plan: GainPlan?) -> Bool { !Protection(plan: plan).hasEDCaution }

    /// Der Eintrag als Mahlzeit: Mittag des Tages, Herkunft „eigener Wert“, als Tagessumme markiert.
    func makeMeal(calendar: Calendar = .current) -> Meal {
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: calendar.startOfDay(for: day)) ?? day
        let meal = Meal(date: noon, name: fasting ? T("diary.summary.fastingName") : T("diary.summary.name"),
                        kcal: max(kcal, 0), protein: max(protein, 0), carbs: max(carbs, 0), fat: max(fat, 0), origin: .own)
        meal.isDaySummary = true
        meal.isFastingDay = fasting
        return meal
    }
}
