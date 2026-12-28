import SwiftUI
import Observation

/// Der heutige Tag für alles, was „diese Woche“ oder „heute“ zeigt. Bleibt die App über Mitternacht offen oder kommt sie an einem
/// anderen Tag zurück nach vorn, ändert sich `today`, und jede Ansicht, die ihn liest, zeichnet neu.
@Observable
final class DayWatch {
    private(set) var today: Date
    @ObservationIgnored private let clock: () -> Date
    @ObservationIgnored private let center: NotificationCenter
    @ObservationIgnored private var observers: [NSObjectProtocol] = []

    init(center: NotificationCenter = .default, clock: @escaping () -> Date = { .now }) {
        self.center = center
        self.clock = clock
        today = clock()
        // Mitternacht, gestellte Uhr und andere Zeitzone. Die Meldung kommt auf einem beliebigen Strang, darum der Hauptstrang.
        for name in [Notification.Name.NSCalendarDayChanged, .NSSystemClockDidChange, .NSSystemTimeZoneDidChange] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in self?.refresh() })
        }
    }

    deinit { observers.forEach { center.removeObserver($0) } }

    /// Auch beim Zurückkommen in den Vordergrund aufgerufen. Am selben Tag bleibt alles, wie es ist.
    func refresh(calendar: Calendar = .autoupdatingCurrent) {
        let now = clock()
        if !calendar.isDate(now, inSameDayAs: today) { today = now }
    }
}

private struct TodayKey: EnvironmentKey {
    static var defaultValue: Date { .now }
}

extension EnvironmentValues {
    /// Ein Zeitpunkt am heutigen Tag (`DayWatch`); für die genaue Uhrzeit weiter `Date.now` nehmen.
    var today: Date {
        get { self[TodayKey.self] }
        set { self[TodayKey.self] = newValue }
    }
}
