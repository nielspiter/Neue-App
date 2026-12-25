import Foundation

/// GP-0092 (D262, Stufe 2): Kopf der Profil-Übersicht mit dem Ziel und einer kurzen Zusammenfassung der Tageswerte
/// (nur ca.-Werte, gerundet wie überall: Kalorien auf 25/50, Eiweiß auf 5 g). Die Abschnitte darunter stehen als Karten.
/// Im Schutzfall (oder zahlenarm) gibt es keine Zielwerte und kein Ziel-Wort, nur den ruhigen Titel „Dein Plan“.
/// Abnehmen und Definieren bleiben aus (kein Weg dorthin). Reine Regeln ohne Ansicht, damit sie ohne Bildschirm prüfbar sind.
enum Z2ProfileHeader {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus `SurfaceStyle.isStage2`, nie aus dem rohen Schalter.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    struct Summary: Equatable {
        let kcal: String
        let protein: String
    }

    struct Model: Equatable {
        /// Kleine Überschrift über dem Kopf.
        let labelKey: String
        /// Schlüssel des Ziel-Worts; im Schutzfall `nil`.
        let goalKey: String?
        /// Gerundete Werte (Kalorien, Eiweiß) für die eine Zeile mit „ca.“; im Schutzfall und zahlenarm `nil`.
        let summary: Summary?
    }

    static let labelKey = "z2.profile.head.label"
    static let protectedLabelKey = "z2.profile.head.protect"
    static let summaryKey = "z2.profile.head.summary"
    static let spokenKey = "z2.profile.head.spoken"
    static let allKeys: [String] = [labelKey, protectedLabelKey, summaryKey, spokenKey]

    /// Kopf für diesen Plan. Ohne Plan kein Kopf.
    static func model(plan: GainPlan?, gate: GateState) -> Model? {
        guard let plan else { return nil }
        if gate.protection || Protection.showsSafetyNote(plan: plan) {
            return Model(labelKey: protectedLabelKey, goalKey: nil, summary: nil)
        }
        let goal: String = Z2PlanFacts.goalKey(plan.goal)
        guard ProtectionGate.showsNumbers(.planHeader, gate), plan.kcalTarget > 0 else {
            return Model(labelKey: labelKey, goalKey: goal, summary: nil)
        }
        let kcal: String = ApproxDisplay.kcal(plan.kcalTarget).whole
        let protein: String = ApproxDisplay.protein(plan.proteinTarget).whole
        return Model(labelKey: labelKey, goalKey: goal, summary: Summary(kcal: kcal, protein: protein))
    }

    /// Die eine Zeile mit „ca.“ (steht auf dem Bildschirm nur hier).
    static func summaryText(_ summary: Summary) -> String {
        T(summaryKey, summary.kcal, summary.protein)
    }

    /// Vorlesetext ohne Abkürzungen.
    static func spokenText(_ summary: Summary) -> String {
        T(spokenKey, summary.kcal, summary.protein)
    }
}
