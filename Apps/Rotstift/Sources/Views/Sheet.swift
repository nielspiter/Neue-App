import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins
import PhotoCore

// Das eigene Heftblatt: Foto rechts der Randspalte, Zeichen links auf Höhe ihrer Zeile, Fehlerstellen mit Textmarker.

// MARK: - Zeichen auf dem Blatt

/// Eine Stelle auf dem Foto: welche Aufgabe, welche Seite (0 = erste), wo (Anteil 0…1), welches Urteil.
/// `x` ist die Mitte der Antwort, `xEnd` ihr rechter Rand (fehlt oder ungültig → wie `x`).
struct PhotoMark: Identifiable, Equatable {
    enum Kind: Equatable { case check, half, cross, question }
    let task: Int
    let page: Int
    let x: Double
    let xEnd: Double
    let y: Double
    let kind: Kind
    /// Reihenfolge beim Zeichnen (Reihenfolge des Blatts).
    let order: Int
    var id: Int { task }

    init(task: Int, page: Int, x: Double, xEnd: Double? = nil, y: Double, kind: Kind, order: Int) {
        self.task = task
        self.page = page
        self.x = x
        self.xEnd = TaskMark.cleanEnd(xEnd, x: x)
        self.y = y
        self.kind = kind
        self.order = order
    }

    /// Stellen aus dem Ergebnis: nur Aufgaben mit gültiger Position auf einer vorhandenen Seite, ohne nicht gewertete.
    static func from(_ tasks: [TaskResult], pageCount: Int) -> [PhotoMark] {
        var result: [PhotoMark] = []
        for (index, task) in tasks.enumerated() {
            guard !task.excluded, let mark = task.mark, mark.isValid, mark.pageIndex < pageCount else { continue }
            let kind = Kind.of(verdict: task.verdict, open: task.needsCheck)
            result.append(PhotoMark(task: index, page: mark.pageIndex, x: mark.x, xEnd: mark.xEnd, y: mark.y, kind: kind, order: result.count))
        }
        return result
    }
}

extension PhotoMark.Kind {
    /// Ein Zeichen je Urteil, gleich am Foto, in der Aufgabenliste und in der Kinderansicht:
    /// offen „?“, richtig Haken, teilweise halbe Scheibe, falsch und ohne Antwort gelbe Scheibe.
    static func of(verdict: Verdict, open: Bool) -> PhotoMark.Kind {
        if open { return .question }
        switch verdict {
        case .correct: return .check
        case .partly: return .half
        case .wrong, .unanswered: return .cross
        }
    }
}

/// Größe und Höhe der Zeichen in der Randspalte neben dem Foto. Jedes Zeichen bleibt auf der Höhe seiner Zeile; stehen die
/// Zeilen enger als das Zeichen hoch ist, werden alle kleiner, zuletzt nur noch Punkte. Keins fällt weg oder überlappt.
enum PhotoMarkLayout {
    struct Placed: Identifiable {
        let mark: PhotoMark
        let y: CGFloat
        var id: Int { mark.id }
    }

    static let small: CGFloat = 20
    /// Darunter ist kein Zeichen mehr lesbar: dann ein Punkt.
    static let dot: CGFloat = 8

    static func size(spacing: CGFloat, wanted: CGFloat) -> CGFloat {
        if spacing >= wanted { return wanted }
        return spacing >= small ? small : dot
    }

    /// Kleinster senkrechter Abstand zweier Zeichen; ohne zweites unendlich.
    static func spacing(_ ys: [CGFloat]) -> CGFloat {
        let sorted = ys.sorted()
        return zip(sorted.dropFirst(), sorted).map { $0 - $1 }.min() ?? .infinity
    }

    /// Höhe jedes Zeichens im gezeigten Ausschnitt; Zeilen außerhalb des Ausschnitts fallen weg (nie an falscher Zeile).
    static func positions(_ marks: [PhotoMark], in area: CGRect, height: CGFloat) -> [Placed] {
        SheetCrop.transform(marks, into: area)
            .sorted { $0.y == $1.y ? $0.order < $1.order : $0.y < $1.y }
            .map { Placed(mark: $0, y: CGFloat($0.y) * height) }
    }
}

/// Fotos und Stellen einer Arbeit, damit jede Aufgabe ihre eigene Heftzeile zeigen kann.
struct SheetSource {
    var images: [UIImage] = []
    var marks: [PhotoMark] = []

    func mark(for task: Int) -> PhotoMark? {
        marks.first { $0.task == task && images.indices.contains($0.page) }
    }

    func marks(onPage page: Int) -> [PhotoMark] { marks.filter { $0.page == page } }
}

// MARK: - Ausschnitt

/// Welcher Teil des Blatts gezeigt wird: Anteil 0…1 von Breite und Höhe der Seite.
/// So füllt die eigene Handschrift das Bild, statt klein unter leeren Zeilen zu stehen.
enum SheetCrop {
    /// Abstand zweier Heftzeilen, wenn er sich nicht messen lässt.
    static let usualGap = 0.057

    /// Mittlerer Abstand benachbarter Antwortzeilen.
    static func rowGap(_ marks: [PhotoMark]) -> Double {
        let ys = marks.map(\.y).sorted()
        let gaps = zip(ys.dropFirst(), ys).map { $0 - $1 }.filter { $0 > 0.012 }.sorted()
        guard !gaps.isEmpty else { return usualGap }
        return min(max(gaps[gaps.count / 2], 0.03), 0.1)
    }

    /// Alle Antworten einer Seite, oben und unten je eine halbe Zeile Luft, rechts `air` Platz neben der längsten.
    /// Ohne Stellen die obere Hälfte der Seite in voller Breite.
    static func area(of marks: [PhotoMark], left: Double = 0, air: Double = 0.035) -> CGRect {
        let from = min(max(left, 0), 0.4)
        guard let top = marks.map(\.y).min(), let bottom = marks.map(\.y).max(), let end = marks.map(\.xEnd).max() else {
            return CGRect(x: from, y: 0, width: 1 - from, height: 0.5)
        }
        let gap = rowGap(marks)
        // Mindesthöhe 0,05 auch ganz unten auf der Seite: dann beginnt der Ausschnitt weiter oben.
        let y0 = min(max(top - gap * 0.58, 0), 0.95)
        let y1 = min(max(bottom + gap * 0.5, y0 + 0.05), 1)
        let width = min(max(end + air, from + 0.4), 1) - from
        return CGRect(x: from, y: y0, width: width, height: y1 - y0)
    }

    /// Die ersten `count` Zeilen (Beispiel, Bezahlseite, Vorschau in der Mappe).
    static func rows(_ count: Int, of marks: [PhotoMark]) -> [PhotoMark] {
        Array(marks.sorted { $0.y < $1.y }.prefix(max(count, 1)))
    }

    /// Streifen mit genau einer Antwortzeile. Die Breite richtet sich nach `fitting`, damit mehrere Streifen einer Seite
    /// gleich groß geschrieben sind.
    static func line(of mark: PhotoMark, among marks: [PhotoMark], left: Double = 0, fitting: [PhotoMark]? = nil) -> CGRect {
        let page = marks.filter { $0.page == mark.page }
        let near = page.filter { $0.task != mark.task }.map { abs($0.y - mark.y) }.filter { $0 > 0.012 }.min()
        let height = min(max(near ?? rowGap(page), 0.035), 0.1)
        let from = min(max(left, 0), 0.4)
        let end = (fitting ?? [mark]).filter { $0.page == mark.page }.map(\.xEnd).max() ?? mark.xEnd
        let width = min(max(end + 0.06, from + 0.35), 1) - from
        let y = min(max(mark.y - height * 0.5, 0), 1 - height)
        return CGRect(x: from, y: y, width: width, height: height)
    }

    /// Stellen in den Ausschnitt umrechnen; was außerhalb liegt, fällt weg.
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

    /// Fläche des Textmarkers (oder des gestrichelten Rahmens) in Anteilen der ganzen Seite: von `2·x − xEnd` bis `xEnd`
    /// mit etwas Luft, eine Zeile hoch. Ohne bekannten rechten Rand keine; richtige Antworten nie.
    static func marker(for mark: PhotoMark, among marks: [PhotoMark]) -> CGRect? {
        guard mark.kind != .check, mark.xEnd > mark.x else { return nil }
        let from = max(2 * mark.x - mark.xEnd - 0.0083, 0)
        let to = min(mark.xEnd + 0.0073, 1)
        let height = min(0.0547, rowGap(marks.filter { $0.page == mark.page }) * 0.96)
        return CGRect(x: from, y: mark.y - height / 2, width: to - from, height: height)
    }
}

// MARK: - Bild aufbereiten (nur für die Anzeige)

/// Entpackte Heftfotos im Arbeitsspeicher, damit Listen beim Rollen nicht jedes Mal das JPEG öffnen. Für die Anzeige wird das
/// Papier aufgehellt; das gespeicherte und das gesendete Foto bleiben unverändert, der Vergleich zeigt das Original.
/// Beim Löschen einer Arbeit wird der Zwischenspeicher geleert.
enum SheetImages {
    private final class Box { let images: [UIImage]; init(_ images: [UIImage]) { self.images = images } }
    private final class Sheet { let image: UIImage; init(_ image: UIImage) { self.image = image } }

    private static let cache: NSCache<NSString, Box> = {
        let cache = NSCache<NSString, Box>()
        cache.countLimit = 24
        return cache
    }()
    private static let brightCache: NSCache<UIImage, Sheet> = {
        let cache = NSCache<UIImage, Sheet>()
        cache.countLimit = 24
        return cache
    }()
    private static let edgeCache: NSCache<UIImage, NSNumber> = {
        let cache = NSCache<UIImage, NSNumber>()
        cache.countLimit = 48
        return cache
    }()
    private static let context = CIContext()

    /// Alle Seiten einer Arbeit (oder nur die Vorschau bei älteren).
    static func all(of correction: Correction) -> [UIImage] {
        load(correction, name: "all", side: 1600, firstOnly: false)
    }

    /// Erste Seite, klein genug für Listen.
    static func cover(of correction: Correction) -> UIImage? {
        load(correction, name: "cover", side: 1000, firstOnly: true).first
    }

    static func clear() {
        cache.removeAllObjects()
        brightCache.removeAllObjects()
        edgeCache.removeAllObjects()
    }

    /// Aufgehelltes Papier ohne Schatten; gelingt es nicht, das Foto wie es ist.
    static func bright(_ image: UIImage) -> UIImage {
        if let hit = brightCache.object(forKey: image) { return hit.image }
        let result = enhanced(image) ?? image
        brightCache.setObject(Sheet(result), forKey: image)
        return result
    }

    /// Linke Kante der Handschrift als Anteil der Breite, 1,5 % Luft davor; 0, wenn keine klare Kante da ist.
    static func leftEdge(_ image: UIImage, marks: [PhotoMark]) -> Double {
        guard !marks.isEmpty else { return 0 }
        if let hit = edgeCache.object(forKey: image) { return hit.doubleValue }
        let area = SheetCrop.area(of: marks)
        let found = InkEdge.left(of: image, from: Double(area.minY), to: Double(area.maxY)) ?? 0
        // Nie in eine Antwort hineinschneiden.
        let first = marks.map { 2 * $0.x - $0.xEnd }.min() ?? 0
        let edge = max(min(found, first) - 0.015, 0)
        edgeCache.setObject(NSNumber(value: edge), forKey: image)
        return edge
    }

    private static func enhanced(_ image: UIImage) -> UIImage? {
        guard let source = image.cgImage else { return nil }
        let filter = CIFilter.documentEnhancer()
        filter.inputImage = CIImage(cgImage: source)
        filter.amount = 1
        guard let output = filter.outputImage else { return nil }
        let frame = CGRect(x: 0, y: 0, width: source.width, height: source.height)
        guard let drawn = context.createCGImage(output, from: frame) else { return nil }
        return UIImage(cgImage: drawn, scale: image.scale, orientation: image.imageOrientation)
    }

    private static func load(_ correction: Correction, name: String, side: CGFloat, firstOnly: Bool) -> [UIImage] {
        let key = "\(correction.id.uuidString)-\(name)" as NSString
        if let hit = cache.object(forKey: key) { return hit.images }
        let pages = firstOnly ? Array(correction.sheetPages.prefix(1)) : correction.sheetPages
        let images = pages.compactMap { ImagePrep.downsampled(data: $0, maxSide: side) }
        if !images.isEmpty { cache.setObject(Box(images), forKey: key) }
        return images
    }
}

/// Sucht auf dem Gerät, wo links die Schrift beginnt: verkleinert auf 240 Punkte Breite, dunkle Punkte je Spalte gezählt.
enum InkEdge {
    static let width = 240

    static func left(of image: UIImage, from top: Double, to bottom: Double) -> Double? {
        guard let source = image.cgImage, source.width > 0, image.imageOrientation == .up else { return nil }
        let height = max(1, width * source.height / source.width)
        var pixels = [UInt8](repeating: 255, count: width * height)
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                          bytesPerRow: width, space: CGColorSpaceCreateDeviceGray(),
                                          bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(source, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        let first = min(max(Int(top * Double(height)), 0), height - 1)
        let last = min(max(Int(bottom * Double(height)), first + 1), height)
        return column(pixels: pixels, rows: first..<last).map { Double($0) / Double(width) }
    }

    /// Erste Spalte mit mindestens zwei deutlich dunkleren Punkten als das Papier.
    static func column(pixels: [UInt8], rows: Range<Int>) -> Int? {
        let slice = pixels[(rows.lowerBound * width)..<(rows.upperBound * width)].sorted()
        guard !slice.isEmpty else { return nil }
        let paper = Double(slice[Int(Double(slice.count - 1) * 0.9)])
        for x in 0..<width {
            let dark = rows.filter { Double(pixels[$0 * width + x]) < paper * 0.72 }.count
            if dark >= 2 { return x }
        }
        return nil
    }
}

// MARK: - Foto mit Randzeichen

/// Ausschnitt einer Heftseite neben der Randspalte: Zeichen links auf Höhe ihrer Zeile, Fehlerstellen gelb hinterlegt,
/// offene Stellen gestrichelt umrahmt. Im Dunkeln eine gedimmte Karte, damit das weiße Papier nicht blendet.
struct SheetPage: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage
    let marks: [PhotoMark]
    let area: CGRect
    var signSize: CGFloat = 26
    /// Einzelne Zeile: Reste der Nachbarzeilen oben und unten ausblenden.
    var fades = false
    /// Geschafft: richtige Lösung neben der früheren Fehlerstelle, Zeichen auf erledigt.
    var solved: [Int: String] = [:]
    var animated = false
    /// Tippen auf eine Zeile mit Zeichen (mindestens 44 hoch): Index der Aufgabe.
    var onMarkTap: ((Int) -> Void)?
    @State private var drawn = false

    /// Höhe des Fotos je Punkt Breite.
    static func ratio(area: CGRect, imageSize: CGSize) -> CGFloat {
        guard imageSize.width > 0, area.width > 0 else { return 0.6 }
        return min(max((area.height * imageSize.height) / (area.width * imageSize.width), 0.05), 1.7)
    }

    private var isDark: Bool { scheme == .dark }
    private var ready: Bool { drawn || !animated || ScreenshotSupport.isShotScan }

    var body: some View {
        SheetFrame(ratio: SheetPage.ratio(area: area, imageSize: image.size), leading: isDark ? 68 : Raster.margin,
                   trailing: isDark ? Raster.side : 0) {
            GeometryReader { geo in layers(geo.size) }
        }
        .onAppear { drawn = true }
    }

    private func layers(_ size: CGSize) -> some View {
        let lead: CGFloat = isDark ? 68 : Raster.margin
        let photo = CGSize(width: max(size.width - lead - (isDark ? Raster.side : 0), 1), height: size.height)
        return ZStack(alignment: .topLeading) {
            paper(photo).offset(x: lead)
            signs(size)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    // MARK: Foto

    private func paper(_ size: CGSize) -> some View {
        let page = CGSize(width: size.width / max(area.width, 0.01),
                          height: size.height / max(area.height, 0.01))
        return ZStack(alignment: .topLeading) {
            Image(uiImage: SheetImages.bright(image))
                .resizable()
                .frame(width: page.width, height: page.height)
                .offset(x: -area.minX * page.width, y: -area.minY * page.height)
            if fades && !isDark { fade }
            ForEach(shownMarks) { mark in marker(mark, page: page) }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .compositingGroup()
        .brightness(isDark ? -0.12 : 0)
        .clipShape(RoundedRectangle(cornerRadius: isDark ? 14 : 0, style: .continuous))
    }

    private var shownMarks: [PhotoMark] {
        marks.filter { $0.y >= Double(area.minY) && $0.y <= Double(area.maxY) }
    }

    private var fade: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [Color.ground, Color.ground.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 9)
            Spacer(minLength: 0)
            LinearGradient(colors: [Color.ground.opacity(0), Color.ground], startPoint: .top, endPoint: .bottom).frame(height: 9)
        }
    }

    @ViewBuilder private func marker(_ mark: PhotoMark, page: CGSize) -> some View {
        if let part = SheetCrop.marker(for: mark, among: marks) {
            let rect = CGRect(x: (part.minX - area.minX) * page.width, y: (part.minY - area.minY) * page.height,
                              width: part.width * page.width, height: part.height * page.height)
            if let answer = solved[mark.task] {
                Text(answer)
                    .font(.system(size: rect.height * 0.62, weight: .semibold)).monospacedDigit()
                    .foregroundStyle(Color.onMarker)
                    .fixedSize()
                    .frame(height: rect.height)
                    .offset(x: rect.maxX + 8, y: rect.minY)
            } else if mark.kind == .question {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(Color.onMarker, style: StrokeStyle(lineWidth: 1.6, dash: [4, 3.4]))
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            } else {
                RoundedRectangle(cornerRadius: min(rect.height * 0.14, 8), style: .continuous)
                    .fill(Color.marker)
                    .frame(width: rect.width, height: rect.height)
                    .scaleEffect(x: ready || reduceMotion ? 1 : 0, anchor: .leading)
                    .opacity(ready ? 1 : 0)
                    .animation(.easeOut(duration: 0.25).delay(0.06 * Double(marks.count)), value: ready)
                    .offset(x: rect.minX, y: rect.minY)
                    .blendMode(.multiply)
            }
        }
    }

    // MARK: Zeichen

    private func signs(_ size: CGSize) -> some View {
        let placed = PhotoMarkLayout.positions(marks, in: area, height: size.height)
        let spacing = PhotoMarkLayout.spacing(placed.map(\.y))
        let glyph = PhotoMarkLayout.size(spacing: spacing, wanted: signSize)
        let row = min(max(spacing, 44), 64)
        return ForEach(placed) { item in
            sign(item.mark, glyph: glyph)
                .position(x: Raster.margin / 2, y: item.y)
            if let onMarkTap {
                Button { Haptics.tick(); onMarkTap(item.mark.task) } label: {
                    Color.clear.frame(width: size.width, height: row).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(x: size.width / 2, y: item.y)
                .accessibilityHidden(true)
            }
        }
    }

    private func sign(_ mark: PhotoMark, glyph: CGFloat) -> some View {
        MarginGlyph(sign: solved[mark.task] == nil ? MarginSign(mark.kind) : .right, size: glyph)
            .opacity(ready ? 1 : 0)
            .animation(.easeOut(duration: 0.18).delay(reduceMotion ? 0 : 0.06 * Double(mark.order)), value: ready)
            .accessibilityHidden(true)
    }
}

/// Nimmt die volle Breite; die Höhe folgt aus der Breite des Fotos neben der Randspalte.
private struct SheetFrame: Layout {
    let ratio: CGFloat
    let leading: CGFloat
    let trailing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.map { $0.isFinite ? $0 : 393 } ?? 393
        return CGSize(width: width, height: max(width - leading - trailing, 1) * ratio)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            subview.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(bounds.size))
        }
    }
}

/// Die eigene Heftzeile zu einer Aufgabe, aus dem Foto geschnitten.
struct SheetLine: View {
    let source: SheetSource
    let mark: PhotoMark
    /// Stellen, die auf derselben Seite gleich groß gezeigt werden sollen; leer = diese Zeile so groß wie möglich.
    var fitting: [PhotoMark]?

    var body: some View {
        if source.images.indices.contains(mark.page) {
            let image = source.images[mark.page]
            let marks = source.marks(onPage: mark.page)
            let left = SheetImages.leftEdge(image, marks: marks)
            SheetPage(image: image, marks: [mark],
                      area: SheetCrop.line(of: mark, among: marks, left: left, fitting: fitting), fades: true)
        }
    }
}

/// Alle Seiten einer Arbeit zum Wischen; Tippen auf eine Zeile springt zur Aufgabe, sonst öffnet sich das ganze Blatt.
struct SheetPhotoStrip: View {
    let source: SheetSource
    var signSize: CGFloat = 26
    var air: Double = 0.035
    var solved: [Int: String] = [:]
    var animated = false
    var onMarkTap: ((Int) -> Void)?
    let onTap: () -> Void
    @State private var width: CGFloat = 393
    /// Angezeigte Seite (0 = erste); Ausschnitt und Höhe gelten je Seite.
    @State private var selection = 0

    private func area(_ index: Int) -> CGRect {
        let marks = source.marks(onPage: index)
        return SheetCrop.area(of: marks, left: SheetImages.leftEdge(source.images[index], marks: marks), air: air)
    }

    /// Höhe der gewählten Seite (der Wischer braucht eine feste Höhe).
    private var pagerHeight: CGFloat {
        guard source.images.indices.contains(selection) else { return 300 }
        return (width - Raster.margin) * SheetPage.ratio(area: area(selection), imageSize: source.images[selection].size)
    }

    var body: some View {
        Group {
            if source.images.count > 1 {
                VStack(alignment: .leading, spacing: 8) {
                    TabView(selection: $selection) {
                        ForEach(source.images.indices, id: \.self) { index in
                            VStack(spacing: 0) { page(index); Spacer(minLength: 0) }.tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(height: pagerHeight)
                    .animation(.easeInOut(duration: 0.2), value: selection)
                    Text(T("source.page", selection + 1, source.images.count))
                        .sized(13).foregroundStyle(Color.subtleText).monospacedDigit()
                        .padding(.leading, 68)
                }
            } else if !source.images.isEmpty {
                page(0)
            }
        }
        .frame(maxWidth: .infinity)
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { width = geo.size.width }
                    .onChange(of: geo.size.width) { _, newWidth in width = newWidth }
            }
        }
        .onChange(of: source.images.count) { _, count in
            if selection >= count { selection = 0 }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("source.open"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onTap() }
    }

    private func page(_ index: Int) -> some View {
        SheetPage(image: source.images[index], marks: source.marks(onPage: index), area: area(index), signSize: signSize,
                  solved: solved, animated: animated, onMarkTap: onMarkTap)
    }
}

// MARK: - Vorschau in der Mappe

/// Kleiner Ausschnitt mit den ersten drei Zeilen: 146 × 60, ganze Zeilen, seitlich nichts angeschnitten.
struct SheetThumb: View {
    @Environment(\.colorScheme) private var scheme
    let correction: Correction

    static let size = CGSize(width: 146, height: 60)
    static let inner = CGSize(width: 134, height: 48)

    /// Ausschnitt: drei ganze Zeilen; ist die Schrift breiter, wird sie kleiner statt abgeschnitten.
    static func area(marks: [PhotoMark], left: Double) -> CGRect {
        guard !marks.isEmpty else { return CGRect(x: 0.07, y: 0.166, width: 0.9, height: 0.232) }
        let all = SheetCrop.area(of: marks, left: left, air: 0.03)
        let rows = SheetCrop.rows(3, of: marks)
        let part = SheetCrop.area(of: rows, left: left, air: 0.03)
        return CGRect(x: all.minX, y: part.minY, width: all.width, height: part.height)
    }

    var body: some View {
        if let image = SheetImages.cover(of: correction) {
            let marks = PhotoMark.from(correction.analysis?.tasks ?? [], pageCount: 1)
            let area = SheetThumb.area(marks: marks, left: SheetImages.leftEdge(image, marks: marks))
            Color(hex: 0xFBFCFD)
                .frame(width: SheetThumb.size.width, height: SheetThumb.size.height)
                .overlay { content(image, marks: marks, area: area) }
                .brightness(scheme == .dark ? -0.12 : 0)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.hairline, lineWidth: 1) }
                .accessibilityHidden(true)
        }
    }

    private func content(_ image: UIImage, marks: [PhotoMark], area: CGRect) -> some View {
        let ratio = SheetPage.ratio(area: area, imageSize: image.size)
        let width = min(SheetThumb.inner.width, SheetThumb.inner.height / ratio)
        let page = CGSize(width: width / area.width, height: width * ratio / area.height)
        let shown = marks.filter { $0.y >= Double(area.minY) && $0.y <= Double(area.maxY) }
        return ZStack(alignment: .topLeading) {
            Image(uiImage: SheetImages.bright(image)).resizable()
                .frame(width: page.width, height: page.height)
                .offset(x: -area.minX * page.width, y: -area.minY * page.height)
            ForEach(shown) { mark in
                if let part = SheetCrop.marker(for: mark, among: marks) {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(mark.kind == .question ? Color.clear : Color.marker)
                        .overlay {
                            if mark.kind == .question {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .strokeBorder(Color.onMarker, style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                            }
                        }
                        .frame(width: part.width * page.width, height: part.height * page.height)
                        .offset(x: (part.minX - area.minX) * page.width, y: (part.minY - area.minY) * page.height)
                        .blendMode(.multiply)
                }
            }
        }
        .frame(width: width, height: width * ratio, alignment: .topLeading)
        .clipped()
    }
}

/// Kurzbild einer Arbeit in der Randspalte: je Aufgabe (freier Text: je Zeile) ein Strich; gelb = zweiter Blick.
struct MiniBars: View {
    let kinds: [PhotoMark.Kind]

    /// Aufgaben auf dem Blatt; freie Texte je Zeile, gelb wenn eine Verbesserung darin steht.
    static func kinds(of analysis: CorrectionAnalysis?) -> [PhotoMark.Kind] {
        guard let analysis else { return [] }
        guard analysis.isOpenWork, let review = analysis.shownTextReview else {
            return analysis.tasks.filter { !$0.excluded }.map { PhotoMark.Kind.of(verdict: $0.verdict, open: $0.needsCheck) }
        }
        let text = review.originalText
        let marked = review.markedRanges().map(\.range)
        var kinds: [PhotoMark.Kind] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .byLines) { line, range, _, _ in
            guard let line, !line.trimmingCharacters(in: .whitespaces).isEmpty else { return }
            kinds.append(marked.contains { $0.overlaps(range) } ? .cross : .check)
        }
        return kinds
    }

    var body: some View {
        let dense = kinds.count >= 9
        let shown = Array(kinds.prefix(24))
        VStack(spacing: dense ? 2 : 4) {
            ForEach(shown.indices, id: \.self) { index in bar(shown[index], dense: dense) }
        }
        .frame(width: Raster.margin)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func bar(_ kind: PhotoMark.Kind, dense: Bool) -> some View {
        switch kind {
        case .check:
            Capsule().fill(Color.barRight).frame(width: 16, height: dense ? 2 : 4)
        case .question:
            Capsule().strokeBorder(Color.ink, style: StrokeStyle(lineWidth: 1.2, dash: [2.6, 2]))
                .frame(width: 22, height: dense ? 4 : 8)
        case .cross, .half:
            Capsule().fill(Color.marker).frame(width: 22, height: dense ? 4 : 8)
        }
    }
}

// MARK: - Beispiel

/// Mitgeliefertes Beispielblatt (künstliche Heftseite, Herkunft in BEISPIELFOTOS.md), immer als „Beispiel“ gekennzeichnet.
@MainActor
enum ExampleWork {
    static let image: UIImage? = Bundle.main.url(forResource: "demo-rechnen", withExtension: "jpg")
        .flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
    static let marks: [PhotoMark] = PhotoMark.from(ScreenshotSupport.demo()?.tasks ?? [], pageCount: 1)
}

/// Die ersten Zeilen eines Blatts mit ihren Zeichen.
struct SheetRows: View {
    let image: UIImage
    let marks: [PhotoMark]
    let count: Int

    var body: some View {
        let rows = SheetCrop.rows(count, of: marks)
        let left = SheetImages.leftEdge(image, marks: marks)
        SheetPage(image: image, marks: rows, area: SheetCrop.area(of: rows, left: left))
            .allowsHitTesting(false)
    }
}

struct ExampleSheet: View {
    var count = 3

    var body: some View {
        if let image = ExampleWork.image {
            SheetRows(image: image, marks: ExampleWork.marks, count: count)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("example.a11y"))
        }
    }
}

/// Beispielblatt mit der Denkfrage: Begrüßung und leere Startseite zeigen damit dasselbe echte Ergebnis.
struct ExampleWithNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ExampleSheet()
            MarginRow(vertical: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("example.caption")).sized(15).foregroundStyle(Color.subtleText)
                    Text(T("example.think")).sized(27, .semibold).foregroundStyle(Color.ink).wraps()
                }
            }
        }
    }
}

/// Bild der Begrüßung: Beispielblatt mit Denkfrage, darunter klein, was gratis ist und dass vor dem Senden gefragt wird.
/// Der Kern legt 24 Punkte Rand um das Bild; die Randspalte beginnt trotzdem an der Bildschirmkante.
struct WelcomeHero: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ExampleWithNote()
            MarginRow(vertical: 4) {
                Text(T("q.welcome.b3")).sized(13).foregroundStyle(Color.subtleText).wraps()
            }
        }
        .padding(.bottom, 12)
        .background(alignment: .topLeading) { MarginLine() }
        .padding(.horizontal, -24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
