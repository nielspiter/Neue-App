import Foundation

/// Anzeige von Tagen, Uhrzeiten und Beträgen in der Sprache der App.
enum Fmt {
    private static func formatter(_ template: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = LanguageSettings.locale
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter
    }

    /// „Mi., 16. Dez. 2026“
    static func day(_ day: CivilDay) -> String { formatter("EEEdMMMyyyy").string(from: day.date()) }
    /// „Mi., 16. Dez.“
    static func dayShort(_ day: CivilDay) -> String { formatter("EEEdMMM").string(from: day.date()) }
    /// „16.12.“ bzw. „12/16“
    static func dayNumeric(_ day: CivilDay) -> String { formatter("dM").string(from: day.date()) }
    /// „Mi“
    static func weekdayShort(_ day: CivilDay) -> String { formatter("EEEEE").string(from: day.date()) }
    /// „Mittwoch“
    static func weekday(_ day: CivilDay) -> String { formatter("EEEE").string(from: day.date()) }
    /// „Dezember 2026“
    static func monthYear(_ day: CivilDay) -> String { formatter("MMMMyyyy").string(from: day.date()) }

    /// „16:30“ bzw. „4:30 PM“
    static func time(_ minutes: Int) -> String {
        formatter("jmm").string(from: CivilDay(2000, 1, 1).date(minutes: minutes))
    }

    static func dateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = LanguageSettings.locale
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

    /// „Jana schuldet dir 43,15 €“ / „Du schuldest Jana …“ / „Ausgeglichen“
    static func balance(_ balance: ExpenseBalance, names: (ParentRole) -> String) -> String {
        switch balance.debtor {
        case .other: return T("balance.otherOwes", names(.other), Money2.format(balance.cents))
        case .me: return T("balance.iOwe", names(.other), Money2.format(-balance.cents))
        case nil: return T("balance.even")
        }
    }
}
