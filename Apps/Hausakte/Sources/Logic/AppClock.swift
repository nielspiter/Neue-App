import Foundation

/// Die Uhr der App. Mit der Beispiel-Akte (nur Testbau, `-seedDemo YES`) steht sie auf 9:41 Uhr am heutigen Tag des Geräts, und die Daten
/// auf den Musterpapieren wandern mit (`demoShift`): So stimmt „vor 4 Tagen“ an jedem Tag. Sonst ist es immer die echte Zeit.
enum AppClock {
    static var now: Date {
        #if DEBUG
        if isDemo { return demo }
        #endif
        return .now
    }

    /// Beispiel-Akte statt echter Papiere. Im App Store immer `false`.
    static var isDemo: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "seedDemo")
        #else
        return false
        #endif
    }

    static let demo: Date = Calendar.current.date(bySettingHour: 9, minute: 41, second: 0, of: .now) ?? .now

    /// So viele Tage wandern die Daten der Musterpapiere mit. Ohne Beispiel-Akte bleiben sie, wie sie gezeichnet sind.
    static var demoShift: Int { isDemo ? shift(to: demo) : 0 }

    /// Tage seit dem 11.01.2027, für den die Musterpapiere entworfen sind.
    static func shift(to now: Date) -> Int {
        let calendar = Calendar.current
        guard let base = calendar.date(from: DateComponents(year: 2027, month: 1, day: 11)) else { return 0 }
        return calendar.dateComponents([.day], from: base, to: calendar.startOfDay(for: now)).day ?? 0
    }
}
