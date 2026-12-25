import Foundation

/// Das Maßband als Liste: je Fälligkeitstag eine Haltestelle, dazwischen ein Strich je Tag. Reine Rechnung ohne Oberfläche.
///
/// Die Regeln für echte Daten:
/// - Gleicher Tag: ein Datum, die Einträge stehen untereinander.
/// - Ein Tag ist je Leiste immer gleich hoch (`pace`), und nur dann stehen Striche da.
/// - Dicht beieinander: Eine Haltestelle ist nie niedriger als ihr Inhalt (`frame(minHeight:)` in `TapeList`). Braucht er
///   mehr Platz als seine Tage, bleibt das ganze Stück glatt; ein Strich mit falschem Abstand stünde für nichts.
/// - Weit auseinander (mehr als `longest` Tage, z. B. 60 Tage Verzug): auf eine feste Höhe gestaucht und sichtbar unterbrochen.
struct TapeModel: Equatable {
    struct Entry: Identifiable, Equatable {
        var id: UUID
        var due: Date?
        var cents: Int
        /// Noch nicht gesendet: gestrichelt, nie überfällig, zählt nicht mit.
        var isPlanned = false
    }

    struct Stop: Identifiable, Equatable {
        /// Tage ab heute (negativ = vorbei, 0 = Heute).
        let day: Int
        let entries: [Entry]
        /// Tage bis zur nächsten Haltestelle; `nil` bei der letzten.
        let daysToNext: Int?
        let isSqueezed: Bool
        /// So hoch ist das Stück mindestens; braucht der Inhalt mehr, wächst es.
        let minHeight: CGFloat
        var id: Int { day }
        var isToday: Bool { day == 0 }
        var isLate: Bool { day < 0 }
    }

    /// Unter „Heute“ bleibt mindestens so viel Platz, dass die Kapsel kein Datum berührt.
    static let clearance: CGFloat = 40

    let stops: [Stop]
    /// Punkte je Tag.
    let pace: CGFloat

    /// `pace`: Punkte je Tag, `longest`: so viele Tage am Stück stehen im Maßstab da.
    init(_ entries: [Entry], today: Date, pace: CGFloat = 16, longest: Int = 12) {
        self.pace = pace
        var byDay: [Int: [Entry]] = [0: []]
        for entry in entries {
            // Ohne Datum (nur bei alten Daten) zählt der Eintrag zu heute; ein Entwurf ist nie überfällig.
            var day = entry.due.map { today.days(to: $0) } ?? 0
            if entry.isPlanned { day = max(0, day) }
            byDay[day, default: []].append(entry)
        }
        let days = byDay.keys.sorted()
        stops = days.enumerated().map { index, day in
            let gap = index + 1 < days.count ? days[index + 1] - day : nil
            let isSqueezed = (gap ?? 0) > longest
            var height: CGFloat = 0
            if let gap { height = CGFloat(isSqueezed ? longest / 2 : gap) * pace }
            if day == 0 { height = max(height, Self.clearance) }
            return Stop(day: day, entries: byDay[day] ?? [], daysToNext: gap, isSqueezed: isSqueezed, minHeight: height)
        }
    }

    /// Die Tage, die auf einem Stück einen Strich bekommen: alle zwischen den beiden Enden, wenn es genau im Maß liegt, sonst keiner.
    static func tickedDays(height: CGFloat, days: Int?, pace: CGFloat) -> [Int] {
        guard let days, days > 1, abs(height - CGFloat(days) * pace) < 1 else { return [] }
        return Array(1..<days)
    }

    /// Was mitzählt; immer die große Zahl darüber.
    var totalCents: Int {
        let counted = stops.flatMap(\.entries).filter { !$0.isPlanned }
        return counted.reduce(0) { $0 + $1.cents }
    }

    /// Die am längsten überfällige Rechnung: Nur ihr Knopf ist schwarz.
    var oldestLate: UUID? { stops.first(where: \.isLate)?.entries.first?.id }

    /// „heute fällig“, „in 4 Tagen fällig“ oder „9 Tage über Ziel“.
    static func dueText(_ days: Int) -> String {
        switch days {
        case ..<(-1): T("start.overdueDays", -days)
        case -1: T("start.overdueOne")
        case 0: T("tape.due.today")
        case 1: T("tape.due.tomorrow")
        default: T("tape.due.days", days)
        }
    }
}

/// Der bezahlte Zeitraum auf der Seite „… hat bezahlt.“: vom Fälligkeitstag bis zum Zahltag.
struct PaidSpan: Equatable {
    static let pace: CGFloat = 17
    /// Länger wird der Block nicht; darüber hinaus bleibt sein Band glatt.
    static let longest = 9
    /// Betrag, Nummer und Satz brauchen mindestens so viel.
    static let least: CGFloat = 132
    /// So weit reicht der Block über den Fälligkeitstag hinaus und unter den Zahltag.
    static let above: CGFloat = 24
    static let below: CGFloat = 28

    /// Tage nach (positiv) oder vor (negativ) der Fälligkeit.
    let late: Int

    init(due: Date?, paid: Date) { late = due.map { $0.days(to: paid) } ?? 0 }

    var isSqueezed: Bool { late > Self.longest }
    /// Punkte vom Strich des Fälligkeitstags bis zum Zahltag.
    var height: CGFloat { max(Self.least, CGFloat(min(max(late, 0), Self.longest)) * Self.pace) }
    /// Nur im Maß stehen Tagesstriche am Block.
    var tickedDays: [Int] { TapeModel.tickedDays(height: height, days: max(late, 0), pace: Self.pace) }

    var text: String {
        switch late {
        case 0: T("paid.onTime")
        case 1: T("paid.late.one")
        case -1: T("paid.early.one")
        case 2...: T("paid.late.days", late)
        default: T("paid.early.days", -late)
        }
    }
}
