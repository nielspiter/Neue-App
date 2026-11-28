import Foundation
import PhotoCore

/// Rasen-Note: wird auf dem iPhone aus den Teilnoten der KI berechnet (0 bis 100).
enum LawnGrade {
    /// Gewichtung der Teilnoten (Summe 100).
    static let weights: [(KeyPath<LawnScores, Int>, Int)] = [
        (\.density, 30), (\.color, 20), (\.evenness, 15), (\.weedFree, 20), (\.mossFree, 15)
    ]

    static func score(_ scores: LawnScores) -> Int {
        let s = scores.clamped
        let total = weights.reduce(0.0) { $0 + Double(s[keyPath: $1.0]) * Double($1.1) / 10 }
        return Int(total.rounded())
    }

    enum Level: String {
        case superb, good, fair, poor
    }

    static func level(_ score: Int) -> Level {
        switch score {
        case 85...: return .superb
        case 70..<85: return .good
        case 50..<70: return .fair
        default: return .poor
        }
    }

    /// Unterschied zur vorigen Rasen-Note, `nil` ohne Vorgänger.
    static func trend(_ checks: [LawnCheck]) -> Int? {
        let graded = checks.filter(\.countsForGrade).sorted { $0.date > $1.date }
        guard graded.count >= 2 else { return nil }
        return graded[0].score - graded[1].score
    }

    /// Schwächste Teilnote, damit die App sagt, wo es am meisten bringt.
    static func weakest(_ scores: LawnScores) -> String {
        let s = scores.clamped
        let parts: [(String, Int)] = [("density", s.density), ("color", s.color), ("evenness", s.evenness),
                                      ("weedFree", s.weedFree), ("mossFree", s.mossFree)]
        return parts.min { $0.1 < $1.1 }?.0 ?? "density"
    }
}

/// Nord- oder Südhalbkugel: Auf der Südhalbkugel ist der Kalender um sechs Monate verschoben.
enum Hemisphere {
    static let southernRegions: Set<String> = ["AU", "NZ", "ZA", "AR", "BR", "CL", "UY", "PY", "BO", "PE"]

    static func isSouthern(_ region: String = AppLanguage.region) -> Bool {
        southernRegions.contains(region.uppercased())
    }

    /// Monat 1…12 auf die Halbkugel umrechnen.
    static func shift(_ month: Int, southern: Bool) -> Int {
        southern ? ((month - 1 + 6) % 12) + 1 : month
    }
}

/// Eine Aufgabe im Jahres-Pflegekalender.
struct CareTask: Identifiable, Equatable {
    enum Amount: Equatable {
        case none
        /// Gramm pro Quadratmeter (von … bis).
        case gramsPerSquareMeter(Double, Double)
        /// Liter pro Quadratmeter und Woche.
        case litersPerSquareMeterWeekly(Double)
    }

    let id: String
    /// Monate auf der Nordhalbkugel (1 = Januar).
    let months: [Int]
    let symbol: String
    let amount: Amount
    /// Passt besonders zu den gefundenen Problemen oder Sorgen.
    var isFocus = false

    var titleKey: String { "care.\(id)" }
    var detailKey: String { "care.\(id).d" }
}

/// Erzeugt den Pflegekalender passend zum Rasen. Alles auf dem Gerät, ohne KI.
enum CareCalendar {
    /// Alle Aufgaben für dieses Profil, Monate passend zur Halbkugel.
    static func tasks(profile: LawnProfile, problems: Set<String>, southern: Bool) -> [CareTask] {
        let worries = Set(profile.worries)
        let moss = problems.contains("moss") || worries.contains("moss")
        let weeds = problems.contains("weeds") || worries.contains("weeds")
        let bare = problems.contains("bare_patches") || worries.contains("bare")
        let thin = problems.contains("thatch") || worries.contains("thin")
        let patches = problems.contains("yellowing") || problems.contains("brown_patches") || problems.contains("drought")
            || problems.contains("dog_urine") || worries.contains("patches")
        let grubs = problems.contains("grubs")
        let compacted = problems.contains("compaction") || profile.use == .family

        var list: [CareTask] = [
            CareTask(id: "mower_service", months: [2], symbol: profile.mower == .robot ? "gearshape.2.fill" : "wrench.and.screwdriver.fill", amount: .none),
            CareTask(id: "soil_test", months: [3], symbol: "testtube.2", amount: .none, isFocus: moss),
            CareTask(id: "first_mow", months: [3, 4], symbol: "scissors", amount: .none),
            CareTask(id: "feed_spring", months: [3, 4], symbol: "leaf.fill", amount: .gramsPerSquareMeter(20, 30), isFocus: thin || weeds),
            CareTask(id: "weeds_dig", months: [5, 6], symbol: "hand.raised.fill", amount: .none, isFocus: weeds),
            CareTask(id: "feed_summer", months: [6], symbol: "leaf.fill", amount: .gramsPerSquareMeter(20, 30)),
            CareTask(id: "water", months: [6, 7, 8], symbol: "drop.fill", amount: .litersPerSquareMeterWeekly(15), isFocus: patches),
            CareTask(id: "feed_autumn", months: [9, 10], symbol: "leaf.fill", amount: .gramsPerSquareMeter(20, 30)),
            CareTask(id: "leaves", months: [10, 11], symbol: "wind", amount: .none),
            CareTask(id: "last_mow", months: [10, 11], symbol: "scissors", amount: .none),
            CareTask(id: "winter_rest", months: [12, 1], symbol: "snowflake", amount: .none)
        ]
        // Vertikutieren nur, wenn Moos oder Filz da ist oder bei Zierrasen. Neuer Rasen wird im ersten Jahr geschont.
        if profile.use != .new && (moss || thin || profile.use == .ornamental) {
            list.append(CareTask(id: "scarify", months: [4, 5], symbol: "line.3.horizontal.decrease", amount: .none, isFocus: moss || thin))
        }
        if bare || thin || profile.use == .new || profile.use == .shade || moss {
            list.append(CareTask(id: "overseed", months: [4, 5, 9], symbol: "circle.grid.cross.fill",
                                 amount: .gramsPerSquareMeter(profile.use == .new ? 25 : 15, profile.use == .new ? 30 : 25),
                                 isFocus: bare || profile.use == .new))
        }
        if compacted {
            list.append(CareTask(id: "aerate", months: [9], symbol: "square.stack.3d.down.forward.fill", amount: .none, isFocus: problems.contains("compaction")))
        }
        if grubs {
            list.append(CareTask(id: "nematodes", months: [5, 8, 9], symbol: "ladybug.fill", amount: .none, isFocus: true))
        }
        if profile.sun == .shady {
            list.append(CareTask(id: "shade_cut", months: [7], symbol: "tree.fill", amount: .none))
        }
        let mapped = list.map { task in
            CareTask(id: task.id, months: task.months.map { Hemisphere.shift($0, southern: southern) },
                     symbol: task.symbol, amount: task.amount, isFocus: task.isFocus)
        }
        return mapped.sorted { order($0.months) < order($1.months) }
    }

    /// Aufgaben in diesem Monat.
    static func tasks(in month: Int, of all: [CareTask]) -> [CareTask] {
        all.filter { $0.months.contains(month) }
    }

    /// Sortierung im Jahr: Aufgaben über den Jahreswechsel (Dezember/Januar) zählen zum Dezember.
    private static func order(_ months: [Int]) -> Int {
        let sorted = months.sorted()
        if sorted.contains(12) && sorted.contains(1) { return 12 }
        return sorted.first ?? 0
    }

    /// Menge für die ganze Fläche als Text-Bausteine, z. B. (3,0, 4,5) kg.
    static func total(_ amount: CareTask.Amount, area: Double) -> (low: Double, high: Double, unit: String)? {
        switch amount {
        case .none:
            return nil
        case let .gramsPerSquareMeter(low, high):
            let lowTotal = low * area, highTotal = high * area
            if highTotal >= 1000 { return (lowTotal / 1000, highTotal / 1000, "kg") }
            return (lowTotal, highTotal, "g")
        case let .litersPerSquareMeterWeekly(liters):
            return (liters * area, liters * area, "l")
        }
    }

    /// Nächster Termin für die Erinnerung: der 1. des nächsten passenden Monats um 9 Uhr.
    static func nextReminderDate(for task: CareTask, after now: Date = .now, calendar: Calendar = .current) -> Date? {
        let first = task.months.first ?? 1
        var components = calendar.dateComponents([.year, .month], from: now)
        guard let year = components.year, let month = components.month else { return nil }
        components.day = 1
        components.hour = 9
        components.month = first
        components.year = first > month ? year : year + 1
        return calendar.date(from: components)
    }

    /// Zählt im aktuellen Jahr als erledigt?
    static func isDone(_ task: CareTask, marks: Set<String>, year: Int) -> Bool {
        marks.contains(CareMark.key(task.id, year))
    }
}
