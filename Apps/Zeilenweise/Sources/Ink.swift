import Accelerate
import SwiftUI
import UIKit

/// Freigestellte Handschrift einer Zeile: nur die Tinte, ohne Papier. Als Vorlagenbild wird sie in der Schriftfarbe der App
/// gezeichnet (hell wie dunkel). Dazu die Lage der Wörter, damit das Leselineal die Druckschrift genau darüber setzen kann.
struct InkLine {
    /// Tinte als Deckkraft (Vorlagenbild), Papier durchsichtig.
    let image: UIImage
    /// Größe in Bildpunkten.
    let width: CGFloat
    let height: CGFloat
    /// Wortgrenzen in Bildpunkten, gemessen auf halber Höhe.
    let words: [InkWord]
    /// Neigung der Schrift: so weit rückt ein Strich je Bildpunkt Höhe nach rechts.
    let slant: CGFloat
    /// Mittellinie der Schrift in Bildpunkten von oben: Höhe am linken Rand und Anstieg je Bildpunkt nach rechts.
    var base: CGFloat
    var rise: CGFloat

    func middle(at x: CGFloat) -> CGFloat { base + rise * x }

    var left: CGFloat { words.first?.start ?? 0 }
    var right: CGFloat { words.last?.end ?? width }
}

struct InkWord: Equatable {
    var start: CGFloat
    var end: CGFloat
    var center: CGFloat { (start + end) / 2 }
}

/// Trennt Tinte von Papier: Der Papierton wird je Stelle geschätzt (hellster Wert der Umgebung), Tinte ist, was deutlich
/// dunkler ist. Feine Linien, Flecken und Schatten des Papiers fallen so weg. Alles läuft auf dem iPhone.
enum InkMask {
    /// Mehr Bildpunkte braucht die Anzeige nicht.
    static let maxWidth = 1400
    /// Mehr als dieser Anteil dunkler Fläche ist keine Schrift auf Papier (sehr dunkles Foto, Umschlag …).
    static let maxCoverage = 0.4

    static func make(from strip: UIImage, text: String) -> InkLine? {
        guard let cg = strip.cgImage, cg.width >= 8, cg.height >= 8 else { return nil }
        let scale = min(1, Double(maxWidth) / Double(cg.width))
        let w = max(8, Int(Double(cg.width) * scale)), h = max(8, Int(Double(cg.height) * scale))
        guard var gray = grayscale(cg, width: w, height: h), let mask = alpha(&gray, width: w, height: h),
              let image = template(mask, width: w, height: h) else { return nil }
        let layout = WordLayout.find(in: mask, width: w, height: h, words: Words.tokens(text))
        var found = layout.words
        // Unlesbares am Zeilenende („[...]“) ist oft nur ein blasser Rest: bis zur letzten Spur von Tinte mitnehmen.
        if let end = Words.tokens(text).last, end.contains("["), !found.isEmpty {
            found[found.count - 1].end = max(found[found.count - 1].end, lastTrace(in: mask, width: w, height: h))
        }
        let line = middleLine(of: mask, width: w, height: h, words: found)
        return InkLine(image: image, width: CGFloat(w), height: CGFloat(h), words: found, slant: layout.slant, base: line.base, rise: line.rise)
    }

    /// Letzte Spalte mit einer zusammenhängenden Spur von Tinte (einzelne Sprenkel zählen nicht).
    private static func lastTrace(in mask: [UInt8], width: Int, height: Int) -> CGFloat {
        let reach = max(4, height / 12)
        var sums = [Int](repeating: 0, count: width)
        for y in height / 5..<height * 4 / 5 { for x in 0..<width { sums[x] += Int(mask[y * width + x]) } }
        var x = width - 1
        while x > reach {
            if sums[(x - reach)...x].reduce(0, +) > 255 * reach { return CGFloat(x) }
            x -= 1
        }
        return 0
    }

    /// Ausgleichsgerade durch die Mitte der Tinte jedes Worts, nach Wortbreite gewichtet. Oberlängen und Unterlängen gleichen
    /// sich über die Zeile aus; bei einem einzelnen Wort gilt kein Anstieg.
    static func middleLine(of mask: [UInt8], width: Int, height: Int, words: [InkWord]) -> (base: CGFloat, rise: CGFloat) {
        var points: [(x: Double, y: Double, weight: Double)] = []
        for word in words {
            let from = max(0, Int(word.start)), to = min(width, Int(word.end))
            guard to - from >= 4 else { continue }
            var rows = [Int](repeating: 0, count: height)
            for y in 0..<height { for x in from..<to { rows[y] += Int(mask[y * width + x]) } }
            let total = rows.reduce(0, +)
            guard total > 0 else { continue }
            var sum = 0
            let y = rows.firstIndex { sum += $0; return 2 * sum >= total } ?? height / 2
            points.append((x: Double(word.center), y: Double(y), weight: Double(to - from)))
        }
        let weight = points.reduce(0) { $0 + $1.weight }
        guard weight > 0 else { return (CGFloat(height) / 2, 0) }
        let mx = points.reduce(0) { $0 + $1.x * $1.weight } / weight, my = points.reduce(0) { $0 + $1.y * $1.weight } / weight
        let spread = points.reduce(0) { $0 + ($1.x - mx) * ($1.x - mx) * $1.weight }
        let slope = points.count < 3 || spread <= 0 ? 0 : points.reduce(0) { $0 + ($1.x - mx) * ($1.y - my) * $1.weight } / spread
        let rise = min(0.05, max(-0.05, slope))
        return (CGFloat(my - rise * mx), CGFloat(rise))
    }

    private static func grayscale(_ image: CGImage, width: Int, height: Int) -> [UInt8]? {
        var pixels = [UInt8](repeating: 255, count: width * height)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .high
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? pixels : nil
    }

    /// Deckkraft der Tinte je Bildpunkt (0 = Papier, 255 = Tinte); `nil`, wenn sich keine Schrift sauber abhebt (dann zeigt die App
    /// den Ausschnitt aus dem Foto).
    static func alpha(_ gray: inout [UInt8], width: Int, height: Int) -> [UInt8]? {
        let radius = max(6, height / 8)
        let kernel = 2 * radius + 1
        var smooth = [UInt8](repeating: 0, count: gray.count)
        var paper = [UInt8](repeating: 0, count: gray.count)
        var paperSmooth = [UInt8](repeating: 0, count: gray.count)
        let edge = vImage_Flags(kvImageEdgeExtend)
        var failed = false
        gray.withUnsafeMutableBytes { g in
            smooth.withUnsafeMutableBytes { s in
                paper.withUnsafeMutableBytes { p in
                    paperSmooth.withUnsafeMutableBytes { q in
                        func buffer(_ raw: UnsafeMutableRawBufferPointer) -> vImage_Buffer {
                            vImage_Buffer(data: raw.baseAddress, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width)
                        }
                        var a = buffer(g), b = buffer(s), c = buffer(p), d = buffer(q)
                        // Kleine Sprenkel glätten, dann den hellsten Wert der Umgebung nehmen und weich verlaufen lassen.
                        failed = vImageBoxConvolve_Planar8(&a, &b, nil, 0, 0, 3, 3, 0, edge) != kvImageNoError
                            || vImageMax_Planar8(&b, &c, nil, 0, 0, vImagePixelCount(kernel), vImagePixelCount(kernel), vImage_Flags(kvImageNoFlags)) != kvImageNoError
                            || vImageBoxConvolve_Planar8(&c, &d, nil, 0, 0, UInt32(kernel), UInt32(kernel), 0, edge) != kvImageNoError
                    }
                }
            }
        }
        guard !failed else { return nil }

        // Abstand zum Papier (0…255).
        for i in 0..<gray.count { gray[i] = UInt8(max(0, 255 - 255 * Int(gray[i]) / max(1, Int(paperSmooth[i])))) }
        guard separate(&gray, width: width, height: height) else { return nil }
        return gray
    }

    /// Macht aus dem Abstand zum Papier die Deckkraft der Tinte. `false`, wenn das Ergebnis schlechter lesbar wäre als das Foto:
    /// zu blass, körniges Papier, Flecken oder Hilfslinien, die genauso kräftig würden wie die Schrift.
    static func separate(_ gray: inout [UInt8], width: Int, height: Int) -> Bool {
        var histogram = [Int](repeating: 0, count: 256)
        for value in gray { histogram[Int(value)] += 1 }
        let strength = Double(percentile(0.985, of: histogram, count: gray.count)) / 255
        // Hebt sich fast nichts ab, ist die Zeile leer oder unlesbar blass.
        guard strength >= 0.06 else { return false }
        // Körnung: Vier von fünf Bildpunkten sind Papier. Kommen sie der Tinte zu nahe, bliebe Grieß statt Schrift.
        guard Double(percentile(0.8, of: histogram, count: gray.count)) / 255 <= 0.33 * strength else { return false }
        let low = 0.26 * strength, high = 0.72 * strength
        var table = [UInt8](repeating: 0, count: 256)
        for value in 0..<256 {
            let t = min(1, max(0, (Double(value) / 255 - low) / (high - low)))
            table[value] = UInt8((t * t * (3 - 2 * t) * 255).rounded())
        }
        var covered = 0
        for i in 0..<gray.count {
            let value = table[Int(gray[i])]
            gray[i] = value
            if value > 127 { covered += 1 }
        }
        guard covered > 0, Double(covered) / Double(gray.count) < maxCoverage else { return false }
        return !hasBlots(gray, width: width, height: height, covered: covered) && !hasRuling(gray, width: width, height: height)
    }

    /// Flecken: Flächen, die viel dicker sind als jeder Federstrich (Ränder von Wasserflecken, Kleckse).
    static func hasBlots(_ mask: [UInt8], width: Int, height: Int, covered: Int) -> Bool {
        let k = max(5, height / 11) | 1
        guard width > k, height > k else { return false }
        // Summen über Spalten von oben, damit jedes Quadrat mit vier Zugriffen geprüft ist.
        var sums = [Int32](repeating: 0, count: (width + 1) * (height + 1))
        for y in 0..<height {
            var row: Int32 = 0
            for x in 0..<width {
                if mask[y * width + x] > 127 { row += 1 }
                sums[(y + 1) * (width + 1) + x + 1] = sums[y * (width + 1) + x + 1] + row
            }
        }
        var thick = 0
        let full = Int32(k * k)
        for y in 0...(height - k) {
            let top = y * (width + 1), bottom = (y + k) * (width + 1)
            for x in 0...(width - k) where sums[bottom + x + k] - sums[bottom + x] - sums[top + x + k] + sums[top + x] == full { thick += 1 }
        }
        return Double(thick) > 0.02 * Double(covered)
    }

    /// Hilfslinien des Papiers: In mindestens vier von acht Abschnitten der Breite läuft ein Strich fast ganz durch.
    static func hasRuling(_ mask: [UInt8], width: Int, height: Int) -> Bool {
        let part = width / 8
        guard part >= 12, height > 4 else { return false }
        var ruled = 0
        for index in 0..<8 {
            let from = index * part
            for y in 1..<(height - 1) {
                var run = 0, best = 0
                for x in from..<(from + part) {
                    // Drei Zeilen zusammen: Die Linie darf leicht schräg liegen.
                    let isInk = mask[y * width + x] > 127 || mask[(y - 1) * width + x] > 127 || mask[(y + 1) * width + x] > 127
                    run = isInk ? run + 1 : 0
                    best = max(best, run)
                }
                if best * 10 >= part * 9 { ruled += 1; break }
            }
        }
        return ruled >= 4
    }

    private static func percentile(_ share: Double, of histogram: [Int], count: Int) -> Int {
        var sum = 0
        for (value, n) in histogram.enumerated() {
            sum += n
            if Double(sum) >= share * Double(count) { return value }
        }
        return 255
    }

    /// Schwarz mit Deckkraft als Bild. Die Farbe kommt erst beim Zeichnen dazu (Vorlagenbild).
    private static func template(_ alpha: [UInt8], width: Int, height: Int) -> UIImage? {
        var pixels = [UInt8](repeating: 0, count: alpha.count * 4)
        for i in 0..<alpha.count { pixels[4 * i + 3] = alpha[i] }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData),
              let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent) else { return nil }
        return UIImage(cgImage: image, scale: 1, orientation: .up).withRenderingMode(.alwaysTemplate)
    }
}

/// Findet die Wörter einer handgeschriebenen Zeile. Die Zahl der Wörter ist aus der Lesung bekannt; gesucht werden die
/// Lücken, die am besten zu den Wortlängen passen, bei schräger Schrift entlang der Neigung.
enum WordLayout {
    static func find(in alpha: [UInt8], width: Int, height: Int, words: [String]) -> (words: [InkWord], slant: CGFloat) {
        guard !words.isEmpty else { return ([], 0) }
        let weights = words.map(weight)
        var best: (cost: Double, slant: Double, words: [InkWord])?
        var extent: (Int, Int)?
        for step in 0..<9 {
            let slant = Double(step) * 0.12
            let sums = columns(alpha, width: width, height: height, slant: slant)
            guard let span = inkSpan(sums, height: height) else { continue }
            if extent == nil { extent = span }
            guard let found = fit(sums, span: span, weights: weights, height: height) else { continue }
            if best == nil || found.cost < best!.cost { best = (found.cost, slant, found.words) }
        }
        if let best { return (best.words, CGFloat(best.slant)) }
        // Keine passenden Lücken (verbundene Schrift): Wörter nach ihrer Länge verteilen.
        let span = extent ?? (0, width)
        return (spread(weights, from: CGFloat(span.0), to: CGFloat(span.1)), 0)
    }

    /// Geschätzte Breite eines Worts in Buchstabenbreiten.
    static func weight(_ word: String) -> Double {
        if word.hasPrefix("[") { return 5 }
        let sum = word.reduce(0.0) { total, c in
            if "iljtfr.,;:!'|()[]I1".contains(c) { return total + 0.55 }
            if "mwMW".contains(c) { return total + 1.5 }
            return total + (c.isUppercase ? 1.25 : 1)
        }
        return max(0.7, sum)
    }

    static func spread(_ weights: [Double], from left: CGFloat, to right: CGFloat) -> [InkWord] {
        let gap = 1.0
        let unit = Double(right - left) / (weights.reduce(0, +) + gap * Double(max(0, weights.count - 1)))
        var x = Double(left)
        return weights.map { weight in
            let word = InkWord(start: CGFloat(x), end: CGFloat(x + weight * unit))
            x += (weight + gap) * unit
            return word
        }
    }

    /// Tinte je Spalte im mittleren Band der Zeile, entlang der Neigung aufsummiert.
    private static func columns(_ alpha: [UInt8], width: Int, height: Int, slant: Double) -> [Double] {
        var out = [Double](repeating: 0, count: width)
        let from = Int(Double(height) * 0.28), to = max(from + 1, Int(Double(height) * 0.72))
        alpha.withUnsafeBufferPointer { a in
            out.withUnsafeMutableBufferPointer { o in
                for y in from..<to {
                    let shift = Int(((Double(y) - Double(height) / 2) * slant).rounded())
                    guard abs(shift) < width else { continue }
                    let row = y * width
                    for x in max(0, -shift)..<min(width, width - shift) where a[row + x] > 0 {
                        o[x + shift] += Double(a[row + x]) / 255
                    }
                }
            }
        }
        return out
    }

    private static let inkLimit = 0.9

    /// Von der ersten bis zur letzten kräftigen Stelle; einzelne Sprenkel am Rand zählen nicht.
    private static func inkSpan(_ columns: [Double], height: Int) -> (Int, Int)? {
        let r = max(3, Int(Double(height) * 0.06))
        var sums = [0.0]
        sums.reserveCapacity(columns.count + 1)
        for value in columns { sums.append(sums[sums.count - 1] + value) }
        let window = columns.indices.map { sums[min(columns.count, $0 + r + 1)] - sums[max(0, $0 - r)] }
        guard let peak = window.max(), peak >= 1.6 * Double(r) else { return nil }
        let strong = columns.indices.filter { columns[$0] > inkLimit && window[$0] > 0.2 * peak }
        guard let first = strong.first, let last = strong.last, last > first else { return nil }
        return (first, last + 1)
    }

    private static func fit(_ columns: [Double], span: (Int, Int), weights: [Double], height: Int) -> (cost: Double, words: [InkWord])? {
        let n = weights.count
        let least = max(4, Double(height) * 0.03)
        var gaps: [(Int, Int)] = []
        var i = span.0
        while i < span.1 {
            guard columns[i] <= inkLimit else { i += 1; continue }
            var j = i
            while j < span.1, columns[j] <= inkLimit { j += 1 }
            if Double(j - i) >= least { gaps.append((i, j)) }
            i = j
        }
        gaps = gaps.sorted { $0.1 - $0.0 > $1.1 - $1.0 }.prefix(48).sorted { $0.0 < $1.0 }
        guard gaps.count >= n - 1 else { return nil }
        let usual = Double(height) * 0.14
        let unit = (Double(span.1 - span.0) - usual * Double(n - 1)) / weights.reduce(0, +)
        guard unit > 0 else { return nil }

        let count = gaps.count
        let starts = [span.0] + gaps.map { $0.1 }
        let ends = gaps.map { $0.0 } + [span.1]
        let sizes = gaps.map { min(Double($0.1 - $0.0) / usual, 2) }
        var before = [0.0]
        for size in sizes { before.append(before[before.count - 1] + size) }

        /// Kosten, wenn Wort `w` nach Lücke `p` beginnt (-1 = Anfang) und vor Lücke `j` endet.
        func cost(_ w: Int, _ p: Int, _ j: Int) -> Double {
            let expected = weights[w] * unit
            let miss = (Double(ends[j] - starts[p + 1]) - expected) / (expected + 0.1 * Double(height))
            let inside = before[j] - before[p + 1]
            return miss * miss + inside - (j < count ? 1.2 * sizes[j] : 0)
        }

        let none = Double.greatestFiniteMagnitude
        var table = [[Double]](repeating: [Double](repeating: none, count: count + 1), count: n)
        var back = [[Int]](repeating: [Int](repeating: -1, count: count + 1), count: n)
        for j in 0...count where (n == 1) == (j == count) { table[0][j] = cost(0, -1, j) }
        for w in stride(from: 1, to: n, by: 1) {
            for j in w...count where (w == n - 1) == (j == count) {
                for p in (w - 1)..<j where table[w - 1][p] < none {
                    let value = table[w - 1][p] + cost(w, p, j)
                    if value < table[w][j] { table[w][j] = value; back[w][j] = p }
                }
            }
        }
        guard table[n - 1][count] < none else { return nil }
        var out: [InkWord] = []
        var j = count
        for w in stride(from: n - 1, through: 0, by: -1) {
            let p = w == 0 ? -1 : back[w][j]
            out.append(InkWord(start: CGFloat(starts[p + 1]), end: CGFloat(ends[j])))
            j = p
        }
        return (table[n - 1][count], out.reversed())
    }
}

/// Ordnet die Wörter der gedruckten Zeile den Plätzen der Handschrift zu.
enum PrintLayout {
    /// Verteilt die Wörter der gedruckten Zeile auf die Plätze der Handschrift. Gleich viele: eins zu eins. Sonst nach Anteil,
    /// damit „d. J.“ → „des Jahres“ oder aufgelöste Kürzel trotzdem an der richtigen Stelle stehen.
    static func assign(_ printed: [String], to slots: Int) -> [String] {
        guard slots > 0 else { return [] }
        if printed.count == slots { return printed }
        var out = [String](repeating: "", count: slots)
        for (i, word) in printed.enumerated() {
            let slot = Self.slot(of: i, tokens: printed.count, slots: slots)
            out[slot] += out[slot].isEmpty ? word : " " + word
        }
        return out
    }

    /// Platz des i-ten gedruckten Worts.
    static func slot(of index: Int, tokens: Int, slots: Int) -> Int {
        tokens == slots ? index : max(0, min(slots - 1, index * slots / max(1, tokens)))
    }
}
