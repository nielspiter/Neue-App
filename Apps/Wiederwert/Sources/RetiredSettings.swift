import Foundation
import PhotoCore

/// WW-0193 (Inhaber, Video 9.12.2026): Einstellungen, die aus dem Profil entfernt sind. Wer die „Abend-Runde um 19 Uhr“
/// eingeschaltet hatte, bekäme die tägliche Erinnerung sonst weiter, ohne sie abschalten zu können. Beim Start wird sie
/// darum einmal zurückgenommen und der Schalter vergessen.
enum RetiredSettings {
    static let eveningKey = "wiederwert.eveningRound"
    static let eveningReminderID = "wiederwert.evening"

    /// Gibt zurück, ob eine Abend-Erinnerung zurückzunehmen war (für Tests); `cancel` nimmt sie aus der Mitteilungs-Planung.
    @discardableResult
    static func apply(defaults: UserDefaults = .standard, cancel: ([String]) -> Void = { Reminders.cancel($0) }) -> Bool {
        guard defaults.object(forKey: eveningKey) != nil else { return false }
        let wasOn = defaults.bool(forKey: eveningKey)
        defaults.removeObject(forKey: eveningKey)
        if wasOn { cancel([eveningReminderID]) }
        return wasOn
    }
}
