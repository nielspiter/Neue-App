import Foundation

/// GP-0065 (D235, Inventar Nr. 16): Wöchentliches Tempo als große Zahl mit Schieber und ein Kasten „Bei diesem Tempo
/// erreichst du … etwa am <Datum>“ auf „Ziel und Tempo“ (Bildpaar-Vorschlag). Nur App-Code, kein Kern.
///
/// - Eigenes Test-Startargument `-z2Pace YES` (Schlüssel `z2Pace`), ab Werk AUS, auch in TestFlight. Wirkt nur auf der
///   neuen Oberfläche in Stufe 2 (`NewSurface.isOn` und `SurfaceStyle.isStage2`, nie den Schlüssel roh).
/// - Schieber und Grenzen sind die vorhandenen von „Ziel und Tempo“ (`GoalLimits.paceRange(plan:)`,
///   `GoalLimits.paceStep`); keine neuen Grenzen. Speichern nur über den vorhandenen Knopf „Übernehmen“
///   (`GoalChange.apply`), genau wie in Stufe 1.
/// - Nur beim Aufbauen (Zunehmen). Abnehmen, Halten und Körperumbau: kein Element (kein Abnehm-Tempo).
/// - Schutzfall (Essstörung, niedriger BMI) und zahlenarme Ansicht: kein Element, also keine Zahl, kein Tempo, kein Datum.
/// - Das Datum ist ausdrücklich ungefähr („etwa“), ohne „ca.“ (DA-0028) und ohne Zusage.
enum Z2Pace {
    static let defaultsKey = "z2Pace"

    /// Ein/Aus: neue Oberfläche UND Stufe 2 UND Startargument.
    static func isOn(defaults: UserDefaults = .standard, newSurfaceFallback: Bool = NewSurface.testDefault,
                     stage2Fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults, fallback: newSurfaceFallback)
            && SurfaceStyle.isStage2(defaults: defaults, fallback: stage2Fallback)
            && defaults.bool(forKey: defaultsKey)
    }

    /// Darf das Element für diesen Plan und Zustand erscheinen? Ohne Plan, im Schutzfall, in der zahlenarmen Ansicht
    /// und außerhalb des Aufbauens: nein.
    static func shows(plan: GainPlan?, state: GateState, on: Bool) -> Bool {
        guard on, let plan else { return false }
        if state.protection || Protection(plan: plan).isActive { return false }
        guard ProtectionGate.showsNumbers(.goalSlider, state) else { return false }
        guard !plan.isLosing, NewSurfaceWording.goalKind(plan: plan) == .build else { return false }
        return true
    }

    /// GP-0090 (D260): Zeile „Erreicht in … Wochen, <Monat Jahr>“ im Ergebnis-Kasten von „Ziel und Tempo“.
    /// Stufe 1 bleibt wie bisher (Zeile steht, solange kein Tempo-Kasten da ist). In Stufe 2 nie im Schutzfall:
    /// dort gibt es keine Prognose, weder als Kasten noch als Zeile.
    static func showsEta(z2Pace: Bool, stage2: Bool, plan: GainPlan?) -> Bool {
        if z2Pace { return false }
        if stage2 && Protection(plan: plan).isActive { return false }
        return true
    }

    /// Ergebnis der Rechnung für den Kasten.
    enum Reach: Equatable {
        /// Etwa an diesem Tag, nach so vielen Wochen.
        case date(Date, weeks: Int)
        /// Zielgewicht liegt nicht über dem heutigen Gewicht: schon erreicht.
        case reached
        /// Keine sinnvolle Rechnung (Tempo 0 oder ungültige Werte): kein Kasten.
        case none
    }

    /// Ungefährer Tag, an dem das Zielgewicht bei gleichbleibendem Tempo erreicht wäre. Gleiche Rechnung wie
    /// `GoalChange.preview` (ganze Wochen aufgerundet ab heute), nur Zunehmen: ein Ziel unter dem Gewicht zählt als
    /// erreicht, nie als Abnehmen.
    static func reach(currentKg: Double, targetKg: Double, paceKgPerWeek: Double,
                      now: Date = .now, calendar: Calendar = .current) -> Reach {
        guard currentKg.isFinite, targetKg.isFinite, paceKgPerWeek.isFinite, currentKg > 0, targetKg > 0 else { return .none }
        let gain: Double = targetKg - currentKg
        if gain <= 0.0001 { return .reached }
        guard paceKgPerWeek > 0 else { return .none }
        // Kleiner Abzug gegen Rundungsfehler wie in `GoalChange.preview` (6 / 0,4 = 15 Wochen, nicht 16).
        let weeks: Int = Int((gain / paceKgPerWeek - 1e-9).rounded(.up))
        guard let date = calendar.date(byAdding: .weekOfYear, value: weeks, to: now) else { return .none }
        return .date(date, weeks: weeks)
    }

    /// Datum im Kasten, z. B. „12. März 2027“.
    static func dateText(_ date: Date, locale: Locale = .current) -> String {
        date.formatted(.dateTime.day().month(.wide).year().locale(locale))
    }

    /// Zahl des Tempos mit zwei Nachkommastellen, wie auf „Ziel und Tempo“ (z. B. „0,25“).
    static func paceText(_ kgPerWeek: Double) -> String {
        kgPerWeek.formatted(.number.precision(.fractionLength(2)))
    }
}
