import UIKit
import PDFKit
import Accelerate

/// Woher ein Papier kommt: abgelegt (Datei) oder noch auf der Ablegen-Seite.
enum PaperSource {
    case file(URL)
    case draft(Data)

    var key: String {
        switch self {
        case .file(let url): return url.lastPathComponent
        case .draft(let data): return "draft\(data.count)"
        }
    }

    var document: PDFDocument? {
        switch self {
        case .file(let url): return PDFDocument(url: url)
        case .draft(let data): return PDFDocument(data: data)
        }
    }
}

/// Eine Seite, gemessen in Papierpunkten (Breite immer 595): wo die Fundstelle liegt und welche Zeilen leer sind. Nur Zahlen,
/// damit sich die Schnitte prüfen lassen.
struct SheetGeometry: Equatable, Sendable {
    static let width: CGFloat = 595
    var height: CGFloat
    /// Fundstelle.
    var line: CGRect
    /// Je Papierpunkt von oben: Steht dort nichts?
    var blank: [Bool]
    /// Hier endet der obere Teil des Papiers, hier beginnt der untere. Dazwischen öffnet sich der Platz für die Klammer.
    var cutTop: CGFloat
    var cutBottom: CGFloat

    init(height: CGFloat, line: CGRect, blank: [Bool]) {
        self.height = height
        self.line = line
        self.blank = blank
        // Läuft daneben ein Firmenzeichen durch, rückt der Schnitt bis zu dessen Rand (höchstens 24 Punkte).
        let reach = 0...24
        let above = Int(line.minY.rounded(.down)) - 1, below = Int(line.maxY.rounded(.up))
        let top = reach.map { above - $0 }.first { blank.indices.contains($0) && blank[$0] }
        let bottom = reach.map { below + $0 }.first { blank.indices.contains($0) && blank[$0] }
        // Einen Punkt Abstand zur Fundstelle, wo Platz ist: Sonst bleibt beim Verkleinern ein Hauch ihrer Unterlängen am Rand stehen.
        cutTop = top.map { CGFloat(blank.indices.contains($0 - 1) && blank[$0 - 1] ? $0 - 1 : $0) } ?? max(0, line.minY - 2)
        cutBottom = bottom.map { CGFloat(blank.indices.contains($0 + 1) && blank[$0 + 1] ? $0 + 1 : $0) } ?? min(height, line.maxY + 2)
    }

    /// Nächste leere Zeile in der Nähe, damit kein Ausschnitt mitten durch Schrift geht.
    func snapped(_ y: CGFloat, within reach: Int = 16) -> CGFloat {
        guard y > 0 else { return 0 }
        guard y < height else { return height }
        let start = Int(y)
        for step in 0...reach {
            for row in [start + step, start - step] where blank.indices.contains(row) && blank[row] { return CGFloat(row) }
        }
        return y
    }

    /// Wie `snapped`, aber dort, wo in der Nähe am meisten Luft ist, also mitten in der Lücke: Oben und unten am Ausschnitt klebt dann
    /// keine Zeile an der Kante.
    func airy(_ y: CGFloat, within reach: Int = 16) -> CGFloat {
        guard y > 0 else { return 0 }
        guard y < height else { return height }
        let start = Int(y)
        var best: (row: Int, air: Int)?
        for step in 0...reach {
            for row in [start + step, start - step] where blank.indices.contains(row) && blank[row] {
                let air = clearance(row)
                if air > (best?.air ?? -1) { best = (row, air) }
            }
        }
        return best.map { CGFloat($0.row) } ?? y
    }

    /// Ende des Briefkopfs: Mitte der ersten deutlichen Lücke unter der ersten Schrift. 0, wenn oben keiner steht.
    var headEnd: CGFloat {
        let reach = min(blank.count, Int(height * 0.35))
        guard let first = blank.prefix(reach).firstIndex(of: false) else { return 0 }
        var run = 0
        for row in first..<reach {
            run = blank[row] ? run + 1 : 0
            if run >= 16 { return CGFloat(row - run / 2) }
        }
        return 0
    }

    /// Ein Ausschnitt, der mitten im Briefkopf begänne, beginnt erst darunter.
    func belowHead(_ y: CGFloat) -> CGFloat {
        let end = headEnd
        return y > 0 && y < end && end < cutTop ? end : y
    }

    /// Letzte leere Zeile in diesem Bereich; gibt es keine, sein Anfang.
    func lastBlank(from: CGFloat, through: CGFloat) -> CGFloat {
        guard through > from else { return from }
        return (Int(from)...Int(through)).last { blank.indices.contains($0) && blank[$0] }.map { max(from, CGFloat($0)) } ?? from
    }

    /// Leere Zeilen auf beiden Seiten, höchstens zwölf.
    private func clearance(_ row: Int) -> Int {
        var air = 0
        while air < 12 {
            let next = [row - air - 1, row + air + 1]
            guard next.allSatisfy({ !blank.indices.contains($0) || blank[$0] }) else { break }
            air += 1
        }
        return air
    }
}

/// Findet die Textstelle einer Frist auf der echten Seite, damit Datum und Beleg zusammen zu sehen sind. Alles auf dem Gerät;
/// Ergebnisse liegen nur im Arbeitsspeicher.
enum QuoteLocator {
    final class Found: @unchecked Sendable {
        /// Ganze Seite.
        let page: UIImage
        /// Nur die Fundstelle, scharf.
        let line: UIImage
        let rows: Int
        let sheet: SheetGeometry
        /// Dunkle Schrift auf hellem Grund (fast immer). Im Dunkeln wird sie umgekehrt.
        let isLight: Bool

        init(page: UIImage, line: UIImage, rows: Int, sheet: SheetGeometry) {
            self.page = page
            self.line = line
            self.rows = rows
            self.sheet = sheet
            isLight = (QuoteLocator.ground(of: line)?.min() ?? 1) > 0.6
        }
    }

    private static let cache: NSCache<NSString, Found> = {
        let cache = NSCache<NSString, Found>()
        cache.countLimit = 8
        return cache
    }()

    static func clear() { cache.removeAllObjects() }

    static func find(_ source: PaperSource, quote: String, page: Int) async -> Found? {
        let key = "\(source.key)|\(page)|\(quote)" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let made = await Task.detached(priority: .userInitiated) { () -> Found? in
            guard let p = source.document?.page(at: max(0, page - 1)) else { return nil }
            return await cut(p, quote: quote)
        }.value
        // Noch nicht Abgelegtes bleibt nicht im Zwischenspeicher.
        if let made, case .file = source { cache.setObject(made, forKey: key) }
        return made
    }

    private static func cut(_ page: PDFPage, quote: String) async -> Found? {
        let full = PDFMaker.image(of: page, width: 2000)
        guard full.size.width > 0, let cg = full.cgImage else { return nil }
        var rows = lines(of: quote, in: textLayer(page))
        if rows.isEmpty { rows = lines(of: quote, in: await TextRecognizer.lines(in: full)) }
        let shown = shownRows(rows)
        guard let first = shown.first else { return nil }
        var box = shown.dropFirst().reduce(first.box) { $0.union($1.box) }
        if shown.count == 1 { box = fitted(box, in: full) }
        let unit = full.size.width / SheetGeometry.width
        let height = full.size.height / unit
        let line = CGRect(x: box.minX * SheetGeometry.width, y: box.minY * height,
                          width: box.width * SheetGeometry.width, height: box.height * height)
            .intersection(CGRect(x: 0, y: 0, width: SheetGeometry.width, height: height))
        guard line.width > 4, line.height > 2 else { return nil }
        let wide = line.insetBy(dx: -4, dy: -2)
        let pixels = CGRect(x: wide.minX * unit, y: wide.minY * unit, width: wide.width * unit, height: wide.height * unit)
            .intersection(CGRect(origin: .zero, size: full.size)).integral
        guard let part = cg.cropping(to: pixels) else { return nil }
        let sheet = SheetGeometry(height: height, line: line, blank: blankRows(full))
        // Neu zeichnen, damit nicht die ganze große Seite im Speicher bleibt.
        return Found(page: scaled(full, width: 1060), line: whitened(UIImage(cgImage: part)),
                     rows: shown.count, sheet: sheet)
    }

    /// Ober- und Unterkante am Bild nachgemessen: Der Kasten der Erkennung schneidet sonst Unterlängen ab („g“) oder nimmt die Zeile
    /// darunter mit.
    private static func fitted(_ box: CGRect, in page: UIImage) -> CGRect {
        let area = box.insetBy(dx: 0, dy: -box.height * 0.35).intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        guard !area.isNull, area.height > 0,
              let hit = LineInk(page, area: area)?.line(through: (box.midY - area.minY) / area.height) else { return box }
        let top = area.minY + hit.lowerBound * area.height, bottom = area.minY + hit.upperBound * area.height
        guard bottom - top > box.height * 0.3 else { return box }
        return CGRect(x: box.minX, y: top, width: box.width, height: bottom - top)
    }

    /// Höchstens drei Zeilen passen in die Klammer; sonst nur die Zeile mit Datum oder Dauer.
    static func shownRows(_ rows: [TextLine]) -> [TextLine] {
        guard rows.count > 3 else { return rows }
        let i = rows.firstIndex { $0.text.contains(where: \.isNumber) } ?? 0
        return [rows[i]]
    }

    private static func scaled(_ image: UIImage, width: CGFloat) -> UIImage {
        let size = CGSize(width: width, height: (width * image.size.height / image.size.width).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }

    /// Je Papierpunkt: Ist die Zeile einfarbig, also ohne Schrift? Gemessen wird fein, denn eine einzelne Unterlänge ist nur einen
    /// Punkt breit und ginge in einem kleinen Bild unter.
    static func blankRows(_ page: UIImage) -> [Bool] {
        guard let cg = page.cgImage, cg.width > 0, cg.height > 0 else { return [] }
        let cols = min(cg.width, 1190)
        let lines = max(1, Int((CGFloat(cg.height) * CGFloat(cols) / CGFloat(cg.width)).rounded()))
        var gray = [UInt8](repeating: 255, count: cols * lines)
        let drawn: Bool = gray.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: cols, height: lines, bitsPerComponent: 8, bytesPerRow: cols,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            ctx.interpolationQuality = .high
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cols, height: lines))
            return true
        }
        guard drawn else { return [] }
        var spread = [Float](repeating: 0, count: lines)
        var line = [Float](repeating: 0, count: cols)
        gray.withUnsafeBufferPointer { pixels in
            guard let base = pixels.baseAddress else { return }
            for y in 0..<lines {
                var low: Float = 0, high: Float = 0
                vDSP_vfltu8(base + y * cols, 1, &line, 1, vDSP_Length(cols))
                vDSP_minv(line, 1, &low, vDSP_Length(cols))
                vDSP_maxv(line, 1, &high, vDSP_Length(cols))
                spread[y] = high - low
            }
        }
        return blank(spread, rows: max(1, Int((SheetGeometry.width * CGFloat(lines) / CGFloat(cols)).rounded())))
    }

    /// `spread`: Unterschied zwischen hellster und dunkelster Stelle je Bildzeile. Auf Fotos mit Schatten oder Rauschen ist keine Zeile
    /// ganz einfarbig; dann gilt eine höhere Grenze, bis Lücken zu sehen sind.
    static func blank(_ spread: [Float], rows: Int) -> [Bool] {
        guard !spread.isEmpty, rows > 0 else { return [] }
        let step = Double(spread.count) / Double(rows)
        let widest: [Float] = (0..<rows).map { row in
            let from = min(Int(Double(row) * step), spread.count - 1)
            let to = min(max(from + 1, Int((Double(row + 1) * step).rounded(.up))), spread.count)
            return spread[from..<to].max() ?? 0
        }
        var out: [Bool] = []
        for limit: Float in [16, 32, 56] {
            out = widest.map { $0 < limit }
            if out.filter({ $0 }).count * 10 >= rows { break }
        }
        return out
    }

    /// Farbiges Papier (Fahrzeugschein, Reisepass) wird im Ausschnitt weiß: Sonst steht hinter der Schrift ein grauer Kasten auf dem
    /// Violett der Klammer. Dunkler Grund mit heller Schrift bleibt, wie er ist.
    static func whitened(_ image: UIImage) -> UIImage {
        guard let ground = ground(of: image), let darkest = ground.min(), darkest > 0.6 else { return scaled(image, width: image.size.width) }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let area = CGRect(origin: .zero, size: image.size)
        return UIGraphicsImageRenderer(size: image.size, format: format).image { ctx in
            image.draw(in: area)
            guard darkest < 0.99 else { return }
            // „Farbig abwedeln“ teilt jede Farbe durch die des Grunds.
            let lift = ground.map { 1 - $0 * 0.98 }
            ctx.cgContext.setBlendMode(.colorDodge)
            ctx.cgContext.setFillColor(UIColor(red: lift[0], green: lift[1], blue: lift[2], alpha: 1).cgColor)
            ctx.cgContext.fill(area)
        }
    }

    /// Farbe des Grunds (0…1 je Rot, Grün, Blau): der mittlere Wert, denn Schrift bedeckt weniger als die Hälfte.
    static func ground(of image: UIImage) -> [CGFloat]? {
        guard let cg = image.cgImage, let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let cols = min(cg.width, 600), rows = min(cg.height, 40)
        guard cols > 0, rows > 0 else { return nil }
        var pixels = [UInt8](repeating: 255, count: cols * rows * 4)
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: cols, height: rows, bitsPerComponent: 8, bytesPerRow: cols * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            ctx.interpolationQuality = .none
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cols, height: rows))
            return true
        }
        guard drawn else { return nil }
        return (0..<3).map { channel in
            var counts = [Int](repeating: 0, count: 256)
            for i in stride(from: channel, to: pixels.count, by: 4) { counts[Int(pixels[i])] += 1 }
            var value = 0, seen = counts[0]
            while seen * 2 < cols * rows, value < 255 {
                value += 1
                seen += counts[value]
            }
            return CGFloat(value) / 255
        }
    }

    /// Zeilen der Textebene einer Seite (eingelesene PDFs); leer bei reinen Scans und gedrehten Seiten.
    static func textLayer(_ page: PDFPage) -> [TextLine] {
        let b = page.bounds(for: .mediaBox)
        guard page.rotation == 0, b.width > 0, b.height > 0,
              let all = page.selection(for: NSRange(location: 0, length: page.numberOfCharacters)) else { return [] }
        let found: [TextLine] = all.selectionsByLine().compactMap { line in
            guard let text = line.string, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
            let r = line.bounds(for: page)
            return TextLine(text: text, box: CGRect(x: (r.minX - b.minX) / b.width, y: 1 - (r.maxY - b.minY) / b.height,
                                                    width: r.width / b.width, height: r.height / b.height))
        }
        return TextLine.mergeRows(found)
    }

    static func box(of quote: String, in lines: [TextLine]) -> CGRect? {
        let rows = self.lines(of: quote, in: lines)
        guard let first = rows.first else { return nil }
        return rows.dropFirst().reduce(first.box) { $0.union($1.box) }
    }

    /// Zeilen, die zum Zitat gehören (auch über mehrere Zeilen umgebrochen), zusammenhängend.
    static func lines(of quote: String, in lines: [TextLine]) -> [TextLine] {
        let q = squeeze(quote)
        guard q.count >= 4 else { return [] }
        var groups: [(box: CGRect, chars: Int, rows: [TextLine])] = []
        for line in lines {
            let l = squeeze(line.text)
            guard l.count >= 4, q.contains(l) || l.contains(q) else { continue }
            if let last = groups.last, line.box.minY - last.box.maxY < line.box.height * 1.6, line.box.minY >= last.box.minY {
                groups[groups.count - 1] = (last.box.union(line.box), last.chars + min(l.count, q.count), last.rows + [line])
            } else {
                groups.append((line.box, min(l.count, q.count), [line]))
            }
        }
        // Nur ein deutlicher Teil des Zitats zählt; sonst lieber kein Ausschnitt als ein falscher.
        guard let best = groups.max(by: { $0.chars < $1.chars }), Double(best.chars) >= Double(q.count) * 0.6 else { return [] }
        return best.rows
    }

    private static func squeeze(_ s: String) -> String {
        // „rn“ und „m“ gelten hier als gleich: Zwei Lesedurchgänge derselben Zeile unterscheiden sich oft genau darin.
        String(TextFold.fold(s).filter { $0.isLetter || $0.isNumber }).replacingOccurrences(of: "rn", with: "m")
    }
}

/// Kleine Bilder der ersten Seite einer abgelegten PDF (nur auf dem Gerät erzeugt, im Speicher zwischengelagert).
enum PageThumbs {
    private static let cache = NSCache<NSString, UIImage>()

    static func clear() { cache.removeAllObjects() }

    /// `isCard`: Liegt auf dem Bogen nur eine Karte, dann die Karte ohne das Weiß darum.
    static func page(for source: PaperSource, pixels: CGFloat, isCard: Bool = false) async -> UIImage? {
        let key = "\(source.key)|\(Int(pixels))\(isCard ? "|karte" : "")" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let made = await Task.detached(priority: .utility) { () -> UIImage? in
            guard let page = source.document?.page(at: 0) else { return nil }
            let whole = PDFMaker.image(of: page, width: pixels)
            return isCard ? PaperHead.card(on: whole) ?? whole : whole
        }.value
        // Noch nicht Abgelegtes bleibt nicht im Zwischenspeicher.
        if let made, case .file = source { cache.setObject(made, forKey: key) }
        return made
    }

    /// Bild einer Mappe: das Merkmal des Papiers (`PaperFeature`), sonst der Kopf der ersten Seite (`PaperHead`).
    static func head(for url: URL) async -> UIImage? {
        let key = "\(url.lastPathComponent)|kopf" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let made = await Task.detached(priority: .utility) { () -> UIImage? in
            guard let page = PDFDocument(url: url)?.page(at: 0) else { return nil }
            let whole = PDFMaker.image(of: page, width: 1190)
            return PaperFeature.cut(whole) ?? PaperHead.cut(whole)
        }.value
        if let made { cache.setObject(made, forKey: key) }
        return made
    }

    /// Letzter Ausschnitt in Arbeit. Einer nach dem anderen: Jeder zeichnet und liest eine ganze Seite, alle zugleich brauchten zu viel
    /// Speicher.
    @MainActor private static var spotInWork: Task<UIImage?, Never>?

    /// Vorschau einer Frist. Die Fundstellen werden nacheinander gesucht, die letzte Zeile wartet am längsten: Bis dahin steht dort schon das
    /// Bild des Papiers statt eines leeren Blatts. `show` bekommt das Bild und ob es schon die Fundstelle ist.
    @MainActor
    static func preview(for url: URL, quote: String, page: Int, isDark: Bool, isEmpty: Bool, show: (UIImage, Bool) -> Void) async {
        let isKnown = cache.object(forKey: spotKey(url, quote, page, isDark)) != nil
        if isEmpty, !isKnown, let whole = await head(for: url), !Task.isCancelled { show(whole, false) }
        if let place = await spot(for: url, quote: quote, page: page, isDark: isDark), !Task.isCancelled { show(place, true) }
    }

    private static func spotKey(_ url: URL, _ quote: String, _ page: Int, _ isDark: Bool) -> NSString {
        "\(url.lastPathComponent)|\(page)|\(quote)|stelle\(isDark ? "|dunkel" : "")" as NSString
    }

    /// Ausschnitt um die Fundstelle (`PaperSpot`); ist sie im Bild nicht zu finden, der Kopf der Seite.
    @MainActor
    static func spot(for url: URL, quote: String, page: Int, isDark: Bool) async -> UIImage? {
        let key = spotKey(url, quote, page, isDark)
        if let hit = cache.object(forKey: key) { return hit }
        let before = spotInWork
        let work = Task { () -> UIImage? in
            _ = await before?.value
            guard let found = await QuoteLocator.find(.file(url), quote: quote, page: page) else { return await head(for: url) }
            let cut = await Task.detached(priority: .utility) { PaperSpot.cut(found, isDark: isDark) }.value
            if let cut { return cut }
            return await head(for: url)
        }
        spotInWork = work
        let made = await work.value
        if let made { cache.setObject(made, forKey: key) }
        return made
    }
}

/// Aufbau der kleinen Vorschau einer Fundstelle („Fristen“): ein Streifen der ganzen Seitenbreite, der sich an der Fundstelle öffnet; sie
/// selbst steht vergrößert in der Klammer. Neben ihr wird so nie etwas abgeschnitten. `from`, `to` in Papierpunkten, alles andere in
/// Bildpunkten der Vorschau. Nur Zahlen, damit es sich prüfen lässt.
struct SpotLayout: Equatable {
    static let size = CGSize(width: 480, height: 264)
    static let unit = size.width / SheetGeometry.width
    /// Rand der Klammer zur Kante der Vorschau und der Zeile zur Klammer.
    static let side: CGFloat = 8, pad: CGFloat = 24
    /// Längere Zeilen (Papierpunkte) wären ganz nicht mehr zu lesen; dann zählt ihr Ende, denn dort steht das Datum.
    static let longest: CGFloat = 370

    let from: CGFloat
    let to: CGFloat
    let upper: CGFloat
    let lower: CGFloat
    let lens: CGRect
    let line: CGRect
    /// So viel der Zeile ist zu sehen, vom Ende her (1 = ganz).
    let share: CGFloat
    /// Kurze Angabe: Die Klammer liegt an ihrer Stelle auf dem durchgehenden Papier, daneben bleibt es frei (etwa das Passfoto).
    var isFloating = false
    /// So viel der Seitenbreite ist zu sehen, ab `left`.
    var left: CGFloat = 0
    var wide: CGFloat = SheetGeometry.width
    /// Kürzere Fundstellen stehen in einer schwebenden Klammer.
    static let short: CGFloat = 170

    /// `near`: leere Zeilen nur in den Spalten der Fundstelle. Neben einem Passfoto ist sonst keine Zeile der Seite leer.
    /// `card`: Lage der Karte auf dem Bogen, wenn das Papier eine ist.
    static func make(_ sheet: SheetGeometry, near: [Bool], pixels: CGSize, rows: Int, card: CGRect? = nil) -> SpotLayout {
        if sheet.line.width <= short { return floating(sheet, near: near, pixels: pixels, card: card) }
        let count = CGFloat(max(rows, 1))
        let row = sheet.line.height / count
        let ending = min(longest, max(190, row * 12))
        let shown = sheet.line.width <= longest ? sheet.line.width : ending
        let share = min(1, shown / max(sheet.line.width, 1))
        let aspect = pixels.height / max(pixels.width * share, 1)
        let room = size.width - 2 * (side + pad)
        let tallest = min(count * 56, 130)
        let width = min(room, tallest / max(aspect, 0.001))
        let height = width * aspect
        let lensHeight = height + 28, air: CGFloat = 6
        let free = max(0, size.height - lensHeight - 2 * air)

        // Oben und unten gleich viel Papier; steht die Stelle am Ende der Seite, oben mehr.
        let rest = (sheet.height - sheet.cutBottom) * unit
        let above = max(free / 2, free - rest)
        let start = max(0, sheet.cutTop - above / unit)
        let from = start > 0 ? edge(start, sheet.cutTop, [sheet.blank, near]) : 0
        let upper = (sheet.cutTop - from) * unit
        let end = min(sheet.height, sheet.cutBottom + max(0, free - upper) / unit)
        let to = end < sheet.height ? edge(end, sheet.cutBottom, [sheet.blank, near]) : end
        let lens = CGRect(x: side, y: upper + air, width: size.width - 2 * side, height: lensHeight)
        let line = CGRect(x: lens.midX - width / 2, y: lens.midY - height / 2, width: width, height: height)
        return SpotLayout(from: from, to: to, upper: upper, lower: (to - sheet.cutBottom) * unit, lens: lens, line: line, share: share)
    }

    /// Kurze Angabe (Ausweis, Fahrzeugschein): ein näherer Ausschnitt, damit Foto und Name daneben ganz zu sehen sind. Die Klammer liegt eng
    /// um die Fundstelle und wächst nur dorthin, wo das Papier leer ist: nach rechts und nach unten. Auf Karten bleibt der weiße Bogen draußen.
    private static func floating(_ sheet: SheetGeometry, near: [Bool], pixels: CGSize, card: CGRect?) -> SpotLayout {
        let wide: CGFloat = 380, scale = size.width / wide, tall = size.height / scale
        let line = sheet.line, below: CGFloat = 28, air: CGFloat = 6
        let paper = card?.insetBy(dx: 7, dy: 7) ?? CGRect(x: 0, y: 0, width: SheetGeometry.width, height: sheet.height)

        // Links neben der Fundstelle bleibt Platz für das Foto; rechts muss sie ganz hineinpassen.
        let wished = max(line.minX - 196, line.maxX - 346)
        let left = min(max(wished, paper.minX), max(paper.minX, paper.maxX - wide))
        let last = max(paper.minY, paper.maxY - tall)
        let start = min(max(line.maxY + below - tall, paper.minY), last)
        let from = settled(start, tall, low: paper.minY, high: last, reach: card == nil ? 14 : 5, height: sheet.height, [sheet.blank, near])

        let width = (line.width + 8) * scale
        let height = width * pixels.height / max(pixels.width, 1)
        let x = max(side, (line.minX - 4 - left) * scale - 16)
        let y = max(air, (line.minY - 2 - from) * scale - 8)
        // Bis zur nächsten Zeile darunter.
        let next = near.indices.contains(Int(line.maxY) + 3) ? near[(Int(line.maxY) + 3)...].firstIndex(of: false) : nil
        let free = min(below, next.map { CGFloat($0) - line.maxY } ?? below)
        let floor = min((line.maxY + free - from) * scale - air, size.height - air)
        let taller = (floor - y - 16) / max(height, 1)
        let wider = (size.width - side - x - 44) / max(width, 1)
        let grown = min(1.6, max(1, min(taller, wider)))
        let box = CGSize(width: width * grown + 44, height: height * grown + 16)
        let lensX = max(side, min(x, size.width - side - box.width))
        let lensY = max(air, min(y, size.height - air - box.height))
        let lens = CGRect(x: lensX, y: lensY, width: box.width, height: box.height)
        return SpotLayout(from: from, to: from + tall, upper: lens.minY - air, lower: size.height - lens.maxY - air, lens: lens,
                          line: lens.insetBy(dx: 22, dy: 8), share: 1, isFloating: true, left: left, wide: wide)
    }

    /// Anfang eines Ausschnitts fester Höhe nahe `start`, bei dem möglichst oben und unten keine Schrift angeschnitten ist.
    private static func settled(_ start: CGFloat, _ tall: CGFloat, low: CGFloat, high: CGFloat, reach: Int, height: CGFloat,
                                _ maps: [[Bool]]) -> CGFloat {
        func isClean(_ y: CGFloat) -> Bool {
            if y <= 0 || y >= height { return true }
            let row = Int(y)
            return maps.contains { $0.indices.contains(row) && $0[row] }
        }
        var best = start, most = -1
        for step in 0...reach {
            for y in [start + CGFloat(step), start - CGFloat(step)] where y >= low && y <= high {
                let clean = (isClean(y) ? 1 : 0) + (isClean(y + tall) ? 1 : 0)
                if clean > most {
                    most = clean
                    best = y
                }
            }
        }
        return best
    }

    /// Nächste leere Zeile von `limit` in Richtung der Fundstelle, höchstens 40 Punkte weit: So geht kein Rand durch Schrift.
    private static func edge(_ limit: CGFloat, _ stop: CGFloat, _ maps: [[Bool]]) -> CGFloat {
        let step = stop >= limit ? 1 : -1
        let start = Int(step > 0 ? limit.rounded(.up) : limit.rounded(.down))
        for blank in maps {
            for i in 0...40 {
                let row = start + i * step
                guard (CGFloat(row) - stop) * CGFloat(step) <= 0 else { break }
                if blank.indices.contains(row), blank[row] { return CGFloat(row) }
            }
        }
        return limit
    }
}

/// Zeichnet die kleine Vorschau einer Fundstelle (`SpotLayout`). Im Dunkeln ist der Streifen dunkelviolett mit heller Schrift, wie überall.
enum PaperSpot {
    static func layout(_ found: QuoteLocator.Found) -> SpotLayout? {
        guard let page = found.page.cgImage, let text = found.line.cgImage else { return nil }
        let pixels = CGSize(width: text.width, height: text.height)
        return SpotLayout.make(found.sheet, near: near(page, found.sheet), pixels: pixels, rows: found.rows, card: PaperHead.cardArea(page))
    }

    static func cut(_ found: QuoteLocator.Found, isDark: Bool = false) -> UIImage? {
        guard let page = found.page.cgImage, let text = found.line.cgImage, let layout = layout(found) else { return nil }
        let sheet = found.sheet
        let size = SpotLayout.size
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            func paper(_ from: CGFloat, _ to: CGFloat, _ top: CGFloat, _ height: CGFloat) {
                PaperHead.draw(page, x: layout.left, width: layout.wide, from: from, to: to,
                               in: CGRect(x: 0, y: top, width: size.width, height: height))
            }
            let under = size.height - layout.lower
            let foot = layout.lens.maxY + 6
            if layout.isFloating {
                paper(layout.from, layout.to, 0, size.height)
            } else {
                paper(layout.from, sheet.cutTop, 0, layout.upper)
                // In der Lücke und unter dem letzten Schnitt läuft das Papier in seiner Farbe weiter.
                paper(sheet.cutTop, sheet.cutTop + 1, layout.upper, foot - layout.upper)
                paper(sheet.cutBottom, layout.to, foot, layout.lower)
                if under > foot + 0.5 { paper(max(0, layout.to - 1), layout.to, foot + layout.lower, under - foot) }
            }
            if isDark {
                // Papier im Dunkeln etwas gedämpft wie auf den anderen Seiten, die Klammer nicht.
                UIColor.black.withAlphaComponent(0.07).setFill()
                UIRectFillUsingBlendMode(CGRect(origin: .zero, size: size), .normal)
            }
            strip(found, text, layout, isDark, ctx.cgContext)
        }
    }

    private static func strip(_ found: QuoteLocator.Found, _ text: CGImage, _ layout: SpotLayout, _ isDark: Bool, _ cg: CGContext) {
        let light = UIColor(red: 247 / 255, green: 240 / 255, blue: 252 / 255, alpha: 1)
        let dark = UIColor(red: 42 / 255, green: 28 / 255, blue: 56 / 255, alpha: 1)
        let ground = isDark ? dark : light
        ground.setFill()
        UIBezierPath(roundedRect: layout.lens, cornerRadius: 10).fill()
        let wide = CGFloat(text.width), start = wide * (1 - layout.share)
        let area = CGRect(x: start, y: 0, width: wide - start, height: CGFloat(text.height)).integral
        guard let part = text.cropping(to: area) else { return }
        let picture = UIImage(cgImage: part)
        if isDark {
            let shown = found.isLight ? inverted(picture) : picture
            shown.draw(in: layout.line, blendMode: .screen, alpha: 1)
        } else {
            picture.draw(in: layout.line, blendMode: .multiply, alpha: 1)
        }
        cg.setBlendMode(.normal)
        bracket(layout.lens, leading: false, isDark, in: cg)
        guard layout.share < 1 else {
            bracket(layout.lens, leading: true, isDark, in: cg)
            return
        }
        // Passt nur das Ende hinein, läuft die Zeile links weich aus, statt mitten im Buchstaben abzubrechen.
        let colors = [ground.cgColor, ground.withAlphaComponent(0).cgColor] as CFArray
        guard let fade = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) else { return }
        cg.saveGState()
        cg.clip(to: layout.line)
        cg.drawLinearGradient(fade, start: CGPoint(x: layout.line.minX, y: 0), end: CGPoint(x: layout.line.minX + 90, y: 0), options: [])
        cg.restoreGState()
    }

    /// Helle Schrift auf Schwarz, ohne Farbe: Auf Dunkelviolett gelegt bleibt nur die Schrift stehen.
    private static func inverted(_ image: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let area = CGRect(origin: .zero, size: image.size)
        return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: area)
            UIColor.white.setFill()
            UIRectFillUsingBlendMode(area, .difference)
            UIColor.gray.setFill()
            UIRectFillUsingBlendMode(area, .saturation)
        }
    }

    /// Leere Zeilen in den Spalten der Fundstelle, je Papierpunkt.
    private static func near(_ page: CGImage, _ sheet: SheetGeometry) -> [Bool] {
        let unit = CGFloat(page.width) / SheetGeometry.width
        let span = CGRect(x: (sheet.line.minX - 8) * unit, y: 0, width: (sheet.line.width + 16) * unit, height: CGFloat(page.height))
        let whole = CGRect(x: 0, y: 0, width: page.width, height: page.height)
        guard let part = page.cropping(to: span.integral.intersection(whole)) else { return [] }
        let fine = QuoteLocator.blankRows(UIImage(cgImage: part))
        let points = Int(sheet.height)
        guard !fine.isEmpty, points > 0 else { return [] }
        let step = Double(fine.count) / Double(points)
        return (0..<points).map { y in
            let from = min(Int(Double(y) * step), fine.count - 1)
            let to = min(max(from + 1, Int((Double(y + 1) * step).rounded(.up))), fine.count)
            return fine[from..<to].allSatisfy { $0 }
        }
    }

    /// Eine Seite der Klammer, wie `BracketShape` auf den großen Ausschnitten.
    private static func bracket(_ box: CGRect, leading: Bool, _ isDark: Bool, in cg: CGContext) {
        let edge = leading ? box.minX : box.maxX
        let arm: CGFloat = leading ? 26 : -26, bend: CGFloat = leading ? 10 : -10
        let path = CGMutablePath()
        path.move(to: CGPoint(x: edge + arm, y: box.minY))
        path.addLine(to: CGPoint(x: edge + bend, y: box.minY))
        path.addQuadCurve(to: CGPoint(x: edge, y: box.minY + 10), control: CGPoint(x: edge, y: box.minY))
        path.addLine(to: CGPoint(x: edge, y: box.maxY - 10))
        path.addQuadCurve(to: CGPoint(x: edge + bend, y: box.maxY), control: CGPoint(x: edge, y: box.maxY))
        path.addLine(to: CGPoint(x: edge + arm, y: box.maxY))
        // Dieselben Werte wie `Palette.mark`.
        let light = UIColor(red: 154 / 255, green: 59 / 255, blue: 217 / 255, alpha: 1)
        let dark = UIColor(red: 197 / 255, green: 139 / 255, blue: 242 / 255, alpha: 1)
        cg.setStrokeColor((isDark ? dark : light).cgColor)
        cg.setLineWidth(9)
        cg.addPath(path)
        cg.strokePath()
    }
}

/// Kopf eines Papiers als Bild einer Mappe, wenn `PaperFeature` nichts Deutliches findet. Eine Regel für jedes Papier: derselbe
/// Maßstab (fast die ganze Seitenbreite), oben beginnt der Ausschnitt am Kopf des Papiers mit demselben Abstand wie links. So sind Absender, Anschrift und Farbe zu erkennen, bei Karten Titel und Foto.
enum PaperHead {
    /// Höhe zu Breite der Vorschau.
    static let ratio: CGFloat = 0.55
    /// Bildpunkte der Vorschau.
    static let size = CGSize(width: 560, height: 308)
    /// So viel der Seitenbreite ist immer zu sehen; der leere Rand links und rechts fällt weg.
    static let share: CGFloat = 0.92

    struct Gray {
        let values: [UInt8]
        let cols: Int
        let rows: Int
    }

    /// Helligkeit der Seite, höchstens 595 Bildpunkte breit.
    static func measured(_ cg: CGImage) -> Gray? {
        guard cg.width > 0, cg.height > 0 else { return nil }
        let cols = min(cg.width, 595)
        let rows = max(1, Int((CGFloat(cg.height) * CGFloat(cols) / CGFloat(cg.width)).rounded()))
        var values = [UInt8](repeating: 255, count: cols * rows)
        let drawn: Bool = values.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: cols, height: rows, bitsPerComponent: 8, bytesPerRow: cols,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            ctx.interpolationQuality = .high
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cols, height: rows))
            return true
        }
        return drawn ? Gray(values: values, cols: cols, rows: rows) : nil
    }

    static func cut(_ page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, let gray = measured(cg) else { return nil }
        let area = crop(gray.values, cols: gray.cols, rows: gray.rows)
        guard area.width > 0 else { return nil }
        // Unten endet der Ausschnitt zwischen zwei Zeilen; darunter läuft das Papier leer weiter.
        let end = lastGap(gray.values, cols: gray.cols, above: Int(area.maxY)) ?? area.maxY
        let unit = SheetGeometry.width / CGFloat(gray.cols), scale = size.height / area.height
        let x = area.minX * unit, wide = area.width * unit
        let filled = (end - area.minY) * scale
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            draw(cg, x: x, width: wide, from: area.minY * unit, to: end * unit, in: CGRect(x: 0, y: 0, width: size.width, height: filled))
            guard filled < size.height - 0.5 else { return }
            let rest = CGRect(x: 0, y: filled, width: size.width, height: size.height - filled)
            draw(cg, x: x, width: wide, from: max(0, end * unit - 1), to: end * unit, in: rest)
        }
    }

    /// Ein Stück der Seite (Papierpunkte) in ein Feld gezeichnet.
    static func draw(_ page: CGImage, x: CGFloat, width: CGFloat, from: CGFloat, to: CGFloat, in target: CGRect) {
        guard to > from, target.height > 0 else { return }
        let unit = CGFloat(page.width) / SheetGeometry.width
        let whole = CGRect(x: 0, y: 0, width: page.width, height: page.height)
        let pixels = CGRect(x: x * unit, y: from * unit, width: width * unit, height: (to - from) * unit).integral.intersection(whole)
        guard !pixels.isEmpty, let part = page.cropping(to: pixels) else { return }
        UIImage(cgImage: part).draw(in: target)
    }

    /// Ausschnitt in Bildpunkten von `gray` (Helligkeit, Zeile für Zeile von oben), immer gleich groß, im Verhältnis `ratio` und ganz auf
    /// der Seite.
    static func crop(_ gray: [UInt8], cols: Int, rows: Int) -> CGRect {
        guard cols > 0, rows > 0, gray.count >= cols * rows else { return .zero }
        let height = CGFloat(rows), point = CGFloat(cols) / SheetGeometry.width
        let wide = min(CGFloat(cols) * share, height / ratio), high = wide * ratio
        let x = (CGFloat(cols) - wide) / 2
        guard let ink = box(gray, cols: cols, rows: 0..<rows, darkerThan: 252) else { return CGRect(x: x, y: 0, width: wide, height: high) }
        let margin = min(max(ink.minX - x, 8 * point), 30 * point)
        return CGRect(x: x, y: min(max(0, ink.minY - margin), height - high), width: wide, height: high)
    }

    /// Letzte einfarbige Zeile kurz über `bottom`; `nil`, wenn dort keine ist (Foto auf einer Karte).
    private static func lastGap(_ gray: [UInt8], cols: Int, above bottom: Int) -> CGFloat? {
        for y in stride(from: bottom - 1, through: max(0, bottom - 24), by: -1) where (y + 1) * cols <= gray.count {
            let line = gray[(y * cols)..<((y + 1) * cols)]
            guard let low = line.min(), let high = line.max() else { continue }
            if high - low < 16 { return CGFloat(y) }
        }
        return nil
    }

    /// Nur die Karte, ohne den leeren Bogen darum (`PDFMaker.pdf` setzt jeden Scan auf A4); `nil` bei allem, was keine Karte ist.
    static func card(on page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, let gray = measured(cg), let found = card(gray.values, cols: gray.cols, rows: gray.rows) else { return nil }
        let unit = CGFloat(cg.width) / CGFloat(gray.cols)
        // Schatten und schiefe Kante bleiben draußen.
        let inner = found.insetBy(dx: found.width * 0.012, dy: found.width * 0.012)
        let pixels = CGRect(x: inner.minX * unit, y: inner.minY * unit, width: inner.width * unit, height: inner.height * unit).integral
        guard let part = cg.cropping(to: pixels) else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        // Neu zeichnen, damit nicht die ganze Seite im Speicher bleibt.
        return UIGraphicsImageRenderer(size: pixels.size, format: format).image { _ in
            UIImage(cgImage: part).draw(in: CGRect(origin: .zero, size: pixels.size))
        }
    }

    /// Lage der Karte auf dem Bogen in Papierpunkten; `nil` bei allem, was keine Karte ist.
    static func cardArea(_ page: CGImage) -> CGRect? {
        guard let gray = measured(page), let found = card(gray.values, cols: gray.cols, rows: gray.rows) else { return nil }
        let unit = SheetGeometry.width / CGFloat(gray.cols)
        return CGRect(x: found.minX * unit, y: found.minY * unit, width: found.width * unit, height: found.height * unit)
    }

    /// Karte: eine breite farbige Fläche in der Mitte des Bogens, oben und unten rein weiß. Ein kurzer Brief ist keine, dort ist das meiste
    /// weiß.
    static func card(_ gray: [UInt8], cols: Int, rows: Int) -> CGRect? {
        let height = CGFloat(rows), width = CGFloat(cols)
        guard cols > 0, rows > 0, gray.count >= cols * rows else { return nil }
        guard let found = box(gray, cols: cols, rows: 0..<rows, darkerThan: 252), found.width > width * 0.75, found.height < height * 0.62,
              found.minY > height * 0.1, found.maxY < height * 0.9 else { return nil }
        var filled = 0
        for y in Int(found.minY)..<Int(found.maxY) {
            for x in Int(found.minX)..<Int(found.maxX) where gray[y * cols + x] < 252 { filled += 1 }
        }
        return CGFloat(filled) > found.width * found.height * 0.6 ? found : nil
    }

    /// Kasten um alles, was dunkler ist als `limit`; einzelne Staubkörner zählen nicht.
    private static func box(_ gray: [UInt8], cols: Int, rows: Range<Int>, darkerThan limit: UInt8) -> CGRect? {
        var perColumn = [Int](repeating: 0, count: cols)
        var top: Int?, bottom = 0
        for y in rows {
            var count = 0
            for x in 0..<cols where gray[y * cols + x] < limit {
                count += 1
                perColumn[x] += 1
            }
            if count > 1 {
                if top == nil { top = y }
                bottom = y
            }
        }
        guard let top, let left = perColumn.firstIndex(where: { $0 > 1 }), let right = perColumn.lastIndex(where: { $0 > 1 }) else { return nil }
        return CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
    }
}
