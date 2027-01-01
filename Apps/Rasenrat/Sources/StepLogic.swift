import CoreGraphics
import Foundation
import PhotoCore

/// Monatsnamen einer Aufgabe: ab drei Monaten in Folge als Spanne, sonst einzeln („April, Mai und September“).
enum MonthSpan {
    static func text(_ months: [Int]) -> String {
        var parts: [String] = []
        for run in CareCalendar.windows(months) {
            if run.count >= 3, let first = run.first, let last = run.last {
                parts.append("\(MonthName.long(first)) – \(MonthName.long(last))")
            } else {
                parts += run.map(MonthName.long)
            }
        }
        let list = ListFormatter()
        list.locale = AppLocale.current
        return list.string(from: parts) ?? parts.joined(separator: ", ")
    }
}

/// Was in einem Monat gemacht ist, was jetzt dran ist und was danach kommt.
struct MonthAgenda: Equatable {
    var done: [CareTask] = []
    var now: CareTask?
    var later: [CareTask] = []

    /// - Parameter preferred: Aufgabe aus dem letzten Befund; sie kommt zuerst, wenn sie in diesem Monat offen ist.
    /// - Parameter blocked: Aufgaben, die gerade nicht gemacht werden sollen (Dünger auf trockenem Rasen); sie rücken nach hinten.
    static func make(month: Int, year: Int, tasks: [CareTask], marks: Set<String>, preferred: String?, blocked: Set<String> = []) -> MonthAgenda {
        let current = CareCalendar.tasks(in: month, of: tasks)
        let isDone: (CareTask) -> Bool = { CareCalendar.isDone($0, marks: marks, year: year, month: month) }
        let open = current.filter { !isDone($0) }
        let ready = open.filter { !blocked.contains($0.id) }
        let now = ready.first { $0.id == preferred } ?? ready.first { $0.isFocus } ?? ready.first ?? open.first
        return MonthAgenda(done: current.filter(isDone), now: now, later: open.filter { $0.id != now?.id })
    }

    /// Anteil der gemähten Bahn: nie ganz am Rand, solange etwas offen ist.
    var progress: Double {
        let total = done.count + later.count + (now == nil ? 0 : 1)
        guard total > 0, now != nil else { return 1 }
        return 0.25 + 0.6 * Double(done.count) / Double(total)
    }
}

/// Wie viel von jeder Monatsbahn gemäht ist: der Anteil der abgehakten Schritte. Ohne Schritte ist nichts offen.
enum YearShares {
    /// - Parameter first: erster Monat mit der App; davor zählt nur, was abgehakt ist.
    static func make(tasks: [CareTask], marks: Set<String>, year: Int, first: Int = 1) -> [CGFloat] {
        (1...12).map { month -> CGFloat in
            let current = CareCalendar.tasks(in: month, of: tasks)
            guard !current.isEmpty else { return month < first ? 0 : 1 }
            let done = current.filter { CareCalendar.isDone($0, marks: marks, year: year, month: month) }.count
            return CGFloat(done) / CGFloat(current.count)
        }
    }

    /// Ruhemonate haben nichts zum Abhaken: Ist einer erreicht, ist seine Bahn gemäht und er gilt nicht als versäumt.
    static func resting(_ shares: [CGFloat], tasks: [CareTask], until month: Int, first: Int = 1) -> [CGFloat] {
        shares.enumerated().map { index, share -> CGFloat in
            let lane = index + 1
            let current = CareCalendar.tasks(in: lane, of: tasks)
            guard lane >= first, lane <= month, !current.isEmpty, current.allSatisfy(\.isRest) else { return share }
            return 1
        }
    }

    /// Ein vergangener Monat hat noch offene Schritte. Monate vor dem Start zählen nicht.
    static func hasMissed(_ shares: [CGFloat], before month: Int, first: Int = 1) -> Bool {
        shares.prefix(max(month - 1, 0)).dropFirst(max(first - 1, 0)).contains { $0 < 1 }
    }

    /// Erster Monat dieses Jahres, in dem es die App schon gab (1 = das ganze Jahr), höchstens der laufende.
    static func firstMonth(start: Date, year: Int, current: Int, calendar: Calendar = TextLanguage.calendar) -> Int {
        let day = calendar.dateComponents([.year, .month], from: start)
        guard let startYear = day.year, let month = day.month, startYear >= year else { return 1 }
        return startYear == year ? min(month, current) : current
    }
}

/// Worte für den jetzigen Schritt auf der Startseite. Gibt es einen Befund dazu, steht dessen erster Schritt oben („Moos ausrechen“).
struct StepWords: Equatable {
    /// Text-Schlüssel.
    let title: String
    /// Was danach zum selben Rat gehört (Text-Schlüssel).
    let after: [String]

    static func make(_ task: CareTask, advice: Advice?) -> StepWords {
        guard let advice else { return StepWords(title: task.nowKey, after: []) }
        let keys = advice.lines.map { line -> String in
            switch line {
            case .prepare(let key): return key
            case .step(let shade): return shade ? "advice.overseed.shade" : task.titleKey
            }
        }
        guard let first = keys.first, first != task.titleKey else { return StepWords(title: task.nowKey, after: []) }
        return StepWords(title: first, after: Array(keys.dropFirst()))
    }
}

/// Eine Arbeit zum Abhaken. Aus dem Nachsäen werden nach einem Befund zwei: „Moos ausrechen“, dann „Schattenrasen nachsäen“.
/// Startseite und Kalender nehmen beide diese Liste und nennen deshalb dieselben Arbeiten.
struct WorkStep: Identifiable, Equatable {
    let task: CareTask
    /// Text-Schlüssel.
    let titleKey: String
    /// Vorarbeit aus dem Rat („advice.rake“); `nil` = der Kalender-Schritt selbst.
    let prep: String?
    let isDone: Bool
    /// Erledigt laut Tagebuch-Eintrag, nicht abgehakt.
    var byDiary = false

    var id: String { task.id + (prep ?? "") }

    static func make(_ task: CareTask, advice: Advice?, isDone: Bool, donePreps: Set<String>, byDiary: Bool = false) -> [WorkStep] {
        guard let advice else { return [WorkStep(task: task, titleKey: task.titleKey, prep: nil, isDone: isDone, byDiary: byDiary)] }
        return advice.lines.map { line -> WorkStep in
            switch line {
            case .prepare(let key): return WorkStep(task: task, titleKey: key, prep: key, isDone: donePreps.contains(key))
            case .step(let shade): return WorkStep(task: task, titleKey: shade ? "advice.overseed.shade" : task.titleKey, prep: nil, isDone: isDone, byDiary: byDiary)
            }
        }
    }
}

/// Haken für Vorarbeiten, je Zeitfenster des Schritts, zu dem sie gehören („rake-w1-2027“).
enum PrepWork {
    /// Text-Schlüssel des Rats und Name im Haken; der Name steht als „care.<Name>“ im Tagebuch.
    static let names = ["advice.rake": "rake", "advice.loosen": "loosen"]

    static func markKey(_ prep: String, for task: CareTask, year: Int, month: Int) -> String {
        CareMark.key(names[prep] ?? prep, year, window: CareCalendar.windowIndex(task.months, month: month))
    }

    static func isPrep(_ markKey: String) -> Bool { names.values.contains(CareMark.taskID(of: markKey)) }
}

/// Ein Monat in der Liste unter dem Rasenjahr.
struct MonthLine: Identifiable, Equatable {
    var id: Int { year * 100 + month }
    let month: Int
    let year: Int
    let tasks: [CareTask]

    /// Die nächsten Monate ab heute mit offenen Schritten. Monate, die nichts Neues bringen, fehlen.
    static func upcoming(from month: Int, year: Int, tasks: [CareTask], marks: Set<String>, limit: Int = 3) -> [MonthLine] {
        var seen = Set<String>()
        var result: [MonthLine] = []
        for offset in 0..<12 where result.count < limit {
            let m = (month - 1 + offset) % 12 + 1
            let y = month + offset > 12 ? year + 1 : year
            let open = CareCalendar.tasks(in: m, of: tasks).filter { !CareCalendar.isDone($0, marks: marks, year: y, month: m) }
            let keys = open.map { CareCalendar.markKey($0, year: y, month: m) }
            guard keys.contains(where: { !seen.contains($0) }) else { continue }
            seen.formUnion(keys)
            result.append(MonthLine(month: m, year: y, tasks: open))
        }
        return result
    }
}

/// Geschätzte Größe einer Stelle. Voreinstellung 10 m², bis der Nutzer etwas anderes einstellt.
enum SpotArea {
    static let key = "rasen.spotAreas"
    static let standard: Double = 10

    static var all: [String: Double] { UserDefaults.standard.dictionary(forKey: key) as? [String: Double] ?? [:] }

    static func value(_ spot: String, lawn: Double) -> Double { min(all[spot.lowercased()] ?? standard, lawn) }

    /// Betroffener Teil des ganzen Rasens (leerer Name): eigene Angabe, sonst geschätzt aus dem Anteil im Foto, sonst 10 m².
    static func affected(share: String?, lawn: Double) -> Double {
        if let own = all[""] { return min(own, lawn) }
        let parts = ["small": 0.1, "quarter": 0.25, "half": 0.5, "most": 0.8]
        guard let part = share.flatMap({ parts[$0] }) else { return min(standard, lawn) }
        return min(max((lawn * part).rounded(), 1), lawn)
    }

    static func isSet(_ spot: String) -> Bool { all[spot.lowercased()] != nil }

    static func save(_ value: Double, for spot: String) {
        var areas = all
        areas[spot.lowercased()] = min(max(value, 1), 20_000)
        UserDefaults.standard.set(areas, forKey: key)
    }

    /// Aus einer Sicherung: Vorhandenes bleibt.
    static func restore(_ areas: [String: Double]) {
        UserDefaults.standard.set(all.merging(areas) { own, _ in own }, forKey: key)
    }

    static func reset() { UserDefaults.standard.removeObject(forKey: key) }
}

/// Eine betroffene Stelle mit ihrer Fläche.
struct SpotPart: Equatable, Identifiable {
    var id: String { name }
    /// Leer = Teil des ganzen Rasens.
    let name: String
    let area: Double
}

/// Menge für einen Schritt: für welche Fläche, wie viel je m², wie viel zusammen. Gerechnet auf dem iPhone.
struct StepPlan: Equatable {
    /// Ob beim Nachsäen der ganze Rasen gemeint ist statt der zuletzt geprüften Stelle.
    static let wholeKey = "rasen.seedWholeLawn"

    let material: Material
    /// Name der Stelle, `nil` = ganzer Rasen.
    let spot: String?
    let area: Double
    let perSquareMeter: Double
    /// Beim Nachsäen: die betroffenen Stellen mit ihrer Fläche; leerer Name = Teil des ganzen Rasens.
    var spotParts: [SpotPart] = []
    /// Beim Dünger: die gerechnete Gabe mit Stickstoff und Grenze.
    var dose: FeedDose?

    var result: Calculator.Result {
        let plain = Calculator.compute(material, perSquareMeter: perSquareMeter, area: area)
        guard dose != nil else { return plain }
        // Die Grenze steckt schon in der Gabe. Ab 1 kg auf 100 g abgerundet, damit die Anzeige nie mehr nennt als erlaubt.
        return Calculator.Result(total: plain.total >= 1000 ? (plain.total / 100).rounded(.down) * 100 : (perSquareMeter * area).rounded(.down), warns: false)
    }
    var parts: (value: String, unit: String) { Calculator.parts(material, total: result.total) }
    var text: String { Calculator.format(material, total: result.total) }

    /// Nur Nachsäen gilt für eine Stelle. Dünger, Wasser und Neuansaat gelten für den ganzen Rasen.
    static func allowsSpot(_ task: CareTask) -> Bool { task.id == "overseed" && task.material == .seedRepair }

    /// `nil`, wenn der Schritt keine Menge hat (Kalk erst nach dem Bodentest).
    static func make(_ task: CareTask, lawnArea: Double, spot: String, wholeLawn: Bool) -> StepPlan? {
        guard let material = task.material, task.id != "soil_test" else { return nil }
        let usesSpot = allowsSpot(task) && !spot.isEmpty && !wholeLawn
        return StepPlan(material: material, spot: usesSpot ? spot : nil,
                        area: usesSpot ? SpotArea.value(spot, lawn: lawnArea) : lawnArea,
                        perSquareMeter: PackValue.value(material))
    }

    /// Nachsaat nur für das, was betroffen ist.
    static func seeding(_ task: CareTask, lawnArea: Double, parts: [SpotPart]) -> StepPlan {
        StepPlan(material: .seedRepair, spot: parts.count == 1 && !parts[0].name.isEmpty ? parts[0].name : nil,
                 area: min(parts.map(\.area).reduce(0, +), lawnArea), perSquareMeter: PackValue.value(.seedRepair), spotParts: parts)
    }

    /// Die Stelle, für die nachgesät wird: die des letzten Befunds, wenn dort etwas zu tun ist.
    static func spot(of check: LawnCheck?) -> String {
        guard let check, let analysis = check.analysis, !analysis.problems.isEmpty else { return "" }
        return check.spot
    }

    /// Schrittweite beim Verstellen der Fläche.
    static func areaStep(_ area: Double) -> Double { area >= 500 ? 50 : (area >= 50 ? 10 : 1) }

    /// Nächster Wert der Fläche: bei Übergängen bleibt die Zahl rund.
    static func changedArea(_ area: Double, up: Bool) -> Double {
        let step = up ? areaStep(area) : areaStep(area - 1)
        let next = up ? (area / step).rounded(.down) * step + step : (area / step).rounded(.up) * step - step
        return min(max(next, 1), 20_000)
    }
}

/// Der Rat zu einem Befund, passend zur Ursache: erst die Ursache angehen, dann nachsäen.
struct Advice: Equatable {
    enum Line: Equatable {
        /// Vorarbeit ohne Menge (Text-Schlüssel).
        case prepare(String)
        /// Der Kalender-Schritt; `shade` = Schattenrasen nehmen.
        case step(shade: Bool)
    }

    let lines: [Line]
    /// Text-Schlüssel eines Hinweises unter den Schritten.
    let note: String?

    static func make(_ analysis: LawnAnalysis, step: MainStep, profile: LawnProfile) -> Advice {
        let kinds = Set(analysis.problems.map(\.kind))
        let moss = kinds.contains("moss")
        let shade = isShade(analysis, profile: profile)
        let seeds = step.task.id == "overseed"
        var lines: [Line] = []
        if moss, step.task.id != "scarify" { lines.append(.prepare("advice.rake")) }
        if seeds, topCause(analysis)?.kind == "compaction" || kinds.contains("compaction") { lines.append(.prepare("advice.loosen")) }
        lines.append(.step(shade: seeds && shade))
        var note: String?
        if shade && seeds {
            note = "advice.sun"
        } else if moss {
            note = "advice.cause"
        }
        return Advice(lines: lines, note: note)
    }

    static func topCause(_ analysis: LawnAnalysis) -> Cause? { analysis.problems.first?.causes.first }

    /// Zu wenig Licht: laut Befund (wahrscheinlichste Ursache) oder laut eigener Angabe zum ganzen Rasen.
    static func isShade(_ analysis: LawnAnalysis, profile: LawnProfile) -> Bool {
        if let cause = topCause(analysis), cause.kind == "light", cause.level == .likely { return true }
        return analysis.problems.contains { $0.kind == "too_much_shade" } || profile.sun == .shady || profile.use == .shade
    }
}

/// Zerlegt einen Text in seine Sätze (für die Arbeitsschritte).
enum Sentences {
    static func split(_ text: String) -> [String] {
        var result: [String] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { part, _, _, _ in
            let trimmed = (part ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { result.append(trimmed) }
        }
        return result
    }
}
