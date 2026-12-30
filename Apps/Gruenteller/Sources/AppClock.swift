import Foundation
import Observation
import UIKit
import PhotoCore

/// Das „Jetzt“ der App. Mit Beispieldaten (`-seedDemo YES`, nur Testfassung) steht die Uhr fest, damit jedes Bildschirmfoto
/// dieselbe Woche zeigt.
enum AppClock {
    static var now: Date {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "seedDemo") { return demo }
        #endif
        return CoreClock.now
    }

    /// Donnerstag, 14. Januar 2027, 19:05 Uhr.
    static var demo: Date {
        TextLanguage.calendar.date(from: DateComponents(year: 2027, month: 1, day: 14, hour: 19, minute: 5)) ?? CoreClock.now
    }

    static func isToday(_ date: Date) -> Bool { TextLanguage.calendar.isDate(date, inSameDayAs: now) }
}

/// Der laufende Tag für die Oberfläche. Um Mitternacht, beim Zurückholen der App und nach einem Wechsel der Zeitzone rechnet sie neu;
/// sonst blieben Haken und Mahlzeiten von gestern als „Heute“ stehen.
@MainActor
@Observable
final class DayClock {
    private(set) var now: Date
    @ObservationIgnored private let source: () -> Date
    @ObservationIgnored private var tokens: [NSObjectProtocol] = []

    init(source: @escaping () -> Date = { AppClock.now }) {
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
