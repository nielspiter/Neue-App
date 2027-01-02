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

    static func total(_ entries: [CaffeineEntry], on day: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        entries.filter { calendar.isDate($0.date, inSameDayAs: day) }.reduce(0) { $0 + $1.mg }
    }

    /// Tage der letzten `days` Tage (ohne heute), an denen etwas eingetragen wurde und die Grenze eingehalten ist.
    static func calmDays(_ entries: [CaffeineEntry], days: Int = 7, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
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
        if analysis.confidence == "low" || analysis.isListIncomplete || analysis.isListCut { verdict = max(verdict, .caution) }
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
        let settled = settled(analysis)
        let isTea = isTea(analysis)
        let isBaked = isBaked(analysis.dishName)
        var items = analysis.items.map { item in
            var item = item
            item.settled = settled
            item.context = context(item.name, in: analysis, isTea: isTea)
            // „Apfelkuchen“ aus „Kuchenteig“ ist gebacken. Keksteig, „cookie dough“ und Rohes bleiben Rot.
            if isBaked, FoodText.isSweetDough(item.name), !Lexicon.namesDough(item.name) { item.settled.insert("dough") }
            return item
        }
        // Steht auf dem Etikett etwas Heikles, das die KI nicht als Zutat nennt, kommt es dazu.
        if analysis.isPackage {
            for part in FoodText.parts(KnownFoods.ingredients(analysis.labelText)).flatMap({ $0.components(separatedBy: ",") }) {
                let known = Set(items.flatMap { concerns($0) }.map(\.id))
                let fromContext = context(part, in: analysis, isTea: isTea)
                let isNew = concerns(part, except: settled).contains { !known.contains($0.id) } || !fromContext.isSubset(of: known) || (AlcoholNet.contains(part) && !items.contains(where: isAlcohol))
                if isNew { items.append(added(part.trimmingCharacters(in: .whitespaces), settled: settled, context: fromContext)) }
            }
        }
        let name = analysis.dishName
        guard analysis.photoKind != "menu", !items.contains(where: { $0.name == name }) else { return items }
        let known = Set(items.flatMap { concerns($0.name) }.map(\.id))
        let missing = concerns(name, except: settled).filter { !known.contains($0.id) && !isNamed($0, in: name, by: items) }
        let addsAlcohol = AlcoholNet.contains(name) && !items.contains(where: isAlcohol)
        // Ein unbekanntes Wort im Namen des Gerichts kann eine Zutat sein, die niemand nennt. Marken auf Packungen zählen nicht.
        let isUnknown = !analysis.isPackage && !KnownFoods.unknownWords(name).isEmpty
        guard !missing.isEmpty || addsAlcohol || isUnknown else { return items }
        // Was eine Zutat schon genauer sagt („Käsebrot“ mit Gouda), fragt der Name nicht noch einmal.
        let covered = Set(concerns(name).map(\.id)).subtracting(missing.map(\.id))
        var title = added(name, settled: settled.union(covered))
        title.isTitle = isUnknown && isOnlyATitle(name, of: items)
        return [title] + items
    }

    /// Ein fertiger Kuchen, kein Teig zum Naschen.
    private static func isBaked(_ name: String) -> Bool {
        !concerns(name).contains { $0.id == "dough" } && KnownFoods.unknownWords(name).isEmpty && FoodText.parts(name).contains { KnownFoods.names($0, as: "baked") || Lexicon.hits($0).contains { $0.id == "baked" } }
    }

    /// Tee als Name, bei Packung und Getränk auch, wenn es nur auf dem Etikett oder unter den Zutaten steht.
    private static func isTea(_ analysis: FoodCheckAnalysis) -> Bool {
        if FoodText.isTea(analysis.dishName) { return true }
        guard analysis.isPackage || analysis.photoKind == "drink" else { return false }
        return FoodText.isTea((analysis.items.map(\.name) + [analysis.labelText]).joined(separator: ", "))
    }

    /// Was erst zusammen heikel ist. Im Tee zählen die Kräuter wie der Tee selbst (Fenchel, Salbei). Mascarpone mit Löffelbiskuit
    /// ist Tiramisu, auch wenn das Gericht „Dessert im Glas“ heißt.
    private static func context(_ name: String, in analysis: FoodCheckAnalysis, isTea: Bool) -> Set<String> {
        var out: Set<String> = isTea ? Lexicon.teaEntries(name) : []
        if FoodText.namesFennel(name) {
            let isDish = FoodText.isFennelDish(name)
            // Ein Getränk ist keine Mahlzeit: In der Tasse bleibt Fenchel ein Tee.
            if isDish || (!analysis.isPackage && analysis.photoKind != "drink" && Lexicon.isMeal((analysis.items.map(\.name) + [analysis.dishName]).joined(separator: ", "))) { out.remove("fenneltea") }
            // „Fenchel, Anis, Kümmel“ unter einem Markennamen: ein Tee, auch ohne das Wort.
            let lists = [analysis.items.map(\.name), FoodText.parts(KnownFoods.ingredients(analysis.labelText)).flatMap { $0.components(separatedBy: ",") }]
            if !isDish, !FoodText.isSpiceMix(analysis.dishName), lists.contains(where: FoodText.isFennelMix) { out.insert("fenneltea") }
        }
        if name.lowercased().contains("mascarpone") {
            let all = analysis.items.map(\.name).joined(separator: ", ")
            let text = "\(analysis.dishName), \(all)"
            let sponge = "löffelbiskuit|biskuit|savoiard|lady ?finger|sponge finger|boudoir|à la cuillère|soletilla|la reine|lange vinger|biszkopt|pavesini"
            let isLayered = FoodText.has(text, sponge) || (FoodText.has(text, "kakao|cocoa|cacao|cacau") && FoodText.has(text, "kaffee|espresso|coffee|café|caffè|koffie|kaw[aąy]"))
            if isLayered, !concerns(analysis.dishName).contains(where: { $0.id == "tiramisu" }) { out.formUnion(["tiramisu", "boozy"]) }
        }
        return out
    }

    /// Fragen, die sich auf einer Packung erledigt haben: Ei, Mayonnaise und Käse sind dort verarbeitet, Rohmilch muss draufstehen.
    /// Für das Ei oder den Käse selbst (Name des Ganzen) bleibt die Frage, ebenso für Rohes. Fleisch und Fisch nur bei Konserven.
    static func settled(_ analysis: FoodCheckAnalysis) -> Set<String> {
        guard analysis.isPackage else { return [] }
        let own = Set(concerns(analysis.dishName).map(\.id))
        var out: Set<String> = Set(["egg", "cheese", "cutfruit"]).subtracting(own).union(["mayo", "dressing"])
        let preserved = "konserve|aus der dose|in der dose|(?<!\\p{L})(canned|tinned|sterilis|steriliz)|en conserve|en boîte|en lata|enlatad|in scatola|em lata|in blik|w puszce|konserwa"
        // Eine Obstplatte aus dem Kühlregal ist fertig geschnitten.
        if ([analysis.dishName, analysis.labelText] + analysis.items.map(\.name)).contains(where: FoodText.isFruitPlate) { out.remove("cutfruit") }
        if FoodText.has("\(analysis.dishName) \(analysis.labelText)", preserved) { out.formUnion(["meat", "chicken", "fish"]) }
        return out
    }

    /// Nennt eine Zutat schon genauer, was der allgemeine Eintrag im Namen des Gerichts nur andeutet?
    private static func isNamed(_ entry: LexiconEntry, in name: String, by items: [FoodItem]) -> Bool {
        func hasItem(_ ids: Set<String>) -> Bool {
            items.contains { item in Lexicon.hits(item.name).contains { ids.contains($0.id) } || ids.contains { KnownFoods.names(item.name, as: $0) } }
        }
        switch entry.id {
        case "cheese": return hasItem(Lexicon.cheeses)
        case "fish": return hasItem(["fish", "sushiraw", "smokedsalmon", "hotsmoked", "tuna", "salmoncooked", "swordfish", "cannedfish", "pickledfish", "whitefish"])
        case "egg": return hasItem(["softegg", "friedegg", "hardegg"])
        case "chicken": return hasItem(["chicken", "cookedham"])
        case "ham": return hasItem(["rawham", "cookedham"])
        // „Salat to go“: Die Zutaten sagen nichts darüber, ob er fertig geschnitten war.
        case "salad": return items.count > 1 && FoodText.shop(name) == nil
        case "dressing": return hasItem(["mayo", "homemayo", "jarmayo", "pantry"])
        default: return false
        }
    }

    /// „Stamppot“, „Bauernfrühstück“: Der Name selbst steht nicht in der Tabelle, aber mindestens zwei Zutaten sind genannt und alle bekannt.
    /// Dann eine Frage („Ist nur das drin, was in der Liste steht?“) statt „Nicht sicher“. Nie ohne Antwort „Passt“: Der Name kann etwas
    /// nennen, das die KI übersehen hat („Lardo“, „Coppa“). Nicht bei Unbekanntem hinter „mit“ und nicht, wenn der Name nach roh,
    /// geräuchert, selbst gemacht oder Tee klingt oder wie etwas Heikles beginnt oder endet.
    private static func isOnlyATitle(_ name: String, of items: [FoodItem]) -> Bool {
        guard items.count >= 2, items.allSatisfy({ !isUnlisted($0) }), !FoodText.soundsRisky(name), !FoodText.isUnripePapaya(name) else { return false }
        return FoodText.parts(name).dropFirst().allSatisfy { KnownFoods.unknownWords($0).isEmpty }
    }

    /// Steht der Name in der Tabelle auf Rot (oder ist er Alkohol)?
    static func isRed(_ name: String) -> Bool { AlcoholNet.contains(name) || concerns(name).contains { $0.verdict == .avoid } }

    private static func added(_ name: String, settled: Set<String> = [], context: Set<String> = []) -> FoodItem {
        let addsAlcohol = AlcoholNet.contains(name)
        let entry = addsAlcohol ? Lexicon.entries.first { $0.id == "alcohol" } : (concerns(name, except: settled) + Lexicon.entries.filter { context.contains($0.id) }).max { $0.verdict < $1.verdict }
        return FoodItem(name: name, status: Verdict.ok.rawValue, risk: addsAlcohol ? "alcohol" : "none", reason: entry?.detail ?? "",
                        saferOption: "", question: "", ifYes: Verdict.ok.rawValue, ifNo: Verdict.ok.rawValue, settled: settled, context: context)
    }

    /// Nicht eindeutig in der geprüften Tabelle: „Nicht sicher, frag nach“, gleich was die KI meint oder welche Antwort kam.
    /// Einträge mit Frage oder Warnung zählen als bekannt; über sie entscheidet ihre eigene Stufe.
    static func isUnlisted(_ item: FoodItem) -> Bool { !KnownFoods.isListed(item.name) }

    /// Liegt Gelb nur daran, dass die Zutat nicht in der Tabelle steht?
    static func isOnlyUnlisted(_ item: FoodItem, answers: Answers = [:]) -> Bool {
        isUnlisted(item) && knownLevel(item, answers: answers) == .ok
    }

    /// Einträge der Tabelle zu einem Namen, die nicht einfach „passt“ sind.
    private static func concerns(_ name: String, except settled: Set<String> = []) -> [LexiconEntry] {
        Lexicon.hits(name).filter { $0.verdict != .ok && !settled.contains($0.id) }
    }
    private static func concerns(_ item: FoodItem) -> [LexiconEntry] {
        let found = concerns(item.name, except: item.settled)
        return found + Lexicon.entries.filter { entry in item.context.contains(entry.id) && !found.contains { $0.id == entry.id } }
    }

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
        let entries = concerns(item)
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
        if item.isTitle {
            out.append(FoodQuestion(key: out.isEmpty ? item.name : titleKey(item), item: item, text: T("ask.onlylisted"), yes: .ok, no: .caution, entryID: titleID))
            // Rohmilch oder Leber kann hinter „Milch“ stehen, ohne dass etwas fehlt: eigene Frage. „Ja“ heißt hier nicht „Passt“.
            out.append(FoodQuestion(key: "\(item.name)|\(titleRiskID)", item: item, text: T("ask.anyrisk"), yes: .caution, no: .ok, entryID: titleRiskID))
        }
        return out
    }

    private static let titleID = "title"
    private static let titleRiskID = "titlerisk"
    private static func titleKey(_ item: FoodItem) -> String { "\(item.name)|\(titleID)" }

    /// Die erste Frage zu einer gelben Zutat.
    static func decidingQuestion(_ item: FoodItem) -> FoodQuestion? { questions(item).first }

    /// Stufe einer Zutat ohne Antwort: KI-Stufe, mindestens die Stufe aus der Tabelle; Alkohol immer Rot.
    static func baseVerdict(_ item: FoodItem) -> Verdict { itemVerdict(item) }

    /// Strengste Stufe aus allem, was offen oder beantwortet ist. Eine Antwort ersetzt nur die Stufe ihrer eigenen Frage.
    static func itemVerdict(_ item: FoodItem, answers: Answers = [:]) -> Verdict {
        let level = knownLevel(item, answers: answers)
        // Beim bloßen Titel müssen beide Fragen gut beantwortet sein: nichts fehlt in der Liste, und nichts Heikles ist dabei.
        let asked = questions(item).filter { [titleID, titleRiskID].contains($0.entryID) }
        let isConfirmed = !asked.isEmpty && asked.allSatisfy { question in answers[question.key].map { question.level($0) == .ok } ?? false }
        return isUnlisted(item) && !isConfirmed ? max(level, .caution) : level
    }

    /// Stufe aus KI, Tabelle und Antworten, noch ohne die Frage, ob die Zutat überhaupt in der Tabelle steht.
    private static func knownLevel(_ item: FoodItem, answers: Answers) -> Verdict {
        if isAlcohol(item) { return .avoid }
        let entries = concerns(item)
        let asked = questions(item).filter { ![titleID, titleRiskID].contains($0.entryID) }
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

    /// Die Fragen, die noch etwas ändern können: Steht nicht alles in der Liste, entfällt die zweite Titelfrage.
    static func shownQuestions(_ item: FoodItem, answers: Answers = [:]) -> [FoodQuestion] {
        let all = questions(item)
        guard all.contains(where: { $0.entryID == titleID && answers[$0.key] == false }) else { return all }
        return all.filter { $0.entryID != titleRiskID }
    }

    /// Die nächste unbeantwortete Frage (strengste Zutat zuerst).
    static func openQuestion(_ analysis: FoodCheckAnalysis, answers: Answers = [:]) -> FoodQuestion? {
        sortedItems(analysis).lazy.flatMap { shownQuestions($0, answers: answers) }.first { answers[$0.key] == nil }
    }

    /// Kommt die Einstufung aus der Tabelle auf dem Gerät? Nicht, wenn die KI strenger war.
    static func fromTable(_ item: FoodItem) -> LexiconEntry? {
        (concerns(item).max { $0.verdict < $1.verdict } ?? Lexicon.hits(item.name).first { $0.verdict == .ok } ?? KnownFoods.entry(item.name)).flatMap { !isUnlisted(item) && $0.verdict >= aiStatus(item) ? $0 : nil }
    }

    /// Grund zur gezeigten Stufe. Ist die Tabelle strenger als die KI, passt deren Satz nicht dazu („Passt gut“ unter Rot).
    static func reason(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: Answers = [:]) -> String {
        guard verdict == .caution || verdict == .avoid, verdict > Verdict(raw: analysis.verdict),
              let item = sortedItems(analysis, answers: answers).first(where: { itemVerdict($0, answers: answers) == verdict }),
              aiStatus(item) < verdict else {
            guard verdict == .caution, analysis.isUsable else { return analysis.verdictReason }
            if analysis.isListCut, openQuestion(analysis, answers: answers) == nil { return T("result.cut") }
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
        guard level > aiStatus(item), let entry = concerns(item).max(by: { $0.verdict < $1.verdict }) else { return item.reason }
        // Bei zwei Gefahren (Tiramisu: Ei und Alkohol) der Grund zu der Frage, die noch offen ist oder den Ausschlag gab.
        let deciding = questions(item).first { $0.level(answers[$0.key]) == level }?.entryID
        return (concerns(item).first { $0.id == deciding } ?? entry).detail
    }

    /// Was man bei „Nicht sicher“ selbst prüfen kann: roh, Rohmilch, Leber, Alkohol, mit den Erklärungen der Tabelle.
    static let selfCheck: [LexiconEntry] = ["mett", "sushiraw", "softegg", "rawmilk", "liver", "alcohol"].compactMap { id in Lexicon.entries.first { $0.id == id } }

    /// Die Zutat, neben der dieser Hinweis steht: die erste, die nicht in der geprüften Liste steht.
    /// Erst wenn keine Frage mehr offen ist: Sonst stünde fast dasselbe dreimal da.
    static func selfCheckItem(_ analysis: FoodCheckAnalysis, answers: Answers = [:]) -> FoodItem? {
        guard openQuestion(analysis, answers: answers) == nil else { return nil }
        return sortedItems(analysis, answers: answers).first { itemVerdict($0, answers: answers) == .caution && isOnlyUnlisted($0, answers: answers) }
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
    static let all = ["wait", "little", "caffeine", "ask", "part"]

    static func key(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:]) -> String {
        guard verdict == .caution else { return "verdict.\(verdict.rawValue)" }
        // Nichts mehr zu fragen, aber die Liste war zu lang: nur der Anfang ist geprüft.
        if analysis.isListCut, SafetyRules.openQuestion(analysis, answers: answers) == nil { return "act.part" }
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

    /// Überschrift der neuen Gestaltung. Das Urteil bleibt dasselbe; „Passt“ nennt nur gleich mit, woran es hängt und was kein Foto zeigt.
    static func titleKey(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:]) -> String {
        guard verdict == .ok else { return key(analysis, verdict: verdict, answers: answers) }
        // Steht eine eigene Liste zum Selbstprüfen da oder ist nichts Gegartes dabei, wäre „durchgegart“ der falsche oder nicht der einzige Punkt.
        let isRaw: Bool = !analysis.items.isEmpty && analysis.items.allSatisfy { Produce.isEatenRaw($0.name) }
        let asksCooked: Bool = analysis.photoKind == "dish" && analysis.checkYourself.isEmpty && !isRaw
        return asksCooked ? "verdict.ok.cooked" : "verdict.ok.if"
    }

    /// Ein Satz, was jetzt zu tun ist. Im Zweifel immer die strengere Antwort: nicht essen und nachfragen.
    /// `doesNotKnow`: Die offene Frage kann die Nutzerin nicht beantworten. Speisekarten haben je Gericht ihren eigenen Satz.
    static func todo(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:],
                     doesNotKnow: Bool = false) -> String? {
        guard analysis.isUsable, analysis.photoKind != "menu" else { return nil }
        switch verdict {
        case .avoid: return "todo.avoid"
        case .unclear: return "todo.ask"
        case .ok:
            // Ohne Antwort steht der vorsichtige Satz schon beim Urteil.
            return answers.isEmpty ? nil : "todo.ok"
        case .caution:
            if SafetyRules.openQuestion(analysis, answers: answers) != nil { return doesNotKnow ? "todo.ask" : "todo.answer" }
            switch key(analysis, verdict: verdict, answers: answers) {
            case "act.little": return "todo.little"
            case "act.caffeine": return "todo.caffeine"
            default: return "todo.ask"
            }
        }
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

/// Neue Gestaltung: Nur wenn gar nichts zu bedenken und nichts zu beantworten ist, stehen die Zutaten einen Tipp tiefer.
/// Speisekarten nicht: Dort hat jedes Gericht seinen eigenen Satz. Beantwortete Fragen bleiben offen sichtbar und änderbar.
enum ResultCalm {
    static func isCalm(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:]) -> Bool {
        guard verdict == .ok, analysis.photoKind != "menu", answers.isEmpty else { return false }
        return SafetyRules.sortedItems(analysis).allSatisfy { item in
            guard SafetyRules.itemVerdict(item) == .ok, SafetyRules.questions(item).isEmpty else { return false }
            return hasNoCondition(item)
        }
    }

    /// Ein Rat oder eine Bedingung („nur aus pasteurisierter Milch“) gehört in den ersten Blick. Nur „ganz durchgegart“ steht dort schon groß.
    private static func hasNoCondition(_ item: FoodItem) -> Bool {
        guard item.saferOption.isEmpty else { return false }
        return !FittingCondition.isNamed(in: item.reason) || FittingCondition.isOnlyCooked(item.reason)
    }

    /// Die Zutat, um die es bei einer Warnung geht, vor dem Grund. Nur wenn es genau eine ist: Bei mehreren nennt der Grund nicht sicher die erste,
    /// dann steht jede mit ihrem eigenen Grund offen in der Liste. Leer auch, wenn der Grund sie schon nennt.
    static func affected(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:], reason: String) -> String {
        guard verdict == .avoid || verdict == .caution, analysis.photoKind != "menu" else { return "" }
        let found: [FoodItem] = SafetyRules.sortedItems(analysis, answers: answers)
            .filter { SafetyRules.itemVerdict($0, answers: answers) == verdict }
        guard found.count == 1, let name = found.first?.name, !name.isEmpty else { return "" }
        return reason.localizedCaseInsensitiveContains(name) ? "" : name
    }
}

/// Neue Gestaltung: woran ein „Passt“ bei einer einzelnen Zutat hängt. Wählt nur das Zeichen, nie eine Stufe; die Begründung steht immer bei der Zutat.
enum FittingCondition {
    /// „nur“, „wenn“ in den acht Sprachen. Ein Wort zu viel macht das Zeichen höchstens vorsichtiger.
    private static let words: Set<String> = ["wenn", "nur", "if", "only", "when", "si", "seulement", "solo", "sólo", "se", "só", "apenas", "als", "alleen",
                                             "mits", "jeśli", "tylko", "gdy"]

    static func isNamed(in text: String) -> Bool {
        text.lowercased().split { !$0.isLetter }.contains { words.contains(String($0)) }
    }

    private static let cooked = "durch(ge)?gegart|durchgegart|durchgebraten|durchgebacken|(fried|cooked)( right| all the way)? through|well[- ]done"
        + "|bien (frit|hech|cocid)[oa]s?|bien cuite?s? à cœur|ben cott[oaie]|helemaal (gaar|doorgebakken|doorbakken)"
        + "|dobrze (usmażon|wysmażon|ugotowan)|bem (frit|passad|cozid)[oa]s?"
    /// Nennt noch etwas anderes: eine zweite Bedingung, eine Ausnahme, eine Warnung.
    private static let further = "(?<!\\p{L})(und|oder|ohne|nicht|kein\\p{L}*|aber|and|or|without|not|no|but|y|o|sin|pero|et|ou|sans|pas|mais|e|senza|non|ma"
        + "|en|of|zonder|niet|geen|maar|i|lub|bez|nie|ale|sem|não|mas)(?!\\p{L})"

    /// Sagt dieser Grund nichts weiter, als dass es ganz durchgegart sein muss? Im Zweifel nein: Dann bleibt er stehen.
    static func isOnlyCooked(_ text: String) -> Bool {
        let sentences: [String] = text.components(separatedBy: CharacterSet(charactersIn: ".!?;:")).filter { $0.contains { $0.isLetter } }
        return sentences.count == 1 && text.count <= 60 && FoodText.has(text, cooked) && !FoodText.has(text, further)
    }

    /// Worauf die Tabelle beruht, dann jede Quelle zu diesem Ergebnis.
    static func allSources(_ analysis: FoodCheckAnalysis) -> String {
        ([T("disclaimer.sources")] + sources(analysis)).joined(separator: "\n")
    }

    /// Die Tabellenquellen zu diesem Ergebnis, ganz mit Stand und Prüfvermerk, jede einmal.
    static func sources(_ analysis: FoodCheckAnalysis) -> [String] {
        var found: [String] = []
        for item in analysis.items {
            guard let text = SafetyRules.fromTable(item)?.sourceText, !found.contains(text) else { continue }
            found.append(text)
        }
        return found
    }
}

/// „Lieber nicht“ in der neuen Gestaltung: der Grund und der bessere Weg, jedes nur einmal.
struct AvoidWords: Equatable {
    let reason: String
    /// Der bessere Weg; leer, wenn es keinen gibt oder er mitten im Grund steht.
    let safer: String
    /// Der Grund nennt das Risiko schon beim Namen.
    let namesRisk: Bool

    /// - Parameter risk: Zeile mit dem Risiko („Risiko: Salmonellen“).
    static func make(reason: String, safer: String, risk: String) -> AvoidWords {
        var why: String = reason
        var way: String = safer
        if !safer.isEmpty, reason.contains(safer) {
            let rest: String = reason.hasSuffix(safer) ? String(reason.dropLast(safer.count)).trimmingCharacters(in: .whitespaces) : ""
            if rest.isEmpty { way = "" } else { why = rest }
        }
        let name: String = risk.split(separator: ":").last.map { $0.trimmingCharacters(in: .whitespaces) } ?? ""
        let isNamed: Bool = risk.contains(":") && !name.isEmpty && why.localizedCaseInsensitiveContains(name)
        return AvoidWords(reason: why, safer: way, namesRisk: isNamed)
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
        "moscatel", "muscat", "rumem", "winem", "piwem", "likierem", "wódką", "lumumba", "schlehenfeuer", "hugo", "lillet", "adwokat", "mead", "jägermeister", "rumtopf", "feuerzangenbowle", "bowle", "grog", "punsch", "weincreme", "weinschaum", "weinschaumcreme", "wermut", "vermouth", "vermut", "absinth", "absinthe", "sangria", "sangría", "tinto", "spritz", "kir",
        "mimosa", "negroni", "daiquiri", "daiquirí", "bellini", "martini", "cointreau", "kahlúa", "kahlua", "sambuca", "pernod", "ricard", "pastis", "armagnac", "pisco", "mezcal", "cachaça", "raki", "arak", "slivovitz", "śliwowica",
        "aquavit", "obstler", "federweißer", "federweisser", "crémant", "lambrusco", "moscato", "guinness", "stout", "lager", "carajillo", "ginjinha", "ginja", "grzaniec", "żubrówka", "soju", "vermú", "ramazzotti", "averna", "poncz",
        "tequila", "campari", "ouzo", "calvados", "alkohol", "alcohol", "alcool", "álcool", "ethanol", "äthanol"
    ]
    /// Zusammengesetzte Wörter: Weizenbier, Glühwein, Kirschlikör; nicht Schwein, Malzbier oder zwijn.
    private static let endings = ["wein", "bier", "likör", "schnaps", "wijn", "grog", "punsch", "bowle", "obstbrand", "geist"]
    private static let otherEndings = ["schwein", "zwijn", "malzbier", "kinderpunsch", "kinderbowle", "früchtepunsch", "apfelpunsch"]
    private static let beers: Set<String> = ["bier", "beer", "bière", "cerveza", "birra", "cerveja", "piwo", "piwa", "radler", "shandy"]

    private static func isWord(_ word: String) -> Bool {
        words.contains(word) || (endings.contains(where: word.hasSuffix) && !otherEndings.contains(where: word.hasSuffix))
    }

    /// Essig aus Wein ist kein Alkohol-Treffer, Weingummi und Root Beer auch nicht.
    static func isHarmless(_ part: String) -> Bool {
        FoodText.has(part, "pizza margarita|(œufs?|oeufs?|eggs?|eier|huevos?|uova|ovos?|jajka) mimosa|essig|vinegar|vinaigre|vinagre|aceto|azijn|ocet|root beer|wine gum|virgin (mojito|caipi)|sugar alcohol|zuckeralkohol|bierhefe|lievito di birra|levure de bière|levadura de cerveza|levedura de cerveja|biergist")
    }

    private static func isFree(_ part: String) -> Bool { FoodText.saysAlcoholFree(part) || FoodText.saysZeroPercent(part) }

    /// Muskateller ist auch eine Traube („Uvas moscatel“, „Muscat grapes“), Mimosa auch ein Eiersalat. Nur dieses Wortpaar zählt nicht, der Rest des Teils schon.
    private static let notDrinks = "(muskat|muscat|moscat|muscaat)\\p{L}*[\\s-]*(trauben?|weintrauben?|grapes?|raisins?|uvas?|druiven?|winogron\\p{L}*)(?!\\p{L})|(?<!\\p{L})(trauben?|grapes?|raisins?|uvas?|druiven|winogron\\p{L}*)\\s+(muskat|muscat|moscat|muszkat)\\p{L}*"
        + "|(salat|salad|salade|insalata|ensalada|salada|sałatka)\\s+mimosa(?!\\p{L})|mimosa[\\s-]*sala(t|de?)(?!\\p{L})"

    static func isAlcoholic(part text: String) -> Bool {
        let part = text.replacingOccurrences(of: notDrinks, with: " ", options: [.regularExpression, .caseInsensitive])
        return !isHarmless(part) && !isFree(part) && (FoodText.words(part).contains(where: isWord) || FoodText.isDrinkCocktail(part)
            // Weißweinschorle, Rotweinsoße
            || FoodText.has(part, "(rot|weiß|weiss|port|glüh)wein|weinschorle|(wein|bier)(soße|sosse|sauce)|\\p{L}likör\\p{L}|punsch(krapfen|torte|kuchen)|(?<!\\p{L})(kirschwasser\\p{L}|sekt(gelee|creme|torte|schaum|suppe|soße)|rum(rosine|topf|creme|kuchen|torte|soße|früchte))|beschwipst|christ brand|moscow mule|miód pitny|(?<!\\p{L})(champagner|likör|schnaps|whisky|whiskey|wodka|cognac|amaretto|prosecco)\\p{L}+|bloody mary|irish coffee|kir royal|piña colada|pina colada|mai tai|cuba libre|tequila sunrise|long island ice|pharisäer|rüdesheimer kaffee|caffè corretto|hot toddy|(?<!\\p{L})mon chéri"))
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
    /// - Parameter namesCondition: Neue Gestaltung: „Passt“ nennt wie auf der Seite gleich mit, woran es hängt und was noch zu prüfen ist.
    static func text(_ analysis: FoodCheckAnalysis, verdict: Verdict, answers: SafetyRules.Answers = [:], namesCondition: Bool = false) -> String {
        let isConditional: Bool = namesCondition && verdict == .ok
        let headline: String = isConditional ? T(ResultHeadline.titleKey(analysis, verdict: verdict, answers: answers)) : verdict.title
        var lines = ["\(analysis.dishName): \(headline)"]
        if isConditional {
            let checks: [String] = analysis.checkYourself.isEmpty ? [T("result.check.done")] : analysis.checkYourself
            lines.append(T("result.check.title") + ": " + checks.joined(separator: " "))
        }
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
            let date = check.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian)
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
