import SwiftUI
import UIKit

/// Das ganze Aussehen von Notenpult an einer Stelle: Farben, Schriften, Ecken, Linienstärken.
/// Alle Ansichten lesen nur hier (über `Stil`). Sobald der Inhaber einen Grundstil gewählt hat, wird nur
/// `NotenpultStyle.current` auf eine neue Fassung umgestellt; keine Ansicht muss geändert werden.
///
/// Gestaltungsregeln (SOLL.md Abschnitt 5, „kein KI-Look“): keine gleich runden Karten mit Schatten, keine 2×2-Kacheln,
/// keine Symbole in farbigen Kreisen, keine Verläufe, keine Emoji. Stattdessen Notenlinien, Taktstriche, Haarlinien.
struct NotenpultStyle {
    // MARK: Farben
    /// Papier: Hintergrund aller Seiten.
    var paper: Color
    /// Leicht abgesetzte Fläche (Werkzeugleiste, Eingabefelder).
    var paperShade: Color
    /// Text, fast Schwarz.
    var ink: Color
    /// Nebentext (mindestens 4,5:1 Kontrast auf `paper`).
    var muted: Color
    /// Notenlinien und Taktstriche.
    var staff: Color
    /// Feine Trennlinien.
    var hairline: Color
    /// Akzent für Markierungen, Linien und große Ziffern (Zinnoberrot).
    var accent: Color
    /// Fläche für Knöpfe mit heller Schrift. Etwas dunkler als `accent`, damit weiße Schrift 4,5:1 erreicht
    /// (#E0401F auf Weiß nur 4,3:1).
    var accentFill: Color
    /// Schrift auf `accentFill`.
    var onAccent: Color
    /// Zustand „sauber“ (Abschnitts-Streifen, Protokoll). Immer zusammen mit Zeichen oder Text, nie Farbe allein.
    var good: Color? = nil
    /// Zustand „wackelig“. Immer zusammen mit Zeichen oder Text.
    var warn: Color? = nil
    /// Abschnitts-Streifen: als Notensystem mit Taktstrichen (Volta) oder als runde Balken (Kammerton, Platz 1 v2).
    var stripPills: Bool = false

    // MARK: Schriften
    var titleDesign: Font.Design
    var titleWeight: Font.Weight
    var textDesign: Font.Design
    /// Ziffern (Tempo, Minuten).
    var figureDesign: Font.Design
    /// Eigene Schriften des Grundstils (PostScript-Namen, in Resources/Fonts, UIAppFonts). nil = Systemschrift.
    var titleFamily: String? = nil
    var textFamily: String? = nil
    /// Statische Schnitte einer eigenen Schrift je Strichstärke (PostScript-Namen). Hat Vorrang vor titleFamily/textFamily,
    /// damit leichte große Zahlen und halbfette Titel sicher den richtigen Schnitt bekommen.
    var faces: [Int: String]? = nil

    // MARK: Leichter Grundton (SOLL.md 22:55)
    /// Knöpfe als Pille (wie aktuelle Spitzen-Apps) statt fast eckig.
    var pillButtons: Bool = false
    /// Flächen leicht getönt statt mit Linie umrandet.
    var filledFrames: Bool = false
    /// Strichstärke großer Ziffern (Tempo, Minuten).
    var figureWeight: Font.Weight = .regular

    // MARK: Formen
    /// Ecken aller Flächen und Knöpfe (0 bis 2 pt).
    var corner: CGFloat
    var hairlineWidth: CGFloat
    var staffLineWidth: CGFloat
    var barLineWidth: CGFloat
    /// Dicke Linie unter dem Kopf („Pult-Kante“).
    var edgeWidth: CGFloat
    /// Seitenrand.
    var margin: CGFloat
    /// Abstand zwischen Abschnitten einer Seite.
    var gap: CGFloat
    /// Mindesthöhe großer Knöpfe.
    var buttonHeight: CGFloat

    // MARK: Schrift-Rollen (wachsen mit der eingestellten Schriftgröße)
    /// Schnitt zur Strichstärke (nächstliegender vorhandener).
    func face(_ weight: Font.Weight) -> String? {
        guard let faces, !faces.isEmpty else { return nil }
        let w = Self.numeric(weight)
        return faces.min { abs($0.key - w) < abs($1.key - w) }?.value
    }
    static func numeric(_ w: Font.Weight) -> Int {
        switch w {
        case .ultraLight: return 200
        case .thin: return 100
        case .light: return 300
        case .medium: return 500
        case .semibold: return 600
        case .bold: return 700
        case .heavy: return 800
        case .black: return 900
        default: return 400
        }
    }

    func title(_ style: Font.TextStyle = .largeTitle) -> Font {
        if let f = face(titleWeight) { return Font.custom(f, size: Self.baseSize(style), relativeTo: style) }
        if let f = titleFamily { return Font.custom(f, size: Self.baseSize(style), relativeTo: style).weight(titleWeight) }
        return .system(style, design: titleDesign, weight: titleWeight)
    }
    func text(_ style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        if let f = face(weight) { return Font.custom(f, size: Self.baseSize(style), relativeTo: style) }
        if let f = textFamily { return Font.custom(f, size: Self.baseSize(style), relativeTo: style).weight(weight) }
        return .system(style, design: textDesign, weight: weight)
    }
    func figure(_ style: Font.TextStyle = .largeTitle, weight: Font.Weight? = nil) -> Font {
        let weight = weight ?? figureWeight
        if let f = face(weight) { return Font.custom(f, size: Self.baseSize(style), relativeTo: style).monospacedDigit() }
        if let f = titleFamily { return Font.custom(f, size: Self.baseSize(style), relativeTo: style).weight(weight).monospacedDigit() }
        return Font.system(style, design: figureDesign, weight: weight).monospacedDigit()
    }
    /// Sehr große Ziffer mit fester Grundgröße (wächst mit der Schriftgröße mit), z. B. das heutige Tempo auf dem Pult.
    func figure(size: CGFloat, weight: Font.Weight = .light) -> Font {
        if let f = face(weight) { return Font.custom(f, size: size, relativeTo: .largeTitle).monospacedDigit() }
        return Font.system(size: size, weight: weight, design: figureDesign).monospacedDigit()
    }
    /// Kleine Überschrift über einem Abschnitt (wie eine Satzbezeichnung im Notentext).
    var label: Font { text(.caption, weight: .semibold) }

    /// Grundgrößen der Apple-Textstile (Standard-Schriftgröße), wachsen über `relativeTo` mit.
    static func baseSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline, .body: return 17
        case .callout: return 16
        case .subheadline: return 15
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        @unknown default: return 17
        }
    }

    /// Vorläufiger Grundstil (14.12.2026): weißes Papier, fast schwarze Schrift, Zinnoberrot, dünne Linien, fast eckig.
    static let vorlaeufig = NotenpultStyle(
        paper: .np(0xFFFFFF, 0x111111),
        paperShade: .np(0xF4F4F2, 0x1C1C1C),
        ink: .np(0x161616, 0xF0F0F0),
        muted: .np(0x5A5A5A, 0xB2B2B2),
        staff: .np(0x2A2A2A, 0xBDBDBD),
        hairline: .np(0xD8D8D8, 0x3A3A3A),
        accent: .np(0xE0401F, 0xFF6A4A),
        accentFill: .np(0xC8361A, 0xE0401F),
        onAccent: .np(0xFFFFFF, 0xFFFFFF),
        titleDesign: .serif,
        titleWeight: .semibold,
        textDesign: .default,
        figureDesign: .serif,
        corner: 2,
        hairlineWidth: 0.5,
        staffLineWidth: 1,
        barLineWidth: 1.5,
        edgeWidth: 3,
        margin: 16,
        gap: 28,
        buttonHeight: 50
    )

    /// Grundstil „Volta“ (v2, leicht und modern nach SOLL.md 22:55/23:00, entwuerfe/v2/stile.json): reines Weiß, kühles Hellgrau
    /// für Flächen, Mona Sans mit großen leichten Ziffern, Tomatenrot nur für „jetzt dran“, Knöpfe als dunkle Pille, feine Linien.
    static let volta: NotenpultStyle = {
        var s = vorlaeufig
        s.paper = .np(0xFFFFFF, 0x0E1114)
        s.paperShade = .np(0xF4F6F8, 0x1A1E23)
        s.ink = .np(0x0F1419, 0xF2F4F6)
        s.muted = .np(0x5B6470, 0xA3ACB7)
        s.staff = .np(0xB9C1CB, 0x46505B)
        s.hairline = .np(0xE3E7EC, 0x2A3038)
        s.accent = .np(0xFF5B3A, 0xFF7A5E)
        // Hauptknopf als dunkle Pille: weiße Schrift erreicht so sicher 4,5:1 (Tomatenrot auf Weiß nur ca. 3:1).
        s.accentFill = .np(0x0F1419, 0xF2F4F6)
        s.onAccent = .np(0xFFFFFF, 0x0E1114)
        s.titleDesign = .default
        s.figureDesign = .default
        s.titleWeight = .semibold
        s.figureWeight = .light
        s.faces = [300: "MonaSans-Light", 400: "MonaSans-Regular", 500: "MonaSans-Medium", 600: "MonaSans-SemiBold"]
        s.corner = 20
        s.hairlineWidth = 1
        s.staffLineWidth = 1
        s.barLineWidth = 1
        s.edgeWidth = 1
        s.margin = 20
        s.buttonHeight = 54
        s.pillButtons = true
        s.filledFrames = true
        return s
    }()

    /// Grundstil „Kammerton“ (Platz 1, Einigung Claude + Astra nach Runde 2, entwuerfe/abstimmung.md, 15.12.2026):
    /// kühles Hellgrau als Grund, weiße Flächen darauf, Readex Pro mit großen leichten Ziffern, klares Blau führt,
    /// Dunkelgrau = sauber, Bernstein = wackelig. Blau #2A62EB statt #2E6BFF, damit weiße Schrift sicher 5:1 erreicht.
    static let kammerton: NotenpultStyle = {
        var s = volta
        s.paper = .np(0xF3F5F8, 0x0B0E13)
        s.paperShade = .np(0xFFFFFF, 0x161A21)
        s.ink = .np(0x10151C, 0xF1F3F6)
        s.muted = .np(0x56606D, 0x9AA4B1)
        s.staff = .np(0xC3CAD3, 0x3A424D)
        s.hairline = .np(0xDFE4EA, 0x262C35)
        s.accent = .np(0x2A62EB, 0x6B97FF)
        s.accentFill = .np(0x2A62EB, 0x6B97FF)
        s.onAccent = .np(0xFFFFFF, 0x0B0E13)
        s.good = .np(0x3B4350, 0xC9D0D9)
        s.warn = .np(0xE39B12, 0xF0B23A)
        s.faces = [300: "ReadexPro-Light", 400: "ReadexPro-Regular", 500: "ReadexPro-Medium", 600: "ReadexPro-SemiBold"]
        s.corner = 16
        s.stripPills = true
        return s
    }()

    /// Gültiger Stil: Kammerton. Vorbereitete Alternative „Volta“ (Weiß, Tomatenrot, Notensystem-Streifen) per Startargument
    /// `-stil volta` (Bildschirmfotos der Alternativen, BEGRUENDUNG.md). Ein Wechsel für alle: nur hier umstellen.
    static let current: NotenpultStyle = {
        switch UserDefaults.standard.string(forKey: "stil") {
        case "volta": return volta
        default: return kammerton
        }
    }()

    /// Farbe für einen Abschnitts-Zustand (Stile ohne eigene Zustandsfarben: Tinte, Akzent, Grau).
    func color(_ status: SectionStatus) -> Color {
        switch status {
        case .clean: return good ?? ink
        case .shaky: return warn ?? accent
        case .open: return muted
        }
    }
}

/// Kurzer Zugriff für alle Ansichten.
let Stil = NotenpultStyle.current

extension Color {
    /// Farbe mit Fassung für den dunklen Modus.
    static func np(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

// MARK: - Knöpfe

/// Großer Knopf im Stil der App: fast eckig, ohne Schatten, ohne Verlauf.
struct PultButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }
    var kind: Kind = .primary
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(.body, weight: .semibold))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Stil.buttonHeight)
            .padding(.horizontal, 12)
            .foregroundStyle(kind == .primary ? Stil.onAccent : Stil.ink)
            .background(
                RoundedRectangle(cornerRadius: Stil.pillButtons ? Stil.buttonHeight / 2 : Stil.corner, style: .continuous)
                    .fill(kind == .primary ? Stil.accentFill : (Stil.filledFrames ? Stil.paperShade : Stil.paper))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Stil.pillButtons ? Stil.buttonHeight / 2 : Stil.corner, style: .continuous)
                    .stroke(kind == .primary || Stil.filledFrames ? Color.clear : Stil.ink, lineWidth: Stil.staffLineWidth)
            )
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == PultButtonStyle {
    static var pult: PultButtonStyle { PultButtonStyle(kind: .primary) }
    static var pultSecondary: PultButtonStyle { PultButtonStyle(kind: .secondary) }
}

/// Textknopf in Akzentfarbe, unterstrichen wie ein Verweis im Notentext.
struct PultLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(.subheadline, weight: .semibold))
            .foregroundStyle(Stil.accent)
            .underline(true, color: Stil.accent.opacity(0.5))
            .opacity(configuration.isPressed ? 0.6 : 1)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == PultLinkStyle {
    static var pultLink: PultLinkStyle { PultLinkStyle() }
}

// MARK: - Kleine Bausteine

/// Feine Trennlinie über die ganze Breite.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Stil.hairline).frame(height: Stil.hairlineWidth)
            .accessibilityHidden(true)
    }
}

/// Linie unter dem Kopf: im leichten Grundstil eine feine Haarlinie, im alten Stil die dicke Kante des Notenpults.
struct DeskEdge: View {
    var body: some View {
        Rectangle().fill(Stil.edgeWidth > 1 ? Stil.ink : Stil.hairline).frame(height: Stil.edgeWidth)
            .accessibilityHidden(true)
    }
}

/// Kleine Überschrift über einem Abschnitt, in normaler Schreibweise (DESIGN_STANDARD 3: keine Versal-Etiketten).
struct PultLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Stil.text(.subheadline, weight: .medium))
            .foregroundStyle(Stil.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seitentitel in der Titelschrift des Grundstils.
struct PultTitle: View {
    let text: String
    var style: Font.TextStyle = .largeTitle
    init(_ text: String, style: Font.TextStyle = .largeTitle) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text)
            .font(Stil.title(style))
            .foregroundStyle(Stil.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeile „Begriff … Wert“ mit Haarlinie darunter.
struct FactLine: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(label).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                Spacer(minLength: 12)
                Text(value).font(Stil.text(.body, weight: .medium)).foregroundStyle(Stil.ink)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 10)
            Hairline()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Schwierigkeit 1 bis 5 als kleine Quadrate (keine Sterne).
struct DifficultyMarks: View {
    let value: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { index in
                Rectangle()
                    .fill(index <= value ? Stil.ink : Color.clear)
                    .overlay(Rectangle().stroke(Stil.ink, lineWidth: Stil.hairlineWidth * 2))
                    .frame(width: 7, height: 7)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("a11y.difficulty", value))
    }
}

extension View {
    /// Papier-Hintergrund über die ganze Fläche.
    func pultBackground() -> some View {
        background(Stil.paper.ignoresSafeArea())
    }

    /// Rand links und rechts.
    func pultMargins() -> some View {
        padding(.horizontal, Stil.margin)
    }

    /// Feiner Rahmen mit fast eckigen Ecken (statt Karte mit Schatten).
    func pultFrame(padding: CGFloat = 12) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Stil.filledFrames ? Stil.paperShade : Color.clear, in: RoundedRectangle(cornerRadius: Stil.corner, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Stil.corner, style: .continuous).stroke(Stil.filledFrames ? Color.clear : Stil.hairline, lineWidth: 1))
    }
}
