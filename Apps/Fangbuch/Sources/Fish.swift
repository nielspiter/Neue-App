import Foundation

/// Feste Liste der Fischarten. Die KI gibt nur diese Kennung zurück; Regeln kommen aus `RulesTables`.
enum FishSpecies: String, CaseIterable, Identifiable, Codable {
    case pike, zander, perch, ruffe, asp, catfish, eel, burbot
    case brown_trout, rainbow_trout, lake_trout, sea_trout, brook_trout, char, grayling, huchen, salmon, whitefish
    case carp, crucian_carp, prussian_carp, tench, bream, white_bream, roach, rudd, chub, ide, dace
    case nase, barbel, vimba, bleak, gudgeon, minnow, bullhead, bitterling, sturgeon
    case other

    var id: String { rawValue }
    var title: String { T("fish.\(rawValue)") }

    /// Häufige Zielfische für den Fragebogen.
    static let targets: [FishSpecies] = [.pike, .zander, .perch, .brown_trout, .rainbow_trout, .carp, .tench, .eel,
                                         .bream, .roach, .catfish, .grayling, .asp, .chub]

    /// Arten zum Auswählen beim Berichtigen (ohne "andere").
    static var selectable: [FishSpecies] { allCases.filter { $0 != .other }.sorted(by: byTitle) }

    /// Alphabetisch in der Sprache der App: „Äsche“ steht bei A, nicht hinter Z.
    static func byTitle(_ a: FishSpecies, _ b: FishSpecies) -> Bool {
        a.title.compare(b.title, options: [.caseInsensitive], range: nil, locale: FangLanguage.locale) == .orderedAscending
    }
}

/// Tag im Jahr, z. B. 15. Februar.
struct MonthDay: Equatable, Comparable {
    let month: Int
    let day: Int

    static func < (a: MonthDay, b: MonthDay) -> Bool { (a.month, a.day) < (b.month, b.day) }

    init(_ day: Int, _ month: Int) {
        self.day = day
        self.month = month
    }

    init(date: Date, calendar: Calendar = RuleCheck.calendar) {
        month = calendar.component(.month, from: date)
        day = calendar.component(.day, from: date)
    }

    var text: String {
        var components = DateComponents()
        // Ein Schaltjahr, sonst hieße der 29. Februar „1. März“.
        components.year = 2000
        components.month = month
        components.day = day
        let calendar = FangLanguage.calendar()
        let date = calendar.date(from: components) ?? .now
        return date.formatted(.dateTime.day().month(.wide).locale(FangLanguage.locale).local(calendar))
    }

    /// Nächstes Datum mit diesem Tag (heute eingeschlossen), um 8 Uhr.
    func next(after now: Date, calendar: Calendar = RuleCheck.calendar) -> Date? {
        var components = DateComponents()
        components.month = month
        components.day = day
        components.hour = 8
        return calendar.nextDate(after: calendar.startOfDay(for: now).addingTimeInterval(-1), matching: components,
                                 matchingPolicy: .nextTime)
    }
}
