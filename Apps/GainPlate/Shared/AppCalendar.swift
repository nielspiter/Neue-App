import Foundation

/// GP-0388: Tage, Wochen und Exporte rechnet Kalorama immer im gregorianischen Kalender. Ein iPhone mit der Region
/// Saudi-Arabien stellt sonst auf den islamischen Kalender um: andere Monate, andere Jahreszahlen, „1448“ in der CSV-Datei.
/// Zeitzone und erster Wochentag bleiben wie am Gerät eingestellt.
/// Diese Datei gehört zur App und zu den Widgets; die Uhr hat dieselbe Regel in `WatchDays`.
extension Calendar {
    static var app: Calendar { app(device: .current) }

    static func app(device: Calendar) -> Calendar {
        guard device.identifier != .gregorian else { return device }
        var result = Calendar(identifier: .gregorian)
        result.locale = device.locale
        result.timeZone = device.timeZone
        result.firstWeekday = device.firstWeekday
        result.minimumDaysInFirstWeek = device.minimumDaysInFirstWeek
        return result
    }
}
