import SwiftUI
import UIKit
import PhotoCore

/// Schriften nach Projektstandard Design (14.12.2026 23:25): iOS-Systemschrift (SF Pro), Zahlen und Daten in SF Pro Rounded.
/// Keine Versal-Titel, keine Serifen. Alle Größen wachsen mit der Textgröße des iPhones mit.
enum Typo {
    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: uiStyle(style)).scaledValue(for: size)
    }

    private static func uiStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }

    /// Titel: halbfett, etwas kleiner als die früheren schmalen Versal-Titel.
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        .system(size: scaled(size * 0.74, style), weight: .semibold)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: weight)
    }

    /// Aktenzeichen, Daten, Seitenzahlen.
    static func mono(_ size: CGFloat, _ style: Font.TextStyle = .caption) -> Font {
        .system(size: scaled(size, style), weight: .medium, design: .rounded)
    }

    /// Kleine Überschrift über einem Abschnitt.
    static let label = text(13, .semibold, .footnote)
}

/// Eigene Strich-Symbole (Entwurf „Registratur“: keine Farbkreise, keine SF-Symbole in der Leiste).
enum Glyph: String {
    case shelf, deadlines, scan, emergency, person, search, share, check, back

    /// Pfade im 24er-Raster (aus den Entwürfen übernommen).
    var path: String {
        switch self {
        case .shelf: return "M4 3h6v18H4zM10 5h4v16h-4M14 7h6v14h-6M6 16h2"
        case .deadlines: return "M3 13h18M7 9v8M12 6v14M17 10v6"
        case .scan: return "M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M4 12h16"
        case .emergency: return "M3 7h7l2 2h9v11H3zM12 11v6M9 14h6"
        case .person: return ""
        case .search: return "M15.5 15.5L21 21"
        case .share: return "M12 3v12M7 8l5-5 5 5M5 12v9h14v-9"
        case .check: return "M5 12l4 4 10-10"
        case .back: return "M15 5l-7 7 7 7"
        }
    }
}

/// Zeichnet ein `Glyph` als Linie.
struct GlyphShape: Shape {
    let glyph: Glyph

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.midX - 12 * s, oy = rect.midY - 12 * s
        var p = SVGPath.parse(glyph.path, scale: s, offset: CGPoint(x: ox, y: oy))
        switch glyph {
        case .person:
            p.addEllipse(in: CGRect(x: ox + 8.5 * s, y: oy + 4 * s, width: 7 * s, height: 7 * s))
            p.move(to: CGPoint(x: ox + 5 * s, y: oy + 21 * s))
            p.addCurve(to: CGPoint(x: ox + 19 * s, y: oy + 21 * s),
                       control1: CGPoint(x: ox + 6 * s, y: oy + 16 * s), control2: CGPoint(x: ox + 18 * s, y: oy + 16 * s))
        case .search:
            p.addEllipse(in: CGRect(x: ox + 4 * s, y: oy + 4 * s, width: 13 * s, height: 13 * s))
        default:
            break
        }
        return p
    }
}

struct GlyphView: View {
    let glyph: Glyph
    var size: CGFloat = 22
    var weight: CGFloat = 1.8

    var body: some View {
        GlyphShape(glyph: glyph)
            .stroke(style: StrokeStyle(lineWidth: weight, lineCap: .square, lineJoin: .miter))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Mini-Leser für die einfachen Pfade oben (M, L, H, V, Z, groß und klein).
enum SVGPath {
    static func parse(_ d: String, scale: CGFloat, offset: CGPoint) -> Path {
        var path = Path()
        var tokens: [String] = []
        var current = ""
        for ch in d {
            if ch.isLetter {
                if !current.isEmpty { tokens.append(current); current = "" }
                tokens.append(String(ch))
            } else if ch == " " || ch == "," {
                if !current.isEmpty { tokens.append(current); current = "" }
            } else if ch == "-" && !current.isEmpty {
                tokens.append(current); current = "-"
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { tokens.append(current) }

        var i = 0
        var cmd = "M"
        var pt = CGPoint.zero
        var start = CGPoint.zero
        func num() -> CGFloat {
            defer { i += 1 }
            return i < tokens.count ? CGFloat(Double(tokens[i]) ?? 0) : 0
        }
        func place(_ p: CGPoint) -> CGPoint { CGPoint(x: offset.x + p.x * scale, y: offset.y + p.y * scale) }
        while i < tokens.count {
            if let c = tokens[i].first, c.isLetter {
                cmd = String(c)
                i += 1
                if cmd == "Z" || cmd == "z" {
                    path.closeSubpath()
                    pt = start
                    continue
                }
            }
            switch cmd {
            case "M", "m":
                let x = num(), y = num()
                pt = cmd == "M" ? CGPoint(x: x, y: y) : CGPoint(x: pt.x + x, y: pt.y + y)
                start = pt
                path.move(to: place(pt))
                cmd = cmd == "M" ? "L" : "l"
            case "L", "l":
                let x = num(), y = num()
                pt = cmd == "L" ? CGPoint(x: x, y: y) : CGPoint(x: pt.x + x, y: pt.y + y)
                path.addLine(to: place(pt))
            case "H", "h":
                let x = num()
                pt.x = cmd == "H" ? x : pt.x + x
                path.addLine(to: place(pt))
            case "V", "v":
                let y = num()
                pt.y = cmd == "V" ? y : pt.y + y
                path.addLine(to: place(pt))
            default:
                i += 1
            }
        }
        return path
    }
}

/// Kopf eines Hauptbildschirms: Aktenzeichen-Zeile in Schreibmaschinenschrift über einem schmalen Versal-Titel.
struct ScreenHeader<Trailing: View>: View {
    let meta: String
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(meta).font(Typo.mono(12)).foregroundStyle(Palette.sub).tracking(0.6)
                    .lineLimit(2).minimumScaleFactor(0.8)
                Text(title).font(Typo.head(40)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(meta: String, title: String) {
        self.init(meta: meta, title: title) { EmptyView() }
    }
}

/// Abschnitts-Zeile in Versalien mit Nebenangabe rechts (z. B. „Nächste Fristen · alle 6 ›“).
struct SectionLabel: View {
    let title: String
    var detail: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(Typo.label).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let detail { Text(detail).font(Typo.text(13, .semibold, .footnote)).foregroundStyle(Palette.sub) }
        }
        .padding(.horizontal, 20)
    }
}

/// Großer Pillenknopf in Schwarz (kein Verlauf, kein Schatten).
struct SlabButtonStyle: ButtonStyle {
    var filled = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, .semibold, .headline))
            .foregroundStyle(filled ? Palette.onInk : Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 12)
            .background(filled ? Palette.ink : Palette.card, in: Capsule())
            .overlay(Capsule().stroke(Palette.hair, lineWidth: filled ? 0 : Palette.rule))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

extension ButtonStyle where Self == SlabButtonStyle {
    static var slab: SlabButtonStyle { SlabButtonStyle() }
    static var slabOutline: SlabButtonStyle { SlabButtonStyle(filled: false) }
}

/// Unterstrichener Textknopf („ändern“).
struct UnderlineLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub).underline()
        }
        .buttonStyle(.plain)
    }
}

/// Zitat einer Textstelle aus dem Papier mit Herkunft (Seite, Zeile, Sicherheit) – Pflicht bei jeder erkannten Frist.
struct QuoteBox: View {
    let quote: String
    let source: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("„" + quote + "“").font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(source).font(Typo.mono(11.5)).foregroundStyle(Palette.sub)
        }
        .padding(.horizontal, 11).padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.tint, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Weiße Karte mit feiner Linie (Projektstandard Design: Radius 16, Linie #ECEDF0, sehr leichter Schatten).
struct RuledBox: ViewModifier {
    var color: Color = Palette.hair
    var dashed = false

    func body(content: Content) -> some View {
        content
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(color, style: StrokeStyle(lineWidth: Palette.rule, dash: dashed ? [6, 4] : []))
            )
            .shadow(color: .black.opacity(dashed ? 0 : 0.05), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func ruled(_ color: Color = Palette.hair, dashed: Bool = false) -> some View { modifier(RuledBox(color: color, dashed: dashed)) }

    /// Haarlinie unter einer Zeile.
    func hairline() -> some View {
        overlay(alignment: .bottom) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }
}

/// Text des Ortes einer Textstelle, z. B. „Seite 2, Zeile 14 · sicher erkannt“.
func sourceLine(_ d: Deadline) -> String {
    var parts: [String] = []
    if let page = d.page, let line = d.line { parts.append(T("source.pageLine", page, line)) }
    parts.append(d.certainty.label)
    return parts.joined(separator: " · ")
}
