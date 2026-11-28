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

// MARK: - Sicherheits-Regeln der App

/// Die App kann die Einschätzung der KI nur strenger machen, nie milder ("im Zweifel Rot").
enum SafetyRules {
    /// Endgültige Ampel aus KI-Antwort, eigener Wortliste und Koffein des Tages.
    static func finalVerdict(_ analysis: FoodCheckAnalysis, caffeineToday: Int = 0) -> Verdict {
        guard analysis.isFood, analysis.photoQuality != "poor" else { return .unclear }
        var verdict = Verdict(raw: analysis.verdict)
        for item in analysis.items {
            verdict = max(verdict, itemVerdict(item))
        }
        if let net = KeywordNet.level(for: analysis.dishName) { verdict = max(verdict, net) }
        if analysis.containsAlcohol { verdict = max(verdict, .avoid) }
        // "Nichts gefunden" ist nie Grün, wenn die KI selbst unsicher ist (Messlatte A12).
        if analysis.confidence == "low" { verdict = max(verdict, .caution) }
        if analysis.caffeineMg > 0, caffeineToday + analysis.caffeineMg > Caffeine.dailyLimit {
            verdict = max(verdict, .caution)
        }
        return verdict
    }

    /// Ampel einer Zutat: KI-Stufe oder strenger, wenn die Wortliste anschlägt.
    static func itemVerdict(_ item: FoodItem) -> Verdict {
        var verdict = Verdict(raw: item.status)
        if verdict == .unclear { verdict = .caution }
        if let net = KeywordNet.level(for: item.name) { verdict = max(verdict, net) }
        if item.risk == "alcohol" { verdict = max(verdict, .avoid) }
        return verdict
    }

    /// Zutaten nach Strenge sortiert (Rot zuerst).
    static func sortedItems(_ analysis: FoodCheckAnalysis) -> [FoodItem] {
        analysis.items.enumerated().sorted { lhs, rhs in
            let left = itemVerdict(lhs.element), right = itemVerdict(rhs.element)
            return left == right ? lhs.offset < rhs.offset : left > right
        }.map(\.element)
    }
}

/// Sicherheitsnetz: bekannte Risiko-Lebensmittel, falls die KI sie milder bewertet.
enum KeywordNet {
    /// Ganze Wörter (kurz und mehrdeutig, z. B. "Wein" nicht in "Weintrauben").
    private static let avoidWords = ["wein", "wine", "bier", "beer", "sekt", "rum", "gin", "wodka", "vodka", "likör",
                                     "mett", "leber", "liver", "austern", "auster", "oyster", "oysters", "sake"]
    /// Wortteile (eindeutig genug, um auch in zusammengesetzten Wörtern zu gelten).
    private static let avoidParts = ["rohmilch", "raw milk", "raw-milk", "sushi", "sashimi", "tatar", "tartare", "carpaccio",
                                     "räucherlachs", "raeucherlachs", "smoked salmon", "graved", "gravlax", "ceviche",
                                     "tiramisu", "energy", "rotwein", "weißwein", "weisswein", "prosecco", "champagner",
                                     "champagne", "cocktail", "aperol", "parmaschinken", "serrano", "prosciutto",
                                     "teewurst", "zwiebelmett", "leberwurst", "leberpastete", "pâté", "schwertfisch",
                                     "swordfish", "haifisch", "shark", "tonic", "bitter lemon", "rohes ei", "raw egg",
                                     "mousse au chocolat", "zabaione", "mascarpone-creme", "keksteig", "cookie dough"]
    private static let cautionWords = ["brie", "camembert", "gorgonzola", "roquefort", "feta", "kaffee", "coffee",
                                       "espresso", "cappuccino", "latte", "cola", "matcha"]
    private static let cautionParts = ["thunfisch", "tuna", "lakritz", "liquorice", "licorice", "softeis", "soft serve",
                                       "sprossen", "sprouts", "schimmelkäse", "blauschimmel", "salbeitee", "sage tea",
                                       "himbeerblättertee", "raspberry leaf", "räucherforelle", "makrele", "feinkostsalat"]

    static func level(for text: String) -> Verdict? {
        let lower = text.lowercased()
        guard !lower.isEmpty else { return nil }
        let words = Set(lower.components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty })
        if avoidParts.contains(where: { lower.contains($0) }) || avoidWords.contains(where: { words.contains($0) }) {
            return .avoid
        }
        if cautionParts.contains(where: { lower.contains($0) }) || cautionWords.contains(where: { words.contains($0) }) {
            return .caution
        }
        return nil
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
