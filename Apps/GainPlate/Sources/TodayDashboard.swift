import Foundation

// Reine Rechnungen für den Kopf von „Heute“ (Vorbild MacroFactor-Übersicht, eigene Umsetzung): Ziele eines Tages,
// „Noch offen“ ohne Minuszahlen, Woche als Balken je Nährwert, Gewohnheiten als 30-Tage-Raster und die anpassbare
// Reihenfolge. Ohne Ansicht, damit die Tests sie festhalten.

/// Ziele eines Tages. Kalorien kommen aus dem Plan (Trainingstage mit Zuschlag). Eiweiß bleibt gleich. Fett bleibt gleich,
/// die Kohlenhydrate bekommen den Zuschlag eines Trainingstags („Kohlenhydrate: der Rest des Tagesziels“, Quellen und Methoden).
struct DayTargets: Equatable {
    var kcal: Double
    var protein: Double
    /// `nil` ohne Plan: dann keine Zeilen für Kohlenhydrate und Fett.
    var carbs: Double?
    var fat: Double?

    static let fallbackKcal = 2500.0
    static let fallbackProtein = 120.0

    static func make(plan: GainPlan?, on day: Date, calendar: Calendar = .current) -> DayTargets {
        guard let plan else { return DayTargets(kcal: fallbackKcal, protein: fallbackProtein, carbs: nil, fat: nil) }
        // Ziele je Tag aus dem Programm (geführt, kooperativ oder manuell), Trainingstag schon eingerechnet.
        let t = plan.targets(on: day, calendar: calendar)
        return DayTargets(kcal: t.kcal, protein: t.protein, carbs: t.carbs, fat: t.fat)
    }
}

/// „Noch offen“ für einen Wert, nie unter null (Vorbild „Keine Überschreitungen“): Über dem Ziel steht „Ziel erreicht“,
/// keine Minuszahl. Mit Schätzungen gilt dieselbe Regel wie auf der Tageskarte: erreicht erst, wenn auch das untere Ende
/// der Spanne reicht; liegt nur die Mitte oder das obere Ende drüber, heißt es „kann erreicht sein“, ohne Restzahl.
enum RemainingValue: Equatable {
    case open(Double)
    case likely
    case reached

    /// `step`: Rundung der Restzahl (1 = nicht runden). Ein Rest unter einem Schritt wird nie zu 0 gerundet.
    static func make(value: Double, target: Double, low: Double? = nil, high: Double? = nil, step: Double = 1) -> RemainingValue {
        guard target > 0 else { return .reached }
        let lower = min(low ?? value, value)
        let upper = max(high ?? value, value)
        if lower >= target { return .reached }
        if upper >= target { return .likely }
        let rest = max(target - value, 0)
        guard step > 1 else { return .open(max(rest.rounded(), 1)) }
        return .open(max((rest / step).rounded() * step, step))
    }
}

/// Woche als sieben Spalten Mo–So (Vorbild MacroFactor „Wöchentliche Ernährung“). Je Tag und Nährwert der Anteil am
/// Tagesziel (0…1). Tage in der Zukunft und Tage ohne Eintrag bleiben leer: ein fehlender Tag ist nie „0 gegessen“ (G-A3).
struct WeekBars: Equatable {
    enum Nutrient: CaseIterable { case kcal, protein, carbs, fat }

    struct Day: Equatable {
        let date: Date
        let isFuture: Bool
        let isSelected: Bool
        let hasEntries: Bool
        let hasEstimates: Bool
        let totals: Nutrients
        let targets: DayTargets

        /// Anteil am Ziel, auf 0…1 begrenzt; `nil` für leere Tage (Zukunft, ohne Eintrag) oder ohne Ziel.
        func fill(_ nutrient: Nutrient) -> Double? {
            guard !isFuture, hasEntries else { return nil }
            let value: Double
            let target: Double?
            switch nutrient {
            case .kcal: value = totals.kcal; target = targets.kcal
            case .protein: value = totals.protein; target = targets.protein
            case .carbs: value = totals.carbs; target = targets.carbs
            case .fat: value = totals.fat; target = targets.fat
            }
            guard let target, target > 0 else { return nil }
            return min(max(value / target, 0), 1)
        }
    }

    let days: [Day]

    /// Montag der Woche, in der `date` liegt (unabhängig vom ersten Wochentag der Region).
    static func monday(of date: Date, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: start) // 1 = Sonntag … 7 = Samstag
        let sinceMonday = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -sinceMonday, to: start) ?? start
    }

    static func make(meals: [Meal], plan: GainPlan?, selected: Date, now: Date = .now, calendar: Calendar = .current) -> WeekBars {
        let monday = monday(of: selected, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        let days: [Day] = (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: monday) else { return nil }
            let dayMeals = meals.on(date, calendar: calendar)
            return Day(date: date, isFuture: date > today,
                       isSelected: calendar.isDate(date, inSameDayAs: selected),
                       hasEntries: !dayMeals.isEmpty, hasEstimates: dayMeals.hasEstimates,
                       totals: dayMeals.totals, targets: DayTargets.make(plan: plan, on: date, calendar: calendar))
        }
        return WeekBars(days: days)
    }
}

/// Gewohnheiten (Vorbild MacroFactor „Wiegen“ und „Ernährungstagebuch“): 30 Tage als Raster und „x/7 diese Woche“.
/// Ohne Serie und ohne Lücken-Warnung: ein leerer Tag ist nur ein leeres Feld.
enum HabitGrid {
    static let days = 30

    /// `days` Felder, ältester Tag zuerst, heute zuletzt: an welchem Tag gibt es mindestens einen Eintrag?
    static func filled(dates: [Date], count: Int = days, now: Date = .now, calendar: Calendar = .current) -> [Bool] {
        let set = dayKeys(dates, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        return (0..<count).reversed().map { back in
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { return false }
            return set.contains(DayCompleteness.dayKey(day, calendar: calendar))
        }
    }

    /// Tage dieser Woche (Montag bis heute) mit mindestens einem Eintrag, höchstens 7.
    static func thisWeek(dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Int {
        let set = dayKeys(dates, calendar: calendar)
        let monday = WeekBars.monday(of: now, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        var count = 0
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: monday), day <= today else { break }
            if set.contains(DayCompleteness.dayKey(day, calendar: calendar)) { count += 1 }
        }
        return count
    }

    private static func dayKeys(_ dates: [Date], calendar: Calendar) -> Set<String> {
        Set(dates.map { DayCompleteness.dayKey($0, calendar: calendar) })
    }
}

/// „Übersicht anpassen“: welche Teile von „Heute“ in welcher Reihenfolge erscheinen und welche Seiten der Kopf hat.
/// Liegt nur auf dem iPhone (`@AppStorage`, als JSON-Text).
struct TodayLayout: Codable, Equatable {
    static let storageKey = "gain.todayLayout"

    enum Section: String, Codable, CaseIterable, Identifiable {
        case header, nextStep, frequent, weekPlan, habits
        var id: String { rawValue }

        var title: String { T("layout.section.\(rawValue)") }
        var symbol: String {
            switch self {
            case .header: return "rectangle.stack"
            case .nextStep: return "fork.knife"
            case .frequent: return "clock.arrow.circlepath"
            case .weekPlan: return "cart"
            case .habits: return "square.grid.3x3"
            }
        }
    }

    enum Page: String, Codable, CaseIterable, Identifiable {
        case today, week, balance
        var id: String { rawValue }
        var title: String { T("layout.page.\(rawValue)") }
    }

    struct Entry: Codable, Equatable {
        var section: Section
        var visible: Bool
    }

    var entries: [Entry]
    var hiddenPages: [Page]

    static let standard = TodayLayout(entries: Section.allCases.map { Entry(section: $0, visible: true) }, hiddenPages: [])

    /// Ältere oder kaputte Angaben: fehlende Teile hinten anhängen (sichtbar), doppelte entfernen.
    func normalized() -> TodayLayout {
        var seen = Set<Section>()
        var result = entries.filter { seen.insert($0.section).inserted }
        for section in Section.allCases where !seen.contains(section) {
            result.append(Entry(section: section, visible: true))
        }
        var pages = Set<Page>()
        return TodayLayout(entries: result, hiddenPages: hiddenPages.filter { pages.insert($0).inserted })
    }

    /// Aus dem gespeicherten Text; leer oder unlesbar ergibt die Standard-Übersicht.
    static func decode(_ raw: String) -> TodayLayout {
        guard let data = raw.data(using: .utf8), !data.isEmpty,
              let layout = try? JSONDecoder().decode(TodayLayout.self, from: data) else { return .standard }
        return layout.normalized()
    }

    var encoded: String {
        guard let data = try? JSONEncoder().encode(self) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }

    func isVisible(_ section: Section) -> Bool { entries.first { $0.section == section }?.visible ?? true }

    mutating func setVisible(_ section: Section, _ visible: Bool) {
        guard let index = entries.firstIndex(where: { $0.section == section }) else { return }
        entries[index].visible = visible
    }

    mutating func move(fromOffsets: IndexSet, toOffset: Int) {
        // Wie `Array.move(fromOffsets:toOffset:)`, ohne SwiftUI, damit es auch in den Tests läuft.
        let moving = fromOffsets.sorted().compactMap { entries.indices.contains($0) ? entries[$0] : nil }
        let before = fromOffsets.filter { $0 < toOffset }.count
        var rest = entries
        for index in fromOffsets.sorted(by: >) where rest.indices.contains(index) { rest.remove(at: index) }
        let insertAt = min(max(toOffset - before, 0), rest.count)
        rest.insert(contentsOf: moving, at: insertAt)
        entries = rest
    }

    func isPageShown(_ page: Page) -> Bool { !hiddenPages.contains(page) }

    mutating func setPage(_ page: Page, shown: Bool) {
        hiddenPages.removeAll { $0 == page }
        if !shown { hiddenPages.append(page) }
    }

    /// Seiten im Kopf in fester Reihenfolge; die Bilanz nur, wenn der Schutz sie erlaubt.
    func pages(plan: GainPlan?) -> [Page] {
        Page.allCases.filter { page in
            guard isPageShown(page) else { return false }
            return page != .balance || Protection.showsBalancePage(plan: plan)
        }
    }
}
