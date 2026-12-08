import Foundation
import PhotoCore

/// GP-0188 (Qualität vor dem Bau-Ziel 17.12., leere Zustände): Solange die Karte „Soll und Ist“ (GP-0182) mangels
/// Wiegungen seit dem Start noch nichts zeigen kann, steht statt nichts eine ruhige Zeile, wann sie erscheint.
/// Gleiche Bedingungen wie die Karte (Stufe 2, Plan mit Start- und Zielgewicht, Prognose-Zahlen erlaubt); im Schutzfall
/// und in der zahlenarmen Ansicht nichts. Keine neue Zahl außer der Anzahl noch fehlender Wiegungen (1 oder 2).
enum Z2PlanCourseWaiting {
    /// So viele Ist-Werte seit dem Start braucht die Karte (wie `Z2PlanCourse.model`).
    static let neededWeighIns: Int = 2

    /// Wie viele Wiegungen seit dem Start noch fehlen; nil, wenn die Karte schon erscheint oder gar nicht dran ist.
    static func missing(plan: GainPlan?, weights: [(date: Date, kg: Double)], showsNumbers: Bool,
                        calendar: Calendar = .current) -> Int? {
        guard showsNumbers, let plan, plan.startWeight > 0, plan.targetWeight > 0 else { return nil }
        let start: Date = calendar.startOfDay(for: plan.startDate)
        let since: Int = WeightTrend.smooth(weights).filter { calendar.startOfDay(for: $0.date) >= start }.count
        return since >= neededWeighIns ? nil : neededWeighIns - since
    }

    static func line(missing: Int) -> String {
        missing <= 1 ? T("gp188.one") : T("gp188.two")
    }

    static let keys: [String] = ["gp188.one", "gp188.two"]
}
