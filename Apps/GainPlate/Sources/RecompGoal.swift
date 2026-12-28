import Foundation

// Paket Körperumbau (Entscheidung des Inhabers 4.12.2026): viertes sichtbares Ziel neben Aufbauen, Halten, Abnehmen.
//
// Körperumbau rechnet genau wie Halten: Phase `maintain`, Tempo 0 kg je Woche, Tagesziel beim Erhalt, kein verstecktes
// Minus, Wochen-Abgleich wie beim Halten. Gespeichert wird nur ein Merker am Plan (`GainPlan.goalFocus == "recomp"`),
// damit jede Rechnung und jede Schutzregel (P9, `EffectProtection`, `Protection`, `ProtectionGate`, `SafetyNotice`)
// Körperumbau von selbst wie Halten behandelt. Ältere Sicherungen ohne Merker lesen sich unverändert.
//
// Anders ist nur, was im Vordergrund steht: Eiweiß zuerst, Maße und Fotos im Fortschritt sichtbar. Keine Versprechen:
// nie „Fett verlieren“ oder „Muskeln aufbauen“, keine Erfolgs- oder Gesundheitsaussage.

extension GainPlan {
    /// Körperumbau gewählt (Merker am Plan, nur zusammen mit der Phase Halten wirksam).
    var isRecomp: Bool { isMaintaining && goalFocus == RecompGoal.raw }
}

enum RecompGoal {
    /// Gespeicherter Wert in `GainPlan.goalFocus` und Antwort im Fragebogen (`answers["goal"]`).
    static let raw = "recomp"

    /// Eiweiß je kg beim Körperumbau: die höhere Stufe, die GainPlate schon hat (Trainingserfahrung „mehr als zwei
    /// Jahre“, `TrainingExperience.experienced`). Keine neue Zahl; im Profil frei änderbar („Ziele anpassen“).
    /// Quelle für 2,0 g/kg (Messlatte Nr. 38), siehe auch `TrainingExperience.effect`:
    /// - Jäger R, Kerksick CM, Campbell BI et al. International Society of Sports Nutrition Position Stand: protein and
    ///   exercise. J Int Soc Sports Nutr. 2017;14:20. doi:10.1186/s12970-017-0177-8 (PMC5477153), Position 2:
    ///   „1.4–2.0 g protein/kg body weight/day … sufficient for most exercising individuals“. 2,0 = oberes Ende.
    /// - Morton RW, Murphy KT, McKellar SR et al. Br J Sports Med. 2018;52(6):376–384. doi:10.1136/bjsports-2017-097608
    ///   (PMC5867436): Knickpunkt 1,62 g/kg/Tag, 95-%-Konfidenzintervall 1,03–2,20. 2,0 liegt in diesem Intervall.
    static var proteinPerKg: Double { TrainingExperience.effect(.experienced, goal: .maintain).proteinPerKg }

    /// Kurzangabe der Quellen für „Quellen und Methoden“ (in beiden Sprachen gleich, wie „DGE (D-A-CH) · EFSA“).
    static let proteinSources: String =
        "Jäger et al., J Int Soc Sports Nutr 2017;14:20, doi:10.1186/s12970-017-0177-8 · "
        + "Morton et al., Br J Sports Med 2018;52:376–384, doi:10.1136/bjsports-2017-097608 · "
        + "WHO, Obesity and overweight (BMI ≥ 30)"

    /// Ab diesem BMI erhöht Körperumbau das Eiweiß nicht von selbst. Quelle: WHO, „Obesity and overweight“, fact sheet:
    /// BMI ≥ 30 = Adipositas (obesity). Grund: Die Quellen oben (ISSN 2017, Morton 2018) nennen g je kg Körpergewicht
    /// für Menschen, die trainieren, und rechnen nicht auf ein hohes Körpergewicht um; darum erhöht GainPlate ab
    /// BMI 30 nicht.
    static let raiseBelowBMI = 30.0

    /// Erhöht Körperumbau das Eiweiß? Nur wenn alles zutrifft: kein Schutzfall, Gesundheitsfrage mit „Nichts davon“
    /// beantwortet (`LoseHealthCheck.none`; ohne Antwort oder bei „trifft zu“ nicht) und BMI unter `raiseBelowBMI`.
    /// Sonst bleibt das Eiweiß wie beim Halten (Hinweis `recomp.protein.kept`).
    static func raisesProtein(weightKg: Double, heightCm: Double, protected: Bool, healthAnswer: String?) -> Bool {
        guard !protected, healthAnswer == LoseHealthCheck.none else { return false }
        let bmi: Double = GainPlan.bmi(weight: weightKg, heightCm: heightCm)
        return bmi > 0 && bmi < raiseBelowBMI
    }

    static func raisesProtein(plan: GainPlan, healthAnswer: String?) -> Bool {
        raisesProtein(weightKg: plan.referenceWeightKg, heightCm: plan.heightCm,
                      protected: Protection(plan: plan).isActive, healthAnswer: healthAnswer)
    }

    /// Wird Körperumbau als eigenes Ziel angezeigt? Nur beim Halten und ohne Schutzfall; im Schutzfall sieht und rechnet
    /// alles wie Halten (keine Betonung von Maßen oder Körper-Veränderungen).
    static func isActive(_ plan: GainPlan?) -> Bool {
        guard let plan, plan.isRecomp else { return false }
        return !Protection(plan: plan).isActive
    }

    /// Angeboten, wo Halten angeboten wird: aus Aufbauen oder Halten, nie in einem Schutzfall (gleiche Regel wie
    /// `Protection.allowsMaintainPhase`). Unabhängig von `LoseRules.released`: Körperumbau ist kein Abnehmen.
    static func offered(plan: GainPlan?) -> Bool {
        guard let plan else { return true }
        guard plan.currentPhase == .gain || plan.isMaintaining else { return false }
        return Protection.allowsMaintainPhase(plan: plan)
    }

    /// Eiweiß in g für ein Gewicht: höhere Stufe, nie weniger als vorher.
    static func protein(current: Double, weightKg: Double) -> Double {
        max(current, (max(weightKg, 1) * proteinPerKg).rounded())
    }

    /// Körperumbau beginnen. Aus Aufbauen genau wie `GoalModes.startMaintaining` (Tagesziel beim Erhalt), aus Halten
    /// ändert sich am Tagesziel nichts. Im geführten Programm geht Eiweiß nur auf die höhere Stufe, wenn
    /// `raisesProtein` zutrifft; die kcal bleiben, die Kohlenhydrate rechnen sich nach. Sonst Eiweiß wie Halten.
    static func start(_ plan: GainPlan, maintenanceKcal: Double, now: Date = .now,
                      healthAnswer: String? = LoseHealthCheck.answer()) -> GainPlan {
        guard offered(plan: plan) else { return plan }
        var p: GainPlan = plan.currentPhase == .gain
            ? GoalModes.startMaintaining(plan, maintenanceKcal: maintenanceKcal, now: now)
            : plan
        guard p.isMaintaining else { return plan }
        p.goalFocus = raw
        guard p.style == .guided, GoalModes.adjustsKcal(p) else { return p }
        let raised: Double = protein(current: p.proteinTarget, weightKg: p.referenceWeightKg)
        // Beide Werte merken, auch wenn die höhere Stufe wegen der Gesundheits-Angabe nicht gilt (`HealthProtein`).
        if raisesProtein(plan: p, healthAnswer: LoseHealthCheck.none), raised > p.proteinTarget {
            p.proteinBeforeRaise = p.proteinTarget
            p.proteinRaised = raised
        }
        p.dropSuggestion(.protein)
        // Ein selbst gesetztes Eiweiß bleibt; die Seite bietet die höhere Stufe danach an (`HealthProtein.noteRecompStart`).
        if raisesProtein(plan: p, healthAnswer: healthAnswer), !p.own.contains(.protein) {
            p.proteinTarget = raised
            p.carbsTarget = GoalModes.carbs(kcal: p.kcalTarget, plan: p)
        }
        return p
    }

    /// Zurück zu „Halten“ ohne Fokus. Ziele bleiben, wie sie sind (auch das Eiweiß: eigene Wahl im Profil).
    static func end(_ plan: GainPlan) -> GainPlan {
        guard plan.goalFocus != nil else { return plan }
        var p = plan
        p.goalFocus = nil
        return p
    }

    /// Phasen-Pille auf „Heute“: „Körperumbau · Woche 3“. `nil`, wenn Körperumbau nicht aktiv ist (dann gilt
    /// `Protection.phaseLabel` wie bisher, im Schutzfall neutral „Dein Plan“).
    static func phaseLabel(plan: GainPlan?, on date: Date, calendar: Calendar = .current) -> String? {
        guard let plan, isActive(plan), let week = plan.week(on: date, calendar: calendar) else { return nil }
        return T("recomp.phase", week)
    }

    /// Alle Texte des Pakets (für die Prüfung auf Versprechen in den Tests).
    static let textKeys: [String] = [
        "recomp.q.title", "recomp.q.sub", "recomp.line", "recomp.fact", "recomp.phase", "recomp.status",
        "recomp.status.locked", "recomp.badge", "recomp.now", "recomp.card.title", "recomp.card.d", "recomp.start",
        "recomp.switch", "recomp.end", "recomp.end.d", "recomp.protein", "recomp.protein.kept", "recomp.history", "recomp.progress.title",
        "recomp.progress.open", "recomp.plan.subtitle"
    ]
}
