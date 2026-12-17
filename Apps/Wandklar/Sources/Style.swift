import SwiftUI
import UIKit
import PhotoCore

/// Grundstil nach dem Projektstandard Design des Inhabers (koordination/DESIGN_STANDARD.md, 14.12.2026 23:25):
/// hell und leicht, kühles Hellgrau mit weißen Karten (Radius 20, sehr leichter Schatten), iOS-Systemschrift,
/// eine Akzentfarbe Himmelblau, ein klarer Hauptknopf in Pillenform. Markenzeichen: der feine Kreidekreis um die Fundstelle.
/// Alle Farben, Schriften und kleinen Bausteine stehen hier, damit ein Stilwechsel nur diese Datei
/// (und das Theme in `Recipe.swift`) betrifft.
enum Style {
    // MARK: Farben (hell / dunkel)

    /// Grund der Bildschirme.
    static let paper = dynamic(light: 0xF6F7F9, dark: 0x0B0B0F)
    /// Karten und Flächen auf dem Grund.
    static let card = dynamic(light: 0xFFFFFF, dark: 0x16171C)
    /// Hellgraue Fläche (z. B. „Auch möglich“, Zweitknöpfe).
    static let soft = dynamic(light: 0xF1F2F4, dark: 0x1F2027)
    static let ink = dynamic(light: 0x111318, dark: 0xF2F3F5)
    static let mute = dynamic(light: 0x6B7280, dark: 0x9CA3AF)
    /// Himmelblau: große Zahlen, Markierungen, Auswahl, Kreidekreis.
    static let accent = dynamic(light: 0x0EA5E9, dark: 0x38BDF8)
    /// Himmelblau für kleine Schrift (dunkler, damit gut lesbar).
    static let accentText = dynamic(light: 0x0369A1, dark: 0x7DD3FC)
    /// Helle Tönung des Akzents.
    static let accentTint = dynamic(light: 0xE6F6FD, dark: 0x0C2A38)
    static let onAccent = Color.white
    /// Feine Linie.
    static let line = dynamic(light: 0xECEDF0, dark: 0x26272E)
    /// Stufenfarben (Ampel, sachlich nötig).
    static let ok = dynamic(light: 0x15803D, dark: 0x4ADE80)
    static let warn = dynamic(light: 0xC2410C, dark: 0xFB923C)
    static let bad = dynamic(light: 0xB91C1C, dark: 0xF87171)

    // MARK: Maße

    static let corner: CGFloat = 20
    static let smallCorner: CGFloat = 12
    static let gutter: CGFloat = 20

    // MARK: Schriften (iOS-Systemschrift, wachsen mit der Textgröße des iPhones)
    // `size` beschreibt die Größe im Entwurf; die Schrift folgt dem Textstil `relativeTo`.

    /// Überschriften (halbfett).
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(style, design: .default, weight: .semibold)
    }

    /// Zwischenüberschriften, Knöpfe, Namen von Stellen (halbfett).
    static func heading(_ size: CGFloat = 17, relativeTo style: Font.TextStyle = .headline) -> Font {
        .system(style, design: .default, weight: .semibold)
    }

    /// Fließtext.
    static func text(_ size: CGFloat = 16, relativeTo style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        .system(style, design: .default, weight: bold ? .semibold : .regular)
    }

    /// Kleine Beschriftungen (normal geschrieben, grau, regular).
    static func label(_ size: CGFloat = 13, relativeTo style: Font.TextStyle = .footnote) -> Font {
        .system(style, design: .default, weight: .regular)
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

// MARK: - Stufen

extension Urgency {
    /// Stufe 1 bis 3 für die Treppe „Stufe n/3“.
    var stage: Int { rank + 1 }
}

// MARK: - Bausteine

/// Große Zahl, leicht und gerundet (wächst mit der Textgröße).
struct BigNumber: View {
    let value: Int
    var tint: Color = Style.ink
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 52

    var body: some View {
        Text("\(value)")
            .font(.system(size: size, weight: .regular, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(tint)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

/// Kleine Überschrift: normal geschrieben, grau, regular.
struct SmallHeading: View {
    let text: String
    var tint: Color = Style.mute

    var body: some View {
        Text(text)
            .font(Style.label())
            .foregroundStyle(tint)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Feine Trennlinie in Listen.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Style.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Stufe als weiche Pille: Tönung der Stufenfarbe, normaler Text.
struct Stamp: View {
    let text: String
    let tint: Color
    var large = false

    var body: some View {
        Text(text)
            .font(large ? .system(.subheadline, weight: .semibold) : .system(.caption, weight: .semibold))
            .foregroundStyle(tint)
            // Nie mitten im Wort umbrechen („Bal d…“, Bildschirmfoto 17.12.): eine Zeile, notfalls leicht verkleinert.
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, large ? 12 : 9)
            .padding(.vertical, large ? 5 : 3)
            .background(tint.opacity(0.12), in: Capsule())
    }
}

/// Feine Stufen-Treppe: drei schmale Balken, gefüllt bis zur Stufe, daneben „Stufe n/3“.
struct StageSteps: View {
    let stage: Int
    let tint: Color
    var height: CGFloat = 12

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(index < stage ? tint : tint.opacity(0.2))
                    .frame(width: 4, height: height * CGFloat(index + 1) / 3 + 2)
            }
            Text(T("stage.short", "\(stage)"))
                .font(.system(.caption, weight: .regular))
                .foregroundStyle(Style.mute)
                .padding(.leading, 5)
                .fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("stage.a11y", "\(stage)"))
    }
}

/// Stufe als Pille und Treppe, in der Stufenfarbe.
struct UrgencyMark: View {
    let level: Urgency
    var large = false

    var body: some View {
        // Nebeneinander, wenn Platz ist; in schmalen Zeilen die Treppe unter das Schild.
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 10) {
                Stamp(text: level.title, tint: level.tint, large: large).fixedSize()
                StageSteps(stage: level.stage, tint: level.tint, height: large ? 14 : 12)
            }
            VStack(alignment: .leading, spacing: 4) {
                Stamp(text: level.title, tint: level.tint, large: large)
                StageSteps(stage: level.stage, tint: level.tint, height: large ? 14 : 12)
            }
        }
    }
}

/// Handgezogener Kreidekreis (leicht offen, nicht ganz rund): das Markenzeichen der App.
struct ChalkCircle: Shape {
    func path(in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + rect.width * x / 100, y: rect.minY + rect.height * y / 100)
        }
        var path = Path()
        path.move(to: p(50, 6))
        path.addCurve(to: p(94, 50), control1: p(78, 5), control2: p(95, 24))
        path.addCurve(to: p(47, 94), control1: p(93, 77), control2: p(74, 95))
        path.addCurve(to: p(7, 48), control1: p(22, 93), control2: p(5, 74))
        path.addCurve(to: p(55, 8), control1: p(9, 25), control2: p(27, 9))
        return path
    }
}

/// Foto einer Stelle mit feinem Kreidekreis um die Bildmitte (dort liegt die Fundstelle, die Kamera zielt darauf).
struct ChalkPhoto: View {
    let photo: Data?
    var image: UIImage? = nil
    var kind: FindingKind = .other
    var width: CGFloat = 64
    var height: CGFloat = 64
    var circled = true

    private var resolved: UIImage? { image ?? photo.flatMap(UIImage.init(data:)) }

    var body: some View {
        ZStack {
            if let resolved {
                Image(uiImage: resolved).resizable().scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()
            } else {
                Rectangle().fill(Style.soft)
                Image(systemName: kind.symbol).font(.system(size: min(width, height) * 0.32, weight: .regular)).foregroundStyle(Style.mute)
            }
            if circled {
                ChalkCircle()
                    .stroke(Style.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: width * 0.62, height: height * 0.56)
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: Style.smallCorner, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Weiße Karte mit Radius 20 und sehr leichtem Schatten.
struct SoftCard: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

/// Hellgraue Fläche (ohne Schatten), z. B. „Auch möglich“.
struct SoftArea: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.soft, in: RoundedRectangle(cornerRadius: Style.smallCorner + 4, style: .continuous))
    }
}

/// Hauptknopf: Pille in Schwarz (im Dunkelmodus hell), ein klarer Knopf je Bildschirm.
struct ChalkPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, weight: .semibold))
            .foregroundStyle(Style.paper)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, 20)
            .background(Style.ink.opacity(isEnabled ? 1 : 0.3), in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(Capsule())
    }
}

/// Zweiter Knopf: hellgraue Pille, dunkle Schrift, kein Rahmen.
struct ChalkOutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, weight: .semibold))
            .foregroundStyle(Style.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, 14)
            .background(Style.soft, in: Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
            .contentShape(Capsule())
    }
}

extension ButtonStyle where Self == ChalkPrimaryButtonStyle {
    static var chalkPrimary: ChalkPrimaryButtonStyle { ChalkPrimaryButtonStyle() }
}

extension ButtonStyle where Self == ChalkOutlineButtonStyle {
    static var chalkOutline: ChalkOutlineButtonStyle { ChalkOutlineButtonStyle() }
}

extension View {
    /// Kühler hellgrauer Grund (im Dunkelmodus echtes Dunkel).
    func wandBackground() -> some View {
        background(Style.paper.ignoresSafeArea())
    }

    /// Weiße Karte, Radius 20, sehr leichter Schatten.
    func softCard(padding: CGFloat = 16) -> some View {
        modifier(SoftCard(padding: padding))
    }

    /// Hellgraue Fläche ohne Schatten.
    func softArea() -> some View {
        modifier(SoftArea())
    }
}
