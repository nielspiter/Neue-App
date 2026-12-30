import Foundation
import PhotoCore

/// Sitzplan eines Tages in drei Feldern. Jedes Feld urteilt über genau eine volle Stunde der Vorhersage und nennt sie.
enum DayPart: String, CaseIterable, Identifiable {
    case morning, noon, evening
    var id: String { rawValue }
    var title: String { T("day.\(rawValue)") }
}

struct DayHour: Equatable, Identifiable {
    var part: DayPart
    var date: Date
    var id: DayPart { part }
}

enum DayState: Equatable {
    /// Die Stunde ist vorbei.
    case past
    /// Keine Vorhersage für diese Stunde oder keine guten Winde beim Sitz.
    case unknown
    case fit(WindFit)
}

enum DayPlan {
    /// Morgens: erste volle Stunde mit Büchsenlicht. Mittags: 12 Uhr. Abends: die letzte Stunde, die noch mindestens 30 Minuten Licht hat.
    static func hours(on day: Date, place: Coord, calendar: Calendar = TextLanguage.calendar) -> [DayHour] {
        let light = Astro.day(day, lat: place.lat, lon: place.lon, calendar: calendar)
        var result: [DayHour] = []
        if let dawn = light.civilDawn, let start = calendar.dateInterval(of: .hour, for: dawn)?.start {
            result.append(DayHour(part: .morning, date: start == dawn ? start : start.addingTimeInterval(3600)))
        }
        if let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) {
            result.append(DayHour(part: .noon, date: noon))
        }
        if let dusk = light.civilDusk, let start = calendar.dateInterval(of: .hour, for: dusk.addingTimeInterval(-1800))?.start {
            result.append(DayHour(part: .evening, date: start))
        }
        return result
    }

    static func state(at hour: Date, now: Date, hourly: [WindStore.HourWind], good: [WindDir]) -> DayState {
        if hour.addingTimeInterval(3600) <= now { return .past }
        guard let value = hourly.first(where: { abs($0.date.timeIntervalSince(hour)) < 60 }) else { return .unknown }
        let fit = WindFit.rate(wind: value.direction, good: good)
        return fit == .unknown ? .unknown : .fit(fit)
    }
}
