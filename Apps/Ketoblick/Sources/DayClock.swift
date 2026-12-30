import Foundation
import Observation
import UIKit

/// Der laufende Tag für die Oberfläche. Um Mitternacht und nach einem Wechsel der Zeitzone rechnet sie neu;
/// sonst stünden die Mahlzeiten von gestern als „Heute“ da.
@MainActor
@Observable
final class DayClock {
    static let shared = DayClock()

    private(set) var now: Date
    @ObservationIgnored private let source: () -> Date
    @ObservationIgnored private var tokens: [NSObjectProtocol] = []

    init(source: @escaping () -> Date = { .now }) {
        self.source = source
        now = source()
        let names: [Notification.Name] = [.NSCalendarDayChanged, .NSSystemTimeZoneDidChange, UIApplication.significantTimeChangeNotification]
        tokens = names.map { name in
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
        }
    }

    func refresh() {
        // Eine neue Zeitzone gilt sonst erst nach einem Neustart.
        NSTimeZone.resetSystemTimeZone()
        now = source()
    }
}

/// Derselbe schnelle Doppeltipp auf „Noch einmal“ trägt eine Mahlzeit nur einmal ein.
struct DoubleTapGuard {
    private var last: (key: UUID, at: Date)?

    init() {}

    mutating func allows(_ key: UUID, now: Date = Date()) -> Bool {
        if let last, last.key == key, now.timeIntervalSince(last.at) < 0.8 { return false }
        last = (key, now)
        return true
    }
}

/// Was in „Selbst eintragen“ steht; weicht es vom Stand beim Öffnen ab, geht beim Schließen etwas verloren.
struct ManualDraft: Equatable {
    var name: String
    var net: String
    var protein: String
    var fat: String
    var date: Date
    var usesLabel: Bool
    var label: LabelEntry
}
