import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Kreidekreis“ (entwuerfe/gen_stile.py, Platz 1 der Entwurfs-Frage vom 14.12.2026).
/// Alle Farben, Schriften und kleinen Bausteine des Stils stehen hier, damit ein späterer Stilwechsel nur diese Datei
/// (und das Theme in `Recipe.swift`) betrifft.
///
/// Regeln des Stils: kühles Putzgrau als Grund, Kreide-Violett als einziger Akzent (auf Akzent weiß), Kreidegelb NUR
/// für Markierungen (Kreidekreis, „jetzt“-Strich), Haarlinien statt Karten, 2-pt-Ecken, keine Schatten.
enum Style {
    // MARK: Farben (hell wie Entwurf, dunkel passend aufgehellt)

    static let paper = dynamic(light: 0xECEEEC, dark: 0x141617)
    static let ink = dynamic(light: 0x17191A, dark: 0xECEEEC)
    static let mute = dynamic(light: 0x454C4E, dark: 0xA9B0B2)
    /// Kreide-Violett: Knöpfe, große Zahlen, Nummern.
    static let accent = dynamic(light: 0x5B3CC4, dark: 0x8A70EC)
    static let onAccent = Color.white
    /// Kreidegelb: nur für Markierungen (Kreidekreis um die Fundstelle, Strich „jetzt“).
    static let chalk = Color(hex: 0xF2C230)
    static let line = dynamic(light: 0xBFC5C4, dark: 0x3A4143)
    static let ok = dynamic(light: 0x2E7D4F, dark: 0x62C48D)
    static let warn = dynamic(light: 0xC25E00, dark: 0xF09A4C)
    static let bad = dynamic(light: 0xB3261E, dark: 0xF2786F)

    // MARK: Maße

    static let corner: CGFloat = 2
    static let stroke: CGFloat = 1.5
    static let gutter: CGFloat = 22

    // MARK: Schriften (Dateien in Resources/Fonts, eingetragen unter UIAppFonts in project.yml)

    enum FontName {
        static let display = "BricolageGrotesque-ExtraBold"
        static let heading = "BricolageGrotesque-Bold"
        static let text = "AtkinsonHyperlegible-Regular"
        static let textBold = "AtkinsonHyperlegible-Bold"
        static let mono = "IBMPlexMono-Medium"
    }

    /// Große Überschriften und Zahlen (Bricolage Grotesque, extrafett). Wächst mit der Textgröße des iPhones.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom(FontName.display, size: size, relativeTo: style)
    }

    /// Zwischenüberschriften, Knöpfe, Namen von Stellen (Bricolage Grotesque, fett).
    static func heading(_ size: CGFloat = 17, relativeTo style: Font.TextStyle = .headline) -> Font {
        .custom(FontName.heading, size: size, relativeTo: style)
    }

    /// Fließtext (Atkinson Hyperlegible).
    static func text(_ size: CGFloat = 16, relativeTo style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        .custom(bold ? FontName.textBold : FontName.text, size: size, relativeTo: style)
    }

    /// Kleine Beschriftungen, Stempel, Uhrzeiten (IBM Plex Mono).
    static func label(_ size: CGFloat = 12.5, relativeTo style: Font.TextStyle = .caption) -> Font {
        .custom(FontName.mono, size: size, relativeTo: style)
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

/// Kleine Überschrift in Schreibmaschinenschrift („Kontrollfotos · nächste 14 Tage“).
struct MonoLabel: View {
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

/// Haarlinie statt Karte.
struct Hairline: View {
    var dashed = false

    var body: some View {
        if dashed {
            Line().stroke(Style.line, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .frame(height: 1)
                .accessibilityHidden(true)
        } else {
            Rectangle().fill(Style.line).frame(height: 1).accessibilityHidden(true)
        }
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            return path
        }
    }
}

/// Stempel: Wort in Großbuchstaben mit Rahmen in der Stufenfarbe („BALD HANDELN“).
struct Stamp: View {
    let text: String
    let tint: Color
    var large = false

    var body: some View {
        Text(text.uppercased())
            .font(Style.label(large ? 14 : 10.5, relativeTo: large ? .subheadline : .caption2))
            .tracking(large ? 1.4 : 1.1)
            .foregroundStyle(tint)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, large ? 10 : 7)
            .padding(.vertical, large ? 4 : 2)
            .overlay(RoundedRectangle(cornerRadius: Style.corner).strokeBorder(tint, lineWidth: 2))
    }
}

/// Stufen-Treppe: drei Balken, gefüllt bis zur Stufe, daneben „Stufe n/3“.
struct StageSteps: View {
    let stage: Int
    let tint: Color
    var height: CGFloat = 14

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                Group {
                    if index < stage {
                        Rectangle().fill(tint)
                    } else {
                        Rectangle().strokeBorder(tint, lineWidth: 1.5)
                    }
                }
                .frame(width: 7, height: height * CGFloat(index + 1) / 3 + 3)
            }
            Text(T("stage.short", "\(stage)"))
                .font(Style.label(11, relativeTo: .caption2))
                .foregroundStyle(tint)
                .padding(.leading, 4)
                .fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("stage.a11y", "\(stage)"))
    }
}

/// Stempel und Treppe für eine Dringlichkeit, in deren Farbe.
struct UrgencyMark: View {
    let level: Urgency
    var large = false

    var body: some View {
        HStack(alignment: .bottom, spacing: large ? 10 : 8) {
            Stamp(text: level.title, tint: level.tint, large: large)
            StageSteps(stage: level.stage, tint: level.tint, height: large ? 18 : 14)
        }
    }
}

/// Handgezogener Kreidekreis (gleiche Linie wie im Entwurf: leicht offen, nicht ganz rund).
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

/// Foto einer Stelle mit Kreidekreis um die Bildmitte (dort liegt die Fundstelle, die Kamera zielt darauf).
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
                Rectangle().fill(Style.line.opacity(0.6))
                Image(systemName: kind.symbol).font(.system(size: min(width, height) * 0.34)).foregroundStyle(Style.mute)
            }
            if circled {
                ChalkCircle()
                    .stroke(Style.chalk, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: width * 0.62, height: height * 0.56)
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: Style.corner))
        .accessibilityHidden(true)
    }
}

/// Großer Haupt-Knopf: Kreide-Violett, weiße Schrift, 2-pt-Ecken.
struct ChalkPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Style.heading(17))
            .foregroundStyle(Style.onAccent)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, 16)
            .background(Style.accent.opacity(isEnabled ? 1 : 0.4), in: RoundedRectangle(cornerRadius: Style.corner))
            .opacity(configuration.isPressed ? 0.82 : 1)
            .contentShape(Rectangle())
    }
}

/// Zweiter Knopf: Rahmen in Textfarbe, keine Füllung.
struct ChalkOutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Style.heading(15, relativeTo: .subheadline))
            .foregroundStyle(Style.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, 12)
            .overlay(RoundedRectangle(cornerRadius: Style.corner).strokeBorder(Style.ink, lineWidth: Style.stroke))
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == ChalkPrimaryButtonStyle {
    static var chalkPrimary: ChalkPrimaryButtonStyle { ChalkPrimaryButtonStyle() }
}

extension ButtonStyle where Self == ChalkOutlineButtonStyle {
    static var chalkOutline: ChalkOutlineButtonStyle { ChalkOutlineButtonStyle() }
}

extension View {
    /// Putzgrauer Grund des Stils (statt `screenBackground()` des Kerns, der bei `backdrop: .plain` reines Weiß zeigt).
    func wandBackground() -> some View {
        background(Style.paper.ignoresSafeArea())
    }
}
