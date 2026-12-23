import SwiftUI
import UIKit
import PhotoCore

/// Zentrale Stil-Werte. Grundstil „Reflex“ (Entwürfe v2, 15.12., Platz 1 Claude-Blindprüfung; Projektstandard 23:25):
/// weißer Grund, hellgraue Flächen, Schwarz als Hauptfarbe (Knöpfe, aktuelle Woche), Neon-Reflexgelb NUR als Fläche für das
/// „Bestzeit-Ich“ (Geisterpunkt mit schwarzem Ring) – nie als Schrift. Große leichte Zahlen in Jost Light. Vorher: „Leicht“ (#2F5BFF).
/// Die Abläufe und Aufbauten aus Platz 1 bleiben; ein Stilwechsel passiert nur hier.
enum S {
    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    static let bg = dyn(0xFFFFFF, 0x0B0B0F)
    static let card = dyn(0xF6F7F9, 0x16171C)
    static let ink = dyn(0x111318, 0xF2F4F7)
    static let sub = dyn(0x656C79, 0xA3AAB6)
    /// Feine Linie um Flächen.
    static let edge = dyn(0xECEDF0, 0x2A2D34)
    static let hair = dyn(0xECEDF0, 0x2A2D34)
    static let ac = dyn(0x111318, 0xF2F4F7)
    static let onAc = dyn(0xFFFFFF, 0x0B0B0F)
    /// Reflexgelb: nur „Bestzeit-Ich“ (Fläche, nie Schrift).
    static let flag = dyn(0xB8E600, 0xC8F031)
    static let warn = dyn(0xC9372F, 0xFF6B70)
    static let ok = dyn(0x0F7F63, 0x3DD9A6)
    /// Hinter bzw. vor der eigenen Bestzeit (als Schrift mindestens 4,5:1, auch auf den hellgrauen Flächen).
    static let behind = dyn(0xC9372F, 0xFF6B70)
    static let ahead = dyn(0x3E7D00, 0xA6E22E)
    /// Noch nicht gelaufener Teil der Runde.
    static let track = dyn(0xD9DFE4, 0x3A3E47)
    /// Gestrichelte Runde, die es noch nicht gibt.
    static let dash = dyn(0xC9CED6, 0x4A4F5A)
    /// Feiner Ring je Lauf um die Runde (`GrowthRings`).
    static let ring = dyn(0xC3CBD3, 0x4A515C)
    /// Kontur um Reflexgelb, damit „schneller“ auf Weiß nicht verschwindet (dunkel unnötig).
    static let flagEdge = dyn(0x5E7300, 0xC8F031)
    /// Vergangene Wochen im Wochenbild.
    static let past = dyn(0xAEB7C0, 0x5A6270)
    /// Kilometerzahlen an der Runde.
    static let number = dyn(0x4B5260, 0xA3AAB6)
    /// Sehr helle Akzent-Tönung für Flächen.
    static let tint = dyn(0xE9EBEF, 0x25272E)

    static let radius: CGFloat = 20
    static let rule: CGFloat = 1

    // Schrift: Jost (moderne Grotesk, OFL). Große Zahlen leicht, Text normal bis halbfett.
    static func num(_ size: CGFloat, bold: Bool = true) -> Font {
        let name: String
        if size >= 40 { name = "Jost-Light" } else { name = bold ? "Jost-Medium" : "Jost-Regular" }
        return .custom(name, size: size, relativeTo: size > 40 ? .largeTitle : .title2)
    }
    static func head(_ size: CGFloat = 22) -> Font { 
        // Seitentitel wachsen wie Apples große Titel langsamer, sonst bricht „Hausrunden“ mitten im Wort.
        .custom("Jost-SemiBold", size: size, relativeTo: size >= 28 ? .largeTitle : .title2)
    }
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .bold, .heavy, .black: name = "Jost-SemiBold"
        case .semibold: name = "Jost-Medium"
        case .medium: name = "Jost-Medium"
        default: name = "Jost-Regular"
        }
        return .custom(name, size: size, relativeTo: size >= 17 ? .body : .subheadline)
    }
    /// Große leichte Zahl in Listen und Antworten.
    static func light(_ size: CGFloat) -> Font { .custom("Jost-Light", size: size, relativeTo: .title) }
    /// Feste Größe für den Aufzeichnen-Bildschirm bei sehr großer Schrift (dort bleibt alles auf einem Bildschirm).
    static func fixed(_ size: CGFloat, medium: Bool = false) -> Font { .custom(medium ? "Jost-Medium" : "Jost-Regular", fixedSize: size) }
    /// Kleine Zeile über Abschnitten.
    static let label = Font.custom("Jost-Medium", size: 13, relativeTo: .caption)
}

extension View {
    /// Hintergrund aller Bildschirme.
    func hrScreen() -> some View {
        background(S.bg.ignoresSafeArea())
    }

    /// Fester Knopf unten: Der Text darüber läuft weich aus, statt mitten im Buchstaben abgeschnitten zu werden.
    func hrFadeAbove() -> some View {
        background(S.bg)
            .overlay(alignment: .top) {
                LinearGradient(colors: [S.bg.opacity(0), S.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: 16).offset(y: -16).allowsHitTesting(false).accessibilityHidden(true)
            }
    }

    /// Weiche Fläche: gerundet, feine Linie, leichter Schatten.
    func hrCardEdge() -> some View {
        clipShape(RoundedRectangle(cornerRadius: S.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: S.radius, style: .continuous).strokeBorder(S.edge, lineWidth: 0.75))
            .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 4)
    }
}

/// Abschnitts-Überschrift.
struct SectionLabel: View {
    let text: String
    var trailing: String?
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        // Bei sehr großer Schrift untereinander statt in zwei schmalen Spalten.
        let layout = size.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                                              : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        layout {
            Text(text).font(S.label).foregroundStyle(S.sub)
            if !size.isAccessibilitySize { Spacer() }
            if let trailing { Text(trailing).font(S.text(13)).foregroundStyle(S.sub) }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

/// Weiße Fläche mit optionaler kleiner Überschrift in Akzentfarbe (früher „Startnummer“).
struct Bib<Content: View>: View {
    var header: String?
    var headerColor: Color = S.ac
    var holes = false
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let header {
                Text(header)
                    .font(S.text(14, weight: .medium))
                    .foregroundStyle(headerColor)
            }
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(S.card)
        .hrCardEdge()
    }
}

/// Früher Nadellöcher; im leichten Stil leer (bleibt, damit ältere Aufrufe gelten).
struct PinHoles: View {
    var body: some View { EmptyView() }
}

/// Haupt-Knopf: Akzent, weich gerundet.
struct StartButtonStyle: ButtonStyle {
    var color: Color = S.ac
    var height: CGFloat = 54
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(S.text(17, weight: .medium))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .foregroundStyle(S.onAc)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(color.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Zweiter Knopf: weiße Fläche mit feiner Linie.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(S.text(16, weight: .medium))
            .foregroundStyle(S.ink)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(S.card.opacity(configuration.isPressed ? 0.6 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(S.edge, lineWidth: 1))
    }
}

/// Segment-Wahl als helle Kapsel mit weißem Schieber. Bei sehr großer Schrift eine Zeile je Wahl mit Haken, damit kein Wort bricht.
struct SegmentRow: View {
    let items: [(id: String, title: String)]
    @Binding var selection: String
    /// Kurze Wörter („km“, „mi“) bleiben auch bei großer Schrift nebeneinander.
    var stacks = true
    /// Bei sehr großer Schrift eine Zeile mit Menü statt einer Zeile je Wahl, damit der Inhalt darunter sichtbar bleibt.
    var menu = false
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        if menu, size.isAccessibilitySize { picker } else if stacks, size.isAccessibilitySize { rows } else { capsule }
    }

    private var picker: some View {
        Menu {
            ForEach(items, id: \.id) { item in
                Button { choose(item.id) } label: {
                    if selection == item.id { Label(item.title, systemImage: "checkmark") } else { Text(item.title) }
                }
            }
        } label: {
            HStack(spacing: 10) {
                Text(items.first { $0.id == selection }?.title ?? "").font(S.text(16, weight: .medium)).lineLimit(1)
                Image(systemName: "chevron.down").font(.system(size: 22, weight: .semibold))
            }
            .foregroundStyle(S.ink)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
    }

    private func choose(_ id: String) {
        selection = id
        Haptics.tick()
    }

    private var rows: some View {
        VStack(spacing: 0) {
            ForEach(items, id: \.id) { item in
                Button { choose(item.id) } label: {
                    HStack {
                        Text(item.title).font(S.text(14, weight: .medium)).foregroundStyle(selection == item.id ? S.ink : S.sub)
                        Spacer(minLength: 8)
                        if selection == item.id { Image(systemName: "checkmark").font(.system(size: 24, weight: .semibold)).foregroundStyle(S.ink) }
                    }
                    .frame(minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == item.id ? .isSelected : [])
                Rectangle().fill(S.hair).frame(height: 1)
            }
        }
    }

    private var capsule: some View {
        HStack(spacing: 2) {
            ForEach(items, id: \.id) { item in
                Button { choose(item.id) } label: {
                    Text(item.title)
                        .font(S.text(14, weight: .medium))
                        .lineLimit(1)
                        .padding(.horizontal, 6)
                        .foregroundStyle(selection == item.id ? S.ink : S.sub)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(
                            Capsule().fill(selection == item.id ? S.card : Color.clear)
                                .shadow(color: Color.black.opacity(selection == item.id ? 0.06 : 0), radius: 4, y: 1)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == item.id ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Capsule().fill(S.edge.opacity(0.7)))
    }
}
