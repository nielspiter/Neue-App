import Foundation
import PhotoCore

/// GP-0180 (GainPlate · Masterplan Nr. 1, E13): Training eintragen hat einen eigenen Ort auf „Fortschritt“, weil das
/// Plus-Blatt nur noch Mahlzeiten anbietet. Das Blatt selbst bleibt dasselbe (`NewTrainingSheet`, Dauer, Art, Stärke,
/// Kalorien selbst). Gezeigt nur, wo Training angeboten wird (`ExerciseRules.showsSection`, im Schutzfall nicht).
enum Z2TrainingEntry {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Karte zeigen: Stufe 2 und Training wird für diesen Zustand angeboten.
    static func shows(on: Bool, gate: GateState) -> Bool { on && ExerciseRules.showsSection(gate) }

    static let keys: [String] = ["gp180.training.title", "gp180.training.d", "gp180.training.add"]
}
