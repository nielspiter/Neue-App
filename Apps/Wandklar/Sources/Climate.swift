import Foundation
import SwiftUI
import PhotoCore

/// Wohnklima: Taupunkt, Feuchte an kalten Ecken und Bewertung der Luftfeuchte. Alles nur Rechnung auf dem Gerät.
enum Climate {
    /// Sättigungsdampfdruck in hPa (Magnus-Formel, über Wasser).
    static func saturationPressure(_ celsius: Double) -> Double {
        6.112 * exp(17.62 * celsius / (243.12 + celsius))
    }

    /// Taupunkt in °C: Ab dieser Oberflächentemperatur wird es an Wand oder Fenster nass.
    static func dewPoint(temperature: Double, humidity: Double) -> Double {
        let rh = min(max(humidity, 1), 100) / 100
        let gamma = log(rh) + 17.62 * temperature / (243.12 + temperature)
        return 243.12 * gamma / (17.62 - gamma)
    }

    /// Wie feucht es an einer Stelle ist, die um `drop` Grad kälter ist als die Raumluft
    /// (typisch für Außenwandecken im Winter: 4 bis 6 Grad).
    static func surfaceHumidity(temperature: Double, humidity: Double, drop: Double = 5) -> Double {
        let vapour = saturationPressure(temperature) * min(max(humidity, 0), 100) / 100
        return min(vapour / saturationPressure(temperature - drop) * 100, 100)
    }

    /// Ab etwa 80 % Feuchte an der Oberfläche kann Schimmel wachsen.
    static let moldSurfaceHumidity: Double = 80

    /// Höchste Raumfeuchte, bei der die kalte Ecke (`drop` Grad kälter) unter 80 % bleibt. Ganze Prozent, abgerundet.
    static func maxRoomHumidity(temperature: Double, drop: Double = 5) -> Int {
        let value = moldSurfaceHumidity * saturationPressure(temperature - drop) / saturationPressure(temperature)
        return Int(min(max(value, 0), 100).rounded(.down))
    }

    /// Wasser in der Luft in g/m³ (absolute Feuchte).
    static func absoluteHumidity(temperature: Double, humidity: Double) -> Double {
        216.7 * saturationPressure(temperature) * min(max(humidity, 0), 100) / 100 / (273.15 + temperature)
    }

    /// Bringt Lüften jetzt etwas? Ja, wenn die Außenluft deutlich weniger Wasser trägt als die Raumluft.
    static func airingHelps(insideTemperature: Double, insideHumidity: Double,
                            outsideTemperature: Double, outsideHumidity: Double) -> Bool {
        absoluteHumidity(temperature: outsideTemperature, humidity: outsideHumidity)
            < absoluteHumidity(temperature: insideTemperature, humidity: insideHumidity) * 0.9
    }

    /// Luft im Raum ändert sich über den Tag. Für „jetzt“ zählt nur ein Messwert von heute.
    static func isCurrent(_ date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool { calendar.isDate(date, inSameDayAs: now) }

    /// Antwort auf „Bringt Lüften jetzt etwas?“ erst, wenn beide Außenwerte eingetragen sind (nie aus angenommenen Werten).
    static func outsideAnswer(insideTemperature: Double, insideHumidity: Double,
                              outsideTemperature: Int?, outsideHumidity: Int?) -> Bool? {
        guard let outsideTemperature, let outsideHumidity else { return nil }
        return airingHelps(insideTemperature: insideTemperature, insideHumidity: insideHumidity,
                           outsideTemperature: Double(outsideTemperature), outsideHumidity: Double(outsideHumidity))
    }

    enum Rating: String {
        case dry, good, elevated, high

        var title: String { T("climate.\(rawValue)") }
        var detail: String { T("climate.\(rawValue).d") }

        var tint: Color {
            switch self {
            case .dry, .elevated: return Style.warn
            case .good: return Style.ink
            case .high: return Style.bad
            }
        }
    }

    /// Bewertung der Raumluft: Unter 40 % zu trocken, bis 60 % gut, bis 70 % erhöht, darüber hoch.
    /// An kalten Ecken zählt die dort zu erwartende Feuchte mit.
    static func rating(temperature: Double, humidity: Double) -> Rating {
        if humidity > 70 || surfaceHumidity(temperature: temperature, humidity: humidity) >= 90 { return .high }
        if humidity > 60 || surfaceHumidity(temperature: temperature, humidity: humidity) >= moldSurfaceHumidity { return .elevated }
        if humidity < 40 { return .dry }
        return .good
    }
}

/// Lüftungsplan: wie oft und wie lange Stoßlüften, je nach Haushalt und Jahreszeit.
struct AiringPlan: Equatable {
    /// Uhrzeiten (volle Stunden).
    let hours: [Int]
    /// Minuten je Lüften mit weit geöffnetem Fenster.
    let minutes: Int

    var perDay: Int { hours.count }

    /// - Parameters:
    ///   - people: Personen im Haushalt.
    ///   - laundryInside: Wäsche wird in der Wohnung getrocknet.
    ///   - month: 1 bis 12.
    static func make(people: Int, laundryInside: Bool, month: Int) -> AiringPlan {
        var count = 3
        if people >= 3 { count += 1 }
        if laundryInside { count += 1 }
        count = min(max(count, 2), 5)
        let hours: [Int]
        switch count {
        case 2: hours = [7, 21]
        case 3: hours = [7, 14, 21]
        case 4: hours = [7, 12, 17, 22]
        default: hours = [7, 10, 14, 18, 22]
        }
        return AiringPlan(hours: hours, minutes: minutes(month: month))
    }

    /// Kalt: kurz und kräftig. Warm: länger, weil der Luftaustausch langsamer ist (Umweltbundesamt: Winter etwa 5, Sommer 10 bis 20 Minuten).
    static func minutes(month: Int) -> Int {
        switch month {
        case 12, 1, 2: return 5
        case 3, 11: return 10
        case 4, 10: return 15
        default: return 20
        }
    }

    /// Der nächste Termin ab `now` (heute oder morgen früh).
    func next(after now: Date, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let hour = calendar.component(.hour, from: now)
        let minute = calendar.component(.minute, from: now)
        let day = calendar.startOfDay(for: now)
        if let next = hours.first(where: { $0 > hour || ($0 == hour && minute < 15) }) {
            return calendar.date(byAdding: .hour, value: next, to: day)
        }
        guard let first = hours.first, let tomorrow = calendar.date(byAdding: .day, value: 1, to: day) else { return nil }
        return calendar.date(byAdding: .hour, value: first, to: tomorrow)
    }
}

/// Merkt sich, welche Lüftungs-Termine heute erledigt sind, und die Tage, an denen alle erledigt waren.
/// Liegt nur auf dem Gerät (UserDefaults).
enum AiringLog {
    /// Lüftungsplan mit täglichen Erinnerungen gewünscht. Ob sie wirklich kommen, sagt `ReminderCenter.isAllowed`.
    static let activeKey = "wandklar.air.active"
    static var isActive: Bool { UserDefaults.standard.bool(forKey: activeKey) }
    /// Plan in Gebrauch: Erinnerungen an oder schon mindestens einmal gelüftet und abgehakt.
    static func isInUse(defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: activeKey) || defaults.dictionaryRepresentation().contains { key, value in
            key.hasPrefix("wandklar.air.done.") && !((value as? [Int]) ?? []).isEmpty
        }
    }
    static let peopleKey = "wandklar.air.people"
    static let laundryKey = "wandklar.air.laundry"
    private static let daysKey = "wandklar.air.days"

    static func dayKey(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static var plan: AiringPlan {
        let defaults = UserDefaults.standard
        let people = defaults.object(forKey: peopleKey) as? Int ?? 2
        return AiringPlan.make(people: people, laundryInside: defaults.bool(forKey: laundryKey),
                               month: TextLanguage.calendar.component(.month, from: .now))
    }

    static func doneHours(on date: Date = .now, defaults: UserDefaults = .standard) -> Set<Int> {
        Set((defaults.array(forKey: "wandklar.air.done.\(dayKey(date))") as? [Int]) ?? [])
    }

    /// Ein Doppeltippen auf „Jetzt gelüftet“ zählt einmal. Sonst hakte der zweite Tipp gleich die nächste, noch künftige Lüftung ab.
    static func isRepeatedTap(last: Date?, now: Date) -> Bool {
        guard let last else { return false }
        return abs(now.timeIntervalSince(last)) < 1
    }

    static func toggle(hour: Int, plan: AiringPlan, on date: Date = .now, defaults: UserDefaults = .standard) {
        var done = doneHours(on: date, defaults: defaults)
        if done.contains(hour) { done.remove(hour) } else { done.insert(hour) }
        defaults.set(done.sorted(), forKey: "wandklar.air.done.\(dayKey(date))")
        var days = Set(defaults.stringArray(forKey: daysKey) ?? [])
        if Set(plan.hours).isSubset(of: done) { days.insert(dayKey(date)) } else { days.remove(dayKey(date)) }
        defaults.set(days.sorted(), forKey: daysKey)
    }

    /// Tage, an denen der Plan ganz erfüllt wurde.
    static func fullDays(defaults: UserDefaults = .standard, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        (defaults.stringArray(forKey: daysKey) ?? []).compactMap { key in
            let parts = key.split(separator: "-").compactMap { Int($0) }
            guard parts.count == 3 else { return nil }
            return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
        }
    }

    static let reminderIDs = (0..<6).map { "wandklar.air.\($0)" }
}
