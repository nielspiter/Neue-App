import SwiftUI
import UIKit

/// Der ganze Grundstil von Depotlupe an einer Stelle: Farben, Schriften, Radien, Linienstärken und Abstände.
/// Ein späterer Wechsel des Grundstils (nach der Design-Wahl des Inhabers) ändert nur diese Datei.
///
/// Vorläufige Werte: ruhiges Tintenblau #1F2A44 auf Papierweiß #F7F7F4, Akzent Messing #B08D3C.
/// Jede Farbe hat eine Fassung für den dunklen Modus.
struct Stil {
    // MARK: Farben

    /// Haupttext, Kennzahlen, Haupttaste.
    var tinte: Color = Stil.farbe(0x1F2A44, 0xE9ECF3)
    /// Hintergrund der Bildschirme.
    var papier: Color = Stil.farbe(0xF7F7F4, 0x12151C)
    /// Fläche von Karten und Belegen.
    var karte: Color = Stil.farbe(0xFFFFFF, 0x1C2029)
    /// Akzent: Zählwerk, Markierungen, kleine Hervorhebungen.
    var messing: Color = Stil.farbe(0xB08D3C, 0xD2B26A)
    /// Helle Messing-Fläche (Hintergrund des Zählwerks).
    var messingHell: Color = Stil.farbe(0xF1EAD9, 0x2E2A1F)
    /// Nebentext (mindestens 4,5:1 auf Papier).
    var gedaempft: Color = Stil.farbe(0x5A6274, 0xA9B0C0)
    /// Feine Trennlinien und Ränder.
    var linie: Color = Stil.farbe(0xDCDDD6, 0x2F3441)
    /// Gewinn seit Kauf.
    var plus: Color = Stil.farbe(0x2E6B4E, 0x7FC6A1)
    /// Verlust seit Kauf.
    var minus: Color = Stil.farbe(0x9A3B2E, 0xE79A8C)
    /// Haupttaste: Fläche und Schrift darauf.
    var taste: Color = Stil.farbe(0x1F2A44, 0xD2B26A)
    var aufTaste: Color = Stil.farbe(0xFFFFFF, 0x12151C)
    /// Farben der Abschnitte im Streuungs-Balken (ruhig, gut unterscheidbar, Reihenfolge fest).
    var streuung: [Color] = [
        Stil.farbe(0x1F2A44, 0xC9D1E3),
        Stil.farbe(0xB08D3C, 0xD2B26A),
        Stil.farbe(0x5E7A8C, 0x8FB0C4),
        Stil.farbe(0x8C6A5E, 0xC49F92),
        Stil.farbe(0x6F7D5A, 0xA8B98E),
        Stil.farbe(0xA7A9A1, 0x5F6470)
    ]

    // MARK: Schriften (Rangordnung: Gesamtwert groß, Titel, Abschnitt, Text, Notiz)

    /// Gesamtwert des Depots (die eine große Zahl).
    var gesamtwert: Font = .system(.largeTitle, design: .serif, weight: .semibold)
    /// Titel einer Ansicht.
    var titel: Font = .system(.title, design: .serif, weight: .semibold)
    /// Überschrift eines Abschnitts.
    var abschnitt: Font = .system(.headline, design: .default, weight: .semibold)
    /// Fließtext.
    var text: Font = .system(.body, design: .default, weight: .regular)
    /// Betonter Text in Zeilen.
    var textStark: Font = .system(.body, design: .default, weight: .semibold)
    /// Kleine Zusätze, Stand-Datum, Hinweise.
    var notiz: Font = .system(.footnote, design: .default, weight: .regular)
    /// Zahlen in Zeilen und auf dem Beleg (Festbreiten-Ziffern).
    var zahl: Font = .system(.body, design: .monospaced, weight: .regular)
    /// Ziffern des Zählwerks der Freibetrag-Uhr.
    var zaehlwerk: Font = .system(.title2, design: .monospaced, weight: .semibold)
    /// Kleine Beschriftung über Abschnitten (Versalien).
    var marke: Font = .system(.caption, design: .default, weight: .semibold)

    // MARK: Radien

    var radiusKarte: CGFloat = 14
    var radiusKlein: CGFloat = 6
    var radiusZiffer: CGFloat = 4
    var radiusTaste: CGFloat = 12

    // MARK: Linienstärken

    var linieFein: CGFloat = 1
    var linieStark: CGFloat = 2
    /// Strichelung des Kosten-Belegs.
    var belegStrich: [CGFloat] = [4, 3]
    /// Höhe des gestapelten Streuungs-Balkens und der Monatsstreifen.
    var balkenHoehe: CGFloat = 22
    var streifenHoehe: CGFloat = 10

    // MARK: Abstände

    var rand: CGFloat = 16
    var abstandAbschnitt: CGFloat = 24
    var abstandZeile: CGFloat = 10

    /// Der Stil, den die App gerade benutzt.
    static let aktuell = Stil()

    /// Farbe mit eigener Fassung für den dunklen Modus.
    static func farbe(_ hell: UInt32, _ dunkel: UInt32) -> Color {
        Color(uiColor: UIColor { eigenschaften in
            let hex = eigenschaften.userInterfaceStyle == .dark ? dunkel : hell
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Kurzform für alle Ansichten.
let stil = Stil.aktuell

extension View {
    /// Karte im Stil der App: Papierfläche mit feinem Rand.
    func depotKarte(innen: CGFloat = 16) -> some View {
        self.padding(innen)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(stil.karte, in: RoundedRectangle(cornerRadius: stil.radiusKarte, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: stil.radiusKarte, style: .continuous).stroke(stil.linie, lineWidth: stil.linieFein))
    }

    /// Papierweißer Hintergrund über die ganze Fläche.
    func papierGrund() -> some View {
        background(stil.papier.ignoresSafeArea())
    }
}

/// Kleine Beschriftung über einem Abschnitt, z. B. „FREIBETRAG 2026“.
struct Marke: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(stil.marke)
            .tracking(0.8)
            .foregroundStyle(stil.gedaempft)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Haupttaste im Stil der App (eine je Bildschirm).
struct HauptTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(stil.textStark)
            .foregroundStyle(stil.aufTaste)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, stil.rand)
            .background(stil.taste, in: RoundedRectangle(cornerRadius: stil.radiusTaste, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweite Taste: nur Rand, keine Fläche.
struct NebenTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(stil.textStark)
            .foregroundStyle(stil.tinte)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, stil.rand)
            .overlay(RoundedRectangle(cornerRadius: stil.radiusTaste, style: .continuous).stroke(stil.tinte, lineWidth: stil.linieFein))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}
