import Foundation

// Pflichtpunkt G-30: Alle gespeicherten Nährwerte je Eintrag sichern und summieren; „kein Richtwert“, „nicht bekannt“
// und „0“ sind verschiedene Aussagen und sehen verschieden aus. Reine Regeln, damit Tests sie festhalten.

/// Wie ein Nährwert dasteht.
enum NutrientValueState: Equatable {
    /// Kein Eintrag kennt den Wert (Foto, Beschreibung, eigene Zahl ohne Angabe): nie als 0 zeigen.
    case unknown
    /// Bekannt und genau 0 (z. B. Salz in Obst laut Packung).
    case zero
    /// Bekannt und über 0.
    case value(Double)

    static func make(_ total: NutrientTotal) -> NutrientValueState {
        guard total.isKnown else { return .unknown }
        return total.value <= 0 ? .zero : .value(total.value)
    }
}

enum NutrientDisplay {
    /// „nicht bekannt“, „0 g“ oder „3,2 g“.
    static func valueText(_ total: NutrientTotal, unit: NutrientUnit) -> String {
        switch NutrientValueState.make(total) {
        case .unknown: return T("g30.unknown")
        case .zero: return NutrientCatalog.format(0, unit)
        case .value(let v): return NutrientCatalog.format(v, unit)
        }
    }

    /// Zeile unter dem Wert: Richtwert, „kein Richtwert“, oder nichts, wenn Richtwerte ausgeblendet sind (Schutzfall).
    static func targetText(_ target: NutrientTarget?, unit: NutrientUnit, showsTargets: Bool) -> String? {
        guard showsTargets else { return nil }
        guard let target, !target.isEmpty else { return T("nutrx.target.none") }
        return NutrientTargets.text(target, unit: unit)
    }

    /// Wie viele Nährstoffe der Übersicht ein Eintrag nicht kennt (Einzelansicht: „… nicht bekannt, nicht 0“).
    static func unknownCount(_ micros: [String: Double]) -> Int {
        NutrientCatalog.all.filter { micros[$0.key] == nil }.count
    }

    /// Alle Schlüssel, die in diesen Einträgen gespeichert sind, aber in keiner Übersicht vorkommen. Muss leer sein:
    /// Sonst würde ein gespeicherter Wert nirgends summiert.
    static func unlistedKeys(_ entries: [NutrientEntry]) -> Set<String> {
        let listed = Set(NutrientCatalog.all.map(\.key))
        return Set(entries.flatMap { $0.micros.keys }).subtracting(listed)
    }
}
