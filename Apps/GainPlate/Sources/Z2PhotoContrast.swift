import SwiftUI

/// GP-0031 (D203, Stufe 2): Foto-Ergebnis besser lesbar. Nur Anzeige; Zahlen und `Estimate.swift` bleiben unberührt.
/// Farben der drei Texte (Kopfzeile „Für den ganzen Teller“, große kcal-Zahl, Erklärtext) und Sicherheitsabstände,
/// als Werte, damit ein Test sie prüfen kann. Gilt nur, wenn Stufe 2 aktiv ist; sonst bleibt alles wie bisher.
enum Z2PhotoContrast {
    /// Stufe 2 aktiv (gleiche Regel wie `SurfaceStyle.current`, inklusive Ab-Werk-Wert der TestFlight-Fassung).
    static var isStage2: Bool { SurfaceStyle.isStage2() }

    /// Farben im Foto-Ergebnis: Zahl am stärksten (Haupttext), Kopfzeile und Erklärtext im dunkleren Nebentext-Grau.
    static func figureColor(_ style: SurfaceStyle) -> SurfaceColor { style.primaryText }
    static func headerColor(_ style: SurfaceStyle) -> SurfaceColor { style.secondaryText }
    static func hintColor(_ style: SurfaceStyle) -> SurfaceColor { style.secondaryText }

    /// Zusätzlicher Platz unter dem Inhalt in Stufe 2, damit die letzte Karte ganz über der festen Leiste ausrollen kann.
    static let extraBottomClearance: CGFloat = 32

    static func bottomPadding(base: CGFloat, stage2: Bool) -> CGFloat {
        stage2 ? base + extraBottomClearance : base
    }

    /// Abstand zwischen „Alles“, „Etwa die Hälfte“ und „Menge ändern“ sowie zur Zeile darüber.
    static let chipSpacing: CGFloat = 12
    static let chipRowSpacing: CGFloat = 12

    static func chipSpacing(stage2: Bool) -> CGFloat { stage2 ? chipSpacing : 8 }
    static func chipRowSpacing(stage2: Bool) -> CGFloat { stage2 ? chipRowSpacing : 6 }
}
