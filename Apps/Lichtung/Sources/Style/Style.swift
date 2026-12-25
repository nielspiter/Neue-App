import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Fläche ist Speicherplatz“ (25.12.2026): weißer Grund, die eigenen Bilder als Feld, eine Farbe. Azur heißt nur:
/// vorgemerkt, gewonnener Platz, Handlung. Rot heißt nur: löscht jetzt. Alle Werte stehen nur hier.
enum LStyle {
    // MARK: Farben (hell / dunkel)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let bg = dynamic(0xFFFFFF, 0x0B0C10)
    /// Runde Knöpfe, ruhige Nebenknöpfe, Platzhalter
    static let card = dynamic(0xF4F5F7, 0x1A1C22)
    static let fg = dynamic(0x12151B, 0xF2F3F6)
    /// Nebentext (≥ 4,5:1 auf `bg` und `card`)
    static let mute = dynamic(0x5E6673, 0xA0A7B4)
    static let line = dynamic(0xE6E8EC, 0x282B33)
    /// Pfeile und leere Kreise
    static let ring = dynamic(0x8D95A3, 0x7E8694)
    /// Azur für Balken, Schalter und Flächen. Trägt keine weiße Schrift (4,0:1), darum für Knöpfe und Text ein dunklerer Ton.
    static let ac = dynamic(0x1D7CF2, 0x4C9AFF)
    static let acFill = dynamic(0x1167D6, 0x4C9AFF)
    static let link = dynamic(0x1167D6, 0x7DB4FF)
    static let onFill = dynamic(0xFFFFFF, 0x07182E)
    /// Gewonnener Platz, gewähltes Abo
    static let tint = dynamic(0xE3EFFD, 0x17304F)
    /// Nur für Löschen. Vormerken und Auswählen sind Azur.
    static let danger = dynamic(0xC62828, 0xFF7A70)
    static let onDanger = dynamic(0xFFFFFF, 0x2A0806)
    /// Zeichen „bleibt“ auf Bildern: in Hell und Dunkel gleich
    static let stay = dynamic(0x12151B, 0x12151B)
    static let openRing = dynamic(0x7A8291, 0x7A8291)

    // MARK: Maße

    static let gutter: CGFloat = 20
    static let fieldRadius: CGFloat = 16
    static let tileRadius: CGFloat = 5
    static let thumbRadius: CGFloat = 9
    static let photoRadius: CGFloat = 18

    /// Höhe des Feldes auf Start und „Gelöscht“, ohne die Beschriftungen darunter
    @MainActor static var fieldHeight: CGFloat { fitted(226, least: 168) }

    /// Höhe der Kopfzeile: Um die runden Knöpfe bleibt immer Luft, sonst schneidet die Kante sie oben flach ab.
    static func headHeight(large: Bool) -> CGFloat { large ? 64 : 52 }

    /// Höhe des Bildschirms gegenüber dem Entwurf (852): Auf kleinen iPhones geben die Bilder nach, nicht der Text.
    @MainActor static func fitted(_ height: CGFloat, least: CGFloat) -> CGFloat {
        max(least, height + min(0, UIScreen.main.bounds.height - 852))
    }
}

// MARK: Schrift

/// IBM Plex Sans (Dateien in Resources/Fonts): Ziffern sind von Haus aus gleich breit.
enum LType {
    static let light = "IBMPlexSans-Light"
    static let regular = "IBMPlexSans"
    static let strong = "IBMPlexSans-SmBld"
    /// Dieselbe Schrift für die Seiten und Textrollen des Kerns.
    static let core = Theme.Typeface(regular: regular, strong: strong)
}

/// Schriftrollen, alle wachsen mit. Überschriften wachsen flacher als Text, bleiben aber immer größer als er.
enum LFont {
    /// Begrüßung: 36 halbfett
    case welcome
    /// Seitentitel: 30 halbfett
    case title
    /// Abschnitt: 20 halbfett
    case section
    /// Text und Knöpfe: 17
    case body, strong
    /// Nebentext: 15
    case small, smallStrong
    /// Betrag im Fuß: 26 leicht
    case amount
}

private struct LFontModifier: ViewModifier {
    let role: LFont

    func body(content: Content) -> some View {
        switch role {
        case .welcome: content.font(.custom(LType.strong, size: 36, relativeTo: .largeTitle)).tracking(-1)
        case .title: content.font(.custom(LType.strong, size: 30, relativeTo: .largeTitle)).tracking(-0.6)
        case .section: content.font(.custom(LType.strong, size: 20, relativeTo: .title)).tracking(-0.2)
        case .body: content.font(.custom(LType.regular, size: 17, relativeTo: .body))
        case .strong: content.font(.custom(LType.strong, size: 17, relativeTo: .body))
        case .small: content.font(.custom(LType.regular, size: 15, relativeTo: .subheadline))
        case .smallStrong: content.font(.custom(LType.strong, size: 15, relativeTo: .subheadline))
        case .amount: content.font(.custom(LType.light, size: 26, relativeTo: .title)).tracking(-0.6)
        }
    }
}

extension View {
    func lFont(_ role: LFont) -> some View { modifier(LFontModifier(role: role)) }

    /// Rundung und feine Kante eines Bildes. Die Kante folgt genau der Rundung; so wird sie an keiner Ecke abgeschnitten.
    func pictureEdge(_ radii: RectangleCornerRadii, strong: Bool = false) -> some View {
        let shape = UnevenRoundedRectangle(cornerRadii: radii, style: .continuous)
        return clipShape(shape)
            .overlay(shape.strokeBorder(Color.black.opacity(strong ? 0.12 : 0.05), lineWidth: 1))
    }

    func pictureEdge(_ radius: CGFloat, strong: Bool = false) -> some View {
        pictureEdge(RectangleCornerRadii(topLeading: radius, bottomLeading: radius, bottomTrailing: radius, topTrailing: radius), strong: strong)
    }
}

// MARK: Knöpfe

/// Knopf in Pillenform.
struct LButtonStyle: ButtonStyle {
    enum Kind {
        /// Azur: die Haupthandlung und das Vormerken
        case filled
        /// Schwarz: bleibt
        case stay
        /// Hellgrau: ruhige zweite Wahl
        case soft
        /// Rot: löscht jetzt, immer mit Papierkorb
        case delete
        /// Hellgrau mit roter Schrift: löscht endgültig etwas Eigenes
        case danger
    }
    var kind: Kind = .filled

    func makeBody(configuration: Configuration) -> some View {
        LButtonBody(configuration: configuration, kind: kind)
    }
}

/// Aussehen des Knopfs; gesperrt = graue Fläche mit gut lesbarer grauer Schrift statt blasser Farbe.
private struct LButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let kind: LButtonStyle.Kind
    @Environment(\.isEnabled) private var isEnabled

    private var fill: Color {
        guard isEnabled else { return LStyle.card }
        switch kind {
        case .filled: return LStyle.acFill
        case .stay: return LStyle.fg
        case .delete: return LStyle.danger
        case .soft, .danger: return LStyle.card
        }
    }

    private var ink: Color {
        guard isEnabled else { return LStyle.mute }
        switch kind {
        case .filled: return LStyle.onFill
        case .stay: return LStyle.bg
        case .delete: return LStyle.onDanger
        case .soft: return LStyle.fg
        case .danger: return LStyle.danger
        }
    }

    var body: some View {
        configuration.label
            .lFont(.strong)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(minHeight: 54)
            .foregroundStyle(ink)
            .background(RoundedRectangle(cornerRadius: 27, style: .continuous).fill(fill))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Rectangle())
    }
}

/// Textknopf in Azur, 44 hoch.
struct TextLink: View {
    let title: String
    var symbol: String? = nil
    var tint = LStyle.link
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let symbol { Image(systemName: symbol) }
                Text(title).multilineTextAlignment(.leading)
            }
            .lFont(.strong)
            .foregroundStyle(tint)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Aussehen der runden Knöpfe im Kopf: überall 44 groß, bei Bedienhilfen-Schrift 52.
struct RoundFace: View {
    let symbol: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 52 : 44
        Image(systemName: symbol).font(.system(size: side * 0.38, weight: .semibold)).foregroundStyle(LStyle.fg)
            .frame(width: side, height: side)
            .background(Circle().fill(LStyle.card))
            .contentShape(Circle())
    }
}

struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { RoundFace(symbol: symbol) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }
}

// MARK: Drei Zeichen

/// Auf jedem Bild dasselbe: Haken auf Schwarz = bleibt, Minus auf Azur = geht (vorgemerkt oder gewählt), leerer Kreis = nicht gewählt.
/// Der Papierkorb steht nur an Knöpfen, die wirklich löschen.
struct Sign: View {
    enum Kind { case stays, goes, open }
    let kind: Kind
    var size: CGFloat = 28
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side = typeSize.isAccessibilitySize ? max(size, 38) : size
        ZStack {
            switch kind {
            case .stays:
                Circle().fill(LStyle.stay)
                Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5)
                Image(systemName: "checkmark").font(.system(size: side * 0.42, weight: .bold)).foregroundStyle(Color.white)
            case .goes:
                Circle().fill(LStyle.acFill)
                Image(systemName: "minus").font(.system(size: side * 0.46, weight: .bold)).foregroundStyle(LStyle.onFill)
            case .open:
                Circle().fill(Color.white.opacity(0.94))
                Circle().strokeBorder(LStyle.openRing, lineWidth: 1.5)
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

// MARK: Linien und Balken

/// Feine Trennlinie.
struct ThinRule: View {
    var body: some View { Rectangle().fill(LStyle.line).frame(height: 1).accessibilityHidden(true) }
}

/// Balken von links: Anteil in Azur.
struct ShareBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(LStyle.line)
                // Bei 0 bleibt der Balken leer, ohne Punkt am Anfang.
                if fraction > 0 { Capsule().fill(LStyle.ac).frame(width: max(8, geo.size.width * min(1, fraction))) }
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}

/// Markenzeichen: ein Strich je Bild, schwarz bleibt, blau geht, kurz und grau ist offen. Sind es sehr viele, steht einer für mehrere.
struct StrokeBar: View {
    let marks: [PassMark]
    var height: CGFloat = 26

    var body: some View {
        Canvas { context, size in
            let strokes = PassMark.strokes(marks, limit: Int(size.width / 3))
            guard !strokes.isEmpty else { return }
            let step = size.width / CGFloat(strokes.count)
            let width = min(8, max(2, step - 1))
            for (i, mark) in strokes.enumerated() {
                let high = mark == .open ? size.height * 0.36 : size.height
                let color = mark == .open ? LStyle.line : (mark == .goes ? LStyle.ac : LStyle.fg)
                let rect = CGRect(x: CGFloat(i) * step, y: (size.height - high) / 2, width: width, height: high)
                context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(color))
            }
        }
        .frame(height: height)
        // Die Zahlen daneben sagen dasselbe.
        .accessibilityHidden(true)
    }
}
