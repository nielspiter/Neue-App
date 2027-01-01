import Foundation
import PhotoCore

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

/// Ein Stoff im Mengenrechner. Richtwerte je Quadratmeter; die Angabe auf der Packung geht immer vor.
enum Material: String, CaseIterable, Identifiable {
    case fertilizer, seedRepair, seedNew, lime, water

    var id: String { rawValue }

    /// Richtwert je m² (Gramm, bei Wasser Liter pro Woche).
    var perSquareMeter: Double {
        switch self {
        case .fertilizer: return 25
        case .seedRepair: return 20
        case .seedNew: return 25
        case .lime: return 150
        case .water: return 15
        }
    }

    /// Über diesem Wert warnt die App (Gefahr von Verbrennung, Verschwendung oder zu viel Kalk).
    var warnAbove: Double {
        switch self {
        case .fertilizer: return 40
        case .seedRepair, .seedNew: return 50
        case .lime: return 250
        case .water: return 30
        }
    }

    var range: ClosedRange<Double> {
        switch self {
        case .fertilizer: return 5...80
        case .seedRepair, .seedNew: return 5...80
        case .lime: return 50...400
        case .water: return 5...40
        }
    }

    var step: Double { self == .lime ? 10 : 1 }
    /// Nach dem Streuen Kinder und Tiere fernhalten.
    var needsPetNote: Bool { self == .fertilizer || self == .lime }
    var isWater: Bool { self == .water }
}

/// Mengenrechner: rechnet nur auf dem Gerät, gleiche Eingabe ergibt immer dieselbe Zahl.
enum Calculator {
    struct Result: Equatable {
        /// Gesamtmenge in Gramm (oder Liter bei Wasser).
        let total: Double
        let warns: Bool
    }

    static func compute(_ material: Material, perSquareMeter: Double, area: Double) -> Result {
        let area = max(area, 0)
        let per = max(perSquareMeter, 0)
        return Result(total: (per * area).rounded(), warns: per > material.warnAbove)
    }

    /// Gesamtmenge lesbar: ab 1000 g in kg mit einer Nachkommastelle.
    static func format(_ material: Material, total: Double) -> String {
        let parts = Self.parts(material, total: total)
        return "\(parts.value) \(parts.unit)"
    }

    /// Ganze Zahl mit Tausenderzeichen in der Schreibweise der App-Sprache („2.250“, englisch „2,250“).
    static func number(_ value: Double) -> String { Int(value).formatted(.number.locale(AppLocale.current)) }

    /// Zahl und Einheit getrennt, für die große Anzeige.
    static func parts(_ material: Material, total: Double) -> (value: String, unit: String) {
        if material.isWater { return (number(total), "l") }
        if total >= 1000 { return ((total / 1000).formatted(.number.precision(.fractionLength(1)).locale(AppLocale.current)), "kg") }
        return ("\(Int(total))", "g")
    }
}

/// Eine Aufgabe im Jahres-Pflegekalender.
struct CareTask: Identifiable, Equatable {
    let id: String
    /// Monate (1 = Januar) nach Halbkugel und Klima.
    let months: [Int]
    let symbol: String
    /// Was der Rechner dafür nimmt, `nil` = keine Menge.
    let material: Material?
    /// Passt besonders zu den gefundenen Problemen oder Sorgen.
    var isFocus = false

    /// Schritte, die nur ein Befund auslöst und die nur in diesem Monat gelten, auch außerhalb ihres Fensters im Kalender.
    static let findingOnly: Set<String> = ["water_dry", "weeds_dig_now", "mow_right", "rinse"]

    var isFindingOnly: Bool { Self.findingOnly.contains(id) }
    var feedSlot: FeedSlot? { FeedSlot(rawValue: id) }
    /// Winterruhe: nichts zu tun, also auch nichts abzuhaken. Die neue Gestaltung zeigt sie als Zustand, die bisherige als Arbeit.
    var isRest: Bool { id == "winter_rest" }

    /// „water_dry“ heißt überall wie „water“, „weeds_dig_now“ wie „weeds_dig“.
    static func textID(_ id: String) -> String { ["water_dry": "water", "weeds_dig_now": "weeds_dig"][id] ?? id }

    private var textID: String { Self.textID(id) }
    var titleKey: String { "care.\(textID)" }
    var detailKey: String { "care.\(textID).d" }
    /// Als Aufforderung auf der Startseite: „Jetzt nachsäen“.
    var nowKey: String { "care.\(textID).now" }
}

/// Erzeugt den Pflegekalender passend zum Rasen. Alles auf dem Gerät, ohne KI.
/// Quelle: allgemeine Richtwerte der Rasenpflege für Mitteleuropa, Stand 11/2026, ohne Gewähr.
enum CareCalendar {
    static let tableVersion = "11/2026"

    /// Alle Aufgaben für dieses Profil, Monate passend zu Klima und Halbkugel.
    static func tasks(profile: LawnProfile, problems: Set<String>, southern: Bool) -> [CareTask] {
        let worries = Set(profile.worries)
        let moss = problems.contains("moss") || worries.contains("moss")
        let weeds = problems.contains("weeds") || worries.contains("weeds")
        let bare = problems.contains("bare_patches") || problems.contains("dog_urine") || worries.contains("bare")
        let thin = problems.contains("thatch") || worries.contains("thin")
        // „yellowing“ steht hier nur, wenn Nährstoffmangel wahrscheinlich ist (`Diagnosis`). Flecken allein heißen nicht „düngen“.
        let hungry = problems.contains("yellowing")
        let dry = problems.contains("drought") || worries.contains("patches")
        let grubs = problems.contains("grubs")
        let compacted = problems.contains("compaction") || profile.use == .family || profile.soil == .clay

        var list: [CareTask] = [
            CareTask(id: "mower_service", months: [2], symbol: profile.mower == .robot ? "gearshape.2.fill" : "wrench.and.screwdriver.fill", material: nil),
            CareTask(id: "soil_test", months: [3], symbol: "testtube.2", material: moss ? .lime : nil, isFocus: moss),
            CareTask(id: "first_mow", months: [3, 4], symbol: "scissors", material: nil),
            CareTask(id: "feed_spring", months: [4], symbol: "leaf.fill", material: .fertilizer, isFocus: thin || weeds || hungry),
            CareTask(id: "weeds_dig", months: [5, 6], symbol: "hand.raised.fill", material: nil, isFocus: weeds),
            CareTask(id: "feed_summer", months: [6], symbol: "leaf.fill", material: .fertilizer, isFocus: hungry),
            CareTask(id: "water", months: [6, 7, 8], symbol: "drop.fill", material: .water, isFocus: dry),
            CareTask(id: "feed_autumn", months: [9, 10], symbol: "leaf.fill", material: .fertilizer, isFocus: hungry),
            CareTask(id: "leaves", months: [10, 11], symbol: "wind", material: nil),
            CareTask(id: "last_mow", months: [10, 11], symbol: "scissors", material: nil),
            CareTask(id: "winter_rest", months: [12, 1], symbol: "snowflake", material: nil)
        ]
        // Vertikutieren nur bei Moos, Filz oder Zierrasen. Neuer Rasen wird im ersten Jahr geschont.
        if profile.use != .new && (moss || thin || profile.use == .ornamental) {
            list.append(CareTask(id: "scarify", months: [4, 5], symbol: "line.3.horizontal.decrease", material: nil, isFocus: moss || thin))
        }
        // Neuer Rasen ist schon gesät oder verlegt: nur Lücken nachsäen. Die Neuansaat steht im Mengenrechner.
        if bare || thin || moss || profile.use == .shade {
            list.append(CareTask(id: "overseed", months: [4, 5, 9], symbol: "circle.grid.cross.fill",
                                 material: .seedRepair, isFocus: bare))
        }
        if compacted {
            list.append(CareTask(id: "aerate", months: [9], symbol: "square.stack.3d.down.forward.fill", material: nil, isFocus: problems.contains("compaction")))
        }
        if grubs {
            list.append(CareTask(id: "nematodes", months: [5, 8, 9], symbol: "ladybug.fill", material: nil, isFocus: true))
        }
        if profile.sun == .shady || problems.contains("too_much_shade") {
            list.append(CareTask(id: "shade_cut", months: [7], symbol: "tree.fill", material: nil, isFocus: problems.contains("too_much_shade")))
        }
        let mapped = list.map { task in
            CareTask(id: task.id,
                     months: adjust(task.months, climate: profile.climate).map { Hemisphere.shift($0, southern: southern) },
                     symbol: task.symbol, material: task.material, isFocus: task.isFocus)
        }
        return mapped.sorted { order($0.months) < order($1.months) }
    }

    /// Raues Klima: Frühjahr einen Monat später, Herbst einen Monat früher. Mildes Klima: Frühjahr einen Monat früher.
    static func adjust(_ months: [Int], climate: Climate) -> [Int] {
        let shifted: [Int] = months.map { month in
            switch climate {
            case .cold:
                if (3...5).contains(month) { return month + 1 }
                if (9...11).contains(month) { return month - 1 }
                return month
            case .mild:
                if (4...5).contains(month) { return month - 1 }
                return month
            case .normal:
                return month
            }
        }
        var seen = Set<Int>()
        return shifted.filter { seen.insert($0).inserted }
    }

    /// Wachstumszeit, April bis Oktober, auf der Südhalbkugel um sechs Monate verschoben.
    static func isGrowing(_ month: Int, southern: Bool) -> Bool { (4...10).contains(Hemisphere.shift(month, southern: southern)) }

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

    /// Monate bis zum nächsten passenden Monat (0 = jetzt).
    static func monthsUntil(_ task: CareTask, from month: Int) -> Int {
        task.months.map { ($0 - month + 12) % 12 }.min() ?? 0
    }

    /// Zeitfenster einer Aufgabe: Monate in Folge gehören zusammen, Dezember und Januar auch.
    /// Nachsäen [4, 5, 9] hat zwei Fenster: April bis Mai und September.
    static func windows(_ months: [Int]) -> [[Int]] {
        var runs: [[Int]] = []
        for month in Set(months).sorted() {
            if let last = runs.last?.last, month == last + 1 {
                runs[runs.count - 1].append(month)
            } else {
                runs.append([month])
            }
        }
        if runs.count > 1, runs.first?.first == 1, runs.last?.last == 12 {
            let head = runs.removeFirst()
            runs[runs.count - 1] += head
        }
        return runs
    }

    /// Das Fenster, das in diesem Monat gilt; sonst das nächste im Jahr, sonst das letzte.
    static func windowIndex(_ months: [Int], month: Int) -> Int {
        let all = windows(months)
        return all.firstIndex { $0.contains(month) }
            ?? all.firstIndex { ($0.first ?? 0) > month }
            ?? max(all.count - 1, 0)
    }

    /// Letzter Monat des Fensters, in dem dieser Monat liegt.
    static func windowEnd(_ task: CareTask, month: Int) -> Int? {
        let all = windows(task.months)
        let index = windowIndex(task.months, month: month)
        return all.indices.contains(index) ? all[index].last : nil
    }

    /// Termine für Erinnerungen: je Zeitfenster der nächste Monatserste um 9 Uhr, an dem es beginnt. Wer die App am Ersten vor 9 Uhr öffnet,
    /// bekommt die Mitteilung noch am selben Tag.
    static func reminderDates(for task: CareTask, after now: Date, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let year = calendar.component(.year, from: now)
        return windows(task.months).compactMap { window in
            guard let first = window.first else { return nil }
            guard let date = calendar.date(from: DateComponents(year: year, month: first, day: 1, hour: 9)) else { return nil }
            return date > now ? date : calendar.date(from: DateComponents(year: year + 1, month: first, day: 1, hour: 9))
        }
    }

    /// Erledigt gilt je Zeitfenster: Nachsäen im April hakt den September nicht mit ab.
    static func isDone(_ task: CareTask, marks: Set<String>, year: Int, month: Int) -> Bool {
        marks.contains(markKey(task, year: year, month: month))
    }

    /// Ein Fenster über den Jahreswechsel gehört zu dem Jahr, in dem es beginnt: Winterruhe im Januar hakt nicht den Dezember ab.
    static func markKey(_ task: CareTask, year: Int, month: Int) -> String {
        if task.isFindingOnly { return CareMark.key(task.id, year, window: month) }
        let all = windows(task.months), index = windowIndex(task.months, month: month)
        if all.indices.contains(index), let position = all[index].firstIndex(of: month), let first = all[index].first,
           position > 0, month < first {
            return CareMark.key(task.id, year - 1, window: index)
        }
        return CareMark.key(task.id, year, window: index)
    }
}

/// Der eine Hauptschritt nach einem Befund: Aufgabe aus dem Kalender und Zeitfenster, auf dem Gerät gewählt.
struct MainStep: Equatable {
    let task: CareTask
    /// Monate bis zum Zeitfenster (0 = jetzt).
    let monthsAway: Int

    /// Welche Kalender-Aufgabe zu welchem Problem passt (in Reihenfolge der Vorliebe).
    static let taskFor: [String: [String]] = [
        "moss": ["scarify", "overseed", "soil_test"],
        "thatch": ["scarify", "overseed"],
        "bare_patches": ["overseed"],
        "dog_urine": ["overseed"],
        "yellowing": ["feed_spring", "feed_summer", "feed_autumn"],
        // Braune Stellen haben viele Ursachen; `Diagnosis` macht daraus das passende Problem.
        "brown_patches": [],
        "drought": ["water"],
        "weeds": ["weeds_dig"],
        "grubs": ["nematodes"],
        "compaction": ["aerate"],
        "too_much_shade": ["shade_cut", "overseed"],
        "mowing": ["mow_right"]
    ]

    /// Schritte, die bei passendem Befund in der ganzen Wachstumszeit sofort gelten, nicht erst im Fenster des Kalenders.
    private static func immediate(_ kind: String, tasks: [CareTask], month: Int, southern: Bool) -> MainStep? {
        let growing = CareCalendar.isGrowing(month, southern: southern)
        func inWindow(_ id: String) -> CareTask? { tasks.first { $0.id == id && $0.months.contains(month) } }
        func extra(_ id: String, _ symbol: String, _ material: Material? = nil) -> MainStep {
            MainStep(task: CareTask(id: id, months: [month], symbol: symbol, material: material, isFocus: true), monthsAway: 0)
        }
        switch kind {
        case "drought":
            if let task = inWindow("water") { return MainStep(task: task, monthsAway: 0) }
            return growing ? extra("water_dry", "drop.fill", .water) : nil
        case "weeds":
            if let task = inWindow("weeds_dig") { return MainStep(task: task, monthsAway: 0) }
            return growing ? extra("weeds_dig_now", "hand.raised.fill") : nil
        case "mowing":
            return growing ? extra("mow_right", "scissors") : nil
        case "dog_urine":
            if let task = inWindow("overseed") { return MainStep(task: task, monthsAway: 0) }
            return growing ? extra("rinse", "drop.fill") : nil
        default:
            return nil
        }
    }

    /// - Parameter isFresh: Der Befund ist höchstens sechs Wochen alt. Trockenheit und Schnitt gelten danach nicht mehr.
    static func make(analysis: LawnAnalysis, profile: LawnProfile, month: Int, southern: Bool, answer: SpotAnswer? = nil,
                     recentlyFed: Bool = false, isFresh: Bool = true) -> MainStep? {
        let diagnosis = Diagnosis.make(analysis, answer: answer, recentlyFed: recentlyFed)
        // Erst die Antwort, dann der Rat.
        guard !diagnosis.asks else { return nil }
        let kinds = isFresh ? diagnosis.kinds : diagnosis.kinds.filter { !Diagnosis.shortLived.contains($0) }
        let tasks = CareCalendar.tasks(profile: profile, problems: Set(kinds), southern: southern)
        func byID(_ id: String) -> CareTask? { tasks.first { $0.id == id } }

        for kind in kinds {
            if isFresh, let step = immediate(kind, tasks: tasks, month: month, southern: southern) { return step }
            // Bei Trockenheit und falschem Schnitt gibt es außerhalb der Wachstumszeit nichts zu tun.
            if kind == "drought" || kind == "mowing" { continue }
            let candidates = (taskFor[kind] ?? []).compactMap(byID)
            // Unter den passenden Aufgaben die, deren Zeitfenster am nächsten liegt; bei Gleichstand die erste.
            if let best = candidates.enumerated().min(by: { lhs, rhs in
                let l = CareCalendar.monthsUntil(lhs.element, from: month), r = CareCalendar.monthsUntil(rhs.element, from: month)
                return l != r ? l < r : lhs.offset < rhs.offset
            })?.element {
                return MainStep(task: best, monthsAway: CareCalendar.monthsUntil(best, from: month))
            }
        }
        return nil
    }
}

/// Stellen, die mehrfach fotografiert wurden.
enum Spots {
    /// Namen aller Stellen, zuletzt fotografierte zuerst.
    static func names(_ checks: [LawnCheck]) -> [String] {
        var seen = Set<String>()
        return checks.sorted { $0.date > $1.date }
            .map(\.spot)
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
    }

    /// Ein Verlauf gehört immer zu einer Stelle; verschiedene Stellen nebeneinander sähen wie eine Verbesserung aus.
    struct Course: Identifiable {
        var id: String { spot.lowercased() }
        let spot: String
        /// Älteste zuerst, höchstens sechs.
        let checks: [LawnCheck]
    }

    /// Verläufe aller Stellen mit mindestens zwei Rasenfotos, zuletzt fotografierte zuerst. Leerer Name = ganzer Rasen.
    static func courses(_ all: [LawnCheck]) -> [Course] {
        let lawn = all.filter(\.countsForTraits).sorted { $0.date > $1.date }
        var seen = Set<String>()
        return lawn.map(\.spot).filter { seen.insert($0.lowercased()).inserted }.compactMap { spot in
            let own = checks(spot, in: lawn)
            return own.count >= 2 ? Course(spot: spot, checks: Array(own.suffix(6))) : nil
        }
    }

    /// Prüfungen einer Stelle, älteste zuerst.
    static func checks(_ spot: String, in checks: [LawnCheck]) -> [LawnCheck] {
        checks.filter { $0.spot.lowercased() == spot.lowercased() }.sorted { $0.date < $1.date }
    }
}
