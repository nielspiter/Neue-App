import Foundation
import Observation

/// Nach „Verbraucht“, „Weggeworfen“ oder Löschen steht „Rückgängig“ da, statt vorher zu fragen. Das Angebot läuft nicht
/// von selbst ab: Es bleibt, bis jemand es nutzt, schließt oder an anderer Stelle weitermacht. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    static let shared = UndoCenter()

    struct Offer: Identifiable {
        let id = UUID()
        /// Was passiert ist: „Spinat: Verbraucht“.
        let text: String
        /// Nur bei „Verbraucht“: Der Ring füllt sich um ein Stück (`RescueRing`).
        let rescue: RescueStep?
        /// `false`: Das Zurückholen ließ sich nicht sichern, das Angebot bleibt stehen.
        let restore: @MainActor () -> Bool
    }

    private(set) var offer: Offer?
    @ObservationIgnored private var isAnnounced = false

    init() {}

    func propose(_ text: String, rescue: RescueStep? = nil, restore: @escaping @MainActor () -> Bool) {
        offer = Offer(text: text, rescue: rescue, restore: restore)
        isAnnounced = false
    }

    /// Die Zeile steht auf mehreren Reitern bereit; VoiceOver sagt sie nur einmal.
    func shouldAnnounce() -> Bool {
        defer { isAnnounced = true }
        return !isAnnounced
    }

    func undo() {
        guard let current = offer else { return }
        if current.restore() { clear() }
    }

    func clear() { offer = nil }
}

/// Der Ring „gerettet“ vor und nach einer Rettung (gleiche Zählung wie auf „Gerettet“: Monat und Monatsziel). Getestet.
struct RescueStep: Equatable {
    let before: Int
    let after: Int
    let goal: Int

    init(before: Int, added: Int, goal: Int) {
        self.before = max(before, 0)
        self.after = max(before, 0) + max(added, 0)
        self.goal = max(goal, 1)
    }

    var from: Double { min(Double(before) / Double(goal), 1) }
    var to: Double { min(Double(after) / Double(goal), 1) }
}
