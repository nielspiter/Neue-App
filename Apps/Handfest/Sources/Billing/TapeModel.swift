import Foundation

/// Das Maßband als Liste: je Fälligkeitstag eine Haltestelle, dazwischen ein Strich je Tag. Reine Rechnung ohne Oberfläche.
///
/// Die Regeln für echte Daten:
/// - Gleicher Tag: ein Datum, die Einträge stehen untereinander.
/// - Dicht beieinander: Eine Haltestelle ist nie niedriger als ihr Inhalt (`frame(minHeight:)` in `TapeList`); der Abstand
///   dehnt sich, und seine Tagesstriche verteilen sich gleichmäßig. Ein Strich bleibt so immer ein Tag.
/// - Weit auseinander (mehr als `longest` Tage, z. B. 60 Tage Verzug): gestaucht auf eine feste Höhe, ohne Striche, mit „⋯“.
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
    /// Der größte Betrag, der mitzählt; er bekommt den längsten Balken.
    let largest: Int

    /// `pace`: Punkte je Tag, `longest`: so viele Tage am Stück stehen im Maßstab da,
    /// `scale`: ein Betrag, der den Maßstab der Balken mitbestimmt, ohne selbst dazustehen.
    init(_ entries: [Entry], today: Date, pace: CGFloat = 19, longest: Int = 12, scale: Int = 0) {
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
        let counted = entries.filter { !$0.isPlanned }.map(\.cents).max() ?? 0
        largest = max(scale, counted > 0 ? counted : (entries.map(\.cents).max() ?? 0))
    }

    /// Was mitzählt; immer die große Zahl darüber.
    var totalCents: Int {
        let counted = stops.flatMap(\.entries).filter { !$0.isPlanned }
        return counted.reduce(0) { $0 + $1.cents }
    }

    /// Länge des Balkens von 0 bis 1; auch kleine Beträge bleiben sichtbar, ein größerer Entwurf endet am Rand.
    func share(of entry: Entry) -> CGFloat {
        guard largest > 0, entry.cents > 0 else { return 0.04 }
        return min(1, max(0.04, CGFloat(entry.cents) / CGFloat(largest)))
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
    static let pace: CGFloat = 19
    /// Länger wird der Block nicht; darüber hinaus steht „⋯“ statt der Striche.
    static let longest = 9
    /// Betrag, Nummer und Satz brauchen mindestens so viel.
    static let least: CGFloat = 132

    /// Tage nach (positiv) oder vor (negativ) der Fälligkeit.
    let late: Int

    init(due: Date?, paid: Date) { late = due.map { $0.days(to: paid) } ?? 0 }

    var isSqueezed: Bool { late > Self.longest }
    /// Punkte vom Strich des Fälligkeitstags bis zum Zahltag.
    var height: CGFloat { max(Self.least, CGFloat(min(max(late, 0), Self.longest)) * Self.pace) }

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
