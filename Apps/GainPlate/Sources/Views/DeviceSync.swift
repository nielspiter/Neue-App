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
    private var todayMealCount: Int { meals.on(.now).count }
    private var week: [GainWidgetDay] { GainWidgetDay.week(meals: meals, plan: planStore.plan) }
    /// Zahlenarm (AD-ZAHL): gelesen, damit die Uhr bei jedem Wechsel neu bekommt, was sie zeigen darf (F5).
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    private var watchSnapshot: WatchDaySnapshot {
        let gate: GateState = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                                        planLocked: planStore.plan?.isGoalLocked ?? false)
        return WatchDaySnapshot.make(todayMeals: meals.on(.now), favorites: favorites, weights: Array(weights.prefix(1)),
                                     plan: planStore.plan, gate: gate)
    }

    func body(content: Content) -> some View {
        content
            .onChange(of: calm, initial: true) { _, calm in GainWidget.writeCalm(calm, to: GainWidget.store) }
            .onChange(of: week, initial: true) { _, days in GainWidget.writeWeek(days, to: GainWidget.store) }
            // Für Siri „Wie steht mein Tag?“ ohne Zahlen: „Du hast heute drei Mahlzeiten eingetragen.“
            .onChange(of: todayMealCount, initial: true) { _, count in
                GainWidget.writeTodayMealCount(count, to: GainWidget.store)
            }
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
            // Seit F5 auch Direktlinks `gainplate://open/<ID>` auf Bildschirm-IDs aus C0, vorher geprüft (V3).
            .onOpenURL { url in
                guard url.scheme == GainWidget.Link.scheme else { return }
                route(DeepLink.resolve(url, gate: GateState.current(plan: planStore.plan)))
            }
            // Nur für Bildschirmfotos (`-openLink <ID>`): derselbe geprüfte Weg wie ein Direktlink.
            .task {
                guard let screen = ScreenshotSupport.openLink else { return }
                try? await Task.sleep(nanoseconds: 600_000_000)
                route(DeepLink.resolve(screen: screen, gate: GateState.current(plan: planStore.plan)))
            }
    }

    private func route(_ resolution: DeepLink.Resolution) {
        switch resolution {
        case .open(let screen):
            if screen == .camera {
                ShortcutRouter.shared.request = .scan
            } else if screen == .today {
                ShortcutRouter.shared.request = .today
            } else {
                ShortcutRouter.shared.request = .screen(screen)
            }
        case .todayNeutral:
            ShortcutRouter.shared.request = .neutral
        }
    }
}

extension View {
    func deviceSync() -> some View { modifier(DeviceSync()) }
}
