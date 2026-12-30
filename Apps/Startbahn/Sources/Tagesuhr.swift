import SwiftUI
import UIKit

/// Die eine Uhr der App. „Heute“, Fristen und Resttage lesen sie über `\.jetzt`; stellt sie sich, zeichnen alle offenen Seiten neu:
/// beim Zurückkommen, nach Mitternacht, in einer anderen Zeitzone und sonst jede Minute.
@MainActor
@Observable
final class Tagesuhr {
    private(set) var jetzt: Date
    @ObservationIgnored private var melder: [NSObjectProtocol] = []
    @ObservationIgnored private let zentrale: NotificationCenter
    @ObservationIgnored private let lies: () -> Date

    static let anlaesse: [Notification.Name] = [
        .NSCalendarDayChanged, .NSSystemTimeZoneDidChange, .NSSystemClockDidChange,
        UIApplication.significantTimeChangeNotification, UIApplication.didBecomeActiveNotification
    ]

    init(zentrale: NotificationCenter = .default, lies: @escaping () -> Date = { Date() }) {
        self.zentrale = zentrale
        self.lies = lies
        jetzt = lies()
        for name in Self.anlaesse {
            melder.append(zentrale.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.stelle() }
            })
        }
    }

    deinit { melder.forEach { zentrale.removeObserver($0) } }

    func stelle() {
        // Sonst rechnet `Calendar.current` nach der Landung noch in der alten Zeitzone.
        NSTimeZone.resetSystemTimeZone()
        jetzt = lies()
    }
}

private struct JetztKey: EnvironmentKey {
    static var defaultValue: Date { Date() }
}

extension EnvironmentValues {
    var jetzt: Date {
        get { self[JetztKey.self] }
        set { self[JetztKey.self] = newValue }
    }
}

private struct MitUhr: ViewModifier {
    @State private var uhr = Tagesuhr(lies: { ShotTime.now(Date()) })

    func body(content: Content) -> some View {
        content
            .environment(\.jetzt, uhr.jetzt)
            // Auch die Auswahl von Tag und Uhrzeit. Hier, weil diese Stelle nach einem Wechsel der Zeitzone neu gerechnet wird.
            .environment(\.calendar, .app)
            .task {
                #if DEBUG
                // Bildschirmfotos stehen in einer festen Minute.
                if ShotTime.isShot { return }
                #endif
                while !Task.isCancelled {
                    // Zur vollen Minute, damit Restzeit und Uhr des iPhones zusammen umspringen.
                    let next = 60 - Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 60)
                    try? await Task.sleep(for: .seconds(next + 0.05))
                    if !Task.isCancelled { uhr.stelle() }
                }
            }
    }
}

extension View {
    /// Einmal an der Wurzel der App.
    func mitUhr() -> some View { modifier(MitUhr()) }
}
