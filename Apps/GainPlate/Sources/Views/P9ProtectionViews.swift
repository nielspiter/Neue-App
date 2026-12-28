import SwiftUI
import SwiftData
import PhotoCore

/// Paket P9 „Schutz für alle Ziele“: wendet die Schutzregeln an, sobald neue Wiegungen da sind oder sich Plan, Ziel,
/// Größe oder Schutzfall ändern. Abnehmen regelt weiter `LoseAutoAdjust`; hier gilt alles, was jedes Ziel betrifft:
/// - Zielgewicht prüfen (G-A12): nie unter BMI 18,5, im Schutzfall nie unter dem aktuellen Gewicht.
/// - Ende nach Wirkung (G-A9): Definieren endet unter BMI 18,5, unter BMI 17,5 kommt der Schutzfall dazu.
/// - Bremse auch beim Halten (G-A10): Gewicht fällt zu schnell, GainPlate hebt selbst an (höchstens einmal je Woche),
///   auch bei Sperre, Pause und manuellem Programm, nie im Schutzfall.
struct P9SafetyAdjust: ViewModifier {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @AppStorage(LoseHealthCheck.storageKey) private var loseHealth: String = ""

    func body(content: Content) -> some View {
        let plan: GainPlan? = planStore.plan
        let parts: [String] = [
            String(weights.count),
            String(weights.last?.date.timeIntervalSince1970 ?? 0),
            plan?.phase ?? "gain",
            String(plan?.targetWeight ?? 0),
            String(plan?.heightCm ?? 0),
            Protection(plan: plan).isActive ? "1" : "0",
            String(plan?.kcalTarget ?? 0),
            String(plan?.proteinTarget ?? 0),
            // Von Hand gesetzte kcal je Wochentag: jede Änderung im manuellen Programm wird sofort geprüft.
            String(plan.map { EffectProtection.handKcal($0).reduce(0, +) } ?? 0),
            // Antwort auf die Gesundheitsfrage (erst nach Freigabe des Abnehmens wichtig, `EffectProtection.handLeeway`).
            loseHealth
        ]
        let key: String = parts.joined(separator: "|")
        return content.task(id: key) {
            guard let plan = planStore.plan else { return }
            // „Trifft zu“ und noch die höhere Eiweiß-Stufe (z. B. aus einer früheren Fassung): vorsichtigen Wert setzen.
            if loseHealth == LoseHealthCheck.applies {
                let change: HealthProtein.Change = HealthProtein.change(plan, to: loseHealth)
                if change.plan != plan {
                    HealthProtein.apply(change, planStore: planStore)
                    return
                }
            }
            let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
            let trend: Double? = WeightTrend.smooth(list).last?.kg
            // G-A12: Zielgewicht nach jeder Änderung prüfen.
            let checked: (plan: GainPlan, reason: SafetyNotice.Reason?) = TargetWeightGuard.validated(plan, currentKg: trend)
            if let reason = checked.reason {
                // Im Schutzfall still anheben; die Meldung höchstens alle 30 Tage (`SafetyNotice.note`).
                SafetyNotice.note(reason)
                planStore.plan = checked.plan
                return
            }
            guard !plan.isLosing else { return }
            // G-A9: Ende und Schutzfall nach Wirkung (BMI aus dem Trend).
            if let trendKg = trend, let adjusted = EffectProtection.adjusted(plan, trendKg: trendKg) {
                if let reason = EffectProtection.adjustNotice(old: plan, new: adjusted) { SafetyNotice.save(reason) }
                planStore.plan = adjusted
                return
            }
            // Von Hand gesetztes Tagesziel unter dem Verbrauch: dieselben Grenzen wie beim Abnehmen (Gesundheitsfrage,
            // Alter, Schutzfall, BMI, Tempo), auch ohne Wiegung (dann mit dem Startgewicht).
            let kg: Double = TargetPriority.weightKg(plan: plan, weights: list)
            if let hand = TargetPriority.protected(plan, currentKg: kg) {
                SafetyNotice.save(hand.reason)
                planStore.plan = hand.plan
                return
            }
            let safe: GainPlan = TargetPriority.withSafeSuggestion(plan, currentKg: kg)
            if safe != plan {
                planStore.plan = safe
                return
            }
            // G-A10: höchstens eine Anhebung je Woche (gemeinsam mit der Regel beim Abnehmen).
            guard FastLossRaiseNote.load().map({ !$0.isRecent() }) ?? true else { return }
            guard let check = WeeklyCheck.evaluate(plan: plan, weights: ExpenditureSettings.load().weights(list),
                                                   mealDates: []),
                  let raised = EffectProtection.brakeRaised(plan, check: check) else { return }
            FastLossRaiseNote.save(FastLossRaiseNote(date: .now, deltaKcal: raised.kcalTarget - plan.kcalTarget,
                                                     newTarget: raised.kcalTarget, holding: true))
            planStore.plan = raised
            // GP-0343 (H4): dieses Ziel hat die Schutz-Bremse angehoben.
            Z2TargetRange.noteBrake(target: raised.kcalTarget)
        }
    }
}

extension View {
    func p9SafetyAdjust() -> some View { modifier(P9SafetyAdjust()) }
}

/// Ruhige Meldung auf „Heute“, wenn eine Schutzregel etwas von selbst geändert hat. Keine Farbe als Alarm, kein Lob.
struct SafetyNoticeCard: View {
    @Environment(\.theme) private var theme
    @AppStorage(SafetyNotice.storageKey) private var reason: String = ""

    var body: some View {
        if let notice = SafetyNotice.Reason(rawValue: reason) {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("p9.notice.title"), systemImage: "heart.text.square")
                        .font(theme.font(.headline, weight: .semibold))
                    Text(T(SafetyNotice.textKey(notice))).font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("p9.notice.change")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("all1.ended.ok")) { reason = "" }
                        .buttonStyle(.bordered)
                        .tint(Color.primary)
                }
            }
        }
    }
}
