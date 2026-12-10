import Foundation

/// GP-0350 (Bündel 9, Punkt 1, Entscheidung Koordinator 10.12.2026): Tagesziel und Schutz-Bremse je Tag mit Datum, wie
/// `Z2RangeHistory` für den Sollbereich. Vergangene Tage werden an IHREM Tagesziel gemessen, nicht am heutigen: ein später
/// angehobenes Ziel, eine gesetzte oder gelöschte Schutz-Bremse ändert keine Wertung eines vergangenen Tages (Zählung
/// `Z2OneCount`, Ringe, Wochenkarte, Monat, Wochenbericht, Abzeichen, Tagesblatt).
///
/// Warum eigener Verlauf: `GoalHistory` hält nur das Grundziel je Änderung, nicht das Tagesziel je Tag (Trainingstage,
/// Wochenbudget, Programm je Wochentag) und nicht die Bremse.
///
/// So wird festgehalten: vor jeder Änderung, die das Tagesziel oder die Bremse eines Tages ändern kann (Plan ändert sich in
/// `PlanStore`, Bremse gesetzt oder gelöscht in `Z2TargetRange.noteBrake`/`clearBrake`), schreibt `freeze` für die
/// `window` Tage vor heute, die noch keinen Eintrag haben, das Tagesziel des BISHERIGEN Plans (beide Schalterstellungen
/// des Sollbereichs) und die bisherige Bremse. Spätere Änderungen überschreiben einen festgehaltenen Tag nie. Tage nach
/// dem letzten festgehaltenen Tag gelten mit dem heutigen Plan (seitdem hat sich nichts geändert).
///
/// Tage ohne Eintrag VOR dem ersten festgehaltenen Tag (vor Einführung dieses Verlaufs oder älter als `window`): frühestes
/// festgehaltenes Tagesziel desselben Wochentags. Die Bremse ist für sie nicht festgehalten, darum behauptet kein Text
/// „zum Schutz angehoben“ (`braked` = false). Ohne jeden Eintrag gilt für vergangene Tage der heutige Plan, ebenfalls
/// ohne Bremse.
///
/// GP-0350c (R4): Je Tag stehen auch die Nährwert-Ziele (Eiweiß, Kohlenhydrate, Fett) da; ein vergangener Tag zeigt
/// die Nährwerte SEINES Tages (`macros`). Ältere Einträge ohne Nährwerte: heutiger Plan wie bisher.
///
/// Nur auf dem iPhone; „Alle Daten löschen“ und die Sicherung erfassen den Schlüssel über `Z2TargetRange.userKeys`.
/// Die Bremse je Tag gehört in die Sicherung (GP-0350c, R5): sie folgt aus Ziel und Untergrenze; ohne sie würde ein
/// eingelesener Tag, dessen Ziel die Bremse angehoben hatte, fälschlich „über“ gewertet. Nicht in der Sicherung ist nur
/// die Liste der Schutztage mit Datum (`Z2OneCount.protectionDaysKey`).
enum Z2DayTargets {
    static let storageKey = "gp.z2.dayTargets"
    /// So viele Tage vor heute hält eine Änderung fest (Woche, Monat, Wochenbericht und Rückblick reichen nicht weiter).
    static let window = 62
    /// So viele Tage bleiben gemerkt (gut ein Jahr); ältere fallen auf das früheste festgehaltene Ziel zurück.
    static let maxDays = 400

    /// Ein festgehaltener Tag.
    struct Entry: Codable, Equatable {
        /// Tagesziel bei Sollbereich-Schalter aus (`GainPlan.targets(on:rangeOn: false)`).
        var off: Double
        /// Tagesziel bei Sollbereich-Schalter an (`GainPlan.targets(on:rangeOn: true)`).
        var on: Double
        /// Die Schutz-Bremse hatte das Ziel angehoben (`Z2TargetRange.brakeRaised`).
        var braked: Bool
        /// GP-0350c (R4): Nährwert-Ziele des Tages bei Schalter aus bzw. an. Optional, damit Einträge aus der Zeit vor
        /// GP-0350c (nur kcal und Bremse) weiter gelesen werden; ohne sie gilt für die Nährwerte der heutige Plan.
        var macrosOff: Macros? = nil
        var macrosOn: Macros? = nil

        func target(rangeOn: Bool) -> Double { rangeOn ? on : off }
        func macros(rangeOn: Bool) -> Macros? { rangeOn ? macrosOn : macrosOff }
    }

    /// Eiweiß, Kohlenhydrate und Fett (g) eines Tages, wie `GainPlan.targets(on:calendar:rangeOn:)` sie an dem Tag gab.
    struct Macros: Codable, Equatable {
        var protein: Double
        var carbs: Double
        var fat: Double

        init(protein: Double, carbs: Double, fat: Double) {
            self.protein = protein
            self.carbs = carbs
            self.fat = fat
        }

        init(_ day: DayMacros) {
            self.init(protein: day.protein, carbs: day.carbs, fat: day.fat)
        }
    }

    /// Woher das Ziel eines Tages kommt.
    enum Lookup: Equatable {
        /// Festgehalten (in einer Lücke: derselbe Wochentag der nächsten festgehaltenen Zeit, dort galt derselbe Plan).
        case stored(Entry)
        /// Vor dem ersten festgehaltenen Tag: frühestes festgehaltenes Ziel; Bremse nicht festgehalten.
        case beforeRecords(Entry)
        /// Heute, später oder seit der letzten Änderung: der heutige Plan und die heutige Bremse.
        case current
        /// Vergangener Tag, nichts festgehalten: heutiger Plan, Bremse nicht festgehalten.
        case unknown
    }

    /// Der geladene Verlauf (einmal je Inhalt dekodiert, `load`).
    struct Book: Equatable {
        var entries: [String: Entry]
        /// Schlüssel (`DayCompleteness.dayKey`, sortierbar) aufsteigend.
        var keys: [String]

        init(entries: [String: Entry]) {
            self.entries = entries
            keys = entries.keys.sorted()
        }

        static let empty = Book(entries: [:])

        func lookup(_ day: Date, today: Date = .now, calendar: Calendar = .current) -> Lookup {
            let start: Date = calendar.startOfDay(for: day)
            guard start < calendar.startOfDay(for: today) else { return .current }
            guard let first = keys.first, let last = keys.last else { return .unknown }
            let key: String = DayCompleteness.dayKey(start, calendar: calendar)
            if let entry = entries[key] { return .stored(entry) }
            if key > last { return .current }
            let next: String = keys.first { $0 > key } ?? first
            guard let entry = sameWeekday(start, from: next, calendar: calendar) ?? entries[next] else { return .current }
            return key < first ? .beforeRecords(entry) : .stored(entry)
        }

        /// Eintrag desselben Wochentags in der Woche ab `nextKey` (Trainingstage und Programm je Wochentag).
        private func sameWeekday(_ start: Date, from nextKey: String, calendar: Calendar) -> Entry? {
            guard let nextDate = Z2DayTargets.date(nextKey, calendar: calendar) else { return nil }
            let days: Int = calendar.dateComponents([.day], from: start, to: nextDate).day ?? 0
            let weeks: Int = max((days + 6) / 7, 0)
            guard let probe = calendar.date(byAdding: .day, value: weeks * 7, to: start) else { return nil }
            return entries[DayCompleteness.dayKey(probe, calendar: calendar)]
        }
    }

    // MARK: Lesen

    /// Dekodiert nur, wenn sich der gespeicherte Inhalt geändert hat (Ringe auf „Heute“ lesen bei jedem Zeichnen).
    private final class Cache: @unchecked Sendable {
        let lock = NSLock()
        var data: Data?
        var book: Book = .empty
    }

    private static let cache = Cache()

    static func load(defaults: UserDefaults = .standard) -> Book {
        guard let data = defaults.data(forKey: storageKey) else { return .empty }
        cache.lock.lock()
        defer { cache.lock.unlock() }
        if cache.data == data { return cache.book }
        let entries: [String: Entry] = (try? JSONDecoder().decode([String: Entry].self, from: data)) ?? [:]
        let book = Book(entries: entries)
        cache.data = data
        cache.book = book
        return book
    }

    /// Tagesziel (kcal) eines Tages für die Zählung: festgehalten, sonst aus dem Plan.
    static func target(on day: Date, plan: GainPlan, book: Book, rangeOn: Bool, today: Date = .now,
                       calendar: Calendar = .current) -> Double {
        switch book.lookup(day, today: today, calendar: calendar) {
        case .stored(let entry), .beforeRecords(let entry): return entry.target(rangeOn: rangeOn)
        case .current, .unknown: return plan.targets(on: day, calendar: calendar, rangeOn: rangeOn).kcal
        }
    }

    /// GP-0350c (R4): Nährwert-Ziele eines vergangenen Tages, wie sie an dem Tag galten. Dieselbe Regel wie `target`
    /// (festgehalten, vor dem ersten festgehaltenen Tag das früheste); nil = heutiger Plan (heute, später, seit der letzten
    /// Änderung, nichts festgehalten oder ein Eintrag ohne Nährwerte von vor GP-0350c).
    static func macros(on day: Date, book: Book, rangeOn: Bool, today: Date = .now,
                       calendar: Calendar = .current) -> Macros? {
        switch book.lookup(day, today: today, calendar: calendar) {
        case .stored(let entry), .beforeRecords(let entry): return entry.macros(rangeOn: rangeOn)
        case .current, .unknown: return nil
        }
    }

    /// Galt an dem Tag die Schutz-Bremse? Nur, was festgehalten ist (sonst false: kein „zum Schutz“ ohne Beleg).
    static func braked(on day: Date, plan: GainPlan?, book: Book, today: Date = .now,
                       defaults: UserDefaults = .standard, calendar: Calendar = .current) -> Bool {
        switch book.lookup(day, today: today, calendar: calendar) {
        case .stored(let entry): return entry.braked
        case .beforeRecords, .unknown: return false
        case .current: return Z2TargetRange.brakeRaised(plan: plan, defaults: defaults)
        }
    }

    // MARK: Festhalten

    /// Von `PlanStore` vor jeder Änderung am Plan: die Tage vor heute behalten das Ziel des bisherigen Plans. Ein neuer
    /// Plan (vorher keiner) und das Löschen des Plans halten nichts fest.
    static func noteChange(old: GainPlan?, new: GainPlan?, now: Date = .now, defaults: UserDefaults = .standard,
                           calendar: Calendar = .current) {
        guard let old, let new, old != new else { return }
        freeze(plan: old, braked: Z2TargetRange.brakeRaised(plan: old, defaults: defaults), now: now, defaults: defaults,
               calendar: calendar)
    }

    /// Vor dem Setzen oder Löschen der Bremse: gespeicherter Plan (`gain.plan`) und bisherige Bremse.
    static func freezeStored(now: Date = .now, defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        let plan: GainPlan? = defaults.data(forKey: "gain.plan").flatMap { try? JSONDecoder().decode(GainPlan.self, from: $0) }
        guard let plan else { return }
        freeze(plan: plan, braked: Z2TargetRange.brakeRaised(plan: plan, defaults: defaults), now: now, defaults: defaults,
               calendar: calendar)
    }

    /// Schreibt für die `window` Tage vor heute ohne Eintrag das Tagesziel von `plan` und `braked`.
    static func freeze(plan: GainPlan, braked: Bool, now: Date = .now, defaults: UserDefaults = .standard,
                       calendar: Calendar = .current) {
        var entries: [String: Entry] = load(defaults: defaults).entries
        let today: Date = calendar.startOfDay(for: now)
        // GP-0350b: Erste Füllung (Verlauf leer, z. B. erste Änderung nach dem Update). Der bisherige Plan galt nur seit
        // seiner letzten Änderung vor heute (`GoalHistory`, heutige Einträge sind diese Änderung) bzw. seit Planstart;
        // ältere Tage bleiben frei. Setzen und Löschen der Bremse ändern immer auch den Plan (P9, Neu berechnen), darum
        // galt in diesem Zeitraum dieselbe Bremse wie bisher; davor wird keine behauptet.
        let firstFill: Bool = entries.isEmpty
        let earliest: Date? = firstFill ? firstFillStart(plan: plan, today: today, defaults: defaults, calendar: calendar) : nil
        var changed: Bool = false
        for back in 1...window {
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { continue }
            if let earliest, day < earliest { break }
            let key: String = DayCompleteness.dayKey(day, calendar: calendar)
            guard entries[key] == nil else { continue }
            let off: DayMacros = plan.targets(on: day, calendar: calendar, rangeOn: false)
            let on: DayMacros = plan.targets(on: day, calendar: calendar, rangeOn: true)
            entries[key] = Entry(off: off.kcal, on: on.kcal, braked: braked, macrosOff: Macros(off), macrosOn: Macros(on))
            changed = true
        }
        guard changed else { return }
        if entries.count > maxDays {
            for key in entries.keys.sorted().prefix(entries.count - maxDays) { entries.removeValue(forKey: key) }
        }
        if let data = try? JSONEncoder().encode(entries) { defaults.set(data, forKey: storageKey) }
    }

    /// Erster Tag, an dem `plan` sicher galt: letzte Zieländerung vor heute oder Planstart, der spätere von beiden.
    static func firstFillStart(plan: GainPlan, today: Date, defaults: UserDefaults = .standard,
                               calendar: Calendar = .current) -> Date {
        let start: Date = calendar.startOfDay(for: plan.startDate)
        let lastChange: Date? = GoalHistory.load(defaults: defaults)
            .map { calendar.startOfDay(for: $0.date) }
            .filter { $0 < today }
            .max()
        guard let lastChange else { return start }
        return max(start, lastChange)
    }

    /// Tagesbeginn aus einem Schlüssel „JJJJ-MM-TT“.
    static func date(_ key: String, calendar: Calendar = .current) -> Date? {
        let parts: [Int] = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}
