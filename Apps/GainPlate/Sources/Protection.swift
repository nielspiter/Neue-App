import Foundation

/// Schutzfälle aus dem Fragebogen (G-14): niedriger BMI beim Start (`lowBMI`) und Essstörung in der Vorgeschichte oder
/// „möchte ich nicht sagen“ (`edCaution`). Schutz geht vor Tageskarte, Wochen-Abgleich und Auffüll-Ideen.
/// Reine Regeln ohne Ansicht, damit jeder Ort dieselbe Antwort bekommt und die Tests sie festhalten (SOLL.md, „Schutzfälle (G-14)“).
enum Protection: Equatable {
    case none, lowBMI, edCaution, both

    init(plan: GainPlan?) {
        switch (plan?.lowBMI ?? false, plan?.edCaution ?? false) {
        case (true, true): self = .both
        case (true, false): self = .lowBMI
        case (false, true): self = .edCaution
        case (false, false): self = .none
        }
    }

    var isActive: Bool { self != .none }
    var hasLowBMI: Bool { self == .lowBMI || self == .both }
    var hasEDCaution: Bool { self == .edCaution || self == .both }

    /// Heute: Essens-Idee, „Als gegessen eintragen“, „Noch X kcal bis zum Ziel“ und der Wochenplan als Einstieg.
    /// In jedem Schutzfall nicht; dort steht eine ruhige Karte mit Hinweis und Hilfe.
    static func allowsFoodSuggestions(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Wochen-Abgleich: Vorschlag für ein neues Kalorienziel (mehr oder weniger). In jedem Schutzfall nie,
    /// nur die neutrale Angabe zur Waage und was eingetragen ist.
    static func allowsGoalSuggestion(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Fortschritt, „Einblicke“: welche Kacheln es gibt. In jedem Schutzfall ohne Energiebilanz („Überschuss“) und
    /// ohne Zielfortschritt; dort bleiben nur neutrale Werte (Verbrauch, Gewichtstrend, Durchschnitte). Zielfortschritt
    /// braucht einen Plan.
    static func insightMetrics(plan: GainPlan?) -> [InsightMetric] {
        InsightMetric.allCases.filter { metric in
            switch metric {
            case .energyBalance: return showsInsightComparisons(plan: plan)
            case .goalProgress: return plan != nil && showsInsightComparisons(plan: plan)
            default: return true
            }
        }
    }

    /// Einblicke: Ziellinie, Zielbereich, „am Ziel“ und jede Bilanz gegen Verbrauch oder Ziel. In jedem Schutzfall nicht
    /// (kein Vergleich mit dem Plan, kein Überschuss, wie beim Wochen-Abgleich).
    static func showsInsightComparisons(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Nach Foto oder Text: „Teller aufwerten“ und der Tipp zum Zunehmen. Bei Essstörung nicht (kein „iss mehr“).
    /// Bei niedrigem BMI allein bleiben sie, weil Zunehmen dort ärztlich begleitet gewollt ist.
    /// Seit 3.12.2026 (alle Ziele): nur beim Aufbau, nie beim Halten, Definieren oder Abnehmen.
    static func allowsEatMoreNudges(plan: GainPlan?) -> Bool {
        !Protection(plan: plan).hasEDCaution && (plan?.currentPhase ?? .gain) == .gain
    }

    /// Feier „Ziel erreicht“ nach dem Eintragen. Bei Essstörung nicht: kein Lob für erreichte Kalorien.
    /// Beim Abnehmen nie (keine Belohnung rund ums Wenig-Essen, 3.12.2026).
    static func allowsGoalCelebration(plan: GainPlan?) -> Bool {
        !Protection(plan: plan).hasEDCaution && !(plan?.isLosing ?? false)
    }

    /// „Serie: N Tage“ unter der ersten Karte auf „Heute“. In jedem Schutzfall nicht: kein Zähl-Druck (Prüfung 30.11.).
    /// Seit G-31 auch in der Pause nicht (gleiche Regel wie Abzeichen, `CareRules.showsStreak`).
    static func showsStreak(plan: GainPlan?) -> Bool { CareRules.showsStreak(state: CareState.current(plan: plan)) }

    /// Kalorien und Eiweiß unter „Oft gegessen“ auf „Heute“. In jedem Schutzfall nur die Namen: Eintragen mit einem
    /// Tipp geht weiter, aber ohne Zahlen auf dem ersten Bildschirm (Prüfung 30.11.).
    static func showsQuickPickNumbers(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Suche im Blatt „Eintragen“: „Passt zu dieser Uhrzeit“ (Vorschläge aus dem eigenen Verlauf). In jedem Schutzfall
    /// nicht: das wäre eine Essens-Idee zur Uhrzeit. Suchen, Verlauf und Favoriten bleiben.
    static func showsTimeSuggestions(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Kopf von „Heute“: Umschalter „Gegessen / Noch offen“. In jedem Schutzfall nicht, dort steht nur, was gegessen ist
    /// (keine Restzahlen, kein „Ziel erreicht“).
    static func showsRemainingToggle(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Kopf von „Heute“: Seite „Bilanz“ (Schnitt gegen Ziel über 7 oder 30 Tage). In jedem Schutzfall nicht: kein Abgleich
    /// mit dem Ziel auf dem ersten Bildschirm.
    static func showsBalancePage(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Gewohnheiten: Raster „Wiegen“. Bei Essstörung nicht (kein Blick aufs Wiegen als Gewohnheit); das Raster
    /// „Tagebuch“ bleibt, ohne Serie und ohne Druck.
    static func showsWeighHabit(plan: GainPlan?) -> Bool { !Protection(plan: plan).hasEDCaution }

    /// Nährstoff-Übersicht: Richtwerte je Nährstoff (Füllstand, „erreicht“, „unter Richtwert“, Zahl erreichter Richtwerte)
    /// und der Knopf zum Bearbeiten. In jedem Schutzfall nicht: dort nur, was gegessen und bekannt ist, ohne Soll und
    /// ohne Druck. Werte, Datenlage, Verlauf, Quellen und Tageszeit bleiben (neutral, keine Essens-Idee).
    static func showsNutrientTargets(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Körper-Karten (Körperfett, Maße, Tagesansicht): Veränderungen („+1,5 cm seit …“), Verlaufskurven und der Vergleich
    /// zweier Tage. Bei Essstörung nicht: kein Blick auf Körper-Veränderungen als Zahl oder Kurve; Eintragen und die
    /// einzelnen Werte bleiben (Zeilen 157–162 des Abgleichs, 30.11.).
    static func showsBodyChanges(plan: GainPlan?) -> Bool { !Protection(plan: plan).hasEDCaution }

    /// Einmaliges Angebot „Gewichte aus Apple Health übernehmen“ im Fortschritt. In jedem Schutzfall nicht von sich aus
    /// (kein Anstoß zum Blick auf die Waage); die Einstellung im Profil bleibt.
    static func offersHealthImport(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Erinnerungen (G-A18): welche Mitteilung zu welcher Zeit.
    enum Reminder: CaseIterable { case lunch, dinner, weight }

    /// Text-Schlüssel einer Erinnerung. In jedem Schutzfall ein ruhiger Text ohne „was dir noch fehlt“, ohne Zahl
    /// und ohne Aufforderung, mehr zu essen; ohne Schutzfall der gewohnte Text.
    /// Seit G-31 entscheidet `CareRules` für alle Flächen; hier ohne Pause (die liest `MealReminders` aus den Einstellungen).
    static func reminderKey(_ reminder: Reminder, plan: GainPlan?) -> String {
        CareRules.reminderKey(reminder, state: CareState(plan: plan))
    }

    static func reminderText(_ reminder: Reminder, plan: GainPlan?) -> String { T(reminderKey(reminder, plan: plan)) }

    /// Nach der ersten Mahlzeit von sich aus fragen „Soll GainPlate erinnern?“: in einem Schutzfall nicht.
    /// Wer möchte, schaltet Erinnerungen im Profil selbst ein (dann mit ruhigem Text).
    static func offersReminders(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Hinweis mit Hilfe-Adressen: beim ersten Start (Plan), nach einer Zieländerung (Profil), auf „Heute“.
    static func showsSafetyNote(plan: GainPlan?) -> Bool { Protection(plan: plan).isActive }

    /// Wie die Phase oben auf „Heute“ heißt: sonst „Aufbau · Woche 3“, in jedem Schutzfall neutral „Dein Plan · Woche 3“
    /// (kein Druck-Wort wie Aufbau oder Bulk). Seit 3.12.2026 je Phase: Aufbau, Halten, Definieren, Abnehmen.
    enum PhaseWording: Equatable { case bulk, neutral }

    static func phaseWording(plan: GainPlan?) -> PhaseWording {
        Protection(plan: plan).isActive ? .neutral : .bulk
    }

    /// Text der Phasen-Pille für ein Datum; `nil` ohne Plan oder vor dem Starttag.
    static func phaseLabel(plan: GainPlan?, on date: Date, calendar: Calendar = .current) -> String? {
        guard let plan, let week = plan.week(on: date, calendar: calendar) else { return nil }
        switch phaseWording(plan: plan) {
        // Seit 3.12.2026 (alle Ziele): je Phase eigenes Wort, nie „Aufbau“ beim Halten oder Abnehmen.
        case .bulk:
            switch plan.currentPhase {
            case .gain: return T("phase.bulk", week)
            case .maintain: return T("all1.phase.maintain", week)
            case .define: return T("all1.phase.define", week)
            case .lose: return T("all1.phase.lose", week)
            }
        // Schutzfall ohne Programmzähler (Gegenlesen Aufgaben-2, Abschnitt 3): nur „Dein Plan“.
        case .neutral: return T("astra2.phase.plan")
        }
    }

    /// Text des Hinweises; bei beiden Fällen beide Sätze.
    /// (Der Kopf unter Plan nutzt `PlanProtectionText.reason`: eine Begründung statt mehrerer Absätze.)
    var safetyTexts: [String] {
        switch self {
        case .none: return []
        case .lowBMI: return [T("safety.lowBMI")]
        case .edCaution: return [T("safety.ed")]
        case .both: return [T("safety.lowBMI"), T("safety.ed")]
        }
    }
}

// MARK: Ziele, Wochenbudget und Rückblick (Abgleich MacroFactor Nr. 10, 14, 129–151)

extension Protection {
    /// Ziel oder Tempo selbst ändern: Ohne Schutzfall passt GainPlate das kcal-Ziel an das neue Tempo an.
    /// In jedem Schutzfall nie: Zielgewicht und Tempo lassen sich setzen, die kcal bleiben (kein Druck, kein „mehr“).
    static func goalChangeAdjustsKcal(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Höchstes Tempo (kg je Woche), das der Regler erlaubt. In jedem Schutzfall nur bis zum ruhigen Tempo.
    static func maxPace(plan: GainPlan?) -> Double {
        Protection(plan: plan).isActive ? GoalLimits.calmMaxPace : GoalLimits.paceRange.upperBound
    }

    /// Wochenbudget verschieben (Tage mit mehr, Tage mit weniger). In jedem Schutzfall nicht: kein Tag soll weniger
    /// bekommen und keine Zahlen über „was noch übrig ist“. Eine schon gespeicherte Verschiebung gilt dann nicht.
    static func allowsBudgetShift(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Rückblick: Abgleich mit dem Ziel (Zielfortschritt) wie bei den Einblicken nur ohne Schutzfall.
    static func reviewShowsGoal(plan: GainPlan?) -> Bool { showsInsightComparisons(plan: plan) }

    /// Rückblick: längste Folge eingetragener Tage. In jedem Schutzfall nicht (kein Zähl-Druck, wie die Serie).
    static func reviewShowsRun(plan: GainPlan?) -> Bool { showsStreak(plan: plan) }
}

/// Eine Begründung für den Kopf unter Plan im Schutzfall (Gegenlesen Aufgaben-2, Rang 5): warum hier nichts bewertet
/// wird, und mit wem man Änderungen bespricht. Reine Texte, getestet.
enum PlanProtectionText {
    static func reason(_ protection: Protection) -> String {
        switch protection {
        case .none: return ""
        case .lowBMI, .both: return T("astra2.plan.protected.lowBMI")
        case .edCaution: return T("astra2.plan.protected.ed")
        }
    }
}
