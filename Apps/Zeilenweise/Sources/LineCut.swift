import SwiftUI
import UIKit

/// Ausschnitt aus dem Foto einer Seite: an der Tinte ausgerichtet, dazu die Farbe des Papiers an dieser Stelle.
struct LineCut: @unchecked Sendable {
    let image: UIImage
    let paper: Color
    /// Lage auf der Seite (Anteil der Höhe).
    var top: Double = 0
    var bottom: Double = 1
    /// Oberster und unterster Punkt der Tinte je Spalte (Anteil der Höhe); leer, wenn sie sich nicht abhebt.
    var columns: [ClosedRange<Double>?] = []
    /// Wo die Striche dieser Zeile liegen; leer, wenn sich die Tinte nicht abhebt.
    var own = InkArea()
    var aspect: CGFloat { image.size.height > 0 ? image.size.width / image.size.height : 14 }

    /// Wo die Schrift beginnt (Anteil der Breite).
    var inkStart: CGFloat {
        guard let first = written(columns.indices.filter { columns[$0] != nil }) else { return 0 }
        return CGFloat(first) / CGFloat(columns.count)
    }

    /// Wo die Schrift endet (Anteil der Breite).
    var inkEnd: CGFloat {
        guard let last = written(columns.indices.reversed().filter { columns[$0] != nil }) else { return 1 }
        return CGFloat(last + 1) / CGFloat(columns.count)
    }

    /// Solange die Tinte nicht bekannt ist: zwei Hälften, die sich etwas überlappen, damit kein Wort verloren geht.
    static let halves: [ClosedRange<CGFloat>] = [0...0.53, 0.47...1]

    /// Die groß gezeigte Zeile in Stufen untereinander (Anteile der Breite): eine lange zwischen zwei Wörtern geteilt, eine kurze ganz.
    var steps: [ClosedRange<CGFloat>] { steps(in: nil) }

    /// Dasselbe nur für den Teil `span` der Breite.
    func steps(in span: ClosedRange<CGFloat>?) -> [ClosedRange<CGFloat>] {
        guard columns.contains(where: { $0 != nil }), inkStart < inkEnd else { return span.map { [$0] } ?? Self.halves }
        var from = max(0, inkStart - 0.01), to = min(1, inkEnd + 0.01)
        if let span {
            let part = written(in: span)
            from = part.lowerBound
            to = part.upperBound
        }
        guard to - from > 0.6 else { return [from...to] }
        if let split = gap(near: (from + to) / 2, within: 0.15 * (to - from)) { return [from...split, split...to] }
        let middle = (from + to) / 2
        return [from...(middle + 0.03), (middle - 0.03)...to]
    }

    /// So stark lassen sich alle Stufen vergrößern, ohne dass eine über den Rand geht.
    static func zoom(of steps: [ClosedRange<CGFloat>]) -> CGFloat {
        let widest = steps.map { $0.upperBound - $0.lowerBound }.max() ?? 1
        return min(2, 1 / max(0.1, widest))
    }

    /// Vergrößerung je Stufe: Jede reicht möglichst bis zum rechten Rand, die Schrift bleibt aber in allen Stufen ähnlich groß.
    static func zooms(of steps: [ClosedRange<CGFloat>]) -> [CGFloat] {
        let common = zoom(of: steps)
        return steps.map { step in
            let own = 1 / max(0.1, step.upperBound - step.lowerBound)
            return min(2, own, 1.25 * common)
        }
    }

    /// Die ganze Zeile in einer Reihe über die volle Textbreite: von der ersten bis zur letzten Tinte. Eine kurze Zeile (Datum, Gruß)
    /// bleibt dort stehen, wo sie auf der Seite steht.
    var full: (part: ClosedRange<CGFloat>?, zoom: CGFloat) {
        guard columns.contains(where: { $0 != nil }), inkEnd - inkStart >= 0.6 else { return (nil, 1) }
        let from = max(0, inkStart - 0.005), to = min(1, inkEnd + 0.005)
        return (from...to, min(1.2, 1 / (to - from)))
    }

    /// Teil der Breite, den die Zeile in einem Block aus mehreren zeigt: von der ersten bis zur letzten Tinte in `span`, ohne `span` in der
    /// ganzen Zeile. Alle Zeilen des Blocks beginnen so am selben Rand. `nil`: die ganze Breite (Datum oder Gruß weit rechts).
    func row(in span: ClosedRange<CGFloat>?) -> ClosedRange<CGFloat>? {
        guard columns.contains(where: { $0 != nil }) else { return span }
        if let span { return written(in: span) }
        guard inkStart < inkEnd, inkStart < 0.3 else { return nil }
        return max(0, inkStart - 0.005)...min(1, inkEnd + 0.005)
    }

    /// Von der ersten bis zur letzten Tinte zwischen zwei Stellen der Breite, mit etwas Rand; ohne Tinte alles dazwischen.
    private func written(in wanted: ClosedRange<CGFloat>) -> ClosedRange<CGFloat> {
        // Geteilt wird in der Lücke zwischen zwei Wörtern, nie durch einen Strich.
        let left = wanted.lowerBound > 0 ? gap(near: wanted.lowerBound, within: 0.03) : nil
        let right = wanted.upperBound < 1 ? gap(near: wanted.upperBound, within: 0.03) : nil
        let start = left ?? wanted.lowerBound, end = right ?? wanted.upperBound
        let span = start < end ? start...end : wanted
        let count = CGFloat(columns.count)
        let inked = columns.indices.filter { index in
            let place = (CGFloat(index) + 0.5) / count
            return columns[index] != nil && span.contains(place)
        }
        guard let first = written(inked), let last = written(inked.reversed()), first < last else { return span }
        let from = max(span.lowerBound, CGFloat(first) / count - 0.005)
        let to = min(span.upperBound, CGFloat(last + 1) / count + 0.005)
        return from < to ? from...to : span
    }

    /// Mitte der breitesten Lücke ohne Tinte; näher an der Mitte geht vor.
    private func gap(near middle: CGFloat, within reach: CGFloat) -> CGFloat? {
        let count = CGFloat(columns.count)
        var best: (place: CGFloat, score: CGFloat)?
        var start: Int?
        for i in 0...columns.count {
            let isFree = i < columns.count && columns[i] == nil
            if isFree {
                if start == nil { start = i }
                continue
            }
            guard let first = start else { continue }
            start = nil
            let place = CGFloat(first + i) / 2 / count
            let away = abs(place - middle)
            let score = CGFloat(i - first) / count - 0.1 * away
            if i - first >= 3, away <= reach, score > (best?.score ?? -1) { best = (place, score) }
        }
        return best?.place
    }

    /// Erste Spalte mit Schrift, vom Rand her gesehen. Schmale Flecken weit vor dem ersten Wort zählen nicht, sonst zeigt der große
    /// Streifen nur leeres Papier.
    private func written(_ inked: [Int]) -> Int? {
        let speck = max(1, columns.count / 50), distance = max(2, columns.count / 12)
        var start = 0
        for i in inked.indices.dropFirst() where abs(inked[i] - inked[i - 1]) > distance {
            guard abs(inked[i - 1] - inked[start]) < speck else { break }
            start = i
        }
        return inked.isEmpty ? nil : inked[start]
    }

    /// Höhe der Tinte zwischen zwei Stellen der Breite, mit etwas Rand (Anteil der Höhe). Ohne Tinte die ganze Höhe.
    func inkHeight(from: CGFloat, to: CGFloat) -> ClosedRange<CGFloat> {
        let count = CGFloat(columns.count)
        let first = max(0, Int(from * count)), last = min(columns.count, Int((to * count).rounded(.up)))
        guard first < last else { return 0...1 }
        let found = columns[first..<last].compactMap { $0 }
        guard let top = found.map(\.lowerBound).min(), let bottom = found.map(\.upperBound).max(), bottom > top else { return 0...1 }
        let rand = 0.1 * (bottom - top)
        return CGFloat(max(0, top - rand))...CGFloat(min(1, bottom + rand))
    }
}

/// Schneidet Zeilen aus dem Foto. Alles läuft auf dem iPhone, aus den Zeilenkoordinaten der Auswertung.
enum PaperCut {
    /// Mehr Bildpunkte braucht die Anzeige nicht.
    static let maxWidth: CGFloat = 1400

    /// Streifen für `rows` Zeilen: Ober- und Unterlängen ganz, Reste der Nachbarzeilen weich abgedeckt. Hebt sich die Tinte nicht ab,
    /// ein einfacher Streifen mit etwas Rand.
    static func make(from page: UIImage, top: Double, bottom: Double, rows: Int = 1) -> LineCut? {
        let upright = LineGeometry.upright(page)
        if let cg = upright.cgImage, let ink = LineInk.find(in: cg, top: top, bottom: bottom, rows: rows) {
            let height = Double(cg.height)
            let place = CGRect(x: 0, y: ink.top * height, width: Double(cg.width), height: (ink.bottom - ink.top) * height).integral
                .intersection(CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
            if place.height >= 2, let part = cg.cropping(to: place) {
                let area = CGRect(x: 0, y: ink.patchTop * height - Double(place.minY), width: Double(cg.width), height: (ink.patchBottom - ink.patchTop) * height)
                var cut = small(UIImage(cgImage: part, scale: 1, orientation: .up), patch: ink.patch, over: area)
                cut?.top = Double(place.minY) / height
                cut?.bottom = Double(place.maxY) / height
                cut?.columns = ink.columns
                cut?.own = ink.own
                return cut
            }
        }
        guard let strip = LineGeometry.strip(of: upright, top: top, bottom: bottom) else { return nil }
        let rand = LineGeometry.margin(top: top, bottom: bottom)
        var cut = small(strip)
        cut?.top = max(0, top - rand)
        cut?.bottom = min(1, bottom + rand)
        return cut
    }

    /// Breite durch Höhe eines Ausschnitts in der Mappe.
    static let coverAspect: CGFloat = 3.6

    /// Freier Ausschnitt, `rect` als Anteil des Bilds.
    static func make(from page: UIImage, rect: CGRect) -> LineCut? {
        guard let cg = LineGeometry.upright(page).cgImage else { return nil }
        let width = CGFloat(cg.width), height = CGFloat(cg.height)
        let place = CGRect(x: rect.minX * width, y: rect.minY * height, width: rect.width * width, height: rect.height * height)
            .integral.intersection(CGRect(x: 0, y: 0, width: width, height: height))
        guard place.width >= 2, place.height >= 2, let part = cg.cropping(to: place) else { return nil }
        return small(UIImage(cgImage: part, scale: 1, orientation: .up))
    }

    /// `patch` deckt im Streifen die Fläche `area` ab (in Bildpunkten des Streifens).
    private static func small(_ strip: UIImage, patch: CGImage? = nil, over area: CGRect = .zero) -> LineCut? {
        guard let cg = strip.cgImage else { return nil }
        let scale = min(1, maxWidth / CGFloat(cg.width))
        let size = CGSize(width: max(2, (CGFloat(cg.width) * scale).rounded()), height: max(2, (CGFloat(cg.height) * scale).rounded()))
        // Eigenes kleines Bild: So bleibt nicht für jede Zeile das ganze Foto im Speicher.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            strip.draw(in: CGRect(origin: .zero, size: size))
            if let patch {
                let place = CGRect(x: 0, y: area.minY * scale, width: size.width, height: area.height * scale)
                UIImage(cgImage: patch, scale: 1, orientation: .up).draw(in: place)
            }
        }
        return LineCut(image: image, paper: Color(uiColor: paper(of: image)))
    }

    /// Farbe des Papiers: Mittel der helleren Bildpunkte. Die dunkelsten sind Tinte, die hellsten oft Glanz.
    static func paper(of image: UIImage) -> UIColor {
        let fallback = UIColor(white: 0.85, alpha: 1)
        let width = 64, height = 16
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let cg = image.cgImage,
                  let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return fallback }
        func light(_ i: Int) -> Int { Int(pixels[4 * i]) + Int(pixels[4 * i + 1]) + Int(pixels[4 * i + 2]) }
        let order = (0..<(width * height)).sorted { light($0) < light($1) }
        let bright = order[(order.count * 55 / 100)..<(order.count * 85 / 100)]
        func mean(_ channel: Int) -> CGFloat { CGFloat(bright.reduce(0) { $0 + Int(pixels[4 * $1 + channel]) }) / CGFloat(255 * bright.count) }
        return UIColor(red: mean(0), green: mean(1), blue: mean(2), alpha: 1)
    }
}

/// Streifen einer Seite für die Leseansicht: einmal schneiden und behalten. Gerechnet wird im Hintergrund; die Höhe fast jeder Zeile
/// steht schon vorher fest.
@MainActor
@Observable
final class PageStrips {
    let pages: [UIImage]
    private var cuts: [String: LineCut] = [:]
    private var inks: [String: InkLine] = [:]
    /// Gefundene Wörter je Zeile und die Breite, in der sie gemessen sind.
    private var found: [String: (words: [InkWord], width: CGFloat)] = [:]
    /// Lage je Zeile (mit der Verschiebung des Nutzers).
    @ObservationIgnored private var positions: [String: (top: Double, bottom: Double)] = [:]
    @ObservationIgnored private var inkPositions: [String: (top: Double, bottom: Double)] = [:]

    init(pages: [UIImage]) { self.pages = pages.map(LineGeometry.upright) }

    private func photo(_ line: ReadLine) -> UIImage? { pages.indices.contains(line.page - 1) ? pages[line.page - 1] : nil }

    func hasPhoto(_ line: ReadLine) -> Bool { photo(line) != nil }

    func cut(of line: ReadLine) -> LineCut? { cuts[line.id] }

    /// Freigestellte Tinte; `nil`, solange sie nicht fertig ist oder sich nicht sauber abheben lässt.
    func ink(of line: ReadLine) -> InkLine? { inks[line.id] }

    /// Zeilen, deren Tinte schon gerechnet ist. Ohne Tinte zeigt die Lesung dann das Foto.
    private var finished: Set<String> = []
    func isInkFinished(_ line: ReadLine) -> Bool { finished.contains(line.id) }

    /// Zeilen, deren Tinte auf sich warten lässt: Bis sie da ist, steht dort das Foto, nie ein leerer Platz.
    private var slow: Set<String> = []
    func isWaiting(_ line: ReadLine) -> Bool { !finished.contains(line.id) && !slow.contains(line.id) }

    func aspect(of line: ReadLine, in text: PageText) -> CGFloat {
        if let cut = cuts[line.id] { return cut.aspect }
        let place = text.position(line)
        return LineGeometry.aspect(of: photo(line)?.size ?? .zero, top: place.top, bottom: place.bottom)
    }

    /// Geschätzte Form eines Blocks aus mehreren Zeilen, bevor er geschnitten ist.
    func aspect(of lines: [ReadLine], in text: PageText) -> CGFloat {
        guard let first = lines.first, let size = photo(first)?.size, size.width > 0 else { return 11 / CGFloat(max(1, lines.count)) }
        let place = CutStore.place(lines, in: text), count = Double(lines.count)
        let share = (place.bottom - place.top) * (count + LineGeometry.windowHeight - 1) / count
        let height = CGFloat(min(1, share)) * size.height
        return height > 0 ? size.width / height : 11 / CGFloat(lines.count)
    }

    /// Schneidet die Zeilen. Fertige mit unveränderter Lage werden nicht noch einmal geschnitten.
    func prepare(_ lines: [ReadLine], in text: PageText) async {
        for line in lines {
            let place = text.position(line)
            if cuts[line.id] != nil, let old = positions[line.id], old == place { continue }
            guard let page = photo(line) else { continue }
            positions[line.id] = place
            let made = await Task.detached(priority: .userInitiated) { PaperCut.make(from: page, top: place.top, bottom: place.bottom) }.value
            guard !Task.isCancelled else { return }
            // Wurde die Zeile inzwischen weiter verschoben, gilt das neuere Ergebnis.
            if let now = positions[line.id], now == place { cuts[line.id] = made }
        }
    }

    /// Lage der Wörter im Streifen (Anteil der Breite); `nil`, solange sie nicht gesucht oder nicht gefunden wurden.
    func place(of slots: Range<Int>, in line: ReadLine) -> ClosedRange<CGFloat>? {
        guard let ink = found[line.id], ink.width > 0, !slots.isEmpty, slots.lowerBound >= 0, slots.upperBound <= ink.words.count else { return nil }
        let from = ink.words[slots.lowerBound].start / ink.width, to = ink.words[slots.upperBound - 1].end / ink.width
        return from < to ? from...to : nil
    }

    /// Stellt die Tinte der Zeilen frei und sucht ihre Wörter (auch für die Markierung unsicherer Wörter).
    func prepareInk(_ lines: [ReadLine], in text: PageText) async {
        for line in lines {
            let place = text.position(line)
            if let old = inkPositions[line.id], old == place { continue }
            guard let page = photo(line), let strip = LineGeometry.strip(of: page, top: place.top, bottom: place.bottom) else {
                finished.insert(line.id)
                continue
            }
            let words = line.original
            var known: LineCut?
            if let old = positions[line.id], old == place { known = cuts[line.id] }
            let ready = known
            let clock = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(500))
                if !Task.isCancelled { self?.slow.insert(line.id) }
            }
            defer { clock.cancel() }
            let made = await Task.detached(priority: .userInitiated) { () -> (words: InkLine?, clean: InkLine?) in
                // Wörter sucht der einfache Streifen; gezeigt wird die Tinte ohne Papier, Flecken und Reste der Nachbarzeilen.
                let found = InkMask.make(from: strip, text: words)
                let cut = ready ?? PaperCut.make(from: page, top: place.top, bottom: place.bottom)
                return (found, cut.flatMap { InkMask.clean(from: $0) })
            }.value
            guard !Task.isCancelled else { return }
            inkPositions[line.id] = place
            found[line.id] = made.words.map { ($0.words, $0.width) }
            inks[line.id] = made.clean
            finished.insert(line.id)
        }
    }
}

/// Einzelne Ausschnitte für Start, Mappe, Wörterbuch und „Namen und Daten“, mit kleinem Zwischenspeicher.
@MainActor
enum CutStore {
    private final class Box<Value> {
        let value: Value
        init(_ value: Value) { self.value = value }
    }

    private static let cuts: NSCache<NSString, Box<LineCut>> = {
        let cache = NSCache<NSString, Box<LineCut>>()
        cache.countLimit = 80
        return cache
    }()
    private static let inks: NSCache<NSString, Box<InkLine?>> = {
        let cache = NSCache<NSString, Box<InkLine?>>()
        cache.countLimit = 40
        return cache
    }()
    /// Freigestellte Wörter und ganze Zeilen.
    private static let words: NSCache<NSString, Box<InkLine?>> = {
        let cache = NSCache<NSString, Box<InkLine?>>()
        cache.countLimit = 40
        return cache
    }()
    private static let photos: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 3
        return cache
    }()

    static func clear() {
        cuts.removeAllObjects()
        inks.removeAllObjects()
        words.removeAllObjects()
        photos.removeAllObjects()
    }

    private static func photo(_ source: PageSource, _ page: Int) -> UIImage? {
        let key = "\(source.id)|\(page)" as NSString
        if let known = photos.object(forKey: key) { return known }
        let all = source.images()
        guard all.indices.contains(page - 1) else { return nil }
        let image = LineGeometry.upright(all[page - 1])
        photos.setObject(image, forKey: key)
        return image
    }

    /// Lage mehrerer Zeilen einer Seite zusammen.
    static func place(_ lines: [ReadLine], in page: PageText) -> (top: Double, bottom: Double) {
        let all = lines.map(page.position)
        return (all.map(\.top).min() ?? 0, all.map(\.bottom).max() ?? 0)
    }

    static func key(_ source: PageSource, _ lines: [ReadLine]) -> String {
        let place = place(lines, in: source.page)
        return "\(source.id)|\(lines.first?.page ?? 1)|\(place.top)|\(place.bottom)"
    }

    /// Schon fertig geschnitten?
    static func ready(_ source: PageSource, _ lines: [ReadLine]) -> LineCut? { cuts.object(forKey: key(source, lines) as NSString)?.value }

    static func cut(_ source: PageSource, _ lines: [ReadLine]) async -> LineCut? {
        if let known = ready(source, lines) { return known }
        guard let first = lines.first, let page = photo(source, first.page) else { return nil }
        let place = place(lines, in: source.page), rows = lines.count
        guard let made = await Task.detached(priority: .userInitiated, operation: { PaperCut.make(from: page, top: place.top, bottom: place.bottom, rows: rows) }).value
        else { return nil }
        cuts.setObject(Box(made), forKey: key(source, lines) as NSString)
        return made
    }

    /// Ausschnitt für die Mappe.
    static func cover(_ source: PageSource) async -> LineCut? {
        guard let page = photo(source, source.page.reading.lines.first?.page ?? 1) else { return nil }
        let rect = source.cover(of: page.size)
        let key = "\(source.id)|cover|\(rect.minY)" as NSString
        if let known = cuts.object(forKey: key) { return known.value }
        guard let made = await Task.detached(priority: .userInitiated, operation: { PaperCut.make(from: page, rect: rect) }).value else { return nil }
        cuts.setObject(Box(made), forKey: key)
        return made
    }

    /// Wo ein Satz innerhalb seiner Zeile endet (Anteil der Breite), bei den Beispielen gemessen.
    static func measured(_ spot: Passage.Spot, in source: PageSource) -> CGFloat? {
        guard let ends = Samples.sentenceEnds[source.sampleID]?[spot.line.line], ends.count == spot.count else { return nil }
        return ends[spot.number - 1]
    }

    /// Dasselbe für eigene Seiten, aus den gefundenen Wörtern; `nil`, wenn es sich nicht sicher sagen lässt.
    static func place(of spot: Passage.Spot, in source: PageSource) async -> CGFloat? {
        if let known = measured(spot, in: source) { return known }
        guard let word = Passage.words(before: spot, in: source.page.reading.lines), let found = await Self.ink(source, spot.line),
              word > 0, word < found.words.count, found.width > 0 else { return nil }
        return (found.words[word - 1].end + found.words[word].start) / 2 / found.width
    }

    /// Wo ein sehr langer Satz mitten in der Zeile geteilt ist (Anteil der Breite); `nil`, wenn die Abschrift dort anders zählt.
    static func place(of cut: SentenceBlock.WordCut, in source: PageSource) async -> CGFloat? {
        guard Words.tokens(cut.line.original).count == cut.count, let found = await Self.ink(source, cut.line), found.width > 0 else { return nil }
        guard cut.words > 0, cut.words < found.words.count else { return nil }
        return (found.words[cut.words - 1].end + found.words[cut.words].start) / 2 / found.width
    }

    /// Freigestellte Tinte der ganzen Zeile oder nur der Wörter `slots`; `nil`, wenn sie sich nicht sauber abhebt.
    static func clean(_ source: PageSource, _ line: ReadLine, slots: Range<Int>? = nil) async -> InkLine? {
        let span = slots.map { "\($0.lowerBound)-\($0.upperBound)" } ?? ""
        let key = "\(Self.key(source, [line]))|\(line.id)|\(span)" as NSString
        if let known = words.object(forKey: key) { return known.value }
        guard let cut = await Self.cut(source, [line]) else { return nil }
        var part: ClosedRange<Double>?
        if let slots {
            guard let ink = await Self.ink(source, line), ink.width > 0, !slots.isEmpty, slots.lowerBound >= 0, slots.upperBound <= ink.words.count else { return nil }
            let from = Double(ink.words[slots.lowerBound].start / ink.width), to = Double(ink.words[slots.upperBound - 1].end / ink.width)
            guard to > from else { return nil }
            part = from...to
        }
        let range = part
        let made = await Task.detached(priority: .userInitiated) { InkMask.clean(from: cut, part: range) }.value
        words.setObject(Box(made), forKey: key)
        return made
    }

    /// Wortstellen einer Zeile; `nil`, wenn sich die Schrift nicht sauber abhebt.
    static func ink(_ source: PageSource, _ line: ReadLine) async -> InkLine? {
        let key = "\(key(source, [line]))|\(line.id)" as NSString
        if let known = inks.object(forKey: key) { return known.value }
        let place = source.page.position(line)
        guard let page = photo(source, line.page), let strip = LineGeometry.strip(of: page, top: place.top, bottom: place.bottom) else { return nil }
        let words = line.original
        let made = await Task.detached(priority: .userInitiated) { InkMask.make(from: strip, text: words) }.value
        inks.setObject(Box(made), forKey: key)
        return made
    }
}
