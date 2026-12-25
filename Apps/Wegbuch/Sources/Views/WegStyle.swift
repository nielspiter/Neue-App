import SwiftUI
import UIKit
import PhotoCore

// Stil „Tachometer“ von Kilovia. Alle Bildschirme nehmen Farben, Schriften und Formen NUR von hier.
// Farben aus dem App-Symbol: Signalgelb, Tintenschwarz, Schilderblau. Gelb heißt immer „hier fehlt noch etwas“,
// Blau heißt „steht im Buch“. Schriften: Sofia Sans (Text) und Sofia Sans Extra Condensed (Titel, Zahlen, Zählwerk).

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

/// Schrift-Rangordnung. Alle Stufen wachsen mit der Schriftgröße des iPhones.
enum WegType: Sendable {
    /// Bildschirmtitel (40 pt, schmal).
    case screenTitle
    /// Begrüßung (54 pt, schmal).
    case hero
    /// Größte Zahl einer Seite (64 pt, schmal).
    case display
    /// Kilometer einer hervorgehobenen Fahrt (26 pt, schmal).
    case figure
    /// Kilometer in einer Zeile (21 pt, schmal).
    case cellFigure
    /// Überschrift eines Abschnitts (27 pt, schmal).
    case section
    /// Zeilentitel (19 pt, fett).
    case rowTitle
    /// Grundtext (17 pt).
    case body
    /// Grundtext betont (17 pt, halbfett).
    case bodyStrong
    /// Nebentext (15 pt).
    case note
    /// Nebentext betont (15 pt, halbfett).
    case noteStrong
    /// Beschriftung über einem Feld (15 pt, halbfett).
    case label
    /// Knopf (18 pt, fett).
    case button
    /// Kleingedrucktes und Reiter (13 pt).
    case small

    var fontName: String {
        switch self {
        case .screenTitle, .hero, .display, .figure, .cellFigure, .section: return "SofiaSansExtraCondensed-ExtraBold"
        case .rowTitle, .button: return "SofiaSans-Bold"
        case .bodyStrong, .noteStrong, .label: return "SofiaSans-SemiBold"
        case .body, .note, .small: return "SofiaSans-Regular"
        }
    }

    var size: CGFloat {
        switch self {
        case .screenTitle: return 40
        case .hero: return 54
        case .display: return 64
        case .figure: return 26
        case .cellFigure: return 21
        case .section: return 27
        case .rowTitle: return 19
        case .body, .bodyStrong: return 17
        case .note, .noteStrong, .label: return 15
        case .button: return 18
        case .small: return 13
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .screenTitle, .hero, .display: return .largeTitle
        case .figure, .section: return .title2
        case .cellFigure: return .title3
        case .rowTitle, .button: return .headline
        case .body, .bodyStrong: return .body
        case .note, .noteStrong, .label: return .subheadline
        case .small: return .footnote
        }
    }
}

/// Farben, Schriften und Maße.
struct WegStyle: Sendable {
    var bg: Color { WegHex(0xFFFFFF, 0x111112).color }
    var fg: Color { WegHex(0x1B1B1B, 0xF3F3F1).color }
    var mute: Color { WegHex(0x5F6368, 0xA5A8AC).color }
    /// Schilderblau: im Buch, ausgewählt.
    var ac: Color { WegHex(0x1450A0, 0x6FA0EA).color }
    var onAc: Color { WegHex(0xFFFFFF, 0x111112).color }
    var acTint: Color { WegHex(0xE9F0FA, 0x1B2A42).color }
    /// Signalgelb: hier fehlt noch etwas.
    var ac2: Color { WegHex(0xFFC72C, 0xFFC72C).color }
    var onAc2: Color { WegHex(0x1B1B1B, 0x1B1B1B).color }
    var ac2Tint: Color { WegHex(0xFFF6DC, 0x2E2812).color }
    /// Flächen auf dem Grund (Vorschläge zum Antippen).
    var soft: Color { WegHex(0xF1F2F4, 0x242528).color }
    /// Grund von Formularen und Listen.
    var formBg: Color { WegHex(0xF1F2F4, 0x111112).color }
    var card: Color { WegHex(0xFFFFFF, 0x1D1D1F).color }
    var line: Color { WegHex(0xE3E4E6, 0x2E2F32).color }
    /// Rand von Feldern und Auswahlknöpfen.
    var stroke: Color { WegHex(0xA9ADB3, 0x5C5F66).color }
    var danger: Color { WegHex(0xB3261E, 0xFF8A80).color }
    /// Gehäuse des Zählwerks: in beiden Ansichten schwarz.
    var drum: Color { WegHex(0x1B1B1B, 0x0A0A0A).color }
    var drumLine: Color { WegHex(0x1B1B1B, 0x4A4C51).color }

    var businessFill: Color { ac }
    var commuteFill: Color { WegHex(0x8FB0DC, 0x355B94).color }
    var privateFill: Color { WegHex(0xC2C6CC, 0x5C5F66).color }

    let radius: CGFloat = 12
    let hairline: CGFloat = 1
    let margin: CGFloat = 20

    func font(_ type: WegType) -> Font {
        Font.custom(type.fontName, size: type.size, relativeTo: type.textStyle)
    }
}

/// Kurzname für die Bildschirme: `W.ac`, `W.font(.note)` …
let W = WegStyle()

/// Stimmung der Kopffläche: gelb = es fehlt etwas, blau = alles im Buch.
enum PanelTone: Equatable, Sendable {
    case missing, done

    var fill: Color {
        switch self {
        case .missing: return WegHex(0xFFC72C, 0x1D1D1F).color
        case .done: return WegHex(0xB4D0F7, 0x16243A).color
        }
    }

    var ink: Color {
        switch self {
        case .missing: return WegHex(0x1B1B1B, 0xFFC72C).color
        case .done: return WegHex(0x0B2A55, 0xB4D0F7).color
        }
    }

    var note: Color {
        switch self {
        case .missing: return WegHex(0x4A3A05, 0xC9CACC).color
        case .done: return WegHex(0x1B3C6B, 0xC3CFE0).color
        }
    }
}

// MARK: - Bausteine

extension View {
    /// Schrift-Rangstufe aus dem Stil.
    func weg(_ type: WegType) -> some View { font(W.font(type)) }

    /// Seitenrand (20 pt).
    func wegMargin() -> some View { padding(.horizontal, W.margin) }

    /// Fläche des Bildschirms (Hintergrund bis unter die Leisten).
    func wegScreen() -> some View { background(W.bg.ignoresSafeArea()) }

    /// Formulare und Listen: ruhiger grauer Grund, Schrift und Farbe der App.
    func wegForm() -> some View {
        font(W.font(.body))
            .scrollContentBackground(.hidden)
            .background(W.formBg.ignoresSafeArea())
            .tint(W.ac)
    }

    /// Weicher Übergang in die Grundfarbe direkt über einer festen unteren Leiste.
    func wegTopFade(height: CGFloat = 24) -> some View {
        background(alignment: .top) {
            LinearGradient(colors: [W.bg.opacity(0), W.bg], startPoint: .top, endPoint: .bottom)
                .frame(height: height)
                .offset(y: -height)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Deckt den Streifen unter der Uhr, damit durchlaufender Inhalt dort nicht sichtbar ist.
    func wegStatusBar(_ color: Color = W.bg) -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1)
                .background(color, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Feine Trennlinie.
struct WegRule: View {
    var body: some View {
        Rectangle().fill(W.line).frame(height: W.hairline).accessibilityHidden(true)
    }
}

extension Purpose {
    var fill: Color {
        switch self {
        case .business: return W.businessFill
        case .commute: return W.commuteFill
        case .privat: return W.privateFill
        }
    }
}

enum WegButtonKind {
    /// Die eine kräftige Fläche der Seite.
    case main
    /// Nebenknopf mit feinem Rand.
    case frame
}

struct WegButtonStyle: ButtonStyle {
    var kind: WegButtonKind = .main
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: W.radius, style: .continuous)
        let filled: Bool = kind == .main
        let fill: Color = filled ? (isEnabled ? W.fg : W.soft) : Color.clear
        let text: Color = filled ? (isEnabled ? W.bg : W.mute) : (isEnabled ? W.fg : W.mute)
        return configuration.label
            .font(W.font(.button))
            .multilineTextAlignment(.center)
            // Knöpfe wachsen mit, verdecken bei größter Schrift aber nie die halbe Seite.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(text)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: filled ? 54 : 48)
            .background(fill, in: shape)
            .overlay(shape.strokeBorder(filled ? Color.clear : W.stroke, lineWidth: W.hairline))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(shape)
    }
}

/// Textknopf: unterstrichen, damit er ohne Farbe als Knopf erkennbar ist.
struct WegTextButton: View {
    let title: String
    var centered = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).weg(.bodyStrong).underline()
                .foregroundStyle(W.fg)
                .multilineTextAlignment(centered ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: centered ? .infinity : nil, minHeight: 44, alignment: centered ? .center : .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Pfeil am Ende einer antippbaren Zeile; wächst mit der Schrift.
struct WegChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(.footnote, weight: .bold))
            .foregroundStyle(W.mute)
            .accessibilityHidden(true)
    }
}

/// Schließen-Kreuz ohne Kreis.
struct WegCloseButton: View {
    var color: Color = W.fg
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 44, height: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}

/// Zeiträume als Wörter, der gewählte unterstrichen. Bei Platzmangel seitlich zu verschieben.
struct PeriodTabs: View {
    let labels: [String]
    let selected: Int
    var fromEnd = false
    /// Letztes Wort „Zeitraum wählen“ (nur Bericht).
    var extra: (title: String, action: () -> Void)?
    let onSelect: (Int) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                    tab(label, active: index == selected) {
                        if index != selected { Haptics.tick() }
                        onSelect(index)
                    }
                }
                if let extra { tab(extra.title, active: false, action: extra.action) }
            }
            .padding(.horizontal, W.margin)
        }
        .defaultScrollAnchor(fromEnd ? .trailing : .leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        // Der Inhalt läuft bis an den Bildschirmrand, beginnt aber auf der Seitenlinie.
        .padding(.horizontal, -W.margin)
    }

    private func tab(_ label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label).weg(.bodyStrong)
                .foregroundStyle(active ? W.fg : W.mute)
                .padding(.bottom, 5)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(active ? W.fg : Color.clear).frame(height: 3)
                }
                .frame(minHeight: 44)
                .fixedSize()
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? [.isSelected] : [])
    }
}
