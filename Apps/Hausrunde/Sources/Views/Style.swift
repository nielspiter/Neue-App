import SwiftUI
import UIKit
import PhotoCore

/// Zentrale Stil-Werte, Grundstil „Startnummer“ (Platz 1, `entwuerfe/stile.json`): kühles Asphaltgrau, weiße Startnummer-Flächen
/// mit 3-pt-Tuschekante und Nadellöchern, Startblock-Blau nur für Kopfstreifen und Start, Reflexgelb nur für die Zielfahne.
/// Ein Stilwechsel passiert nur hier (Inhaber 14.12. 17:00: Stil-Werte zentral halten).
enum S {
    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    static let bg = dyn(0xE6E8EB, 0x101216)
    static let card = dyn(0xFFFFFF, 0x1A1D23)
    static let ink = dyn(0x0B0C0F, 0xF1F2F4)
    static let sub = dyn(0x4A505A, 0xA9B0BC)
    /// Tuschekante der Startnummern.
    static let edge = dyn(0x0B0C0F, 0x5A616D)
    static let hair = dyn(0xC3C8CF, 0x333842)
    static let ac = dyn(0x2433E8, 0x7E89FF)
    static let onAc = Color.white
    /// Reflexgelb: nur Zielfahne und „Bestzeit-Ich“.
    static let flag = Color(hex: 0xE4FF2E)
    static let warn = dyn(0xD3202F, 0xFF6B74)
    static let ok = dyn(0x0B8A4A, 0x4FD08A)
    static let tint = dyn(0xD5DAE6, 0x232838)

    static let radius: CGFloat = 2
    static let rule: CGFloat = 3

    // Schriften: Oswald (Ziffern, Köpfe), Jost (Text). Feste Schnitte aus den Google-Fonts-Dateien (OFL).
    static func num(_ size: CGFloat, bold: Bool = true) -> Font {
        .custom(bold ? "Oswald-Bold" : "Oswald-Medium", size: size, relativeTo: size > 40 ? .largeTitle : .title2)
    }
    static func head(_ size: CGFloat = 22) -> Font { .custom("Oswald-Bold", size: size, relativeTo: .title2) }
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .bold, .heavy, .black: name = "Jost-Bold"
        case .semibold: name = "Jost-SemiBold"
        case .medium: name = "Jost-Medium"
        default: name = "Jost-Regular"
        }
        return .custom(name, size: size, relativeTo: size >= 17 ? .body : .subheadline)
    }
    /// Kleine Großbuchstaben-Zeile über Abschnitten („HAUSRUNDEN“).
    static let label = Font.custom("Jost-SemiBold", size: 12, relativeTo: .caption)
}

extension View {
    /// Hintergrund aller Bildschirme.
    func hrScreen() -> some View {
        background(S.bg.ignoresSafeArea())
    }
}

/// Abschnitts-Überschrift in Großbuchstaben mit Sperrung.
struct SectionLabel: View {
    let text: String
    var trailing: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text.uppercased()).font(S.label).tracking(1.4).foregroundStyle(S.sub)
            Spacer()
            if let trailing { Text(trailing).font(S.text(13, weight: .medium)).foregroundStyle(S.sub) }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

/// Startnummer-Fläche: weiß, harte Tuschekante, vier Nadellöcher, optional farbiger Kopfstreifen.
struct Bib<Content: View>: View {
    var header: String?
    var headerColor: Color = S.ac
    var holes = true
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let header {
                Text(header.uppercased())
                    .font(S.text(12, weight: .semibold)).tracking(1.4)
                    .foregroundStyle(S.onAc)
                    .padding(.horizontal, 14).padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(headerColor)
            }
            content
                .padding(.horizontal, holes ? 22 : 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(S.card)
        .overlay { if holes { PinHoles() } }
        .overlay(RoundedRectangle(cornerRadius: S.radius).strokeBorder(S.edge, lineWidth: S.rule))
        .clipShape(RoundedRectangle(cornerRadius: S.radius))
    }
}

/// Vier Sicherheitsnadel-Löcher in den Ecken.
struct PinHoles: View {
    var body: some View {
        GeometryReader { geo in
            let d: CGFloat = 7, inset: CGFloat = 9
            ForEach(0..<4, id: \.self) { i in
                Circle()
                    .fill(S.bg)
                    .overlay(Circle().strokeBorder(S.edge, lineWidth: 1.2))
                    .frame(width: d, height: d)
                    .position(x: i % 2 == 0 ? inset + d / 2 : geo.size.width - inset - d / 2,
                              y: i < 2 ? inset + d / 2 + (geo.size.height > 80 ? 22 : 0) : geo.size.height - inset - d / 2)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Haupt-Knopf: Blau, eckig, Oswald in Großbuchstaben.
struct StartButtonStyle: ButtonStyle {
    var color: Color = S.ac
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(S.head(20)).tracking(0.8)
            .textCase(.uppercase)
            .foregroundStyle(S.onAc)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(color.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(RoundedRectangle(cornerRadius: S.radius))
    }
}

/// Zweiter Knopf: Umriss mit Tuschekante.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(S.text(16, weight: .semibold))
            .foregroundStyle(S.ink)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(S.card.opacity(configuration.isPressed ? 0.6 : 1))
            .overlay(RoundedRectangle(cornerRadius: S.radius).strokeBorder(S.edge, lineWidth: 2))
    }
}

/// Segment-Wahl als eckige Reiter (Alle · Lauf · Rad).
struct SegmentRow: View {
    let items: [(id: String, title: String)]
    @Binding var selection: String

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.id) { item in
                Button {
                    selection = item.id
                    Haptics.tick()
                } label: {
                    Text(item.title)
                        .font(S.text(14, weight: .semibold))
                        .foregroundStyle(selection == item.id ? S.bg : S.ink)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(selection == item.id ? S.ink : Color.clear)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == item.id ? .isSelected : [])
            }
        }
        .overlay(Rectangle().strokeBorder(S.edge, lineWidth: 2))
    }
}
