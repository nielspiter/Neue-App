import Foundation
import SwiftData

/// Uhrzeit der gezeigten Seiten. Nur auf Bildschirmfotos (`-seedDemo YES`, nie in der App aus dem App Store) steht sie fest auf
/// 9:41, passend zur Statusleiste. Der Wecker selbst rechnet immer mit der echten Zeit.
enum ShotClock {
    static func now(_ real: Date = .now, calendar: Calendar = .current) -> Date {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return real }
        return fixed(on: real, calendar: calendar)
        #else
        return real
        #endif
    }

    static func fixed(on day: Date, calendar: Calendar = .current) -> Date {
        calendar.date(bySettingHour: 9, minute: 41, second: 0, of: day) ?? day
    }
}

/// Beispielnächte für Bildschirmfotos (nur mit `-seedDemo YES`) und für die klar benannte Beispiel-Vorschau von Tintono Plus.
enum DemoNights {
    struct Sample {
        /// Minuten ab 18:00 des Abends.
        let bed: Int
        /// Minuten im Bett.
        let length: Int
        let feeling: Int
        let latency: Latency
        let wakeups: Int
        let notes: [EveningNote]
    }

    /// 30 Tage, der letzte ist der jüngste; `nil` = Tag ohne Eintrag.
    static let month: [Sample?] = older30 + week.map { Optional($0) }

    /// Die jüngsten sieben Nächte.
    static let week: [Sample] = [
        Sample(bed: 380, length: 470, feeling: 4, latency: .under15, wakeups: 1, notes: []),
        Sample(bed: 310, length: 472, feeling: 4, latency: .under15, wakeups: 0, notes: [.sport]),
        Sample(bed: 345, length: 435, feeling: 3, latency: .to30, wakeups: 1, notes: [.coffee]),
        Sample(bed: 385, length: 396, feeling: 2, latency: .to60, wakeups: 2, notes: [.coffee, .stress]),
        Sample(bed: 315, length: 495, feeling: 5, latency: .under15, wakeups: 0, notes: [.sport]),
        Sample(bed: 425, length: 435, feeling: 2, latency: .to30, wakeups: 2, notes: [.alcohol, .lateMeal]),
        Sample(bed: 312, length: 469, feeling: 4, latency: .under15, wakeups: 1, notes: [.sport])
    ]

    private static let olderFeelings = [3, 3, 4, 3, 2, 4, 5, 3, 2, 4, 4, 3, 0, 3, 4, 2, 0, 5, 4, 3, 3, 2, 4]

    private static let older30: [Sample?] = olderFeelings.enumerated().map { index, feeling in
        guard feeling > 0 else { return nil }
        let beds = [0, 415, 378, 338, 318, 306], bedShift = [7, -12, 4, 15, -6]
        let lengths = [0, 392, 418, 446, 461, 482], lengthShift = [-6, 9, 3, -11]
        let notes: [EveningNote]
        switch feeling {
        case 5: notes = [.sport]
        case 4: notes = index % 2 == 0 ? [.sport] : []
        case 3: notes = index % 3 == 0 ? [.coffee] : []
        default: notes = [.coffee, .stress]
        }
        return Sample(bed: beds[feeling] + bedShift[index % 5], length: lengths[feeling] + lengthShift[index % 4], feeling: feeling,
                      latency: feeling >= 4 ? .under15 : (feeling == 3 ? .to30 : .to60), wakeups: feeling == 5 ? 0 : (feeling == 2 ? 2 : 1),
                      notes: notes)
    }

    /// Einzelne ältere Nächte für die Gesamtansicht: (Tage zurück, Zubett-Minute ab 18:00, Minuten im Bett, Gefühl)
    static let older: [(Int, Int, Int, Int)] = [
        (35, 330, 440, 3), (42, 345, 430, 3), (49, 320, 455, 4),
        (65, 360, 415, 2), (72, 350, 420, 3), (79, 340, 430, 3),
        (95, 375, 400, 2), (102, 365, 410, 3), (109, 370, 405, 2)
    ]

    /// Beginn des Beispielabends, der `back` Tage zurückliegt (0 = heute Morgen aufgestanden).
    static func bedtime(back: Int, minute: Int, now: Date, calendar: Calendar) -> Date? {
        guard let day = calendar.date(byAdding: .day, value: -back - 1, to: calendar.startOfDay(for: now)),
              let six = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) else { return nil }
        return six.addingTimeInterval(Double(minute) * 60)
    }

    /// Ersetzt alle vorhandenen Nächte durch die Beispiele. `skipping: 1` = am Vorabend, die jüngste Nacht fehlt noch.
    static func insert(into context: ModelContext, skipping: Int = 0, now: Date = .now, calendar: Calendar = .current) {
        for night in (try? context.fetch(FetchDescriptor<Night>())) ?? [] { context.delete(night) }
        for (index, sample) in month.reversed().dropFirst(max(0, skipping)).enumerated() {
            guard let sample, let bed = bedtime(back: index, minute: sample.bed, now: now, calendar: calendar) else { continue }
            let wake = bed.addingTimeInterval(Double(sample.length) * 60)
            let night = Night(bedtime: bed, alarmTime: wake, windowMinutes: 20, notes: sample.notes)
            night.wakeTime = wake
            night.feeling = sample.feeling
            night.latency = sample.latency
            night.wakeupCount = sample.wakeups
            context.insert(night)
        }
        for (back, minute, length, feeling) in older {
            guard let bed = bedtime(back: back, minute: minute, now: now, calendar: calendar) else { continue }
            let night = Night(bedtime: bed)
            night.wakeTime = bed.addingTimeInterval(Double(length) * 60)
            night.feeling = feeling
            context.insert(night)
        }
        try? context.save()
    }
}
