import UIKit

/// Wo in einem Ausschnitt wirklich Farbe steht. Die Texterkennung meldet nur einen Kasten je Zeile; ein Firmenzeichen daneben oder
/// eine zweite Zeile darunter steckt oft mit darin. Hier wird am Bild nachgemessen. Nur Zahlen, damit es sich prüfen lässt.
struct LineInk: Equatable, Sendable {
    let cols: Int
    let rows: Int
    /// Zeile für Zeile: Steht an diesem Bildpunkt etwas?
    let ink: [Bool]

    init(cols: Int, rows: Int, ink: [Bool]) {
        self.cols = cols
        self.rows = rows
        self.ink = ink
    }

    /// `area`: Ausschnitt des Bildes (0…1, Ursprung oben links), höchstens `maxRows` Bildpunkte hoch.
    init?(_ image: UIImage, area: CGRect, maxRows: CGFloat = 160) {
        let full = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        let height = area.height * full.height, width = area.width * full.width
        guard width >= 8, height >= 4 else { return nil }
        let k = min(1, maxRows / height, 2400 / width)
        let cols = Int((width * k).rounded()), rows = Int((height * k).rounded())
        guard cols > 0, rows > 0 else { return nil }
        var gray = [UInt8](repeating: 255, count: cols * rows)
        let drawn: Bool = gray.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: cols, height: rows, bitsPerComponent: 8, bytesPerRow: cols,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            ctx.setFillColor(gray: 1, alpha: 1)
            ctx.fill(CGRect(x: 0, y: 0, width: cols, height: rows))
            ctx.interpolationQuality = .high
            // UIKit zeichnet von oben nach unten und beachtet dabei die Drehung des Fotos.
            ctx.translateBy(x: 0, y: CGFloat(rows))
            ctx.scaleBy(x: 1, y: -1)
            UIGraphicsPushContext(ctx)
            image.draw(in: CGRect(x: -area.minX * full.width * k, y: -area.minY * full.height * k, width: full.width * k, height: full.height * k))
            UIGraphicsPopContext()
            return true
        }
        guard drawn else { return nil }
        self.init(cols: cols, rows: rows, ink: Self.threshold(gray))
    }

    /// Farbe ist, was sich deutlich vom Grund abhebt, auch weiße Schrift auf dunklem Balken.
    static func threshold(_ gray: [UInt8]) -> [Bool] {
        var counts = [Int](repeating: 0, count: 256)
        for value in gray { counts[Int(value)] += 1 }
        var ground = 0, seen = counts[0]
        while seen * 2 < gray.count, ground < 255 {
            ground += 1
            seen += counts[ground]
        }
        let most = gray.reduce(0) { max($0, abs(Int($1) - ground)) }
        guard most >= 24 else { return [Bool](repeating: false, count: gray.count) }
        return gray.map { abs(Int($0) - ground) * 5 > most * 2 }
    }

    // MARK: Messen

    /// Zusammenhängende Stücke; Lücken unter `gap` zählen nicht als Trennung.
    static func runs(_ line: [Bool], gap: Int = 1) -> [Range<Int>] {
        var out: [Range<Int>] = []
        for (i, on) in line.enumerated() where on {
            if let last = out.last, i - last.upperBound < gap { out[out.count - 1] = last.lowerBound..<(i + 1) } else { out.append(i..<(i + 1)) }
        }
        return out
    }

    private func columns(in band: Range<Int>) -> [Bool] {
        (0..<cols).map { x in band.contains(where: { ink[$0 * cols + x] }) }
    }

    private func lines(in span: Range<Int>) -> [Bool] {
        (0..<rows).map { y in span.contains(where: { ink[y * cols + $0] }) }
    }

    /// Die höchste Schriftzeile in diesen Spalten: der Name, nicht die kleinere Zeile darunter.
    func band(in span: Range<Int>) -> Range<Int>? {
        Self.runs(lines(in: span), gap: 2).max { $0.count < $1.count }
    }

    /// Steht links ein Firmenzeichen, deutlich höher als die Schrift und mit Abstand? Dann der Kasten nur um die Schrift (0…1).
    func textWithoutLogo() -> CGRect? {
        guard cols > 10, let sample = band(in: (cols * 2 / 5)..<cols), sample.count >= 4 else { return nil }
        let letter = Double(sample.count)
        let parts = Self.runs(columns(in: 0..<rows), gap: max(1, Int(letter * 0.25)))
        guard parts.count > 1, let logo = parts.first, let last = parts.last else { return nil }
        let tall = Self.runs(lines(in: logo), gap: rows).first?.count ?? 0
        guard Double(tall) >= letter * 1.35, Double(logo.count) <= letter * 4, let text = band(in: parts[1].lowerBound..<cols) else { return nil }
        return CGRect(x: CGFloat(parts[1].lowerBound) / CGFloat(cols), y: CGFloat(text.lowerBound) / CGFloat(rows),
                      width: CGFloat(last.upperBound - parts[1].lowerBound) / CGFloat(cols), height: CGFloat(text.count) / CGFloat(rows))
    }

    /// Eine Lesart des Namens und ihre unsicheren Buchstaben.
    struct Reading: Equatable, Sendable {
        var name: String
        var letters: Range<Int>
    }

    /// Wo die unsicheren Buchstaben gedruckt sind (0…1), Unterkante = Grundlinie. Gezählt wird Wort für Wort und Buchstabe für
    /// Buchstabe; passt eine Lesart genau, gilt sie, sonst wird innerhalb des Wortes geschätzt. Ist das Wort nicht sicher zu finden:
    /// `nil`, lieber kein Strich als einer an der falschen Stelle.
    func mark(_ readings: [Reading]) -> CGRect? {
        guard cols > 0, let band = self.band(in: (cols * 2 / 5)..<cols) else { return nil }
        let line = columns(in: band)
        let words = Self.runs(line, gap: max(1, Int(Double(band.count) * 0.2)))
        var guess: Range<Int>?
        for reading in readings {
            let parts = reading.name.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
            // Links darf ein Firmenzeichen übrig sein, sonst muss die Zahl der Wörter stimmen.
            guard let place = Self.word(at: reading.letters, in: reading.name), words.count >= parts.count, words.count <= parts.count + 3,
                  parts.indices.contains(place.word) else { continue }
            let word = words[words.count - parts.count + place.word]
            let glyphs = Self.runs(Array(line[word]))
            let likely = Self.estimate(place.letters, of: parts[place.word], in: word, line: line, reach: band.count / 6)
            // Überlappen sich zwei Buchstaben („Ko“), stimmt die Zahl manchmal zufällig: Dann liegt die Stelle weit neben der erwarteten.
            if glyphs.count == parts[place.word].count, let first = glyphs[safe: place.letters.lowerBound],
               let last = glyphs[safe: place.letters.upperBound - 1],
               abs(word.lowerBound + first.lowerBound - likely.lowerBound) * 3 <= band.count {
                return rect((word.lowerBound + first.lowerBound)..<(word.lowerBound + last.upperBound), band)
            }
            if guess == nil { guess = likely }
        }
        return guess.flatMap { rect($0, band) }
    }

    /// In welchem Wort die Buchstaben stehen und die wievielten sie dort sind.
    static func word(at letters: Range<Int>, in name: String) -> (word: Int, letters: Range<Int>)? {
        var at = 0
        for (i, part) in name.split(separator: " ", omittingEmptySubsequences: true).enumerated() {
            let start = name.distance(from: name.startIndex, to: part.startIndex)
            at = start + part.count
            if letters.lowerBound < at {
                let inside = max(0, letters.lowerBound - start)..<max(0, min(part.count, letters.upperBound - start))
                return inside.isEmpty ? nil : (i, inside)
            }
        }
        return nil
    }

    /// Aus den Buchstabenbreiten geschätzt und an die nächste Lücke zwischen zwei Buchstaben gerückt.
    private static func estimate(_ letters: Range<Int>, of word: String, in span: Range<Int>, line: [Bool], reach: Int) -> Range<Int> {
        let share = NameReadings.share(letters, of: word)
        func snapped(_ part: CGFloat) -> Int {
            let x = span.lowerBound + Int((part * CGFloat(span.count)).rounded())
            for step in 0...max(reach, 0) {
                for at in [x - step, x + step] where line.indices.contains(at) && !line[at] { return at }
            }
            return min(max(x, span.lowerBound), span.upperBound)
        }
        let low = snapped(share.lowerBound), high = snapped(share.upperBound)
        return low..<max(low + 1, high)
    }

    private func rect(_ span: Range<Int>, _ band: Range<Int>) -> CGRect? {
        let inside = span.clamped(to: 0..<cols)
        guard !inside.isEmpty, let bottom = band.last(where: { y in inside.contains(where: { ink[y * cols + $0] }) }) else { return nil }
        return CGRect(x: CGFloat(inside.lowerBound) / CGFloat(cols), y: CGFloat(band.lowerBound) / CGFloat(rows),
                      width: CGFloat(inside.count) / CGFloat(cols), height: CGFloat(bottom + 1 - band.lowerBound) / CGFloat(rows))
    }

    /// Die Schriftzeile, in deren Mitte `middle` (0…1) liegt, von der Oberkante bis unter die Unterlängen (0…1).
    func line(through middle: CGFloat) -> ClosedRange<CGFloat>? {
        let y = Int(middle * CGFloat(rows))
        guard let hit = Self.runs(lines(in: 0..<cols), gap: 2).first(where: { $0.contains(y) }) else { return nil }
        return (CGFloat(hit.lowerBound) / CGFloat(rows))...(CGFloat(hit.upperBound) / CGFloat(rows))
    }
}

private extension Array {
    subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil }
}

extension TextLine {
    /// Beginnt die Zeile mit ein, zwei Buchstaben, die zu einem Firmenzeichen gehören könnten („R Kornau Versicherung AG“)?
    static func mayStartWithLogo(_ text: String) -> Bool {
        guard let space = text.firstIndex(of: " ") else { return false }
        let head = text[..<space], rest = text[space...].drop(while: { $0 == " " })
        guard head.count <= 3, !head.contains(where: { $0.isNumber }), head.filter({ $0.isLetter }).count <= 2 else { return false }
        return rest.first?.isUppercase == true && rest.prefix(while: { $0.isLetter }).count >= 3
    }

    /// Ohne das Firmenzeichen am Anfang, wenn das Bild bestätigt, dass dort eines steht und kein Buchstabe des Namens.
    func withoutLogo(in image: UIImage) -> TextLine {
        guard Self.mayStartWithLogo(text) else { return self }
        // Etwas höher als der gemeldete Kasten, damit sich zeigt, wie hoch das Zeichen wirklich ist.
        let area = box.insetBy(dx: 0, dy: -box.height * 0.5).intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        guard !area.isNull, let clean = LineInk(image, area: area)?.textWithoutLogo() else { return self }
        var out = self
        out.text = Self.dropHead(text)
        out.others = others.map { Self.mayStartWithLogo($0) ? Self.dropHead($0) : $0 }
        out.box = CGRect(x: area.minX + clean.minX * area.width, y: area.minY + clean.minY * area.height,
                         width: clean.width * area.width, height: clean.height * area.height)
        return out
    }

    private static func dropHead(_ text: String) -> String {
        String(text.drop(while: { $0 != " " }).drop(while: { $0 == " " }))
    }
}
