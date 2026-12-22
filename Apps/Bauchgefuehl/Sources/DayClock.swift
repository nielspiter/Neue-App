import Foundation
import Observation
import UIKit

/// Was für die App „jetzt“ ist. Bleibt die App über Nacht offen oder im Speicher, zeichnet iOS nichts von selbst neu:
/// Woche, Countdown und „heute“ blieben auf gestern stehen. Alle Ansichten mit einem Tagesbezug lesen darum `now`;
/// es wird um Mitternacht, bei Rückkehr in die App und nach einem Wechsel von Uhr oder Zeitzone erneuert.
@MainActor
@Observable
final class DayClock {
    private(set) var now: Date
    @ObservationIgnored private let clock: () -> Date
    @ObservationIgnored private var observers: [NSObjectProtocol] = []

    static let events: [Notification.Name] = [
        .NSCalendarDayChanged, .NSSystemTimeZoneDidChange,
        UIApplication.didBecomeActiveNotification, UIApplication.significantTimeChangeNotification
    ]

    init(center: NotificationCenter = .default, clock: @escaping () -> Date = { Date() }) {
        self.clock = clock
        now = clock()
        for name in Self.events {
            // `queue: .main`: Der Tageswechsel wird sonst auf irgendeiner Warteschlange gemeldet.
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            })
        }
    }

    func refresh() { now = clock() }
}
