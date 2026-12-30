import Foundation
import Observation
import PhotoCore

/// Persönlicher 4-Wochen-Technikplan aus dem Fragebogen. Wird nur auf dem iPhone gespeichert.
struct TechniquePlan: Codable, Equatable {
    enum Goal: String, Codable { case strength, muscle, fitness, comeback }

    static let blockWeeks = 4

    var goal: Goal
    var experience: String
    var equipment: String
    var exercises: [Exercise]
    var sessionsPerWeek: Int
    /// Angabe "Schmerzen bei Bewegung": deutlicher Hinweis, erst ärztlich abklären.
    var painCaution: Bool
    /// Wann zuletzt nach Schmerzen gefragt wurde; `nil` bei Plänen aus älteren Fassungen, dann zählt `startDate`.
    var painAsked: Date?
    var startDate: Date

    var blockEnd: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: Self.blockWeeks, to: startDate) ?? startDate
    }

    /// Nach so vielen Tagen wird bei angegebenen Schmerzen noch einmal gefragt. Vorsichtig gewählt, ohne eigene Quelle.
    static let painAgainDays = 14

    /// Angegebene Schmerzen bremsen die Vorschläge, bis eine neue Antwort „Nein“ sagt. Damit sie nicht für immer gelten, wird
    /// vor einem Training wieder gefragt.
    func asksAboutPain(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard painCaution else { return false }
        let last = calendar.startOfDay(for: painAsked ?? startDate)
        return (calendar.dateComponents([.day], from: last, to: calendar.startOfDay(for: now)).day ?? 0) >= Self.painAgainDays
    }

    /// Neue Antwort auf „Hast du Schmerzen bei Bewegung?“.
    mutating func answerPain(_ hurts: Bool, now: Date = .now) {
        painCaution = hurts
        painAsked = now
    }

    /// Wöchentliches Ziel an geübten Korrekturen: je Trainingstag eine.
    var weeklyDrillGoal: Int { max(sessionsPerWeek, 1) }

    /// Wie viele geübte Korrekturen für Schritt 2 des Fahrplans nötig sind (zwei Wochen lang).
    var drillGoal: Int { weeklyDrillGoal * 2 }

    static func make(from answers: OnboardingAnswers, now: Date = .now) -> TechniquePlan {
        let picked = answers.list("exercises").compactMap(Exercise.init(rawValue:))
        let equipment = answers["equipment"] ?? "home"
        let fallback: [Exercise] = equipment == "home" ? [.squat, .pushup, .plank] : [.squat, .deadlift, .pushup]
        return TechniquePlan(
            goal: Goal(rawValue: answers["goal"] ?? "") ?? .fitness,
            experience: answers["experience"] ?? "beginner",
            equipment: equipment,
            exercises: picked.isEmpty ? fallback : picked,
            sessionsPerWeek: min(max(answers.int("sessions") ?? 3, 1), 7),
            painCaution: (answers["pain"] ?? "no") != "no",
            painAsked: now,
            startDate: now
        )
    }
}

extension TechniquePlan {
    /// Erfahrung als Text, z. B. "Einsteiger".
    var experienceTitle: String {
        switch experience {
        case "advanced": return T("q.exp.advanced")
        case "intermediate": return T("q.exp.intermediate")
        default: return T("q.exp.beginner")
        }
    }
}

extension TechniquePlan.Goal {
    var title: String {
        switch self {
        case .strength: return T("q.goal.strength")
        case .muscle: return T("q.goal.muscle")
        case .fitness: return T("q.goal.fitness")
        case .comeback: return T("q.goal.comeback")
        }
    }

    var promptText: String {
        switch self {
        case .strength: return "get stronger"
        case .muscle: return "build muscle"
        case .fitness: return "general fitness"
        case .comeback: return "safe return to training after a break"
        }
    }
}

/// Die fünf Etappen des Technikplans und ob sie erreicht sind (rein rechnerisch, testbar).
enum PlanProgress {
    struct Flags: Equatable {
        var baselineDone: Bool
        var drillsDone: Bool
        var recheckDone: Bool
        var faultFixed: Bool
        var blockDone: Bool

        var list: [Bool] { [baselineDone, drillsDone, recheckDone, faultFixed, blockDone] }
    }

    static func flags(plan: TechniquePlan, checks: [TechniqueCheck], drills: [DrillLog], now: Date = .now) -> Flags {
        let checked = Set(checks.map(\.exercise))
        let baseline = plan.exercises.allSatisfy { checked.contains($0.rawValue) }
        let recheck = Dictionary(grouping: checks, by: \.exercise).values.contains { $0.count >= 2 }
        let fixed = !ProgressMath.fixedFaults(checks).isEmpty
        let over = now >= plan.blockEnd
        return Flags(baselineDone: baseline, drillsDone: drills.count >= plan.drillGoal, recheckDone: recheck,
                     faultFixed: fixed, blockDone: over && recheck)
    }

    /// Erledigt, wenn erreicht; die erste offene Etappe ist die aktuelle.
    static func states(_ flags: [Bool]) -> [RoadmapStep.Status] {
        var currentGiven = false
        return flags.map { done in
            if done { return .done }
            if !currentGiven {
                currentGiven = true
                return .current
            }
            return .upcoming
        }
    }
}

/// Lädt und speichert den Plan.
@MainActor
@Observable
final class PlanStore {
    private static let key = "haltungscheck.plan"
    var plan: TechniquePlan? {
        didSet { save() }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            plan = try? JSONDecoder().decode(TechniquePlan.self, from: data)
        }
    }

    private func save() {
        if let plan, let data = try? JSONEncoder().encode(plan) {
            UserDefaults.standard.set(data, forKey: Self.key)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.key)
        }
    }
}
