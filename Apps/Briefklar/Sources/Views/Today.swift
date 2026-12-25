import SwiftUI
import UIKit

private struct TodayKey: EnvironmentKey {
    static var defaultValue: Date { .now }
}

extension EnvironmentValues {
    /// Der laufende Tag. Wechselt er, während die App offen ist, zeichnen sich alle Fristen neu.
    var today: Date {
        get { self[TodayKey.self] }
        set { self[TodayKey.self] = newValue }
    }
}

/// Hält `today` aktuell: um Mitternacht, nach einer Zeitumstellung und bei jeder Rückkehr in die App.
struct DayWatcher: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = Date.now

    func body(content: Content) -> some View {
        content
            .environment(\.today, today)
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in today = .now }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { today = .now }
            }
    }
}
