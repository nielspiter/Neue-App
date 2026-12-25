import Foundation

/// GP-0123 (D285, nur Stufe 2): Gewichtsverlauf als Diagramm mit geglättetem Trend und den Zeitraum-Chips
/// Woche, Monat, Jahr, Alles. Reine Rechnung ohne SwiftUI, damit ohne Bildschirm testbar.
///
/// - Der Trend kommt aus der vorhandenen Rechnung `WeightTrend.smooth` (keine zweite Wahrheit). Geglättet wird über die
///   ganze Vorgeschichte, gezeigt wird der gewählte Zeitraum.
/// - Die Punkte sind die einzelnen Wiegungen (`NewProgressSummary.weightPoints`); sie sind im Schutzfall und zahlenarm leer.
/// - Ziel-Linie nur, wenn Gewichtszahlen gezeigt werden, die Prognose-Zahlen erlaubt sind (`ProtectionGate` .forecast)
///   und ein Ziel da ist. Es gibt keine Prognose-Linie; die Anzeige nennt keine Wertung (kein Rot, kein Lob).
/// - Werte bleiben in kg; die Anzeige rechnet mit `Units.displayMass` in die gewählte Einheit (D281).
/// Stufe 2 nur über `NewSurface.isOn` und `SurfaceStyle.isStage2`, nie den Schlüssel roh.
enum Z2WeightHistory {
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    enum Range: String, CaseIterable, Identifiable, Equatable {
        case week, month, year, all
        var id: String { rawValue }
        /// Tage zurück ab heute; `nil` = alle Wiegungen.
        var days: Int? {
            switch self {
            case .week: return 7
            case .month: return 30
            case .year: return 365
            case .all: return nil
            }
        }
        var titleKey: String { "gp123.range.\(rawValue)" }
    }

    struct Point: Equatable, Identifiable {
        var date: Date
        var kg: Double
        var id: Date { date }
    }

    struct Model: Equatable {
        var range: Range
        /// Einzelne Wiegungen im Zeitraum, älteste zuerst.
        var points: [Point]
        /// Geglätteter Trend im Zeitraum, älteste zuerst.
        var trend: [Point]
        /// Ziel-Linie in kg; `nil` im Schutzfall, ohne Prognose-Erlaubnis oder ohne Ziel.
        var goalKg: Double?

        /// Das Diagramm braucht mindestens zwei Wiegungen im Zeitraum.
        var hasChart: Bool { points.count >= 2 }

        /// Veränderung des Trends im Zeitraum auf 0,1 kg gerundet; `nil` ohne zwei Wiegungen.
        var changeKg: Double? {
            guard hasChart, let first = trend.first, let last = trend.last else { return nil }
            return ((last.kg - first.kg) * 10).rounded() / 10
        }

        /// Wertebereich der Achse in der Anzeige-Einheit; schließt die Ziel-Linie ein, mit etwas Luft.
        func yDomain(unit: Units.Mass = Units.mass) -> ClosedRange<Double>? {
            var values: [Double] = (points + trend).map { Units.displayMass($0.kg, unit) }
            if let goalKg { values.append(Units.displayMass(goalKg, unit)) }
            guard let low = values.min(), let high = values.max() else { return nil }
            let pad: Double = max((high - low) * 0.1, 0.5)
            return (low - pad)...(high + pad)
        }
    }

    /// `weights`: alle Wiegungen (leer im Schutzfall und zahlenarm). `goalKg`: Ziel des Plans.
    /// `showsGoal`: `ProtectionGate.showsNumbers(.forecast, gate)`.
    static func make(weights: [(date: Date, kg: Double)], range: Range, goalKg: Double?, showsGoal: Bool,
                     now: Date = .now, calendar: Calendar = .current) -> Model {
        let sorted = weights.filter { $0.kg > 0 && $0.kg.isFinite && $0.date <= now }.sorted { $0.date < $1.date }
        let since: Date? = range.days.flatMap { calendar.date(byAdding: .day, value: -$0, to: calendar.startOfDay(for: now)) }
        func inRange(_ date: Date) -> Bool { since.map { date >= $0 } ?? true }
        let points: [Point] = sorted.filter { inRange($0.date) }.map { Point(date: $0.date, kg: $0.kg) }
        let trend: [Point] = WeightTrend.smooth(sorted).filter { inRange($0.date) }.map { Point(date: $0.date, kg: $0.kg) }
        let goal: Double? = (showsGoal && !sorted.isEmpty) ? goalKg.flatMap { $0 > 0 ? $0 : nil } : nil
        return Model(range: range, points: points, trend: trend, goalKg: goal)
    }
}
