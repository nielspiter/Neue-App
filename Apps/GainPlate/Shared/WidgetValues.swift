import Foundation
import PhotoCoreShared

/// Was App und Startbildschirm-Widget teilen: Tagesziel und heute Gegessenes, gerundet.
/// Liegt nur in der App-Gruppe auf dem iPhone und wird nirgends hin gesendet.
/// Diese Datei gehört zu beiden Zielen (App und Widget).
enum GainWidget {
    static let appGroup = "group.com.nielspiter.gainplate"
    static let kind = "GainPlateRemaining"
    static var store: SharedSnapshot { SharedSnapshot(appGroup: appGroup) }

    enum Key {
        static let target = "gain.kcalTarget"
        static let eaten = "gain.kcalEaten"
        static let low = "gain.kcalLow"
        static let high = "gain.kcalHigh"
        static let estimated = "gain.hasEstimates"
        static let protein = "gain.protein"
        static let proteinTarget = "gain.proteinTarget"
    }
}

/// Tageswerte fürs Widget. Gleiche Regel wie im Tagebuch: Bei Schätzungen gilt das Ziel erst als erreicht,
/// wenn auch das untere Ende der Spanne das Ziel erreicht.
struct GainWidgetValues: Equatable {
    var target: Double
    var eaten: Double
    var low: Double
    var high: Double
    var hasEstimates: Bool
    var protein: Double
    var proteinTarget: Double

    var reached: Bool { low >= target }
    /// Noch offene kcal nach dem gezählten Wert.
    var remaining: Double { max(target - eaten, 0) }
    /// Spanne der offenen kcal (oberes Ende der Schätzung ergibt das untere Ende des Rests).
    var remainingSpan: (low: Double, high: Double) { (max(target - high, 0), max(target - low, 0)) }
    var proteinRemaining: Double { max(proteinTarget - protein, 0) }

    /// Neuer Tag: Ziel bleibt, Gegessenes beginnt bei null.
    func startingNewDay() -> GainWidgetValues {
        GainWidgetValues(target: target, eaten: 0, low: 0, high: 0, hasEstimates: false, protein: 0, proteinTarget: proteinTarget)
    }

    func write(to store: SharedSnapshot) {
        store.update { s in
            s.set(target.rounded(), for: GainWidget.Key.target)
            s.set(eaten.rounded(), for: GainWidget.Key.eaten)
            s.set(low.rounded(), for: GainWidget.Key.low)
            s.set(high.rounded(), for: GainWidget.Key.high)
            s.set(Int(hasEstimates ? 1 : 0), for: GainWidget.Key.estimated)
            s.set(protein.rounded(), for: GainWidget.Key.protein)
            s.set(proteinTarget.rounded(), for: GainWidget.Key.proteinTarget)
        }
    }

    /// Nach „Alle Daten löschen“: Das Widget zeigt wieder „GainPlate einrichten“.
    static func clear(_ store: SharedSnapshot) {
        store.update { s in
            for key in [GainWidget.Key.target, GainWidget.Key.eaten, GainWidget.Key.low, GainWidget.Key.high,
                        GainWidget.Key.protein, GainWidget.Key.proteinTarget] { s.set(Double?.none, for: key) }
            s.set(Int?.none, for: GainWidget.Key.estimated)
        }
    }

    /// `nil`, solange die App noch kein Ziel geschrieben hat. Werte von gestern gelten als neuer Tag.
    static func read(from store: SharedSnapshot, now: Date = Date(), calendar: Calendar = .current) -> GainWidgetValues? {
        guard let target = store.double(GainWidget.Key.target), target > 0 else { return nil }
        let values = GainWidgetValues(
            target: target,
            eaten: store.double(GainWidget.Key.eaten) ?? 0,
            low: store.double(GainWidget.Key.low) ?? 0,
            high: store.double(GainWidget.Key.high) ?? 0,
            hasEstimates: (store.int(GainWidget.Key.estimated) ?? 0) == 1,
            protein: store.double(GainWidget.Key.protein) ?? 0,
            proteinTarget: store.double(GainWidget.Key.proteinTarget) ?? 0
        )
        return store.isFromToday(now: now, calendar: calendar) ? values : values.startingNewDay()
    }
}
