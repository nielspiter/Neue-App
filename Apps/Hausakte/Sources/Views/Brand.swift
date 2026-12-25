import SwiftUI
import UIKit
import PDFKit
import PhotoCore

/// Schrift: Hanken Grotesk (SIL OFL 1.1, Resources/Fonts/OFL-HankenGrotesk.txt). Titel halbfett 32, Abschnitte halbfett 19,
/// die eine Hauptzahl je Bildschirm groß und leicht; ihre Ziffern sind gleich breit. Alle Größen wachsen mit der Textgröße
/// des iPhones mit, bis `largest` (rund das Doppelte). Darüber passte kaum noch ein deutsches Wort in eine Zeile.
enum Typo {
    static let largest: DynamicTypeSize = .accessibility2
    private static let largestTraits = UITraitCollection(preferredContentSizeCategory: .accessibilityLarge)

    /// Name des Schriftschnitts in Resources/Fonts.
    static func face(_ weight: Font.Weight) -> String {
        switch weight {
        case .ultraLight, .thin, .light: return "HankenGrotesk-Light"
        case .medium: return "HankenGrotesk-Medium"
        case .semibold, .bold, .heavy, .black: return "HankenGrotesk-SemiBold"
        default: return "HankenGrotesk-Regular"
        }
    }

    /// Für UIKit (PDF, Leisten, Messen); ohne Schriftdatei die Systemschrift.
    static func uiFont(_ size: CGFloat, _ weight: Font.Weight = .regular) -> UIFont {
        UIFont(name: face(weight), size: size) ?? .systemFont(ofSize: size)
    }

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        let metrics = UIFontMetrics(forTextStyle: uiStyle(style))
        return min(metrics.scaledValue(for: size), metrics.scaledValue(for: size, compatibleWith: largestTraits))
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

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        .custom(face(weight), size: size, relativeTo: style)
    }

    /// Feste Größe für gezeichnete Papiere und Titelblätter.
    static func fixed(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom(face(weight), fixedSize: size)
    }

    /// Für feste Leisten: wächst nur bis `limit` mit, damit nichts aus der Leiste ragt.
    static func capped(_ size: CGFloat, limit: CGFloat, _ weight: Font.Weight, _ style: Font.TextStyle) -> Font {
        fixed(min(scaled(size, style), limit), weight)
    }

    /// Wie `text`, aber nur so groß, dass auch das längste Wort in eine Zeile passt („Krankenversicherung“ bricht sonst
    /// mitten im Wort um). `inset`: was links und rechts vom Text zusammen schon belegt ist.
    @MainActor
    static func fitting(_ text: String, _ size: CGFloat, _ weight: Font.Weight = .semibold, _ style: Font.TextStyle = .body,
                        inset: CGFloat) -> Font {
        fixed(fittingSize(text, scaled(size, style), weight, width: max(pageWidth - inset, 80)), weight)
    }

    /// Wie `fitting`, für Text in einer von mehreren gleich breiten Spalten.
    @MainActor
    static func inColumn(_ text: String, _ size: CGFloat, _ weight: Font.Weight = .semibold, columns: Int, pad: CGFloat = 0) -> Font {
        let count = CGFloat(max(columns, 1))
        let width = (pageWidth - 40 - (count - 1) * 17) / count - pad
        return fixed(fittingSize(text, scaled(size, .body), weight, width: max(width, 60)), weight)
    }

    static func fittingSize(_ text: String, _ size: CGFloat, _ weight: Font.Weight, width: CGFloat) -> CGFloat {
        let font = uiFont(size, weight)
        let words = text.split { $0.isWhitespace }.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }
        guard let widest = words.max(), widest > width else { return size }
        return (size * width / widest).rounded(.down)
    }

    @MainActor
    private static var pageWidth: CGFloat {
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first?.screen.bounds.width ?? 375
    }

    /// Bildschirmtitel (halbfett 32).
    static var title: Font { text(32, .semibold, .largeTitle) }

    /// Bildschirmtitel mit beliebigem Text (Papiere, ganze Sätze).
    @MainActor
    static func title(for text: String) -> Font { fitting(text, 32, .semibold, .largeTitle, inset: 40) }

    /// Abschnittstitel (halbfett 19).
    static var section: Font { text(19, .semibold, .title3) }

    /// Die eine große Zahl je Bildschirm (Datum, Anzahl): leicht.
    static func hero(_ size: CGFloat = 62) -> Font { text(size, .light, .largeTitle) }

    /// Titel in Leisten und Blättern, die iOS selbst zeichnet.
    @MainActor
    static func styleSystemBars() {
        let bar = UINavigationBar.appearance()
        bar.titleTextAttributes = [.font: uiFont(17, .semibold)]
        bar.largeTitleTextAttributes = [.font: uiFont(32, .semibold)]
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
    @Environment(\.dynamicTypeSize) private var typeSize

    private var titleText: some View {
        Text(title).font(Typo.title).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if typeSize.isAccessibilitySize {
                titleText
                trailing()
            } else {
                HStack(alignment: .center) {
                    titleText
                    Spacer(minLength: 8)
                    trailing()
                }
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

/// Marke „Textstellen-Klammer“ als Zeichen (Sperrbild).
struct BrandMark: View {
    var size: CGFloat = 24

    var body: some View {
        GlyphView(glyph: .mark, size: size, weight: 2.4)
            .foregroundStyle(Palette.tab)
    }
}

/// Abschnittstitel (halbfett 19) mit ruhiger Nebenangabe rechts (z. B. „Mappen · 3 von 7 vollständig“).
struct SectionLabel: View {
    let title: String
    var detail: String? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        layout {
            Text(title).font(Typo.fitting(title, 19, .semibold, .title3, inset: 40)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !typeSize.isAccessibilitySize { Spacer() }
            if let detail { Text(detail).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
    }
}

/// Hauptknopf: violette Pille, Höhe 56. `filled: false` = weiße Pille mit feinem Rand (Nebenknopf).
/// Ausgeschaltet: graue Pille.
struct SlabButtonStyle: ButtonStyle {
    var filled = true
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, .semibold, .headline))
            .foregroundStyle(!isEnabled ? Palette.sub : filled ? Palette.onTab : Palette.ink)
            .frame(maxWidth: .infinity, minHeight: filled ? 56 : 48)
            .padding(.horizontal, 12)
            .background(!isEnabled ? Palette.off : filled ? Palette.tab : Palette.card, in: Capsule())
            .overlay { if !filled { Capsule().stroke(Palette.hair, lineWidth: 1) } }
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

extension ButtonStyle where Self == SlabButtonStyle {
    static var slab: SlabButtonStyle { SlabButtonStyle() }
    static var slabOutline: SlabButtonStyle { SlabButtonStyle(filled: false) }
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

/// Marke der App, die „Textstellen-Klammer“: eine wörtliche Stelle aus dem Papier in eckigen Klammern. Violett nur an
/// der einen wichtigsten Stelle je Bildschirm (`accent`), in Listen grau.
struct QuoteBracket: View {
    let text: String
    /// Mit „…“ (Zitat) oder ohne (hervorgehobene Zeile im Textauszug).
    var quoted = true
    /// Größer und halbfett (Textauszug beim Ablegen).
    var emphasized = false
    var accent = false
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
                    .stroke(accent ? Palette.tab : Palette.sub.opacity(0.55), lineWidth: 2)
                    .frame(width: 7)
                    .padding(.vertical, 1).padding(.leading, 1)
            }
            .overlay(alignment: .trailing) {
                BracketShape(leading: false)
                    .stroke(accent ? Palette.tab : Palette.sub.opacity(0.55), lineWidth: 2)
                    .frame(width: 7)
                    .padding(.vertical, 1).padding(.trailing, 1)
            }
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

/// Kästchen zum Ankreuzen (Notfallmappe): leer mit grauem Rand, gewählt dunkel mit Haken.
struct CheckSquare: View {
    let on: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(on ? Palette.ink : Color.clear)
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .stroke(on ? Palette.ink : Palette.sub.opacity(0.45), lineWidth: 1.6)
            if on {
                GlyphView(glyph: .check, size: 16, weight: 2.4).foregroundStyle(Palette.onInk)
            }
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }
}

/// Kopf eines Papiers als kleines Bild: der obere Teil der Seite, damit Ausweis, Police und Mietvertrag schon ohne
/// Titel zu unterscheiden sind. Quer liegende Papiere (Ausweis, Karte) bleiben quer.
final class HeadShot: @unchecked Sendable {
    let image: UIImage
    let isLandscape: Bool
    init(image: UIImage, isLandscape: Bool) { self.image = image; self.isLandscape = isLandscape }
}

/// Kleine Bilder der ersten Seite einer abgelegten PDF (nur auf dem Gerät erzeugt, im Speicher zwischengelagert).
enum PageThumbs {
    private static let cache = NSCache<NSURL, HeadShot>()
    /// So viel der Seitenhöhe zeigt die Vorschau.
    static let headPart: CGFloat = 0.42
    static let aspect: CGFloat = 64.0 / 80.0

    static func clear() {
        cache.removeAllObjects()
        sheets.removeAllObjects()
    }

    private static let sheets = NSCache<NSURL, HeadShot>()

    /// Ganze erste Seite; liegt darauf nur eine Karte (Ausweis), nur die Karte.
    static func sheet(for url: URL) async -> HeadShot? {
        if let hit = sheets.object(forKey: url as NSURL) { return hit }
        let made = await Task.detached(priority: .utility) { () -> HeadShot? in
            guard let page = PDFDocument(url: url)?.page(at: 0) else { return nil }
            let image = PDFMaker.image(of: page, width: 640)
            guard let card = cut(image), card.isLandscape else { return HeadShot(image: image, isLandscape: false) }
            return card
        }.value
        if let made { sheets.setObject(made, forKey: url as NSURL) }
        return made
    }

    static func head(for url: URL) async -> HeadShot? {
        if let hit = cache.object(forKey: url as NSURL) { return hit }
        let made = await Task.detached(priority: .utility) { () -> HeadShot? in
            guard let page = PDFDocument(url: url)?.page(at: 0) else { return nil }
            return cut(PDFMaker.image(of: page, width: 900))
        }.value
        if let made { cache.setObject(made, forKey: url as NSURL) }
        return made
    }

    static func cut(_ page: UIImage) -> HeadShot? {
        guard let cg = page.cgImage else { return nil }
        let (rect, landscape) = headRect(of: page)
        guard rect.width > 1, rect.height > 1, let part = cg.cropping(to: rect) else { return nil }
        return HeadShot(image: UIImage(cgImage: part), isLandscape: landscape)
    }

    /// Ausschnitt in Pixeln. Grundlage ist ein grobes Graubild: Was ist nicht weiß, und wo steht das meiste?
    static func headRect(of page: UIImage) -> (rect: CGRect, isLandscape: Bool) {
        let size = page.size
        let cols = 60, rows = max(1, Int((60 * size.height / max(size.width, 1)).rounded()))
        var gray = [UInt8](repeating: 255, count: cols * rows)
        let drawn: Bool = gray.withUnsafeMutableBytes { buffer in
            guard let cg = page.cgImage,
                  let ctx = CGContext(data: buffer.baseAddress, width: cols, height: rows, bitsPerComponent: 8, bytesPerRow: cols,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            ctx.interpolationQuality = .medium
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cols, height: rows))
            return true
        }
        let whole = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        guard drawn else { return (whole, false) }
        var minX = cols, maxX = -1, minY = rows, maxY = -1
        for y in 0..<rows {
            for x in 0..<cols where gray[y * cols + x] < 246 {
                minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= minX, maxY >= minY else { return (whole, false) }
        let unit = size.width / CGFloat(cols)
        let ink = CGRect(x: CGFloat(minX) * unit, y: CGFloat(minY) * unit, width: CGFloat(maxX - minX + 1) * unit,
                         height: CGFloat(maxY - minY + 1) * unit)
        // Quer liegende Karte allein auf dem Blatt (eine gefüllte Fläche, kein Text auf Weiß): ganz zeigen.
        var filled = 0
        for y in minY...maxY { for x in minX...maxX where gray[y * cols + x] < 246 { filled += 1 } }
        let isCard = Double(filled) > 0.75 * Double((maxX - minX + 1) * (maxY - minY + 1))
        if isCard, ink.width > ink.height * 1.25, ink.width > size.width * 0.4, ink.height > size.height * 0.15 {
            return (ink.intersection(whole), true)
        }
        // Oberer Teil der Seite, ab dem linken Rand der Schrift, damit der Titel vorn nicht angeschnitten ist. Steht links
        // fast nichts (schmaler Bon in der Blattmitte), dort, wo am meisten steht.
        let height = min(size.height * headPart, size.height)
        let width = min(height * aspect, size.width)
        let top = max(0, min(ink.minY - unit * 1.5, size.height - height))
        let windowCols = max(1, Int(width / unit))
        let rowRange = Int(top / unit)..<min(rows, Int((top + height) / unit))
        let leftX = max(0, minX - 1)
        var bestX = 0, bestInk = -1, leftInk = -1
        for start in 0...max(0, cols - windowCols) {
            var sum = 0
            for y in rowRange { for x in start..<(start + windowCols) where gray[y * cols + x] < 200 { sum += 255 - Int(gray[y * cols + x]) } }
            if start == leftX { leftInk = sum }
            if sum > bestInk { bestInk = sum; bestX = start }
        }
        if leftInk >= 0, Double(leftInk) >= 0.55 * Double(bestInk) { bestX = leftX }
        let left = min(max(0, CGFloat(bestX) * unit), size.width - width)
        return (CGRect(x: left, y: top, width: width, height: height).integral.intersection(whole), false)
    }
}

/// Vorschau eines Papiers, 64 × 80: Kopf der ersten Seite (abgelegtes PDF) oder ein Bild. Ohne Papier ein leerer Platz.
struct PageThumb: View {
    var url: URL? = nil
    var image: UIImage? = nil
    var width: CGFloat = 64
    var height: CGFloat = 80
    @State private var head: HeadShot?

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        ZStack {
            if let image {
                page(image).clipShape(shape).overlay(shape.stroke(Palette.hair, lineWidth: 1))
            } else if let head, head.isLandscape {
                Image(uiImage: head.image).resizable().scaledToFit()
                    .frame(width: width)
                    .clipShape(shape)
                    .overlay(shape.stroke(Palette.hair, lineWidth: 1))
            } else if let head {
                page(head.image).clipShape(shape).overlay(shape.stroke(Palette.hair, lineWidth: 1))
            } else if url != nil {
                shape.fill(Palette.surface)
            } else {
                shape.stroke(Palette.sub.opacity(0.45), style: StrokeStyle(lineWidth: 1.2, dash: [4, 4]))
            }
        }
        .frame(width: width, height: height)
        .accessibilityHidden(true)
        .task(id: url) {
            guard image == nil, let url else { return }
            head = await PageThumbs.head(for: url)
        }
    }

    private func page(_ image: UIImage) -> some View {
        Image(uiImage: image).resizable().scaledToFill()
            .frame(width: width, height: height, alignment: .top)
            .background(Color.white)
            .clipped()
    }
}

/// Markenzeichen (design/Hausakte.md D1): der echte Ausschnitt des Papiers, die Fundstelle von der
/// violetten Klammer umfasst, die beim Öffnen einrastet. Lässt sich die Stelle nicht finden, steht der Text da.
struct QuoteSnippet: View {
    enum Source {
        case file(URL)
        /// Noch nicht abgelegt.
        case draft(Data)

        var name: String {
            switch self {
            case .file(let url): return url.lastPathComponent
            case .draft(let data): return String(data.count)
            }
        }
    }

    let source: Source
    let quote: String
    let page: Int
    var height: CGFloat = 118
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var snippet: QuoteLocator.Snippet?
    @State private var missing = false
    @State private var closed = false

    var body: some View {
        Group {
            if missing {
                QuoteBracket(text: quote, accent: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                GeometryReader { geo in
                    ZStack(alignment: .topLeading) {
                        Color.white
                        if let snippet {
                            Image(uiImage: snippet.image).resizable()
                                .frame(width: geo.size.width, height: geo.size.height)
                            bracket(snippet.box, in: geo.size)
                        }
                    }
                    .task(id: "\(source.name)\(quote)\(Int(geo.size.width))") { await load(geo.size) }
                }
                .frame(height: height)
                .paperSheet()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(quote)
    }

    private func bracket(_ box: CGRect, in size: CGSize) -> some View {
        let r = CGRect(x: box.minX * size.width, y: box.minY * size.height, width: box.width * size.width,
                       height: box.height * size.height).insetBy(dx: -14, dy: -8)
            .intersection(CGRect(origin: .zero, size: size).insetBy(dx: 3, dy: 3))
        return HStack {
            BracketShape(leading: true).stroke(Palette.mark, lineWidth: 3).frame(width: 9)
            Spacer(minLength: 0)
            BracketShape(leading: false).stroke(Palette.mark, lineWidth: 3).frame(width: 9)
        }
        .frame(width: max(r.width, 20), height: max(r.height, 14))
        .scaleEffect(x: closed ? 1 : 1.35, y: closed ? 1 : 1.2)
        .opacity(closed ? 1 : 0)
        .position(x: r.midX, y: r.midY)
    }

    private func load(_ size: CGSize) async {
        guard size.width > 40 else { return }
        let found: QuoteLocator.Snippet?
        switch source {
        case .file(let url): found = await QuoteLocator.snippet(url: url, quote: quote, page: page, size: size)
        case .draft(let data): found = await QuoteLocator.snippet(data: data, quote: quote, page: page, size: size)
        }
        guard !Task.isCancelled else { return }
        snippet = found
        missing = found == nil
        guard found != nil, !closed else { return }
        if reduceMotion { closed = true } else { withAnimation(.easeOut(duration: 0.3)) { closed = true } }
    }
}

/// Reiht Chips um, statt sie am Rand abzuschneiden.
struct FlowRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let frames = arrange(proposal.width ?? .infinity, subviews)
        return CGSize(width: proposal.width ?? (frames.map(\.maxX).max() ?? 0), height: frames.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, frame) in zip(subviews, arrange(bounds.width, subviews)) {
            view.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                       proposal: ProposedViewSize(width: frame.width, height: frame.height))
        }
    }

    private func arrange(_ width: CGFloat, _ subviews: Subviews) -> [CGRect] {
        var out: [CGRect] = []
        var x: CGFloat = 0, y: CGFloat = 0, line: CGFloat = 0
        for view in subviews {
            var size = view.sizeThatFits(.unspecified)
            if size.width > width { size = view.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
            if x > 0, x + size.width > width { x = 0; y += line + spacing; line = 0 }
            out.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            line = max(line, size.height)
        }
        return out
    }
}

extension View {
    /// Tippfläche von mindestens 44 pt für kleine Textknöpfe, ohne dass die Zeile höher wird.
    func tapArea() -> some View {
        padding(12).contentShape(Rectangle()).padding(-12)
    }

    /// Beim Scrollen läuft nichts unter Uhrzeit und Akku hindurch.
    func coversStatusBar(_ color: Color = Palette.paper) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }

    /// Fester Knopf unten: Haarlinie darüber, damit Text, der darunter hindurchscrollt, nicht abgeschnitten wirkt.
    func footerBar() -> some View {
        padding(.horizontal, 20).padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(Palette.paper)
            .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    /// Offener, gestrichelter Rahmen in der angegebenen Farbe (z. B. Rot für „Bitte eintragen“).
    func dashedBox(_ color: Color) -> some View {
        background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(color, style: StrokeStyle(lineWidth: 1.2, dash: [6, 4])))
    }

    /// Weiße Karte mit feinem Rand (Listen, Hauptkarte, Felder).
    func surfaceBox(_ radius: CGFloat = Palette.radius) -> some View {
        background(Palette.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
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
