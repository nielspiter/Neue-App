import SwiftUI
import UIKit

/// Paket WW-0055: „Bewegung reduzieren“ auf der neuen Oberfläche. Eine kleine Stelle für alle Wertwechsel dort:
/// Ist die Einstellung an (und `NewSurface.isOn`), gibt es keine Animation, der Wechsel geschieht sofort.
/// Mit ausgeschalteter neuer Oberfläche bleibt alles wie bisher.
enum WWMotion {
    /// Bisheriger Wertwechsel (Leitfaden Stufe C): 0,18 Sekunden, ohne Nachfedern.
    static let valueChange: Animation = .easeInOut(duration: 0.18)

    /// Reine Funktion: `nil` (keine Animation) bei reduzierter Bewegung auf der neuen Oberfläche, sonst die gewünschte.
    static func animation(_ base: Animation? = valueChange, reduceMotion: Bool, surfaceOn: Bool) -> Animation? {
        reduceMotion && surfaceOn ? nil : base
    }

    /// Wie `withAnimation`, achtet aber auf „Bewegung reduzieren“. Werte lesen erst beim Aufruf.
    /// `@inline(never)`: Swift 6.3.3 stürzt im optimierten Bau (TestFlight, Build 124/125) ab, wenn diese Funktion in
    /// Aufrufer mit Änderungen an SwiftData-Teilen eingesetzt wird („verification error … OwnershipModelEliminator“).
    @MainActor @inline(never)
    static func change(_ base: Animation? = valueChange,
                       reduceMotion: Bool = UIAccessibility.isReduceMotionEnabled,
                       surfaceOn: Bool = NewSurface.isOn,
                       _ body: () -> Void) {
        withAnimation(animation(base, reduceMotion: reduceMotion, surfaceOn: surfaceOn), body)
    }
}
