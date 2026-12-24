import Foundation

/// Die 16 Bundesländer mit amtlicher Abkürzung.
enum GermanState: String, Codable, CaseIterable, Identifiable, Sendable {
    case BW, BY, BE, BB, HB, HH, HE, MV, NI, NW, RP, SL, SN, ST, SH, TH

    var id: String { rawValue }

    /// Amtlicher Name (Eigenname, wird nicht übersetzt).
    var officialName: String {
        switch self {
        case .BW: return "Baden-Württemberg"
        case .BY: return "Bayern"
        case .BE: return "Berlin"
        case .BB: return "Brandenburg"
        case .HB: return "Bremen"
        case .HH: return "Hamburg"
        case .HE: return "Hessen"
        case .MV: return "Mecklenburg-Vorpommern"
        case .NI: return "Niedersachsen"
        case .NW: return "Nordrhein-Westfalen"
        case .RP: return "Rheinland-Pfalz"
        case .SL: return "Saarland"
        case .SN: return "Sachsen"
        case .ST: return "Sachsen-Anhalt"
        case .SH: return "Schleswig-Holstein"
        case .TH: return "Thüringen"
        }
    }
}

/// Ein gesetzlicher Feiertag. `key` ist der Text-Schlüssel ohne Präfix (Anzeige: `T("holiday.<key>")`).
struct PublicHoliday: Hashable, Sendable {
    var day: CivilDay
    var key: String
}

/// Gesetzliche Feiertage in Deutschland, berechnet (bundesweit und landesweit gültige; nur örtlich geltende
/// wie Mariä Himmelfahrt in Teilen Bayerns oder Fronleichnam in Teilen Sachsens und Thüringens fehlen bewusst).
enum PublicHolidays {
    /// Ostersonntag nach der Gaußschen Osterformel (gregorianisch, anonyme Fassung nach Meeus/Jones/Butcher).
    static func easterSunday(_ year: Int) -> CivilDay {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return CivilDay(year, month, day)
    }

    /// Buß- und Bettag: Mittwoch vor dem 23. November.
    static func repentanceDay(_ year: Int) -> CivilDay {
        let nov22 = CivilDay(year, 11, 22)
        let back = (nov22.isoWeekday - 3 + 7) % 7
        return nov22.adding(days: -back)
    }

    /// Feiertage eines Jahres; mit `state` auch die des Bundeslands. Sortiert nach Datum.
    static func list(year: Int, state: GermanState?) -> [PublicHoliday] {
        let easter = easterSunday(year)
        func e(_ offset: Int, _ key: String) -> PublicHoliday { PublicHoliday(day: easter.adding(days: offset), key: key) }
        func f(_ month: Int, _ day: Int, _ key: String) -> PublicHoliday { PublicHoliday(day: CivilDay(year, month, day), key: key) }

        var result: [PublicHoliday] = [
            f(1, 1, "new_year"),
            e(-2, "good_friday"),
            e(1, "easter_monday"),
            f(5, 1, "labour_day"),
            e(39, "ascension"),
            e(50, "whit_monday"),
            f(10, 3, "unity_day"),
            f(12, 25, "christmas_1"),
            f(12, 26, "christmas_2")
        ]
        if let state {
            if [.BW, .BY, .ST].contains(state) { result.append(f(1, 6, "epiphany")) }
            if [.BE, .MV].contains(state) { result.append(f(3, 8, "womens_day")) }
            // Einmalig: 75. Jahrestag des Volksaufstands (Berliner Feiertagsgesetz, geändert 2024).
            if state == .BE, year == 2028 { result.append(f(6, 17, "uprising_1953")) }
            if state == .BB {
                result.append(e(0, "easter_sunday"))
                result.append(e(49, "whit_sunday"))
            }
            if [.BW, .BY, .HE, .NW, .RP, .SL].contains(state) { result.append(e(60, "corpus_christi")) }
            if state == .SL { result.append(f(8, 15, "assumption")) }
            if state == .TH { result.append(f(9, 20, "childrens_day")) }
            if [.BB, .HB, .HH, .MV, .NI, .SN, .ST, .SH, .TH].contains(state) { result.append(f(10, 31, "reformation")) }
            if [.BW, .BY, .NW, .RP, .SL].contains(state) { result.append(f(11, 1, "all_saints")) }
            if state == .SN { result.append(PublicHoliday(day: repentanceDay(year), key: "repentance")) }
        }
        return result.sorted { $0.day < $1.day }
    }

    static func holiday(on day: CivilDay, state: GermanState?) -> PublicHoliday? {
        list(year: day.year, state: state).first { $0.day == day }
    }
}

/// Schulferien aus der Daten-Datei `Resources/Schulferien.json` (Quelle und Stand stehen in der Datei).
struct SchoolHolidayFile: Codable, Sendable {
    struct Period: Codable, Hashable, Sendable {
        /// Art: winter, spring, easter, whitsun, summer, autumn, christmas, other.
        var kind: String
        var from: String
        var to: String

        var range: DayRange? {
            guard let start = CivilDay(iso: from), let end = CivilDay(iso: to) else { return nil }
            return DayRange(start, end)
        }
    }

    var source: String
    var asOf: String
    var note: String
    var year: Int
    /// Bis zu diesem Tag sind Ferien hinterlegt.
    var coversUntil: String?
    /// Bundesland-Kürzel → Ferienzeiten. Nur belegte Länder stehen drin.
    var states: [String: [Period]]

    enum CodingKeys: String, CodingKey {
        case source, note, year, states
        case asOf = "as_of"
        case coversUntil = "covers_until"
    }

    func periods(for state: GermanState) -> [Period] { states[state.rawValue] ?? [] }

    /// Ab so vielen Tagen werden Ferien geteilt. Einzelne freie Tage und Brückentage bleiben beim normalen Plan.
    static let shortestSplit = 5

    /// Ferienzeiten, die für die Aufteilung in Hälften zählen.
    func ranges(for state: GermanState) -> [DayRange] {
        periods(for: state).compactMap(\.range).filter { $0.count >= Self.shortestSplit }
    }

    /// Ferienzeit an einem Tag, auch kurze.
    func period(on day: CivilDay, state: GermanState) -> Period? {
        periods(for: state).first { $0.range?.contains(day) == true }
    }

    var coveredStates: [GermanState] { GermanState.allCases.filter { states[$0.rawValue]?.isEmpty == false } }

    static func load(bundle: Bundle = .main) -> SchoolHolidayFile? {
        guard let url = bundle.url(forResource: "Schulferien", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(SchoolHolidayFile.self, from: data)
    }
}
