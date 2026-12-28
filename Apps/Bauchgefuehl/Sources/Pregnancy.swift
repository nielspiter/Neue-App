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

    /// Kalendertage zwischen zwei Zeitpunkten, von Mittag zu Mittag gezählt: Wo die Sommerzeit um Mitternacht beginnt
    /// (Ägypten, Chile, Azoren), gibt es an diesem Tag keine 0 Uhr und der Tag wäre eine Stunde zu kurz.
    static func days(from: Date, to: Date, calendar: Calendar = CalendarDay.calendar) -> Int {
        func noon(_ date: Date) -> Date {
            var parts = calendar.dateComponents([.year, .month, .day], from: date)
            parts.hour = 12
            return calendar.date(from: parts) ?? date
        }
        return calendar.dateComponents([.day], from: noon(from), to: noon(to)).day ?? 0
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
        CalendarDay.days(from: now, to: due, calendar: calendar)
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

    static func currentWeek(now: Date = .now) -> Int? { storedDue.map { progress(due: $0, now: now).week } }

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
    /// Nach dem Ende alles gelöscht. Merkt sich nur das, damit die App nicht von selbst wieder nach einem Termin fragt.
    case cleared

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
        await Reminders.scheduleDaily(id: reminderID, hour: hour, minute: 0, title: ReminderText.title(nil, detailed: ReminderText.isDetailed(defaults)),
                                      body: ReminderText.supplement(detailed: ReminderText.isDetailed(defaults)))
        return true
    }

    /// Nach einem Sprachwechsel oder „Mitteilungen mit genauem Text“: Mitteilung mit neuem Text planen, ohne nach der Erlaubnis zu fragen.
    static func refreshText(_ defaults: UserDefaults = .standard) async {
        guard defaults.bool(forKey: reminderKey), await Reminders.isAuthorized() else { return }
        await schedule(hour: hour(defaults), defaults: defaults)
    }

    static func hour(_ defaults: UserDefaults = .standard) -> Int { defaults.object(forKey: reminderHourKey) as? Int ?? 8 }
}

// MARK: - Regeln der App

/// Eine Ja/Nein-Frage zu einer Zutat: von der KI oder aus der Tabelle (`entryID`). Sie klärt nur das Risiko, nach dem sie fragt.
struct FoodQuestion: Equatable {
    /// Schlüssel der Antwort: Name der Zutat, bei jeder weiteren Frage zur selben Zutat ergänzt.
    let key: String
    let item: FoodItem
    let text: String
    let yes: Verdict
    let no: Verdict
    let entryID: String?

    func level(_ answer: Bool?) -> Verdict {
        guard let answer else { return .caution }
        let decided = answer ? yes : no
        return decided == .unclear ? .caution : decided
    }
}

/// Ampel aus KI-Antwort, Tabelle auf dem Gerät und Antworten der Nutzerin.
/// Rot nur bei belegtem Risiko; was von Zubereitung oder Herkunft abhängt, ist Gelb mit einer Frage.
/// Unlesbar oder kein Essen ergibt kein Urteil ("bitte neu fotografieren").
enum SafetyRules {
    /// Antworten auf die Entscheidungsfragen, je `FoodQuestion.key`: `true` = ja.
    typealias Answers = [String: Bool]

    static func finalVerdict(_ analysis: FoodCheckAnalysis, caffeineToday: Int = 0, answers: Answers = [:]) -> Verdict {
        guard analysis.isUsable else { return .unclear }
        var verdict = effectiveItems(analysis).map { itemVerdict($0, answers: answers) }.max() ?? .caution
        // Ist das Gesamturteil der KI strenger als alles, was sie je Zutat gesagt hat, meint sie etwas anderes als die Zutaten.
        // Danach wurde nicht gefragt, also bleibt es auch nach allen Antworten bestehen.
        let overall = Verdict(raw: analysis.verdict)
        let strictestByAI = analysis.items.map(aiStatus).max() ?? .ok
        if answers.isEmpty || overall > strictestByAI { verdict = max(verdict, overall) }
        if analysis.containsAlcohol { verdict = max(verdict, .avoid) }
        // Unsicher gelesen (Messlatte A12) oder nicht vollständig zu lesen ist nie Grün.
        if analysis.confidence == "low" || analysis.isListIncomplete { verdict = max(verdict, .caution) }
        // „Passt“ nur, wenn auch jedes Wort der Zutatenliste bekannt ist, nicht nur, was die KI daraus als Zutat nennt.
        if !analysis.unknownOnLabel.isEmpty { verdict = max(verdict, .caution) }
        if analysis.caffeineMg > 0, caffeineToday + analysis.caffeineMg > Caffeine.dailyLimit {
            verdict = max(verdict, .caution)
        }
        return verdict
    }

    /// Zutaten der KI, dazu das Gericht selbst, wenn sein Name in der Tabelle etwas auslöst, das keine Zutat abdeckt
    /// (Tiramisu: rohes Ei? „Vino tinto“: Alkohol). Bei einer Speisekarte zählt jedes Gericht für sich.
    static func effectiveItems(_ analysis: FoodCheckAnalysis) -> [FoodItem] {
        var items = analysis.items
        // Steht auf dem Etikett etwas Heikles, das die KI nicht als Zutat nennt, kommt es dazu.
        if analysis.isPackage {
            for part in FoodText.parts(KnownFoods.ingredients(analysis.labelText)) {
                let known = Set(items.flatMap { concerns($0.name) }.map(\.id))
                let isNew = concerns(part).contains { !known.contains($0.id) } || (AlcoholNet.contains(part) && !items.contains(where: isAlcohol))
                if isNew { items.append(added(part)) }
            }
        }
        let name = analysis.dishName
        guard analysis.photoKind != "menu", !items.contains(where: { $0.name == name }) else { return items }
        let known = Set(items.flatMap { concerns($0.name) }.map(\.id))
        let missing = concerns(name).filter { !known.contains($0.id) }
        let addsAlcohol = AlcoholNet.contains(name) && !items.contains(where: isAlcohol)
        // Ein unbekanntes Wort im Namen des Gerichts kann eine Zutat sein, die niemand nennt. Marken auf Packungen zählen nicht.
        let isUnknown = !analysis.isPackage && !KnownFoods.unknownWords(name).isEmpty
        guard !missing.isEmpty || addsAlcohol || isUnknown else { return items }
        return [added(name)] + items
    }

    private static func added(_ name: String) -> FoodItem {
        let addsAlcohol = AlcoholNet.contains(name)
        let entry = addsAlcohol ? Lexicon.entries.first { $0.id == "alcohol" } : concerns(name).max { $0.verdict < $1.verdict }
        return FoodItem(name: name, status: Verdict.ok.rawValue, risk: addsAlcohol ? "alcohol" : "none", reason: entry?.detail ?? "",
                        saferOption: "", question: "", ifYes: Verdict.ok.rawValue, ifNo: Verdict.ok.rawValue)
    }

    /// Nicht eindeutig in der geprüften Tabelle: „Nicht sicher, frag nach“, gleich was die KI meint oder welche Antwort kam.
    /// Einträge mit Frage oder Warnung zählen als bekannt; über sie entscheidet ihre eigene Stufe.
    static func isUnlisted(_ item: FoodItem) -> Bool { !KnownFoods.isListed(item.name) }

    /// Liegt Gelb nur daran, dass die Zutat nicht in der Tabelle steht?
    static func isOnlyUnlisted(_ item: FoodItem, answers: Answers = [:]) -> Bool {
        isUnlisted(item) && knownLevel(item, answers: answers) == .ok
    }

    /// Einträge der Tabelle zu einem Namen, die nicht einfach „passt“ sind.
    private static func concerns(_ name: String) -> [LexiconEntry] { Lexicon.hits(name).filter { $0.verdict != .ok } }

    /// Stufe der KI; unklar gilt als „kommt darauf an“.
    private static func aiStatus(_ item: FoodItem) -> Verdict {
        let status = Verdict(raw: item.status)
        return status == .unclear ? .caution : status
    }

    /// Alkohol ist in jeder Menge Rot. Ausdrücklich Alkoholfreies bewertet die Tabelle („0,0 %?“).
    static func isAlcohol(_ item: FoodItem) -> Bool {
        AlcoholNet.contains(item.name) || (item.risk == "alcohol" && !AlcoholNet.isAlcoholFree(item.name))
    }

    /// Fragt die Tabelle schon nach dem Risiko, das die KI meint? Dann gilt nur ihre geprüfte, vollständige Frage.
    private static func tableAsks(_ item: FoodItem, _ entries: [LexiconEntry]) -> Bool {
        entries.contains { entry in
            guard entry.ifYes != nil else { return false }
            return LexiconRisks.asked[entry.id]?.contains(item.risk) == true || (item.risk == "none" && item.question.isEmpty)
        }
    }

    /// Alle Fragen zu einer Zutat. Je Risiko eine eigene: „aus der Dose?“ sagt nichts über Quecksilber.
    static func questions(_ item: FoodItem) -> [FoodQuestion] {
        let entries = concerns(item.name)
        guard !isAlcohol(item), aiStatus(item) != .avoid, !entries.contains(where: { $0.verdict == .avoid }) else { return [] }
        var out: [FoodQuestion] = []
        if aiStatus(item) == .caution, !item.question.isEmpty, !tableAsks(item, entries) {
            out.append(FoodQuestion(key: item.name, item: item, text: item.question,
                                    yes: Verdict(raw: item.ifYes), no: Verdict(raw: item.ifNo), entryID: nil))
        }
        for entry in entries {
            guard let text = entry.question, let yes = entry.ifYes, let no = entry.ifNo else { continue }
            let key = out.isEmpty ? item.name : "\(item.name)|\(entry.id)"
            out.append(FoodQuestion(key: key, item: item, text: text, yes: yes, no: no, entryID: entry.id))
        }
        return out
    }

    /// Die erste Frage zu einer gelben Zutat.
    static func decidingQuestion(_ item: FoodItem) -> FoodQuestion? { questions(item).first }

    /// Stufe einer Zutat ohne Antwort: KI-Stufe, mindestens die Stufe aus der Tabelle; Alkohol immer Rot.
    static func baseVerdict(_ item: FoodItem) -> Verdict { itemVerdict(item) }

    /// Strengste Stufe aus allem, was offen oder beantwortet ist. Eine Antwort ersetzt nur die Stufe ihrer eigenen Frage.
    static func itemVerdict(_ item: FoodItem, answers: Answers = [:]) -> Verdict {
        let level = knownLevel(item, answers: answers)
        return isUnlisted(item) ? max(level, .caution) : level
    }

    /// Stufe aus KI, Tabelle und Antworten, noch ohne die Frage, ob die Zutat überhaupt in der Tabelle steht.
    private static func knownLevel(_ item: FoodItem, answers: Answers) -> Verdict {
        if isAlcohol(item) { return .avoid }
        let entries = concerns(item.name)
        let asked = questions(item)
        var level = asked.map { $0.level(answers[$0.key]) }.max() ?? .ok
        for entry in entries where !asked.contains(where: { $0.entryID == entry.id }) { level = max(level, entry.verdict) }
        let status = aiStatus(item)
        let settledElsewhere = status == .caution && (tableAsks(item, entries) || asked.contains { $0.entryID == nil })
        if !settledElsewhere { level = max(level, status) }
        // Die KI sieht ein Alkohol-Risiko, der Name sagt „alkoholfrei“, die Tabelle weiß nichts dazu: nicht Grün.
        if item.risk == "alcohol", entries.isEmpty, !AlcoholNet.isZeroPercent(item.name) { level = max(level, .caution) }
        return level
    }

    /// Gelb ohne Frage bei einem Mengen-Risiko (Koffein, Quecksilber, Vitamin A, Kräuter, Süßstoff): „In Maßen“.
    /// Keine vierte Farbe, nur ein genaueres Wort für Gelb.
    static func isModerate(_ item: FoodItem, level: Verdict) -> Bool {
        level == .caution && decidingQuestion(item) == nil
            && ["caffeine", "mercury", "vitamin_a", "herbal", "sweetener"].contains(item.risk)
    }

    /// Die nächste unbeantwortete Frage (strengste Zutat zuerst).
    static func openQuestion(_ analysis: FoodCheckAnalysis, answers: Answers = [:]) -> FoodQuestion? {
        sortedItems(analysis).lazy.flatMap { questions($0) }.first { answers[$0.key] == nil }
    }

    /// Kommt die Einstufung aus der Tabelle auf dem Gerät? Nicht, wenn die KI strenger war.
    static func fromTable(_ item: FoodItem) -> LexiconEntry? {
        (Lexicon.match(item.name) ?? KnownFoods.entry(item.name)).flatMap { !isUnlisted(item) && $0.verdict >= aiStatus(item) ? $0 : nil }
    }

    /// Grund zur gezeigten Stufe. Ist die Tabelle strenger als die KI, passt deren Satz nicht dazu („Passt gut“ unter Rot).
    static func reason(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: Answers = [:]) -> String {
        guard verdict == .caution || verdict == .avoid, verdict > Verdict(raw: analysis.verdict),
              let item = sortedItems(analysis, answers: answers).first(where: { itemVerdict($0, answers: answers) == verdict }),
              aiStatus(item) < verdict else {
            guard verdict == .caution, analysis.isUsable else { return analysis.verdictReason }
            // Nach den Antworten bleibt nur noch, dass etwas nicht in der Tabelle steht.
            if openQuestion(analysis, answers: answers) == nil,
               let item = sortedItems(analysis, answers: answers).first(where: { itemVerdict($0, answers: answers) == .caution }),
               isOnlyUnlisted(item, answers: answers) { return T("ask.item", item.name) }
            return unknownLabelReason(analysis) ?? analysis.verdictReason
        }
        return isOnlyUnlisted(item, answers: answers) ? T("ask.item", item.name) : reason(item, level: verdict, answers: answers)
    }

    /// „Nicht in der geprüften Liste: …“ für Wörter des Etiketts, wenn sonst alles passt.
    static func unknownLabelReason(_ analysis: FoodCheckAnalysis) -> String? {
        let words = analysis.unknownOnLabel
        return words.isEmpty ? nil : T("ask.label", words.prefix(5).joined(separator: ", "))
    }

    /// Grund zu einer Zutat; aus der Tabelle, wenn sie strenger ist als die KI.
    static func reason(_ item: FoodItem, level: Verdict, answers: Answers = [:]) -> String {
        // Der Satz der KI kann hier milder klingen („gut verträglich“); gezeigt wird, warum es kein „Passt“ gibt.
        if level == .caution, isOnlyUnlisted(item, answers: answers) { return T("ask.reason") }
        guard level > aiStatus(item), let entry = Lexicon.match(item.name), entry.verdict != .ok else { return item.reason }
        return entry.detail
    }

    /// Zutaten nach Stufe sortiert (Rot zuerst).
    static func sortedItems(_ analysis: FoodCheckAnalysis, answers: Answers = [:]) -> [FoodItem] {
        effectiveItems(analysis).enumerated().sorted { lhs, rhs in
            let left = itemVerdict(lhs.element, answers: answers)
            let right = itemVerdict(rhs.element, answers: answers)
            return left == right ? lhs.offset < rhs.offset : left > right
        }.map(\.element)
    }
}

/// Überschrift des Ergebnisses. Solange etwas offen ist, sagt sie unmissverständlich „Noch nicht essen“;
/// nur Menge und Koffein haben einen eigenen Satz, weil dort keine Klärung fehlt.
enum ResultHeadline {
    /// Einträge der Tabelle, bei denen es auf die Menge ankommt.
    static let byEntry: [String: String] = [
        "tuna": "little", "liquorice": "little", "herbaltea": "little", "seaweed": "little", "poppy": "little", "sweetener": "little",
        "cinnamoncaps": "little", "coffee": "caffeine", "greentea": "caffeine"
    ]
    /// Dasselbe je Risiko, wenn die Einstufung von der KI kommt.
    static let byRisk: [String: String] = [
        "mercury": "little", "vitamin_a": "little", "herbal": "little", "sweetener": "little", "caffeine": "caffeine"
    ]
    static let all = ["wait", "little", "caffeine", "ask"]

    static func key(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:]) -> String {
        guard verdict == .caution else { return "verdict.\(verdict.rawValue)" }
        // Offene Frage, unsicher gelesen oder unvollständige Liste: warten.
        guard SafetyRules.openQuestion(analysis, answers: answers) == nil, analysis.confidence != "low", !analysis.isListIncomplete,
              let item = yellowItem(analysis, answers: answers) else {
            let isOpen = SafetyRules.openQuestion(analysis, answers: answers) != nil || analysis.confidence == "low" || analysis.isListIncomplete
            return !isOpen && !analysis.unknownOnLabel.isEmpty ? "act.ask" : "act.wait"
        }
        if SafetyRules.isOnlyUnlisted(item, answers: answers) { return "act.ask" }
        let entry = Lexicon.hits(item.name).first { $0.verdict == .caution && byEntry[$0.id] != nil }
        return "act.\(entry.flatMap { byEntry[$0.id] } ?? byRisk[item.risk] ?? "wait")"
    }

    static func yellowItem(_ analysis: FoodCheckAnalysis, answers: SafetyRules.Answers) -> FoodItem? {
        SafetyRules.sortedItems(analysis, answers: answers).first { SafetyRules.itemVerdict($0, answers: answers) == .caution }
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
        "wino", "wina", "piwo", "piwa", "wódka", "likier", "nalewka", "szampan",
        "mojito", "caipirinha", "radler", "shandy", "weinbrand", "rumkugel", "rumkugeln", "weinbrandbohne", "weinbrandbohnen", "weinbrandpralinen", "kirschwasser", "baileys",
        "tequila", "campari", "ouzo", "calvados", "alkohol", "alcohol", "alcool", "álcool", "ethanol", "äthanol"
    ]
    /// Zusammengesetzte Wörter: Weizenbier, Glühwein, Kirschlikör; nicht Schwein, Malzbier oder zwijn.
    private static let endings = ["wein", "bier", "likör", "schnaps", "wijn"]
    private static let otherEndings = ["schwein", "zwijn", "malzbier"]
    private static let beers: Set<String> = ["bier", "beer", "bière", "cerveza", "birra", "cerveja", "piwo", "piwa", "radler", "shandy"]

    private static func isWord(_ word: String) -> Bool {
        words.contains(word) || (endings.contains(where: word.hasSuffix) && !otherEndings.contains(where: word.hasSuffix))
    }

    /// Essig aus Wein ist kein Alkohol-Treffer, Weingummi und Root Beer auch nicht.
    static func isHarmless(_ part: String) -> Bool {
        FoodText.has(part, "essig|vinegar|vinaigre|vinagre|aceto|azijn|ocet|root beer|wine gum|virgin (mojito|caipi)|sugar alcohol|zuckeralkohol")
    }

    private static func isFree(_ part: String) -> Bool { FoodText.saysAlcoholFree(part) || FoodText.saysZeroPercent(part) }

    static func isAlcoholic(part: String) -> Bool {
        !isHarmless(part) && !isFree(part) && (FoodText.words(part).contains(where: isWord) || FoodText.isDrinkCocktail(part)
            // Weißweinschorle, Rotweinsoße
            || FoodText.has(part, "(rot|weiß|weiss|port|glüh)wein|weinschorle|(wein|bier)(soße|sosse|sauce)"))
    }

    static func contains(_ text: String) -> Bool { FoodText.parts(text).contains(where: isAlcoholic) }

    /// Nennt sich ausdrücklich alkoholfrei (oder 0,0 %), ohne dass daneben noch Alkohol steht.
    static func isAlcoholFree(_ text: String) -> Bool {
        let parts = FoodText.parts(text)
        return parts.contains(where: isFree) && !parts.contains(where: isAlcoholic)
    }

    static func isZeroPercent(_ text: String) -> Bool { isAlcoholFree(text) && FoodText.parts(text).contains(where: FoodText.saysZeroPercent) }

    /// „Alkoholfrei“ darf bis zu 0,5 % enthalten: gehört zu diesem Eintrag der Tabelle, außer es steht 0,0 % dabei.
    static func alcoholFreeEntry(part: String) -> String? {
        guard FoodText.saysAlcoholFree(part), !FoodText.saysZeroPercent(part), !isHarmless(part) else { return nil }
        let found = FoodText.words(part).filter(isWord)
        guard !found.isEmpty else { return nil }
        return found.contains { beers.contains($0) || $0.hasSuffix("bier") } ? "alcfreebeer" : "alcfreewine"
    }
}

// MARK: - Teilen

/// Ergebnis als kurzer Text zum Teilen (z. B. an Partner oder Hebamme). Enthält kein Foto.
enum ShareSummary {
    static func text(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:]) -> String {
        var lines = ["\(analysis.dishName): \(verdict.title)"]
        let reason = SafetyRules.reason(analysis, verdict: verdict, answers: answers)
        if !reason.isEmpty { lines.append(reason) }
        for item in SafetyRules.sortedItems(analysis, answers: answers) {
            let level = SafetyRules.itemVerdict(item, answers: answers)
            let why = SafetyRules.reason(item, level: level, answers: answers)
            let title = level == .caution && SafetyRules.isOnlyUnlisted(item, answers: answers) ? T("ask.title") : level.title
            lines.append("• \(item.name): \(title)" + (why.isEmpty ? "" : " – \(why)"))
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
            lines.append("\(date)\(week) · \(check.dishName): \(check.verdict.title)")
            // Der Grund zur gezeigten Stufe, nicht der Satz der KI: Der kann milder sein („Passt gut“ unter Rot).
            if let analysis = check.analysis {
                let reason = SafetyRules.reason(analysis, verdict: check.verdict, answers: check.answers)
                if !reason.isEmpty { lines.append("  \(reason)") }
            }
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

/// Warum aus einer offenen Frage „Lieber nicht“ wurde, in wenigen Worten („Dotter nicht fest“). `nil`, wenn keine Antwort den Ausschlag gab.
enum AnsweredReason {
    static func text(_ check: FoodCheck) -> String? {
        guard check.verdict == .avoid, let analysis = check.analysis else { return nil }
        return text(analysis, answers: check.answers)
    }

    static func text(_ analysis: FoodCheckAnalysis, answers: SafetyRules.Answers) -> String? {
        for item in SafetyRules.sortedItems(analysis, answers: answers) {
            for question in SafetyRules.questions(item) {
                guard let answer = answers[question.key], question.level(answer) == .avoid else { continue }
                return question.entryID == "friedegg" ? T("food.yolk") : RiskName.text(item.risk)
            }
        }
        return nil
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

    /// Genau ein Wortlaut je Stufe: „Passt“, „Kommt darauf an“, „Lieber nicht“ (und „Kein Urteil“).
    var title: String { T("verdict.\(rawValue)") }
}
