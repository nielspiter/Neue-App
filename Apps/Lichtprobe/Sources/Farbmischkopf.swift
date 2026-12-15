import SwiftUI
import UIKit

/// Grundstil „Stufenlicht“ v2 (Projektstandard Design 14.12. 23:25, entwuerfe/bewertung.md): Weiß, kühlgraue Flächen,
/// schwarzer Pillen-Hauptknopf, Laborcyan nur für Markierungen und Nummern, Gelb nur für die gewählte Stufe. Feine Linien, Radius 20.
/// Alle Stil-Werte stehen nur hier, damit ein späterer Wechsel (Astra-Abstimmung, neuer Name) leicht ist.
enum Farbe {
    static func dynamisch(_ hell: UInt32, _ dunkel: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dunkel : hell
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let grund = dynamisch(0xFFFFFF, 0x0B0B0F)
    static let flaeche = dynamisch(0xF6F7F9, 0x16171C)
    static let tinte = dynamisch(0x0E1116, 0xF2F3F5)
    static let leise = dynamisch(0x6B7280, 0x9CA3AF)
    static let linie = dynamisch(0xECEDF0, 0x2A2C33)
    static let cyan = dynamisch(0x0A7EAA, 0x3FB4E0)
    static let magenta = dynamisch(0x0E1116, 0xF2F3F5)
    static let gelb = dynamisch(0xFFD21F, 0xFFD21F)
    /// Hauptknopf: Schwarz (dunkel: Weiß) mit Schrift in Gegenfarbe.
    static let knopf = dynamisch(0x0E1116, 0xF2F3F5)
    static let aufKnopf = dynamisch(0xFFFFFF, 0x0B0B0F)
    /// Helle Cyan-Tönung hinter gewählten Dingen.
    static let ton = dynamisch(0xE6F4FA, 0x10303D)
    /// Schrift auf Cyan.
    static let aufCyan = Color.white

    /// Markierungsfarbe je Befund (gleiche Farbe in Bild und Liste, Zweitprüfer Runde 1).
    static func marke(_ art: BefundArt) -> Color {
        switch art {
        case .horizont: return cyan
        case .dunkel, .hell, .gesichtImSchatten: return tinte
        case .zuBlau, .zuWarm: return leise
        case .unscharf: return leise
        }
    }
}

/// Schriftstufen nach Projektstandard: SF Pro, Titel semibold, große Werte leicht und gerundet, keine Versalien. Alle wachsen mit der Schriftgröße.
enum Schrift {
    static let titel = Font.system(.largeTitle, design: .default, weight: .semibold)
    static let kopf = Font.system(.title3, design: .default, weight: .semibold)
    static let wert = Font.system(.title3, design: .rounded, weight: .light)
    static let etikett = Font.system(.subheadline, design: .default, weight: .regular)
    static let gross = Font.system(size: 44, weight: .light, design: .rounded)
    static let text = Font.body
    static let klein = Font.subheadline
}

extension View {
    /// Weißer Grund über die ganze Fläche (Name aus v1 beibehalten).
    func laborGrund() -> some View {
        background(Farbe.grund.ignoresSafeArea())
    }

    /// Kleine Beschriftung in Grau, normale Schreibweise (v1: Versalien, nach Projektstandard verboten).
    func etikett(_ farbe: Color = Farbe.leise) -> some View {
        font(Schrift.etikett).foregroundStyle(farbe)
    }
}

/// Haupt-Knopf: volle Breite, Pillenform, Schwarz.
struct HauptKnopf: View {
    let titel: String
    var aktiv = true
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(Farbe.aufKnopf)
                .background(aktiv ? Farbe.knopf : Farbe.leise, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!aktiv)
    }
}

/// Zweiter Knopf: feiner Rahmen, Pillenform.
struct NebenKnopf: View {
    let titel: String
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(Farbe.tinte)
                .overlay(Capsule().stroke(Farbe.linie, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }
}

/// Haarlinie zwischen Zeilen.
struct Haarlinie: View {
    var body: some View {
        Rectangle().fill(Farbe.linie).frame(height: 1)
    }
}
