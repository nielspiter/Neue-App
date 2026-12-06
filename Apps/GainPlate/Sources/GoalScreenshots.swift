import Foundation
import SwiftData

/// Startargumente für Bildschirmfotos von Ziel und Tempo, Zielverlauf, Wochenbudget, Abgleich-Einstellungen,
/// Rückblick und dem Antippen einzelner Werte (Bilder 7i, 7j, 7k). Im normalen Betrieb ohne Wirkung.
extension ScreenshotSupport {
    /// `-showGoal YES`: im Profil ist „Ziel und Tempo“ gleich offen.
    nonisolated static var showsGoalEditor: Bool { UserDefaults.standard.bool(forKey: "showGoal") }
    /// `-showGoalHistory YES`: im Profil ist „Verlauf deiner Ziele“ gleich offen (mit Beispiel-Verlauf).
    nonisolated static var showsGoalHistory: Bool { UserDefaults.standard.bool(forKey: "showGoalHistory") }
    /// `-showBudget YES`: im Profil ist „Wochenbudget“ gleich offen.
    nonisolated static var showsWeekBudget: Bool { UserDefaults.standard.bool(forKey: "showBudget") }
    /// `-budgetPreset weekend`: der Beispielplan verschiebt kcal mit dieser Vorlage (eine Vorlage „Trainingstage“ gibt es
    /// nicht mehr, Entscheidung 30.11.2026, Punkt 4; ein alter Wert „training“ bleibt ohne Wirkung).
    nonisolated static var budgetPreset: WeekBudget.Preset? {
        WeekBudget.Preset(rawValue: UserDefaults.standard.string(forKey: "budgetPreset") ?? "")
    }
    /// `-showGoalMode YES`: im Profil ist „Halten und Sperre“ gleich offen (G-29).
    nonisolated static var showsGoalMode: Bool { UserDefaults.standard.bool(forKey: "showGoalMode") }
    /// `-diaryMove YES` (mit `-diarySelect YES`): im Tagebuch ist „Verschieben“ für die Auswahl gleich offen (G-27).
    nonisolated static var diaryMoves: Bool { UserDefaults.standard.bool(forKey: "diaryMove") }
    /// `-showCheckSettings YES`: im Profil ist „Wochen-Abgleich einstellen“ gleich offen.
    nonisolated static var showsCheckSettings: Bool { UserDefaults.standard.bool(forKey: "showCheckSettings") }
    /// `-openReview YES`: auf „Fortschritt“ ist der Rückblick gleich offen (mit Beispiel-Monaten).
    nonisolated static var opensReview: Bool { UserDefaults.standard.bool(forKey: "openReview") }
    /// `-reviewSpan thisYear|last12|lastYear|last3`: Zeitraum im Rückblick.
    nonisolated static var reviewSpan: ReviewSpan? { ReviewSpan(rawValue: UserDefaults.standard.string(forKey: "reviewSpan") ?? "") }
    /// `-chartSelectDaysAgo 3`: auf einer Detailseite der Einblicke ist der Wert von vor 3 Tagen angetippt.
    nonisolated static var chartSelectDaysAgo: Int? {
        UserDefaults.standard.object(forKey: "chartSelectDaysAgo") == nil ? nil : UserDefaults.standard.integer(forKey: "chartSelectDaysAgo")
    }

    /// Zusätzliche Beispieldaten für diese Bilder; läuft am Ende von `seedIfRequested`.
    static func seedGoalExtras(context: ModelContext, planStore: PlanStore) {
        let calendar = Calendar.current
        if let preset = budgetPreset, var plan = planStore.plan {
            let limits = WeekBudget.limits(dayBase: WeekBudget.dayBase(plan: plan))
            let shift = WeekBudget.preset(preset, amount: 300, limits: limits)
            // Eigene Verteilung; der Trainingstag-Zuschlag bleibt oben drauf (Entscheidung 30.11.2026, Punkt 4).
            let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: .now) ?? .now
            plan = TrainingBudget.settingShift(shift, on: plan, now: thirtyDaysAgo, calendar: calendar)
            planStore.plan = plan
        }
        if showsGoalHistory, let plan = planStore.plan {
            // Beispiel-Verlauf, der beim heutigen Plan endet: Start, Tempo, Wochen-Abgleich, neues Zielgewicht.
            var start = plan
            start.targetWeight = plan.targetWeight - 2
            start.weeklyGainKg = 0.25
            start.kcalTarget = plan.kcalTarget - 200
            var faster = start
            faster.weeklyGainKg = plan.weeklyGainKg
            faster.kcalTarget = plan.kcalTarget - 150
            var checked = faster
            checked.kcalTarget = plan.kcalTarget
            var goal = checked
            goal.targetWeight = plan.targetWeight
            let day = { (offset: Int) in calendar.date(byAdding: .day, value: offset, to: .now) ?? .now }
            GoalHistory.save([
                GoalRecord(date: plan.startDate, kind: .newPlan, plan: start, before: nil),
                GoalRecord(date: day(-16), kind: .pace, plan: faster, before: start),
                GoalRecord(date: day(-9), kind: .weeklyCheck, plan: checked, before: faster),
                GoalRecord(date: day(-2), kind: .goal, plan: goal, before: checked)
            ])
        }
        if opensReview { seedReviewMonths(context: context) }
    }

    /// Sieben Monate Beispiel-Tagebuch und -Wiegungen vor den sechs Beispieltagen, mit Lücken (nicht jeder Tag).
    private static func seedReviewMonths(context: ModelContext) {
        let calendar = Calendar.current
        guard let cutoff = calendar.date(byAdding: .day, value: -60, to: .now) else { return }
        let older = (try? context.fetchCount(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date < cutoff }))) ?? 0
        guard older == 0 else { return }
        let dishes: [(String, Double, Double)] = [
            ("Haferflocken mit Banane und Erdnussbutter", 640, 22), ("Hähnchen mit Reis und Brokkoli", 720, 52),
            ("Skyr mit Beeren", 260, 24), ("Vollkornnudeln mit Hackfleischsoße", 820, 45), ("Rührei mit Brot", 520, 30)
        ]
        for offset in stride(from: 210, through: 7, by: -1) {
            // Etwa fünf von sieben Tagen eingetragen.
            guard offset % 7 != 2, offset % 7 != 5,
                  let day = calendar.date(byAdding: .day, value: -offset, to: .now) else { continue }
            let factor = 0.85 + Double((offset * 37) % 30) / 100
            for (index, hour) in [8, 13, 19].enumerated() {
                let dish = dishes[(offset + index) % dishes.count]
                let date = calendar.date(bySettingHour: hour, minute: 10, second: 0, of: day) ?? day
                let kcal = (dish.1 * factor / 10).rounded() * 10
                context.insert(Meal(date: date, name: dish.0, kcal: kcal, protein: (dish.2 * factor).rounded(),
                                    carbs: kcal * 0.12, fat: kcal * 0.03))
            }
        }
        for offset in stride(from: 210, through: 34, by: -4) {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: .now) else { continue }
            let kg = 61.5 + Double(210 - offset) * 0.025 + (offset % 8 == 0 ? 0.3 : -0.2)
            context.insert(WeightEntry(date: date, kg: (kg * 10).rounded() / 10))
        }
        try? context.save()
    }
}
