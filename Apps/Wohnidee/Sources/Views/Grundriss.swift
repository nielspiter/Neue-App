import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Etapio leicht“ (koordination/DESIGN_STANDARD.md, 16.12.2026; Aufbau aus Fassung 4 bleibt):
/// Weiß und kühles Hellgrau, Systemschrift, feine Linien, Radius 20, ein Ultramarin-Akzent für Handlungen,
/// Pillen-Knöpfe, keine Versalien-Etiketten, keine Schreibmaschinenschrift. Name „Grundriss“ bleibt als Bezeichner.
/// Alle Stilwerte stehen nur hier, damit ein späterer Stilwechsel an einer Stelle passiert.
enum Grundriss {
    // MARK: Farben (hell wie im Entwurf, dunkel passend abgeleitet)

    /// Akzent als feste Farbe (Theme des Kerns, Knopf-Flächen mit weißer Schrift, Kontrast etwa 6,6:1).
    static let accentHex: UInt32 = 0x2B3BE8
    static let inkHex: UInt32 = 0x111318
    static let accentFill = Color(hex: accentHex)

    /// Hintergrund: Weiß, im Dunkeln echtes Dunkel.
    static let bg = dynamic(light: 0xFFFFFF, dark: 0x0B0B0F)
    /// Tusche (Text, Linien).
    static let ink = dynamic(light: inkHex, dark: 0xF2F3F5)
    /// Grau für Nebentexte (auf dem Hintergrund mindestens 4,5:1).
    static let mute = dynamic(light: 0x6B7280, dark: 0x9CA3AF)
    /// Feine Linien.
    static let line = dynamic(light: 0xECEDF0, dark: 0x2A2C33)
    /// Helle Fläche für Kästen.
    static let card = dynamic(light: 0xF6F7F9, dark: 0x16171C)
    /// Heller Akzentgrund (ausgewählte Zeile).
    static let tint = dynamic(light: 0xECEEFD, dark: 0x1E2350)
    /// Akzent für Schrift und Linien (im Dunkeln aufgehellt, damit lesbar).
    static let accent = dynamic(light: accentHex, dark: 0x8F99FF)
    /// Schrift auf der Akzentfläche.
    static let onAccent = Color.white

    // MARK: Maße

    static let hairline: CGFloat = 1
    static let gutter: CGFloat = 16
    /// Abstand der Teilstriche in der Maßleiste.
    static let tickSpacing: CGFloat = 24
    /// Rundung von Karten und Kästen.
    static let radius: CGFloat = 20

    // MARK: Schriften (alle wachsen mit der eingestellten Schriftgröße)

    static let title = Font.system(.largeTitle, design: .default, weight: .semibold)
    static let title2 = Font.system(.title, design: .default, weight: .semibold)
    static let heading = Font.system(.title3, design: .default, weight: .semibold)
    static let rowTitle = Font.system(.body, design: .default, weight: .semibold)
    static let strong = Font.system(.body, design: .default, weight: .semibold)
    static let note = Font.system(.footnote, design: .default)
    /// Etiketten und Maßzahlen (Systemschrift, grau).
    static let label = Font.system(.footnote, design: .default)
    /// Nummern und Preise in Zeilen.
    static let figure = Font.system(.footnote, design: .rounded, weight: .semibold)
    /// Große Nummer (nächster Schritt).
    static let bigFigure = Font.system(.title, design: .rounded, weight: .regular)

    /// Nummer eines Schritts (schlicht, ohne führende Null).
    static func number(_ value: Int) -> String {
        String(value)
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            Grundriss.uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

extension View {
    /// Pauspapier-Hintergrund über den ganzen Bildschirm, Tusche als Grundfarbe der Schrift.
    func grundrissScreen() -> some View {
        foregroundStyle(Grundriss.ink)
            .background(Grundriss.bg.ignoresSafeArea())
    }

    /// Karte: hellgraue Fläche, Radius 20, feine Linie (oder Akzentrand für das Wichtigste).
    func grundrissBox(accented: Bool = false) -> some View {
        background(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).fill(accented ? Grundriss.bg : Grundriss.card))
            .overlay(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous)
                .strokeBorder(accented ? Grundriss.accent.opacity(0.35) : Grundriss.line, lineWidth: Grundriss.hairline))
            .shadow(color: .black.opacity(accented ? 0.05 : 0), radius: 8, y: 4)
            .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
    }
}

/// Haarlinie über die ganze Breite.
struct Hairline: View {
    var color: Color = Grundriss.line
    var body: some View {
        Rectangle().fill(color).frame(height: Grundriss.hairline).accessibilityHidden(true)
    }
}

/// Doppellinie über einer Summe.
struct DoubleRule: View {
    var body: some View {
        VStack(spacing: 2) {
            Hairline()
            Hairline()
        }
        .accessibilityHidden(true)
    }
}

/// Etikett in Schreibmaschinen-Großbuchstaben, grau.
struct SectionLabel: View {
    let text: String
    var color: Color = Grundriss.mute

    init(_ text: String, color: Color = Grundriss.mute) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(Grundriss.label.weight(.medium))
            .foregroundStyle(color)
    }
}

/// Früher Maßleiste unter großen Titeln; im leichten Stil bewusst leer (Weißraum statt Teilstriche).
struct Massleiste: View {
    var body: some View { Color.clear.frame(height: 0).accessibilityHidden(true) }
}

/// Fortschritt als bemaßte Strecke: Grundlinie, Endstriche, gefüllter Akzentteil, darüber links und rechts Maße.
struct Masskette: View {
    /// 0 bis 1; Werte darüber oder darunter werden begrenzt.
    let progress: Double
    var leading: String = ""
    var trailing: String = ""

    private var clamped: Double { progress.isFinite ? min(max(progress, 0), 1) : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !leading.isEmpty || !trailing.isEmpty {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(leading)
                        .foregroundStyle(Grundriss.ink)
                    Spacer(minLength: 8)
                    Text(trailing)
                        .foregroundStyle(Grundriss.mute)
                        .multilineTextAlignment(.trailing)
                }
                .font(Grundriss.label)
            }
            MasskettenLinie(progress: clamped)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([leading, trailing].filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityValue("\(Int((clamped * 100).rounded())) %")
    }
}

private struct MasskettenLinie: View {
    let progress: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Grundriss.card)
                    .overlay(Capsule().strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
                if progress > 0 {
                    Capsule().fill(Grundriss.accentFill)
                        .frame(width: max(8, geo.size.width * CGFloat(progress)))
                }
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}

/// Großer Titel mit Etikett darüber und Maßleiste darunter.
struct GrundrissTitle: View {
    let title: String
    var label: String?
    var font: Font = Grundriss.title

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let label { SectionLabel(label) }
            Text(title)
                .font(font)
                .foregroundStyle(Grundriss.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Massleiste().padding(.top, 8)
        }
    }
}

/// Verzeichnis-Zeile: Nummer „01“ in Schreibmaschinenschrift, Text, rechts optional ein Maß, darunter eine Haarlinie.
struct IndexRow: View {
    let number: Int
    let title: String
    var detail: String?
    var trailing: String?
    var numberColor: Color = Grundriss.mute
    var showsArrow = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text(Grundriss.number(number))
                    .font(Grundriss.figure)
                    .foregroundStyle(numberColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Grundriss.rowTitle).foregroundStyle(Grundriss.ink)
                    if let detail, !detail.isEmpty {
                        Text(detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    }
                }
                Spacer(minLength: 8)
                if let trailing {
                    Text(trailing).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                if showsArrow {
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Grundriss.mute).accessibilityHidden(true)
                }
            }
            .padding(.vertical, 11)
            Hairline()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Breiter Pillen-Knopf in Ultramarin.
struct GrundrissButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.label
                .font(.system(.body, design: .default, weight: .bold))
                .multilineTextAlignment(.leading)
        }
        .foregroundStyle(Grundriss.onAccent)
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity, minHeight: 54)
        .background(Capsule().fill(Grundriss.accentFill.opacity(isEnabled ? 1 : 0.4)))
        .contentShape(Capsule())
        .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

/// Zweiter Knopf: Pille mit feiner Linie, dunkle Schrift, keine Fläche.
struct GrundrissOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .default, weight: .semibold))
            .foregroundStyle(Grundriss.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 48)
            .overlay(Capsule().strokeBorder(Grundriss.line, lineWidth: 1.5))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == GrundrissButtonStyle {
    static var grundriss: GrundrissButtonStyle { GrundrissButtonStyle() }
}

extension ButtonStyle where Self == GrundrissOutlineButtonStyle {
    static var grundrissOutline: GrundrissOutlineButtonStyle { GrundrissOutlineButtonStyle() }
}

/// Budget eines Raums als Maßkette: geschätzte Kosten der erledigten Schritte (Spanne aus dem Vorschlag) gegen das
/// gewählte Budget, bei freiem Budget gegen die Summe des Vorschlags. Ohne Preise im Vorschlag: nichts.
struct BudgetMasskette: View {
    let room: SavedRoom
    let proposal: InteriorProposal

    var body: some View {
        let cost = room.doneCost(in: proposal)
        let spent = Double(cost.min + cost.max) / 2
        // Geschätzt aus den Preisspannen der erledigten Schritte; tatsächliche Ausgaben speichert die App nicht.
        let spentText = cost.max <= 0 ? Int.zero.euro : InteriorProposal.rangeText(cost.min, cost.max)
        if room.budget > 0 {
            Masskette(progress: spent / Double(room.budget),
                      leading: T("plan.cost.done", spentText),
                      trailing: T("ideas.cost.budget", room.budget.euro))
        } else if proposal.totalMax > 0 {
            Masskette(progress: spent / (Double(proposal.totalMin + proposal.totalMax) / 2),
                      leading: T("plan.cost.done", spentText),
                      trailing: T("ideas.cost.plan", proposal.totalText))
        }
    }
}
