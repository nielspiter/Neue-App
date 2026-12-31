import Accelerate
import SwiftUI
import UIKit

/// Freigestellte Handschrift einer Zeile: nur die Tinte, ohne Papier. Als Vorlagenbild wird sie in der Schriftfarbe der App
/// gezeichnet (hell wie dunkel). Dazu die Lage der Wörter, damit sich ein Wort im Foto zeigen lässt.
struct InkLine {
    /// Tinte als Deckkraft (Vorlagenbild), Papier durchsichtig.
    let image: UIImage
    /// Größe in Bildpunkten.
    let width: CGFloat
    let height: CGFloat
    /// Wortgrenzen in Bildpunkten, gemessen auf halber Höhe.
    let words: [InkWord]

    var left: CGFloat { words.first?.start ?? 0 }
    var right: CGFloat { words.last?.end ?? width }
}

/// Freigestellte Tinte einer Wortgruppe, in Bildpunkten der ganzen Zeile.
struct InkPiece: @unchecked Sendable {
    let image: UIImage
    let width: CGFloat
    let height: CGFloat
    /// Abstand vom oberen Rand der Zeile.
    let top: CGFloat
    /// Breite der ganzen Zeile.
    let full: CGFloat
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

    /// `span`: wo die Zeile in der Breite steht und was daneben steht; `nil`, wenn das nicht bekannt ist.
    static func make(from strip: UIImage, text: String, span: ColumnPlace? = nil) -> InkLine? {
        guard let cg = strip.cgImage, cg.width >= 8, cg.height >= 8 else { return nil }
        let scale = min(1, Double(maxWidth) / Double(cg.width))
        let w = max(8, Int(Double(cg.width) * scale)), h = max(8, Int(Double(cg.height) * scale))
        guard var gray = grayscale(cg, width: w, height: h), var mask = alpha(&gray, width: w, height: h) else { return nil }
        let isSure = WordLayout.limit(&mask, width: w, to: span)
        guard let image = template(mask, width: w, height: h) else { return nil }
        var found = WordLayout.find(in: mask, width: w, height: h, words: Words.tokens(text), place: isSure ? span : nil)
        // Unlesbares am Zeilenende („[...]“) ist oft nur ein blasser Rest: bis zur letzten Spur von Tinte mitnehmen.
        if let end = Words.tokens(text).last, end.contains("["), !found.isEmpty {
            found[found.count - 1].end = max(found[found.count - 1].end, lastTrace(in: mask, width: w, height: h))
        }
        return InkLine(image: image, width: CGFloat(w), height: CGFloat(h), words: found)
    }

    /// Nur die Striche dieser Zeile, ohne Papier, Flecken und Nachbarzeilen. Doppelt so fein gerechnet wie das Foto, damit die Ränder
    /// auch groß gezeigt scharf sind. `part`: nur das Wort in diesem Teil der Breite, samt Ober- und Unterlängen.
    static func clean(from cut: LineCut, part: ClosedRange<Double>? = nil) -> InkLine? {
        guard let line = cleaned(cut) else { return nil }
        let width = line.width, height = line.height
        if let part {
            let from = part.lowerBound * Double(width), to = part.upperBound * Double(width)
            guard let word = InkWordCut.make(line.mask, width: width, height: height, from: from, to: to),
                  let image = template(word.mask, width: word.width, height: word.height) else { return nil }
            return InkLine(image: image, width: CGFloat(word.width), height: CGFloat(word.height), words: [])
        }
        guard let image = template(line.mask, width: width, height: height) else { return nil }
        return InkLine(image: image, width: CGFloat(width), height: CGFloat(height), words: [])
    }

    /// Dieselbe Tinte, auf die Wortgruppen `places` (Anteile der Breite) verteilt; Bilder nur für `shown`. `nil`, wenn sich die Tinte nicht
    /// sauber abhebt oder zu einer gezeigten Gruppe kein Strich gehört.
    static func pieces(from cut: LineCut, places: [ClosedRange<Double>], shown: Range<Int>) -> [InkPiece]? {
        guard shown.lowerBound >= 0, shown.upperBound <= places.count, let line = cleaned(cut) else { return nil }
        let wide = Double(line.width)
        let spots: [ClosedRange<Double>] = places.map { ($0.lowerBound * wide)...($0.upperBound * wide) }
        let found = InkWordCut.split(line.mask, width: line.width, height: line.height, places: spots)
        guard found.count == places.count else { return nil }
        var out: [InkPiece] = []
        for index in shown {
            guard let word = found[index], let image = template(word.mask, width: word.width, height: word.height) else { return nil }
            out.append(InkPiece(image: image, width: CGFloat(word.width), height: CGFloat(word.height), top: CGFloat(word.top), full: CGFloat(line.width)))
        }
        return out
    }

    /// Deckkraft der eigenen Tinte dieser Zeile, noch ohne Bild; `nil`, wenn sie sich nicht sauber abhebt.
    private static func cleaned(_ cut: LineCut) -> (mask: [UInt8], width: Int, height: Int)? {
        guard let cg = cut.image.cgImage, !cut.own.isEmpty, cg.width >= 8, cg.height >= 8 else { return nil }
        let scale = min(2, Double(cleanWidth) / Double(cg.width))
        let width = max(8, Int(Double(cg.width) * scale)), height = max(8, Int(Double(cg.height) * scale))
        let keep = cut.own.scaled(width: width, height: height)
        guard keep.count == width * height, var gray = grayscale(cg, width: width, height: height),
              let mask = alpha(&gray, width: width, height: height, keep: keep),
              isVisible(mask, keep: keep, width: width) else { return nil }
        return (mask, width, height)
    }

    /// Ist nach dem Freistellen überall noch Tinte zu sehen, wo Schrift liegt (`keep`)? Geprüft wird jedes Achtel der Breite. Fehlt ein
    /// Teil der Wörter, zeigt die App das Foto der Zeile.
    static func isVisible(_ mask: [UInt8], keep: [UInt8], width: Int) -> Bool {
        guard width >= 8, !mask.isEmpty, mask.count == keep.count else { return false }
        var isWritten = [Bool](repeating: false, count: width)
        var isShown = isWritten
        for i in mask.indices where keep[i] > 127 {
            isWritten[i % width] = true
            if mask[i] > 127 { isShown[i % width] = true }
        }
        let part = width / 8
        var hasWriting = false
        for index in 0..<8 {
            let columns = (index * part)..<((index + 1) * part)
            let written = columns.filter { isWritten[$0] }
            guard written.count * 4 >= part else { continue }
            hasWriting = true
            let shown = written.filter { isShown[$0] }
            if shown.count * 5 < written.count * 2 { return false }
        }
        return hasWriting || isShown.contains(true)
    }

    /// Breite der freigestellten Zeile in Bildpunkten.
    static let cleanWidth = 2200

    /// Kräftige Tinte in dieser Verteilung (0…255): die Mitte aller Werte, die wenigstens halb so dunkel sind wie die dunkelsten. So
    /// zählt auch eine kurze Zeile mit wenig Tinte, und das Papier verschiebt den Wert nicht.
    static func strength(of histogram: [Int], count: Int) -> Int {
        let top = percentile(0.995, of: histogram, count: count)
        guard top >= 1 else { return 0 }
        let from = max(1, (top + 1) / 2)
        let total = histogram[from...].reduce(0, +)
        var sum = 0
        for value in from..<histogram.count {
            sum += histogram[value]
            if 2 * sum >= total { return value }
        }
        return top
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
    static func alpha(_ gray: inout [UInt8], width: Int, height: Int, keep: [UInt8]? = nil) -> [UInt8]? {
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
        // Gezeigte Tinte: Körnung und Stufen des Fotos vor dem Trennen glätten, dann laufen die Ränder weich aus.
        if keep != nil, let soft = softened(gray, width: width, height: height) { gray = soft }

        // Abstand zum Papier (0…255).
        for i in 0..<gray.count { gray[i] = UInt8(max(0, 255 - 255 * Int(gray[i]) / max(1, Int(paperSmooth[i])))) }
        guard separate(&gray, width: width, height: height, keep: keep) else { return nil }
        return gray
    }

    /// Weich gerechnet über die nächsten fünf Bildpunkte, die mittleren zählen am meisten.
    private static func softened(_ gray: [UInt8], width: Int, height: Int) -> [UInt8]? {
        var input = gray
        var output = [UInt8](repeating: 0, count: gray.count)
        let rows = vImagePixelCount(height), columns = vImagePixelCount(width)
        let error = input.withUnsafeMutableBytes { a in
            output.withUnsafeMutableBytes { b -> vImage_Error in
                var source = vImage_Buffer(data: a.baseAddress, height: rows, width: columns, rowBytes: width)
                var target = vImage_Buffer(data: b.baseAddress, height: rows, width: columns, rowBytes: width)
                return vImageTentConvolve_Planar8(&source, &target, nil, 0, 0, 5, 5, 0, vImage_Flags(kvImageEdgeExtend))
            }
        }
        return error == kvImageNoError ? output : nil
    }

    /// Macht aus dem Abstand zum Papier die Deckkraft der Tinte. `false`, wenn das Ergebnis schlechter lesbar wäre als das Foto:
    /// zu blass, körniges Papier, Flecken oder Hilfslinien, die genauso kräftig würden wie die Schrift. `keep`: Nur hier liegt Schrift;
    /// dann dürfen auch dünne, blasse Striche mit, ohne dass Papier durchkommt.
    static func separate(_ gray: inout [UInt8], width: Int, height: Int, keep: [UInt8]? = nil) -> Bool {
        var histogram = [Int](repeating: 0, count: 256)
        for value in gray { histogram[Int(value)] += 1 }
        let dark = keep == nil ? percentile(0.985, of: histogram, count: gray.count) : strength(of: histogram, count: gray.count)
        let strength = Double(dark) / 255
        // Hebt sich fast nichts ab, ist die Zeile leer oder unlesbar blass.
        guard strength >= 0.06 else { return false }
        // Körnung: Vier von fünf Bildpunkten sind Papier. Kommen sie der Tinte zu nahe, bliebe Grieß statt Schrift.
        guard Double(percentile(0.8, of: histogram, count: gray.count)) / 255 <= 0.33 * strength else { return false }
        let low = (keep == nil ? 0.26 : 0.22) * strength
        let high = (keep == nil ? 0.72 : 0.75) * strength
        var table = [UInt8](repeating: 0, count: 256)
        for value in 0..<256 {
            let t = min(1, max(0, (Double(value) / 255 - low) / (high - low)))
            table[value] = UInt8((t * t * (3 - 2 * t) * 255).rounded())
        }
        var covered = 0
        for i in 0..<gray.count {
            var value = table[Int(gray[i])]
            if let keep { value = UInt8(Int(value) * Int(keep[i]) / 255) }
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

/// Schneidet ein Wort aus der freigestellten Zeile: alle Striche, die überwiegend zu ihm gehören. Ausläufer der Nachbarwörter bleiben weg.
enum InkWordCut {
    struct Found {
        let mask: [UInt8]
        let width: Int
        let height: Int
        /// Oberste Reihe in der ganzen Zeile, damit mehrere Wörter auf derselben Linie stehen.
        var top = 0
    }

    /// `from` und `to`: Anfang und Ende des Worts in Bildpunkten.
    static func make(_ mask: [UInt8], width: Int, height: Int, from: Double, to: Double) -> Found? {
        guard to > from, mask.count == width * height else { return nil }
        let rand = 0.03 * (to - from) + 0.04 * Double(height)
        let inner = (from - rand)..<(to + rand)
        var seen = [Bool](repeating: false, count: mask.count)
        var keep = [Bool](repeating: false, count: mask.count)
        var minX = width, maxX = -1, minY = height, maxY = -1
        for start in mask.indices where mask[start] > 24 && !seen[start] {
            var pixels = [start], next = 0, inside = 0
            var left = width, right = 0, top = height, low = 0
            seen[start] = true
            while next < pixels.count {
                let place = pixels[next]
                next += 1
                let x = place % width, y = place / width
                if inner.contains(Double(x)) { inside += 1 }
                left = min(left, x); right = max(right, x)
                top = min(top, y); low = max(low, y)
                for ny in max(0, y - 1)...min(height - 1, y + 1) {
                    for nx in max(0, x - 1)...min(width - 1, x + 1) {
                        let other = ny * width + nx
                        if mask[other] > 24 && !seen[other] { seen[other] = true; pixels.append(other) }
                    }
                }
            }
            // Hängen zwei Wörter zusammen, wird zwischen ihnen getrennt; sonst zählt der ganze Strich.
            let isJoined = Double(right - left) > 1.3 * (to - from)
            guard isJoined || 2 * inside >= pixels.count else { continue }
            // Kleine Reste gehören nicht zum Wort: neben ihm oder nur am oberen oder unteren Rand, wo die Nachbarzeile hineinragt.
            let isSmall = Double(right - left) < 0.25 * (to - from)
            let isBeside = Double(left + right) / 2 < from || Double(left + right) / 2 > to
            let isAtRim = (top == 0 && low < height / 3) || (low == height - 1 && top > 2 * height / 3)
            if !isJoined && isSmall && (isBeside || isAtRim) { continue }
            for place in pixels where !isJoined || inner.contains(Double(place % width)) {
                keep[place] = true
                minX = min(minX, place % width); maxX = max(maxX, place % width)
                minY = min(minY, place / width); maxY = max(maxY, place / width)
            }
        }
        guard maxX > minX, maxY > minY else { return nil }
        // Ein Bildpunkt Luft, damit der weiche Rand nicht abgeschnitten wird.
        let left = max(0, minX - 2), right = min(width - 1, maxX + 2)
        let top = max(0, minY - 2), bottom = min(height - 1, maxY + 2)
        let wide = right - left + 1, high = bottom - top + 1
        var out = [UInt8](repeating: 0, count: wide * high)
        for y in 0..<high {
            for x in 0..<wide {
                let place = (top + y) * width + left + x
                if keep[place] { out[y * wide + x] = mask[place] }
            }
        }
        return Found(mask: out, width: wide, height: high)
    }

    /// Verteilt alle Striche einer Zeile auf ihre Wörter (Anfang und Ende in Bildpunkten, von links nach rechts). Ein Strich gehört ganz zu
    /// dem Wort, in dem er überwiegend steht; nur was sich über zwei Wörter zieht, wird in der Lücke geteilt. `nil`: zu diesem Wort
    /// gehört kein Strich.
    static func split(_ mask: [UInt8], width: Int, height: Int, places: [ClosedRange<Double>]) -> [Found?] {
        guard !places.isEmpty, width > 0, height > 0, mask.count == width * height else { return [] }
        let owners = columnOwners(width: width, height: height, places: places)
        var label = [Int](repeating: -1, count: mask.count)
        var boxes = [Box](repeating: Box(), count: places.count)
        var seen = [Bool](repeating: false, count: mask.count)
        for start in mask.indices where mask[start] > 24 && !seen[start] {
            var pixels = [start], next = 0
            var left = width, right = 0, top = height, low = 0
            var counts = [Int](repeating: 0, count: places.count)
            seen[start] = true
            while next < pixels.count {
                let place = pixels[next]
                next += 1
                let x = place % width, y = place / width
                if owners[x] >= 0 { counts[owners[x]] += 1 }
                left = min(left, x); right = max(right, x)
                top = min(top, y); low = max(low, y)
                for ny in max(0, y - 1)...min(height - 1, y + 1) {
                    for nx in max(0, x - 1)...min(width - 1, x + 1) {
                        let other = ny * width + nx
                        if mask[other] > 24 && !seen[other] { seen[other] = true; pixels.append(other) }
                    }
                }
            }
            // Kleine Reste am oberen oder unteren Rand gehören zur Nachbarzeile.
            let isAtRim = (top == 0 && low < height / 3) || (low == height - 1 && top > 2 * height / 3)
            if isAtRim && right - left < height / 3 { continue }
            let most = counts.max() ?? 0
            let isWhole = most * 5 >= pixels.count * 4
            let owner = counts.firstIndex(of: most) ?? 0
            for place in pixels {
                let word = isWhole ? owner : owners[place % width]
                guard word >= 0 else { continue }
                label[place] = word
                boxes[word].add(place % width, place / width)
            }
        }
        return places.indices.map { cut(mask, label: label, owner: $0, box: boxes[$0], width: width, height: height) }
    }

    /// Kleinstes Rechteck um alle Bildpunkte eines Worts.
    private struct Box {
        var minX = Int.max, maxX = -1, minY = Int.max, maxY = -1

        mutating func add(_ x: Int, _ y: Int) {
            minX = min(minX, x); maxX = max(maxX, x)
            minY = min(minY, y); maxY = max(maxY, y)
        }
    }

    /// Zu welchem Wort eine Spalte gehört: Grenze ist die Mitte der Lücke. -1: weit vor dem ersten oder hinter dem letzten Wort.
    private static func columnOwners(width: Int, height: Int, places: [ClosedRange<Double>]) -> [Int] {
        var owners = [Int](repeating: -1, count: width)
        let rand = 0.15 * Double(height)
        for index in places.indices {
            let own = places[index]
            let from: Double = index == 0 ? own.lowerBound - rand : (places[index - 1].upperBound + own.lowerBound) / 2
            let to: Double = index == places.count - 1 ? own.upperBound + rand : (own.upperBound + places[index + 1].lowerBound) / 2
            let first = max(0, Int(from.rounded())), last = min(width, Int(to.rounded()))
            guard first < last else { continue }
            for x in first..<last { owners[x] = index }
        }
        return owners
    }

    private static func cut(_ mask: [UInt8], label: [Int], owner: Int, box: Box, width: Int, height: Int) -> Found? {
        guard box.maxX > box.minX, box.maxY > box.minY else { return nil }
        let left = max(0, box.minX - 2), right = min(width - 1, box.maxX + 2)
        let top = max(0, box.minY - 2), bottom = min(height - 1, box.maxY + 2)
        let wide = right - left + 1, high = bottom - top + 1
        var out = [UInt8](repeating: 0, count: wide * high)
        for y in 0..<high {
            for x in 0..<wide {
                let place = (top + y) * width + left + x
                if label[place] == owner { out[y * wide + x] = mask[place] }
            }
        }
        return Found(mask: out, width: wide, height: high, top: top)
    }
}

/// Findet die Wörter einer handgeschriebenen Zeile. Die Zahl der Wörter ist aus der Lesung bekannt; gesucht werden die
/// Lücken, die am besten zu den Wortlängen passen, bei schräger Schrift entlang der Neigung.
enum WordLayout {
    /// Alles außerhalb des eigenen Teils der Breite wegnehmen: Die Nachbarspalte gehört nicht zur Zeile.
    static func clear(_ alpha: inout [UInt8], width: Int, outside span: ClosedRange<Double>) {
        guard width > 0 else { return }
        let from = Int(span.lowerBound * Double(width)), to = Int((span.upperBound * Double(width)).rounded(.up))
        for i in alpha.indices where i % width < from || i % width >= to { alpha[i] = 0 }
    }

    /// Nimmt die Nachbarspalten weg, an der Lücke davor. `false`, wenn die Lage unbekannt ist oder eine Lücke sich nicht sicher zeigt.
    static func limit(_ alpha: inout [UInt8], width: Int, to place: ColumnPlace?) -> Bool {
        guard let place, width > 0 else { return false }
        guard place.before != nil || place.after != nil else { return true }
        // Einzelne Punkte sind Schmutz, keine Schrift.
        var sums = [Int](repeating: 0, count: width)
        for i in alpha.indices where alpha[i] > 100 { sums[i % width] += 1 }
        let part = place.part(of: sums.map { $0 >= 2 })
        if part.range != 0...1 { clear(&alpha, width: width, outside: part.range) }
        return part.isSure
    }

    /// Leer, wenn die Wörter nicht sicher zur Schrift passen: Dann wird nichts markiert statt das falsche Wort. `place`: genannte Lage der
    /// Zeile, wenn sie bekannt und von ihren Nachbarn sicher getrennt ist.
    static func find(in alpha: [UInt8], width: Int, height: Int, words: [String], place: ColumnPlace? = nil) -> [InkWord] {
        guard !words.isEmpty else { return [] }
        let weights = words.map(weight)
        var best: (cost: Double, words: [InkWord])?
        for step in 0..<9 {
            let slant = Double(step) * 0.12
            let sums = columns(alpha, width: width, height: height, slant: slant)
            guard let span = inkSpan(sums, height: height) else { continue }
            guard let found = fit(sums, span: span, weights: weights, height: height) else { continue }
            if best == nil || found.cost < best!.cost { best = found }
        }
        guard let best, let first = best.words.first, let last = best.words.last else { return [] }
        // Reicht die Schrift viel weiter als genannt, steht daneben etwas, das die Lesung nicht kennt.
        let isPlaced = place?.fits(from: Double(first.start) / Double(width), to: Double(last.end) / Double(width)) ?? false
        guard isPlausible(best.words, cost: best.cost, weights: weights, height: height, isPlaced: isPlaced) else { return [] }
        return best.words
    }

    /// Passt die gefundene Aufteilung zum Text? Stehen zwei Spalten nebeneinander und der Text nennt nur eine, sind die „Wörter“ viel zu
    /// breit, ungleich breit oder voller Lücken. Gemessen an den 32 Zeilen der Beispiele, einzeln und paarweise nebeneinander: Von 310
    /// Paaren kommt eines durch, von den einzelnen Zeilen 25.
    private static func isPlausible(_ words: [InkWord], cost: Double, weights: [Double], height: Int, isPlaced: Bool) -> Bool {
        let widths = words.map { Double($0.end - $0.start) }
        let total = weights.reduce(0, +)
        guard total > 0, height > 0, widths.allSatisfy({ $0 > 0 }) else { return false }
        let unit = widths.reduce(0, +) / total
        // So breit schreibt niemand: Hier fehlen Wörter im Text.
        guard unit <= 0.6 * Double(height) else { return false }
        if isPlaced { return true }
        let count = Double(words.count)
        guard cost <= (words.count == 1 ? 0.5 : -0.7 * (count - 1)) else { return false }
        return zip(widths, weights).reduce(0) { $0 + abs(log($1.0 / ($1.1 * unit))) } / count <= 0.35
    }

    /// Geschätzte Breite eines Worts in Buchstabenbreiten.
    static func weight(_ word: String) -> Double {
        if word.hasPrefix("[") { return 5 }
        let sum = word.reduce(0.0) { total, letter in
            // „m̄“ ist so breit wie „m“.
            let c = letter.unicodeScalars.first.map { Character($0) } ?? letter
            if "iljtfr.,;:!'|()[]I1".contains(c) { return total + 0.55 }
            if "mwMW".contains(c) { return total + 1.5 }
            return total + (c.isUppercase ? 1.25 : 1)
        }
        return max(0.7, sum)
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
