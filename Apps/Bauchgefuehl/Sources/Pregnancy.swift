import Foundation
import SwiftUI
import PhotoCore

/// Schwangerschaftswoche aus dem errechneten Geburtstermin (280 Tage nach Beginn der letzten Periode).
enum Pregnancy {
    static let dueKey = "bauch.dueDate"
    static let dietKey = "bauch.diet"
    static let toxoKey = "bauch.toxo"

    /// Geburtstermin aus der angegebenen Woche (vollendete Wochen, z. B. 12 = "12+0").
    static func dueDate(fromWeek week: Int, now: Date = .now, calendar: Calendar = .current) -> Date {
        let clamped = min(max(week, 1), 42)
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: 280 - clamped * 7, to: today) ?? today
    }

    /// Vollendete Wochen und Tage, z. B. (23, 4) = "23+4". Begrenzt auf 0+0 bis 42+6.
    static func progress(due: Date, now: Date = .now, calendar: Calendar = .current) -> (week: Int, day: Int) {
        let daysLeft = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: due)).day ?? 0
        let gestational = min(max(280 - daysLeft, 0), 42 * 7 + 6)
        return (gestational / 7, gestational % 7)
    }

    /// Drittel der Schwangerschaft: 1 bis 12+6, 2 bis 27+6, danach 3.
    static func trimester(week: Int) -> Int {
        if week < 13 { return 1 }
        if week < 28 { return 2 }
        return 3
    }

    static func daysUntilDue(_ due: Date, now: Date = .now, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: due)).day ?? 0
    }

    /// Gespeicherter Termin oder `nil`, wenn noch keiner eingetragen ist.
    static var storedDue: Date? {
        let raw = UserDefaults.standard.double(forKey: dueKey)
        return raw > 0 ? Date(timeIntervalSince1970: raw) : nil
    }

    static var currentWeek: Int? { storedDue.map { progress(due: $0).week } }

    /// Nach dem Fragebogen: Woche in einen Termin umrechnen und merken.
    static func store(answers: OnboardingAnswers) {
        let defaults = UserDefaults.standard
        if let week = answers.int("week") {
            defaults.set(dueDate(fromWeek: week).timeIntervalSince1970, forKey: dueKey)
        }
        if let diet = answers["diet"] { defaults.set(diet, forKey: dietKey) }
        if let toxo = answers["toxo"] { defaults.set(toxo, forKey: toxoKey) }
    }

    /// "SSW 23+4" bzw. "Week 23 + 4 days".
    static func label(week: Int, day: Int) -> String { T("week.label", week, day) }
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

    static func dayString(_ date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func date(from day: String, calendar: Calendar = .current) -> Date? {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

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

    static func schedule(hour: Int) async {
        Reminders.cancel([reminderID])
        guard await Reminders.requestPermission() else {
            UserDefaults.standard.set(false, forKey: reminderKey)
            return
        }
        await Reminders.scheduleDaily(id: reminderID, hour: hour, minute: 0, title: T("app.name"), body: T("rem.supplement"))
    }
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
        var verdict: Verdict = .ok
        for item in analysis.items {
            verdict = max(verdict, itemVerdict(item, answer: answers[item.name]))
        }
        // Ohne Zutaten-Treffer gilt das KI-Urteil, außer es wurde durch Antworten geklärt.
        if answers.isEmpty { verdict = max(verdict, Verdict(raw: analysis.verdict) == .unclear ? .caution : Verdict(raw: analysis.verdict)) }
        if let table = Lexicon.match(analysis.dishName), table.ifYes == nil { verdict = max(verdict, table.verdict) }
        if analysis.containsAlcohol { verdict = max(verdict, .avoid) }
        // Unsicher gelesen ist nie Grün (Messlatte A12).
        if analysis.confidence == "low" { verdict = max(verdict, .caution) }
        if analysis.caffeineMg > 0, caffeineToday + analysis.caffeineMg > Caffeine.dailyLimit {
            verdict = max(verdict, .caution)
        }
        return verdict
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

    /// Kommt die Einstufung aus der Tabelle auf dem Gerät?
    static func fromTable(_ item: FoodItem) -> LexiconEntry? { Lexicon.match(item.name) }

    /// Zutaten nach Stufe sortiert (Rot zuerst).
    static func sortedItems(_ analysis: FoodCheckAnalysis, answers: Answers = [:]) -> [FoodItem] {
        analysis.items.enumerated().sorted { lhs, rhs in
            let left = itemVerdict(lhs.element, answer: answers[lhs.element.name])
            let right = itemVerdict(rhs.element, answer: answers[rhs.element.name])
            return left == right ? lhs.offset < rhs.offset : left > right
        }.map(\.element)
    }
}

/// Alkohol ist in jeder Menge Rot (ganze Wörter, damit "Weintrauben" nicht anschlägt).
enum AlcoholNet {
    private static let words = ["wein", "wine", "bier", "beer", "sekt", "rum", "gin", "wodka", "vodka", "likör", "sake",
                                "prosecco", "champagner", "champagne", "rotwein", "weißwein", "weisswein", "aperol", "amaretto"]

    static func contains(_ text: String) -> Bool {
        let lower = text.lowercased()
        if lower.contains("alkoholfrei") || lower.contains("alcohol-free") || lower.contains("non-alcoholic") { return false }
        let found = Set(lower.components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty })
        return words.contains { found.contains($0) }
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
            // Offene Frage bleibt im geteilten Text sichtbar, damit Gelb nicht wie Grün wirkt (Messlatte Nr. 37).
            if let answer = answers[item.name] {
                lines.append("  " + T(answer ? "answer.was.yes" : "answer.was.no"))
            } else if let question = SafetyRules.decidingQuestion(item) {
                lines.append("  " + T("share.open", question.text))
            }
        }
        lines.append("")
        lines.append(T("share.footer"))
        return lines.joined(separator: "\n")
    }

    /// Ganzer Verlauf als Text (Export, z. B. für die Hebamme). Ohne Fotos.
    static func history(_ checks: [FoodCheck]) -> String {
        var lines = [T("history.export.title"), ""]
        for check in checks {
            let date = check.date.formatted(date: .abbreviated, time: .shortened)
            let week = check.week > 0 ? " · " + T("history.export.week", check.week) : ""
            let byAnswer = check.answers.isEmpty ? "" : " " + T("history.export.byAnswer")
            lines.append("\(date)\(week) · \(check.dishName): \(check.verdict.short)\(byAnswer)")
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
    var color: Color {
        switch self {
        case .ok: return Color(hex: 0x2E9E6A)
        case .caution: return Color(hex: 0xE59A1C)
        case .avoid: return Color(hex: 0xD6455D)
        case .unclear: return Color(hex: 0x7A6E8A)
        }
    }

    var title: String { T("verdict.\(rawValue)") }
    var short: String { T("verdict.\(rawValue).short") }
}
