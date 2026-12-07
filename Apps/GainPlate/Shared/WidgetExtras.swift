import Foundation
import PhotoCoreShared

/// Zusätze für die einstellbaren Widgets (Zeile 186 des Abgleichs): Schutz-Merker und die letzten sieben Tage.
/// Liegt wie die Tageswerte nur in der App-Gruppe auf dem iPhone. Ältere Ablagen ohne diese Schlüssel lesen sich
/// als „kein Schutz, keine Woche“; nichts stürzt ab. Diese Datei gehört zu App und Widget.
extension GainWidget {
    /// Zweites Widget „Foto“ (öffnet gleich die Kamera).
    static let photoKind = "GainPlatePhoto"

    enum ExtraKey {
        /// 1 = Schutzfall (niedriger BMI oder Essstörung): Widgets zeigen nur, was gegessen ist.
        static let calm = "gain.widget.calm"
        /// Letzte sieben Tage als JSON (`[GainWidgetDay]`).
        static let week = "gain.widget.week"
        /// 1 = zahlenarm oder Schutzfall (V3): Startbildschirm ohne Kalorien und Gewicht, nur „Eintragen“.
        static let numberFree = "gain.widget.numberFree"
        /// 1 = Sperrbildschirm mit Zahlen (nur nach Wahl, V4). Fehlt der Merker: ohne Zahlen.
        static let lockNumbers = "gain.widget.lockNumbers"
        /// Zahl der heutigen Mahlzeiten und ihr Tag, für Antworten ohne Zahlen („drei Mahlzeiten eingetragen“).
        static let mealCount = "gain.widget.mealCount"
        static let mealCountDay = "gain.widget.mealCountDay"
    }

    /// Adressen, die ein Tipp aufs Widget öffnet. Die App fängt sie in `RootView` ab.
    enum Link {
        static let scheme = "gainplate"
        static let scan = URL(string: "gainplate://scan")!
        static let today = URL(string: "gainplate://today")!
    }

    /// Schutzfall ablegen. Bewusst getrennt von `GainWidgetValues.write`, damit das Schreiben der Tageswerte den
    /// Merker nie zurücksetzt.
    static func writeCalm(_ calm: Bool, to store: SharedSnapshot) {
        store.update { s in s.set(Int(calm ? 1 : 0), for: ExtraKey.calm) }
    }

    /// Fehlt der Merker (ältere Ablage), gilt: kein Schutzfall. Die App schreibt ihn bei jedem Start neu.
    static func readCalm(from store: SharedSnapshot) -> Bool {
        (store.int(ExtraKey.calm) ?? 0) == 1
    }

    /// Schutzprüfung für Widgets (F5): zahlenarm und Sperrbildschirm-Zahlen. Die App schreibt beides bei jedem Wechsel.
    static func writeNumbers(numberFree: Bool, lockNumbers: Bool, to store: SharedSnapshot) {
        store.update { s in
            s.set(Int(numberFree ? 1 : 0), for: ExtraKey.numberFree)
            s.set(Int(lockNumbers ? 1 : 0), for: ExtraKey.lockNumbers)
        }
    }

    /// Zeigt das Widget keine Zahlen? Zahlenarm und Schutzfall überall; der Sperrbildschirm nur nach Wahl (V3, V4).
    /// Gemeinsam für Widget und Tests, damit beide dieselbe Regel nehmen.
    /// `standByLike`: StandBy oder gedimmte Anzeige (GP-0162), dort behandelt das Widget Zahlen wie der Sperrbildschirm.
    static func hidesNumbers(numberFree: Bool, lockNumbers: Bool, isLockScreen: Bool, standByLike: Bool = false) -> Bool {
        numberFree || ((isLockScreen || standByLike) && !lockNumbers)
    }

    /// Kann das Widget bei gesperrtem iPhone mitlesbar sein (StandBy, Ladeansicht)? WidgetKit sagt das nicht direkt.
    /// Verlässlich erkennbar sind nur zwei Zeichen: gedimmte Anzeige (`isLuminanceReduced`, StandBy bei Nacht und
    /// Always-on) und fehlender Widget-Hintergrund (`showsWidgetContainerBackground == false`, so zeigt StandBy
    /// Widgets). StandBy bei Tag mit Hintergrund lässt sich nicht sicher erkennen. Im Zweifel gilt „ausblenden“.
    static func isStandByLike(luminanceReduced: Bool, showsContainerBackground: Bool) -> Bool {
        luminanceReduced || !showsContainerBackground
    }

    /// Mahlzeitnamen („Nochmal: …“) zeigt das Widget in StandBy-ähnlicher Anzeige nie, unabhängig von der Zahlen-Wahl.
    /// GP-0163: Im Schutzfall und in der zahlenarmen Ansicht (`numberFree`) zeigt kein Widget einen Mahlzeitnamen.
    static func showsMealName(standByLike: Bool, numberFree: Bool = false) -> Bool { !standByLike && !numberFree }

    /// GP-0163: Gläserzahl am Knopf „+1 Glas“ nur ohne Schutzfall und ohne zahlenarme Ansicht. Der Knopf selbst bleibt.
    static func showsGlassCount(numberFree: Bool) -> Bool { !numberFree }

    /// Fehlt der Merker (ältere Ablage), gilt: Zahlen auf dem Startbildschirm wie bisher.
    static func readNumberFree(from store: SharedSnapshot) -> Bool {
        (store.int(ExtraKey.numberFree) ?? 0) == 1
    }

    /// Fehlt der Merker, gilt die Werkseinstellung: Sperrbildschirm ohne Zahlen.
    static func readLockNumbers(from store: SharedSnapshot) -> Bool {
        (store.int(ExtraKey.lockNumbers) ?? 0) == 1
    }

    static func writeTodayMealCount(_ count: Int, to store: SharedSnapshot, now: Date = Date()) {
        store.update { s in
            s.set(Int(count), for: ExtraKey.mealCount)
            s.set(Optional(now), for: ExtraKey.mealCountDay)
        }
    }

    /// Heutige Mahlzeiten; eine Ablage von gestern zählt als 0.
    static func readTodayMealCount(from store: SharedSnapshot, now: Date = Date(), calendar: Calendar = .current) -> Int {
        guard let day = store.date(ExtraKey.mealCountDay), calendar.isDate(day, inSameDayAs: now) else { return 0 }
        return store.int(ExtraKey.mealCount) ?? 0
    }

    static func writeWeek(_ days: [GainWidgetDay], to store: SharedSnapshot) {
        let json = (try? JSONEncoder().encode(days)).flatMap { String(data: $0, encoding: .utf8) }
        store.update { s in s.set(json, for: ExtraKey.week) }
    }

    /// Die letzten sieben Kalendertage bis heute, ältester zuerst. Tage ohne Ablage bleiben leer (`kcal` 0,
    /// `logged` false). Kaputte oder fehlende Ablage ergibt sieben leere Tage.
    static func readWeek(from store: SharedSnapshot, now: Date = Date(), calendar: Calendar = .current) -> [GainWidgetDay] {
        let stored: [GainWidgetDay] = store.string(ExtraKey.week)
            .flatMap { $0.data(using: .utf8) }
            .flatMap { try? JSONDecoder().decode([GainWidgetDay].self, from: $0) } ?? []
        return GainWidgetDay.lastSeven(from: stored, now: now, calendar: calendar)
    }

    /// Nach „Alle Daten löschen“.
    static func clearExtras(_ store: SharedSnapshot) {
        store.update { s in
            s.set(Int?.none, for: ExtraKey.calm)
            s.set(String?.none, for: ExtraKey.week)
            s.set(Int?.none, for: ExtraKey.numberFree)
            s.set(Int?.none, for: ExtraKey.lockNumbers)
            s.set(Int?.none, for: ExtraKey.mealCount)
            s.set(Date?.none, for: ExtraKey.mealCountDay)
        }
    }
}

/// Ein Tag fürs Wochen-Widget: gegessen (Mitte und Spanne) und das Ziel dieses Tages.
struct GainWidgetDay: Codable, Equatable {
    var day: Date
    var kcal: Double
    var low: Double
    var high: Double
    var target: Double
    var logged: Bool

    init(day: Date, kcal: Double, low: Double, high: Double, target: Double, logged: Bool) {
        self.day = day
        self.kcal = kcal
        self.low = low
        self.high = high
        self.target = target
        self.logged = logged
    }

    private enum CodingKeys: String, CodingKey { case day, kcal, low, high, target, logged }

    /// Fehlende Felder (spätere Erweiterungen, ältere Ablagen) mit sicheren Werten füllen.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        day = try c.decode(Date.self, forKey: .day)
        kcal = try c.decodeIfPresent(Double.self, forKey: .kcal) ?? 0
        low = try c.decodeIfPresent(Double.self, forKey: .low) ?? kcal
        high = try c.decodeIfPresent(Double.self, forKey: .high) ?? kcal
        target = try c.decodeIfPresent(Double.self, forKey: .target) ?? 0
        logged = try c.decodeIfPresent(Bool.self, forKey: .logged) ?? (kcal > 0)
    }

    var hasRange: Bool { high > low }

    /// Sieben Kalendertage bis `now`, aus den abgelegten Tagen zusammengesetzt (ein Tag nach Mitternacht rückt nach).
    static func lastSeven(from stored: [GainWidgetDay], now: Date, calendar: Calendar) -> [GainWidgetDay] {
        let today = calendar.startOfDay(for: now)
        return (0..<7).reversed().compactMap { offset -> GainWidgetDay? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            if let hit = stored.first(where: { calendar.isDate($0.day, inSameDayAs: day) }) { return hit }
            return GainWidgetDay(day: day, kcal: 0, low: 0, high: 0, target: 0, logged: false)
        }
    }

    /// Durchschnitt der eingetragenen Tage (leere Tage zählen nicht mit, wie im Fortschritt).
    static func average(_ days: [GainWidgetDay]) -> Double? {
        let logged = days.filter(\.logged)
        guard !logged.isEmpty else { return nil }
        return logged.map(\.kcal).reduce(0, +) / Double(logged.count)
    }
}
