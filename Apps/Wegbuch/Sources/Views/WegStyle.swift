import SwiftUI
import UIKit
import PhotoCore

// Zentrale Stil-Werte von Wegbuch (Bauvorlage `entwuerfe/theme-platz1.md`).
// Alle Bildschirme nehmen Farben, Schriften, Radien und Linien NUR von hier. Ein Wechsel des Grundstils
// (die übrigen vier Stile aus `entwuerfe/entwuerfe.json → stile[].vars`) betrifft damit nur diese Datei.
// Gewählt wird der Stil über `WegStil.current` (Standard: Leicht nach `koordination/DESIGN_STANDARD.md`;
// zum Ausprobieren eines älteren Stils `-wb.stil kassenbuch` als Startargument).

/// Grundstile. Standard ist „Leicht“ (Design-Standard des Inhabers 14.12.2026: weiß/kühles Grau, Kobaltblau,
/// Systemschrift, feine Linien, Pillen-Knöpfe). Die fünf Stile der Entwurfsrunde bleiben zum Vergleich erhalten.
enum WegStil: String, CaseIterable, Identifiable, Sendable {
    case leicht
    case wegweiser
    case kassenbuch
    case fahrzeugschein
    case leitplanke
    case strassenatlas

    var id: String { rawValue }

    static let key = "wb.stil"

    /// Standard für alle Nutzer ist „Leicht“. Früher gespeicherte Werte (z. B. „wegweiser“) zählen nicht mehr;
    /// ein älterer Stil gilt nur, wenn er beim Start ausdrücklich als Argument (`-wb.stil …`) übergeben wird.
    static var current: WegStil {
        let arguments: [String: Any] = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
        if let raw = arguments[key] as? String, let chosen = WegStil(rawValue: raw) { return chosen }
        return .leicht
    }
}

/// Farb-Paar hell/dunkel als Hex-Werte.
struct WegHex: Sendable {
    let light: UInt32
    let dark: UInt32

    init(_ light: UInt32, _ dark: UInt32) {
        self.light = light
        self.dark = dark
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
enum WegType: Sendable {
    /// Bildschirmtitel, Schild-Titel (30 pt, Titelschrift).
    case screenTitle
    /// Große Titel (Fahrten-Monat, Zweck beim Einordnen; 34 pt).
    case hero
    /// Sehr große Zahl bzw. Frist in Worten (Stil Leicht: 48 pt leicht, gerundet).
    case display
    /// Große Zahl (km, Summen; 26 pt Titelschrift).
    case figure
    /// Kleine große Zahl (Fristzelle, Tachostand in der Kette; 18 pt Titelschrift).
    case cellFigure
    /// Zeilentitel (Ziel; 17 pt fett).
    case rowTitle
    /// Grundtext (15 pt).
    case body
    /// Grundtext betont (15 pt halbfett).
    case bodyStrong
    /// Nebentext (13 pt, nie kleiner).
    case note
    /// Nebentext betont (13 pt fett).
    case noteStrong
    /// Abschnitts-Etikett („ANGABEN FÜRS FINANZAMT“; 14 pt Titelschrift).
    case label
    /// Knopf-Beschriftung (18 pt Titelschrift).
    case button
    /// Reiter-Beschriftung der Menüleiste (12 pt Titelschrift).
    case tab

    /// Titelschrift (schmal, Versalien) oder Grundschrift.
    var isHead: Bool {
        switch self {
        case .screenTitle, .hero, .display, .figure, .cellFigure, .label, .button, .tab: return true
        default: return false
        }
    }

    /// Versalien nur für Titel, Reiter und Knöpfe; Zahlen und Fließtext nie.
    var isCaps: Bool {
        switch self {
        case .screenTitle, .hero, .label, .button, .tab, .cellFigure: return true
        default: return false
        }
    }

    var size: CGFloat {
        switch self {
        case .screenTitle: return 30
        case .hero: return 34
        case .display: return 48
        case .figure: return 26
        case .cellFigure: return 18
        case .rowTitle: return 17
        case .body, .bodyStrong: return 15
        case .note, .noteStrong: return 13
        case .label: return 14
        case .button: return 18
        case .tab: return 12
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .screenTitle: return .title
        case .hero, .display: return .largeTitle
        case .figure: return .title2
        case .cellFigure, .rowTitle, .button: return .headline
        case .body, .bodyStrong: return .subheadline
        case .note, .noteStrong, .label: return .footnote
        case .tab: return .caption2
        }
    }

    var weight: Font.Weight {
        switch self {
        case .screenTitle, .hero, .display, .figure, .cellFigure, .label, .button, .tab: return .heavy
        case .rowTitle, .noteStrong: return .bold
        case .bodyStrong: return .semibold
        case .body, .note: return .regular
        }
    }
}

/// Alle Werte eines Grundstils.
struct WegStyle: Sendable {
    let stil: WegStil

    // Farben (CSS-Variablen der Entwürfe)
    let bgHex: WegHex       // --bg
    let fgHex: WegHex       // --fg
    let muteHex: WegHex     // --mute
    let acHex: WegHex       // --ac   Schild / Hauptfarbe
    let onAcHex: WegHex     // --onac
    let frameHex: WegHex    // --frame Innenkante im Schild
    let ac2Hex: WegHex      // --ac2  nur Frist, Lücke, Zähler, offen
    let onAc2Hex: WegHex    // --onac2
    let cardHex: WegHex     // --card
    let lineHex: WegHex     // --line
    let pvHex: WegHex       // --pv   privat
    let awHex: WegHex       // --aw   Arbeitsweg (Schraffur)
    let dangerHex: WegHex   // Kette gebrochen, Löschen

    /// PostScript-Vorsilbe der Grundschrift (z. B. "SofiaSans"); `nil` = Systemschrift.
    let bodyFont: String?
    /// PostScript-Vorsilbe der Titelschrift; `nil` = Systemschrift in schmaler Breite.
    let headFont: String?
    /// Titel in Versalien.
    let caps: Bool
    /// Laufweite der Titelschrift in em.
    let trackingEm: CGFloat

    /// Ecken aller Flächen (`--radius`).
    let radius: CGFloat
    /// Rahmen und Hauptlinien (`--bw`).
    let border: CGFloat
    /// Zeilentrenner.
    let hairline: CGFloat = 1

    /// Stil „Leicht“ (Design-Standard): Systemschrift, Pillen, feine Linien, leichter Schatten.
    var isLight: Bool { stil == .leicht }
    /// Strichstärke der eigenen Symbole (Leicht: fein und einheitlich).
    var glyphStroke: CGFloat { isLight ? 1.7 : 2.2 }
    /// Helle Tönung der Akzentfarbe (gewählter Monat, Hinweisflächen).
    var acTint: Color { isLight ? WegHex(0xEAF0FD, 0x1A2547).color : card }
    /// Schatten unter Karten (Runde 3, Cal-AI-Leichtigkeit): hell sehr weich (0 4 16, Schwarz 5 %), dunkel keiner.
    var shadowColor: Color {
        guard isLight else { return Color.clear }
        return Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor.clear : UIColor(white: 0, alpha: 0.05)
        })
    }
    /// Helles Gelb hinter Lücken-Karten (Frist/offen mit Text, nie als Aktionsfarbe).
    var ac2Tint: Color { isLight ? WegHex(0xFFF7DF, 0x3A3115).color : ac2.opacity(0.18) }
    /// Gefüllte Eingabefelder: weiß auf dem hellgrauen Grund (mit feiner Linie), dunkel leicht abgesetzt.
    var fieldFill: Color { isLight ? WegHex(0xFFFFFF, 0x1C1D23).color : card }
    /// Gelb nur für die eine Frist, die bald endet (Kilometerstein-Streifen, Lücken-Punkt).
    var signal: Color { ac2 }
    /// Abstand zwischen Karten (16 pt) und Innenabstand einer Karte (20 pt).
    var cardGap: CGFloat { 16 }
    var cardPadding: CGFloat { 20 }
    /// Große gerundete Zahl (SF Pro Rounded, gleich breite Ziffern), mit Dynamic Type skaliert.
    func number(_ size: CGFloat, weight: Font.Weight = .light, relativeTo style: UIFont.TextStyle = .largeTitle) -> Font {
        let scaled: CGFloat = UIFontMetrics(forTextStyle: style).scaledValue(for: size)
        return Font.system(size: scaled, weight: weight, design: .rounded).monospacedDigit()
    }

    /// Hauptknopf: im Stil Leicht schwarz (dunkel: weiß mit dunkler Schrift), sonst die Akzentfarbe.
    var primaryFill: Color { isLight ? fg : ac }
    var onPrimary: Color { isLight ? bg : onAc }
    /// Höhe des Hauptknopfs (Leicht: 56 pt volle Breite).
    var primaryHeight: CGFloat { isLight ? 56 : 52 }

    /// Seitenrand: 24 pt, auf schmalen Bildschirmen (unter 375 pt Breite) 16 pt.
    static func margin(forWidth width: CGFloat) -> CGFloat { width > 0 && width < 375 ? 16 : 24 }

    var bg: Color { bgHex.color }
    var fg: Color { fgHex.color }
    var mute: Color { muteHex.color }
    var ac: Color { acHex.color }
    var onAc: Color { onAcHex.color }
    var frame: Color { frameHex.color }
    var ac2: Color { ac2Hex.color }
    var onAc2: Color { onAc2Hex.color }
    var card: Color { cardHex.color }
    var line: Color { lineHex.color }
    var pv: Color { pvHex.color }
    var aw: Color { awHex.color }
    var danger: Color { dangerHex.color }

    /// Gewählter Grundstil (einmal beim Start gelesen).
    static let current = WegStyle.make(WegStil.current)

    // MARK: Schrift

    func font(_ type: WegType) -> Font {
        if isLight { return Self.lightFont(type) }
        let family = type.isHead ? headFont : bodyFont
        if let family {
            return Font.custom("\(family)-\(Self.weightName(type.weight, head: type.isHead))", size: type.size, relativeTo: type.textStyle)
        }
        // Ohne eingebettete Schrift: Systemschrift, Titel schmal.
        let base = Font.system(type.textStyle, design: .default, weight: type.weight)
        return type.isHead ? base.width(.condensed) : base
    }

    func tracking(_ type: WegType) -> CGFloat { type.isHead ? trackingEm * type.size : 0 }

    func uppercased(_ type: WegType) -> Bool { caps && type.isCaps }

    /// Schrift-Rangordnung des Stils „Leicht“: SF Pro, Titel halbfett, Zahlen gerundet und leicht.
    private static func lightFont(_ type: WegType) -> Font {
        switch type {
        case .screenTitle:
            // SF Pro 34 Semibold (Titel).
            return Font.system(.largeTitle, design: .default, weight: .semibold)
        case .hero:
            return Font.system(.largeTitle, design: .default, weight: .semibold)
        case .display:
            // Runde 3: große Zahlen in SF Pro Rounded, leicht, 52 pt, gleich breite Ziffern.
            let size: CGFloat = UIFontMetrics(forTextStyle: .largeTitle).scaledValue(for: 52)
            return Font.system(size: size, weight: .light, design: .rounded).monospacedDigit()
        case .figure:
            return Font.system(.title, design: .rounded, weight: .regular).monospacedDigit()
        case .cellFigure:
            return Font.system(.headline, design: .rounded, weight: .medium).monospacedDigit()
        case .rowTitle:
            return Font.system(.headline, design: .default, weight: .semibold)
        case .body:
            // Runde 3: Grundtext 17 pt (Blindtest: zu viel kleiner grauer Text).
            return Font.system(.body, design: .default, weight: .regular)
        case .bodyStrong:
            return Font.system(.body, design: .default, weight: .semibold)
        case .note:
            // Nebentext 15 pt (vorher 13 pt).
            return Font.system(.subheadline, design: .default, weight: .regular)
        case .noteStrong:
            return Font.system(.subheadline, design: .default, weight: .semibold)
        case .label:
            return Font.system(.subheadline, design: .default, weight: .medium)
        case .button:
            return Font.system(.headline, design: .default, weight: .semibold)
        case .tab:
            // Menüleiste: 11 pt halbfett.
            return Font.system(.caption2, design: .default, weight: .semibold)
        }
    }

    /// Schnitte der eingebetteten Dateien (Resources/Fonts). Titelschrift gibt es nur fett und extrafett.
    private static func weightName(_ weight: Font.Weight, head: Bool) -> String {
        if head { return weight == .bold ? "Bold" : "ExtraBold" }
        switch weight {
        case .heavy, .black: return "ExtraBold"
        case .bold: return "Bold"
        case .semibold, .medium: return "SemiBold"
        default: return "Regular"
        }
    }

    // MARK: Die Grundstile

    static func make(_ stil: WegStil) -> WegStyle {
        switch stil {
        case .leicht:
            // Runde 3 (Blindtest 16.12.2026, Cal-AI-Richtung mit eigenem Markenzeichen „Kilometerstein“): Grund sehr helles
            // kühles Grau #F6F7F9 (dunkel echtes Dunkel #0B0B0F), weiße Karten (dunkel #16171C) mit Radius 22, feiner Linie
            // #ECEDF0 und sehr weichem Schatten; Text #111318/#626B79, Akzent Kobalt #1F4FD8, Gelb #FFC72C nur für knappe Frist.
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xF6F7F9, 0x0B0B0F), fgHex: WegHex(0x111318, 0xF2F3F5), muteHex: WegHex(0x626B79, 0x9CA3AF),
                acHex: WegHex(0x1F4FD8, 0x5B82F0), onAcHex: WegHex(0xFFFFFF, 0xFFFFFF), frameHex: WegHex(0x1F4FD8, 0x5B82F0),
                ac2Hex: WegHex(0xFFC72C, 0xFFC72C), onAc2Hex: WegHex(0x111318, 0x111318), cardHex: WegHex(0xFFFFFF, 0x16171C),
                lineHex: WegHex(0xECEDF0, 0x24262D), pvHex: WegHex(0xD5D9E0, 0x3A3D46), awHex: WegHex(0x8A93A3, 0x7C8594),
                dangerHex: WegHex(0xD92D20, 0xFF6B60),
                bodyFont: nil, headFont: nil, caps: false, trackingEm: 0,
                radius: 22, border: 1
            )
        case .wegweiser:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xEEF1F4, 0x0B1420), fgHex: WegHex(0x0D1B2A, 0xE8EEF4), muteHex: WegHex(0x4C5B6B, 0x9AA9B8),
                acHex: WegHex(0x1450A0, 0x2A6BC4), onAcHex: WegHex(0xFFFFFF, 0xFFFFFF), frameHex: WegHex(0xFFFFFF, 0xFFFFFF),
                ac2Hex: WegHex(0xF6C200, 0xF6C200), onAc2Hex: WegHex(0x0D1B2A, 0x0D1B2A), cardHex: WegHex(0xFFFFFF, 0x132234),
                lineHex: WegHex(0x0D1B2A, 0xE8EEF4), pvHex: WegHex(0x8A97A6, 0x6E7C8C), awHex: WegHex(0x0D1B2A, 0xE8EEF4),
                dangerHex: WegHex(0xB3261E, 0xFF8A80),
                bodyFont: "SofiaSans", headFont: "SofiaSansExtraCondensed", caps: true, trackingEm: 0.02,
                radius: 5, border: 2
            )
        case .kassenbuch:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xF5F7F8, 0x10131A), fgHex: WegHex(0x141B2D, 0xE6E9EF), muteHex: WegHex(0x596173, 0x9AA1B0),
                acHex: WegHex(0xB5121B, 0xE0464D), onAcHex: WegHex(0xFFFFFF, 0xFFFFFF), frameHex: WegHex(0xFFFFFF, 0xFFFFFF),
                ac2Hex: WegHex(0x141B2D, 0xE6E9EF), onAc2Hex: WegHex(0xFFFFFF, 0x141B2D), cardHex: WegHex(0xFFFFFF, 0x1A1F2B),
                lineHex: WegHex(0x141B2D, 0xE6E9EF), pvHex: WegHex(0x9AA0AB, 0x6B7280), awHex: WegHex(0x141B2D, 0xE6E9EF),
                dangerHex: WegHex(0xB5121B, 0xFF8A80),
                bodyFont: nil, headFont: nil, caps: false, trackingEm: 0,
                radius: 0, border: 1
            )
        case .fahrzeugschein:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xE5EEE8, 0x111814), fgHex: WegHex(0x1E2622, 0xE3ECE6), muteHex: WegHex(0x4F5B55, 0x9AA8A0),
                acHex: WegHex(0x1E2622, 0xE3ECE6), onAcHex: WegHex(0xFFFFFF, 0x1E2622), frameHex: WegHex(0xE5EEE8, 0x111814),
                ac2Hex: WegHex(0xB4432F, 0xD9644E), onAc2Hex: WegHex(0xFFFFFF, 0xFFFFFF), cardHex: WegHex(0xF4F8F5, 0x1A231E),
                lineHex: WegHex(0x1E2622, 0xE3ECE6), pvHex: WegHex(0xA3B0A9, 0x6F7C75), awHex: WegHex(0x1E2622, 0xE3ECE6),
                dangerHex: WegHex(0xB4432F, 0xFF8A80),
                bodyFont: nil, headFont: nil, caps: false, trackingEm: -0.01,
                radius: 1, border: 1
            )
        case .leitplanke:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xD9DEE2, 0x14181C), fgHex: WegHex(0x1C2126, 0xE4E8EC), muteHex: WegHex(0x4B535B, 0x9AA3AB),
                acHex: WegHex(0xF28C00, 0xF29A1F), onAcHex: WegHex(0x1C2126, 0x1C2126), frameHex: WegHex(0x1C2126, 0x1C2126),
                ac2Hex: WegHex(0x1C2126, 0xE4E8EC), onAc2Hex: WegHex(0xFFFFFF, 0x1C2126), cardHex: WegHex(0xEEF1F3, 0x1E2328),
                lineHex: WegHex(0x1C2126, 0xE4E8EC), pvHex: WegHex(0x9AA3AB, 0x6B747C), awHex: WegHex(0x1C2126, 0xE4E8EC),
                dangerHex: WegHex(0xB3261E, 0xFF8A80),
                bodyFont: nil, headFont: nil, caps: true, trackingEm: 0.03,
                radius: 0, border: 2
            )
        case .strassenatlas:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xFFFFFF, 0x121212), fgHex: WegHex(0x1B1B1B, 0xEDEDED), muteHex: WegHex(0x5C5C5C, 0xA3A3A3),
                acHex: WegHex(0xFFC72C, 0xFFC72C), onAcHex: WegHex(0x1B1B1B, 0x1B1B1B), frameHex: WegHex(0x2B2B2B, 0x2B2B2B),
                ac2Hex: WegHex(0xC8102E, 0xE5484D), onAc2Hex: WegHex(0xFFFFFF, 0xFFFFFF), cardHex: WegHex(0xF3F4F5, 0x1E1E1E),
                lineHex: WegHex(0x2B2B2B, 0xDADADA), pvHex: WegHex(0x9B9B9B, 0x6E6E6E), awHex: WegHex(0x2B2B2B, 0xDADADA),
                dangerHex: WegHex(0xC8102E, 0xFF8A80),
                bodyFont: nil, headFont: nil, caps: true, trackingEm: 0.03,
                radius: 3, border: 1.5
            )
        }
    }
}

/// Kurzname für die Bildschirme: `W.ac`, `W.font(.note)` …
let W = WegStyle.current

// MARK: - Bausteine aus den Stil-Werten

struct WegTextModifier: ViewModifier {
    let type: WegType

    func body(content: Content) -> some View {
        content
            .font(W.font(type))
            .textCase(W.uppercased(type) ? .uppercase : nil)
            .tracking(W.tracking(type))
    }
}

/// Seitenrand nach Bildschirmbreite (24 pt, schmal 16 pt), gemessen am eigenen Platz.
struct WegMarginModifier: ViewModifier {
    @State private var width: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, WegStyle.margin(forWidth: width))
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { width = geo.size.width }
                        .onChange(of: geo.size.width) { _, new in width = new }
                }
            }
    }
}

extension View {
    /// Seitenrand des Designs (24 pt, auf schmalen Bildschirmen 16 pt).
    func wegMargin() -> some View { modifier(WegMarginModifier()) }

    /// Schrift-Rangstufe aus dem Stil (Schrift, Versalien, Laufweite).
    func weg(_ type: WegType) -> some View { modifier(WegTextModifier(type: type)) }

    /// Fläche des Bildschirms (Hintergrund bis unter die Leisten).
    func wegScreen() -> some View {
        background(W.bg.ignoresSafeArea())
    }

    /// Karte: Fläche mit feiner Linie (Stil-Rahmenstärke) und im Stil Leicht mit sehr leichtem Schatten.
    func wegFrame(fill: Color? = nil, dashed: Bool = false, color: Color? = nil) -> some View {
        let shape = RoundedRectangle(cornerRadius: W.radius, style: .continuous)
        let surface: Color = fill ?? W.card
        // Schatten 0 4 16 (CSS) ≈ Radius 8, Versatz 4.
        return background {
                shape.fill(surface).shadow(color: W.shadowColor, radius: 8, x: 0, y: 4)
            }
            .overlay {
                shape.strokeBorder(color ?? W.line, style: StrokeStyle(lineWidth: W.border, dash: dashed ? [6, 4] : []))
            }
    }
}

extension View {
    /// Weiße Inhaltskarte (Runde 3): Innenabstand, volle Breite, Radius 22, feine Linie, weicher Schatten.
    func wegCard(padding: CGFloat = W.cardPadding) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wegFrame()
    }

    /// Weicher Übergang in die Grundfarbe direkt über einer festen unteren Leiste, damit darunter laufende Karten
    /// nicht mit harter Kante hervorschauen. Zeichnet über dem oberen Rand der Leiste und fängt keine Tipps ab.
    func wegTopFade(height: CGFloat = 24) -> some View {
        background(alignment: .top) {
            LinearGradient(colors: [W.bg.opacity(0), W.bg], startPoint: .top, endPoint: .bottom)
                .frame(height: height)
                .offset(y: -height)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Markenzeichen „Kilometerstein“ (Runde 3): eine Reihe schlanker, gerundeter Kapseln. Kobalt = erledigt bzw. Tag mit
/// offener Fahrt, Gelb nur für die eine knappe Frist, hell = leer. Eingang (7 Tage), Fahrten und Bericht (Fortschritt).
struct WegCapsuleStrip: View {
    enum Segment: Hashable { case empty, filled, signal }

    let segments: [Segment]
    var height: CGFloat = 8
    var spacing: CGFloat = 5

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(Array(segments.enumerated()), id: \.offset) { _, segment in
                Capsule(style: .continuous)
                    .fill(color(segment))
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
            }
        }
        .accessibilityHidden(true)
    }

    private func color(_ segment: Segment) -> Color {
        switch segment {
        case .empty: return W.line
        case .filled: return W.ac
        case .signal: return W.signal
        }
    }

    /// Fortschritt „eingeordnet von gesamt“: bis 24 Fahrten eine Kapsel je Fahrt, darüber anteilig 24; ohne Fahrt 7 leere.
    static func progress(done: Int, total: Int) -> [Segment] {
        guard total > 0 else { return Array(repeating: .empty, count: 7) }
        let count: Int = min(total, 24)
        let filled: Int = total <= 24 ? min(done, total) : Int((Double(done) / Double(total) * 24).rounded())
        return (0..<count).map { index -> Segment in index < filled ? Segment.filled : Segment.empty }
    }
}

/// SF Symbol in einem 30 × 30 pt Quadrat mit gerundeten Ecken, Kobalt auf heller Kobalt-Tönung (Mehr, Einstellungen).
struct WegIconTile: View {
    let symbol: String
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 30

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(W.ac)
            .frame(width: side, height: side)
            .background(W.acTint, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Kleine Marke in Kobalt auf heller Tönung (z. B. Vorschlag „Geschäftlich?“).
struct WegChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(.subheadline, design: .default, weight: .semibold))
            .foregroundStyle(W.ac)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(W.acTint, in: Capsule(style: .continuous))
            .fixedSize()
    }
}

/// Trennlinie (1 pt Zeilentrenner oder 2 pt Hauptlinie), optional gestrichelt.
struct WegRule: View {
    var thick = false
    var dashed = false
    var color: Color?

    var body: some View {
        let width = thick ? W.border : W.hairline
        WegLineShape()
            .stroke(color ?? W.line, style: StrokeStyle(lineWidth: width, dash: dashed ? [4, 3] : []))
            .frame(height: width)
            .accessibilityHidden(true)
    }
}

struct WegLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}

/// Schraffur 135° (nur für „Arbeitsweg“): 2 pt Strich, 3 pt Lücke.
struct WegHatch: Shape {
    var spacing: CGFloat = 5

    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x = rect.minX - rect.height
        while x < rect.maxX + rect.height {
            p.move(to: CGPoint(x: x, y: rect.maxY))
            p.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            x += spacing
        }
        return p
    }
}

/// Zweck-Fläche, nie nur über Farbe: dienstlich voll, privat hell mit Rand, Arbeitsweg Schraffur, offen gelb.
struct PurposeFill: View {
    let purpose: Purpose?

    var body: some View {
        switch purpose {
        case .some(.business):
            Rectangle().fill(W.ac)
        case .some(.privat):
            Rectangle().fill(W.pv).overlay(Rectangle().strokeBorder(W.line, lineWidth: W.hairline))
        case .some(.commute):
            Rectangle().fill(W.card)
                .overlay(WegHatch().stroke(W.aw, lineWidth: 1.5).clipped())
                .overlay(Rectangle().strokeBorder(W.line, lineWidth: W.hairline))
        case .none:
            Rectangle().fill(W.ac2)
        }
    }
}

/// Kleine Zweck-Marke mit Wort (z. B. in der Fristliste).
struct PurposeMark: View {
    let purpose: Purpose?
    @ScaledMetric(relativeTo: .footnote) private var side: CGFloat = 10

    var body: some View {
        HStack(spacing: 5) {
            PurposeFill(purpose: purpose)
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
            Text(purpose.map { T($0.titleKey) } ?? T("report.open")).weg(.noteStrong).foregroundStyle(W.fg)
        }
    }
}

/// Hauptfläche in der Akzentfarbe (eine je Bildschirm): ruhige, abgerundete Fläche ohne Innenrahmen.
struct WegSign<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .foregroundStyle(W.onAc)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(W.ac, in: RoundedRectangle(cornerRadius: W.radius, style: .continuous))
    }
}

/// Knopf-Arten aus dem Stil: Hauptknopf (Akzent), zweiter Hauptknopf (Akzent), feine Linie.
enum WegButtonKind {
    case sign
    case block
    case frame
}

/// Knöpfe in Pillenform: Hauptknopf (Stil Leicht: schwarz, 56 pt, volle Breite; sonst Akzentfarbe),
/// Nebenknopf hell mit feiner Linie.
struct WegButtonStyle: ButtonStyle {
    var kind: WegButtonKind = .block
    var compact = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = Capsule(style: .continuous)
        let filled: Bool = kind != .frame
        // Deaktiviert: hellgraue Fläche mit Nebentext (z. B. „Übernehmen“, solange Pflichtangaben fehlen).
        let fill: Color = filled ? (isEnabled ? W.primaryFill : W.line) : W.card
        let text: Color = filled ? (isEnabled ? W.onPrimary : W.mute) : (isEnabled ? W.fg : W.mute)
        let stroke: Color = filled ? Color.clear : W.line
        let height: CGFloat = compact ? 44 : W.primaryHeight
        return configuration.label
            .foregroundStyle(text)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(fill, in: shape)
            .overlay(shape.strokeBorder(stroke, lineWidth: W.hairline))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(shape)
    }
}

/// Bildschirm-Kopf: Titel links (Titelschrift), optional etwas rechts.
struct WegHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title).weg(.screenTitle).foregroundStyle(W.fg)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
        }
    }
}

extension WegHeader where Trailing == EmptyView {
    init(title: String) {
        self.title = title
        self.trailing = EmptyView()
    }
}
