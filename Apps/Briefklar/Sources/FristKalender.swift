import Foundation
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`): was zuerst drankommt. Baut auf `Letters.sortedOpen` auf und zieht nach vorn, was heute zu tun ist.
enum Dringlichkeit {
    /// So nah ist ein Tag „gleich dran“, wie bei der ersten Erinnerung.
    static let soonDays = 3
    /// Eine verpasste Pflicht. Ein Termin lässt sich nicht nachholen, ein Rechtsmittel ist freiwillig.
    static let duties: Set<String> = ["pay", "respond", "submit_documents"]

    /// 0 heute, 1 sicherer Tag vorbei („heute klären“), 2 in den nächsten drei Tagen, 3 verpasste Pflicht, 4 alles andere.
    static func rank(_ due: DueDate?, now: Date) -> Int {
        guard let due else { return 4 }
        let days = Letters.daysLeft(until: due.date, now: now)
        if days == 0 { return 0 }
        if days > 0 { return days <= soonDays ? 2 : 4 }
        if due.isSafeDayOver(now: now), !due.isPast(now: now) { return 1 }
        return duties.contains(due.kind) && days >= -DueDate.graceDays ? 3 : 4
    }

    static func sorted(_ cases: [LetterCase], now: Date) -> [LetterCase] {
        let rows = Letters.sortedOpen(cases, now: now).enumerated().map { index, item in
            (item: item, rank: rank(item.nextDue(now: now), now: now), index: index)
        }
        return rows.sorted { a, b in a.rank == b.rank ? a.index < b.index : a.rank < b.rank }.map { $0.item }
    }
}

/// Der sichere Tag ist vorbei: Was heute zu tun ist, steht vorn. „Bis 24. Dezember zahlen“ klänge noch offen. Ob die Frist wirklich vorbei
/// ist, sagt die App nie.
struct SafeDayOver: Equatable {
    /// „Heute klären“
    let today: String
    /// „Die Frist kann am 24. Dezember geendet haben.“ „Sicherer Tag“ verstand hier niemand.
    let day: String
    /// Warum der Ankunftstag zählt. `nil`, wenn er schon angegeben ist. Nie eine Zusage, dass die Zeit noch reicht.
    let why: String?
    /// „412 € zahlen.“
    let what: String

    /// `nil`, solange der Tag nicht vorbei oder nur geschätzt ist.
    init?(_ item: LetterCase, now: Date) {
        guard let due = item.nextDue(now: now), due.isSafeDayOver(now: now), !due.isOpen else { return nil }
        today = T("over.today")
        day = T("over.day", due.date.dayMonth)
        why = item.receivedAt == nil ? T("over.why") : nil
        what = Headline(item, now: now).what
    }
}

/// Ein Brief im Kalender: sein Tag und ein kurzes Wort darunter.
struct KalenderBrief: Equatable, Identifiable {
    let id: UUID
    let day: Date
    /// „412 €“, „10:30“ oder „prüfen“.
    let text: String
    var isEstimated = false
    /// Ganzer Satz für VoiceOver und die Auswahl, wenn mehrere Briefe auf einen Tag fallen.
    var spoken = ""

    init(id: UUID, day: Date, text: String, isEstimated: Bool = false, spoken: String = "") {
        self.id = id
        self.day = day
        self.text = text
        self.isEstimated = isEstimated
        self.spoken = spoken
    }

    /// `nil`, wenn der Brief keinen Tag hat.
    init?(_ item: LetterCase, now: Date) {
        guard let due = item.nextDue(now: now) else { return nil }
        let headline = Headline(item, now: now)
        var parts: [String] = [headline.when, headline.time, headline.what, headline.note].compactMap { $0 }
        if let over = SafeDayOver(item, now: now) {
            let what: String = item.sender.isEmpty ? over.what : item.sender + ": " + over.what
            parts = [over.today + ".", what, over.day, over.why].compactMap { $0 }
        }
        self.init(id: item.id, day: due.date, text: Self.word(due, item), isEstimated: due.isOpen, spoken: parts.joined(separator: " "))
    }

    /// Bei Warnzeichen nie ein Betrag, sondern „prüfen“.
    static func word(_ due: DueDate, _ item: LetterCase) -> String {
        if item.isDoubtful || item.hidesDemand(due.kind) { return T("day.check") }
        if let moment = due.time?.on(due.date) { return moment.formatted(AppLang.dateStyle().hour().minute()) }
        switch due.kind {
        case "pay": return item.analysis.flatMap { amount(due, in: $0) } ?? T("day.pay")
        case "respond": return T("day.respond")
        case "appear": return T("day.appear")
        case "submit_documents": return T("day.documents")
        default: return T("day.other")
        }
    }

    /// Der Betrag nur, wenn die Handlung genau eine Zahl nennt und sie sicher gelesen unter den Beträgen steht.
    static func amount(_ due: DueDate, in analysis: LetterAnalysis) -> String? {
        guard analysis.allDeadlines.indices.contains(due.index) else { return nil }
        let action: String = Letters.actionText(analysis.allDeadlines[due.index], in: analysis)
        let numbers: [Double] = Letters.numbers(in: action)
        guard numbers.count == 1, let number = numbers.first else { return nil }
        guard let found = analysis.amounts.first(where: { !$0.isUncertain && abs($0.value - number) < 0.005 }) else { return nil }
        let code: String = found.currency.count == 3 ? found.currency.uppercased() : "EUR"
        return Letters.shortMoney(found.value, currency: code)
    }
}

/// Der Kalender auf dem Start: zwei ganze Wochen ab der laufenden. Liegt der nächste Tag später, stehen dort die Woche von heute und die
/// Woche dieses Tages, sichtbar getrennt (`hasGap`). Alles Weitere steht in der Liste.
struct FristKalender: Equatable {
    enum Mark: Equatable {
        case none
        /// Teil des durchgehenden Strichs von heute bis zur nächsten Frist (nur innerhalb einer Woche).
        case band
        /// Einzelner voll markierter Tag: heute oder die nächste Frist.
        case block
        /// Spätere Frist: schmal unterstrichen.
        case line
        /// Geschätzt: gestrichelt.
        case dashed
    }

    /// Wie ein Tag aussieht. Vorbei und heute sind nie gleich: Gelb heißt „bis wann“, der Ring heißt heute, Vergangenes ist grau.
    struct DayStyle: Equatable {
        enum Line: Equatable { case none, marker, dashed, past }
        /// Eigene gelbe Fläche; der durchgehende Strich liegt unter der ganzen Woche.
        var isFilled = false
        var isOnBand = false
        var hasRing = false
        var isPast = false
        var line = Line.none
    }

    /// Immer zwei Wochen zu sieben Tagen.
    let weeks: [[Date]]
    /// Zwischen den beiden Wochen fehlen Wochen: Die Seite trennt sie und nennt den Beginn der zweiten.
    let hasGap: Bool
    let today: Date
    /// Briefe, deren Tag im gezeigten Zeitraum liegt.
    let letters: [KalenderBrief]
    /// Tag des Briefs in der Überschrift, wenn er im Kalender steht.
    let lead: Date?
    /// Je gezeigtem Monat sein erster gezeigter Tag: Genau unter seiner Zahl steht der Monatsname. Den Beginn einer abgesetzten zweiten Woche nennt schon
    /// ihre Trennzeile.
    let monthDays: Set<Date>
    private let isLeadEstimated: Bool
    private let calendar: Calendar

    /// - Parameter letters: alle datierten offenen Briefe.
    /// - Parameter leadID: der Brief in der Überschrift.
    /// `nil`, wenn kein Brief einen Tag hat: Dann bleibt die Seite ohne Kalender.
    init?(letters all: [KalenderBrief], leadID: UUID?, today now: Date, calendar: Calendar = TextLanguage.calendar) {
        let today = calendar.startOfDay(for: now)
        let rows: [(day: Date, letter: KalenderBrief)] = all.map { (day: calendar.startOfDay(for: $0.day), letter: $0) }
        let days: [Date] = rows.map { $0.day }
        let leadDay: Date? = rows.first { $0.letter.id == leadID }?.day
        // Der nächste kommende Tag muss zu sehen sein. Ist alles vorbei, der Tag der Überschrift, sonst der jüngste.
        let coming: Date? = days.filter { $0 >= today }.min()
        guard let focus: Date = coming ?? leadDay ?? days.max() else { return nil }
        let current = Self.weekStart(today, calendar)
        let following: Date = calendar.date(byAdding: .day, value: 7, to: current) ?? current
        let wanted = Self.weekStart(focus, calendar)
        let other: Date = wanted == current ? following : wanted
        let starts: [Date] = [current, other].sorted()
        let weeks: [[Date]] = starts.map { start in
            (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start).map { calendar.startOfDay(for: $0) } }
        }
        let shownDays = Set(weeks.flatMap { $0 })
        let shown = rows.filter { shownDays.contains($0.day) }
        self.weeks = weeks
        hasGap = (calendar.dateComponents([.day], from: starts[0], to: starts[1]).day ?? 7) > 7
        self.today = today
        self.calendar = calendar
        letters = shown.map { $0.letter }
        monthDays = Self.monthDays(weeks, hasGap: hasGap, calendar)
        let leadRow = shown.first { $0.letter.id == leadID }
        lead = leadRow?.day
        isLeadEstimated = leadRow?.letter.isEstimated ?? false
    }

    /// Kalender zu den sortierten offenen Briefen; der erste steht in der Überschrift.
    static func board(_ open: [LetterCase], now: Date) -> FristKalender? {
        FristKalender(letters: open.compactMap { KalenderBrief($0, now: now) }, leadID: open.first?.id, today: now)
    }

    private static func monthDays(_ weeks: [[Date]], hasGap: Bool, _ calendar: Calendar) -> Set<Date> {
        var named: Set<Int> = []
        var found: Set<Date> = []
        let gapStart: Date? = hasGap ? weeks.last?.first : nil
        for day in weeks.flatMap({ $0 }) {
            // Zwei Wochen mit Abstand können in verschiedenen Jahren liegen.
            let month: Int = calendar.component(.year, from: day) * 12 + calendar.component(.month, from: day)
            if named.insert(month).inserted, day != gapStart { found.insert(day) }
        }
        return found
    }

    /// Erster Tag der Woche nach der Einstellung des iPhones (Region), nicht fest Montag.
    static func weekStart(_ day: Date, _ calendar: Calendar) -> Date {
        let start = calendar.startOfDay(for: day)
        let weekday = calendar.component(.weekday, from: start)
        return calendar.date(byAdding: .day, value: -((weekday - calendar.firstWeekday + 7) % 7), to: start) ?? start
    }

    func letters(on day: Date) -> [KalenderBrief] {
        letters.filter { calendar.isDate($0.day, inSameDayAs: day) }
    }

    func namesMonth(_ day: Date) -> Bool { monthDays.contains(day) }

    /// Unter der Zahl steht schon der Monat: Dann rückt „heute“ oder der Betrag dieses Tages über die Zahl.
    func putsWordAbove(_ day: Date) -> Bool { namesMonth(day) && (isToday(day) || !letters(on: day).isEmpty) }

    /// Braucht diese Woche über den Zahlen Platz für ein Wort?
    func hasWordAbove(inWeek index: Int) -> Bool {
        weeks.indices.contains(index) && weeks[index].contains { putsWordAbove($0) }
    }

    func isToday(_ day: Date) -> Bool { calendar.isDate(day, inSameDayAs: today) }

    /// Zwischen heute und der nächsten Frist: kräftigere Zahl, kein Gelb.
    func isBeforeLead(_ day: Date) -> Bool {
        guard let lead else { return false }
        return day >= today && day <= lead
    }

    /// Durchgehender Strich nur, wenn heute und die nächste Frist in derselben Woche stehen. Über mehrere Wochen sähe er wie eine Trennlinie aus.
    func band(inWeek index: Int) -> ClosedRange<Int>? {
        guard let lead, !isLeadEstimated, lead > today, weeks.indices.contains(index) else { return nil }
        let week = weeks[index]
        guard let from = week.firstIndex(where: { calendar.isDate($0, inSameDayAs: today) }),
              let to = week.firstIndex(where: { calendar.isDate($0, inSameDayAs: lead) }) else { return nil }
        return from...to
    }

    func mark(week index: Int, column: Int) -> Mark {
        guard weeks.indices.contains(index), weeks[index].indices.contains(column) else { return .none }
        let day = weeks[index][column]
        if let strip = band(inWeek: index), strip.contains(column) { return .band }
        if isToday(day) { return .block }
        let here = letters(on: day)
        if here.isEmpty { return .none }
        if here.contains(where: \.isEstimated) { return .dashed }
        return lead.map { calendar.isDate($0, inSameDayAs: day) } == true ? .block : .line
    }

    func style(week index: Int, column: Int) -> DayStyle {
        guard weeks.indices.contains(index), weeks[index].indices.contains(column) else { return DayStyle() }
        let day = weeks[index][column]
        let hasLetter: Bool = !letters(on: day).isEmpty
        if day < today { return DayStyle(isPast: true, line: hasLetter ? .past : .none) }
        let kind: Mark = mark(week: index, column: column)
        if isToday(day) { return DayStyle(isFilled: hasLetter && kind != .band, isOnBand: kind == .band, hasRing: true) }
        switch kind {
        case .none: return DayStyle()
        case .band: return DayStyle(isOnBand: true)
        case .block: return DayStyle(isFilled: true)
        case .line: return DayStyle(line: .marker)
        case .dashed: return DayStyle(line: .dashed)
        }
    }

    /// Kurze Wochentage („Mo“, „Di“), beginnend wie die Wochen.
    func weekdayNames(locale: Locale) -> [String] {
        var named = calendar
        named.locale = locale
        let names = named.shortStandaloneWeekdaySymbols
        guard names.count == 7 else { return names }
        return (0..<7).map { names[(calendar.firstWeekday - 1 + $0) % 7] }
    }
}
