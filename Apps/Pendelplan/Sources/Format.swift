import Foundation

/// Anzeige von Tagen, Uhrzeiten und Beträgen in der Sprache der App.
enum Fmt {
    private static func formatter(_ template: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = LanguageSettings.locale
        formatter.calendar = CivilDay.calendar
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter
    }

    /// Hält Tag und Monat in einer Zeile: feste Leerzeichen neben jeder Zahl, außer nach einem Komma.
    static func glued(_ text: String) -> String {
        var result = ""
        let characters = Array(text)
        for (index, character) in characters.enumerated() {
            guard character == " ", index > 0, index + 1 < characters.count, characters[index - 1] != "," else {
                result.append(character)
                continue
            }
            let before = characters[index - 1].isNumber
                || (characters[index - 1] == "." && index > 1 && characters[index - 2].isNumber)
            result.append(before || characters[index + 1].isNumber ? "\u{00A0}" : character)
        }
        return result
    }

    /// „Mi., 16. Dez. 2026“
    static func day(_ day: CivilDay) -> String { glued(formatter("EEEdMMMyyyy").string(from: day.date())) }
    /// „Mi., 16. Dez.“
    static func dayShort(_ day: CivilDay) -> String { glued(formatter("EEEdMMM").string(from: day.date())) }
    /// „Mi“
    static func weekdayShort(_ day: CivilDay) -> String { formatter("EEEEEE").string(from: day.date()) }
    /// „Mittwoch“
    static func weekday(_ day: CivilDay) -> String { formatter("EEEE").string(from: day.date()) }
    /// „Dezember 2026“
    static func monthYear(_ day: CivilDay) -> String { formatter("MMMMyyyy").string(from: day.date()) }

    /// „16:30“ bzw. „4:30 PM“
    static func time(_ minutes: Int) -> String {
        glued(formatter("jmm").string(from: CivilDay(2000, 1, 1).date(minutes: minutes)))
    }

    /// „16. Dez.“
    static func dayMonth(_ day: CivilDay) -> String { glued(formatter("dMMM").string(from: day.date())) }
    /// „Dez.“
    static func monthShort(_ day: CivilDay) -> String { formatter("MMM").string(from: day.date()) }
    /// „März“, wie es allein steht.
    static func monthName(_ day: CivilDay) -> String { formatter("LLLL").string(from: day.date()) }
    /// „Dienstag, 9. März“
    static func dayLong(_ day: CivilDay) -> String { glued(formatter("EEEEdMMMM").string(from: day.date())) }
    /// „14.12.2026“
    static func dayFull(_ day: CivilDay) -> String { formatter("ddMMyyyy").string(from: day.date()) }
    /// „1.–31. Dez.“
    static func range(_ range: DayRange) -> String {
        let formatter = DateIntervalFormatter()
        formatter.locale = LanguageSettings.locale
        formatter.calendar = CivilDay.calendar
        formatter.dateTemplate = range.start.year == range.end.year ? "dMMM" : "dMMMyyyy"
        return glued(formatter.string(from: range.start.date(), to: range.end.date()))
    }
    /// „1.–28. Februar 2027“
    static func rangeLong(_ range: DayRange) -> String {
        let formatter = DateIntervalFormatter()
        formatter.locale = LanguageSettings.locale
        formatter.calendar = CivilDay.calendar
        formatter.dateTemplate = "dMMMMyyyy"
        return glued(formatter.string(from: range.start.date(), to: range.end.date()))
    }
    /// Ein Tag oder „19.–20. Dez.“
    static func days(_ range: DayRange) -> String { range.count == 1 ? day(range.start) : self.range(range) }
    /// „Sa., 20. März“ oder „19.–21. März“: ohne Jahr, für Sätze über die nächste Zeit.
    static func daysBrief(_ range: DayRange) -> String { range.count == 1 ? dayShort(range.start) : self.range(range) }
    /// „14. Dez.“ für einen Zeitpunkt.
    static func date(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = LanguageSettings.locale
        formatter.calendar = CivilDay.calendar
        formatter.setLocalizedDateFormatFromTemplate("dMMM")
        return glued(formatter.string(from: date))
    }
    /// Ein Wert, der nie umbricht: „50 zu 50“.
    static func unbroken(_ text: String) -> String { text.replacingOccurrences(of: " ", with: "\u{00A0}") }
    /// „48 %“ mit schmalem festem Leerzeichen.
    static func percent(_ value: Int) -> String { "\(value)\u{202F}%" }
    /// Prüfsumme kurz und lesbar: „7F3A 91C2 0D4E“.
    static func checksumShort(_ hex: String) -> String {
        let head = Array(hex.uppercased().prefix(12))
        return stride(from: 0, to: head.count, by: 4).map { String(head[$0..<min($0 + 4, head.count)]) }.joined(separator: " ")
    }

    static func dateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = LanguageSettings.locale
        formatter.calendar = CivilDay.calendar
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    static func outcome(_ note: HandoverNote) -> String {
        switch note.outcome {
        case .onTime: return T("outcome.onTime")
        case .late: return note.minutesLate > 0 ? T("outcome.lateBy", "\(note.minutesLate)") : T("outcome.late")
        case .missed: return T("outcome.missed")
        }
    }

    /// „Leo und Mia“
    static func list(_ names: [String]) -> String {
        let formatter = ListFormatter()
        formatter.locale = LanguageSettings.locale
        return formatter.string(from: names) ?? names.joined(separator: ", ")
    }

    /// „Drei“ am Satzanfang; ab 13 als Ziffern.
    static func countWord(_ count: Int) -> String {
        guard (2...12).contains(count) else { return "\(count)" }
        let formatter = NumberFormatter()
        formatter.locale = LanguageSettings.locale
        formatter.numberStyle = .spellOut
        return capitalized(formatter.string(from: NSNumber(value: count)) ?? "\(count)")
    }

    /// Erster Buchstabe groß.
    static func capitalized(_ text: String) -> String { text.prefix(1).uppercased() + text.dropFirst() }

    /// Setzt einen Punkt, ohne ihn nach einer Abkürzung zu verdoppeln („16. Dez.“).
    static func sentence(_ text: String) -> String { text.hasSuffix(".") ? text : text + "." }

    /// „Offen: 43,15 € von Jana an Marie“ / „Ausgeglichen“. Für den Bericht, darum ohne „du“.
    static func balance(_ balance: ExpenseBalance, names: ParentNames) -> String {
        switch balance.debtor {
        case .other: return T("report.balance", Money2.format(balance.cents), names(.other), names(.me))
        case .me: return T("report.balance", Money2.format(-balance.cents), names(.me), names(.other))
        case nil: return T("balance.even")
        }
    }
}
