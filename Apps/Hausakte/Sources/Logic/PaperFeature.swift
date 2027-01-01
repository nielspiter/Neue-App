import UIKit

/// Das eine Merkmal, an dem man ein Papier auch klein erkennt: auf einer Karte das Passfoto mit den Angaben daneben, auf einem Brief das
/// farbige Firmenzeichen im Kopf. Gemessen wird nur am Bild, auf dem Gerät. Findet sich nichts Deutliches, etwa nur ein schwarzer Titel, bleibt
/// der ganze Kopf (`PaperHead.cut`): Ein Titel allein auf grauer Fläche sieht nach Platzhalter aus.
enum PaperFeature {
    /// Zusammenhängende Farbe, die sich vom Grund ihrer Zeilen abhebt (Papierpunkte, Grenzen eingeschlossen).
    private struct Blob {
        var left: Int, top: Int, right: Int, bottom: Int
        var ink: Int
        /// Gehört zu diesem anderen Fleck (nach dem Zusammenwachsen).
        var parent: Int

        var width: Int { right - left + 1 }
        var height: Int { bottom - top + 1 }
    }

    private struct Run {
        var from: Int, to: Int
        var ink = 1
        var blob = 0
    }

    /// Bis zu dieser Lücke gehören Buchstaben, Wörter und das Zeichen davor zusammen.
    private static let joint = 18
    /// So weit muss sich etwas vom Grund seiner Zeile abheben.
    private static let contrast = 40

    static func cut(_ page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, let gray = PaperHead.measured(cg) else { return nil }
        if let card = PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows) {
            guard let photo = Self.photo(gray.values, cols: gray.cols, card: card) else { return nil }
            return window(cg, cols: gray.cols, photo: photo, card: card)
        }
        guard let title = Self.title(gray.values, cols: gray.cols, rows: gray.rows) else { return nil }
        return sign(cg, cols: gray.cols, title: title)
    }

    // MARK: Finden

    /// Größte Schrift oder Zeichen im Kopf eines Blatts, mit den Punkten über „Ü“ und „i“.
    static func title(_ gray: [UInt8], cols: Int, rows: Int) -> CGRect? {
        guard cols > 0, gray.count >= cols * rows else { return nil }
        let end = Int(Double(rows) * 0.32)
        guard end > 8 else { return nil }
        let all = blobs(gray, cols: cols, rows: 4..<end)
        let candidates = all.filter { blob in
            // Was am Blattrand hängt, ist Schmuck; was sehr hoch ist, ein Foto.
            guard blob.left > 3, blob.right < cols - 4 else { return false }
            guard (11...110).contains(blob.height), blob.width >= 30 else { return false }
            return Double(blob.width) >= Double(blob.height) * 1.2
        }
        guard var best = candidates.max(by: { $0.height < $1.height }) else { return nil }
        let reach = max(3, best.height * 3 / 10), small = best.height * 45 / 100
        for blob in all where blob.height <= small {
            let isAbove = blob.bottom < best.top && best.top - blob.bottom <= reach
            guard isAbove, blob.left >= best.left - 2, blob.right <= best.right + 2 else { continue }
            best.top = min(best.top, blob.top)
        }
        return CGRect(x: best.left, y: best.top, width: best.width, height: best.height)
    }

    /// Das Passfoto: eine gefüllte hohe Fläche in der linken Hälfte der Karte.
    static func photo(_ gray: [UInt8], cols: Int, card: CGRect) -> CGRect? {
        let first = Int(card.minY) + 8, last = Int(card.maxY) - 8
        guard cols > 0, last > first, gray.count >= last * cols else { return nil }
        let found = blobs(gray, cols: cols, rows: first..<last).filter { blob in
            guard CGFloat(blob.left) > card.minX + 8, CGFloat(blob.right) < card.minX + card.width * 0.6 else { return false }
            guard blob.height >= 90, blob.width >= 60, blob.height > blob.width else { return false }
            // Ein leerer Rahmen ist kein Foto.
            return Double(blob.ink) > Double(blob.width * blob.height) * 0.5
        }
        guard let best = found.max(by: { $0.height < $1.height }) else { return nil }
        return CGRect(x: best.left, y: best.top, width: best.width, height: best.height)
    }

    /// Aufschrift einer Karte über dem Passfoto („REISEPASS“): die linke breite Zeile. Ein Zusatz rechts daneben zählt nicht.
    static func heading(_ gray: [UInt8], cols: Int, card: CGRect, photo: CGRect) -> CGRect? {
        let first = Int(card.minY) + 8, last = Int(photo.minY) - 4
        guard cols > 0, last > first + 8, gray.count >= last * cols else { return nil }
        let found = blobs(gray, cols: cols, rows: first..<last).filter { blob in
            guard CGFloat(blob.left) > card.minX + 8, CGFloat(blob.right) < card.maxX - 8 else { return false }
            return (9...60).contains(blob.height) && blob.width >= 50 && blob.width > blob.height * 2
        }
        guard let best = found.min(by: { $0.left < $1.left }) else { return nil }
        return CGRect(x: best.left, y: best.top, width: best.width, height: best.height)
    }

    /// Alle Flecken dieser Zeilen. Der Grund ist je Zeile ihr mittlerer Wert, so zählt auch helle Schrift auf dunklem Band.
    private static func blobs(_ gray: [UInt8], cols: Int, rows: Range<Int>) -> [Blob] {
        var out: [Blob] = []
        var before: [Run] = []
        func root(_ index: Int) -> Int {
            var at = index
            while out[at].parent != at { at = out[at].parent }
            return at
        }
        for y in rows {
            var now = runs(gray, cols: cols, row: y)
            for i in now.indices {
                let run = now[i]
                var hits: [Int] = []
                for old in before where old.from <= run.to && old.to >= run.from {
                    let index = root(old.blob)
                    if !hits.contains(index) { hits.append(index) }
                }
                guard let keep = hits.first else {
                    now[i].blob = out.count
                    out.append(Blob(left: run.from, top: y, right: run.to, bottom: y, ink: run.ink, parent: out.count))
                    continue
                }
                for other in hits.dropFirst() {
                    let joined = out[other]
                    out[other].parent = keep
                    out[keep].left = min(out[keep].left, joined.left)
                    out[keep].top = min(out[keep].top, joined.top)
                    out[keep].right = max(out[keep].right, joined.right)
                    out[keep].ink += joined.ink
                }
                out[keep].left = min(out[keep].left, run.from)
                out[keep].right = max(out[keep].right, run.to)
                out[keep].bottom = y
                out[keep].ink += run.ink
                now[i].blob = keep
            }
            before = now
        }
        return out.enumerated().filter { $0.element.parent == $0.offset }.map(\.element)
    }

    private static func runs(_ gray: [UInt8], cols: Int, row: Int) -> [Run] {
        let line = Array(gray[(row * cols)..<((row + 1) * cols)])
        let ground = Int(line.sorted()[cols / 2])
        var out: [Run] = []
        for x in 0..<cols where abs(Int(line[x]) - ground) > contrast {
            if let last = out.last, x - last.to <= joint {
                out[out.count - 1].to = x
                out[out.count - 1].ink += 1
            } else {
                out.append(Run(from: x, to: x))
            }
        }
        return out
    }

    // MARK: Zeichnen

    /// Das ganze Foto und rechts daneben die Angaben, so groß es geht.
    private static func window(_ page: CGImage, cols: Int, photo: CGRect, card: CGRect) -> UIImage? {
        let height = photo.height + 8
        let width = height / PaperHead.ratio
        let left = max(card.minX + 7, photo.minX - 14)
        guard left + width <= card.maxX else { return nil }
        let unit = SheetGeometry.width / CGFloat(cols)
        let top = (photo.minY - 4) * unit
        return picture(.white) { size in
            PaperHead.draw(page, x: left * unit, width: width * unit, from: top, to: top + height * unit, in: CGRect(origin: .zero, size: size))
        }
    }

    /// Zeichen oder Titel groß auf der Farbe des Papiers. Was sonst im Kopf steht, wäre so klein nicht zu lesen und bleibt weg.
    private static func sign(_ page: CGImage, cols: Int, title: CGRect) -> UIImage? {
        let unit = SheetGeometry.width / CGFloat(cols), pixel = CGFloat(page.width) / CGFloat(cols)
        let area = title.insetBy(dx: -4, dy: -4)
        let strip = CGRect(x: area.minX * pixel, y: area.minY * pixel, width: area.width * pixel, height: 3 * pixel).integral
        let whole = CGRect(x: 0, y: 0, width: page.width, height: page.height)
        guard let edge = page.cropping(to: strip.intersection(whole)),
              let tone = QuoteLocator.ground(of: UIImage(cgImage: edge)), tone.count == 3 else { return nil }
        let mark = CGRect(x: area.minX * pixel, y: area.minY * pixel, width: area.width * pixel, height: area.height * pixel).integral
        guard let cut = page.cropping(to: mark.intersection(whole)), isColored(cut) else { return nil }
        let ground = UIColor(red: tone[0], green: tone[1], blue: tone[2], alpha: 1)
        let side: CGFloat = 45, tallest: CGFloat = 104
        return picture(ground) { size in
            let scale = min((size.width - 2 * side) / area.width, tallest / area.height)
            let target = CGRect(x: side, y: (size.height - area.height * scale) / 2, width: area.width * scale, height: area.height * scale)
            PaperHead.draw(page, x: area.minX * unit, width: area.width * unit, from: area.minY * unit, to: area.maxY * unit, in: target)
        }
    }

    /// Farbiges Firmenzeichen oder farbiges Band, kein schwarzer Titel auf Weiß.
    static func isColored(_ image: CGImage) -> Bool {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB) else { return false }
        let cols = min(image.width, 200), rows = min(image.height, 60)
        guard cols > 0, rows > 0 else { return false }
        var pixels = [UInt8](repeating: 255, count: cols * rows * 4)
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: cols, height: rows, bitsPerComponent: 8, bytesPerRow: cols * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: cols, height: rows))
            return true
        }
        guard drawn else { return false }
        var colored = 0
        for i in stride(from: 0, to: pixels.count, by: 4) {
            let high = max(pixels[i], pixels[i + 1], pixels[i + 2])
            let low = min(pixels[i], pixels[i + 1], pixels[i + 2])
            if high - low > 50 { colored += 1 }
        }
        return colored * 100 > cols * rows * 6
    }

    private static func picture(_ ground: UIColor, _ content: (CGSize) -> Void) -> UIImage {
        let size = PaperHead.size
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            ground.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            content(size)
        }
    }
}
