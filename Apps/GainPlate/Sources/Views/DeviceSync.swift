import SwiftUI
import SwiftData

/// Hält Widgets und Apple Watch auf dem Stand (Zeilen 186–193 des Abgleichs) und übernimmt Einträge von der Uhr.
/// Die Tageswerte fürs Widget schreibt weiter „Heute“; hier kommen dazu: Schutz-Merker, die letzten sieben Tage,
/// die Tageswerte für die Uhr und die Adressen `gainplate://scan` / `gainplate://today` aus den Widgets.
struct DeviceSync: ViewModifier {
    @Environment(PlanStore.self) private var planStore
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query private var favorites: [FavoriteMeal]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    /// Ein Schutz-Zustand für alle Flächen (G-31, `CareRules`).
    private var calm: Bool { CareRules.widgetCalm(state: CareState(plan: planStore.plan)) }
    private var week: [GainWidgetDay] { GainWidgetDay.week(meals: meals, plan: planStore.plan) }
    private var watchSnapshot: WatchDaySnapshot {
        WatchDaySnapshot.make(todayMeals: meals.on(.now), favorites: favorites, weights: Array(weights.prefix(1)),
                              plan: planStore.plan)
    }

    func body(content: Content) -> some View {
        content
            .onChange(of: calm, initial: true) { _, calm in GainWidget.writeCalm(calm, to: GainWidget.store) }
            .onChange(of: week, initial: true) { _, days in GainWidget.writeWeek(days, to: GainWidget.store) }
            .onChange(of: watchSnapshot, initial: true) { _, snapshot in WatchLink.shared.send(snapshot) }
            .onAppear {
                WatchLink.shared.activate()
                WatchLink.drain(into: context)
            }
            .onReceive(NotificationCenter.default.publisher(for: WatchLink.didReceive)) { _ in
                WatchLink.drain(into: context)
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { WatchLink.drain(into: context) }
            }
            // Tipp aufs Widget: „Foto“ öffnet die Kamera, sonst „Heute“ (gleicher Weg wie Siri und Kurzbefehle).
            .onOpenURL { url in
                guard url.scheme == GainWidget.Link.scheme else { return }
                ShortcutRouter.shared.request = url.host == "scan" ? .scan : .today
            }
    }
}

extension View {
    func deviceSync() -> some View { modifier(DeviceSync()) }
}
