import Foundation
import Observation

/// Die eine Uhr für Karte, Sitzseite und „Ansitz“ (Nachprüfung 27.12., O1). Früher hatte jede Seite ihre eigene: Die der Karte blieb stehen, solange
/// ein anderer Reiter offen war, und zeigte danach bis zu 30 Sekunden den Wind von damals als jetzigen.
/// Gestellt wird sie alle 30 Sekunden, beim Zurückkehren in die App und durch `MapFocus` vor jedem Reiterwechsel und Öffnen eines Sitzes.
@MainActor
@Observable
final class AppClock {
    private(set) var now: Date
    @ObservationIgnored private let source: () -> Date

    init(source: @escaping () -> Date = { ScreenshotSupport.now }) {
        self.source = source
        now = source()
    }

    func tick() {
        let time = source()
        if time != now { now = time }
    }

    /// Eine gewählte Stunde gilt nur, solange sie noch kommt; danach wieder „jetzt“ (`nil`).
    func upcoming(_ hour: Date?) -> Date? { hour.flatMap { $0 > now ? $0 : nil } }
}
