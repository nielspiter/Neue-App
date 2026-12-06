import Foundation
import PhotoCore

/// GP-0085 (D255, Stufe 2): leichte Haptik bei Speichern, Rückgängig und Löschen. Die Zuordnung Aktion → Haptik steht
/// hier an EINER Stelle. Ob das Gerät vibriert, entscheidet iOS selbst (Systemeinstellung „Haptik“); eine eigene
/// Einstellung gibt es nicht. Gilt nur in Stufe 2 (`SurfaceStyle.isStage2`); Stufe 1 bleibt ohne diese Haptik.
enum Z2Haptics {
    enum Action: Equatable {
        case save, undo, delete
    }

    enum Kind: Equatable {
        /// Leichte Vibration (`Haptics.tap`).
        case light
    }

    /// Reine Zuordnung ohne Gerät und ohne Einstellungen: Stufe 2 gibt die leichte Haptik, Stufe 1 keine.
    static func feedback(for action: Action, stage2: Bool) -> Kind? {
        guard stage2 else { return nil }
        switch action {
        case .save, .undo, .delete: return .light
        }
    }

    /// Haptik für diese Aktion, wenn die Stufe 2 aktiv ist (über den Schalter, nie der Schlüssel roh).
    static func haptic(for action: Action, defaults: UserDefaults = .standard,
                       fallback: Bool = SurfaceStyle.stage2Default) -> Kind? {
        feedback(for: action, stage2: SurfaceStyle.isStage2(defaults: defaults, fallback: fallback))
    }

    /// Spielt die Haptik für eine Aktion ab (nichts in Stufe 1).
    static func play(_ action: Action, defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) {
        guard let kind = haptic(for: action, defaults: defaults, fallback: fallback) else { return }
        switch kind {
        case .light: Haptics.tap()
        }
    }
}
