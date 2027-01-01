import Foundation

/// Wie eine Übergabe gelaufen ist. Sachlich, ohne Bewertung des anderen Elternteils.
enum HandoverOutcome: String, Codable, CaseIterable, Sendable {
    case onTime
    case late
    case missed
}

/// Notiz zu einer Übergabe.
struct HandoverNote: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var day: CivilDay
    var outcome: HandoverOutcome
    /// Verspätung in Minuten (nur bei `late`).
    var minutesLate: Int = 0
    var text: String = ""
    var createdAt = Date()
    /// Spätere Änderungen; nil = keine. Optional, damit ältere Daten lesbar bleiben.
    var history: [EntryChange]?
}

/// Termin der Kinder (z. B. aus einem Elternbrief): Elternabend, schulfrei, Ausflug.
struct FamilyEvent: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var title: String
    var day: CivilDay
    /// Beginn in Minuten nach Mitternacht; nil = ganztägig.
    var startMinutes: Int?
    var endMinutes: Int?
    /// Was mitgeben oder vorbereiten.
    var bring: [String] = []
    /// Wer hinbringt oder sich kümmert; nil = noch offen.
    var responsible: ParentRole?
    var note: String = ""
    /// Beide Eltern gehen hin (dann ist `responsible` nil). Optional, damit ältere Daten lesbar bleiben.
    var together: Bool?
    /// Um welche Kinder es geht; nil oder leer = alle. Optional, damit ältere Daten lesbar bleiben.
    var childIDs: [UUID]?
    /// Letzter Tag bei mehreren Tagen („Schulfrei bis 5.2.“); nil = nur `day`. Optional, damit ältere Daten lesbar bleiben.
    var endDay: CivilDay?
    /// Wiederholung alle 1 oder 2 Wochen; nil = einmalig. `day` ist dann der erste Tag der Reihe. Optional wie das Folgende,
    /// damit ältere Daten lesbar bleiben.
    var repeatWeeks: Int?
    /// Letzter Tag, an dem ein Termin der Reihe beginnen darf; nil = ohne Ende.
    var repeatEnd: CivilDay?
    /// Einzeln gelöschte Tage der Reihe.
    var skipped: [CivilDay]?

    /// Alle Tage des Termins.
    var range: DayRange { DayRange(day, max(day, endDay ?? day)) }

    /// Das Ende gilt, wenn es hinter dem Beginn liegt. Über mehrere Tage darf es früher am Tag sein (Mo 14:00 bis Mi 12:00).
    static func validEnd(_ end: Int?, start: Int?, isLong: Bool) -> Int? {
        guard let end, let start, isLong || end > start else { return nil }
        return end
    }

    /// Wer hingeht oder sich kümmert; leer = noch offen.
    var attending: [ParentRole] {
        if together == true { return [.me, .other] }
        return responsible.map { [$0] } ?? []
    }
}

/// Wiederkehrende Termine („Turnen jeden Dienstag“). Gespeichert wird die Reihe einmal, angezeigt je Tag eine Kopie mit
/// derselben Kennung und dem Tag, um den es geht.
extension FamilyEvent {
    /// Abstand in Tagen; nil = einmalig.
    private var step: Int? { repeatWeeks.flatMap { $0 > 0 ? $0 * 7 : nil } }
    var isSeries: Bool { step != nil }

    /// Derselbe Termin an einem anderen Tag, gleich lang.
    func moved(to start: CivilDay) -> FamilyEvent {
        var copy = self
        copy.day = start
        copy.endDay = endDay.map { $0.adding(days: day.days(until: start)) }
        return copy
    }

    private func takesPlace(on start: CivilDay) -> Bool { !(skipped ?? []).contains(start) }
    private func isOver(at start: CivilDay) -> Bool { repeatEnd.map { start > $0 } ?? false }

    /// Beginn des ersten Termins der Reihe, der an `today` noch nicht vorbei ist, ohne Rücksicht auf gelöschte Tage.
    private func firstStart(notOverOn today: CivilDay, step: Int) -> CivilDay {
        let gap = range.end.days(until: today)
        return gap <= 0 ? day : day.adding(days: (gap + step - 1) / step * step)
    }

    /// Alle Termine, die in den Zeitraum fallen oder hineinreichen.
    func occurrences(in span: DayRange) -> [FamilyEvent] {
        guard let step else { return range.intersection(span) == nil ? [] : [self] }
        var result: [FamilyEvent] = []
        var start = firstStart(notOverOn: span.start, step: step)
        while start <= span.end, !isOver(at: start) {
            if takesPlace(on: start) { result.append(moved(to: start)) }
            start = start.adding(days: step)
        }
        return result
    }

    /// Der nächste Termin, der an `today` noch nicht vorbei ist.
    func next(from today: CivilDay) -> FamilyEvent? {
        guard let step else { return range.end >= today ? self : nil }
        var start = firstStart(notOverOn: today, step: step)
        while !isOver(at: start) {
            if takesPlace(on: start) { return moved(to: start) }
            start = start.adding(days: step)
        }
        return nil
    }

    /// Gibt es vor `start` schon einen Termin der Reihe?
    fileprivate func hasOccurrence(before start: CivilDay) -> Bool {
        guard isSeries, day < start else { return false }
        return occurrences(in: DayRange(day, start.adding(days: -1))).contains { $0.day < start }
    }

    /// Verschobene oder beendete Reihe: gelöschte Tage und Ende wandern mit.
    fileprivate func aligned(from opened: CivilDay) -> FamilyEvent {
        var copy = self
        guard isSeries else {
            copy.repeatWeeks = nil
            copy.repeatEnd = nil
            copy.skipped = nil
            return copy
        }
        let delta = opened.days(until: day)
        copy.repeatEnd = repeatEnd?.adding(days: delta)
        let days = (skipped ?? []).map { $0.adding(days: delta) }.filter { $0 > day }
        copy.skipped = days.isEmpty ? nil : days
        return copy
    }
}

/// Letzter Tag eines mehrtägigen Termins. Die Auswertung liefert nur den ersten Tag, der letzte steht im Titel
/// („Schulfrei bis 5.2.“, „No school until Feb 5“).
enum EventDays {
    /// Wort vor dem letzten Tag in den acht Sprachen der App.
    private static let words = "bis|until|till|through|to|jusqu['’]au|au|hasta el|hasta|al|fino al|até|a|tot en met|tot|t/m|do"

    /// nil = kein späterer Tag gefunden. Gelesen wird nur ein Tag nach `start`, höchstens ein halbes Jahr später.
    static func last(in title: String, from start: CivilDay, locale: Locale = LanguageSettings.locale) -> CivilDay? {
        let text = title.lowercased(with: locale)
        let lead = "(?:\\b(?:\(words))\\s+(?:zum\\s+|the\\s+|dia\\s+)?|\\s?[–—-]\\s?)(?:\\p{L}{2,3}\\.?,?\\s+)?"
        if let hit = match(lead + "(\\d{1,2})\\s?([./-])\\s?(\\d{1,2})(?!\\d)(?!\\s*(?:uhr|h\\b))", text), let a = Int(hit[0]), let b = Int(hit[2]) {
            let dayFirst = day(a, b, after: start)
            guard hit[1] == "/", let monthFirst = day(b, a, after: start) else { return dayFirst }
            // Mit Schrägstrich kann der Monat vorn stehen (2/5). Auf Englisch ist beides üblich: Es gilt der nähere Tag.
            guard let dayFirst else { return monthFirst }
            return locale.identifier.hasPrefix("en") ? min(dayFirst, monthFirst) : dayFirst
        }
        if let hit = match(lead + "(\\d{1,2})\\.?\\s(?:de\\s)?(\\p{L}{3,})", text), let number = Int(hit[0]), let month = month(hit[1], locale) {
            return day(number, month, after: start)
        }
        if let hit = match(lead + "(\\p{L}{3,})\\.?\\s(\\d{1,2})(?!\\d)", text), let number = Int(hit[1]), let month = month(hit[0], locale) {
            return day(number, month, after: start)
        }
        return nil
    }

    private static func match(_ pattern: String, _ text: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let found = regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).last else { return nil }
        return (1..<found.numberOfRanges).compactMap { Range(found.range(at: $0), in: text).map { String(text[$0]) } }
    }

    /// Monat nach Name oder eindeutigem Anfang („Feb“, „März“).
    private static func month(_ word: String, _ locale: Locale) -> Int? {
        let formatter = DateFormatter()
        formatter.locale = locale
        let names: [[String]] = [formatter.monthSymbols ?? [], formatter.standaloneMonthSymbols ?? []]
        for list in names {
            let hits = list.indices.filter { list[$0].lowercased(with: locale).hasPrefix(word) }
            if hits.count == 1 { return hits[0] + 1 }
        }
        return nil
    }

    private static func day(_ number: Int, _ month: Int, after start: CivilDay) -> CivilDay? {
        guard (1...12).contains(month), (1...31).contains(number) else { return nil }
        for year in [start.year, start.year + 1] {
            let first = CivilDay(year, month, 1)
            guard number <= first.lastOfMonth.day else { continue }
            let day = CivilDay(year, month, number)
            if day > start, start.days(until: day) <= 183 { return day }
        }
        return nil
    }
}

/// Was bei der Übergabe mitgeht (Rucksack, Turnbeutel …). Abgehakt gilt nur für die eine Übergabe.
struct PackItem: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var title: String
    /// Tag der Übergabe, für die das Teil zuletzt abgehakt wurde.
    var checkedFor: CivilDay?

    init(id: UUID = UUID(), title: String, checkedFor: CivilDay? = nil) {
        self.id = id
        self.title = title
        self.checkedFor = checkedFor
    }

    /// Abgehakt für diese Übergabe? Bei der nächsten Übergabe ist die Liste wieder leer.
    func isChecked(for day: CivilDay) -> Bool { checkedFor == day }
}

/// Alles, was die App speichert. Liegt nur auf diesem iPhone (siehe `DataStore`).
struct AppData: Codable, Sendable {
    var version = 1
    var otherParentName: String = ""
    /// Der eigene Name. Steht nur dort, wo Dritte lesen: im Bericht und in der Kalenderdatei. Optional, damit ältere
    /// Daten lesbar bleiben (gilt für alle optionalen Felder).
    var ownName: String?
    var children: [Child] = []
    var plan: CarePlan?
    var swaps: [SwapRequest] = []
    var expenses: [Expense] = []
    var handoverNotes: [HandoverNote] = []
    var events: [FamilyEvent] = []
    var state: GermanState?
    var holidaySplit = HolidaySplit()
    /// Eigene Ferienzeiten (z. B. wenn ein Land noch nicht in der Daten-Datei steht).
    var ownHolidays: [DayRange] = []
    /// Mitgabe-Liste für Übergaben. Optional, damit ältere Daten lesbar bleiben (gilt für alles Folgende).
    var packList: [PackItem]?
    /// Frühere Pläne, damit Kalender und Berichte über vergangene Monate stimmen.
    var pastPlans: [PastPlan]?
    /// Frühere Ferienregeln, damit eine neue Aufteilung keine vergangene Nacht ändert.
    var pastHolidays: [PastHolidayRule]?
    /// Übliche Aufteilung je Kategorie: mein Anteil in Prozent (Schlüssel = `ExpenseCategory.rawValue`).
    var categoryShares: [String: Int]?
    /// Währung aller Beträge (ISO-Kürzel); nil = Euro.
    var currency: String?
    /// Erinnerung am Abend vor jeder Übergabe und jedem Termin.
    var handoverReminder: Bool?

    /// Mein üblicher Anteil für eine Kategorie, 50 ohne eigene Angabe.
    func share(for category: ExpenseCategory) -> Int { min(max(categoryShares?[category.rawValue] ?? 50, 0), 100) }

    /// Alle offenen Ausgaben sind ausgeglichen: Stand „bezahlt“ mit Datum.
    mutating func settleOpenExpenses(on day: CivilDay) {
        for index in expenses.indices where expenses[index].status == .open {
            expenses[index].status = .paid
            expenses[index].statusDay = day
        }
    }

    /// Termin sichern. `opened` ist der Tag, an dem er geöffnet wurde: Bei einer Reihe gilt die Änderung ab diesem Tag,
    /// was davor war, bleibt stehen.
    mutating func saveEvent(_ edited: FamilyEvent, opened: CivilDay) {
        guard let index = events.firstIndex(where: { $0.id == edited.id }) else {
            events.append(edited)
            return
        }
        let old = events[index]
        if old.isSeries, old.moved(to: opened) == edited { return }
        var new = edited.aligned(from: opened)
        if old.hasOccurrence(before: opened) {
            events[index].repeatEnd = opened.adding(days: -1)
            new.id = UUID()
            events.append(new)
        } else {
            events[index] = new
        }
    }

    /// Ändert bei einer Reihe nur den geöffneten Tag: Er fällt aus der Reihe und steht als eigener Termin da.
    mutating func saveSingleEvent(_ edited: FamilyEvent, opened: CivilDay) {
        guard let index = events.firstIndex(where: { $0.id == edited.id }), events[index].isSeries else {
            saveEvent(edited, opened: opened)
            return
        }
        let before = events[index].moved(to: opened)
        if before == edited { return }
        var single = edited
        single.id = UUID()
        single.repeatWeeks = nil
        single.repeatEnd = nil
        single.skipped = nil
        removeEvent(before)
        events.append(single)
    }

    /// Löscht einen Termin; bei einer Reihe nur diesen einen Tag.
    mutating func removeEvent(_ event: FamilyEvent) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
        guard events[index].isSeries else {
            events.remove(at: index)
            return
        }
        events[index].skipped = (events[index].skipped ?? []) + [event.day]
        if events[index].next(from: events[index].day) == nil { events.remove(at: index) }
    }

    /// Löscht diesen und alle folgenden Termine der Reihe.
    mutating func endSeries(at event: FamilyEvent) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
        if events[index].hasOccurrence(before: event.day) {
            events[index].repeatEnd = event.day.adding(days: -1)
        } else {
            events.remove(at: index)
        }
    }

    /// Vornamen der Kinder eines Termins; leer, wenn es um alle geht.
    func childNames(of event: FamilyEvent) -> [String] {
        let ids = Set(event.childIDs ?? [])
        let named = children.filter { ids.contains($0.id) && !$0.name.isEmpty }
        return named.count == children.count ? [] : named.map(\.name)
    }

    /// Die Ferienregel, die gerade gilt.
    var holidayRule: HolidayRule { HolidayRule(split: holidaySplit, state: state, own: ownHolidays) }

    /// Aufteilung, Bundesland oder eigene Ferien ändern. Gilt ab `today`: Für die Nächte davor bleibt die bisherige Regel stehen.
    mutating func changeHolidays(on today: CivilDay, _ change: (inout AppData) -> Void) {
        let old = holidayRule
        change(&self)
        var list = pastHolidays ?? []
        if let last = list.last, last.until >= today {
            // Heute schon geändert: Die Regel von gestern steht bereits da.
            if last.rule == holidayRule { list.removeLast() }
        } else if holidayRule != old, old.split.enabled || holidaySplit.enabled,
                  let begins = pastPlans?.first?.plan.begins ?? plan?.begins, begins < today {
            list.append(PastHolidayRule(rule: old, until: today))
        }
        pastHolidays = list.isEmpty ? nil : list
    }

    /// Neuen Plan übernehmen; der bisherige bleibt für die Zeit davor erhalten.
    mutating func adopt(_ new: CarePlan) {
        let archived = PastPlan.archive(pastPlans ?? [], replacing: plan, with: new)
        pastPlans = archived.isEmpty ? nil : archived
        plan = new
    }
}
