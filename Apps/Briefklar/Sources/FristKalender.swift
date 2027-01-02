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
    /// Das Risiko, groß: „Die Frist kann am 24. Dezember geendet haben.“ „Sicherer Tag“ verstand hier niemand.
    let sentence: String
    /// Klein darunter, solange der Ankunftstag fehlt: „Vielleicht hast du noch Zeit: Es zählt, wann der Brief ankam.“ Nie eine Zusage.
    let maybe: String?
    /// „412 € zahlen.“
    let what: String

    /// `nil`, solange der Tag nicht vorbei oder nur geschätzt ist.
    init?(_ item: LetterCase, now: Date) {
        guard let due = item.nextDue(now: now), due.isSafeDayOver(now: now), !due.isOpen else { return nil }
        today = T("over.today")
        // Tag und Monat bleiben in einer Zeile.
        sentence = T("over.day", due.date.dayMonth.replacingOccurrences(of: " ", with: "\u{00A0}"))
        maybe = item.receivedAt == nil ? T("over.maybe") : nil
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
            parts = [over.today + ".", over.sentence, over.maybe, what].compactMap { $0 }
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

/// Der Streifen auf dem Start: sieben Tage ab heute. Liegt der nächste Tag später, stehen dort heute mit zwei Tagen und der Termin mit dem
/// Tag davor, dazwischen „noch 21 Tage“. Vergangene Tage zeigt er nie. Alles Weitere steht in der Liste.
struct FristKalender: Equatable {
    enum Mark: Equatable {
        case none
        /// Teil des durchgehenden Strichs von heute bis zur nächsten Frist (nur ohne Lücke).
        case band
        /// Einzelner voll markierter Tag: heute oder die nächste Frist.
        case block
        /// Spätere Frist: schmal unterstrichen.
        case line
        /// Geschätzt: gestrichelt.
        case dashed
    }

    /// Wie ein Tag aussieht. Gelb heißt „bis wann“, der Ring heißt heute.
    struct DayStyle: Equatable {
        enum Line: Equatable { case none, marker, dashed }
        /// Eigene gelbe Fläche; der durchgehende Strich liegt unter dem ganzen Streifen.
        var isFilled = false
        var isOnBand = false
        var hasRing = false
        var line = Line.none
    }

    static let length = 7
    /// Vor einer Lücke stehen heute und die nächsten zwei Tage.
    static let beforeGap = 3

    /// Die gezeigten Tage, der erste ist heute. Leer, wenn kein Tag mehr kommt: Dann gibt es keinen Streifen.
    let days: [Date]
    /// So viele Tage sind es noch bis zum Termin, wenn davor Tage fehlen. Die Lücke steht nach dem dritten Tag.
    let daysLeft: Int?
    let today: Date
    /// Briefe, deren Tag im gezeigten Zeitraum liegt.
    let letters: [KalenderBrief]
    /// Tag des Briefs in der Überschrift, wenn er im Streifen steht.
    let lead: Date?
    /// Je gezeigtem Monat sein erster gezeigter Tag: Genau darüber steht der Monatsname.
    let monthDays: Set<Date>
    private let isLeadEstimated: Bool
    private let calendar: Calendar

    /// - Parameter letters: alle datierten offenen Briefe.
    /// - Parameter leadID: der Brief in der Überschrift.
    /// `nil`, wenn kein Brief einen Tag hat: Dann gilt die bisherige Seite.
    init?(letters all: [KalenderBrief], leadID: UUID?, today now: Date, calendar: Calendar = TextLanguage.calendar) {
        let today = calendar.startOfDay(for: now)
        let rows: [(day: Date, letter: KalenderBrief)] = all.map { (day: calendar.startOfDay(for: $0.day), letter: $0) }
        // Der nächste kommende Tag ist immer zu sehen, auch wenn der Tag der Überschrift schon vorbei ist.
        let next: Date? = rows.map { $0.day }.filter { $0 >= today }.min()
        guard !rows.isEmpty else { return nil }
        let left: Int = next.flatMap { calendar.dateComponents([.day], from: today, to: $0).day } ?? 0
        let isFar: Bool = left >= Self.length
        let offsets: [Int] = next == nil ? [] : isFar ? Array(0..<Self.beforeGap) + [left - 1, left] : Array(0..<Self.length)
        let days: [Date] = offsets.compactMap { calendar.date(byAdding: .day, value: $0, to: today).map { calendar.startOfDay(for: $0) } }
        let shownDays = Set(days)
        let shown = rows.filter { shownDays.contains($0.day) }
        self.days = days
        daysLeft = isFar ? left : nil
        self.today = today
        self.calendar = calendar
        letters = shown.map { $0.letter }
        monthDays = Self.monthDays(days, calendar)
        let leadRow = shown.first { $0.letter.id == leadID }
        lead = leadRow?.day
        isLeadEstimated = leadRow?.letter.isEstimated ?? false
    }

    /// Kalender zu den sortierten offenen Briefen; der erste steht in der Überschrift.
    static func board(_ open: [LetterCase], now: Date) -> FristKalender? {
        FristKalender(letters: open.compactMap { KalenderBrief($0, now: now) }, leadID: open.first?.id, today: now)
    }

    private static func monthDays(_ days: [Date], _ calendar: Calendar) -> Set<Date> {
        var named: Set<Int> = []
        var found: Set<Date> = []
        for day in days {
            // Der Termin kann im nächsten Jahr liegen.
            let month: Int = calendar.component(.year, from: day) * 12 + calendar.component(.month, from: day)
            if named.insert(month).inserted { found.insert(day) }
        }
        return found
    }

    func letters(on day: Date) -> [KalenderBrief] {
        letters.filter { calendar.isDate($0.day, inSameDayAs: day) }
    }

    func isToday(_ day: Date) -> Bool { calendar.isDate(day, inSameDayAs: today) }

    /// Durchgehender Strich von heute bis zur nächsten Frist. Nicht über eine Lücke hinweg und nicht zu einem geschätzten Tag.
    var band: ClosedRange<Int>? {
        guard let lead, daysLeft == nil, !isLeadEstimated, lead > today else { return nil }
        guard let to = days.firstIndex(where: { calendar.isDate($0, inSameDayAs: lead) }) else { return nil }
        return 0...to
    }

    func mark(_ index: Int) -> Mark {
        guard days.indices.contains(index) else { return .none }
        let day = days[index]
        if let band, band.contains(index) { return .band }
        if isToday(day) { return .block }
        let here = letters(on: day)
        if here.isEmpty { return .none }
        if here.contains(where: \.isEstimated) { return .dashed }
        return lead.map { calendar.isDate($0, inSameDayAs: day) } == true ? .block : .line
    }

    func style(_ index: Int) -> DayStyle {
        guard days.indices.contains(index) else { return DayStyle() }
        let day = days[index]
        let kind: Mark = mark(index)
        if isToday(day) { return DayStyle(isFilled: !letters(on: day).isEmpty && kind != .band, isOnBand: kind == .band, hasRing: true) }
        switch kind {
        case .none: return DayStyle()
        case .band: return DayStyle(isOnBand: true)
        case .block: return DayStyle(isFilled: true)
        case .line: return DayStyle(line: .marker)
        case .dashed: return DayStyle(line: .dashed)
        }
    }

    /// Kurzer Wochentag über der Zahl („Mo“, „Di“).
    func weekdayName(_ day: Date, locale: Locale) -> String {
        var named = calendar
        named.locale = locale
        let names = named.shortStandaloneWeekdaySymbols
        let index: Int = calendar.component(.weekday, from: day) - 1
        return names.indices.contains(index) ? names[index] : ""
    }
}
