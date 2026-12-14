import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Grundriss“ (Entwürfe Fassung 4, `entwuerfe/v4/`, je Bildschirm Variante P1):
/// Tusche-Schwarz auf kühlem Pauspapier-Grau, ein Fineliner-Ultramarin für Handlungen, Haarlinien statt Karten,
/// keine Rundung, Zahlen und Etiketten in Schreibmaschinenschrift, Maßketten für Fortschritt und Budget.
/// Alle Stilwerte stehen nur hier, damit ein späterer Stilwechsel an einer Stelle passiert.
enum Grundriss {
    // MARK: Farben (hell wie im Entwurf, dunkel passend abgeleitet)

    /// Akzent als feste Farbe (Theme des Kerns, Knopf-Flächen mit weißer Schrift, Kontrast etwa 6,6:1).
    static let accentHex: UInt32 = 0x2B3BE8
    static let inkHex: UInt32 = 0x14161A
    static let accentFill = Color(hex: accentHex)

    /// Pauspapier-Grau (Hintergrund).
    static let bg = dynamic(light: 0xECEEEF, dark: 0x111315)
    /// Tusche (Text, Linien).
    static let ink = dynamic(light: inkHex, dark: 0xECEEEF)
    /// Grau für Nebentexte (auf dem Hintergrund mindestens 4,5:1).
    static let mute = dynamic(light: 0x5C6168, dark: 0xA4AAB2)
    /// Haarlinien.
    static let line = ink
    /// Helle Fläche für Kästen.
    static let card = dynamic(light: 0xF7F8F8, dark: 0x1B1E22)
    /// Heller Akzentgrund (ausgewählte Zeile).
    static let tint = dynamic(light: 0xDCE0FA, dark: 0x232A5C)
    /// Akzent für Schrift und Linien (im Dunkeln aufgehellt, damit lesbar).
    static let accent = dynamic(light: accentHex, dark: 0x8F99FF)
    /// Schrift auf der Akzentfläche.
    static let onAccent = Color.white

    // MARK: Maße

    static let hairline: CGFloat = 1
    static let gutter: CGFloat = 16
    /// Abstand der Teilstriche in der Maßleiste.
    static let tickSpacing: CGFloat = 24

    // MARK: Schriften (alle wachsen mit der eingestellten Schriftgröße)

    static let title = Font.system(.largeTitle, design: .default, weight: .heavy)
    static let title2 = Font.system(.title, design: .default, weight: .heavy)
    static let heading = Font.system(.title3, design: .default, weight: .heavy)
    static let rowTitle = Font.system(.body, design: .default, weight: .semibold)
    static let strong = Font.system(.body, design: .default, weight: .heavy)
    static let note = Font.system(.footnote, design: .default)
    /// Etiketten und Maßzahlen (12 pt, Schreibmaschinenschrift).
    static let label = Font.system(.caption, design: .monospaced)
    /// Nummern und Preise in Zeilen.
    static let figure = Font.system(.footnote, design: .monospaced, weight: .semibold)
    /// Große Nummer (nächster Schritt).
    static let bigFigure = Font.system(.title, design: .monospaced, weight: .semibold)

    /// Zweistellige Nummer wie im Plan: 1 → „01“.
    static func number(_ value: Int) -> String {
        String(format: "%02d", value)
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

    /// Kasten: helle Fläche mit Haarlinie (oder Akzentrand), ohne Rundung und ohne Schatten.
    func grundrissBox(accented: Bool = false) -> some View {
        background(Grundriss.card)
            .overlay(Rectangle().strokeBorder(accented ? Grundriss.accent : Grundriss.line,
                                              lineWidth: accented ? 2 : Grundriss.hairline))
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
        Text(text.uppercased(with: AppLanguage.locale))
            .font(Grundriss.label)
            .tracking(1)
            .foregroundStyle(color)
    }
}

/// Maßleiste unter großen Titeln: Grundlinie mit Teilstrichen.
struct Massleiste: View {
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            Path { path in
                path.move(to: CGPoint(x: 0, y: height - 0.5))
                path.addLine(to: CGPoint(x: width, y: height - 0.5))
                var x: CGFloat = 0.5
                while x < width {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: height))
                    x += Grundriss.tickSpacing
                }
                path.move(to: CGPoint(x: width - 0.5, y: 0))
                path.addLine(to: CGPoint(x: width - 0.5, y: height))
            }
            .stroke(Grundriss.line, lineWidth: Grundriss.hairline)
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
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
                    Text(leading.uppercased(with: AppLanguage.locale))
                        .foregroundStyle(Grundriss.ink)
                    Spacer(minLength: 8)
                    Text(trailing.uppercased(with: AppLanguage.locale))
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
            let width = geo.size.width
            let height = geo.size.height
            let mid = height / 2
            let x = width * CGFloat(progress)
            ZStack(alignment: .topLeading) {
                Path { path in
                    path.move(to: CGPoint(x: 0, y: mid))
                    path.addLine(to: CGPoint(x: width, y: mid))
                    path.move(to: CGPoint(x: 0.5, y: 0))
                    path.addLine(to: CGPoint(x: 0.5, y: height))
                    path.move(to: CGPoint(x: width - 0.5, y: 0))
                    path.addLine(to: CGPoint(x: width - 0.5, y: height))
                }
                .stroke(Grundriss.line, lineWidth: Grundriss.hairline)
                if x > 0 {
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: mid))
                        path.addLine(to: CGPoint(x: x, y: mid))
                    }
                    .stroke(Grundriss.accent, lineWidth: 5)
                    Path { path in
                        let end = min(max(x, 1), width - 1)
                        path.move(to: CGPoint(x: end, y: 0))
                        path.addLine(to: CGPoint(x: end, y: height))
                    }
                    .stroke(Grundriss.accent, lineWidth: 2)
                }
            }
        }
        .frame(height: 16)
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
                    Text(trailing).font(Grundriss.figure).foregroundStyle(Grundriss.ink)
                }
                if showsArrow {
                    Text("→").font(Grundriss.figure).foregroundStyle(Grundriss.ink).accessibilityHidden(true)
                }
            }
            .padding(.vertical, 11)
            Hairline()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Breiter eckiger Knopf in Fineliner-Ultramarin, rechts ein Pfeil.
struct GrundrissButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.label
                .font(.system(.body, design: .default, weight: .bold))
                .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            Text("→").font(.system(.body, design: .monospaced, weight: .semibold)).accessibilityHidden(true)
        }
        .foregroundStyle(Grundriss.onAccent)
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity, minHeight: 54)
        .background(Grundriss.accentFill.opacity(isEnabled ? 1 : 0.4))
        .contentShape(Rectangle())
        .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

/// Zweiter Knopf: Haarlinie, Tusche-Schrift, keine Fläche.
struct GrundrissOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .default, weight: .semibold))
            .foregroundStyle(Grundriss.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 48)
            .overlay(Rectangle().strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
            .contentShape(Rectangle())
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
