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
