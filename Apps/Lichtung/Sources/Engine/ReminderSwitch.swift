import Foundation
import Observation

/// Der Schalter „Monatssaldo“. Einschalten dauert: iOS fragt erst, dann wird geplant. Solange das läuft, darf die Prüfung bei der Rückkehr
/// in die App ihn nicht wieder ausschalten (Nachprüfung 28.12.2026, R2).
@MainActor @Observable
final class ReminderSwitch {
    /// Mitteilungen sind in den iPhone-Einstellungen aus.
    private(set) var denied = false
    @ObservationIgnored private var running = 0
    /// Zählt jedes Umlegen: Nur das letzte bestimmt, wo der Schalter steht.
    @ObservationIgnored private var turn = 0

    func set(_ on: Bool, show: (Bool) -> Void, plan: (Bool) async -> Bool) async {
        turn += 1
        let mine = turn
        running += 1
        show(on)
        let ok = await plan(on)
        running -= 1
        guard mine == turn else { return }
        denied = !ok
        show(on && ok)
    }

    /// Zeigt „ein“ nur, wenn die Erinnerung wirklich geplant ist und erscheinen darf.
    func check(isOn: Bool, show: (Bool) -> Void, isActive: () async -> Bool) async {
        guard isOn, running == 0 else { return }
        let before = turn
        let active = await isActive()
        if !active, before == turn { show(false) }
    }
}
