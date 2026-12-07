import SwiftUI
import SwiftData
import ActivityKit

/// GP-0132 (Inventar Nr. 94): Live-Aktivität „Noch offen heute“ (Sperrbildschirm, Dynamic Island). Ab Werk aus, nur nach
/// eigener Wahl in Profil › Ich › Einstellungen. Nur Stufe 2, nie im Schutzfall und nie in der zahlenarmen Ansicht
/// (gleiche Regel wie das Sperrbildschirm-Widget, `.lockWidget`). Kein Netz, keine Push-Aktualisierung: die App setzt die
/// Werte selbst, wenn sich Einträge, Ziel oder Zustand ändern, und beendet sie, sobald sie nicht mehr erlaubt ist.
enum Z2LiveActivity {
    /// Eigener Schlüssel, lokal gespeichert.
    static let defaultsKey = "z2.liveActivity"

    /// Darf es die Live-Aktivität (und den Schalter) geben?
    static func isAllowed(gate: GateState, defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults) && !gate.protection && ProtectionGate.showsNumbers(.lockWidget, gate)
    }

    /// Erlaubt, eingeschaltet und mit Plan.
    static func isWanted(gate: GateState, hasPlan: Bool, defaults: UserDefaults = .standard) -> Bool {
        hasPlan && isAllowed(gate: gate, defaults: defaults) && defaults.bool(forKey: defaultsKey)
    }

    /// iOS lässt Live-Aktivitäten für diese App zu (Einstellung der Person in iOS).
    static var systemAllows: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }

    /// Starten, aktualisieren oder beenden. Läuft nur im Vordergrund (iOS startet Live-Aktivitäten nur von dort).
    @MainActor
    static func sync(eaten: Double, target: Double, protein: Double, wanted: Bool, now: Date = .now,
                     calendar: Calendar = .current) {
        let running = Activity<KcalActivityAttributes>.activities
        guard wanted, let values = KcalActivityValues.make(eaten: eaten, target: target, protein: protein) else {
            endAll()
            return
        }
        let state = KcalActivityAttributes.ContentState(remaining: values.remaining, eaten: values.eaten,
                                                        target: values.target, protein: values.protein)
        // Ab Mitternacht gelten die Werte als veraltet (iOS zeigt sie dann gedimmt), bis die App neu rechnet.
        let stale: Date? = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))
        let content = ActivityContent(state: state, staleDate: stale)
        if let first = running.first {
            Task { await first.update(content) }
            for extra in running.dropFirst() {
                Task { await extra.end(nil, dismissalPolicy: .immediate) }
            }
        } else if systemAllows {
            _ = try? Activity<KcalActivityAttributes>.request(attributes: KcalActivityAttributes(), content: content,
                                                              pushType: nil)
        }
    }

    static func endAll() {
        for activity in Activity<KcalActivityAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }
}

/// Hält die Live-Aktivität auf dem Stand (an der Wurzel neben `deviceSync`). Liest nur die heutigen Mahlzeiten.
struct Z2LiveActivitySync: ViewModifier {
    @Environment(PlanStore.self) private var planStore
    @Environment(\.scenePhase) private var scenePhase
    @Query private var meals: [Meal]
    @AppStorage(Z2LiveActivity.defaultsKey) private var on = false
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    init() {
        let start: Date = Calendar.current.startOfDay(for: .now)
        _meals = Query(filter: #Predicate<Meal> { $0.date >= start }, sort: \Meal.date)
    }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                  planLocked: planStore.plan?.isGoalLocked ?? false)
    }

    private var todayMeals: [Meal] { meals.on(.now) }

    private var wanted: Bool { Z2LiveActivity.isWanted(gate: gate, hasPlan: planStore.plan != nil) }

    /// Ändert sich, sobald sich etwas Sichtbares ändert.
    private var syncKey: String {
        let totals = todayMeals.totals
        let target = DayTargets.make(plan: planStore.plan, on: .now).kcal
        return "\(on)|\(wanted)|\(Int(totals.kcal.rounded()))|\(Int(totals.protein.rounded()))|\(Int(target.rounded()))"
    }

    func body(content: Content) -> some View {
        content
            .onChange(of: syncKey, initial: true) { _, _ in sync() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { sync() }
            }
    }

    private func sync() {
        let totals = todayMeals.totals
        let target = DayTargets.make(plan: planStore.plan, on: .now).kcal
        Z2LiveActivity.sync(eaten: totals.kcal, target: target, protein: totals.protein, wanted: wanted)
    }
}

extension View {
    /// GP-0132: Live-Aktivität (nur Stufe 2, nur nach eigener Wahl).
    func z2LiveActivitySync() -> some View { modifier(Z2LiveActivitySync()) }
}

/// Schalter in Profil › Ich › Einstellungen (nur Stufe 2, nie im Schutzfall, nie zahlenarm).
struct Z2LiveActivitySection: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(Z2LiveActivity.defaultsKey) private var on = false
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    var body: some View {
        let gate = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                             planLocked: planStore.plan?.isGoalLocked ?? false)
        if Z2LiveActivity.isAllowed(gate: gate), planStore.plan != nil {
            Section {
                Toggle(isOn: $on) {
                    Text(T("gp132.live.toggle"))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(minHeight: 44)
            } header: {
                Text(T("gp132.live.title"))
            } footer: {
                Text(Z2LiveActivity.systemAllows ? T("gp132.live.footer") : T("gp132.live.footer.off"))
            }
        }
    }
}
