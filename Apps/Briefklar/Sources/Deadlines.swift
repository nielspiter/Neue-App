import Foundation
import PhotoCore

/// Fristen rechnet Briefklar auf dem Gerät nach fester Regel. Die KI liefert nur, was im Brief steht:
/// Briefdatum, den Zeitraum ("innerhalb eines Monats") und die wörtliche Stelle.
/// So ist jede Frist nachvollziehbar, gleich bei gleichem Brief und vom Nutzer prüfbar.
enum DeadlineRules {
    /// Stand der Regeln. Bei Gesetzesänderungen hier und in den Texten anpassen.
    static let asOf = "12/2026"

    /// Tage nach dem Briefdatum, an denen ein normal verschickter Brief als angekommen gilt.
    /// Deutschland: 4 Tage (§ 41 VwVfG, § 122 AO, seit 1.1.2025). Österreich und Schweiz: Briefe gelten erst
    /// mit der Zustellung; ohne bekanntes Datum schlagen wir 1 Tag vor (AT ohne Fristsatz 3), der Nutzer bestätigt das echte Datum.
    /// Vermieter, Firmen, Gerichte und Bußgeldstellen (förmliche Zustellung) haben keine solche Regel: dort nur 1 Tag, damit die
    /// vorgeschlagene Frist nie zu spät liegt.
    static func receiptOffsetDays(country: String, senderKind: String = "authority", quote: String = "") -> Int {
        guard postalRuleKinds.contains(senderKind) else { return 1 }
        // „nach Zustellung“: Es zählt der Tag auf dem Umschlag oder Rückschein, der kann schon der nächste sein.
        if QuotePeriod.isFormalDelivery(quote) { return 1 }
        switch country {
        case "DE": return 4
        // Sobald ein Fristsatz da ist, vorsichtig 1 Tag: Ob mit oder ohne Rückschein (3 Werktage, § 26 ZustG), weiß die App nicht.
        case "AT": return quote.isEmpty ? 3 : 1
        default: return 1
        }
    }

    /// Absender, für deren Post die gesetzliche Annahme „nach so vielen Tagen angekommen“ gilt.
    static let postalRuleKinds: Set<String> = ["tax_office", "job_center", "employment_agency", "pension",
                                               "health_insurance", "authority"]

    /// Tag, an dem gewöhnliche Post wohl da war. Rechnet keine Frist mehr: Nur wer später antippt, wird nach dem Zettel der Post gefragt.
    static func suggestedReceipt(letterDate: Date?, country: String, senderKind: String = "authority", quote: String = "",
                                 now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        let offset = receiptOffsetDays(country: country, senderKind: senderKind, quote: quote)
        guard let letterDate, let guess = calendar.date(byAdding: .day, value: offset, to: letterDate) else { return now }
        return min(guess, now)
    }

    /// Fristende: Beginn plus Zeitraum. Fällt das Ende auf Samstag, Sonntag oder einen landesweiten Feiertag,
    /// gilt der nächste Werktag (§ 193 BGB, § 31 VwVfG; AT § 33 AVG; CH Art. 78 OR). Nur landesweite Feiertage:
    /// regionale verschieben nicht, damit die App nie ein zu spätes Ende zeigt.
    /// `movesToWorkday: false` für Termine: Ein Termin verschiebt sich nicht von selbst.
    /// `isOfficial`: In Österreich verschieben bei Behörden auch Karfreitag und der 24. Dezember (§ 33 AVG).
    static func end(start: Date, amount: Int, unit: String, country: String = "DE", movesToWorkday: Bool = true,
                    isOfficial: Bool = false, calendar: Calendar = TextLanguage.calendar) -> (date: Date, movedFromWeekend: Bool, original: Date)? {
        guard (1...1000).contains(amount) else { return nil }
        let component: Calendar.Component
        var value = amount
        switch unit {
        case "days": component = .day
        case "weeks": component = .day; value = amount * 7
        case "months": component = .month
        default: return nil
        }
        guard var date = calendar.date(byAdding: component, value: value, to: calendar.startOfDay(for: start)) else { return nil }
        let original = date
        var moved = false
        func isFree(_ day: Date) -> Bool {
            if isWeekend(day, calendar) || Holidays.isHoliday(day, country: country, calendar: calendar) { return true }
            return isOfficial && country == "AT" && Holidays.isExtraFreeForAustrianOffices(day, calendar: calendar)
        }
        while movesToWorkday, isFree(date) {
            guard let next = calendar.date(byAdding: .day, value: 1, to: date) else { break }
            date = next
            moved = true
        }
        return (calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date, moved, original)
    }

    /// Samstag und Sonntag, gleich welches Wochenende im iPhone eingestellt ist.
    private static func isWeekend(_ date: Date, _ calendar: Calendar) -> Bool {
        [1, 7].contains(calendar.component(.weekday, from: date))
    }

    /// Ergebnis: Datum, ob es geschätzt ist, und wie gerechnet wurde.
    struct Plan: Equatable {
        var date: Date?
        var isEstimated: Bool
        /// Nachvollziehbare Rechnung, z. B. "Angekommen 24.11. + 1 Monat = 24.12."; leer, wenn nicht gerechnet.
        var calculation: String
        /// Die Frist zählt ab der Zustellung: Der Nutzer kann den Ankunftstag angeben.
        var asksForReceipt: Bool
        /// Der Brief nennt eine Frist, aber die Stelle fehlt: keine gerechnete Zahl zeigen (Messlatte Nr. 38).
        var missingQuote: Bool = false
        /// Der Brief setzt eine Frist, nennt aber weder Datum noch Zeitraum („unverzüglich“): keine Zahl erfinden.
        var noPeriod: Bool = false
        /// Das gemeldete Datum steht so nicht im zitierten Satz: als offen zeigen und am Brief prüfen lassen.
        var dateDiffers: Bool = false
        /// Der gemeldete Zeitraum ließ sich im zitierten Satz nicht bestätigen: das frühere Ende zeigen, als offen.
        var periodDiffers: Bool = false
        /// Das Ende fiel auf ein Wochenende oder einen Feiertag und gilt am nächsten Werktag.
        var wasMoved: Bool = false
        /// Der Beginn fehlt: Das Briefdatum war nicht lesbar und der Ankunftstag ist noch nicht gefragt. Kein Tag, keine Erinnerung.
        var needsDay: Bool = false
        /// Ab dem Briefdatum gerechnet, obwohl die Frist erst mit der Zustellung beginnt: Wer bis dahin handelt, ist rechtzeitig,
        /// egal wie der Brief kam. Das wahre Ende liegt an diesem Tag oder später.
        var isSafe: Bool = false
        /// Ende nach der freiwilligen Angabe des Nutzers. Nur eine zweite Zeile: verschiebt weder `date` noch Mitteilungen.
        var stated: Date?
        /// Rechnung zu `stated`.
        var statedCalculation: String = ""
        /// Kein Briefdatum: Nur der Ankunftstag, den der Nutzer angegeben hat, trägt das Datum. Es kann der Fundtag sein.
        var isOwnWord: Bool = false
        /// Vom Nutzer selbst eingetragen.
        var isManual: Bool = false
    }

    /// Plan für die wichtigste Frist des Briefs.
    static func plan(for analysis: LetterAnalysis, receivedAt: Date?, country: String = Letters.country,
                     now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Plan {
        plan(for: analysis.deadline, letterDate: analysis.dateOfLetter, senderKind: analysis.sender.kind, receivedAt: receivedAt,
             country: country, now: now, calendar: calendar)
    }

    /// Plan für eine einzelne Frist (Zahlung, Einspruch …), jede mit eigener Stelle und Rechnung.
    static func plan(for d: LetterAnalysis.Deadline, letterDate: Date?, senderKind: String = "authority", receivedAt: Date?, country: String = Letters.country,
                     now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Plan {
        // Ein Briefdatum in der Zukunft ist falsch gelesen und zählt wie keines.
        let letterDate = letterDate.flatMap { Letters.daysLeft(until: $0, now: now, calendar: calendar) <= 0 ? $0 : nil }
        // „ab Rechnungsdatum“ zählt ab dem Brief, auch wenn die KI „nach Erhalt“ meldet: Das Ende liegt früher.
        let countsFromLetter = d.basis == "after_letter_date" || (d.basis == "after_receipt" && QuotePeriod.countsFromLetterDate(d.quote))
        if d.kind == "none" || (d.basis == "none" && !d.hasQuote) {
            return Plan(date: nil, isEstimated: false, calculation: "", asksForReceipt: false)
        }
        // Ohne wörtliche Stelle keine Zahl: lieber „nicht gefunden“ als eine erfundene Frist.
        guard d.hasQuote else {
            return Plan(date: nil, isEstimated: false, calculation: "", asksForReceipt: false, missingQuote: true)
        }
        let amount = d.hasPeriod ? Int(d.periodAmount.rounded()) : 0
        let moves = d.kind != "appear"
        let isOfficial = postalRuleKinds.contains(senderKind)
        typealias End = (date: Date, movedFromWeekend: Bool, original: Date)
        /// Rechnet mit dem Zeitraum der KI. Steht im Satz ein anderer, zählt das frühere Ende.
        func checkedEnd(_ start: Date) -> (End, QuotePeriod.Period, Bool)? {
            func finish(_ period: QuotePeriod.Period) -> End? {
                end(start: start, amount: period.amount, unit: period.unit, country: country, movesToWorkday: moves,
                    isOfficial: isOfficial, calendar: calendar)
            }
            let told = QuotePeriod.Period(amount: amount, unit: d.periodUnit)
            guard let toldEnd = finish(told) else { return nil }
            let printed = QuotePeriod.periods(in: d.quote)
            if printed.contains(where: { $0.matches(told) }) { return (toldEnd, told, false) }
            var best: (End, QuotePeriod.Period, Bool) = (toldEnd, told, true)
            for period in printed {
                if let other = finish(period), other.date < best.0.date { best = (other, period, true) }
            }
            return best
        }
        if d.hasPeriod, countsFromLetter {
            guard let start = letterDate else {
                // Der Ankunftstag hilft hier nicht: Er läge später als das Briefdatum, die Frist endete zu spät.
                return Plan(date: nil, isEstimated: false, calculation: "", asksForReceipt: false, needsDay: true)
            }
            if let (end, period, differs) = checkedEnd(start) {
                // Das Briefdatum hat nur die KI gelesen: geschätzt, bis der Nutzer es am Brief bestätigt.
                return Plan(date: end.date, isEstimated: true,
                            calculation: calculationText(startLabel: T("calc.dated"), start: start, amount: period.amount,
                                                         unit: period.unit, end: end, country: country, calendar: calendar),
                            asksForReceipt: false, periodDiffers: differs, wasMoved: end.movedFromWeekend)
            }
        }
        if d.hasPeriod, d.basis == "after_receipt", !countsFromLetter {
            func text(_ label: String, _ start: Date, _ period: QuotePeriod.Period, _ end: End) -> String {
                calculationText(startLabel: label, start: start, amount: period.amount, unit: period.unit, end: end, country: country, calendar: calendar)
            }
            let stated = receivedAt.flatMap { day in checkedEnd(day).map { (day, $0) } }
            guard let letterDate else {
                // Ohne Briefdatum keine Zahl: Ab heute gerechnet läge das Ende oft zu spät.
                guard let (day, (end, period, differs)) = stated else {
                    return Plan(date: nil, isEstimated: false, calculation: "", asksForReceipt: true, needsDay: true)
                }
                // Nur die Angabe des Nutzers trägt das Datum. Es kann der Fundtag sein, deshalb bleibt es offen, bis er es bestätigt.
                return Plan(date: end.date, isEstimated: true, calculation: text(T("calc.received"), day, period, end),
                            asksForReceipt: true, periodDiffers: differs, wasMoved: end.movedFromWeekend, isOwnWord: true)
            }
            // Vor dem Briefdatum kann nichts zugestellt sein: Ab hier gerechnet liegt das Ende nie zu spät.
            if let (end, period, differs) = checkedEnd(letterDate) {
                return Plan(date: end.date, isEstimated: differs, calculation: text(T("calc.dated"), letterDate, period, end),
                            asksForReceipt: true, periodDiffers: differs, wasMoved: end.movedFromWeekend, isSafe: true,
                            stated: stated.map { $0.1.0.date }, statedCalculation: stated.map { text(T("calc.received"), $0.0, $0.1.1, $0.1.0) } ?? "")
            }
        }
        // Ohne Datum und ohne rechenbaren Zeitraum keine Zahl: Das Datum der KI wäre geraten.
        guard d.basis == "fixed_date", let date = Letters.parseDay(d.date) else {
            return Plan(date: nil, isEstimated: false, calculation: "", asksForReceipt: false, noPeriod: true)
        }
        // Festes Datum: gilt nur als sicher, wenn genau dieser Tag im zitierten Satz steht.
        let printed = QuoteDate.contains(date, in: d.quote)
        return Plan(date: date, isEstimated: d.isEstimated || !printed, calculation: printed ? T("calc.fixed") : "",
                    asksForReceipt: false, dateDiffers: !printed)
    }

    static func periodText(amount: Int, unit: String) -> String {
        switch unit {
        case "days": return amount == 1 ? T("period.day") : T("period.days", amount)
        case "weeks": return amount == 1 ? T("period.week") : T("period.weeks", amount)
        case "months": return amount == 1 ? T("period.month") : T("period.months", amount)
        default: return ""
        }
    }

    /// Z. B. „Angekommen 26. Nov. 2026 + 1 Monat = 26. Dez. 2026. Das ist ein Samstag, deshalb gilt Montag, 28. Dez. 2026.“
    /// Der Grund passt zum Tag: Wochenende, Feiertag oder ein Tag, an dem bei österreichischen Ämtern keine Frist endet.
    static func calculationText(startLabel: String, start: Date, amount: Int, unit: String,
                                end: (date: Date, movedFromWeekend: Bool, original: Date), country: String = Letters.country,
                                calendar: Calendar = TextLanguage.calendar) -> String {
        var day = Date.FormatStyle(locale: AppLang.locale).day().month(.abbreviated).year()
        day.timeZone = calendar.timeZone
        day.calendar = calendar
        var weekday = Date.FormatStyle(locale: AppLang.locale).weekday(.wide)
        weekday.timeZone = calendar.timeZone
        weekday.calendar = calendar
        let reached = end.movedFromWeekend ? end.original : end.date
        var text = T("calc.line", startLabel, start.formatted(day), periodText(amount: amount, unit: unit), reached.formatted(day))
        if end.movedFromWeekend {
            let next = end.date.formatted(weekday), nextDay = end.date.formatted(day)
            if isWeekend(end.original, calendar) {
                text += " " + T("calc.moved", end.original.formatted(weekday), next, nextDay)
            } else if Holidays.isHoliday(end.original, country: country, calendar: calendar) {
                text += " " + T("calc.moved.holiday", next, nextDay)
            } else {
                text += " " + T("calc.moved.office", next, nextDay)
            }
        }
        return text
    }
}

/// Der Brief lag bei der Post: Dann zählt meist nicht der Tag, an dem man ihn geholt hat.
/// AT: erster Tag der Abholfrist (§ 17 Abs. 3 ZustG). DE: Tag, an dem der Zettel abgegeben wurde (§ 181 Abs. 1 ZPO).
/// CH: spätestens der siebte Tag nach dem erfolglosen Versuch (Art. 138 Abs. 3 ZPO, Art. 20 Abs. 2bis VwVG).
enum Deposit {
    /// In Deutschland nur bei förmlicher Zustellung; in Österreich und der Schweiz kommt das bei jeder Behörde vor.
    static func asks(country: String, senderKind: String, quote: String) -> Bool {
        let isFormal = QuotePeriod.isFormalDelivery(quote) || ["court", "police"].contains(senderKind)
        switch country {
        case "DE": return isFormal
        case "AT", "CH": return isFormal || DeadlineRules.postalRuleKinds.contains(senderKind)
        default: return false
        }
    }

    /// Deutsche Behörde und „nach Bekanntgabe“: Die Frage kommt erst, wenn jemand einen späteren Tag antippt als den Vorschlag.
    /// Dann war es womöglich ein gelber Umschlag, und es zählt der Tag des Zettels.
    static func asksWhenLater(country: String, senderKind: String, quote: String) -> Bool {
        country == "DE" && DeadlineRules.postalRuleKinds.contains(senderKind) && !asks(country: country, senderKind: senderKind, quote: quote)
    }

    static func text(country: String, isFormal: Bool = true) -> String {
        if country == "DE", !isFormal { return T("deposit.DE.yellow") }
        switch country {
        case "AT": return T("deposit.AT")
        case "CH": return T("deposit.CH")
        default: return T("deposit.DE")
        }
    }
}

/// Was auf der Seite „Wann kam der Brief an?“ gewählt ist. Hier und nicht in der Ansicht, damit es sich prüfen lässt.
struct ArrivalChoice: Equatable {
    enum Answer: String { case open = "", no, yes }

    let country: String
    let senderKind: String
    let quote: String
    /// Üblicher Tag nach der Regel, `nil` ohne Briefdatum. Nur zum Vergleichen, nie vorausgewählt.
    let suggested: Date?
    /// Früher angegebener Tag.
    let known: Date?
    private(set) var picked: Date?
    private(set) var answer = Answer.open
    private var pickedLater = false

    init(country: String, senderKind: String, quote: String, suggested: Date?, known: Date?, answer: Answer = .open) {
        self.country = country
        self.senderKind = senderKind
        self.quote = quote
        self.suggested = suggested
        self.known = known
        self.answer = answer
    }

    private var asksAlways: Bool { Deposit.asks(country: country, senderKind: senderKind, quote: quote) }
    /// Steht die Frage „Lag der Brief bei der Post?“ da?
    var asks: Bool { asksAlways || pickedLater }
    var wasDeposited: Bool { asks && answer == .yes }
    var depositText: String { Deposit.text(country: country, isFormal: asksAlways) }

    /// Nur, was der Nutzer selbst angetippt hat: „Nach deiner Angabe“ darf nie ein Vorschlag der App sein.
    /// Abgeholt: auch den bisherigen Tag nicht übernehmen, der Nutzer tippt den richtigen an.
    var arrived: Date? { picked ?? (wasDeposited ? nil : known) }
    var canTake: Bool { arrived != nil && (!asks || answer != .open) }

    mutating func pick(_ day: Date, calendar: Calendar = TextLanguage.calendar) {
        picked = day
        guard Deposit.asksWhenLater(country: country, senderKind: senderKind, quote: quote) else { return }
        if suggested.map({ calendar.startOfDay(for: day) > calendar.startOfDay(for: $0) }) ?? true { pickedLater = true }
    }

    mutating func reply(_ new: Answer) {
        // „Nein“ lässt den angetippten Tag stehen; mit „Ja“ war es vermutlich der Abholtag, der zählt nicht.
        if new == .yes || answer == .yes { picked = nil }
        answer = new
    }
}

/// Landesweite gesetzliche Feiertage (Stand siehe `DeadlineRules.asOf`). Regionale Feiertage fehlen bewusst.
enum Holidays {
    static func isHoliday(_ date: Date, country: String, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = parts.year, let month = parts.month, let day = parts.day else { return false }
        let fixed: [(Int, Int)]
        var easterOffsets: [Int]
        switch country {
        case "DE":
            fixed = [(1, 1), (5, 1), (10, 3), (12, 25), (12, 26)]
            easterOffsets = [-2, 1, 39, 50] // Karfreitag, Ostermontag, Himmelfahrt, Pfingstmontag
        case "AT":
            fixed = [(1, 1), (1, 6), (5, 1), (8, 15), (10, 26), (11, 1), (12, 8), (12, 25), (12, 26)]
            easterOffsets = [1, 39, 50, 60] // Ostermontag, Himmelfahrt, Pfingstmontag, Fronleichnam
        case "CH":
            fixed = [(8, 1)] // einziger landesweiter Feiertag, alle anderen regeln die Kantone
            easterOffsets = []
        default:
            return false
        }
        if fixed.contains(where: { $0.0 == month && $0.1 == day }) { return true }
        guard !easterOffsets.isEmpty, let easter = easterSunday(year: year, calendar: calendar) else { return false }
        let target = calendar.startOfDay(for: date)
        return easterOffsets.contains { offset in
            calendar.date(byAdding: .day, value: offset, to: easter).map { calendar.isDate($0, inSameDayAs: target) } ?? false
        }
    }

    /// Bei österreichischen Behörden enden Fristen auch am Karfreitag und am 24. Dezember nicht (§ 33 Abs. 2 AVG).
    static func isExtraFreeForAustrianOffices(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        if parts.month == 12, parts.day == 24 { return true }
        guard let year = parts.year, let easter = easterSunday(year: year, calendar: calendar),
              let goodFriday = calendar.date(byAdding: .day, value: -2, to: easter) else { return false }
        return calendar.isDate(goodFriday, inSameDayAs: date)
    }

    /// Ostersonntag nach der gregorianischen Rechnung (Gauß, anonyme Fassung).
    static func easterSunday(year: Int, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let a = year % 19, b = year / 100, c = year % 100
        let d = b / 4, e = b % 4, f = (b + 8) / 25, g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4, k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return calendar.date(from: DateComponents(year: year, month: month, day: day))
    }
}
