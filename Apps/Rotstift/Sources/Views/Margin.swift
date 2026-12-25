import SwiftUI
import SwiftData
import PhotoCore

// „Der Rand“: Das eigene Heftblatt ist das Bild der App. Was Margino dazu sagt, steht wie im Heft in einer Randspalte:
// links das Zeichen von Hand, dann die feine Korrekturlinie, rechts der Text. Keine Karten, keine Symbole im Kreis.

extension Font {
    /// Randnotiz: Marginos Stimme (Denkfrage, Hinweis) in Serifenschrift kursiv, klar getrennt von Bedientexten.
    static func note(_ style: Font.TextStyle = .title3) -> Font {
        .system(style, design: .serif).italic()
    }
}

/// Zeile der Randspalte. Mehrere Zeilen ohne Abstand untereinander ergeben eine durchgehende Linie.
struct MarginRow<Mark: View, Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Haarlinie unter dem Text (aus bei der letzten Zeile).
    let divider: Bool
    let mark: Mark
    let content: Content

    init(divider: Bool = true, @ViewBuilder mark: () -> Mark, @ViewBuilder content: () -> Content) {
        self.divider = divider
        self.mark = mark()
        self.content = content()
    }

    private var markWidth: CGFloat { typeSize >= .accessibility1 ? 32 : 36 }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            mark
                .frame(width: markWidth, alignment: .leading)
                .padding(.top, 14)
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 14)
                .padding(.vertical, 14)
                .overlay(alignment: .leading) {
                    Rectangle().fill(AppRecipe.coral.opacity(0.55)).frame(width: 1)
                }
                .overlay(alignment: .bottom) {
                    if divider { Rectangle().fill(Color.hairline).frame(height: 1).padding(.leading, 14) }
                }
        }
    }
}

/// Kleiner Pfeil am Zeilenende, wächst mit der Schrift.
struct RowChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Color.subtleText)
            .accessibilityHidden(true)
    }
}

/// Zeile der Randspalte, die irgendwohin führt: Titel, Unterzeile, Pfeil.
struct MarginLinkLabel: View {
    let title: String
    var detail: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title.keepingSlashTogether)
                    .font(.system(.body, weight: .semibold))
                    .foregroundStyle(Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail, !detail.isEmpty {
                    Text(detail)
                        .font(.system(.subheadline))
                        .foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            RowChevron()
        }
        .contentShape(Rectangle())
    }
}

/// Abschnitt ohne Karte: Inhalt an der Seitenkante, ohne Rahmen und Füllung.
struct FlatBlock<Content: View>: View {
    var spacing: CGFloat = 10
    let content: Content

    init(spacing: CGFloat = 10, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// „Noch einmal“: offene Schleife mit Spitze von Hand. Ersetzt in der Kinderansicht das Kreuz – nie beschämend.
struct AgainMark: Shape {
    var variant = 0

    func path(in rect: CGRect) -> Path {
        let offsets: [CGFloat] = [0, 0.03, -0.03]
        let j = offsets[abs(variant) % 3]
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        var path = Path()
        path.move(to: p(0.84, 0.3))
        path.addCurve(to: p(0.1, 0.52 + j), control1: p(0.62, -0.06), control2: p(0.1, 0.06))
        path.addCurve(to: p(0.54, 0.94), control1: p(0.1, 0.8), control2: p(0.3, 0.95 - j))
        path.addCurve(to: p(0.92, 0.62), control1: p(0.74, 0.93), control2: p(0.88, 0.82))
        path.move(to: p(0.9, 0.04 + j))
        path.addLine(to: p(0.86, 0.33))
        path.addLine(to: p(0.56, 0.3 + j))
        return path
    }
}

/// Von Hand unterstrichen: leicht schräge, geschwungene Linie.
struct HandUnderline: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY + 0.8))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.midY - 0.8), control: CGPoint(x: rect.midX, y: rect.midY + 1.6))
        return path
    }
}

/// Welcher Teil des Blatts gezeigt wird: Anteil 0…1 von Breite und Höhe der Seite.
/// So füllt die eigene Handschrift das Bild, statt klein unter leeren Zeilen zu stehen.
enum SheetCrop {
    static let whole = CGRect(x: 0, y: 0, width: 1, height: 1)

    /// Bereich mit allen Antworten einer Seite: vom Blattrand links bis rechts neben die Zeichen, mit etwas Luft.
    /// Ohne Zeichen die obere Hälfte der Seite in voller Breite.
    static func area(of marks: [PhotoMark]) -> CGRect {
        guard let top = marks.map(\.y).min(), let bottom = marks.map(\.y).max(), let end = marks.map(\.xEnd).max() else {
            return CGRect(x: 0, y: 0, width: 1, height: 0.55)
        }
        let width = min(max(end + 0.2, 0.55), 1)
        var from = max(top - 0.048, 0)
        var to = min(bottom + 0.055, 1)
        // Wenige Antworten: trotzdem genug Blatt zeigen, damit es als Heftseite erkennbar bleibt.
        let least = 0.2
        if to - from < least {
            let middle = (from + to) / 2
            from = max(middle - least / 2, 0)
            to = min(from + least, 1)
            from = max(to - least, 0)
        }
        return CGRect(x: 0, y: from, width: width, height: to - from)
    }

    /// Schmaler Streifen mit genau einer Antwortzeile. Höhe nach dem Abstand zur nächsten Zeile, Breite für alle gleich.
    static func line(of mark: PhotoMark, among marks: [PhotoMark]) -> CGRect {
        let page = marks.filter { $0.page == mark.page }
        let gaps = page.filter { $0.task != mark.task }.map { abs($0.y - mark.y) }.filter { $0 > 0.012 }
        let gap = gaps.min() ?? 0.057
        let height = min(max(gap * 1.3, 0.045), 0.1)
        let end = page.map(\.xEnd).max() ?? mark.xEnd
        let width = min(max(end + 0.06, 0.45), 1)
        let from = min(max(mark.y - height * 0.52, 0), 1 - height)
        return CGRect(x: 0, y: from, width: width, height: height)
    }

    /// Zeichen in den Ausschnitt umrechnen; was außerhalb liegt, fällt weg (nie an eine falsche Zeile geklemmt).
    static func transform(_ marks: [PhotoMark], into area: CGRect) -> [PhotoMark] {
        guard area.width > 0, area.height > 0 else { return [] }
        return marks.compactMap { mark in
            let y = (mark.y - Double(area.minY)) / Double(area.height)
            guard (0...1).contains(y) else { return nil }
            let x = min(max((mark.x - Double(area.minX)) / Double(area.width), 0), 1)
            let end = min(max((mark.xEnd - Double(area.minX)) / Double(area.width), 0), 1)
            return PhotoMark(task: mark.task, page: mark.page, x: x, xEnd: end, y: y, kind: mark.kind, order: mark.order)
        }
    }

    /// Unterstreichung einer falschen Antwort in Anteilen der ganzen Seite; ohne bekannten rechten Rand keine.
    static func underline(for mark: PhotoMark) -> CGRect? {
        guard mark.kind == .cross, mark.xEnd > mark.x else { return nil }
        let from = max(2 * mark.x - mark.xEnd, 0)
        return CGRect(x: from, y: min(mark.y + 0.017, 1), width: mark.xEnd - from, height: 0)
    }

    /// Größe der Zeichen auf kleinen Vorschauen: passt zwischen zwei Zeilen, nie übereinander.
    static func miniSize(rowGap: CGFloat) -> CGFloat { min(max(rowGap * 0.72, 5), 12) }
}

/// Ausschnitt einer Heftseite mit den Zeichen von Hand. Die Höhe folgt aus der Breite.
struct SheetPage: View {
    let image: UIImage
    let marks: [PhotoMark]
    let area: CGRect
    /// Kinderansicht: Schleife statt Kreuz.
    var gentle = false
    /// Kleine Vorschau: kleine Zeichen, nichts antippbar.
    var mini = false
    /// Höchstens so hoch wie Breite × diese Zahl; darüber hinaus wird unten abgeschnitten.
    var maxRatio: CGFloat = 1.12
    var showsMarks = true
    var animated = false
    var onMarkTap: ((Int) -> Void)?

    static func ratio(area: CGRect, imageSize: CGSize, maxRatio: CGFloat) -> CGFloat {
        guard imageSize.width > 0, area.width > 0 else { return 0.6 }
        let natural = (area.height * imageSize.height) / (area.width * imageSize.width)
        return min(max(natural, 0.05), maxRatio)
    }

    var body: some View {
        let ratio = SheetPage.ratio(area: area, imageSize: image.size, maxRatio: maxRatio)
        Color.white
            .aspectRatio(1 / ratio, contentMode: .fit)
            .overlay {
                GeometryReader { geo in layers(size: geo.size) }
            }
            .clipped()
    }

    private func layers(size: CGSize) -> some View {
        let pageWidth = size.width / max(area.width, 0.01)
        let pageHeight = image.size.width > 0 ? pageWidth * image.size.height / image.size.width : size.height
        let left = -area.minX * pageWidth
        let top = -area.minY * pageHeight
        let lines = showsMarks ? marks.compactMap { SheetCrop.underline(for: $0) } : []
        let shown = visible(size: size, pageHeight: pageHeight)
        return ZStack(alignment: .topLeading) {
            Image(uiImage: image)
                .resizable()
                .frame(width: pageWidth, height: pageHeight)
                .offset(x: left, y: top)
            ForEach(lines.indices, id: \.self) { index in
                let line = lines[index]
                HandUnderline()
                    .stroke(MarkGlyph.color(.cross, onPaper: true), style: StrokeStyle(lineWidth: mini ? 1.2 : 2.2, lineCap: .round))
                    .frame(width: line.width * pageWidth, height: 4)
                    .offset(x: left + line.minX * pageWidth, y: top + line.minY * pageHeight - 2)
            }
            if showsMarks {
                if mini {
                    miniMarks(shown, size: size, pageHeight: pageHeight)
                } else {
                    PhotoMarksOverlay(marks: shown,
                                      imageSize: CGSize(width: size.width, height: area.height * pageHeight),
                                      gentle: gentle, animated: animated, onTap: onMarkTap)
                }
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .accessibilityHidden(mini)
    }

    /// Zeichen, deren Zeile im sichtbaren Teil liegt.
    private func visible(size: CGSize, pageHeight: CGFloat) -> [PhotoMark] {
        let full = area.height * pageHeight
        guard full > 0 else { return [] }
        return SheetCrop.transform(marks, into: area).filter { CGFloat($0.y) * full <= size.height - 4 }
    }

    private func miniMarks(_ shown: [PhotoMark], size: CGSize, pageHeight: CGFloat) -> some View {
        let full = area.height * pageHeight
        let ys = shown.map { CGFloat($0.y) * full }.sorted()
        let gaps = zip(ys.dropFirst(), ys).map { $0 - $1 }.filter { $0 > 1 }
        let glyph = SheetCrop.miniSize(rowGap: gaps.min() ?? 20)
        let end = CGFloat(shown.map(\.xEnd).max() ?? 0.8)
        let x = min(end * size.width + glyph, size.width - glyph)
        return ForEach(shown) { mark in
            MarkGlyph(kind: mark.kind, variant: mark.task % 3, size: glyph, onPaper: true, gentle: gentle, lineWidth: 1.4)
                .position(x: x, y: CGFloat(mark.y) * full)
        }
    }
}

/// Fotos und Zeichen einer Arbeit, damit jede Aufgabe ihre eigene Heftzeile zeigen kann.
struct SheetSource {
    var images: [UIImage] = []
    var marks: [PhotoMark] = []

    func mark(for task: Int) -> PhotoMark? {
        marks.first { $0.task == task && images.indices.contains($0.page) }
    }
}

/// Die eigene Heftzeile zu einer Aufgabe, aus dem Foto geschnitten; eine falsche Antwort ist unterstrichen.
struct SheetLine: View {
    let source: SheetSource
    let mark: PhotoMark

    var body: some View {
        if source.images.indices.contains(mark.page) {
            SheetPage(image: source.images[mark.page], marks: [mark],
                      area: SheetCrop.line(of: mark, among: source.marks), maxRatio: 0.4, showsMarks: false)
                .overlay(alignment: .topLeading) { underline }
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(Color.sheetEdge, lineWidth: 1))
                .accessibilityHidden(true)
        }
    }

    private var underline: some View {
        GeometryReader { geo in
            let area = SheetCrop.line(of: mark, among: source.marks)
            if let line = SheetCrop.underline(for: mark), area.width > 0, area.height > 0 {
                HandUnderline()
                    .stroke(MarkGlyph.color(.cross, onPaper: true), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                    .frame(width: line.width / area.width * geo.size.width, height: 4)
                    .offset(x: line.minX / area.width * geo.size.width,
                            y: min((line.minY - area.minY) / area.height * geo.size.height, geo.size.height - 4) - 2)
            }
        }
    }
}

extension Color {
    /// Feine Kante um helle Heftfotos, damit sie auf Weiß nicht ausfransen.
    static let sheetEdge = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.16)
                                           : UIColor(red: 0xDD / 255, green: 0xDF / 255, blue: 0xE3 / 255, alpha: 1) })
}

/// Leeres Heftblatt mit Rand: für ältere Arbeiten ohne Foto.
struct LinedPaper: View {
    var ratio: CGFloat = 0.72
    var lines = 7

    var body: some View {
        Color(hex: 0xF7F6F1)
            .aspectRatio(1 / ratio, contentMode: .fit)
            .overlay {
                GeometryReader { geo in
                    Path { path in
                        for index in 1...max(lines, 1) {
                            let y = geo.size.height * CGFloat(index) / CGFloat(lines + 1)
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: geo.size.width, y: y))
                        }
                    }
                    .stroke(Color(hex: 0xA9C3DC), lineWidth: 0.8)
                    Path { path in
                        path.move(to: CGPoint(x: geo.size.width * 0.16, y: 0))
                        path.addLine(to: CGPoint(x: geo.size.width * 0.16, y: geo.size.height))
                    }
                    .stroke(Color(hex: 0xE58A86), lineWidth: 1)
                }
            }
            .accessibilityHidden(true)
    }
}

/// Entpackte Heftfotos im Arbeitsspeicher, damit Listen beim Rollen nicht jedes Mal das JPEG öffnen.
/// Beim Löschen einer Arbeit wird der Zwischenspeicher geleert.
enum SheetImages {
    private final class Box { let images: [UIImage]; init(_ images: [UIImage]) { self.images = images } }
    private static let cache: NSCache<NSString, Box> = {
        let cache = NSCache<NSString, Box>()
        cache.countLimit = 24
        return cache
    }()

    /// Alle Seiten einer Arbeit (oder nur die Vorschau bei älteren).
    static func all(of correction: Correction) -> [UIImage] {
        load(correction, name: "all", side: 1600, firstOnly: false)
    }

    /// Erste Seite, klein genug für Listen.
    static func cover(of correction: Correction) -> UIImage? {
        load(correction, name: "cover", side: 1000, firstOnly: true).first
    }

    static func clear() { cache.removeAllObjects() }

    private static func load(_ correction: Correction, name: String, side: CGFloat, firstOnly: Bool) -> [UIImage] {
        let key = "\(correction.id.uuidString)-\(name)" as NSString
        if let hit = cache.object(forKey: key) { return hit.images }
        let pages = firstOnly ? Array(correction.sheetPages.prefix(1)) : correction.sheetPages
        let images = pages.compactMap { ImagePrep.downsampled(data: $0, maxSide: side) }
        if !images.isEmpty { cache.setObject(Box(images), forKey: key) }
        return images
    }
}

/// Titelblatt einer gespeicherten Arbeit: ihre eigene erste Seite mit den Zeichen.
struct WorkSheetImage: View {
    let correction: Correction
    var mini = false
    var maxRatio: CGFloat = 1.0

    var body: some View {
        if let image = SheetImages.cover(of: correction) {
            let marks = PhotoMark.from(correction.analysis?.tasks ?? [], pageCount: 1)
            SheetPage(image: image, marks: marks, area: SheetCrop.area(of: marks), mini: mini, maxRatio: maxRatio)
                .allowsHitTesting(false)
        } else {
            LinedPaper(ratio: min(maxRatio, 0.6))
        }
    }
}

/// Mitgeliefertes Beispielblatt (künstliche Heftseite, Herkunft in BEISPIELFOTOS.md), immer als „Beispiel“ gekennzeichnet.
@MainActor
enum ExampleWork {
    static let image: UIImage? = Bundle.main.url(forResource: "demo-rechnen", withExtension: "jpg")
        .flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
    static let marks: [PhotoMark] = PhotoMark.from(ScreenshotSupport.demo()?.tasks ?? [], pageCount: 1)
}

struct ExampleSheet: View {
    var gentle = true
    var maxRatio: CGFloat = 0.8

    var body: some View {
        if let image = ExampleWork.image {
            SheetPage(image: image, marks: ExampleWork.marks, area: SheetCrop.area(of: ExampleWork.marks),
                      gentle: gentle, maxRatio: maxRatio)
                .allowsHitTesting(false)
                .overlay(alignment: .bottom) { Rectangle().fill(Color.sheetEdge).frame(height: 1) }
                .overlay(alignment: .top) { Rectangle().fill(Color.sheetEdge).frame(height: 1) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("example.a11y"))
        }
    }
}

/// Beispielblatt mit der Denkfrage am Rand: Begrüßung und leere Startseite zeigen damit dasselbe echte Ergebnis.
struct ExampleWithNote: View {
    var maxRatio: CGFloat = 0.62

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ExampleSheet(maxRatio: maxRatio).padding(.horizontal, -24)
            MarginRow(divider: false) {
                MarkGlyph(kind: .cross, size: 22, gentle: true).accessibilityHidden(true)
            } content: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("example.caption"))
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    Text(T("example.think"))
                        .font(.note()).foregroundStyle(Color.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, 10)
        }
    }
}

/// Bild der Begrüßung: Beispielblatt mit Denkfrage, darunter klein, was gratis ist und dass vor dem Senden gefragt wird.
struct WelcomeHero: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ExampleWithNote()
            Text(T("q.welcome.b3"))
                .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Bild der Bezahlseite: das letzte eigene Blatt mit den Zeichen; ohne eigene Arbeit das gekennzeichnete Beispiel.
struct PaywallSheetHero: View {
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]

    /// Neueste Arbeit, die ein Foto mit Zeichen hat (nur dann erklärt das Bild etwas).
    private var own: Correction? {
        corrections.prefix(6).first { item in
            !item.sheetPages.isEmpty && (item.analysis?.tasks.contains { $0.mark != nil } ?? false)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let own {
                WorkSheetImage(correction: own, maxRatio: 0.5)
                    .overlay(alignment: .bottom) { Rectangle().fill(Color.sheetEdge).frame(height: 1) }
                    .overlay(alignment: .top) { Rectangle().fill(Color.sheetEdge).frame(height: 1) }
                caption(T("paywall.own", own.displayTitle))
            } else {
                ExampleSheet(gentle: false, maxRatio: 0.5)
                caption(T("example.caption"))
            }
        }
        .padding(.horizontal, -22)
        // Unter dem Schließen-Knopf beginnen, damit er keine Zeile verdeckt.
        .padding(.top, 12)
    }

    private func caption(_ text: String) -> some View {
        Text(text).font(.system(.footnote)).foregroundStyle(Color.subtleText)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 22)
    }
}
