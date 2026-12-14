import SwiftUI
import UIKit

/// Einzige Stelle für Farben, Schriften, Abstände und Radien der App.
/// Vorerst neutrale Platzhalter mit Systemschrift; der Design-Strang setzt den endgültigen Stil nur hier ein.
/// Regeln (SOLL „Kein KI-Look“): keine Schatten-Karten, kein 2×2-Raster, keine Verläufe, keine Symbol-in-Kreis-Zeilen.
enum HTStyle {
    enum Farbe {
        static let grund = Color(uiColor: .systemBackground)
        static let flaeche = Color(uiColor: .secondarySystemBackground)
        static let text = Color(uiColor: .label)
        static let leise = Color(uiColor: .secondaryLabel)
        static let linie = Color(uiColor: .separator)
        static let akzent = Color.accentColor
        static let aufAkzent = Color.white
        static let gut = Color(uiColor: .systemGreen)
        static let warnung = Color(uiColor: .systemOrange)
        static let schlecht = Color(uiColor: .systemRed)
        static let streckeAus = Color(uiColor: .tertiaryLabel)

        static func ampel(_ a: Ampel) -> Color {
            switch a {
            case .gruen: return gut
            case .gelb: return warnung
            case .rot: return schlecht
            }
        }
    }

    enum Schrift {
        /// Zustand oben auf dem Start („Geschützt“ / „Nicht geschützt“).
        static let zustand = Font.system(.largeTitle, design: .default).weight(.bold)
        static let titel = Font.system(.title2, design: .default).weight(.bold)
        static let abschnitt = Font.system(.footnote, design: .default).weight(.semibold)
        static let zeile = Font.system(.body, design: .default)
        static let zeileStark = Font.system(.body, design: .default).weight(.semibold)
        static let klein = Font.system(.footnote, design: .default)
        static let station = Font.system(.caption, design: .default).weight(.medium)
        static let knopf = Font.system(.headline, design: .default)
        static let zahl = Font.system(.title3, design: .monospaced).weight(.semibold)
    }

    enum Mass {
        static let rand: CGFloat = 20
        static let abstand: CGFloat = 16
        static let eng: CGFloat = 8
        static let radius: CGFloat = 4
        static let linie: CGFloat = 1
        static let strecke: CGFloat = 3
        static let station: CGFloat = 12
        static let ampelBalken: CGFloat = 4
        static let knopfHoehe: CGFloat = 54
        static let minZiel: CGFloat = 44
    }
}

/// Hauptknopf: volle Breite, flach, eckig (kein Schatten).
struct HTHauptKnopf: ButtonStyle {
    var aktiv = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(HTStyle.Schrift.knopf)
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.knopfHoehe)
            .foregroundStyle(HTStyle.Farbe.aufAkzent)
            .background(aktiv ? HTStyle.Farbe.akzent : HTStyle.Farbe.streckeAus)
            .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Knopf: Umriss statt Fläche.
struct HTNebenKnopf: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(HTStyle.Schrift.zeileStark)
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel)
            .foregroundStyle(HTStyle.Farbe.akzent)
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.akzent, lineWidth: HTStyle.Mass.linie))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
