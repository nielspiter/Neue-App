import Foundation
import SwiftData
import PhotoCore

/// Nur im Testbau, für automatische Bildschirmfotos und Prüfläufe: erfundene Beispielwerte. Sie ersetzen alles, was vorher da war.
/// `-seedDemo YES` eine Woche, dazu `-shotPeople YES` zweite Person, `-shotMonth YES` 30 oder `-shotLong YES` 180 Tage; `-shotEmpty YES` erster Tag.
@MainActor
enum DemoData {
    static func seedIfRequested(context: ModelContext, people: People, notes: VeryHighNotes) {
        #if DEBUG
        let defaults = UserDefaults.standard
        let isFull = defaults.bool(forKey: "seedDemo")
        guard isFull || defaults.bool(forKey: "shotEmpty") else { return }
        for old in (try? context.fetch(FetchDescriptor<Reading>())) ?? [] { context.delete(old) }
        people.reset()
        WeekMilestone.reset()
        notes.reset()
        ReminderPlan().save()
        if isFull {
            people.setTarget(TargetRange(systolicBelow: 135, diastolicBelow: 85), for: Person.mainID)
            // Erfundene Einträge für das Bild der Liste (`-shotMeds YES`), ohne Bezug zu den Werten.
            if defaults.bool(forKey: "shotMeds") {
                people.save(Medication(name: "Medikament A", dose: "5 mg", since: "2026-03-02"), for: Person.mainID)
                people.save(Medication(name: "Medikament B", dose: "10 mg"), for: Person.mainID)
            }
            // `-shotNoTarget YES`: kein Ziel eingetragen. `-shotFew YES`: erst gestern begonnen.
            if defaults.bool(forKey: "shotNoTarget") { people.setTarget(nil, for: Person.mainID) }
            let begin = defaults.bool(forKey: "shotFew") ? Insights.start(days: 2) : .distantPast
            for reading in samples() where reading.date >= begin { context.insert(reading) }
            // `-shotVeryHigh YES`: gerade eben ein sehr hoher Wert.
            if defaults.bool(forKey: "shotVeryHigh") {
                context.insert(Reading(date: AppClock.now.addingTimeInterval(-60), systolic: 184, diastolic: 100, pulse: 88, tags: [.sitting, .leftArm]))
            }
            // `-shotMonth YES`: nur die letzten 30 Tage. `-shotLong YES`: 180 Tage.
            if defaults.bool(forKey: "shotLong") { for reading in older() { context.insert(reading) } }
            else if defaults.bool(forKey: "shotMonth") { for reading in older(from: monthIndex) { context.insert(reading) } }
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

    /// Jedes Mittel zweier Messungen ist eine ganze Zahl: Wer im Verlauf nachrechnet, kommt auf dieselben Werte.
    static let rows: [Row] = [
        (-7, 7, 40, 139, 87, 72), (-7, 7, 42, 137, 87, 71), (-7, 19, 33, 133, 84, 68), (-7, 19, 35, 131, 82, 67),
        (-6, 7, 34, 138, 87, 71), (-6, 7, 36, 136, 85, 70), (-6, 19, 41, 131, 83, 68), (-6, 19, 43, 129, 81, 67),
        (-5, 8, 12, 136, 85, 70), (-5, 8, 14, 130, 81, 69), (-5, 19, 28, 132, 83, 66), (-5, 19, 30, 130, 81, 66),
        (-4, 8, 20, 133, 83, 69), (-4, 8, 22, 131, 81, 68),
        (-3, 7, 41, 135, 86, 72), (-3, 7, 43, 131, 82, 70), (-3, 19, 35, 133, 85, 69), (-3, 19, 37, 129, 81, 67),
        (-2, 7, 36, 133, 83, 70), (-2, 7, 38, 129, 81, 69), (-2, 19, 32, 130, 81, 67), (-2, 19, 34, 128, 81, 66),
        (-1, 7, 39, 141, 89, 74), (-1, 7, 41, 139, 87, 71), (-1, 19, 30, 131, 83, 68), (-1, 19, 32, 127, 81, 66),
        (0, 7, 38, 134, 84, 69), (0, 7, 40, 132, 84, 68), (0, 19, 31, 129, 82, 67), (0, 19, 33, 127, 80, 66),
        (1, 7, 35, 133, 84, 69), (1, 7, 37, 129, 82, 68), (1, 19, 29, 131, 83, 68), (1, 19, 31, 129, 81, 67),
        (2, 8, 16, 134, 84, 70), (2, 8, 18, 132, 84, 69), (2, 19, 40, 129, 82, 66), (2, 19, 42, 127, 80, 66),
        (3, 8, 9, 132, 83, 68), (3, 8, 11, 130, 81, 67), (3, 19, 34, 130, 81, 67), (3, 19, 36, 126, 79, 65)
    ]

    /// Mit festgehaltener Zeit (`-shotNow`) liegen die Werte fest im Dezember 2026, sonst ist Tag 0 heute. Die Zukunft fehlt immer.
    static func samples(now: Date = AppClock.now, isFixed: Bool = AppClock.fixed != nil, calendar: Calendar = TextLanguage.calendar) -> [Reading] {
        let thursday = LanguageChoice.calendar(device: calendar).date(from: DateComponents(year: 2026, month: 12, day: 10)) ?? now
        let anchor = calendar.startOfDay(for: isFixed ? thursday : now)
        return rows.compactMap { row in
            guard let day = calendar.date(byAdding: .day, value: row.day, to: anchor),
                  let date = calendar.date(bySettingHour: row.hour, minute: row.minute, second: 0, of: day), date <= now else { return nil }
            var tags: Set<ReadingTag> = [.sitting, .leftArm]
            if row.systolic == 141 { tags.insert(.stressed) }
            return Reading(date: date, systolic: row.systolic, diastolic: row.diastolic, pulse: row.pulse, tags: tags)
        }
    }

    /// Tage für den Vergleich „90 Tage davor“ und „letzte 90 Tage“.
    static let longDays = 180

    /// Ab hier beginnen die letzten 30 Tage.
    static let monthIndex = longDays - 30

    /// Die Tage davor, bis 180 Tage zurück: je Tag eine Messung am Morgen, die ersten neunzig etwas höher; in den letzten 30 Tagen auch
    /// abends eine.
    static func older(from start: Int = 0, now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [Reading] {
        let first = Insights.start(days: longDays, now: now, calendar: calendar)
        var result: [Reading] = []
        func add(_ index: Int, hour: Int, minute: Int, _ value: (systolic: Int, diastolic: Int), pulse: Int) {
            guard let day = calendar.date(byAdding: .day, value: index, to: first),
                  let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) else { return }
            result.append(Reading(date: date, systolic: value.systolic, diastolic: value.diastolic, pulse: pulse, tags: [.sitting, .leftArm]))
        }
        for index in start..<longDays - 8 {
            if index % 13 != 11 { add(index, hour: 7, minute: 40, olderDay(index), pulse: 69) }
            if index >= monthIndex, index % 9 != 4 { add(index, hour: 19, minute: 35, olderEvening(index), pulse: 67) }
        }
        return result
    }

    static func olderDay(_ index: Int) -> (systolic: Int, diastolic: Int) {
        let day = Double(index)
        if index >= monthIndex {
            let upper = 132.4 + sin(day * 0.55) * 2.2 + sin(day * 1.9) * 1.8
            return (Int(upper.rounded()), Int((82.7 + sin(day * 0.8) * 1.9).rounded()))
        }
        let base = index < longDays / 2 ? 139.0 : 133.0
        let upper = base + sin(day * 0.55) * 2.6 + sin(day * 1.9) * 2.2
        let lower = base * 0.63 - 0.4 + sin(day * 0.8) * 1.8
        return (Int(upper.rounded()), Int(lower.rounded()))
    }

    static func olderEvening(_ index: Int) -> (systolic: Int, diastolic: Int) {
        let day = Double(index)
        return (Int((130 + sin(day * 0.7 + 1) * 2.4).rounded()), Int((81.6 + sin(day * 0.9) * 1.6).rounded()))
    }
}
