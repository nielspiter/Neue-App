import SwiftUI
import PhotoCore

/// Der laufende Tag. Um Mitternacht und bei geänderter Zeitzone wird neu gezeichnet, damit „Heute“ nicht stehen bleibt.
@Observable
final class Heute {
    private(set) var stand: Date
    @ObservationIgnored private var beobachter: [NSObjectProtocol] = []

    @MainActor init(center: NotificationCenter = .default, jetzt: @escaping () -> Date = { CoreClock.now }) {
        stand = jetzt()
        for name in [Notification.Name.NSCalendarDayChanged, UIApplication.significantTimeChangeNotification] {
            beobachter.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in self?.stand = jetzt() })
        }
    }
}

private struct HeuteKey: EnvironmentKey {
    static let defaultValue: Date? = nil
}

extension EnvironmentValues {
    /// Stand des laufenden Tages; Ansichten mit „Heute“ lesen ihn, damit sie um Mitternacht neu gezeichnet werden.
    var heute: Date? {
        get { self[HeuteKey.self] }
        set { self[HeuteKey.self] = newValue }
    }
}
