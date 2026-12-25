import Foundation
import SwiftData

/// Nur im Testbau, für automatische Bildschirmfotos und Prüfläufe: erfundene Beispielwerte. Sie ersetzen alles, was vorher da war.
/// `-seedDemo YES` eine Woche, dazu `-shotPeople YES` zweite Person, `-shotLong YES` neunzig Tage; `-shotEmpty YES` erster Tag.
@MainActor
enum DemoData {
    static func seedIfRequested(context: ModelContext, people: People) {
        #if DEBUG
        let defaults = UserDefaults.standard
        let isFull = defaults.bool(forKey: "seedDemo")
        guard isFull || defaults.bool(forKey: "shotEmpty") else { return }
        for old in (try? context.fetch(FetchDescriptor<Reading>())) ?? [] { context.delete(old) }
        people.reset()
        WeekMilestone.reset()
        ReminderPlan().save()
        if isFull {
            people.setTarget(TargetRange(systolicBelow: 135, diastolicBelow: 85), for: Person.mainID)
            for reading in samples() { context.insert(reading) }
            if defaults.bool(forKey: "shotLong") { for reading in older() { context.insert(reading) } }
            if defaults.bool(forKey: "shotPeople"), let mother = people.add(name: "Helga") {
                people.setTarget(TargetRange(systolicBelow: 140, diastolicBelow: 90), for: mother.id)
                for reading in samples().suffix(8) {
                    context.insert(Reading(date: reading.date.addingTimeInterval(1200), systolic: reading.systolic + 6,
                                           diastolic: reading.diastolic - 5, pulse: reading.pulse + 4, tags: [.sitting], person: mother.id))
                }
                people.select(Person.mainID)
            }
        }
        try? context.save()
        #endif
    }

    /// Eine Messung der Beispielwoche: Tag (0 = Donnerstag, 10. Dezember 2026), Stunde, Minute, oben, unten, Puls.
    typealias Row = (day: Int, hour: Int, minute: Int, systolic: Int, diastolic: Int, pulse: Int)

    static let rows: [Row] = [
        (-7, 7, 40, 139, 87, 72), (-7, 7, 42, 136, 86, 71), (-7, 19, 33, 133, 84, 68), (-7, 19, 35, 131, 82, 67),
        (-6, 7, 34, 138, 86, 71), (-6, 7, 36, 132, 83, 70), (-6, 19, 41, 131, 83, 68), (-6, 19, 43, 129, 81, 67),
        (-5, 8, 12, 136, 85, 70), (-5, 8, 14, 131, 82, 69), (-5, 19, 28, 132, 82, 66), (-5, 19, 30, 130, 82, 66),
        (-4, 8, 20, 133, 83, 69), (-4, 8, 22, 131, 82, 68),
        (-3, 7, 41, 137, 86, 72), (-3, 7, 43, 132, 83, 70), (-3, 19, 35, 133, 85, 69), (-3, 19, 37, 128, 82, 67),
        (-2, 7, 36, 133, 83, 70), (-2, 7, 38, 130, 82, 69), (-2, 19, 32, 130, 81, 67),
        (-1, 7, 39, 141, 89, 74), (-1, 7, 41, 139, 87, 71), (-1, 19, 30, 131, 83, 68), (-1, 19, 32, 127, 80, 66),
        (0, 7, 38, 133, 84, 69), (0, 7, 40, 132, 84, 68), (0, 19, 31, 129, 82, 67), (0, 19, 33, 126, 80, 66),
        (1, 7, 35, 133, 84, 69), (1, 7, 37, 130, 82, 68), (1, 19, 29, 131, 83, 68), (1, 19, 31, 128, 81, 67),
        (2, 8, 16, 134, 86, 70), (2, 8, 18, 131, 83, 69), (2, 19, 40, 129, 82, 66), (2, 19, 42, 127, 80, 66),
        (3, 8, 9, 132, 83, 68), (3, 8, 11, 129, 82, 67), (3, 19, 34, 130, 81, 67), (3, 19, 36, 126, 80, 65)
    ]

    /// Mit festgehaltener Zeit (`-shotNow`) liegen die Werte fest im Dezember 2026, sonst ist Tag 0 heute. Die Zukunft fehlt immer.
    static func samples(now: Date = AppClock.now, isFixed: Bool = AppClock.fixed != nil, calendar: Calendar = .current) -> [Reading] {
        let thursday = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10)) ?? now
        let anchor = calendar.startOfDay(for: isFixed ? thursday : now)
        return rows.compactMap { row in
            guard let day = calendar.date(byAdding: .day, value: row.day, to: anchor),
                  let date = calendar.date(bySettingHour: row.hour, minute: row.minute, second: 0, of: day), date <= now else { return nil }
            var tags: Set<ReadingTag> = [.sitting, .leftArm]
            if row.systolic == 141 { tags.insert(.stressed) }
            return Reading(date: date, systolic: row.systolic, diastolic: row.diastolic, pulse: row.pulse, tags: tags)
        }
    }

    /// Die Tage davor, bis neunzig Tage zurück: je Tag eine Messung am Morgen.
    static func older(now: Date = AppClock.now, calendar: Calendar = .current) -> [Reading] {
        let first = Insights.start(days: LongView.total, now: now, calendar: calendar)
        return (0..<LongView.total - 8).compactMap { index in
            guard LongView.example[index] != nil, let day = calendar.date(byAdding: .day, value: index, to: first),
                  let date = calendar.date(bySettingHour: 7, minute: 40, second: 0, of: day) else { return nil }
            let value = LongView.exampleDay(index)
            return Reading(date: date, systolic: value.systolic, diastolic: value.diastolic, pulse: 69, tags: [.sitting, .leftArm])
        }
    }
}
