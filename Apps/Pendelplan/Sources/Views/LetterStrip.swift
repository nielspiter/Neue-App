import SwiftUI
import UIKit
import PhotoCore

/// Das Foto in Graustufen, dazu die Helligkeit des Papiers je Kachel: So wird ein Schatten oder Knick nicht für Schrift gehalten.
struct GrayPhoto: Sendable {
    let width: Int
    let height: Int
    let pixels: [UInt8]
    private let tile: Int
    private let columns: Int
    private let rows: Int
    private let paper: [Double]

    init?(width: Int, height: Int, pixels: [UInt8]) {
        guard width > 40, height > 40, pixels.count == width * height else { return nil }
        self.width = width
        self.height = height
        self.pixels = pixels
        let side = max(width / 30, 8)
        let across = (width + side - 1) / side
        let down = (height + side - 1) / side
        var light = [Double](repeating: 255, count: across * down)
        for row in 0..<down {
            for column in 0..<across {
                light[row * across + column] = Self.paperLight(pixels, width: width, height: height, side: side, column: column, row: row)
            }
        }
        tile = side
        columns = across
        rows = down
        paper = light
    }

    /// Aufrecht gezeichnet, höchstens 1600 Punkte breit.
    init?(_ image: UIImage) {
        guard image.size.width > 0, image.size.height > 0 else { return nil }
        let source = image.size.width * image.scale
        let wide = min(source, 1600).rounded()
        let high = (wide * image.size.height / image.size.width).rounded()
        guard wide > 40, high > 40, high < 12000 else { return nil }
        let width = Int(wide)
        let height = Int(high)
        var buffer = [UInt8](repeating: 255, count: width * height)
        let isDrawn = buffer.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.translateBy(x: 0, y: high)
            context.scaleBy(x: 1, y: -1)
            UIGraphicsPushContext(context)
            image.draw(in: CGRect(x: 0, y: 0, width: wide, height: high))
            UIGraphicsPopContext()
            return true
        }
        guard isDrawn else { return nil }
        self.init(width: width, height: height, pixels: buffer)
    }

    /// Helligkeit, unter der 85 von 100 Punkten der Kachel liegen.
    private static func paperLight(_ pixels: [UInt8], width: Int, height: Int, side: Int, column: Int, row: Int) -> Double {
        var counts = [Int](repeating: 0, count: 256)
        var total = 0
        for y in stride(from: row * side, to: min((row + 1) * side, height), by: 2) {
            for x in stride(from: column * side, to: min((column + 1) * side, width), by: 2) {
                counts[Int(pixels[y * width + x])] += 1
                total += 1
            }
        }
        var left = total * 85 / 100
        for (value, count) in counts.enumerated() {
            left -= count
            if left < 0 { return Double(max(value, 1)) }
        }
        return 255
    }

    /// Helligkeit im Verhältnis zum Papier: 1 = Papier, 0 = schwarz. Außerhalb des Fotos Papier.
    func level(_ x: Double, _ y: Double) -> Double {
        guard x >= 0, y >= 0, x < Double(width - 1), y < Double(height - 1) else { return 1 }
        let column = Int(x)
        let row = Int(y)
        let partX = x - Double(column)
        let partY = y - Double(row)
        let start = row * width + column
        let upper = Double(pixels[start]) * (1 - partX) + Double(pixels[start + 1]) * partX
        let lower = Double(pixels[start + width]) * (1 - partX) + Double(pixels[start + width + 1]) * partX
        let value = upper * (1 - partY) + lower * partY
        return min(value / light(x, y), 1)
    }

    private func light(_ x: Double, _ y: Double) -> Double {
        let across = min(max(x / Double(tile) - 0.5, 0), Double(columns - 1))
        let down = min(max(y / Double(tile) - 0.5, 0), Double(rows - 1))
        let column = Int(across)
        let row = Int(down)
        let nextColumn = min(column + 1, columns - 1)
        let nextRow = min(row + 1, rows - 1)
        let partX = across - Double(column)
        let partY = down - Double(row)
        let upper = paper[row * columns + column] * (1 - partX) + paper[row * columns + nextColumn] * partX
        let lower = paper[nextRow * columns + column] * (1 - partX) + paper[nextRow * columns + nextColumn] * partX
        return max(upper * (1 - partY) + lower * partY, 1)
    }
}

/// Der gerade gerückte Ausschnitt: die gefragte Zeile ganz, darüber und darunter höchstens `lines` ganze Zeilen, auf der Angabe die
/// Markierung. Die Texterkennung sagt nur ungefähr, wo etwas steht; Neigung, Zeilen und Wortlücken werden deshalb im Foto selbst
/// gemessen. So schneidet der Rand nicht durch Schrift, und die Markierung beginnt erst hinter dem Wort davor.
struct LetterStrip: Equatable, Sendable {
    let width: Int
    let height: Int
    let pixels: [UInt8]
    /// Markierung in Punkten des Ausschnitts; darf oben und unten etwas überstehen.
    let mark: CGRect
    /// Höhe der gefragten Zeile.
    let lineHeight: CGFloat
    /// Neigung des Fotos in Grad.
    let angle: Double

    /// `reach`: größte Breite in Zeilenhöhen. Ist die Zeile länger, bleiben die ganzen Wörter vor und hinter der Angabe.
    init?(photo: GrayPhoto, spot: LetterSpot, reach: Int = 25, lines: Int = 1) {
        guard let page = StraightPage(photo: photo, line: spot.line) else { return nil }
        self.init(page: page, spot: spot, reach: reach, lines: lines)
    }

    /// `lines` 0: nur die gefragte Zeile. `isStrong`: blasse Schrift kräftiger, für die vergrößerte Stelle.
    init?(page: StraightPage, spot: LetterSpot, reach: Int, lines: Int, isStrong: Bool = false) {
        let wide = Double(page.photo.width)
        let middle = page.centerX
        let value: StraightPage.Span? = spot.value.map { box in
            StraightPage.Span(start: Int(Double(box.minX) * wide - middle), end: Int(Double(box.maxX) * wide - middle))
        }
        guard let words = page.lineWords() else { return nil }
        let size = page.lineHeight
        let marked = Self.marked(words, value: value)
        var span = StraightPage.Span(start: min(words[0].start, marked.start), end: max(words[words.count - 1].end, marked.end))
        var top = page.top
        var bottom = page.bottom
        let most = reach * size
        if span.length > most {
            span = Self.shortened(words, around: marked, most: most)
        } else if lines > 0 {
            for side in [-1, 1] {
                for count in 1...lines {
                    guard let next = page.neighbour(side * count, beside: span, above: top, below: bottom) else { break }
                    let both = StraightPage.Span(start: min(span.start, next.span.start), end: max(span.end, next.span.end))
                    guard both.length <= most else { break }
                    span = both
                    top = min(top, next.top)
                    bottom = max(bottom, next.bottom)
                }
            }
        }
        let pad = size * 35 / 100
        // Weggelassene Nachbarwörter ragen nicht in den Rand.
        let left = max(span.start - pad, words.last { $0.end <= span.start }?.end ?? Int.min)
        let right = min(span.end + pad, words.first { $0.start >= span.end }?.start ?? Int.max)
        let before = words.last { $0.end <= marked.start }
        let after = words.first { $0.start >= marked.end }
        let free = Double(size) * 0.3
        let leading = before.map { min(free, Double(marked.start - $0.end) * 0.35) } ?? free
        let trailing = after.map { min(free, Double($0.start - marked.end) * 0.35) } ?? free
        let rise = Double(size) * 0.22
        mark = CGRect(x: Double(marked.start - left) - leading, y: Double(page.top - top) - rise,
                      width: Double(marked.length) + leading + trailing, height: Double(size) + 2 * rise)
        width = right - left
        height = bottom - top
        lineHeight = CGFloat(size)
        angle = page.degrees
        pixels = page.render(columns: left..<right, rows: top..<bottom, isStrong: isStrong)
    }

    /// Breite in Zeilenhöhen.
    var span: CGFloat { CGFloat(width) / max(lineHeight, 1) }

    /// Die Wörter, auf denen die ungefähre Stelle liegt. Ohne Stelle die ganze Zeile, ohne Wort dort die Stelle selbst.
    static func marked(_ words: [StraightPage.Span], value: StraightPage.Span?) -> StraightPage.Span {
        let whole = StraightPage.Span(start: words[0].start, end: words[words.count - 1].end)
        guard let value, value.length > 0 else { return whole }
        let hits = words.filter { word in
            let shared = min(word.end, value.end) - max(word.start, value.start)
            return Double(shared) >= Double(min(word.length, value.length)) * 0.3
        }
        guard let first = hits.first, let last = hits.last else { return value }
        return StraightPage.Span(start: first.start, end: last.end)
    }

    /// So viele ganze Wörter um die Angabe, wie Platz ist, zuerst die davor.
    static func shortened(_ words: [StraightPage.Span], around mark: StraightPage.Span, most: Int) -> StraightPage.Span {
        var span = mark
        for word in words.reversed() where word.end <= mark.start {
            guard span.end - word.start <= most else { break }
            span.start = word.start
        }
        for word in words where word.start >= mark.end {
            guard word.end - span.start <= most else { break }
            span.end = word.end
        }
        return span
    }

    var image: UIImage? {
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        let picture = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: width,
                              space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                              provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
        return picture.map { UIImage(cgImage: $0) }
    }
}

/// Die Umgebung einer Zeile, gerade gerückt. Spalten und Zeilen zählen von der Mitte der Zeile aus, die die Texterkennung nennt.
struct StraightPage {
    struct Span: Equatable, Sendable {
        var start: Int
        var end: Int
        var length: Int { end - start }
    }

    let photo: GrayPhoto
    let centerX: Double
    let centerY: Double
    private(set) var degrees: Double = 0
    /// Ober- und Unterkante der gefragten Zeile samt Ober- und Unterlängen.
    private(set) var top = 0
    private(set) var bottom = 0
    var lineHeight: Int { bottom - top }

    private var cosine = 1.0
    private var sine = 0.0
    /// Halbe Breite der Zeile.
    private let half: Int
    /// Schrift je Pixelreihe, von `-depth` an.
    private var profile: [Double] = []
    private var depth = 0
    private var peak = 0.0
    private var bands: [Span] = []
    private var index = 0

    init?(photo: GrayPhoto, line: CGRect) {
        let wide = Double(photo.width)
        let high = Double(photo.height)
        self.photo = photo
        centerX = Double(line.midX) * wide
        centerY = Double(line.midY) * high
        half = Int(Double(line.width) * wide / 2)
        guard half > 8 else { return nil }
        let around = Int(min(max(Double(line.height) * high * 3, wide * 0.06), wide * 0.15))
        straighten(around: around)
        depth = photo.width / 4
        profile = rowInk(half: half, depth: depth, step: 2)
        guard findLine(near: around / 3) else { return nil }
    }

    private static func ink(_ level: Double) -> Double { max(0.9 - level, 0) }

    private mutating func turn(to angle: Double) {
        degrees = angle
        cosine = cos(angle * .pi / 180)
        sine = sin(angle * .pi / 180)
    }

    private func level(_ column: Int, _ row: Int) -> Double {
        let across = Double(column)
        let down = Double(row)
        return photo.level(centerX + across * cosine - down * sine, centerY + across * sine + down * cosine)
    }

    private func rowInk(half: Int, depth: Int, step: Int) -> [Double] {
        var result: [Double] = []
        result.reserveCapacity(2 * depth)
        for row in -depth..<depth {
            var sum = 0.0
            var count = 0
            for column in stride(from: -half, to: half, by: step) {
                sum += Self.ink(level(column, row))
                count += 1
            }
            result.append(sum / Double(max(count, 1)))
        }
        return result
    }

    /// Gerade steht die Schrift, wenn sich Zeilen und Lücken am schärfsten abwechseln. Erst ganze Grad bis 10, dann Viertel.
    private mutating func straighten(around: Int) {
        let step = max(half / 90, 1)
        func sharpness(_ angle: Double) -> Double {
            var page = self
            page.turn(to: angle)
            let rows = page.rowInk(half: half, depth: around, step: step)
            var sum = 0.0
            for (row, next) in zip(rows, rows.dropFirst()) { sum += (next - row) * (next - row) }
            return sum
        }
        func best(_ angles: [Double]) -> Double {
            var winner = (angle: 0.0, value: -1.0)
            for angle in angles {
                let value = sharpness(angle)
                if value > winner.value { winner = (angle: angle, value: value) }
            }
            return winner.angle
        }
        let coarse = best((-10...10).map { Double($0) })
        let fine = best((-4...4).map { coarse + Double($0) * 0.25 })
        turn(to: fine)
    }

    /// Findet die Zeilen an ihrem dichten Teil (Höhe der Kleinbuchstaben) und darunter die gefragte.
    private mutating func findLine(near: Int) -> Bool {
        let close = max(depth - near - 1, 0)..<min(depth + near + 1, profile.count)
        peak = profile[close].max() ?? 0
        guard peak > 0.01 else { return false }
        var found: [Span] = []
        for (row, value) in profile.enumerated() where value > peak * 0.25 {
            if let last = found.last, row - last.end < 3 {
                found[found.count - 1].end = row + 1
            } else {
                found.append(Span(start: row, end: row + 1))
            }
        }
        guard let first = nearest(found) else { return false }
        // Umlautpunkte und Trennlinien sind keine Zeilen.
        let least = Double(found[first].length) * 0.4
        bands = found.filter { Double($0.length) > least }
        guard let own = nearest(bands) else { return false }
        index = own
        top = edge(from: bands[own].start, step: -1) - depth
        bottom = edge(from: bands[own].end, step: 1) - depth
        return lineHeight > 5
    }

    private func nearest(_ bands: [Span]) -> Int? {
        func distance(_ band: Span) -> Int { max(band.start - depth, depth - band.end, 0) }
        return bands.indices.min { distance(bands[$0]) < distance(bands[$1]) }
    }

    /// Von der dichten Reihe nach außen bis zur ersten leeren, sonst bis zur leersten: dort endet die Zeile.
    private func edge(from start: Int, step: Int) -> Int {
        let core = bands[index].length
        var emptiest = min(max(start, 0), profile.count - 1)
        for count in 0..<max(core * 7 / 10, 1) {
            let row = start + step * count
            guard profile.indices.contains(row) else { break }
            if profile[row] < profile[emptiest] { emptiest = row }
            if profile[row] < peak * 0.004 { return row }
        }
        return emptiest
    }

    /// Wörter zwischen zwei Reihen, über die ganze Breite des Fotos.
    private func words(top: Int, bottom: Int) -> [Span] {
        let gap = Double(lineHeight) * 0.17
        var result: [Span] = []
        let first = -Int(centerX) - lineHeight
        for column in first..<(first + photo.width + 2 * lineHeight) {
            var sum = 0.0
            for row in top..<bottom { sum += Self.ink(level(column, row)) }
            guard sum / Double(max(bottom - top, 1)) > 0.012 else { continue }
            if let last = result.last, Double(column - last.end + 1) < gap {
                result[result.count - 1].end = column + 1
            } else {
                result.append(Span(start: column, end: column + 1))
            }
        }
        return result
    }

    /// Nimmt Wörter dazu, solange die Lücke klein genug für dieselbe Zeile ist; Tischkante und Nachbarspalte bleiben draußen.
    private func grown(_ span: Span, over words: [Span]) -> Span {
        let gap = lineHeight * 8 / 5
        var result = span
        for word in words where word.end > result.start && word.start < result.end + gap { result.end = max(result.end, word.end) }
        for word in words.reversed() where word.start < result.end && word.end > result.start - gap {
            result.start = min(result.start, word.start)
        }
        return result
    }

    /// Die Wörter der gefragten Zeile von links nach rechts, nie leer.
    func lineWords() -> [Span]? {
        let all = words(top: top, bottom: bottom)
        let inside = all.filter { $0.end > -half && $0.start < half }
        guard let first = inside.first, let last = inside.last else { return nil }
        let whole = grown(Span(start: first.start, end: last.end), over: all)
        return all.filter { $0.start >= whole.start && $0.end <= whole.end }
    }

    /// Die Zeile darüber (-1, -2 …) oder darunter (1, 2 …) mit ihrer Breite; nil, wenn sie zu weit weg ist. `edgeTop` und `edgeBottom`
    /// begrenzen, was schon im Ausschnitt ist.
    func neighbour(_ step: Int, beside span: Span, above edgeTop: Int, below edgeBottom: Int) -> (top: Int, bottom: Int, span: Span)? {
        let other = index + step
        guard bands.indices.contains(other) else { return nil }
        let upper = edge(from: bands[other].start, step: -1) - depth
        let lower = edge(from: bands[other].end, step: 1) - depth
        guard lower > upper else { return nil }
        if abs(step) == 1 {
            let middle = (top + bottom) / 2
            guard max(middle - upper, lower - middle) <= lineHeight * 3 else { return nil }
            return (upper, lower, grown(span, over: words(top: upper, bottom: lower)))
        }
        // Weiter weg: eine Zeile, die ganz gemessen ist. Auch was dazwischen steht (eine kurze Überschrift), zählt zur Breite.
        guard bands[other].start > lineHeight / 2, bands[other].end < profile.count - lineHeight / 2 else { return nil }
        let first = step < 0 ? upper : edgeBottom
        let last = step < 0 ? edgeTop : lower
        guard last > first, last - first <= lineHeight * 5 else { return nil }
        return (upper, lower, grown(span, over: words(top: first, bottom: last)))
    }

    /// Papier wird weiß, Schrift kräftig. Die Reihenfolge der Töne bleibt: Eine verwischte Zahl sieht weiter verwischt aus.
    /// `isStrong` hebt blasse Schrift stärker vom Papier ab.
    func render(columns: Range<Int>, rows: Range<Int>, isStrong: Bool = false) -> [UInt8] {
        let black: Double = isStrong ? 0.4 : 0.25
        let range: Double = 0.9 - black
        var result: [UInt8] = []
        result.reserveCapacity(columns.count * rows.count)
        for row in rows {
            for column in columns {
                let tone = (level(column, row) - black) / range
                result.append(UInt8(min(max(tone, 0), 1) * 255))
            }
        }
        return result
    }
}

/// Ausschnitt mit seinem Bild, einmal erzeugt.
struct LetterCut: Equatable, Sendable {
    /// Ein Stück des Briefs und sein Bild.
    struct Part: Equatable, Sendable {
        let strip: LetterStrip
        let image: UIImage

        init?(_ strip: LetterStrip?) {
            guard let strip, let picture = strip.image else { return nil }
            self.strip = strip
            image = picture
        }
    }

    /// Die Zeile mit ihrer Umgebung.
    let whole: Part
    /// Dieselbe Stelle noch einmal groß: die Angabe und die Wörter davor. nil, wenn `whole` sie schon groß zeigt.
    let close: Part?

    /// `closeReach`: Breite der vergrößerten Stelle in Zeilenhöhen; nil = keine Vergrößerung.
    init?(image: UIImage, spot: LetterSpot, reach: Int, lines: Int, closeReach: Int? = nil) {
        guard let photo = GrayPhoto(image), let page = StraightPage(photo: photo, line: spot.line),
              let whole = Part(LetterStrip(page: page, spot: spot, reach: reach, lines: lines)) else { return nil }
        self.whole = whole
        guard let closeReach, spot.value != nil,
              let near = LetterStrip(page: page, spot: spot, reach: closeReach, lines: 0, isStrong: true),
              Self.isWorthIt(whole: whole.strip.span, close: near.span) else {
            close = nil
            return
        }
        close = Part(near)
    }

    /// Erst ab anderthalbfacher Größe steht die Stelle ein zweites Mal da.
    static func isWorthIt(whole: CGFloat, close: CGFloat) -> Bool { close > 0 && whole >= close * 1.5 }
}

/// Der Ausschnitt auf einem weißen Zettel, auch im Dunkeln weiß wie das Papier. Darunter, größer, die Stelle, um die es geht.
struct LetterCutout: View {
    @Environment(\.colorSchemeContrast) private var contrast
    let cut: LetterCut

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Style.radius, style: .continuous)
        VStack(alignment: .leading, spacing: 14) {
            // Füllt die Breite; eine kurze Zeile wird nicht riesig.
            picture(cut.whole, tallest: 26, isClose: false)
            if let close = cut.close {
                Rectangle().fill(Color.black.opacity(0.14)).frame(height: 1)
                picture(close, tallest: 38, isClose: true)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 18)
        .background(Color.white, in: shape)
        .overlay { shape.strokeBorder(Style.curb, lineWidth: 1) }
        .padding(.horizontal, Style.gutter)
    }

    /// `tallest`: größte Höhe einer Zeile in Punkten.
    private func picture(_ part: LetterCut.Part, tallest: CGFloat, isClose: Bool) -> some View {
        let strip: LetterStrip = part.strip
        let widest: CGFloat = strip.span * tallest
        return Image(uiImage: part.image)
            .resizable()
            .interpolation(.high)
            .aspectRatio(CGFloat(strip.width) / CGFloat(strip.height), contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    marker(strip.mark, scale: proxy.size.width / CGFloat(strip.width), isClose: isClose)
                }
            }
            // Die Markierung mischt sich nur mit dem Bild darunter.
            .compositingGroup()
            .frame(maxWidth: widest)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Wie mit dem Textmarker: Die Schrift bleibt schwarz und ganz sichtbar. Groß ist das Gelb heller, damit auch eine blasse Zahl
    /// davor zu lesen ist, und eine Linie steht darunter; bei „Kontrast erhöhen“ steht sie überall.
    private func marker(_ mark: CGRect, scale: CGFloat, isClose: Bool) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(Style.light.opacity(isClose ? 0.45 : 0.75))
            .overlay(alignment: .bottom) {
                if isClose || contrast == .increased { Rectangle().fill(Style.onLight).frame(height: 2) }
            }
            .blendMode(.multiply)
            .frame(width: mark.width * scale, height: mark.height * scale)
            .offset(x: mark.minX * scale, y: mark.minY * scale)
    }
}
