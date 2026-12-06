import SwiftUI

/// GP-0086 (D256): Die eine Stelle für alle Stufe-2-Animationen von Ringen und Balken.
/// Weich nur in Stufe 2 der neuen Oberfläche und nur ohne „Bewegung reduzieren“; sonst keine Animation (nil).
enum Z2Motion {
    /// Dauer des weichen Füllens in Sekunden.
    static let fillDuration: Double = 0.45

    /// Reine Funktion: liefert die Animation oder nil.
    static func fill(reduceMotion: Bool, stage2: Bool) -> Animation? {
        guard stage2, !reduceMotion else { return nil }
        return .easeOut(duration: fillDuration)
    }

    /// Dauer der gemeinsamen Öffnen-Bewegung (Blätter, Karten, Auf- und Zuklappen) in Sekunden.
    static let openDuration: Double = 0.25

    /// Reine Funktion: kurze gemeinsame Öffnen-Bewegung nur in Stufe 2 und nur ohne „Bewegung reduzieren“, sonst nil.
    static func open(reduceMotion: Bool, stage2: Bool) -> Animation? {
        guard stage2, !reduceMotion else { return nil }
        return .easeOut(duration: openDuration)
    }

    static func open(reduceMotion: Bool, defaults: UserDefaults = .standard) -> Animation? {
        open(reduceMotion: reduceMotion, stage2: isStage2(defaults: defaults))
    }

    /// Bisheriges Verhalten (Stufe 1 bleibt unverändert).
    enum Legacy { case standard, snappy }

    /// Die eine Stelle für Zustandswechsel mit Bewegung: Stufe 2 nimmt die gemeinsame Öffnen-Bewegung (ohne bei
    /// „Bewegung reduzieren“), Stufe 1 behält ihre bisherige Animation. Stufe-2-Seiten haben keine eigenen Werte.
    static func change<R>(_ legacy: Legacy = .standard,
                          reduceMotion: Bool = UIAccessibility.isReduceMotionEnabled,
                          defaults: UserDefaults = .standard,
                          _ body: () throws -> R) rethrows -> R {
        if isStage2(defaults: defaults) {
            return try withAnimation(open(reduceMotion: reduceMotion, stage2: true), body)
        }
        switch legacy {
        case .standard: return try withAnimation(.default, body)
        case .snappy: return try withAnimation(.snappy, body)
        }
    }

    /// Stufe 2 und neue Oberfläche an (Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie der Schlüssel roh).
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    static func fill(reduceMotion: Bool, defaults: UserDefaults = .standard) -> Animation? {
        fill(reduceMotion: reduceMotion, stage2: isStage2(defaults: defaults))
    }
}

private struct Z2FillAnimation<Value: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Value

    func body(content: Content) -> some View {
        content.animation(Z2Motion.fill(reduceMotion: reduceMotion), value: value)
    }
}

extension View {
    /// Füllstand weich ändern (nur Stufe 2, nicht bei „Bewegung reduzieren“). Einzige Stelle für diese Animation.
    func z2FillAnimation<Value: Equatable>(value: Value) -> some View {
        modifier(Z2FillAnimation(value: value))
    }
}
