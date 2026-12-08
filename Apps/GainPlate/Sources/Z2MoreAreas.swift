import Foundation

/// GP-0173 (D29, Regel „keine Funktion fällt weg“): Die alte Fortschritt-Seite hat „Weitere Auswertungen“
/// (Verbrauch und Bilanz, Alltag mit Wasser/Schritten/Gewohnheiten, Rückblick mit Zeitraum und Jahresrückblick,
/// Weg und Abzeichen). In der neuen Oberfläche hatten diese Bereiche keinen Weg. Stufe 2 zeigt sie als ruhige Liste
/// unten auf „Fortschritt“ (Kaskade: eine Ebene tiefer, nur bei Bedarf geöffnet). Geöffnet wird der vorhandene
/// Bereich (`ProgressAreaView`); Schutzregeln bleiben dort und in `ProgressArea.groups(for:)` (im Schutzfall kein
/// Verbrauch). „Körper“ hat eine eigene Karte (GP-0171) und steht darum nicht in dieser Liste.
enum Z2MoreAreas {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Bereiche in der Liste, in der Reihenfolge der alten Seite, ohne „Körper“.
    static func areas(gate: GateState) -> [ProgressArea] {
        ProgressArea.groups(for: gate).filter { $0 != .body && $0 != .weight }
    }
}
