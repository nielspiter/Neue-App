import Foundation

/// Kleine Texte und Rechnungen zu Ziel und Rückblick (Navigationskarte Fassung 3, Teil F Schritt 6, und Befunde der
/// Bildschirmfotos Welle 2–4). Ohne Ansicht, damit Tests sie prüfen.
enum GoalText {
    /// „Gilt ab heute (Mo., 30. Nov.) …“ im Ziel-Editor (G-33). Mit Neustart beginnt dazu Woche 1 heute.
    static func validFrom(restart: Bool, now: Date = .now) -> String {
        let day: String = now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return restart ? T("plan3.fix.validFrom.restart", day) : T("plan3.fix.validFrom", day)
    }
}

/// Zielweg im Rückblick (Befund 2): Der Weg zählt ab dem Start des Plans, die Gewichtsänderung über den gewählten
/// Zeitraum. Beginnt der Zeitraum vor dem Planstart, können beide verschieden sein (z. B. +4,8 kg im Jahr, aber erst
/// wenig seit dem Planstart). Deshalb nennt die Zeile ihren Bezug: Startgewicht, Startdatum und Zielgewicht.
enum ReviewGoal {
    struct Line: Equatable {
        let progress: Double
        let startKg: Double
        let targetKg: Double
        let since: Date
        /// Der Zeitraum beginnt vor dem Planstart: Gewichtsänderung und Zielweg haben verschiedene Anfänge.
        let periodStartsEarlier: Bool
    }

    static func line(plan: GainPlan, trendKg: Double?, periodStart: Date) -> Line? {
        guard let progress = InsightMath.goalProgress(plan: plan, trendKg: trendKg) else { return nil }
        return Line(progress: progress, startKg: plan.startWeight, targetKg: plan.targetWeight, since: plan.startDate,
                    periodStartsEarlier: periodStart < plan.startDate)
    }

    /// „Weg zum Zielgewicht seit Planstart am 31. Okt. (66,0 kg → 74,0 kg): ≈ 0 %“.
    static func text(_ line: Line, percent: String) -> String {
        let since: String = line.since.formatted(.dateTime.day().month(.abbreviated))
        return T("plan3.fix.review.goal", since, Units.massText(line.startKg), Units.massText(line.targetKg), percent)
    }
}
