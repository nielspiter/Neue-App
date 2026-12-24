import SwiftUI
import UIKit
import PhotoCore

// Zentrale Stil-Werte von Autolupe (Bauvorlage `entwuerfe/theme-platz1.md`, Grundstil „Prüfbericht“, Platz 1).
// Alle Bildschirme nehmen Farben, Schriften, Radien und Linien NUR von hier. Ein Wechsel auf einen der anderen
// vier Grundstile (`entwuerfe/entwuerfe.json → stile[].vars`) betrifft nur diese Datei.
// Gewählt wird der Stil über `LupeStil.current` (Standard: Prüfbericht; zum Ausprobieren Startargument `-al.stil nachtgarage`).

/// Grundstile. Seit 14.12.2026 23:05 (SOLL 22:55 „leicht und modern“, 23:00 „kein Beige“) gilt Runde v2:
/// Frischluft (Platz 1 nach blinder Prüfung 14.12. ~23:40, `entwuerfe/bewertung-v2.md`), Signal, Glasklar. Die fünf alten Stile (`entwuerfe/alt/`) bleiben zum Vergleich.
enum LupeStil: String, CaseIterable, Sendable {
    case signal
    case glasklar
    case frischluft
    case pruefbericht
    case nachtgarage
    case plakette
    case technikzeichnung
    case kennzeichen

    static let key = "al.stil"

    static var current: LupeStil {
        LupeStil(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .frischluft
    }
}

/// Farb-Paar hell/dunkel als Hex-Werte.
struct LupeHex: Sendable {
    let light: UInt32
    let dark: UInt32

    init(_ light: UInt32, _ dark: UInt32) {
        self.light = light
        self.dark = dark
    }

    init(_ both: UInt32) {
        self.light = both
        self.dark = both
    }

    var color: Color {
        let light = light
        let dark = dark
        return Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Schrift-Rangordnung (mindestens drei Stufen, Dynamic Type über `relativeTo`).
enum LupeType: Sendable {
    /// Auto-Name auf dem Start (Titelschrift 34).
    case hero
    /// Seitentitel, Urteil im Bericht (Titelschrift 30).
    case title
    /// Befundzahl auf dem Start (Titelschrift 44).
    case figure
    /// Spaltenkopf im Vergleich, Stationsname (Titelschrift 20).
    case head
    /// Zeilentitel (Grundschrift 17 fett).
    case rowTitle
    /// Grundtext (15).
    case body
    /// Grundtext betont (15 halbfett).
    case bodyStrong
    /// Nebentext (13, nie kleiner).
    case note
    /// Nebentext betont (13 halbfett).
    case noteStrong
    /// Feldbeschriftung („VERHANDLUNGSSPANNE“; 11 halbfett, Versalien, gesperrt).
    case label
    /// Zahlen, FIN, Euro (Festbreite 15).
    case mono
    /// Große Zahlen (Festbreite 26).
    case monoBig
    /// Kleine Zahlen (Festbreite 13).
    case monoSmall
    /// Knopf-Beschriftung (17 fett).
    case button
    /// Reiter der Menüleiste (12 halbfett).
    case tab

    enum Family { case head, body, mono }

    var family: Family {
        switch self {
        case .hero, .title, .figure, .head: return .head
        case .mono, .monoBig, .monoSmall: return .mono
        default: return .body
        }
    }

    var size: CGFloat {
        switch self {
        case .hero: return 34
        case .title: return 30
        case .figure: return 44
        case .head: return 20
        case .rowTitle: return 17
        case .body, .bodyStrong: return 15
        case .note, .noteStrong: return 13
        case .label: return 11
        case .mono: return 15
        case .monoBig: return 26
        case .monoSmall: return 13
        case .button: return 17
        case .tab: return 12
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .hero, .figure: return .largeTitle
        case .title: return .title
        case .head, .monoBig: return .title2
        case .rowTitle, .button: return .headline
        case .body, .bodyStrong, .mono: return .subheadline
        case .note, .noteStrong, .monoSmall: return .footnote
        case .label, .tab: return .caption2
        }
    }

    var weight: Font.Weight {
        switch self {
        case .hero, .title, .figure, .head, .rowTitle, .button: return .bold
        case .bodyStrong, .noteStrong, .label, .tab: return .semibold
        default: return .regular
        }
    }

    /// Größte Stufe der iPhone-Schriftgröße, bis zu der diese Schrift mitwächst. Titel sind schon groß; ohne Grenze
    /// brächen lange Wörter mitten im Wort um.
    var largestSize: DynamicTypeSize {
        switch self {
        case .hero, .title, .figure, .monoBig: return .xxxLarge
        case .head, .button: return .accessibility1
        case .rowTitle: return .accessibility2
        default: return .accessibility3
        }
    }

    /// Versalien: Titel und Feldbeschriftungen; Zahlen und Fließtext nie.
    var isCaps: Bool {
        switch self {
        case .hero, .title, .head, .label: return true
        default: return false
        }
    }
}

/// Alle Werte eines Grundstils.
struct LupeStyle: Sendable {
    let stil: LupeStil

    // Farben (CSS-Variablen der Entwürfe)
    let bgHex: LupeHex      // --bg    Bildschirmgrund
    let fgHex: LupeHex      // --fg    Text, Linien der Draufsicht, aktive Reiter
    let muteHex: LupeHex    // --mute  Nebentext (Kontrast ≥ 7:1)
    let acHex: LupeHex      // --ac    Befund „auffällig“, Spanne, Knopf „Besichtigung starten“
    let onAcHex: LupeHex    // --onac  Schrift auf dem Akzent
    let cardHex: LupeHex    // --card  Feldkästen ohne Schatten
    let lineHex: LupeHex    // --line  Rahmen, Tabellenlinien
    let softHex: LupeHex    // --soft  Leerfelder, Bänder
    let camHex: LupeHex     // --cam   Sucherfläche
    let onCamHex: LupeHex   // --oncam Text auf dem Sucher

    /// PostScript-Vorsilbe der Grundschrift; `nil` = Systemschrift.
    let bodyFont: String?
    /// PostScript-Name der Titelschrift; `nil` = Systemschrift, schmal.
    let headFont: String?
    /// PostScript-Name der Festbreiten-Schrift; `nil` = Systemschrift mit gleich breiten Ziffern.
    let monoFont: String?
    /// Titel in Versalien.
    let caps: Bool
    /// Laufweite der Feldbeschriftung in em.
    let labelTrackingEm: CGFloat

    /// Ecken aller Flächen und Knöpfe (`--radius`).
    let radius: CGFloat
    /// Rahmen (`--lw`).
    let border: CGFloat
    /// Leichter, moderner Stil (v2): Systemschrift ohne Schmalschnitt, leichtere Titel, Feldbeschriftung ohne Versalien.
    var light = false
    /// Strichfarbe der Zeichnungen (Draufsicht, Räder); `nil` = Textfarbe.
    var drawHex: LupeHex?
    /// Gefüllte Hervorhebung (statt dunkler Bänder); `nil` = Textfarbe auf Grund.
    var inkHex: LupeHex?
    var onInkHex: LupeHex?
    /// Warnfarbe für echte Mängel (v2.2: getrennt vom Marken-Akzent); `nil` = Akzent.
    var warnHex: LupeHex?
    /// Grün der Knöpfe und erledigten Kreise (etwas heller als das Textgrün `ac`); `nil` = Akzent.
    var btnHex: LupeHex?
    /// Gefüllter Befund-Punkt auf dem Auto und Ring auf dem Foto; `nil` = Warnfarbe.
    var pinHex: LupeHex?
    /// Unauffällige Station auf dem Auto.
    var dotHex: LupeHex?
    /// Rand offener Kreise in den Checklisten.
    var ringHex: LupeHex?
    /// Auswahl im Kapsel-Schalter.
    var thumbHex: LupeHex?
    /// Zarte Fläche zur Warnfarbe (Spannen, Zonen); `nil` = `soft`.
    var warnSoftHex: LupeHex?
    /// Tabellenlinien.
    let hairline: CGFloat = 1
    /// Strichstärke der eigenen Symbole.
    let glyphStroke: CGFloat = 2
    /// Seitenrand.
    let margin: CGFloat = 16

    var bg: Color { bgHex.color }
    var fg: Color { fgHex.color }
    var mute: Color { muteHex.color }
    var ac: Color { acHex.color }
    var onAc: Color { onAcHex.color }
    var card: Color { cardHex.color }
    var line: Color { lineHex.color }
    var soft: Color { softHex.color }
    var cam: Color { camHex.color }
    var onCam: Color { onCamHex.color }
    var draw: Color { (drawHex ?? fgHex).color }
    var ink: Color { (inkHex ?? fgHex).color }
    var onInk: Color { (onInkHex ?? bgHex).color }
    var warn: Color { (warnHex ?? acHex).color }
    var warnSoft: Color { (warnSoftHex ?? softHex).color }
    var btn: Color { (btnHex ?? acHex).color }
    var pin: Color { (pinHex ?? warnHex ?? acHex).color }
    var dot: Color { (dotHex ?? lineHex).color }
    var ring: Color { (ringHex ?? muteHex).color }
    var thumb: Color { (thumbHex ?? cardHex).color }
    /// Grund von Profil, Fragebogen und Bezahlseite: hell wie bisher die Kartenfarbe, dunkel der Bildschirmgrund, damit sich
    /// die Karten des Kerns in beiden abheben.
    var profileBg: Color { light ? LupeHex(cardHex.light, bgHex.dark).color : card }
    /// Fester Abstand zwischen zwei Gruppen auf einem Bildschirm.
    let groupGap: CGFloat = 28

    /// Gewählter Grundstil (einmal beim Start gelesen).
    static let current = LupeStyle.make(LupeStil.current)

    // MARK: Schrift

    func font(_ type: LupeType) -> Font {
        switch type.family {
        case .head:
            if let headFont { return Font.custom(headFont, size: type.size, relativeTo: type.textStyle) }
            if light { return Font.system(type.textStyle, design: .default, weight: lightWeight(type)) }
            return Font.system(type.textStyle, design: .default, weight: type.weight).width(.condensed)
        case .mono:
            if let monoFont { return Font.custom(monoFont, size: type.size, relativeTo: type.textStyle) }
            if light { return Font.system(type.textStyle, design: .default, weight: type == .monoBig ? .light : .regular).monospacedDigit() }
            return Font.system(type.textStyle, design: .monospaced, weight: type.weight)
        case .body:
            // v2.3 (Prüfer Nr. 3): Feldbeschriftungen im leichten Stil 13 pt statt 11 pt.
            if light, type == .label { return Font.system(.footnote, design: .default, weight: .medium) }
            if let bodyFont {
                return Font.custom("\(bodyFont)-\(Self.weightName(type.weight))", size: type.size, relativeTo: type.textStyle)
            }
            return Font.system(type.textStyle, design: .default, weight: light ? lightWeight(type) : type.weight)
        }
    }

    /// Leichte Rangordnung: große Zahlen leicht, Titel halbfett, Knöpfe halbfett.
    private func lightWeight(_ type: LupeType) -> Font.Weight {
        switch type {
        case .figure: return .light
        case .hero, .title, .head, .rowTitle, .button, .bodyStrong, .noteStrong: return .semibold
        case .label, .tab: return .medium
        default: return .regular
        }
    }

    func tracking(_ type: LupeType) -> CGFloat { type == .label ? labelTrackingEm * type.size : 0 }

    func uppercased(_ type: LupeType) -> Bool {
        (type == .label && !light) || (caps && type.isCaps)
    }

    /// Schnitte der eingebetteten Grundschrift (Resources/Fonts).
    private static func weightName(_ weight: Font.Weight) -> String {
        switch weight {
        case .bold, .heavy, .black: return "Bold"
        case .semibold: return "SemiBold"
        case .medium: return "Medium"
        default: return "Regular"
        }
    }

    // MARK: Die Grundstile

    static func make(_ stil: LupeStil) -> LupeStyle {
        switch stil {
        // v2 „leicht und modern“: Systemschrift (SF Pro), feine helle Linien, weiche Ecken, ein Akzent.
        case .signal:
            return LupeStyle(
                stil: stil,
                bgHex: LupeHex(0xF6F7F9, 0x0E1117), fgHex: LupeHex(0x0D1320, 0xF1F3F6), muteHex: LupeHex(0x5E6675, 0xA4ACBA),
                acHex: LupeHex(0xF0442C, 0xFF6A52), onAcHex: LupeHex(0xFFFFFF), cardHex: LupeHex(0xFFFFFF, 0x171B23),
                lineHex: LupeHex(0xE3E6EB, 0x2A303B), softHex: LupeHex(0xEEF0F3, 0x222833), camHex: LupeHex(0x0E1116, 0x000000),
                onCamHex: LupeHex(0xFFFFFF),
                bodyFont: nil, headFont: nil, monoFont: nil, caps: false, labelTrackingEm: 0.01, radius: 18, border: 1,
                light: true, drawHex: LupeHex(0xA7AFBD, 0x5C6575), inkHex: LupeHex(0xFFEDEA, 0x3A1A14), onInkHex: LupeHex(0xB4260F, 0xFFB4A6),
                warnHex: LupeHex(0xC8321E, 0xFF7A66), warnSoftHex: LupeHex(0xFFE7E3, 0x3A1A14)
            )
        case .glasklar:
            return LupeStyle(
                stil: stil,
                bgHex: LupeHex(0xF3F5FB, 0x0F1020), fgHex: LupeHex(0x11142A, 0xF0F1FA), muteHex: LupeHex(0x5D6380, 0xA6ABC6),
                acHex: LupeHex(0x5B47F5, 0x8A7BFF), onAcHex: LupeHex(0xFFFFFF), cardHex: LupeHex(0xFFFFFF, 0x181A2E),
                lineHex: LupeHex(0xE2E5F1, 0x2B2E48), softHex: LupeHex(0xECEFF8, 0x23263D), camHex: LupeHex(0x0E1116, 0x000000),
                onCamHex: LupeHex(0xFFFFFF),
                bodyFont: nil, headFont: nil, monoFont: nil, caps: false, labelTrackingEm: 0.01, radius: 20, border: 1,
                light: true, drawHex: LupeHex(0xA5AACB, 0x5A5F80), inkHex: LupeHex(0xEEEBFF, 0x26215A), onInkHex: LupeHex(0x3A28C9, 0xC9C1FF),
                warnHex: LupeHex(0xD33A2F, 0xFF6F63), warnSoftHex: LupeHex(0xFFE9E7, 0x3A1C1A)
            )
        case .frischluft:
            return LupeStyle(
                stil: stil,
                bgHex: LupeHex(0xFFFFFF, 0x0C1214), fgHex: LupeHex(0x101820, 0xEEF3F5), muteHex: LupeHex(0x55636B, 0xA3B0B7),
                // Textgrün #007A64 (5,3:1 auf Weiß), Knopfgrün #00846C (weiße Schrift 4,65:1;
                // das hellere #008F75 aus Autolupe-D5 käme nur auf 4,05:1).
                acHex: LupeHex(0x007A64, 0x2FD1B5), onAcHex: LupeHex(0xFFFFFF, 0x0C1214), cardHex: LupeHex(0xF5F8F9, 0x161E21),
                lineHex: LupeHex(0xE1E7EA, 0x2A363B), softHex: LupeHex(0xEEF3F5, 0x1E282C), camHex: LupeHex(0x0E1116, 0x000000),
                onCamHex: LupeHex(0xFFFFFF),
                bodyFont: nil, headFont: nil, monoFont: nil, caps: false, labelTrackingEm: 0.01, radius: 16, border: 1,
                light: true, drawHex: LupeHex(0x20303A, 0xB4C4CB), inkHex: LupeHex(0xE3F6F2, 0x123A33), onInkHex: LupeHex(0x006B5A, 0x9FE8DA),
                warnHex: LupeHex(0xD92D20, 0xFF7468), btnHex: LupeHex(0x00846C, 0x2FD1B5), pinHex: LupeHex(0xD92D20, 0xD63226),
                dotHex: LupeHex(0x84949D, 0x5B6C74), ringHex: LupeHex(0x7C8C95, 0x7C8C95), thumbHex: LupeHex(0xFFFFFF, 0x3A484E),
                warnSoftHex: LupeHex(0xFFE9E7, 0x3A1C1A)
            )
        case .pruefbericht:
            return LupeStyle(
                stil: stil,
                bgHex: LupeHex(0xF5F6F7, 0x15181B), fgHex: LupeHex(0x0F1114, 0xEEF0F2), muteHex: LupeHex(0x4C535C, 0xA3AAB3),
                acHex: LupeHex(0xD9381E, 0xFF5A30), onAcHex: LupeHex(0xFFFFFF, 0x15181B), cardHex: LupeHex(0xFFFFFF, 0x1E2226),
                lineHex: LupeHex(0x0F1114, 0xEEF0F2), softHex: LupeHex(0xDADDE1, 0x2C3238), camHex: LupeHex(0x131518, 0x000000),
                onCamHex: LupeHex(0xFFFFFF),
                bodyFont: "BaiJamjuree", headFont: "Antonio-Bold", monoFont: "FragmentMono-Regular", caps: true,
                labelTrackingEm: 0.08, radius: 2, border: 1.5
            )
        // Die übrigen vier Stile nur zum Ausprobieren, mit Systemschrift (ihre Schriften sind nicht eingebettet).
        case .nachtgarage:
            return LupeStyle(
                stil: stil,
                bgHex: LupeHex(0x121417), fgHex: LupeHex(0xECEEF0), muteHex: LupeHex(0xA1A9B3), acHex: LupeHex(0xFFC83D),
                onAcHex: LupeHex(0x121417), cardHex: LupeHex(0x1C1F23), lineHex: LupeHex(0x5A626C), softHex: LupeHex(0x2B3036),
                camHex: LupeHex(0x000000), onCamHex: LupeHex(0xFFFFFF),
                bodyFont: nil, headFont: nil, monoFont: nil, caps: true, labelTrackingEm: 0.04, radius: 4, border: 1
            )
        case .plakette:
            return LupeStyle(
                stil: stil,
                bgHex: LupeHex(0xFFFFFF, 0x16121A), fgHex: LupeHex(0x16121A, 0xF4EEF6), muteHex: LupeHex(0x5A5160, 0xB3A9B8),
                acHex: LupeHex(0xE8257A, 0xFF5A9E), onAcHex: LupeHex(0xFFFFFF, 0x16121A), cardHex: LupeHex(0xFFEAF3, 0x241C29),
                lineHex: LupeHex(0x16121A, 0xF4EEF6), softHex: LupeHex(0xFFD2E5, 0x3A2A40), camHex: LupeHex(0x16121A, 0x000000),
                onCamHex: LupeHex(0xFFFFFF),
                bodyFont: nil, headFont: nil, monoFont: nil, caps: false, labelTrackingEm: 0.02, radius: 14, border: 2.5
            )
        case .technikzeichnung:
            return LupeStyle(
                stil: stil,
                bgHex: LupeHex(0xFFFFFF, 0x0B1B33), fgHex: LupeHex(0x0B1B33, 0xE6ECF5), muteHex: LupeHex(0x46566C, 0xA7B4C6),
                acHex: LupeHex(0xD1007A, 0xFF5AB0), onAcHex: LupeHex(0xFFFFFF, 0x0B1B33), cardHex: LupeHex(0xFFFFFF, 0x13264A),
                lineHex: LupeHex(0x0B1B33, 0xE6ECF5), softHex: LupeHex(0xE1E8F1, 0x24365A), camHex: LupeHex(0x0B1B33, 0x000000),
                onCamHex: LupeHex(0xFFFFFF),
                bodyFont: nil, headFont: nil, monoFont: nil, caps: true, labelTrackingEm: 0.07, radius: 0, border: 1
            )
        case .kennzeichen:
            return LupeStyle(
                stil: stil,
                bgHex: LupeHex(0xFFFFFF, 0x0A0A0A), fgHex: LupeHex(0x0A0A0A, 0xF2F2F2), muteHex: LupeHex(0x3E4651, 0xAEB5BF),
                acHex: LupeHex(0x0039A6, 0x6E9BFF), onAcHex: LupeHex(0xFFFFFF, 0x0A0A0A), cardHex: LupeHex(0xFFFFFF, 0x161616),
                lineHex: LupeHex(0x0A0A0A, 0xF2F2F2), softHex: LupeHex(0xE3E6EA, 0x2A2D31), camHex: LupeHex(0x0A0A0A, 0x000000),
                onCamHex: LupeHex(0xFFFFFF),
                bodyFont: nil, headFont: nil, monoFont: nil, caps: true, labelTrackingEm: 0.02, radius: 6, border: 2.5
            )
        }
    }
}

/// Kurzname für die Bildschirme: `Lupe.ac`, `Lupe.font(.note)` …
let Lupe = LupeStyle.current

// MARK: - Bausteine aus den Stil-Werten

struct LupeTextModifier: ViewModifier {
    let type: LupeType

    func body(content: Content) -> some View {
        content
            .font(Lupe.font(type))
            .textCase(Lupe.uppercased(type) ? .uppercase : nil)
            .tracking(Lupe.tracking(type))
            .dynamicTypeSize(...type.largestSize)
    }
}

/// Zwei Dinge nebeneinander; bei sehr großer Schrift untereinander, damit keine Wörter zerbrechen.
struct LupeStack<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 8
    /// Ausrichtung, wenn untereinander.
    var stacked: HorizontalAlignment = .leading
    @ViewBuilder var content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: stacked, spacing: spacing) { content }
                .frame(maxWidth: .infinity, alignment: stacked == .center ? .center : .leading)
        } else {
            HStack(alignment: alignment, spacing: spacing) { content }
        }
    }
}

/// Abstand zwischen links und rechts in einer `LupeStack`-Zeile; untereinander fällt er weg.
struct LupeSpacer: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
    }
}

extension View {
    /// Schrift-Rangstufe aus dem Stil (Schrift, Versalien, Laufweite).
    func lupe(_ type: LupeType) -> some View { modifier(LupeTextModifier(type: type)) }

    /// Fläche des Bildschirms (Hintergrund bis unter die Leisten).
    func lupeScreen() -> some View {
        background(Lupe.bg.ignoresSafeArea())
    }

    /// Deckender Streifen hinter Uhr und Batterie: Seiten ohne Kopfleiste rollen sonst sichtbar darunter durch.
    func lupeTopBar(_ color: Color = Lupe.bg) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }

    /// Feldkasten: Fläche mit Rahmen, ohne Schatten.
    func lupeBox(fill: Color? = nil, stroke: Color? = nil, dashed: Bool = false) -> some View {
        let shape = RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous)
        return background(fill ?? Lupe.card, in: shape)
            .overlay {
                shape.strokeBorder(stroke ?? Lupe.line, style: StrokeStyle(lineWidth: Lupe.border, dash: dashed ? [5, 4] : []))
            }
    }
}

/// Tabellenlinie (1 pt) oder Rahmenlinie (1,5 pt).
struct LupeRule: View {
    var thick = false
    var color: Color?

    var body: some View {
        Rectangle()
            .fill(color ?? Lupe.line)
            .frame(height: thick ? Lupe.border : Lupe.hairline)
            .accessibilityHidden(true)
    }
}

/// Feldbeschriftung über einem Wert.
struct FieldLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).lupe(.label).foregroundStyle(Lupe.mute)
    }
}

/// Knopf-Arten: Akzent (Zinnober), Block (Schwarz), Rahmen.
enum LupeButtonKind {
    case accent
    case block
    case frame
}

struct LupeButtonStyle: ButtonStyle {
    var kind: LupeButtonKind = .block
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        LupeButtonBody(configuration: configuration, kind: kind, compact: compact)
    }
}

private struct LupeButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let kind: LupeButtonKind
    let compact: Bool
    @Environment(\.isEnabled) private var isEnabled

    private var fill: Color {
        guard isEnabled else { return Lupe.soft }
        switch kind {
        case .accent: return Lupe.btn
        case .block: return Lupe.ink
        case .frame: return Lupe.soft
        }
    }

    /// Gesperrt: ruhiger Grund, Schrift bleibt gut lesbar (über 5:1) statt durchsichtig zu werden.
    private var text: Color {
        guard isEnabled else { return Lupe.mute }
        switch kind {
        case .accent: return Lupe.onAc
        case .block: return Lupe.onInk
        case .frame: return Lupe.fg
        }
    }

    var body: some View {
        // DESIGN_STANDARD §1: im leichten Stil Pillenform (halbe Knopfhöhe als Radius).
        let shape = RoundedRectangle(cornerRadius: Lupe.light ? (compact ? 22 : 26) : Lupe.radius, style: .continuous)
        configuration.label
            .lupe(.button)
            .foregroundStyle(text)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: compact ? 44 : 52)
            .background(fill, in: shape)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(shape)
    }
}

/// Kleiner Rahmen-Knopf („FIN prüfen“, „PDF“).
struct LupeChipStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Lupe.font(.noteStrong))
            .foregroundStyle(Lupe.fg)
            .padding(.horizontal, Lupe.light ? 14 : 10)
            .frame(minHeight: 44)
            .background(Lupe.light ? Lupe.bg : Lupe.card, in: RoundedRectangle(cornerRadius: Lupe.light ? 22 : Lupe.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Lupe.light ? 22 : Lupe.radius, style: .continuous).strokeBorder(Lupe.line, lineWidth: Lupe.border))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Rectangle())
    }
}

/// Bildschirm-Kopf: Feldbeschriftung oben, Titel darunter, optional etwas rechts.
struct LupeHeader<Trailing: View>: View {
    let label: String
    let title: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 12) {
                FieldLabel(label)
                Spacer(minLength: 8)
                trailing
            }
            if let title {
                Text(title).lupe(.title).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }
}

extension LupeHeader where Trailing == EmptyView {
    init(label: String, title: String?) {
        self.label = label
        self.title = title
        self.trailing = EmptyView()
    }
}
