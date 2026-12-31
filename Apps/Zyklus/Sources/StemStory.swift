import Foundation
import PhotoCore

/// Neue Gestaltung zweier Zustände auf „Heute“ (`LookVariant.bold`): Der Stiel ist zugleich Bild und Liste. Oben steht, was
/// gerade gilt, darunter, was eingetragen ist. Hier nur die Auswahl der Worte, ohne Oberfläche (getestet).
struct StemStory: Equatable, Sendable {
    enum Sign: String, Sendable { case paused, today, entry, estimated, period }

    struct Row: Equatable, Identifiable, Sendable {
        var sign: Sign
        var title: String
        var detail: String
        var id: String { sign.rawValue }
    }

    var title: String
    var text: String?
    /// Von oben (jetzt) nach unten (früher).
    var rows: [Row]
    /// Zwischen den Zeichen ist nichts bekannt: Der Stiel ist gepunktet.
    var isBroken: Bool

    /// So lange nach dem Eintrag ist der Rat zum Test die Überschrift, danach steht er im Text.
    static let freshDays = 14

    /// Vorausschau pausiert, meist nach einem positiven Schwangerschaftstest.
    static func paused(today: Date, test: Date?, period: Date?) -> StemStory {
        let isFresh: Bool = test.map { CycleMath.days(from: $0, to: today) <= freshDays } ?? false
        var past: [(day: Date, row: Row)] = []
        if let test {
            let detail = T("stem.entered", NoBreak.all(test.dayMonthLong))
            past.append((day: test, row: Row(sign: .entry, title: T("sym.testPositive").sentenceStart, detail: detail)))
        }
        if let period { past.append((day: period, row: periodRow(period))) }
        past.sort { $0.day > $1.day }
        let now: [Row] = [Row(sign: .paused, title: T("pause.none"), detail: T("pause.none.d")),
                          Row(sign: .today, title: T("today.title"), detail: T("pause.log"))]
        // Ohne eingetragenen Test behauptet die App keinen.
        let reminder: String? = isFresh || test == nil ? nil : T("pause.remind")
        return StemStory(title: isFresh ? T("pause.title") : T("paused.title"), text: reminder,
                         rows: now + past.map { $0.row }, isBroken: false)
    }

    /// Lange überfällig: Vielleicht fehlt ein Eintrag. nil, solange es dafür zu früh ist.
    static func overdue(_ f: Forecast, period: Date?) -> StemStory? {
        guard let period, let day = f.cycleDay, let dates = StartSpan.dates(f) else { return nil }
        guard f.periodDay == nil, !f.awaitsPeriod, day > StartSpan.make(f).last else { return nil }
        guard f.mayMissEntry || f.suggestsDoctor else { return nil }
        let when: String = NoBreak.all(DayRange.text(dates))
        let rows: [Row] = [Row(sign: .today, title: T("today.title"), detail: T("today.cycleDay", day)),
                           Row(sign: .estimated, title: T("late.window"), detail: T("late.window.d", when)),
                           periodRow(period)]
        if f.suggestsDoctor {
            return StemStory(title: T("late.doctor.title"), text: T("today.late.doctor"), rows: rows, isBroken: true)
        }
        let text: String = T("late.since", day) + " " + T("phase.late.d")
        return StemStory(title: T("late.title"), text: text, rows: rows, isBroken: true)
    }

    private static func periodRow(_ start: Date) -> Row {
        Row(sign: .period, title: T("stem.last"), detail: T("plant.from", NoBreak.all(start.dayMonthLong)))
    }

    /// Letzter Tag mit positivem Test.
    static func lastTest(_ values: [DayValue]) -> Date? {
        values.filter { $0.symptoms.contains(.testPositive) }.map(\.day).max()
    }
}
