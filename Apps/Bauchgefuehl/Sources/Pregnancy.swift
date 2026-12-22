import Foundation
import SwiftUI
import PhotoCore

/// Kalendertag ohne Uhrzeit und Zeitzone („2027-04-14“). Ein Termin ist ein Tag, kein Zeitpunkt:
/// Auf Reisen und bei der Zeitumstellung bleibt er derselbe.
enum CalendarDay {
    /// Immer gregorianisch, auch wenn das iPhone einen anderen Kalender zeigt.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    static func string(_ date: Date, calendar: Calendar = CalendarDay.calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func date(_ day: String, calendar: Calendar = CalendarDay.calendar) -> Date? {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1...12).contains(parts[1]), (1...31).contains(parts[2]),
              let date = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) else { return nil }
        return calendar.startOfDay(for: date)
    }
}

/// Schwangerschaftswoche aus dem errechneten Geburtstermin (280 Tage nach Beginn der letzten Periode).
enum Pregnancy {
    /// Termin als Kalendertag.
    static let dueDayKey = "bauch.dueDay"
    /// Bis Fassung 2: Termin als Zeitpunkt. Wird beim Start einmal übernommen.
    static let legacyDueKey = "bauch.dueDate"
    static let dietKey = "bauch.diet"
    static let toxoKey = "bauch.toxo"
    static let length = 280
    /// Weiter als 42+6 zählt die App nicht.
    static let maxDays = 42 * 7 + 6

    /// Vollendete Tage seit Beginn der letzten Periode, nicht begrenzt.
    static func gestationalDays(due: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> Int {
        length - daysUntilDue(due, now: now, calendar: calendar)
    }

    /// Vollendete Wochen und Tage, z. B. (23, 4) = "23+4". Begrenzt auf 0+0 bis 42+6.
    static func progress(due: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> (week: Int, day: Int) {
        let days = min(max(gestationalDays(due: due, now: now, calendar: calendar), 0), maxDays)
        return (days / 7, days % 7)
    }

    /// Drittel der Schwangerschaft: 1 bis 12+6, 2 bis 27+6, danach 3.
    static func trimester(week: Int) -> Int {
        if week < 13 { return 1 }
        if week < 28 { return 2 }
        return 3
    }

    /// Tage bis zum Termin; nach dem Termin negativ.
    static func daysUntilDue(_ due: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: due)).day ?? 0
    }

    /// „noch 114 Tage“, „heute ist dein Termin“, „5 Tage über dem Termin“.
    static func countdown(_ due: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> String {
        let left = daysUntilDue(due, now: now, calendar: calendar)
        switch left {
        case ..<(-1): return T("home.daysover", -left)
        case -1: return T("home.daysover.one")
        case 0: return T("home.duetoday")
        case 1: return T("home.daysleft.one")
        default: return T("home.daysleft", left)
        }
    }

    /// Zwei Wochen nach dem Termin fragt die App sanft, wie es weitergehen soll.
    static func asksHowToContinue(due: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> Bool {
        daysUntilDue(due, now: now, calendar: calendar) <= -14
    }

    /// Gespeicherter Termin oder `nil`, wenn noch keiner eingetragen ist.
    static var storedDue: Date? { storedDue(UserDefaults.standard) }

    static func storedDue(_ defaults: UserDefaults, calendar: Calendar = CalendarDay.calendar) -> Date? {
        defaults.string(forKey: dueDayKey).flatMap { CalendarDay.date($0, calendar: calendar) }
    }

    static func setDue(_ due: Date, defaults: UserDefaults = .standard) {
        defaults.set(CalendarDay.string(due), forKey: dueDayKey)
    }

    /// Früher gespeicherten Zeitpunkt einmal in einen Kalendertag umschreiben.
    /// Gespeichert war Mitternacht Ortszeit; nach einer Reise liegt sie bis zu einen halben Tag daneben, darum plus zwölf Stunden.
    static func migrate(_ defaults: UserDefaults = .standard, calendar: Calendar = CalendarDay.calendar) {
        let raw = defaults.double(forKey: legacyDueKey)
        defer { defaults.removeObject(forKey: legacyDueKey) }
        guard raw > 0, defaults.string(forKey: dueDayKey) == nil else { return }
        defaults.set(CalendarDay.string(Date(timeIntervalSince1970: raw).addingTimeInterval(12 * 3600), calendar: calendar), forKey: dueDayKey)
    }

    static var currentWeek: Int? { storedDue.map { progress(due: $0).week } }

    /// "SSW 23+4" bzw. "Week 23+4".
    static func label(week: Int, day: Int) -> String { T("week.label", week, day) }
}

// MARK: - Wege zum Termin

/// Vier Wege zum Geburtstermin. Alle rechnen in ganzen Kalendertagen.
enum DueInput: Equatable {
    /// Steht im Mutterpass.
    case dueDate(Date)
    /// Erster Tag der letzten Periode; bei anderer Zykluslänge als 28 Tagen verschiebt sich der Termin (erweiterte Naegele-Regel).
    case lastPeriod(Date, cycle: Int)
    /// Woche von heute, vollendete Wochen und Tage („23+4“).
    case week(Int, Int)
    /// Kinderwunsch-Behandlung: Tag des Transfers und Alter des Embryos in Tagen.
    case transfer(Date, embryoDay: Int)

    enum Way: String, CaseIterable, Identifiable {
        case dueDate, week, lastPeriod, transfer
        var id: String { rawValue }
    }

    func due(now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> Date? {
        func shift(_ date: Date, _ days: Int) -> Date? {
            calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: date)).map { calendar.startOfDay(for: $0) }
        }
        switch self {
        case .dueDate(let date): return shift(date, 0)
        case .lastPeriod(let date, let cycle): return shift(date, Pregnancy.length + min(max(cycle, 21), 45) - 28)
        case .week(let week, let day): return shift(now, Pregnancy.length - week * 7 - day)
        case .transfer(let date, let embryoDay): return shift(date, 266 - embryoDay)
        }
    }

    /// Passt das Ergebnis zu einer laufenden Schwangerschaft (0+0 bis 42+6)?
    static func isPlausible(due: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> Bool {
        (0...Pregnancy.maxDays).contains(Pregnancy.gestationalDays(due: due, now: now, calendar: calendar))
    }
}

// MARK: - Zustand der Begleitung

/// Läuft die Begleitung, oder ist sie zu Ende (Geburt oder Verlust)? Nach dem Ende zeigt die App keine Baby-Inhalte mehr.
enum PregnancyPhase: String {
    case active, born, loss

    static let key = "bauch.phase"
    var isClosed: Bool { self != .active }

    static func current(_ defaults: UserDefaults = .standard) -> PregnancyPhase {
        PregnancyPhase(rawValue: defaults.string(forKey: key) ?? "") ?? .active
    }

    /// Beendet die Begleitung: Termin weg, tägliche Erinnerung aus, Einträge bleiben. Mitteilungen löscht `OwnReminders`.
    static func close(_ phase: PregnancyPhase, defaults: UserDefaults = .standard) {
        defaults.set(phase.rawValue, forKey: key)
        defaults.removeObject(forKey: Pregnancy.dueDayKey)
        defaults.removeObject(forKey: Pregnancy.legacyDueKey)
        defaults.set(false, forKey: SupplementLog.reminderKey)
    }

    /// Neue Begleitung mit neuem Termin.
    static func start(due: Date, defaults: UserDefaults = .standard) {
        // Haken der vorigen Schwangerschaft gelten nicht für die neue.
        if current(defaults).isClosed { defaults.removeObject(forKey: CareStep.doneKey) }
        Pregnancy.setDue(due, defaults: defaults)
        defaults.removeObject(forKey: key)
    }
}

// MARK: - Koffein

enum Caffeine {
    /// Höchstens 200 mg am Tag (EFSA, Netzwerk Gesund ins Leben).
    static let dailyLimit = 200

    enum Drink: String, CaseIterable, Identifiable {
        case espresso, coffee, cappuccino, blackTea, greenTea, cola, chocolate
        var id: String { rawValue }

        /// Grobe Durchschnittswerte je Portion.
        var mg: Int {
            switch self {
            case .espresso: return 80
            case .coffee: return 90
            case .cappuccino: return 80
            case .blackTea: return 45
            case .greenTea: return 30
            case .cola: return 35
            case .chocolate: return 40
            }
        }

        var symbol: String {
            switch self {
            case .espresso: return "cup.and.saucer.fill"
            case .coffee: return "mug.fill"
            case .cappuccino: return "cup.and.saucer"
            case .blackTea: return "leaf.fill"
            case .greenTea: return "leaf"
            case .cola: return "takeoutbag.and.cup.and.straw.fill"
            case .chocolate: return "square.grid.3x3.fill"
            }
        }
    }

    static func total(_ entries: [CaffeineEntry], on day: Date = .now, calendar: Calendar = .current) -> Int {
        entries.filter { calendar.isDate($0.date, inSameDayAs: day) }.reduce(0) { $0 + $1.mg }
    }

    /// Tage der letzten `days` Tage (ohne heute), an denen etwas eingetragen wurde und die Grenze eingehalten ist.
    static func calmDays(_ entries: [CaffeineEntry], days: Int = 7, now: Date = .now, calendar: Calendar = .current) -> Int {
        (1...days).filter { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: now) else { return false }
            let list = entries.filter { calendar.isDate($0.date, inSameDayAs: day) }
            return !list.isEmpty && list.reduce(0) { $0 + $1.mg } <= dailyLimit
        }.count
    }
}

// MARK: - Folsäure und Jod

/// Abhaken "Heute genommen". Nur Tage, keine Mengen: die Menge bespricht man mit Ärztin oder Hebamme.
enum SupplementLog {
    static let key = "bauch.supplementDays"
    static let reminderKey = "bauch.reminder"
    static let reminderHourKey = "bauch.reminderHour"
    static let reminderID = "bauch.supplement"

    static func dayString(_ date: Date) -> String { CalendarDay.string(date) }

    static func date(from day: String) -> Date? { CalendarDay.date(day) }

    static func days(_ defaults: UserDefaults = .standard) -> Set<String> {
        Set(defaults.stringArray(forKey: key) ?? [])
    }

    static func isTaken(on date: Date = .now, defaults: UserDefaults = .standard) -> Bool {
        days(defaults).contains(dayString(date))
    }

    static func toggle(on date: Date = .now, defaults: UserDefaults = .standard) {
        var set = days(defaults)
        let day = dayString(date)
        if set.contains(day) { set.remove(day) } else { set.insert(day) }
        defaults.set(set.sorted(), forKey: key)
    }

    static func streak(defaults: UserDefaults = .standard, now: Date = .now) -> (current: Int, best: Int) {
        Streaks.compute(dates: days(defaults).compactMap { date(from: $0) }, now: now)
    }

    /// Plant die tägliche Erinnerung. `false`, wenn Mitteilungen nicht erlaubt sind: dann bleibt der Schalter aus.
    @discardableResult
    static func schedule(hour: Int, defaults: UserDefaults = .standard) async -> Bool {
        Reminders.cancel([reminderID])
        let allowed = await Reminders.requestPermission()
        defaults.set(allowed, forKey: reminderKey)
        guard allowed else { return false }
        await Reminders.scheduleDaily(id: reminderID, hour: hour, minute: 0, title: T("app.name"), body: T("rem.supplement"))
        return true
    }

    /// Nach einem Sprachwechsel: Mitteilung mit neuem Text planen, ohne nach der Erlaubnis zu fragen.
    static func refreshText(_ defaults: UserDefaults = .standard) async {
        guard defaults.bool(forKey: reminderKey), await Reminders.isAuthorized() else { return }
        await schedule(hour: hour(defaults), defaults: defaults)
    }

    static func hour(_ defaults: UserDefaults = .standard) -> Int { defaults.object(forKey: reminderHourKey) as? Int ?? 8 }
}

// MARK: - Regeln der App

/// Ampel aus KI-Antwort, Tabelle auf dem Gerät und Antworten der Nutzerin.
/// Rot nur bei belegtem Risiko; was von Zubereitung oder Herkunft abhängt, ist Gelb mit einer Frage.
/// Unlesbar oder kein Essen ergibt kein Urteil ("bitte neu fotografieren").
enum SafetyRules {
    /// Antworten auf die Entscheidungsfragen, je Zutat-Name: `true` = ja.
    typealias Answers = [String: Bool]

    static func finalVerdict(_ analysis: FoodCheckAnalysis, caffeineToday: Int = 0, answers: Answers = [:]) -> Verdict {
        guard analysis.isUsable else { return .unclear }
        let items = effectiveItems(analysis)
        var verdict = items.map { itemVerdict($0, answer: answers[$0.name]) }.max() ?? .caution
        // Das Gesamturteil der KI zählt mit. Eine Antwort klärt nur das, wonach gefragt wurde: Ist das Gesamturteil strenger
        // als jede einzelne Zutat, bleibt es auch nach allen Antworten bestehen.
        let overall = Verdict(raw: analysis.verdict)
        let strictestItem = items.map(baseVerdict).max() ?? .ok
        if answers.isEmpty || overall > strictestItem { verdict = max(verdict, overall) }
        if let table = Lexicon.match(analysis.dishName), table.ifYes == nil { verdict = max(verdict, table.verdict) }
        if analysis.containsAlcohol { verdict = max(verdict, .avoid) }
        // Unsicher gelesen ist nie Grün (Messlatte A12).
        if analysis.confidence == "low" { verdict = max(verdict, .caution) }
        if analysis.caffeineMg > 0, caffeineToday + analysis.caffeineMg > Caffeine.dailyLimit {
            verdict = max(verdict, .caution)
        }
        return verdict
    }

    /// Zutaten der KI. Sagt sie „passt“, obwohl das Gericht selbst eine offene Frage hat (Tiramisu: rohes Ei?),
    /// kommt das Gericht mit der Frage aus der Tabelle dazu.
    static func effectiveItems(_ analysis: FoodCheckAnalysis) -> [FoodItem] {
        guard analysis.photoKind != "menu", analysis.items.allSatisfy({ baseVerdict($0) == .ok }), Verdict(raw: analysis.verdict) == .ok,
              let entry = Lexicon.match(analysis.dishName), entry.question != nil,
              !analysis.items.contains(where: { $0.name == analysis.dishName }) else { return analysis.items }
        let dish = FoodItem(name: analysis.dishName, status: Verdict.caution.rawValue, risk: "none", reason: entry.detail,
                            saferOption: "", question: "", ifYes: Verdict.caution.rawValue, ifNo: Verdict.caution.rawValue)
        return [dish] + analysis.items
    }

    /// Die Frage, die eine gelbe Zutat entscheidet (von der KI, sonst aus der Tabelle), mit den Stufen je Antwort.
    static func decidingQuestion(_ item: FoodItem) -> (text: String, yes: Verdict, no: Verdict)? {
        guard baseVerdict(item) == .caution, item.risk != "alcohol" else { return nil }
        if !item.question.isEmpty {
            return (item.question, Verdict(raw: item.ifYes), Verdict(raw: item.ifNo))
        }
        if let entry = Lexicon.match(item.name), let question = entry.question, let yes = entry.ifYes, let no = entry.ifNo {
            return (question, yes, no)
        }
        return nil
    }

    /// Stufe einer Zutat ohne Antwort: KI-Stufe, mindestens die Stufe aus der Tabelle; Alkohol immer Rot.
    static func baseVerdict(_ item: FoodItem) -> Verdict {
        var verdict = Verdict(raw: item.status)
        if verdict == .unclear { verdict = .caution }
        if let table = Lexicon.match(item.name) { verdict = max(verdict, table.verdict) }
        if item.risk == "alcohol" || AlcoholNet.contains(item.name) { verdict = .avoid }
        return verdict
    }

    /// Stufe einer Zutat; eine Antwort auf die Entscheidungsfrage ersetzt Gelb durch das Ergebnis der Antwort.
    static func itemVerdict(_ item: FoodItem, answer: Bool? = nil) -> Verdict {
        let base = baseVerdict(item)
        guard let answer, let question = decidingQuestion(item) else { return base }
        let decided = answer ? question.yes : question.no
        return decided == .unclear ? .caution : decided
    }

    /// Gelb ohne Frage bei einem Mengen-Risiko (Koffein, Quecksilber, Vitamin A, Kräuter, Süßstoff): „In Maßen“.
    /// Keine vierte Farbe, nur ein genaueres Wort für Gelb.
    static func isModerate(_ item: FoodItem, level: Verdict) -> Bool {
        level == .caution && decidingQuestion(item) == nil
            && ["caffeine", "mercury", "vitamin_a", "herbal", "sweetener"].contains(item.risk)
    }

    /// Die nächste unbeantwortete Frage (strengste Zutat zuerst).
    static func openQuestion(_ analysis: FoodCheckAnalysis, answers: Answers = [:]) -> (item: FoodItem, text: String)? {
        for item in sortedItems(analysis) where answers[item.name] == nil {
            if let question = decidingQuestion(item) { return (item, question.text) }
        }
        return nil
    }

    /// Kommt die Einstufung aus der Tabelle auf dem Gerät?
    static func fromTable(_ item: FoodItem) -> LexiconEntry? { Lexicon.match(item.name) }

    /// Zutaten nach Stufe sortiert (Rot zuerst).
    static func sortedItems(_ analysis: FoodCheckAnalysis, answers: Answers = [:]) -> [FoodItem] {
        effectiveItems(analysis).enumerated().sorted { lhs, rhs in
            let left = itemVerdict(lhs.element, answer: answers[lhs.element.name])
            let right = itemVerdict(rhs.element, answer: answers[rhs.element.name])
            return left == right ? lhs.offset < rhs.offset : left > right
        }.map(\.element)
    }
}

/// Überschrift des Ergebnisses: sagt bei Gelb gleich, worauf es ankommt („Nur gut durchgegart“).
enum ResultHeadline {
    /// Je Eintrag der Tabelle, wenn die Frage aus der Tabelle kommt.
    static let byEntry: [String: String] = [
        "softcheese": "past", "feta": "past", "goatcheese": "past",
        "bluecheese": "hot", "salami": "hot", "doener": "hot", "smokedsalmon": "hot", "hotsmoked": "hot",
        "leberkaese": "hot", "sausage": "hot", "bacon": "hot",
        "shrimp": "cook", "mussels": "cook", "sprouts": "cook", "frozenberries": "cook",
        "tiramisu": "egg", "hollandaise": "egg", "cutfruit": "fresh", "delisalad": "fresh", "softice": "packed",
        "tuna": "little", "liquorice": "little", "herbaltea": "little", "seaweed": "little", "cinnamon": "little", "sweetener": "little",
        "coffee": "caffeine", "greentea": "caffeine"
    ]
    /// Je Risiko, wenn die Frage von der KI kommt. Listerien haben viele Ursachen: dann nur „Erst kurz prüfen“.
    static let byRisk: [String: String] = [
        "toxoplasma": "cook", "salmonella": "cook", "raw_egg": "egg", "mercury": "little", "vitamin_a": "little",
        "herbal": "little", "sweetener": "little", "caffeine": "caffeine"
    ]
    static let all = ["cook", "past", "hot", "egg", "fresh", "packed", "little", "caffeine", "check"]

    static func key(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:]) -> String {
        guard verdict == .caution else { return "verdict.\(verdict.rawValue)" }
        let item = SafetyRules.openQuestion(analysis, answers: answers)?.item
            ?? SafetyRules.sortedItems(analysis, answers: answers).first { SafetyRules.itemVerdict($0, answer: answers[$0.name]) == .caution }
        guard let item else { return "act.check" }
        if item.question.isEmpty, let entry = Lexicon.match(item.name), let action = byEntry[entry.id] { return "act.\(action)" }
        return "act.\(byRisk[item.risk] ?? "check")"
    }

    /// „Hackfleisch: innen nicht mehr rosa?“ – der Name nur, wenn er nicht schon in der Frage steht.
    static func line(name: String, question: String) -> String {
        if question.lowercased().contains(name.lowercased()) { return question }
        return "\(name): \(question)"
    }
}

/// Alkohol ist in jeder Menge Rot (ganze Wörter, damit "Weintrauben" nicht anschlägt), in allen Sprachen der App.
enum AlcoholNet {
    static let words: Set<String> = [
        "wein", "bier", "sekt", "rum", "gin", "wodka", "likör", "sake", "schnaps", "prosecco", "champagner", "rotwein", "weißwein",
        "weisswein", "glühwein", "aperol", "amaretto", "eierlikör", "portwein",
        "wine", "beer", "vodka", "champagne", "whisky", "whiskey", "brandy", "cognac", "liqueur", "cider", "sherry",
        "vin", "bière", "rhum", "cidre", "liqueurs",
        "vino", "cerveza", "ron", "champán", "cava", "licor", "sidra",
        "birra", "spumante", "liquore", "grappa", "marsala", "limoncello",
        "vinho", "cerveja", "espumante",
        "wijn", "likeur", "jenever",
        "wino", "wina", "piwo", "piwa", "wódka", "likier", "nalewka", "szampan"
    ]
    /// Essig aus Wein und ausdrücklich alkoholfreie Getränke sind kein Alkohol-Treffer (letztere bewertet die Tabelle).
    private static let exempt = ["essig", "vinegar", "vinaigre", "vinagre", "aceto", "azijn", "ocet", "alkoholfrei", "alcohol-free",
                                 "non-alcoholic", "sans alcool", "sin alcohol", "analcolic", "sem álcool", "alcoholvrij", "bezalkoholow"]
    private static let vinegar = exempt.prefix(7)

    static func isVinegar(_ text: String) -> Bool {
        let lower = text.lowercased()
        return vinegar.contains { lower.contains($0) }
    }

    static func contains(_ text: String) -> Bool {
        let lower = text.lowercased()
        if exempt.contains(where: { lower.contains($0) }) { return false }
        return lower.components(separatedBy: CharacterSet.letters.inverted).contains { words.contains($0) }
    }
}

// MARK: - Teilen

/// Ergebnis als kurzer Text zum Teilen (z. B. an Partner oder Hebamme). Enthält kein Foto.
enum ShareSummary {
    static func text(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:]) -> String {
        var lines = ["\(analysis.dishName): \(verdict.title)"]
        if !analysis.verdictReason.isEmpty { lines.append(analysis.verdictReason) }
        for item in SafetyRules.sortedItems(analysis, answers: answers) {
            let level = SafetyRules.itemVerdict(item, answer: answers[item.name])
            lines.append("• \(item.name): \(level.short)" + (item.reason.isEmpty ? "" : " – \(item.reason)"))
        }
        lines.append("")
        lines.append(T("share.footer"))
        return lines.joined(separator: "\n")
    }

    /// Ganzer Verlauf als Text (Export, z. B. für die Hebamme). Ohne Fotos.
    static func history(_ checks: [FoodCheck]) -> String {
        var lines = [T("history.export.title"), ""]
        for check in checks {
            let date = check.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale))
            let week = check.week > 0 ? " · " + T("history.export.week", check.week) : ""
            lines.append("\(date)\(week) · \(check.dishName): \(check.verdict.short)")
            if let reason = check.analysis?.verdictReason, !reason.isEmpty { lines.append("  \(reason)") }
        }
        lines.append("")
        lines.append(T("share.footer"))
        return lines.joined(separator: "\n")
    }
}

// MARK: - Name des Risikos

/// Name des Risikos (Listerien, Toxoplasmose …) für gelbe und rote Zutaten.
enum RiskName {
    static let known = ["listeria", "toxoplasma", "salmonella", "raw_egg", "alcohol", "caffeine", "mercury", "vitamin_a", "herbal", "sweetener"]

    static func text(_ risk: String) -> String? {
        known.contains(risk) ? T("risk.\(risk)") : nil
    }
}

// MARK: - Farben der Ampel

extension Verdict {
    /// Als Schrift und Symbol lesbar (mindestens 4,5:1 auf Weiß bzw. auf Dunkel).
    var color: Color {
        switch self {
        case .ok: return Color.dynamic(light: 0x1F7A4D, dark: 0x5CC08D)
        case .caution: return Color.dynamic(light: 0xB45F00, dark: 0xF0A24A)
        case .avoid: return Color.dynamic(light: 0xB3263F, dark: 0xF07A8C)
        case .unclear: return Pass.mute
        }
    }

    var title: String { T("verdict.\(rawValue)") }
    var short: String { T("verdict.\(rawValue).short") }
}
