import Foundation

/// Überschrift „Gegessen“ auf „Heute“ (GP-0374): Die Tagessumme daneben wird mit vorgelesen. Im Schutzfall und bei „wenige
/// Zahlen“ gibt es sie nicht, auch nicht für die Sprachausgabe (Nachprüfung 28.12., `Z2Da0027A11yTests`).
enum Z2EatenHeader {
    static func sumText(kcal: Double, estimate: Bool, gate: GateState) -> String? {
        guard EntryNumbers.inRows(gate) else { return nil }
        return T("nt3.row.kcal", ApproxDisplay.kcalNumber(kcal, estimate: estimate))
    }
}

/// GP-0125 (D287): „Heute“ in Stufe 2 zeigt alle vier Mahlzeiten (Frühstück, Mittag, Abend, Zwischendurch) als ruhige
/// Kopfzeilen; eine leere Mahlzeit hat nur ein kleines Plus, das „Eintragen“ mit vorgewähltem Platz öffnet. Rein rechnend,
/// ohne Oberfläche. Die Gruppierung selbst bleibt `TodayTimeGroups` (GP-0034); hier nur die leeren Gruppen dazu.
/// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie über den rohen Schlüssel.
enum Z2MealGroups {
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Alle vier Gruppen in fester Reihenfolge, auch leere (mit `meals` leer).
    static func rows(of meals: [Meal], calendar: Calendar = .current) -> [TodayTimeGroups.Group] {
        let filled: [TodayTimeGroups.Group] = TodayTimeGroups.groups(of: meals, calendar: calendar)
        return TodayTimeGroups.Kind.allCases.map { kind in
            filled.first { $0.kind == kind } ?? TodayTimeGroups.Group(kind: kind, meals: [])
        }
    }

    /// Summe nur bei Eintrag und nur, wenn Zahlen gezeigt werden (Schutzfall und zahlenarm: nie, `EntryNumbers.inRows`).
    static func showsSum(_ group: TodayTimeGroups.Group, showsNumbers: Bool) -> Bool {
        showsNumbers && !group.meals.isEmpty
    }

    /// Kleines Plus an jeder Mahlzeit, solange der Tag nicht in der Zukunft liegt (dort wird nichts „eingetragen“).
    static func showsPlus(day: Date, now: Date = .now, calendar: Calendar = .current) -> Bool {
        calendar.startOfDay(for: day) <= calendar.startOfDay(for: now)
    }

    /// Eine Stunde in der Mitte jeder Gruppe; daraus der Mahlzeitenplatz der App (auch bei eigenen Plätzen).
    static func representativeHour(_ kind: TodayTimeGroups.Kind) -> Int {
        switch kind {
        case .breakfast: return 8
        case .lunch: return 12
        case .dinner: return 19
        case .snack: return 16
        }
    }

    /// Platz-Kennung für „Eintragen“ (`QuickAddView(day:slotID:)`).
    static func slotID(for kind: TodayTimeGroups.Kind, in slots: [MealSlotDef]) -> String {
        MealSlots.slot(forHour: representativeHour(kind), in: slots).id
    }

    /// Ziel für das Eintragen-Blatt.
    struct AddTarget: Identifiable, Equatable {
        let day: Date
        let slotID: String
        /// GP-0370: geplante Mahlzeit ohne Werte, die mit dieser Buchung erledigt wird.
        var planItemID: UUID? = nil
        var planDay: Date? = nil
        var id: String { slotID }
    }

    static func addTarget(for kind: TodayTimeGroups.Kind, day: Date, slots: [MealSlotDef]) -> AddTarget {
        AddTarget(day: day, slotID: slotID(for: kind, in: slots))
    }

    /// Vorlesetext einer leeren Gruppe.
    static let emptyCountKey = "z2.group.count.none"
    static let addA11yKey = "z2.group.add.a11y"
}
