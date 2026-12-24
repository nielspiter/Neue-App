import SwiftUI
import UIKit
import PhotoCore

// GainPlate-Gestaltung, Etappe 2 (docs/design/PREMIUM_LEITFADEN.md, Stufe B; Vorgabe Niels: ruhig, aufgeräumt, wie ein
// großer Anbieter, Farbe nur als Akzent). Die Regeln stehen an EINER Stelle, jede Ansicht nimmt sie von hier:
// - Orange (Akzent aus `Recipe.theme`) nur für die eine Hauptaktion je Bildschirm und den Foto-Knopf, nie an Werten.
// - Jeder Nährwert hat genau eine feste Farbe (`GPNutrient`), überall gleich: Ring, Balken, Marken, Diagramme.
// - Genau vier Textrollen (`GPText`): Titel, Abschnitt, Inhalt, Zusatz.
// - Abstände 16/8/12/24 (`GPSpace`), Radien 16/12/8 (`GPRadius`), Karten ohne Schatten, keine Verläufe.

/// Abstände (gleich wie `PremiumMetrics` im Kern).
enum GPSpace {
    /// Außenrand der Seite und Polster in Karten.
    static let outer: CGFloat = 16
    /// Eng Verwandtes (Titel und Zusatz, Zahl und Balken).
    static let tight: CGFloat = 8
    /// Listenzeile oben und unten, Abstand Bild zu Text.
    static let row: CGFloat = 12
    /// Zwischen Abschnitten einer Seite.
    static let section: CGFloat = 24
    /// Zwischen Zahl und Einheit.
    static let unitGap: CGFloat = 4

    static let all: [CGFloat] = [outer, tight, row, section, unitGap]
}

/// Eckenradien: höchstens drei (Karten, Tasten und Bilder, kleine Marken).
enum GPRadius {
    static let card: CGFloat = 16
    static let control: CGFloat = 12
    static let tag: CGFloat = 8

    static let all: [CGFloat] = [card, control, tag]
}

/// Die vier Nährwerte mit je einer festen, gedämpften Farbe (hell und dunkel). Keine davon ist Orange:
/// Orange gehört allein der Hauptaktion.
enum GPNutrient: String, CaseIterable, Identifiable {
    case kcal, protein, carbs, fat

    var id: String { rawValue }

    /// Farbe in heller Darstellung (sRGB, 0xRRGGBB).
    var lightHex: UInt32 {
        switch self {
        case .kcal: return 0x34495E      // Schiefer: ruhig, wie die Schrift
        case .protein: return 0xB03A78   // Beere
        case .carbs: return 0x2F8466     // Salbei
        case .fat: return 0x6B57B0       // Veilchen
        }
    }

    /// Farbe in dunkler Darstellung: heller, damit sie auf dunklem Grund lesbar bleibt.
    var darkHex: UInt32 {
        switch self {
        case .kcal: return 0xC9D4E0
        case .protein: return 0xF07FB6
        case .carbs: return 0x6CCFA9
        case .fat: return 0xAE9CF0
        }
    }

    /// Die eine Farbe dieses Nährwerts, passt sich hell und dunkel an.
    var color: Color { GPColor.dynamic(light: lightHex, dark: darkHex) }

    var title: String {
        switch self {
        case .kcal: return T("macro.kcal")
        case .protein: return T("macro.protein")
        case .carbs: return T("macro.carbs")
        case .fat: return T("macro.fat")
        }
    }

    init(_ nutrient: InsightNutrient) {
        switch nutrient {
        case .kcal: self = .kcal
        case .protein: self = .protein
        case .carbs: self = .carbs
        case .fat: self = .fat
        }
    }

    init(_ nutrient: WeekBars.Nutrient) {
        switch nutrient {
        case .kcal: self = .kcal
        case .protein: self = .protein
        case .carbs: self = .carbs
        case .fat: self = .fat
        }
    }
}

/// Farben für Daten, die kein Nährwert sind (Diagramme). Nie die Akzentfarbe.
enum GPData {
    /// Gewicht: Messpunkte und Trend, gedämpftes Blau.
    static let weightLightHex: UInt32 = 0x3A6FC4
    static let weightDarkHex: UInt32 = 0x8DB4E8
    static var weight: Color { GPColor.dynamic(light: weightLightHex, dark: weightDarkHex) }
    /// Ziel-, Start- und Bezugslinien, Spannen-Flächen: grau.
    static var reference: Color { Color.secondary }
    /// Weitere Nährstoffe (Ballaststoffe, Vitamine, Mineralstoffe): ruhiges Grau, keine eigene Farbe.
    static var neutral: Color { Color(uiColor: .systemGray) }
}

/// Farb-Hilfen (rein rechnend, damit Tests sie prüfen können).
enum GPColor {
    /// Akzentfarbe der App (Orange) als Hex-Wert. Weiße Schrift darauf hat mindestens 4,5:1 Kontrast.
    static let accentHex: UInt32 = 0xD2430C
    /// GP-0360: Kobaltblau aus „Kreide und Kobalt“ (`SurfaceStyle.stage2Chalk.primaryButtonFill`), Akzent des Kerns in diesem Aussehen.
    static let cobaltHex: UInt32 = 0x2447D6

    static func uiColor(hex: UInt32) -> UIColor {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        return UIColor(red: red, green: green, blue: blue, alpha: 1)
    }

    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        let lightColor: UIColor = uiColor(hex: light)
        let darkColor: UIColor = uiColor(hex: dark)
        let provider = UIColor { traits in
            traits.userInterfaceStyle == .dark ? darkColor : lightColor
        }
        return Color(uiColor: provider)
    }

    /// Farbton in Grad (0 bis 360). Für Grau 0.
    static func hue(_ hex: UInt32) -> Double {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        let high: Double = max(red, max(green, blue))
        let low: Double = min(red, min(green, blue))
        let delta: Double = high - low
        if delta < 0.0001 { return 0 }
        var degrees: Double
        if high == red {
            degrees = 60 * ((green - blue) / delta)
        } else if high == green {
            degrees = 60 * ((blue - red) / delta + 2)
        } else {
            degrees = 60 * ((red - green) / delta + 4)
        }
        if degrees < 0 { degrees += 360 }
        return degrees
    }

    /// Kleinster Abstand zweier Farbtöne auf dem Farbkreis (0 bis 180).
    static func hueDistance(_ first: UInt32, _ second: UInt32) -> Double {
        let difference: Double = abs(hue(first) - hue(second))
        return min(difference, 360 - difference)
    }

    /// Sättigung (0 bis 1), wie im HSV-Modell.
    static func saturation(_ hex: UInt32) -> Double {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        let high: Double = max(red, max(green, blue))
        let low: Double = min(red, min(green, blue))
        return high <= 0 ? 0 : (high - low) / high
    }
}

/// Die vier Textrollen. Alle wachsen mit der eingestellten Schriftgröße (Systemschrift, keine festen Punktgrößen).
enum GPText: CaseIterable {
    /// Titel eines Blocks und die eine große Kennzahl (z. B. kcal im Ergebnis): 22 fett.
    case title
    /// Abschnitt und betonter Inhalt (Zeilen-Titel, Tasten): 17 halbfett.
    case section
    /// Inhalt: 17 normal.
    case body
    /// Zusatz: 13 normal, grau.
    case caption

    var font: Font {
        switch self {
        case .title: return .system(.title2, weight: .bold)
        case .section: return .system(.headline)
        case .body: return .system(.body)
        case .caption: return .system(.footnote)
        }
    }

    /// Nur der Zusatz ist grau; die anderen Rollen übernehmen die Schriftfarbe der Umgebung.
    var isSecondary: Bool { self == .caption }
}

private struct GPTextModifier: ViewModifier {
    let role: GPText

    @ViewBuilder
    func body(content: Content) -> some View {
        if role.isSecondary {
            content.font(role.font).monospacedDigit().foregroundStyle(Color.surfaceSecondary)
        } else {
            content.font(role.font).monospacedDigit()
        }
    }
}

/// Ruhige Kartenfläche: Polster 16 seitlich (gemeinsame linke Kante), Radius 16, kein Schatten, kein Rand.
private struct GPCardModifier: ViewModifier {
    let vertical: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, GPSpace.outer)
            .padding(.vertical, vertical)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: GPRadius.card, style: .continuous))
    }
}

/// Auswahl-Feld (z. B. „klein · normal · groß“): gewählt dunkel gefüllt mit heller Schrift, sonst neutrale Fläche.
/// Bewusst nicht Orange: eine Auswahl ist keine Hauptaktion.
private struct GPChoiceModifier: ViewModifier {
    let on: Bool

    func body(content: Content) -> AnyView {
        let shape = RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous)
        // GP-0361 (Design-Prüfung 16.12.): In „Kreide und Kobalt“ ist die Wahl hell-kobalt mit kobaltblauer Schrift und
        // feiner Kante statt schwarz gefüllt (eine Akzentfarbe, keine schweren dunklen Flächen).
        if Recipe.chalkCobaltActive() {
            let cobalt: Color = SurfaceStyle.current.accentTint.color
            return AnyView(content
                .foregroundStyle(on ? cobalt : Color.primary)
                .background(on ? cobalt.opacity(0.12) : Color(uiColor: .tertiarySystemFill), in: shape)
                .overlay(shape.strokeBorder(on ? cobalt : Color.clear, lineWidth: 1.5)))
        }
        let fill: Color = on ? Color.primary : Color(uiColor: .tertiarySystemFill)
        let text: Color = on ? Color(uiColor: .systemBackground) : Color.primary
        return AnyView(content
            .foregroundStyle(text)
            .background(fill, in: shape))
    }
}

extension View {
    /// Auswahl-Feld: gewählt dunkel, sonst neutral (`GPChoiceModifier`).
    func gpChoice(_ on: Bool) -> some View {
        modifier(GPChoiceModifier(on: on))
    }

    /// Setzt eine der vier Textrollen.
    func gpText(_ role: GPText) -> some View {
        modifier(GPTextModifier(role: role))
    }

    /// Kartenfläche nach dem Raster (seitlich 16, oben und unten `vertical`, Radius 16, ohne Schatten).
    /// Für eine einzelne Zeile `vertical: GPSpace.row`.
    func gpCard(vertical: CGFloat = GPSpace.outer) -> some View {
        modifier(GPCardModifier(vertical: vertical))
    }
}

/// Abschnitts-Überschrift mit optionaler Zweck-Zeile. Ersetzt große, farbige Titel innerhalb einer Seite.
struct GPSectionTitle: View {
    let title: String
    let detail: String?
    let trailing: String?

    init(_ title: String, detail: String? = nil, trailing: String? = nil) {
        self.title = title
        self.detail = detail
        self.trailing = trailing
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: GPSpace.tight) {
                Text(title).gpText(.section)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: GPSpace.tight)
                if let trailing {
                    Text(trailing).gpText(.caption)
                }
            }
            if let detail {
                Text(detail).gpText(.caption)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, GPSpace.tight)
    }
}

/// Kleine neutrale Marke (Radius 8), z. B. „Trainingstag“. Optional mit dem Farbpunkt eines Nährwerts.
struct GPTag: View {
    let text: String
    var systemImage: String? = nil
    var nutrient: GPNutrient? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let nutrient {
                Circle().fill(nutrient.color).frame(width: 7, height: 7)
                    .accessibilityHidden(true)
            }
            if let systemImage {
                Image(systemName: systemImage).imageScale(.small)
                    .accessibilityHidden(true)
            }
            Text(text).lineLimit(1)
        }
        .font(.system(.footnote, weight: .medium))
        .foregroundStyle(Color.surfaceSecondary)
        .padding(.horizontal, GPSpace.tight)
        .padding(.vertical, 4)
        .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: GPRadius.tag, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Dünner Fortschrittsbalken in der Farbe eines Nährwerts.
struct GPNutrientBar: View {
    let nutrient: GPNutrient
    let fraction: Double

    var body: some View {
        let clamped: Double = min(max(fraction, 0), 1)
        return ProgressView(value: clamped)
            .tint(nutrient.color)
            .z2FillAnimation(value: clamped)
            .accessibilityHidden(true)
    }
}

/// Kleine Kachel für einen Nährwert: Farbpunkt und Name als Zusatz, Wert als Abschnitt-Text. Ohne Orange.
struct GPMacroTile: View {
    let nutrient: GPNutrient
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                GPNutrientDot(nutrient: nutrient, size: 7)
                Text(nutrient.title)
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Text(value)
                .font(GPText.section.font)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(GPSpace.row)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Farbpunkt eines Nährwerts für Legenden und Zeilen.
struct GPNutrientDot: View {
    let nutrient: GPNutrient
    var size: CGFloat = 8

    var body: some View {
        Circle().fill(nutrient.color)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Tippbare Zeile mit Zeichen, Titel, Zusatz und Pfeil: gleich auf jeder Seite (Kaskaden-Zeile).
struct GPLinkRow: View {
    let systemImage: String
    let title: String
    var detail: String? = nil

    var body: some View {
        HStack(spacing: GPSpace.row) {
            Image(systemName: systemImage)
                .font(.body)
                .foregroundStyle(Color.surfaceSecondary)
                .frame(width: 26)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).gpText(.section).foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail {
                    Text(detail).gpText(.caption)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: GPSpace.tight)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
        .contentShape(Rectangle())
    }
}
