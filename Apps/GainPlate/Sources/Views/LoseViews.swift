import SwiftUI
import SwiftData
import PhotoCore

/// Abnehmen: Regeln, die sich aus Tagebuch und Waage ergeben (Prüfer 3.12.2026, Auflagen 1, 3 und 6).
extension LoseRules {
    /// Tage der letzten sieben vollen Tage (ohne heute), die eingetragen, nicht als unvollständig markiert und unter der
    /// Untergrenze sind. Ab `underFloorAlertDays` gibt es einen ruhigen Hinweis mit Hilfe und dem Angebot „Halten“.
    static let underFloorAlertDays = 3

    /// Paket P9 (G-A11, fehlende Einträge sind nie null): Ein Tag mit sehr wenig eingetragen (unter der Hälfte des
    /// Tagesziels, `DayCompleteness.askBelowShare`) ist vermutlich nur lückenhaft erfasst und zählt nur, wenn er als
    /// vollständig bestätigt ist. `target` gibt das Tagesziel; ohne Angabe gilt diese Prüfung nicht.
    static func underFloorDays(meals: [Meal], marks: [String: Bool], floorKcal: Double, now: Date = .now,
                               calendar: Calendar = .current, target: ((Date) -> Double)? = nil) -> Int {
        let today: Date = calendar.startOfDay(for: now)
        guard let start = calendar.date(byAdding: .day, value: -7, to: today) else { return 0 }
        let byDay: [Date: [Meal]] = Dictionary(grouping: meals.filter { $0.date >= start && $0.date < today }) {
            calendar.startOfDay(for: $0.date)
        }
        return byDay.filter { day, list in
            let mark: Bool? = marks[DayCompleteness.dayKey(day, calendar: calendar)]
            let kcal: Double = list.totals.kcal
            guard mark != false, kcal < floorKcal else { return false }
            if mark != true, let target {
                let goal: Double = target(day)
                if goal > 0 && kcal < goal * DayCompleteness.askBelowShare { return false }
            }
            return true
        }.count
    }

    static func showsUnderFloorHint(plan: GainPlan?, meals: [Meal], marks: [String: Bool], currentKg: Double,
                                    now: Date = .now) -> Bool {
        guard let plan, plan.isLosing else { return false }
        let floor: Double = KcalFloor.kcal(plan: plan, currentKg: currentKg)
        return underFloorDays(meals: meals, marks: marks, floorKcal: floor, now: now,
                              target: { plan.kcalTarget(on: $0) }) >= underFloorAlertDays
    }
}

/// Wendet Auflage 1 und 3 an, sobald neue Wiegungen da sind: am Ziel oder unter BMI 18,5 endet das Abnehmen (zu Halten,
/// ohne Feier), unter 17,5 kommt der Schutzfall dazu, unter BMI 22 wird das Tempo gedrosselt.
struct LoseAutoAdjust: ViewModifier {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]

    func body(content: Content) -> some View {
        let key: String = "\(weights.count)-\(weights.last?.date.timeIntervalSince1970 ?? 0)-\(planStore.plan?.isLosing == true)"
        return content.task(id: key) {
            guard let plan = planStore.plan, plan.isLosing,
                  let trend = WeightTrend.smooth(weights.map { (date: $0.date, kg: $0.kg) }).last?.kg else { return }
            if let adjusted = LoseRules.adjusted(plan, trendKg: trend) {
                if let reason = LoseRules.endReason(plan, trendKg: trend) { LoseEndedNotice.save(reason) }
                planStore.plan = adjusted
                return
            }
            // Zu schnelle Abnahme (Prüfer 3.12.2026): selbsttätig anheben, höchstens einmal je Woche, mit Grund.
            guard FastLossRaiseNote.load().map({ !$0.isRecent() }) ?? true else { return }
            let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
            guard let check = WeeklyCheck.evaluate(plan: plan, weights: ExpenditureSettings.load().weights(list),
                                                   mealDates: []),
                  let raised = LoseRules.fastLossRaised(plan, check: check) else { return }
            FastLossRaiseNote.save(FastLossRaiseNote(date: .now, deltaKcal: raised.kcalTarget - plan.kcalTarget,
                                                     newTarget: raised.kcalTarget))
            planStore.plan = raised
            Z2TargetRange.noteBrake(target: raised.kcalTarget)
        }
    }
}

extension LoseRules {
    /// Zu schnelle Abnahme: Plan mit angehobenem Ziel (Schutzregel, gilt auch bei gesperrtem Ziel, pausiertem Abgleich
    /// und manuellem Programm; der Nutzer kann das Ziel danach im Plan ändern). nil, wenn nichts anzuheben ist.
    static func fastLossRaised(_ plan: GainPlan, check: WeeklyCheck) -> GainPlan? {
        guard plan.isLosing, check.fastLoss, check.safetyRaiseKcal > 0 else { return nil }
        var p: GainPlan = plan
        p.kcalTarget = min(plan.kcalTarget + check.safetyRaiseKcal, ProgramRules.kcalRange.upperBound)
        guard p.kcalTarget > plan.kcalTarget else { return nil }
        p.carbsTarget = GoalModes.carbs(kcal: p.kcalTarget, plan: plan)
        return p
    }
}

/// Wann und um wie viel GainPlate wegen zu schneller Abnahme angehoben hat (nur auf diesem iPhone).
struct FastLossRaiseNote: Codable, Equatable {
    static let storageKey = "gain.lose.fastRaise"
    let date: Date
    let deltaKcal: Double
    let newTarget: Double
    /// Paket P9 (G-A10): `true`, wenn die Bremse bei einem anderen Ziel als Abnehmen angehoben hat (Halten, Definieren).
    /// Ältere Einträge ohne Angabe stammen vom Abnehmen.
    var holding: Bool? = nil

    /// Eine Woche lang gilt die Anhebung als frisch: keine zweite, und der Abgleich zeigt den Grund statt eines Knopfs.
    func isRecent(now: Date = .now) -> Bool { now.timeIntervalSince(date) < 7 * 86_400 }

    static func load(defaults: UserDefaults = .standard) -> FastLossRaiseNote? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(FastLossRaiseNote.self, from: data)
    }

    static func save(_ note: FastLossRaiseNote, defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(note) { defaults.set(data, forKey: storageKey) }
    }

    /// Frische Anhebung beim laufenden Ziel, sonst nil: beim Abnehmen die Anhebung wegen zu schneller Abnahme, bei jedem
    /// anderen Ziel die Bremse (Paket P9). Höchstens eine Anhebung je Woche, gleich aus welchem Grund.
    static func recent(plan: GainPlan?, now: Date = .now) -> FastLossRaiseNote? {
        guard let plan, let note = load(), note.isRecent(now: now) else { return nil }
        return plan.isLosing == !(note.holding ?? false) ? note : nil
    }

    /// Text-Schlüssel für Grund und Erklärung.
    var reasonKey: String { holding == true ? "p9.weekly.falling" : "all1.weekly.fastLoss" }
    var changeKey: String { holding == true ? "p9.weekly.raised.change" : "all1.weekly.raised.change" }
}

extension View {
    func loseAutoAdjust() -> some View { modifier(LoseAutoAdjust()) }
}

/// Ruhiger Hinweis auf „Heute“ (Auflage 6): mehrere Tage unter der Untergrenze. Keine Farbe als Alarm, kein Vorwurf.
struct UnderFloorHintCard: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(\.theme) private var theme
    @State private var showHelp = false
    let maintenanceKcal: Double

    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("all1.under.title"), systemImage: "heart.text.square")
                    .font(theme.font(.headline, weight: .semibold))
                Text(T("all1.under.d")).font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Button(T("all1.lose.hold")) {
                        guard let plan = planStore.plan else { return }
                        planStore.plan = GoalModes.endLosing(plan, maintenanceKcal: maintenanceKcal)
                        Haptics.success()
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.primary)
                    Button(T("all1.under.help")) { showHelp = true }
                        .buttonStyle(.borderless)
                        .tint(Color.primary)
                }
            }
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView(onClose: { showHelp = false }) }
        }
    }
}

/// Ruhige Meldung, wenn das Abnehmen von selbst endet (Prüfer 3.12.2026, Punkt d): keine Feier, kein Lob, nur was sich
/// ändert. Liegt bis „Verstanden“ auf diesem iPhone.
enum LoseEndedNotice {
    static let storageKey = "gain.lose.ended"

    static func save(_ reason: LoseRules.EndReason, defaults: UserDefaults = .standard) {
        defaults.set(reason.rawValue, forKey: storageKey)
    }

    static func current(defaults: UserDefaults = .standard) -> LoseRules.EndReason? {
        LoseRules.EndReason(rawValue: defaults.string(forKey: storageKey) ?? "")
    }

    static func textKey(_ reason: LoseRules.EndReason) -> String {
        reason == .goal ? "all1.ended.goal" : "all1.ended.floor"
    }
}

struct LoseEndedCard: View {
    @Environment(\.theme) private var theme
    @AppStorage(LoseEndedNotice.storageKey) private var reason: String = ""

    var body: some View {
        if let ended = LoseRules.EndReason(rawValue: reason) {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("all1.ended.title"), systemImage: "equal.circle")
                        .font(theme.font(.headline, weight: .semibold))
                    Text(T(LoseEndedNotice.textKey(ended))).font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("all1.ended.change")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("all1.ended.ok")) { reason = "" }
                        .buttonStyle(.bordered)
                        .tint(Color.primary)
                }
            }
        }
    }
}
