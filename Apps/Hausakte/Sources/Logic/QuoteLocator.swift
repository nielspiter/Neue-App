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

        init(page: UIImage, line: UIImage, rows: Int, sheet: SheetGeometry) {
            self.page = page
            self.line = line
            self.rows = rows
            self.sheet = sheet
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

    static func page(for source: PaperSource, pixels: CGFloat) async -> UIImage? {
        let key = "\(source.key)|\(Int(pixels))" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let made = await Task.detached(priority: .utility) { () -> UIImage? in
            guard let page = source.document?.page(at: 0) else { return nil }
            return PDFMaker.image(of: page, width: pixels)
        }.value
        // Noch nicht Abgelegtes bleibt nicht im Zwischenspeicher.
        if let made, case .file = source { cache.setObject(made, forKey: key) }
        return made
    }

    /// Kopf der ersten Seite für die Vorschau (`PaperHead`).
    static func head(for url: URL) async -> UIImage? {
        let key = "\(url.lastPathComponent)|kopf" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let made = await Task.detached(priority: .utility) { () -> UIImage? in
            guard let page = PDFDocument(url: url)?.page(at: 0) else { return nil }
            return PaperHead.cut(PDFMaker.image(of: page, width: 1190))
        }.value
        if let made { cache.setObject(made, forKey: key) }
        return made
    }

    /// Letzter Ausschnitt in Arbeit. Einer nach dem anderen: Jeder zeichnet und liest eine ganze Seite, alle zugleich brauchten zu viel
    /// Speicher.
    @MainActor private static var spotInWork: Task<UIImage?, Never>?

    /// Ausschnitt um die Fundstelle (`PaperSpot`); ist sie im Bild nicht zu finden, der Kopf der Seite.
    @MainActor
    static func spot(for url: URL, quote: String, page: Int) async -> UIImage? {
        let key = "\(url.lastPathComponent)|\(page)|\(quote)|stelle" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let before = spotInWork
        let work = Task { () -> UIImage? in
            _ = await before?.value
            guard let found = await QuoteLocator.find(.file(url), quote: quote, page: page) else { return await head(for: url) }
            return await Task.detached(priority: .utility) { PaperSpot.cut(found) }.value
        }
        spotInWork = work
        let made = await work.value
        if let made { cache.setObject(made, forKey: key) }
        return made
    }
}

/// Ausschnitt einer Seite um die Fundstelle, so groß, dass das Datum auch in der kleinen Vorschau zu lesen ist.
enum PaperSpot {
    /// Platz neben der Zeile für eine Seite der Klammer, als Anteil der Breite: Ihre Arme enden vor dem ersten und nach dem letzten Zeichen.
    private static let airShare: CGFloat = 0.08

    /// In Papierpunkten, im Verhältnis `PaperHead.ratio` und ganz auf der Seite. Passt die Stelle nicht hinein, zählt ihr Ende, denn dort
    /// steht das Datum. Oben und unten liegt der Rand möglichst zwischen zwei Zeilen.
    static func area(_ sheet: SheetGeometry, rows: Int) -> CGRect {
        let line = sheet.line, ratio = PaperHead.ratio
        let most = min(SheetGeometry.width, sheet.height / ratio)
        let row = line.height / CGFloat(max(rows, 1))
        let close = min(max(190, row * 12, line.height * 1.5 / ratio), min(420, most))
        // Die ganze Zeile samt Klammer, solange sie dabei lesbar bleibt.
        let whole = max(line.width + 36, line.width / (1 - 2 * airShare))
        let base = whole <= min(440, most) ? max(close, whole) : close
        func cut(_ wide: CGFloat) -> CGRect {
            let high = wide * ratio
            let x = line.width <= wide * (1 - 2 * airShare) + 0.5 ? line.midX - wide / 2 : line.maxX + wide * airShare - wide
            return CGRect(x: min(max(0, x), SheetGeometry.width - wide), y: min(max(0, line.midY - high / 2), sheet.height - high),
                          width: wide, height: high)
        }
        func isClean(_ area: CGRect) -> Bool {
            [Int(area.minY), Int(area.maxY)].allSatisfy { !sheet.blank.indices.contains($0) || sheet.blank[$0] }
        }
        for step in 0...12 {
            let area = cut(min(base * (1 + 0.04 * CGFloat(step)), most))
            if isClean(area) { return area }
        }
        return cut(base)
    }

    static func cut(_ found: QuoteLocator.Found) -> UIImage? {
        guard let cg = found.page.cgImage else { return nil }
        let area = Self.area(found.sheet, rows: found.rows)
        let unit = CGFloat(cg.width) / SheetGeometry.width
        let pixels = CGRect(x: area.minX * unit, y: area.minY * unit, width: area.width * unit, height: area.height * unit).integral
        guard area.width > 0, let part = cg.cropping(to: pixels) else { return nil }
        let size = CGSize(width: 480, height: (480 * PaperHead.ratio).rounded()), scale = size.width / area.width
        let mark = found.sheet.line.insetBy(dx: -32 / scale, dy: -4).offsetBy(dx: -area.minX, dy: -area.minY)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIImage(cgImage: part).draw(in: CGRect(origin: .zero, size: size))
            ctx.cgContext.setBlendMode(.multiply)
            ctx.cgContext.setFillColor(UIColor(red: 154 / 255, green: 59 / 255, blue: 217 / 255, alpha: 0.1).cgColor)
            let box = CGRect(x: mark.minX * scale, y: mark.minY * scale, width: mark.width * scale, height: mark.height * scale)
            ctx.cgContext.addPath(UIBezierPath(roundedRect: box, cornerRadius: 10).cgPath)
            ctx.cgContext.fillPath()
            ctx.cgContext.setBlendMode(.normal)
            bracket(box, leading: false, in: ctx.cgContext)
            if mark.minX >= 0 { bracket(box, leading: true, in: ctx.cgContext) }
            // Passt nur das Ende hinein, läuft die Zeile links weich aus, statt mitten im Buchstaben abzubrechen.
            guard mark.minX < 0 else { return }
            let fade = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                  colors: [UIColor.white.cgColor, UIColor.white.cgColor, UIColor.white.withAlphaComponent(0).cgColor] as CFArray,
                                  locations: [0, 0.25, 1])
            if let fade {
                ctx.cgContext.drawLinearGradient(fade, start: .zero, end: CGPoint(x: size.width * 0.3, y: 0), options: [])
            }
        }
    }

    /// Eine Seite der Klammer, wie `BracketShape` auf den großen Ausschnitten.
    private static func bracket(_ box: CGRect, leading: Bool, in cg: CGContext) {
        let edge = leading ? box.minX : box.maxX
        let arm: CGFloat = leading ? 26 : -26, bend: CGFloat = leading ? 10 : -10
        let path = CGMutablePath()
        path.move(to: CGPoint(x: edge + arm, y: box.minY))
        path.addLine(to: CGPoint(x: edge + bend, y: box.minY))
        path.addQuadCurve(to: CGPoint(x: edge, y: box.minY + 10), control: CGPoint(x: edge, y: box.minY))
        path.addLine(to: CGPoint(x: edge, y: box.maxY - 10))
        path.addQuadCurve(to: CGPoint(x: edge + bend, y: box.maxY), control: CGPoint(x: edge, y: box.maxY))
        path.addLine(to: CGPoint(x: edge + arm, y: box.maxY))
        cg.setStrokeColor(UIColor(red: 154 / 255, green: 59 / 255, blue: 217 / 255, alpha: 1).cgColor)
        cg.setLineWidth(9)
        cg.addPath(path)
        cg.strokePath()
    }
}

/// Vorschau eines Papiers mit genau einem Merkmal: bei Briefen das größte Wort oben (Absender, Titel) auf der Farbe des Papiers, immer
/// mit demselben Abstand zum Rand; bei Karten die Karte selbst mit dem Foto, ohne den leeren Bogen darum (`PDFMaker.pdf` setzt jeden
/// Scan auf A4). Ist kein Merkmal zu erkennen, der Kopf der Seite.
enum PaperHead {
    /// Höhe zu Breite der Vorschau.
    static let ratio: CGFloat = 0.55
    /// Bildpunkte der Vorschau und fester Abstand des Merkmals links und rechts.
    static let size = CGSize(width: 480, height: 264)
    static let margin: CGFloat = 44
    /// So hoch wird ein kurzes Wort höchstens.
    static let tallest: CGFloat = 62

    static func cut(_ page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, cg.width > 0, cg.height > 0 else { return nil }
        let cols = min(cg.width, 595)
        let rows = max(1, Int((CGFloat(cg.height) * CGFloat(cols) / CGFloat(cg.width)).rounded()))
        var gray = [UInt8](repeating: 255, count: cols * rows)
        let drawn: Bool = gray.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: cols, height: rows, bitsPerComponent: 8, bytesPerRow: cols,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            ctx.interpolationQuality = .high
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cols, height: rows))
            return true
        }
        guard drawn else { return nil }
        let unit = CGFloat(cg.width) / CGFloat(cols)
        if let title = title(gray, cols: cols, rows: rows) {
            let place = CGRect(x: title.minX * unit, y: title.minY * unit, width: title.width * unit, height: title.height * unit)
            if let made = face(cg, title: place) { return made }
        }
        let area = crop(gray, cols: cols, rows: rows)
        let pixels = CGRect(x: area.minX * unit, y: area.minY * unit, width: area.width * unit, height: area.height * unit).integral
        guard let part = cg.cropping(to: pixels) else { return nil }
        // Neu zeichnen, damit nicht die ganze Seite im Speicher bleibt.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            UIImage(cgImage: part).draw(in: CGRect(origin: .zero, size: size))
        }
    }

    /// Das größte Wort oben auf einem Brief; `nil` bei Karten und wenn keines zu erkennen ist.
    static func title(_ gray: [UInt8], cols: Int, rows: Int) -> CGRect? {
        guard cols > 0, rows > 0, gray.count >= cols * rows, card(gray, cols: cols, rows: rows) == nil else { return nil }
        let top = CGRect(x: 0, y: 0, width: CGFloat(cols), height: (CGFloat(rows) * 0.25).rounded(.down))
        return headline(gray, cols: cols, area: top, widest: 1.6)
    }

    /// Wo das Merkmal in der Vorschau steht: links immer derselbe Abstand, senkrecht in der Mitte, nie über den rechten Rand.
    static func place(_ title: CGSize) -> CGRect {
        guard title.width > 0, title.height > 0 else { return .zero }
        let scale = min((size.width - 2 * margin) / title.width, tallest / title.height)
        let wide = title.width * scale, high = title.height * scale
        return CGRect(x: margin, y: (size.height - high) / 2, width: wide, height: high)
    }

    /// Nur das Merkmal, aus dem echten Papier geschnitten, auf der Farbe, die dort das Papier hat.
    private static func face(_ page: CGImage, title: CGRect) -> UIImage? {
        // Etwas mehr als die gemessene Zeile: Unterlängen und Punkte über Umlauten gehören dazu.
        let pad = title.height * 0.4
        let whole = CGRect(x: 0, y: 0, width: page.width, height: page.height)
        let pixels = title.insetBy(dx: -pad, dy: -pad).integral.intersection(whole)
        guard !pixels.isEmpty, let part = page.cropping(to: pixels) else { return nil }
        let picture = UIImage(cgImage: part)
        guard let tone = QuoteLocator.ground(of: picture) else { return nil }
        let ground = UIColor(red: tone[0], green: tone[1], blue: tone[2], alpha: 1)
        let target = place(title.size)
        let scale = target.width / title.width
        let area = CGRect(x: target.minX + (pixels.minX - title.minX) * scale, y: target.minY + (pixels.minY - title.minY) * scale,
                          width: pixels.width * scale, height: pixels.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            ground.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            picture.draw(in: area)
            soften(area, by: pad * scale * 0.35, to: ground, in: ctx.cgContext)
        }
    }

    /// Die Ränder des Ausschnitts gehen in die Papierfarbe über, damit auf fotografierten Seiten keine Kante steht.
    private static func soften(_ area: CGRect, by depth: CGFloat, to ground: UIColor, in cg: CGContext) {
        let colors = [ground.cgColor, ground.withAlphaComponent(0).cgColor] as CFArray
        guard depth > 0, let fade = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors, locations: [0, 1]) else { return }
        func edge(_ from: CGPoint, _ to: CGPoint) { cg.drawLinearGradient(fade, start: from, end: to, options: []) }
        cg.saveGState()
        // Einen Punkt weiter, sonst bleibt am Rand ein Haarstrich stehen.
        cg.clip(to: area.insetBy(dx: -1, dy: -1))
        edge(CGPoint(x: area.minX, y: 0), CGPoint(x: area.minX + depth, y: 0))
        edge(CGPoint(x: area.maxX, y: 0), CGPoint(x: area.maxX - depth, y: 0))
        edge(CGPoint(x: 0, y: area.minY), CGPoint(x: 0, y: area.minY + depth))
        edge(CGPoint(x: 0, y: area.maxY), CGPoint(x: 0, y: area.maxY - depth))
        cg.restoreGState()
    }

    /// Karte: Farbe nur in der Mitte des Bogens, oben und unten rein weiß.
    private static func card(_ gray: [UInt8], cols: Int, rows: Int) -> CGRect? {
        let height = CGFloat(rows)
        guard let found = box(gray, cols: cols, rows: 0..<rows, darkerThan: 252), found.height < height * 0.62,
              found.minY > height * 0.1, found.maxY < height * 0.9 else { return nil }
        return found
    }

    /// Ausschnitt ohne erkennbares Merkmal in Bildpunkten von `gray` (Helligkeit, Zeile für Zeile von oben), immer im Verhältnis `ratio`
    /// und ganz auf der Seite: bei Karten die Karte, sonst ab der ersten Schrift gut die halbe Breite.
    static func crop(_ gray: [UInt8], cols: Int, rows: Int) -> CGRect {
        let width = CGFloat(cols), height = CGFloat(rows)
        func fitted(_ x: CGFloat, _ y: CGFloat, _ wide: CGFloat) -> CGRect {
            let w = min(wide, width, height / ratio), h = w * ratio
            return CGRect(x: min(max(0, x), width - w), y: min(max(0, y), height - h), width: w, height: h)
        }
        guard cols > 0, rows > 0, gray.count >= cols * rows else { return .zero }
        if let card = card(gray, cols: cols, rows: rows) { return fitted(card.minX, card.minY, card.width) }
        guard let ink = box(gray, cols: cols, rows: 0..<max(1, rows * 2 / 5), darkerThan: 150) else { return fitted(0, 0, width) }
        let edge = width * 0.027
        return fitted(ink.minX - edge, ink.minY - edge, width * 0.57)
    }

    /// Ab diesem Sprung zwischen zwei Nachbarpunkten gilt es als Kante einer Schrift, hell auf dunkel ebenso wie dunkel auf hell.
    private static let step = 45

    /// Zusammenhängende Abschnitte von `flags`; Lücken bis `gap` gehören dazu.
    private static func runs(_ flags: [Bool], gap: Int) -> [Range<Int>] {
        var out: [Range<Int>] = []
        for (i, on) in flags.enumerated() where on {
            if let last = out.last, i - last.upperBound <= gap { out[out.count - 1] = last.lowerBound..<(i + 1) } else { out.append(i..<(i + 1)) }
        }
        return out
    }

    /// Die höchste Schriftzeile in `area`. `widest`: so viel breiter als hoch muss sie mindestens sein, damit Zeichen und Zahlen nicht zählen.
    private static func headline(_ gray: [UInt8], cols: Int, area: CGRect, widest: CGFloat) -> CGRect? {
        func isEdge(_ x: Int, _ y: Int) -> Bool {
            x + 1 < cols && abs(Int(gray[y * cols + x + 1]) - Int(gray[y * cols + x])) > step
        }
        // Zeilen in einem Feld und in jeder Zeile die Stücke, zwischen denen eine breite Lücke steht.
        func lines(_ r: CGRect) -> [CGRect] {
            let xs = Int(r.minX)..<Int(r.maxX), ys = Int(r.minY)..<Int(r.maxY)
            let filled = ys.map { y in xs.reduce(0) { $0 + (isEdge($1, y) ? 1 : 0) } >= 3 }
            return runs(filled, gap: 0).filter { $0.count >= 7 }.flatMap { band -> [CGRect] in
                let from = ys.lowerBound + band.lowerBound, to = ys.lowerBound + band.upperBound
                let used = xs.map { x in (from..<to).contains { isEdge(x, $0) } }
                return runs(used, gap: Int(CGFloat(band.count) * 1.2)).map {
                    CGRect(x: xs.lowerBound + $0.lowerBound, y: from, width: $0.count, height: band.count)
                }
            }
        }
        var best: CGRect?
        // Zweimal: Stehen Absender und Anschrift nebeneinander, hat erst jedes Stück für sich seine eigenen Zeilen.
        for line in lines(area).flatMap(lines) {
            guard line.height <= 80, line.width >= line.height * widest, line.height > (best?.height ?? 0) else { continue }
            var edges = 0
            for y in Int(line.minY)..<Int(line.maxY) { for x in Int(line.minX)..<Int(line.maxX) where isEdge(x, y) { edges += 1 } }
            if CGFloat(edges) >= line.width * 1.2 { best = line }
        }
        return best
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
