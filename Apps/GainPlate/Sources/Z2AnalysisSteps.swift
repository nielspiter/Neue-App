import Foundation

/// GP-0102 (D272): „Foto-Analyse läuft“ in Stufe 2. Ruhige Schrittanzeige (Erkennen, Mengen, Nährwerte) ohne Prozentzahl
/// und mit Abbrechen. Reine Regeln ohne SwiftUI, damit Tests sie festhalten.
///
/// Ehrlich: Die Auswertung ist ein einziger Aufruf, ihr Fortschritt ist nicht bekannt. Die Schritte nennen deshalb nur,
/// WAS ausgewertet wird, und zeigen kein „erledigt“ und keine Prozentzahl. Der Analyse-Bildschirm des Kerns
/// (`DiscoveryView`, Aufbau `.calm`) wechselt die Schritte nach der Zeit und hat nur dieses Gerüst; die App kann dort nur die
/// Texte liefern (`ScanFlowConfig.analyzingSteps`). Die Karte „Wird ausgewertet …“ auf „Heute“ gehört der App.
enum Z2AnalysisSteps {
    enum Step: Int, CaseIterable, Equatable {
        case recognize, amounts, nutrients

        var titleKey: String { "z2.analysis.step.\(rawValue + 1)" }
    }

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2`, nie über den rohen Schlüssel.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Texte für den Analyse-Bildschirm des Kerns: in Stufe 2 die drei Schritte, sonst unverändert die vier der Stufe 1.
    static func coreStepKeys(stage2: Bool) -> [String] {
        stage2 ? Step.allCases.map(\.titleKey) : ["scan.step.1", "scan.step.2", "scan.step.3", "scan.step.4"]
    }

    /// Die Karte zeigt nie eine Prozentzahl (der Fortschritt ist unbekannt).
    static let showsPercent = false

    /// Drehende Anzeige nur ohne „Bewegung reduzieren“ (Stelle D256: ohne Animation bleibt ein stehendes Zeichen).
    static func spins(reduceMotion: Bool) -> Bool { !reduceMotion }

    /// Abbrechen-Knopf: gleich sichtbar, nicht erst nach Wartezeit; Tippfläche mindestens 44 pt.
    static let cancelMinHeight: Double = 44
}
