import SwiftUI
import UIKit

/// Grundstil „Farbmischkopf“ (Platz 1, entwuerfe/bewertung.md): helles Laborgrau, Cyan als Hauptfarbe,
/// Magenta und Gelb nur für Markierungen und Probestreifen. Keine Karten, Haarlinien, eckige Formen.
/// Alle Stil-Werte stehen nur hier, damit ein späterer Wechsel (Astra-Abstimmung, neuer Name) leicht ist.
enum Farbe {
    static func dynamisch(_ hell: UInt32, _ dunkel: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dunkel : hell
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let grund = dynamisch(0xEDEDEA, 0x121313)
    static let flaeche = dynamisch(0xF7F7F5, 0x1C1D1D)
    static let tinte = dynamisch(0x101010, 0xEDEDEA)
    static let leise = dynamisch(0x5E5F5C, 0xA3A49F)
    static let linie = dynamisch(0x101010, 0x5A5B58)
    static let cyan = dynamisch(0x0089B8, 0x3FB8E3)
    static let magenta = dynamisch(0xD6006F, 0xFF4FA3)
    static let gelb = dynamisch(0xB89F00, 0xF2D600)
    /// Schrift auf Cyan.
    static let aufCyan = Color.white

    /// Markierungsfarbe je Befund (gleiche Farbe in Bild und Liste, Zweitprüfer Runde 1).
    static func marke(_ art: BefundArt) -> Color {
        switch art {
        case .horizont: return magenta
        case .dunkel, .hell, .gesichtImSchatten: return cyan
        case .zuBlau, .zuWarm: return gelb
        case .unscharf: return leise
        }
    }
}

/// Drei Schriftstufen: Messwerte und Köpfe in Monoschrift, Lesetext in der Grundschrift. Alle wachsen mit der Schriftgröße.
enum Schrift {
    static let titel = Font.system(.title, design: .monospaced, weight: .bold)
    static let kopf = Font.system(.title3, design: .monospaced, weight: .bold)
    static let wert = Font.system(.subheadline, design: .monospaced, weight: .bold)
    static let etikett = Font.system(.caption, design: .monospaced, weight: .bold)
    static let text = Font.body
    static let klein = Font.subheadline
}

extension View {
    /// Laborgrauer Grund über die ganze Fläche.
    func laborGrund() -> some View {
        background(Farbe.grund.ignoresSafeArea())
    }

    /// Etikett in Großbuchstaben mit Sperrung (z. B. „BEFUND 3 PUNKTE“).
    func etikett(_ farbe: Color = Farbe.tinte) -> some View {
        font(Schrift.etikett).tracking(1.2).textCase(.uppercase).foregroundStyle(farbe)
    }
}

/// Haupt-Knopf: volle Breite, eckig, Cyan.
struct HauptKnopf: View {
    let titel: String
    var aktiv = true
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(Farbe.aufCyan)
                .background(aktiv ? Farbe.cyan : Farbe.leise)
        }
        .buttonStyle(.plain)
        .disabled(!aktiv)
    }
}

/// Zweiter Knopf: Rahmen in Tinte, kein Füllton.
struct NebenKnopf: View {
    let titel: String
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(Farbe.tinte)
                .overlay(Rectangle().stroke(Farbe.linie, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }
}

/// Haarlinie zwischen Zeilen.
struct Haarlinie: View {
    var body: some View {
        Rectangle().fill(Farbe.linie.opacity(0.85)).frame(height: 1)
    }
}
