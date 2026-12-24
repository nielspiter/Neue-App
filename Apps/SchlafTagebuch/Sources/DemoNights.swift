import Foundation
import SwiftData

/// Beispielnächte für Bildschirmfotos und Vorschau (nur mit `-seedDemo YES`).
enum DemoNights {
    /// (Tage zurück, Zubett-Minute ab 18:00, Dauer im Bett in Minuten, Gefühl, Einschlafen, Wachphasen, Notizen)
    static let rows: [(Int, Int, Int, Int, Latency, Int, [EveningNote])] = [
        (0, 310, 462, 4, .under15, 1, [.coffee, .sport]),
        (1, 340, 445, 3, .to30, 1, [.screen]),
        (2, 385, 405, 2, .to60, 2, [.alcohol, .screen]),
        (3, 355, 395, 2, .to30, 2, [.coffee, .stress]),
        (4, 320, 430, 3, .to30, 1, [.lateMeal]),
        (5, 290, 460, 5, .under15, 0, [.sport]),
        (6, 335, 450, 4, .under15, 1, []),
        (7, 330, 435, 3, .to30, 1, [.coffee]),
        (8, 300, 470, 4, .under15, 0, [.sport]),
        (9, 395, 400, 2, .to60, 2, [.alcohol]),
        (10, 315, 455, 4, .under15, 1, []),
        (11, 325, 440, 3, .to30, 1, [.coffee, .screen]),
        (12, 305, 465, 5, .under15, 0, [.sport]),
        (13, 345, 430, 3, .to30, 1, [.stress])
    ]

    /// Einzelne ältere Nächte für die Gesamtansicht: (Tage zurück, Zubett-Minute ab 18:00, Minuten im Bett, Gefühl)
    static let older: [(Int, Int, Int, Int)] = [
        (35, 330, 440, 3), (42, 345, 430, 3), (49, 320, 455, 4),
        (65, 360, 415, 2), (72, 350, 420, 3), (79, 340, 430, 3),
        (95, 375, 400, 2), (102, 365, 410, 3), (109, 370, 405, 2)
    ]

    static func insert(into context: ModelContext, now: Date = .now, calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: now)
        for (back, evening, inBed, feeling, latency, wakeups, notes) in rows {
            guard let day = calendar.date(byAdding: .day, value: -back - 1, to: today),
                  let six = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) else { continue }
            let bed = six.addingTimeInterval(Double(evening) * 60)
            let night = Night(bedtime: bed, alarmTime: bed.addingTimeInterval(Double(inBed) * 60), windowMinutes: 20, notes: notes)
            night.wakeTime = bed.addingTimeInterval(Double(inBed) * 60)
            night.feeling = feeling
            night.latency = latency
            night.wakeupCount = wakeups
            context.insert(night)
        }
        for (back, evening, inBed, feeling) in older {
            guard let day = calendar.date(byAdding: .day, value: -back - 1, to: today),
                  let six = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) else { continue }
            let bed = six.addingTimeInterval(Double(evening) * 60)
            let night = Night(bedtime: bed)
            night.wakeTime = bed.addingTimeInterval(Double(inBed) * 60)
            night.feeling = feeling
            context.insert(night)
        }
        try? context.save()
    }
}
