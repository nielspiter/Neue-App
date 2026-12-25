import Foundation

/// Die Uhr der App. Mit der Beispiel-Akte (nur Testbau, `-seedDemo YES`) steht sie auf einem festen Tag, damit Bilder, Fristen und
/// Resttage zusammenpassen; sonst ist es immer die echte Zeit.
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

    static let demo: Date = {
        let parts = DateComponents(year: 2027, month: 1, day: 11, hour: 9, minute: 41)
        return Calendar.current.date(from: parts) ?? .now
    }()
}
