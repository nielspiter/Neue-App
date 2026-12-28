import SwiftUI
import SwiftData
import Combine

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
    /// GP-0163: Schalter „Zahlen auf dem Sperrbildschirm“ gilt auch für die Komplikationen der Uhr.
    @AppStorage(ProtectionDefaults.lockNumbersKey) private var lockNumbers = ProtectionDefaults.lockNumbers
    /// Paket P7: Wasser für Uhr und Widget-Knopf „+1 Glas“.
    @AppStorage(EverydaySettings.waterOnKey) private var waterOn = EverydaySettings.waterOn
    /// Paket P7: heutige Gläser und die schon gezählten Uhr-Gläser (liegen in einer Tabelle, darum neu gelesen bei
    /// jeder Änderung der App-Einstellungen).
    @State private var water = P7WaterState()

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                  planLocked: planStore.plan?.isGoalLocked ?? false)
    }

    private var waterAllowed: Bool { P7Water.allowed(waterOn: waterOn, gate) }

    private var watchSnapshot: WatchDaySnapshot {
        WatchDaySnapshot.make(todayMeals: meals.on(.now), favorites: favorites, weights: Array(weights.prefix(1)),
                              plan: planStore.plan, gate: gate)
            .withWater(allowed: waterAllowed, glasses: water.glasses, countedIDs: water.countedIDs)
            .withLockNumbers(stored: lockNumbers, gate: gate)
    }

    /// Paket P7: letzte Mahlzeit für den Widget-Knopf „Nochmal“.
    /// GP-0163: Im Schutzfall und zahlenarm ohne Namen; ändert sich der Zustand, wird die Ablage neu geschrieben und ein
    /// schon abgelegter Name damit gelöscht.
    private var lastMeal: WidgetLastMeal? {
        WidgetLastMeal.storable(WidgetLastMeal.latest(in: Array(meals.prefix(40))), hidesName: gate.numberFree)
    }

    /// Paket P7: Was das Widget über Wasser weiß (eingeschaltet und erlaubt, heutige Gläser).
    private var widgetWater: [Int] { [waterAllowed ? 1 : 0, water.glasses] }

    func body(content: Content) -> some View {
        content
            .onChange(of: calm, initial: true) { _, calm in GainWidget.writeCalm(calm, to: GainWidget.store) }
            // Bisher schrieb nur die alte „Heute“-Seite die Tageswerte; in der neuen Oberfläche blieb das Tages-Widget ohne Ziel.
            .onChange(of: GainWidgetPlan(meals: meals, plan: planStore.plan), initial: true) { _, values in
                values?.write(to: GainWidget.store)
            }
            .onChange(of: week, initial: true) { _, days in GainWidget.writeWeek(days, to: GainWidget.store) }
            // Für Siri „Wie steht mein Tag?“ ohne Zahlen: „Du hast heute drei Mahlzeiten eingetragen.“
            .onChange(of: todayMealCount, initial: true) { _, count in
                GainWidget.writeTodayMealCount(count, to: GainWidget.store)
            }
            .onChange(of: watchSnapshot, initial: true) { _, snapshot in WatchLink.shared.send(snapshot) }
            .onAppear {
                WatchLink.shared.activate()
                P7Shots.seedVoiceIfRequested()
                drainAll()
            }
            .onReceive(NotificationCenter.default.publisher(for: WatchLink.didReceive)) { _ in
                drainAll()
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { drainAll() }
            }
            // Paket P7: Widget-Knopf „Nochmal“ und „+1 Glas“ (Ablage der App-Gruppe).
            .onChange(of: lastMeal, initial: true) { _, meal in WidgetActionStore.writeLastMeal(meal, to: GainWidget.store) }
            .onChange(of: widgetWater, initial: true) { _, _ in
                WidgetActionStore.writeWater(on: waterAllowed, glasses: water.glasses, to: GainWidget.store)
            }
            // Gläser liegen in den App-Einstellungen: bei jeder Änderung dort neu lesen (gleiche Werte ändern nichts).
            .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification).receive(on: RunLoop.main)) { _ in
                refreshWater()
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

    /// Einträge von Uhr und Widget übernehmen. Wartet ein Diktat von der Uhr, öffnet sich das Blatt „Eintragen“
    /// mit dem Text im Feld „Beschreiben“ (Paket P7).
    private func drainAll() {
        WatchLink.drain(into: context)
        WidgetActionDrain.drain(into: context)
        refreshWater()
        if WatchVoiceInbox.hasPending() { ShortcutRouter.shared.request = .quickAdd }
    }

    private func refreshWater() {
        let fresh = P7WaterState.current()
        if fresh != water { water = fresh }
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
