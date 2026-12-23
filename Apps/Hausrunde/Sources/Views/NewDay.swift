import SwiftUI
import Combine
import UIKit

/// Der Tag, den „Heute“ und „Verlauf“ zeigen. Bleibt die App über Mitternacht offen, wechselt er mit.
@MainActor
@Observable
final class AppDay {
    private(set) var today: Date
    private let now: () -> Date

    init(now: @escaping () -> Date = { Date() }) {
        self.now = now
        today = now()
    }

    func refresh() { today = now() }
}

/// Hält „heute“ aktuell: beim Zurückkommen, um Mitternacht, bei Zeitumstellung, neuer Uhrzeit oder Zeitzone.
struct DayChange: ViewModifier {
    let day: AppDay
    @Environment(\.scenePhase) private var phase

    func body(content: Content) -> some View {
        content
            .onChange(of: phase) { _, new in if new == .active { day.refresh() } }
            .onReceive(news(.NSCalendarDayChanged)) { _ in day.refresh() }
            .onReceive(news(UIApplication.significantTimeChangeNotification)) { _ in day.refresh() }
            .onReceive(news(.NSSystemTimeZoneDidChange)) { _ in day.refresh() }
    }

    private func news(_ name: Notification.Name) -> some Publisher<Notification, Never> {
        NotificationCenter.default.publisher(for: name).receive(on: DispatchQueue.main)
    }
}
