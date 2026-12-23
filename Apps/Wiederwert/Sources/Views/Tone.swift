import SwiftUI
import UIKit

extension Color {
    /// Dunkleres Orange nur für Text „noch offen“ (Design-Prüfung Punkt 7): Das System-Orange ist als kleine Schrift
    /// auf Weiß zu schwach. Hell etwa 5,5:1 auf Weiß, dunkel ein helles Orange auf dunklem Grund. Symbole dürfen hell bleiben.
    /// Neue Oberfläche: eine offene Aufgabe steht immer in Orchidee (Design „Schaufenster“).
    static var openText: Color { NewSurface.isOn ? SurfaceStyle.current.accentText.color : cautionText }

    /// „Etwas zu teuer“ beim Prüfen eines Angebots: eine Wertung zwischen Grün und Rot, keine Aufgabe.
    static let cautionText = Color(uiColor: ToneUI.open)

    /// Häkchen „bestätigt“: neue Oberfläche Orchidee, sonst Grün.
    static var doneMark: Color { NewSurface.isOn ? SurfaceStyle.current.accentText.color : goodText }

    /// Zweittext (Leitfaden Frage 27): Das System-Grau `.secondary` hat hell nur etwa 3,4:1 auf Weiß und 3,3:1 auf dem grauen
    /// Seitengrund. Hell ein dunkleres Grau (mindestens 4,5:1 auf Weiß und auf dem Seitengrund), dunkel das System-Grau,
    /// das dort schon über 4,5:1 hat. Gerechnet in `docs/qualitaet/wiederwert-leitfaden-30-fragen.md`.
    static let quietText = Color(uiColor: ToneUI.quiet)

    /// Grün als Text oder Zeichen („geschafft“, „günstig“): Das System-Grün hat hell nur 2,2:1 auf Weiß.
    static let goodText = Color(uiColor: ToneUI.good)

    /// Rot als Text („zu teuer“): Das System-Rot hat hell nur 3,6:1 auf Weiß.
    static let badText = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1.0, green: 0.42, blue: 0.38, alpha: 1)
            : UIColor(red: 0.70, green: 0.15, blue: 0.12, alpha: 1)
    })

    /// Schrift auf der Akzentfarbe (Haupttaste). Hell Weiß; dunkel hellt der Kern den Akzent auf, dann ist Schwarz lesbar
    /// (Weiß hätte dort nur etwa 3,1:1).
    static let onAccentText = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.black : UIColor.white
    })
}

/// WW-0105: Die Ton-Farben als `UIColor`, damit der Kontrast-Test genau diese Werte hell und dunkel nachrechnet.
enum ToneUI {
    static let open = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1.0, green: 0.70, blue: 0.25, alpha: 1)
            : UIColor(red: 0.66, green: 0.29, blue: 0.0, alpha: 1)
    }

    static let quiet = UIColor { traits in
        traits.userInterfaceStyle == .dark
            // WW-0185 (Bedienhilfen-Prüfung): deckendes Grau statt des halbdurchsichtigen System-Graus, das auf getönten
            // Flächen an Kontrast verliert; wie `SurfaceStyle.secondaryText` dunkel (normal 0xA1A1A6, erhöht 0xD1D1D6).
            ? (traits.accessibilityContrast == .high
                ? UIColor(red: 0xD1 / 255, green: 0xD1 / 255, blue: 0xD6 / 255, alpha: 1)
                : UIColor(red: 0xA1 / 255, green: 0xA1 / 255, blue: 0xA6 / 255, alpha: 1))
            // WW-0112: bei „Erhöhter Kontrast“ dunkler (≥ 7:1 auf Grund, Karte und Tönung); dunkel seit WW-0185 fest (oben).
            : (traits.accessibilityContrast == .high
                ? UIColor(red: 0.29, green: 0.29, blue: 0.31, alpha: 1)
                : UIColor(red: 0.40, green: 0.40, blue: 0.42, alpha: 1))
    }

    static let good = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.19, green: 0.82, blue: 0.35, alpha: 1)
            : UIColor(red: 0.10, green: 0.41, blue: 0.18, alpha: 1)
    }
}

/// WW-0105 (Messlatte Nr. 39.9, Leitfaden Frage 27): Flächen, auf denen Ton-Farben stehen, mit ausreichendem Kontrast.
/// Nur in der neuen Oberfläche; ohne Schalter bleibt alles wie bisher.
enum ToneContrast {
    /// Gewählter Filter: deckende Tönung der neuen Oberfläche statt 18 % Akzent über dem Grund.
    static func selectedFill(accent: Color, surfaceOn: Bool = NewSurface.isOn) -> AnyShapeStyle {
        surfaceOn ? AnyShapeStyle(SurfaceStyle.current.accentTint.color) : AnyShapeStyle(accent.opacity(0.18))
    }

    /// Zusatztext im gewählten Filter.
    static func labelOnFilter(selected: Bool, surfaceOn: Bool = NewSurface.isOn) -> Color {
        surfaceOn && selected ? SurfaceStyle.current.secondaryTextOnTint.color : Color.quietText
    }

    /// Feste Leiste unten im Ergebnis.
    static func barBackground(surfaceOn: Bool) -> Color {
        surfaceOn ? SurfaceStyle.current.background.color : Color(uiColor: .systemBackground)
    }
}
