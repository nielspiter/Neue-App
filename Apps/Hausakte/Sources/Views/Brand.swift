import SwiftUI
import UIKit
import PDFKit
import PhotoCore

/// Schriften nach Design „Klammer“: iOS-Systemschrift (SF Pro), Titel halbfett 32, Abschnitte halbfett 19,
/// die eine Hauptzahl je Bildschirm groß und leicht mit gleich breiten Ziffern. Alle Größen wachsen mit der Textgröße mit.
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

    /// Bildschirmtitel (halbfett 32).
    static var title: Font { .system(size: scaled(32, .largeTitle), weight: .semibold) }

    /// Abschnittstitel (halbfett 19).
    static var section: Font { .system(size: scaled(19, .title3), weight: .semibold) }

    /// Die eine große Zahl je Bildschirm (Datum, Anzahl): leicht, gleich breite Ziffern.
    static func hero(_ size: CGFloat = 62) -> Font {
        .system(size: scaled(size, .largeTitle), weight: .light).monospacedDigit()
    }
}

/// Eigene Strich-Symbole (Entwurf „Klammer“: Linien mit runden Enden, keine SF-Symbole in der Leiste).
enum Glyph: String {
    case shelf, deadlines, scan, emergency, person, search, share, check, back, mark

    /// Pfade im 24er-Raster (aus den Entwürfen übernommen).
    var path: String {
        switch self {
        case .shelf: return "M3 6.5h6l2 2h10V19H3z"
        case .deadlines: return "M4 6h16v14H4zM4 10h16M8 3v5M16 3v5"
        case .scan: return "M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M7 12h10"
        case .emergency: return "M5 4h14v17H5zM12 8v6M9 11h6"
        case .person: return ""
        case .search: return "M15.5 15.5L21 21"
        case .share: return "M12 3v12M7 8l5-5 5 5M5 12v9h14v-9"
        case .check: return "M5 12l4 4 10-10"
        case .back: return "M15 5l-7 7 7 7"
        case .mark: return "M9 4H5v16h4M15 4h4v16h-4"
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
            .stroke(style: StrokeStyle(lineWidth: weight, lineCap: .round, lineJoin: .round))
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

/// Kopf eines Hauptbildschirms: Titel halbfett 32, rechts optional die Marke, darunter eine graue Nebenzeile.
struct ScreenHeader<Trailing: View>: View {
    let meta: String
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center) {
                Text(title).font(Typo.title).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                trailing()
            }
            if !meta.isEmpty {
                Text(meta).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(meta: String, title: String) {
        self.init(meta: meta, title: title) { EmptyView() }
    }
}

/// Marke „Textstellen-Klammer“ als kleines Zeichen oben rechts.
struct BrandMark: View {
    var size: CGFloat = 24

    var body: some View {
        GlyphView(glyph: .mark, size: size, weight: 2.4)
            .foregroundStyle(Palette.tab)
    }
}

/// Abschnittstitel (halbfett 19) mit Nebenangabe rechts in Amethyst (z. B. „Mappen · 3 von 7 vollständig“).
struct SectionLabel: View {
    let title: String
    var detail: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(Typo.section).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let detail { Text(detail).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.tab) }
        }
        .padding(.horizontal, 20)
    }
}

/// Hauptknopf: Amethyst-Pille, Höhe 54. `filled: false` = weiße Pille mit Amethyst-Schrift (Nebenknopf).
/// Ausgeschaltet: graue Pille.
struct SlabButtonStyle: ButtonStyle {
    var filled = true
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, .semibold, .headline))
            .foregroundStyle(!isEnabled ? Palette.sub : filled ? Palette.onTab : Palette.tab)
            .frame(maxWidth: .infinity, minHeight: 54)
            .padding(.horizontal, 12)
            .background(!isEnabled ? Palette.off : filled ? Palette.tab : Palette.card, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

extension ButtonStyle where Self == SlabButtonStyle {
    static var slab: SlabButtonStyle { SlabButtonStyle() }
    static var slabOutline: SlabButtonStyle { SlabButtonStyle(filled: false) }
}

/// Textknopf in Amethyst („ändern“, „Umbenennen“).
struct UnderlineLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.tab)
        }
        .buttonStyle(.plain)
    }
}

/// Eine Seite der Textstellen-Klammer: offene eckige Klammer mit leicht runden Ecken.
struct BracketShape: Shape {
    var leading = true

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = min(4, rect.width, rect.height / 2)
        let edge = leading ? rect.minX : rect.maxX
        let open = leading ? rect.maxX : rect.minX
        let dir: CGFloat = leading ? 1 : -1
        p.move(to: CGPoint(x: open, y: rect.minY))
        p.addLine(to: CGPoint(x: edge + dir * r, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: edge, y: rect.minY + r), control: CGPoint(x: edge, y: rect.minY))
        p.addLine(to: CGPoint(x: edge, y: rect.maxY - r))
        p.addQuadCurve(to: CGPoint(x: edge + dir * r, y: rect.maxY), control: CGPoint(x: edge, y: rect.maxY))
        p.addLine(to: CGPoint(x: open, y: rect.maxY))
        return p
    }
}

/// Marke der App, die „Textstellen-Klammer“: eine wörtliche Stelle aus dem Papier, links von einer Amethyst-Klammer
/// (2 pt, voll) und rechts von einer blassen Klammer (35 %) gefasst. Überall, wo die Quelle einer Frist steht.
struct QuoteBracket: View {
    let text: String
    /// Mit „…“ (Zitat) oder ohne (hervorgehobene Zeile im Textauszug).
    var quoted = true
    /// Größer und halbfett (Textauszug beim Ablegen).
    var emphasized = false
    /// Hintergrund in der Klammer (z. B. weiß auf der getönten Hauptkarte).
    var fill: Color? = nil

    var body: some View {
        Text(quoted ? "„" + text + "“" : text)
            .font(emphasized ? Typo.text(17, .semibold) : Typo.text(14, .regular, .subheadline))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 12).padding(.trailing, 10).padding(.vertical, emphasized ? 7 : 5)
            .background(fill ?? Color.clear, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay(alignment: .leading) {
                BracketShape(leading: true)
                    .stroke(Palette.tab, lineWidth: 2)
                    .frame(width: 7)
                    .padding(.vertical, 1).padding(.leading, 1)
            }
            .overlay(alignment: .trailing) {
                BracketShape(leading: false)
                    .stroke(Palette.tab.opacity(0.35), lineWidth: 2)
                    .frame(width: 7)
                    .padding(.vertical, 1).padding(.trailing, 1)
            }
    }
}

/// Zitat einer Textstelle aus dem Papier mit Herkunft (Seite, Zeile, Sicherheit) – Pflicht bei jeder erkannten Frist.
struct QuoteBox: View {
    let quote: String
    let source: String
    var fill: Color? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            QuoteBracket(text: quote, fill: fill)
            Text(source).font(Typo.text(12.5, .regular, .caption)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Kleines Etikett in einer Kapsel (z. B. „sicher erkannt“, „noch 3 Tage“).
struct TagChip: View {
    let text: String
    var color: Color = Palette.sub
    var fill: Color = Palette.surface

    var body: some View {
        Text(text).font(Typo.text(12.5, .medium, .caption)).foregroundStyle(color)
            .lineLimit(1).minimumScaleFactor(0.8)
            .padding(.horizontal, 9).padding(.vertical, 4)
            .background(fill, in: Capsule())
    }
}

/// Kästchen zum Ankreuzen (Notfallmappe): leer mit grauem Rand, gewählt in Amethyst mit Haken.
struct CheckSquare: View {
    let on: Bool
    var round = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: round ? 12 : 7, style: .continuous)
                .fill(on ? Palette.tab : Color.clear)
            RoundedRectangle(cornerRadius: round ? 12 : 7, style: .continuous)
                .stroke(on ? Palette.tab : Palette.sub.opacity(0.45), lineWidth: 1.6)
            if on {
                GlyphView(glyph: .check, size: 16, weight: 2.4).foregroundStyle(Palette.onTab)
            }
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }
}

/// Gezeichnete Mini-Seite (graue Zeilen, eine Zeile in Amethyst), wenn es kein Bild der Seite gibt.
struct MiniPage: View {
    let width: CGFloat
    let height: CGFloat
    var marked = true

    var body: some View {
        let pad = max(4, width / 11)
        let inner = max(width - 2 * pad, 4)
        let lineH: CGFloat = max(2, height / 36)
        let gap: CGFloat = max(2, height / 36)
        let count = max(2, Int((height - 2 * pad - lineH - 6) / (lineH + gap)))
        let mark = min(3, count - 1)
        return VStack(alignment: .leading, spacing: gap) {
            RoundedRectangle(cornerRadius: 1)
                .fill(Color(white: 0.62))
                .frame(width: inner * 0.55, height: lineH + 1)
                .padding(.bottom, 3)
            ForEach(0..<count, id: \.self) { k in
                RoundedRectangle(cornerRadius: 1)
                    .fill(marked && k == mark ? Palette.tab : Color(white: 0.86))
                    .frame(width: inner * (0.92 - CGFloat((k * 37) % 30) / 100), height: lineH)
            }
        }
        .padding(pad)
        .frame(width: width, height: height, alignment: .topLeading)
    }
}

/// Kleine Bilder der ersten Seite einer abgelegten PDF (nur auf dem Gerät erzeugt, im Speicher zwischengelagert).
enum PageThumbs {
    private static let cache = NSCache<NSURL, UIImage>()

    static func image(for url: URL) -> UIImage? {
        let key = url as NSURL
        if let hit = cache.object(forKey: key) { return hit }
        guard let page = PDFDocument(url: url)?.page(at: 0) else { return nil }
        let bounds = page.bounds(for: .mediaBox)
        guard bounds.width > 0, bounds.height > 0 else { return nil }
        let width: CGFloat = 220
        let image = page.thumbnail(of: CGSize(width: width, height: width * bounds.height / bounds.width), for: .mediaBox)
        cache.setObject(image, forKey: key)
        return image
    }
}

/// Echte Vorschau einer Seite (Bild oder erste PDF-Seite), sonst die gezeichnete Mini-Seite.
struct PageThumb: View {
    var url: URL? = nil
    var image: UIImage? = nil
    let width: CGFloat
    let height: CGFloat
    var marked = true
    @State private var loaded: UIImage?

    var body: some View {
        ZStack(alignment: .top) {
            Color.white
            if let shown = image ?? loaded {
                Image(uiImage: shown).resizable().scaledToFill()
                    .frame(width: width, height: height, alignment: .top)
                    .clipped()
            } else {
                MiniPage(width: width, height: height, marked: marked)
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: max(3, width / 13), style: .continuous))
        .shadow(color: Color.black.opacity(0.10), radius: 6, x: 0, y: 3)
        .accessibilityHidden(true)
        .task(id: url) {
            guard image == nil, let url else { return }
            loaded = PageThumbs.image(for: url)
        }
    }
}

extension View {
    /// Frühere „Karte mit Linie“, jetzt im Stil „Klammer“: graue Fläche ohne Rahmen; gestrichelt = offener Rahmen
    /// in der angegebenen Farbe (z. B. Fristrot für „Bitte eintragen“).
    func ruled(_ color: Color = Palette.hair, dashed: Bool = false) -> some View {
        modifier(RuledBox(color: color, dashed: dashed))
    }

    /// Graue Fläche ohne Rahmen (Listen, Mappen, Felder).
    func surfaceBox(_ radius: CGFloat = Palette.radius) -> some View {
        background(Palette.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    /// Getönte Hauptkarte (nur eine je Bildschirm).
    func heroCard() -> some View {
        background(Palette.tint, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
    }

    /// Haarlinie unter einer Zeile.
    func hairline() -> some View {
        overlay(alignment: .bottom) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }
}

struct RuledBox: ViewModifier {
    var color: Color = Palette.hair
    var dashed = false

    @ViewBuilder
    func body(content: Content) -> some View {
        if dashed {
            content
                .background(Palette.paper, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(color, style: StrokeStyle(lineWidth: 1.2, dash: [6, 4]))
                )
        } else {
            content.background(Palette.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

/// Text des Ortes einer Textstelle, z. B. „Seite 2, Zeile 14 · sicher erkannt“.
func sourceLine(_ d: Deadline) -> String {
    var parts: [String] = []
    if let page = d.page, let line = d.line { parts.append(T("source.pageLine", page, line)) }
    parts.append(d.certainty.label)
    return parts.joined(separator: " · ")
}

/// Tage von heute bis zum Datum (heute = 0, gestern = -1).
func daysUntil(_ date: Date, from now: Date = .now) -> Int {
    let cal = Calendar.current
    return cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: date)).day ?? 0
}

/// „heute“, „noch 1 Tag“, „noch 12 Tage“, „vor 3 Tagen abgelaufen“.
func daysLeftText(_ days: Int) -> String {
    if days < 0 { return T("doc.daysAgo", -days) }
    if days == 0 { return T("days.today") }
    return days == 1 ? T("days.one") : T("days.left", days)
}

extension Date {
    /// Tag und Monat für die große Zahl, z. B. „18. Dez.“ bzw. „Dec 18“.
    var dayMonthShort: String {
        formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale))
    }

    /// Nur der Tag, zweistellig, z. B. „03“.
    var dayNumber: String {
        formatted(.dateTime.day(.twoDigits).locale(AppLang.locale))
    }
}
