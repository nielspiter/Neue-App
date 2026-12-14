import SwiftUI
import UIKit
import PhotoCore

/// Zentrales Aussehen von Wortfang (Platzhalter bis zur Entwurfs-Abstimmung, `entwuerfe/`).
/// Alle Ansichten nehmen Farben, Maße und Formen nur von hier: Der gewählte Entwurf wird später an dieser einen Stelle
/// eingesetzt. Regeln (SOLL Abschnitt 12): keine Verläufe, keine Schatten, keine Emoji, Fortschritt als Karteikasten statt Ring.
enum Stil {
    // Farben, je hell und dunkel (Kontrast der Schriftfarben auf `karte` und `papier` mindestens 4,5:1).
    /// Akzent: Tannengrün. Weiß darauf etwa 6,5:1.
    static let akzent = dyn(0x1D6A57, 0x74D3B4)
    /// Text und Symbole auf dem Akzent.
    static let aufAkzent = dyn(0xFFFFFF, 0x0B2A22)
    /// Signal für „bitte prüfen“ und die Serie. Auf Weiß etwa 5,5:1.
    static let signal = dyn(0xB04A12, 0xF2A470)
    static let tinte = dyn(0x15201C, 0xEDF2EF)
    static let leise = dyn(0x55605B, 0xAEB8B3)
    static let papier = dyn(0xF6F4EE, 0x0F1311)
    static let karte = dyn(0xFFFFFF, 0x1A201D)
    static let linie = dyn(0xD9D5CB, 0x2D3531)
    static let richtig = dyn(0x1F7A3D, 0x7BD99A)
    static let falsch = dyn(0xB3261E, 0xF2948C)
    /// Zartes Grün hinter gewählten Kacheln.
    static let hauch = dyn(0xE3EFEA, 0x1E2E28)

    // Maße
    static let rand: CGFloat = 16
    static let abstand: CGFloat = 12
    static let radius: CGFloat = 10
    static let kachelHoehe: CGFloat = 52

    /// Farbe für hell und dunkel aus zwei Hex-Werten.
    static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

extension View {
    /// Hintergrund jeder Seite.
    func wortGrund() -> some View {
        background(Stil.papier.ignoresSafeArea())
    }

    /// Fläche mit feinem Rand, ohne Schatten.
    func wortFlaeche(_ farbe: Color = Stil.karte) -> some View {
        background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).fill(farbe))
            .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).stroke(Stil.linie, lineWidth: 1))
    }
}

/// Haupttaste von Wortfang (vollflächig, Akzent).
struct WortTaste: ButtonStyle {
    var aktiv = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textRole(.bodyStrong)
            .foregroundStyle(Stil.aufAkzent)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.buttonHeight)
            .background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous)
                .fill(aktiv ? Stil.akzent : Stil.leise))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Zweite Taste: Rand statt Fläche.
struct WortRandTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textRole(.bodyStrong)
            .foregroundStyle(Stil.akzent)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.buttonHeight)
            .background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).fill(Stil.karte))
            .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).stroke(Stil.akzent, lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}
