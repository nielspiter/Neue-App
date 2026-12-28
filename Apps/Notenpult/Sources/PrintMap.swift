import Accelerate
import Foundation

/// Was auf einem Notenfoto Druck ist und was Papier. Dunkel zählt nur, was feiner ist als seine Umgebung: Ein Schatten, der Tisch
/// oder ein Buchfalz sind große Flächen und fallen heraus, Linien, Hälse und Notenköpfe bleiben. Darum braucht es hier weder
/// gleichmäßiges Licht noch ein gerade gerichtetes Blatt. Ohne Ansicht, damit es prüfbar ist.
struct PrintMap {
    let width: Int
    let height: Int
    private let dark: [Bool]

    /// Eine Notenzeile: Zeilen des Bildes und die Spalten, über die ihre Linien laufen.
    struct Band {
        var top: Int
        var bottom: Int
        let span: ClosedRange<Int>
    }

    /// Gerade `y = a · x + b`.
    private struct Slope {
        let a: Double
        let b: Double
        func at(_ x: Int) -> Double { a * Double(x) + b }
    }

    init(_ map: GrayMap) {
        width = map.width
        height = map.height
        let closed = Self.closed(map)
        var depth = [UInt8](repeating: 0, count: map.pixels.count)
        for i in depth.indices {
            let around = Int(closed[i]), here = Int(map.pixels[i])
            // Am Papier daneben gemessen: Im Schatten ist auch der Druck schwächer.
            guard around > here else { continue }
            let part: Int = 255 * (around - here) / max(around, 20)
            depth[i] = UInt8(min(255, part))
        }
        // Das Korn des Papiers liegt in der Mitte, der kräftigste Druck ganz oben; Linien sind viel blasser als Notenköpfe.
        let grain = GrayMap.level(depth, 0.5), ink = GrayMap.level(depth, 0.995)
        let limit = grain + max(12, (ink - grain) * 18 / 100)
        dark = depth.map { Int($0) > limit }
    }

    /// Erst das Hellste, dann davon das Dunkelste der Umgebung: Feines verschwindet, Flächen und ihre Kanten bleiben.
    private static func closed(_ map: GrayMap) -> [UInt8] {
        let size = 2 * max(3, map.width / 120) + 1
        let rows = UInt(map.height), columns = UInt(map.width), bytes = map.width
        var source = map.pixels
        var bright = [UInt8](repeating: 0, count: source.count)
        var out = [UInt8](repeating: 0, count: source.count)
        source.withUnsafeMutableBytes { a in
            bright.withUnsafeMutableBytes { b in
                out.withUnsafeMutableBytes { c in
                    var from = vImage_Buffer(data: a.baseAddress, height: rows, width: columns, rowBytes: bytes)
                    var middle = vImage_Buffer(data: b.baseAddress, height: rows, width: columns, rowBytes: bytes)
                    var to = vImage_Buffer(data: c.baseAddress, height: rows, width: columns, rowBytes: bytes)
                    _ = vImageMax_Planar8(&from, &middle, nil, 0, 0, numericCast(size), numericCast(size), vImage_Flags(kvImageNoFlags))
                    _ = vImageMin_Planar8(&middle, &to, nil, 0, 0, numericCast(size), numericCast(size), vImage_Flags(kvImageNoFlags))
                }
            }
        }
        return out
    }

    /// Druck an dieser Stelle; außerhalb des Bildes ist Papier.
    private func isDark(_ x: Int, _ y: Int) -> Bool { x >= 0 && x < width && y >= 0 && y < height && dark[y * width + x] }

    /// Anteil dunkler Punkte in einem Rechteck.
    private func share(_ xs: ClosedRange<Int>, _ ys: ClosedRange<Int>) -> Double {
        var count = 0
        for y in ys { for x in xs where isDark(x, y) { count += 1 } }
        return Double(count) / Double(xs.count * ys.count)
    }

    /// Anteil dunkler Punkte je Bildzeile zwischen zwei Spalten.
    func rows(_ columns: Range<Int>) -> [Double] {
        (0..<height).map { y in
            var count = 0
            for x in columns where dark[y * width + x] { count += 1 }
            return Double(count) / Double(max(1, columns.count))
        }
    }

    // MARK: Schieflage

    /// Anstieg der Notenlinien, bis 15 Grad: Entlang der richtigen Richtung liegt der Druck auf wenigen, sehr dunklen Geraden.
    /// `nil` = keine Richtung sticht heraus.
    func slope() -> Double? {
        var points: [(x: Double, y: Double)] = []
        for y in 0..<height { for x in stride(from: 0, to: width, by: 2) where dark[y * width + x] { points.append((Double(x), Double(y))) } }
        guard points.count >= 500 else { return nil }
        let most = 0.27, room = Int(most * Double(width)) + 2
        var counts = [Int32](repeating: 0, count: height + 2 * room)
        func sharpness(_ slope: Double) -> Double {
            for i in counts.indices { counts[i] = 0 }
            for p in points { counts[room + Int(p.y - slope * p.x)] += 1 }
            return counts.reduce(0.0) { $0 + Double($1) * Double($1) }
        }
        // So fein, dass eine Linie vom linken bis zum rechten Rand höchstens zwei Punkte auswandert.
        let step = 2 / Double(width), count = Int(most / step)
        let all = (-count...count).map { sharpness(Double($0) * step) }
        guard let best = all.indices.max(by: { all[$0] < all[$1] }), all[best] >= 1.6 * all.sorted()[all.count / 2] else { return nil }
        return Double(best - count) * step
    }

    /// Wo im gerade gedrehten Bild überall Druck steht (Ursprung = Bildmitte). Einzelne Punkte vom Korn des Papiers zählen nicht, alles ab
    /// der Größe eines Staccato-Punkts schon.
    func box(_ slope: Double) -> CGRect? {
        let tile = 8, angle = atan(slope), c = cos(angle), s = sin(angle)
        var left = Double.infinity, right = -Double.infinity, top = Double.infinity, bottom = -Double.infinity
        for y in stride(from: 0, to: height, by: tile / 2) {
            for x in stride(from: 0, to: width, by: tile / 2) {
                var count = 0
                for row in y..<min(height, y + tile) { for column in x..<min(width, x + tile) where dark[row * width + column] { count += 1 } }
                guard count >= 5 else { continue }
                for (px, py) in [(x, y), (x + tile, y), (x, y + tile), (x + tile, y + tile)] {
                    let dx = Double(px) - Double(width) / 2, dy = Double(py) - Double(height) / 2
                    let u: Double = dx * c + dy * s, v: Double = dy * c - dx * s
                    left = min(left, u)
                    right = max(right, u)
                    top = min(top, v)
                    bottom = max(bottom, v)
                }
            }
        }
        guard right - left > 0.2 * Double(width), bottom - top > 0.02 * Double(height) else { return nil }
        return CGRect(x: left, y: top, width: right - left, height: bottom - top)
    }

    // MARK: Notenzeilen

    /// Druck zwischen zwei leeren Zwischenräumen.
    private struct Strip {
        var top: Int
        var bottom: Int
        /// Spalten, in denen fünf Linien übereinanderliegen; kurz = unter 40 % der Breite, etwa eine halbe letzte Zeile.
        let span: ClosedRange<Int>?
        let isShort: Bool
        var height: Int { bottom - top }
    }

    func staves() -> [Band] {
        let all = strips()
        var out = all.filter { $0.span != nil && !$0.isShort }
        guard !out.isEmpty else { return [] }
        // Eine kurze Zeile zählt, wenn ihre Linien denselben Abstand haben wie die der langen.
        let pitches = out.compactMap { strip in strip.span.flatMap { self.pitch(strip.top..<strip.bottom, $0) } }.sorted()
        if !pitches.isEmpty {
            let usual = pitches[pitches.count / 2]
            for strip in all where strip.isShort {
                guard let span = strip.span, let own = pitch(strip.top..<strip.bottom, span), abs(own - usual) <= 0.2 * usual,
                      tops(strip.top..<strip.bottom, span, own) != nil else { continue }
                out.append(strip)
            }
            out.sort { $0.top < $1.top }
        }
        let staves = out.map(\.top)
        // Taktzahlen, Tempo-Angabe und Liedtext gehören zur nächsten Notenzeile, wenn sie dicht daneben stehen; der Titel nicht.
        for strip in all where !staves.contains(strip.top) {
            let near = out.indices.map { i -> (index: Int, gap: Int) in (i, max(out[i].top - strip.bottom, strip.top - out[i].bottom)) }
            guard let next = near.min(by: { $0.gap < $1.gap }), next.gap * 4 < out[next.index].height else { continue }
            out[next.index].top = min(out[next.index].top, strip.top)
            out[next.index].bottom = max(out[next.index].bottom, strip.bottom)
        }
        return out.compactMap { strip in strip.span.map { Band(top: strip.top, bottom: strip.bottom, span: $0) } }
    }

    private func strips() -> [Strip] {
        let margin = width / 100, least = 0.004 * Double(width - 2 * margin)
        var out: [Strip] = []
        var first: Int?
        var crossings = [Int](repeating: 0, count: width), before = [Bool](repeating: false, count: width)
        dark.withUnsafeBufferPointer { dark in
            for y in 0...height {
                var count = 0
                if y < height { for x in margin..<(width - margin) where dark[y * width + x] { count += 1 } }
                if y < height, Double(count) >= least {
                    if first == nil {
                        first = y
                        for x in 0..<width {
                            crossings[x] = 0
                            before[x] = false
                        }
                    }
                    for x in 0..<width {
                        let now = dark[y * width + x]
                        if now, !before[x] { crossings[x] += 1 }
                        before[x] = now
                    }
                } else if let top = first {
                    let span = Self.span(crossings)
                    let length = Double(span.map { $0.upperBound - $0.lowerBound } ?? 0)
                    out.append(Strip(top: top, bottom: y, span: length > 0.12 * Double(width) ? span : nil, isShort: length <= 0.4 * Double(width)))
                    first = nil
                }
            }
        }
        return out
    }

    /// Längste Folge von Spalten mit mindestens vier Linien; Noten dazwischen dürfen kurz verdecken.
    private static func span(_ crossings: [Int]) -> ClosedRange<Int>? {
        let gap = max(2, crossings.count * 3 / 100)
        var best: ClosedRange<Int>?, from: Int?, last = 0
        for x in crossings.indices where crossings[x] >= 4 {
            if from == nil || x - last > gap { from = x }
            last = x
            if let from, x - from > (best.map { $0.upperBound - $0.lowerBound } ?? 0) { best = from...x }
        }
        return best
    }

    // MARK: Eine Zeile genauer

    func line(_ band: Band) -> StaffLine? {
        let rows = band.top..<band.bottom
        guard let pitch = self.pitch(rows, band.span), let tops = self.tops(rows, band.span, pitch) else { return nil }
        let span = start(band.span, tops, pitch)...band.span.upperBound
        // Viel höher als seine Systeme: Hier hängen mehrere Zeilen zusammen, etwa auf einem schief liegenden Blatt.
        guard Double(rows.count) <= 26 * pitch * Double(tops.count) else { return nil }
        let w = Double(width), left = Double(span.lowerBound), right = Double(span.upperBound + 1)
        // Ganz am Anfang und am Ende steht kein innerer Taktstrich.
        let first: Double = left + 1.5 * pitch, last: Double = right - 1.2 * pitch
        let inner = bars(span, tops, pitch).filter { $0 > first && $0 < last }
        let (over, isWhole) = overhang(rows, span.lowerBound, pitch)
        let number = !isWhole ? nil : tops.first.flatMap { self.number(rows, left: span.lowerBound, over: Int(over), top: $0.at(span.lowerBound), pitch) }
        return StaffLine(pitch: pitch / w, left: left / w, right: right / w, bars: inner.map { $0 / w },
                         free: self.free(span, tops, pitch).map { $0 / w }, ink: self.ink(rows), overhang: number == nil ? over / w : 0, number: number,
                         hasRepeat: hasRepeat(span, tops, pitch))
    }

    /// Wo die Notenlinien wirklich beginnen: Eine Klammer und eine Taktzahl darüber kreuzen eine Spalte auch vier Mal und sehen in `span`
    /// aus wie Linien. Hier müssen in jedem System alle fünf an ihrer Stelle liegen, einen ganzen Linienabstand weit.
    private func start(_ span: ClosedRange<Int>, _ tops: [Slope], _ pitch: Double) -> Int {
        let wide = max(4, Int(pitch)), last = min(span.upperBound, span.lowerBound + Int(6 * pitch))
        func hasLines(_ x: Int) -> Bool {
            tops.allSatisfy { top in
                (0..<5).allSatisfy { line in
                    let y = Int((top.at(x) + Double(line) * pitch).rounded())
                    return (y - 2...y + 2).contains { isDark(x, $0) }
                }
            }
        }
        guard last + wide <= span.upperBound else { return span.lowerBound }
        for x in span.lowerBound...last where hasLines(x) {
            // Blasse Linien dürfen kurz aussetzen.
            if (x..<(x + wide)).filter(hasLines).count * 10 >= wide * 8 {
                // Wenige Bildpunkte sind nur der weiche Rand.
                return Double(x - span.lowerBound) >= 0.5 * pitch ? x : span.lowerBound
            }
        }
        return span.lowerBound
    }

    /// Wie weit Taktzahl und Klammer links vor die Notenlinien ragen, höchstens fünf Linienabstände: So breit ist auch eine große
    /// dreistellige Zahl. Einzelne dunkle Punkte zählen nicht. Reicht der Druck noch weiter, ist es Text, etwa der Name des Instruments
    /// (`isWhole` = `false`): Dann bleiben wie bisher drei Abstände stehen, und nichts davon wird als Taktzahl verschoben.
    private func overhang(_ rows: Range<Int>, _ left: Int, _ pitch: Double) -> (over: Double, isWhole: Bool) {
        let some = max(2, Int(pitch / 2))
        func hasPrint(_ x: Int) -> Bool {
            var count = 0
            for y in rows { for column in x..<min(left, x + some) where isDark(column, y) { count += 1 } }
            return Double(count) >= pitch
        }
        func over(_ reach: Double) -> Double {
            let first = max(0, left - Int(reach * pitch))
            return (first..<max(first, left)).first(where: hasPrint).map { Double(left - $0) } ?? 0
        }
        let far = over(5), edge = left - Int(5 * pitch)
        guard edge > 0, far >= Double(left - edge), hasPrint(edge - 1) else { return (far, true) }
        return (over(3), false)
    }

    /// Steht vor den Linien nur eine Taktzahl, ganz über der obersten Linie? Dann ihr Kasten samt dem Teil, der schon über der Zeile steht.
    /// `nil` = nichts da, oder es ist etwas anderes und bleibt, wo es ist.
    private func number(_ rows: Range<Int>, left: Int, over: Int, top: Double, _ pitch: Double) -> BarNumber? {
        let first = left - over, floor = Int(top - 0.3 * pitch)
        guard over > 0, first >= 0, floor > rows.lowerBound else { return nil }
        // Vor den Linien selbst darf nichts stehen, sonst ist es eine Klammer.
        var beside = 0
        for y in floor..<rows.upperBound { for x in first..<left where isDark(x, y) { beside += 1 } }
        guard Double(beside) < pitch else { return nil }
        let gap = Int(0.7 * pitch), widest = Int(6 * pitch)
        // Was mit der Zeile zusammenhängt, gehört zu ihr, vor allem die Spitze des Schlüssels: Neben einer dreistelligen Zahl reicht sie
        // manchmal bis auf deren Höhe.
        let tied = self.tied(first...(first + widest + gap), rows.lowerBound..<floor)
        func isFree(_ x: Int, _ y: Int) -> Bool { isDark(x, y) && !tied(x, y) }
        guard !(rows.lowerBound..<floor).contains(where: { y in (first..<left).contains { tied($0, y) } }) else { return nil }
        func hasInk(_ y: Int, _ last: Int) -> Bool { (first...last).contains { isFree($0, y) } }
        /// Vom Druck in `known` aus nach oben und unten bis zur ersten leeren Bildzeile: Was erst danach kommt, etwa eine tiefe Note der Zeile
        /// darüber, ist nicht mehr die Zahl.
        func reach(_ last: Int, from known: ClosedRange<Int>) -> ClosedRange<Int> {
            var top = known.lowerBound, bottom = known.upperBound
            while top > rows.lowerBound, hasInk(top - 1, last) { top -= 1 }
            while bottom + 1 < floor, hasInk(bottom + 1, last) { bottom += 1 }
            return top...bottom
        }
        var last = left - 1
        guard let start = (rows.lowerBound..<floor).first(where: { hasInk($0, last) }) else { return nil }
        var height = reach(last, from: start...start)
        for _ in 0..<2 {
            last = left - 1
            var x = left
            while x - last <= gap, x - first <= widest {
                if height.contains(where: { isFree(x, $0) }) { last = x }
                x += 1
            }
            height = reach(last, from: height)
        }
        // Reicht sie bis an die Zeile, berührt sie den Schlüssel: Dann bleibt alles, wo es ist.
        guard height.upperBound < floor - 1, last - first < widest, (0.7 * pitch...3.5 * pitch).contains(Double(height.count)) else { return nil }
        // Eine Ziffer, die den Schlüssel berührt, fehlt sonst: Hängt daneben schon in der oberen Hälfte etwas an der Zeile, bleibt alles stehen.
        let upper = height.lowerBound...(height.lowerBound + height.upperBound) / 2
        guard !upper.contains(where: { y in (last + 1...last + max(1, gap)).contains { tied($0, y) } }) else { return nil }
        // Was an der neuen Stelle darunter liegt, meist die Spitze des Schlüssels.
        var below = Int(top)
        for x in left...(left + last - first + 1) {
            for y in height.lowerBound..<max(height.lowerBound, below) where isDark(x, y) && !(x <= last && y <= height.upperBound) {
                below = y
                break
            }
        }
        let lift = max(0, Double(height.upperBound) + 0.3 * pitch - Double(below))
        // Zwei Punkte Zugabe: der weiche Rand der Ziffern. Der Schlüssel darunter bleibt ganz.
        let right = (last + 1...last + 2).first { x in height.contains { isDark(x, $0) } } ?? last + 3
        let bottom = (height.upperBound + 1...height.upperBound + 3).first { y in (first..<right).contains { isDark($0, y) } } ?? height.upperBound + 3
        let w = Double(width), h = Double(self.height)
        return BarNumber(left: Double(max(0, first - 2)) / w, right: Double(right) / w, top: Double(max(0, height.lowerBound - 2)) / h,
                         bottom: Double(bottom) / h, lift: lift / h)
    }

    /// Der Druck in diesem Fenster, der mit seiner untersten Bildzeile zusammenhängt, auch über Ecken.
    private func tied(_ columns: ClosedRange<Int>, _ rows: Range<Int>) -> (Int, Int) -> Bool {
        let wide = columns.count
        var marks = [Bool](repeating: false, count: wide * rows.count), open: [(x: Int, y: Int)] = []
        func add(_ x: Int, _ y: Int) {
            guard columns.contains(x), rows.contains(y), isDark(x, y) else { return }
            let index = (y - rows.lowerBound) * wide + x - columns.lowerBound
            guard !marks[index] else { return }
            marks[index] = true
            open.append((x, y))
        }
        for x in columns { add(x, rows.upperBound - 1) }
        while let (x, y) = open.popLast() {
            for down in -1...1 { for across in -1...1 { add(x + across, y + down) } }
        }
        let found = marks
        return { x, y in columns.contains(x) && rows.contains(y) && found[(y - rows.lowerBound) * wide + x - columns.lowerBound] }
    }

    /// Häufigster Abstand von einem dunklen Anfang zum nächsten darunter.
    private func pitch(_ rows: Range<Int>, _ span: ClosedRange<Int>) -> Double? {
        var counts = [Int](repeating: 0, count: 202)
        for x in stride(from: span.lowerBound, through: span.upperBound, by: 2) {
            var last: Int?
            for y in rows where isDark(x, y) && !isDark(x, y - 1) {
                if let last, y - last >= 3, y - last < 200 { counts[y - last] += 1 }
                last = y
            }
        }
        // Zwei benachbarte Abstände zusammen: Der wahre liegt meist dazwischen.
        var best = 0, sum = 0
        for gap in 3..<200 {
            let both: Int = counts[gap] + counts[gap + 1]
            if both > sum {
                best = gap
                sum = both
            }
        }
        guard sum > 0 else { return nil }
        return Double(best) + Double(counts[best + 1]) / Double(sum)
    }

    /// Lage der obersten Linie jedes Systems der Zeile, auch wenn das Blatt etwas schief liegt. `nil` = nicht sicher zu finden.
    private func tops(_ rows: Range<Int>, _ span: ClosedRange<Int>, _ pitch: Double) -> [Slope]? {
        let slack: Double = 0.22 * pitch + 0.6, thick: Double = 0.45 * pitch + 1
        var found: [(x: Int, tops: [Double])] = []
        for x in stride(from: span.lowerBound, through: span.upperBound, by: 3) {
            var middles: [Double] = []
            var start: Int?
            for y in rows.lowerBound...rows.upperBound {
                if y < rows.upperBound, isDark(x, y) {
                    if start == nil { start = y }
                } else if let from = start {
                    // Dickes ist keine Linie, sondern eine Note.
                    if Double(y - from) <= thick { middles.append(Double(from + y - 1) / 2) }
                    start = nil
                }
            }
            var tops: [Double] = [], i = 0
            while i + 4 < middles.count {
                var isStaff = true
                for k in i..<(i + 4) {
                    let gap: Double = middles[k + 1] - middles[k]
                    if abs(gap - pitch) > slack { isStaff = false }
                }
                if isStaff { tops.append(middles[i]) }
                i += isStaff ? 5 : 1
            }
            if !tops.isEmpty { found.append((x, tops)) }
        }
        // Die häufigste Zahl von Systemen gilt für die ganze Zeile.
        var usual = 0, clear: [(x: Int, tops: [Double])] = []
        for count in Set(found.map { $0.tops.count }).sorted() {
            let same = found.filter { $0.tops.count == count }
            if same.count > clear.count {
                usual = count
                clear = same
            }
        }
        guard clear.count >= 12 else { return nil }
        var slopes: [Slope] = []
        for j in 0..<usual {
            let points = clear.map { entry -> (x: Double, y: Double) in (x: Double(entry.x), y: entry.tops[j]) }
            guard let slope = Self.fit(points) else { return nil }
            // Liegt das Blatt sehr schief oder ist es gewölbt, passt keine Gerade: Dann ist nichts sicher.
            let close = points.filter { abs($0.y - slope.a * $0.x - slope.b) <= 0.6 * pitch }.count
            guard abs(slope.a) <= 0.09, close * 10 >= points.count * 7 else { return nil }
            slopes.append(slope)
        }
        return slopes
    }

    private static func fit(_ all: [(x: Double, y: Double)]) -> Slope? {
        var points = all
        var a = 0.0, b = 0.0
        for _ in 0..<4 {
            guard points.count >= 12 else { return nil }
            let n = Double(points.count)
            var sumX = 0.0, sumY = 0.0
            for p in points {
                sumX += p.x
                sumY += p.y
            }
            let meanX = sumX / n, meanY = sumY / n
            var over = 0.0, under = 0.0
            for p in points {
                over += (p.x - meanX) * (p.y - meanY)
                under += (p.x - meanX) * (p.x - meanX)
            }
            guard under > 0 else { return nil }
            a = over / under
            b = meanY - a * meanX
            let line = Slope(a: a, b: b)
            func miss(_ p: (x: Double, y: Double)) -> Double { abs(p.y - line.a * p.x - line.b) }
            var error = 0.0
            for p in points { error += miss(p) }
            let limit = max(1.2, 2 * error / n)
            points = points.filter { miss($0) <= limit }
        }
        return Slope(a: a, b: b)
    }

    /// Taktstriche: ohne Lücke von der obersten bis zur untersten Linie, nicht darüber oder darunter hinaus (das wäre ein Notenhals), und
    /// daneben stehen nur die Linien. Doppelstriche zählen einmal.
    private func bars(_ span: ClosedRange<Int>, _ tops: [Slope], _ pitch: Double) -> [Double] {
        guard let firstTop = tops.first else { return [] }
        let middle = firstTop.at((span.lowerBound + span.upperBound) / 2)
        var out: [Double] = []
        var run: (from: Int, to: Int)?
        let pause = Int(max(2, 0.6 * pitch))
        for x in span where isBar(x, tops, pitch, middle) {
            if let now = run, x - now.to <= pause {
                run = (now.from, x)
            } else {
                if let now = run { out.append(Double(now.from + now.to) / 2) }
                run = (x, x)
            }
        }
        if let now = run { out.append(Double(now.from + now.to) / 2) }
        return out
    }

    private func isBar(_ x: Int, _ tops: [Slope], _ pitch: Double, _ middle: Double) -> Bool {
        let near = max(1, Int((0.5 * pitch).rounded())), far = max(near + 1, Int((0.95 * pitch).rounded()))
        for (index, top) in tops.enumerated() {
            let start = top.at(x), end = start + 4 * pitch
            // Der Strich steht senkrecht auf den Linien: Liegt das Blatt schief, wandert er mit.
            func column(_ y: Double) -> Int { x - Int((top.a * (y - middle)).rounded()) }
            func isInk(_ y: Int, _ x: Int) -> Bool { isDark(x - 1, y) || isDark(x, y) || isDark(x + 1, y) }
            let from = Int(start.rounded()), to = Int(end.rounded())
            guard from >= 0, to < height, to > from else { return false }
            let missing = (from...to).filter { !isInk($0, column(Double($0))) }.count
            guard Double(missing) <= 0.03 * Double(to - from + 1) else { return false }
            let skip = Int((0.35 * pitch).rounded()), reach = Int((0.8 * pitch).rounded())
            if reach > skip {
                if index == 0, (skip..<reach).contains(where: { isInk(from - 1 - $0, column(start)) }) { return false }
                if index == tops.count - 1, (skip..<reach).contains(where: { isInk(to + 1 + $0, column(end)) }) { return false }
            }
            for space in 0..<4 {
                let first: Double = start + (Double(space) + 0.25) * pitch
                let above = Int(first.rounded(.up)), below = Int(first + 0.5 * pitch)
                let here = column(first + 0.25 * pitch)
                guard above <= below else { continue }
                if share((here - far)...(here - near), above...below) > 0.2 { return false }
                if share((here + near)...(here + far), above...below) > 0.2 { return false }
            }
        }
        return true
    }

    /// Wiederholungszeichen: zwei gleiche Punkte genau übereinander, über und unter der Mittellinie, und daneben ein dicker Strich oder
    /// zwei Striche über alle fünf Linien. Beides zusammen gibt es sonst nirgends in Noten.
    private func hasRepeat(_ span: ClosedRange<Int>, _ tops: [Slope], _ pitch: Double) -> Bool {
        let reach = Int((2.4 * pitch).rounded(.up)), half = max(0, Int(0.12 * pitch))
        for top in tops {
            func middle(_ x: Int, _ space: Int) -> Int { Int((top.at(x) + (Double(space) + 0.5) * pitch).rounded()) }
            /// Druck in der Mitte eines Zwischenraums (0 = oberster).
            func share(_ x: Int, _ space: Int) -> Double {
                let y = middle(x, space)
                return self.share((x - half)...(x + half), (y - half)...(y + half))
            }
            /// Von wo bis wo der Punkt an dieser Stelle reicht; `nil` = zu schmal oder zu breit für einen.
            func dot(_ x: Int, _ space: Int) -> ClosedRange<Int>? {
                guard share(x, space) >= 0.7 else { return nil }
                let y = middle(x, space)
                var from = x, to = x
                while from > x - reach, isDark(from - 1, y) { from -= 1 }
                while to < x + reach, isDark(to + 1, y) { to += 1 }
                return (0.2 * pitch...0.8 * pitch).contains(Double(to - from + 1)) ? from...to : nil
            }
            /// Ein Strich über alle fünf Linien; er steht senkrecht auf ihnen, auch wenn das Blatt schief liegt.
            func isLine(_ x: Int) -> Bool {
                let from = Int(top.at(x).rounded()), to = Int((top.at(x) + 4 * pitch).rounded())
                guard from < to else { return false }
                let missing = (from...to).filter { y in
                    let column = x - Int((top.a * (Double(y) - top.at(x) - 2 * pitch)).rounded())
                    return !isDark(column - 1, y) && !isDark(column, y) && !isDark(column + 1, y)
                }.count
                return Double(missing) <= 0.05 * Double(to - from + 1)
            }
            /// Dick, oder zwei nebeneinander. Ein einzelner dünner Strich ist mit seinem Spielraum höchstens vier Punkte breit.
            func isDouble(_ xs: ClosedRange<Int>) -> Bool {
                var runs = 0, length = 0, longest = 0
                for x in xs {
                    if isLine(x) {
                        length += 1
                        if length == 1 { runs += 1 }
                        longest = max(longest, length)
                    } else {
                        length = 0
                    }
                }
                return runs >= 2 || Double(longest) >= 0.33 * pitch + 2
            }
            for x in span where share(x, 0) <= 0.3 && share(x, 3) <= 0.3 {
                guard let above = dot(x, 1), let below = dot(x, 2) else { continue }
                let shift = abs(above.lowerBound + above.upperBound - below.lowerBound - below.upperBound), wider = abs(above.count - below.count)
                guard Double(shift) <= 0.4 * pitch, Double(wider) <= 0.25 * pitch else { continue }
                if isDouble((below.lowerBound - reach)...(below.lowerBound - 1)) || isDouble((below.upperBound + 1)...(below.upperBound + reach)) { return true }
            }
        }
        return false
    }

    /// Stellen ohne Noten, Hälse, Balken und Bögen, mindestens einen Drittel-Linienabstand breit.
    private func free(_ span: ClosedRange<Int>, _ tops: [Slope], _ pitch: Double) -> [Double] {
        func isEmpty(_ x: Int, _ from: Double, _ to: Double) -> Bool {
            let first = Int(from.rounded(.up)), last = Int(to)
            return first > last || !(first...last).contains { isDark(x, $0) }
        }
        func isFree(_ x: Int) -> Bool {
            for (index, top) in tops.enumerated() {
                let start = top.at(x)
                for space in 0..<4 {
                    let first: Double = start + (Double(space) + 0.3) * pitch
                    if !isEmpty(x, first, first + 0.4 * pitch) { return false }
                }
                let above: Double = index == 0 ? start - 1.6 * pitch : tops[index - 1].at(x) + 4.3 * pitch
                if !isEmpty(x, above, start - 0.3 * pitch) { return false }
                if index == tops.count - 1, !isEmpty(x, start + 4.3 * pitch, start + 5.6 * pitch) { return false }
            }
            return true
        }
        var out: [Double] = [], from: Int?
        for x in span.lowerBound...(span.upperBound + 1) {
            if x <= span.upperBound, isFree(x) {
                if from == nil { from = x }
            } else if let start = from {
                if Double(x - start) >= pitch / 3 { out.append(Double(start + x) / 2) }
                from = nil
            }
        }
        return out
    }

    private func ink(_ rows: Range<Int>) -> [ClosedRange<Double>?] {
        let count = 120
        var tops = [Int](repeating: Int.max, count: count), bottoms = [Int](repeating: -1, count: count)
        for y in rows {
            for x in 0..<width where dark[y * width + x] {
                let column = x * count / width
                tops[column] = min(tops[column], y)
                bottoms[column] = y + 1
            }
        }
        let h = Double(height)
        return (0..<count).map { column -> ClosedRange<Double>? in
            guard bottoms[column] >= 0 else { return nil }
            let top: Double = Double(tops[column]) / h, bottom: Double = Double(bottoms[column]) / h
            return top...bottom
        }
    }
}
