import Foundation

/// Ziele je Mahlzeit (Restliste Nr. 18, Vorbild MyFitnessPal und Yazio): das Tagesziel für kcal und Eiweiß auf
/// Frühstück, Mittag, Abend und Zwischendurch verteilen. Ab Werk aus. Gespeichert werden nur Anteile in Prozent; die
/// Zahlen rechnet die App aus dem Tagesziel des jeweiligen Tages (Trainingstage, Wochenbudget gehen also mit).
/// Reine Regeln ohne Ansicht, damit Tests sie festhalten. Nur auf dem iPhone (unter „gain.“, kommt mit der Sicherung mit).
enum MealGoalGroup: String, CaseIterable, Identifiable, Codable {
    case breakfast, lunch, dinner, snack

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: return T("slot.breakfast")
        case .lunch: return T("slot.lunch")
        case .dinner: return T("slot.dinner")
        case .snack: return T("week.slot.snack")
        }
    }

    /// Mahlzeitenplatz im Tagebuch → Gruppe. Nachmittag, Spät und eigene Plätze zählen zu „Zwischendurch“.
    static func of(slotID: String) -> MealGoalGroup {
        switch slotID {
        case "breakfast": return .breakfast
        case "lunch": return .lunch
        case "dinner": return .dinner
        default: return .snack
        }
    }
}

/// Anteile am Tagesziel in Prozent, je Gruppe. Gültig, wenn jede Zahl zwischen 0 und 100 liegt und alle zusammen 100.
struct MealGoalShares: Codable, Equatable {
    var breakfast: Int = 25
    var lunch: Int = 30
    var dinner: Int = 30
    var snack: Int = 15

    subscript(group: MealGoalGroup) -> Int {
        get {
            switch group {
            case .breakfast: return breakfast
            case .lunch: return lunch
            case .dinner: return dinner
            case .snack: return snack
            }
        }
        set {
            switch group {
            case .breakfast: breakfast = newValue
            case .lunch: lunch = newValue
            case .dinner: dinner = newValue
            case .snack: snack = newValue
            }
        }
    }

    var sum: Int { MealGoalGroup.allCases.reduce(0) { $0 + self[$1] } }

    var isValid: Bool { sum == 100 && MealGoalGroup.allCases.allSatisfy { (0...100).contains(self[$0]) } }
}

/// Ziel einer Mahlzeit in kcal und g Eiweiß.
struct MealGoal: Equatable {
    var kcal: Double
    var protein: Double
}

enum MealGoals {
    /// Ab Werk aus.
    static let enabledKey = "gain.mealGoals.on"
    static let kcalSharesKey = "gain.mealGoals.kcal"
    static let proteinSharesKey = "gain.mealGoals.protein"
    static let allKeys = [enabledKey, kcalSharesKey, proteinSharesKey]

    /// Schrittweite der Regler in Prozentpunkten.
    static let step = 5
    /// Ab Werk: wie die Rezeptliste (Frühstück 25 %, Mittag 30 %, Abend 30 %, Zwischendurch 15 %).
    static let standard = MealGoalShares()

    static func encode(_ shares: MealGoalShares) -> String {
        guard let data = try? JSONEncoder().encode(shares) else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }

    /// Gespeicherte Anteile; fehlen sie oder sind sie ungültig (z. B. aus einer fremden Datei), gilt `standard`.
    static func decode(_ raw: String) -> MealGoalShares {
        guard let data = raw.data(using: .utf8),
              let shares = try? JSONDecoder().decode(MealGoalShares.self, from: data), shares.isValid else { return standard }
        return shares
    }

    /// Ziel je Gruppe aus dem Tagesziel. Ungerundet: alle vier zusammen ergeben genau das Tagesziel.
    static func goals(dayKcal: Double, dayProtein: Double, kcalShares: MealGoalShares,
                      proteinShares: MealGoalShares) -> [MealGoalGroup: MealGoal] {
        let kcal: MealGoalShares = kcalShares.isValid ? kcalShares : standard
        let protein: MealGoalShares = proteinShares.isValid ? proteinShares : standard
        var out: [MealGoalGroup: MealGoal] = [:]
        for group in MealGoalGroup.allCases {
            out[group] = MealGoal(kcal: max(dayKcal, 0) * Double(kcal[group]) / 100,
                                  protein: max(dayProtein, 0) * Double(protein[group]) / 100)
        }
        return out
    }

    /// Ein Regler ändert eine Gruppe um `delta` Prozentpunkte (0 bis 100). Die Summe prüft erst `isValid`, damit
    /// niemandem eine andere Zahl „wegspringt“.
    static func adjusting(_ shares: MealGoalShares, _ group: MealGoalGroup, by delta: Int) -> MealGoalShares {
        var copy: MealGoalShares = shares
        copy[group] = min(max(copy[group] + delta, 0), 100)
        return copy
    }

    /// Gegessen je Gruppe: Einträge mit ihrem (schon aufgelösten) Platz. Tagessummen zählen nicht (keine Mahlzeit).
    static func eaten(_ entries: [(slotID: String, kcal: Double, protein: Double)]) -> [MealGoalGroup: MealGoal] {
        var out: [MealGoalGroup: MealGoal] = [:]
        for group in MealGoalGroup.allCases { out[group] = MealGoal(kcal: 0, protein: 0) }
        for entry in entries {
            let group: MealGoalGroup = MealGoalGroup.of(slotID: entry.slotID)
            out[group]?.kcal += entry.kcal
            out[group]?.protein += entry.protein
        }
        return out
    }

    /// Wird gezeigt: nur, wenn selbst eingeschaltet und Zahlen im Tagebuch erlaubt sind (nie im Schutzfall, nicht in
    /// der zahlenarmen Ansicht).
    static func isShown(enabled: Bool, state: GateState) -> Bool {
        enabled && ProtectionGate.showsNumbers(.diaryTotals, state)
    }

    /// Gerundet für die Anzeige: kcal auf 10, Eiweiß auf ganze Gramm.
    static func rounded(_ goal: MealGoal) -> MealGoal {
        MealGoal(kcal: (goal.kcal / 10).rounded() * 10, protein: goal.protein.rounded())
    }
}
