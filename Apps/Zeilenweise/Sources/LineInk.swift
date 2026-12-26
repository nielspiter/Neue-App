import Accelerate
import CoreGraphics
import Foundation

/// Kleine Graustufenfläche: 255 = hier liegt Tinte der Zeile.
struct InkArea {
    var width = 0
    var height = 0
    var values: [UInt8] = []
    var isEmpty: Bool { values.isEmpty }

    /// Auf eine andere Größe gebracht, weich gerechnet.
    func scaled(width newWidth: Int, height newHeight: Int) -> [UInt8] {
        guard width > 0, height > 0, values.count == width * height else { return [] }
        guard newWidth > 0, newHeight > 0 else { return [] }
        var input = values
        var out = [UInt8](repeating: 0, count: newWidth * newHeight)
        let error = input.withUnsafeMutableBytes { a in
            out.withUnsafeMutableBytes { b -> vImage_Error in
                var source = vImage_Buffer(data: a.baseAddress, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width)
                var target = vImage_Buffer(data: b.baseAddress, height: vImagePixelCount(newHeight), width: vImagePixelCount(newWidth), rowBytes: newWidth)
                return vImageScale_Planar8(&source, &target, nil, vImage_Flags(kvImageNoFlags))
            }
        }
        guard error == kvImageNoError else { return [] }
        return out
    }
}

/// Welche Tinte gehört zu einer Zeile? Findet Ober- und Unterlängen ganz und deckt Reste der Nachbarzeilen weich mit der Farbe des
/// Papiers ab. Gerechnet wird auf dem iPhone, außerhalb des Hauptfadens, an einer kleinen Fassung des Streifens.
enum LineInk {
    struct Found {
        /// Papier über den Strichen der Nachbarzeilen; `nil`, wenn keine hineinragen.
        let patch: CGImage?
        /// Bereich des Fotos, den `patch` abdeckt (Anteil der Seitenhöhe).
        let patchTop: Double
        let patchBottom: Double
        /// An der Tinte ausgerichteter Ausschnitt (Anteil der Seitenhöhe).
        let top: Double
        let bottom: Double
        /// Oberster und unterster Punkt der Tinte je Spalte, als Anteil der Ausschnitthöhe.
        let columns: [ClosedRange<Double>?]
        /// Wo Tinte dieser Zeile liegt (255, am Rand weich), im selben Ausschnitt.
        let own: InkArea
    }

    /// Mehr Bildpunkte braucht das Suchen nicht.
    static let maxWidth = 1000

    /// `rows`: so viele Zeilen stehen zwischen `top` und `bottom`. `nil`, wenn sich keine Tinte sicher abhebt.
    static func find(in page: CGImage, top: Double, bottom: Double, rows: Int = 1) -> Found? {
        let full = Double(page.height)
        let line = (bottom - top) * full / Double(max(1, rows))
        let from = max(0, (top * full - 0.75 * line).rounded(.down))
        let to = min(full, (bottom * full + 0.75 * line).rounded(.up))
        guard line >= 8, to - from >= 8, page.width >= 8 else { return nil }
        let place = CGRect(x: 0, y: from, width: Double(page.width), height: to - from)
        guard let part = page.cropping(to: place) else { return nil }
        let scale = min(1, Double(maxWidth) / Double(page.width))
        let width = max(8, Int((Double(page.width) * scale).rounded()))
        let height = max(8, Int(((to - from) * scale).rounded()))
        let size = line * scale
        guard size >= 8, let pixels = colors(part, width: width, height: height) else { return nil }
        guard let mask = inkMask(pixels, width: width, height: height, size: size) else { return nil }

        let upper = top * full * scale - from * scale
        let lower = bottom * full * scale - from * scale
        let parts = split(mask, width: width, height: height, upper: upper, lower: lower, size: size)
        guard let ink = extent(parts.own, width: width, height: height, from: upper - 0.4 * size, to: lower + 0.4 * size) else { return nil }
        let rand = 0.06 * size
        let need = lower - upper + (LineGeometry.windowHeight - 1) * size
        let window = LineGeometry.window(from: ink.lowerBound - rand, to: ink.upperBound + rand, least: need, limit: Double(height))
        let area = keep(parts.own, width: width, height: height, window: window)
        let patch = cover(pixels, mask: mask, own: parts.own, foreign: parts.foreign, width: width, height: height, size: size)
        return Found(patch: patch, patchTop: from / full, patchBottom: to / full,
                     top: (from + window.lowerBound / scale) / full, bottom: (from + window.upperBound / scale) / full,
                     columns: columns(parts.own, width: width, height: height, window: window), own: area)
    }

    // MARK: Tinte finden

    private static func colors(_ image: CGImage, width: Int, height: Int) -> [UInt8]? {
        var pixels = [UInt8](repeating: 255, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .high
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? pixels : nil
    }

    /// 1 = Tinte: deutlich dunkler als das Papier ringsum.
    private static func inkMask(_ pixels: [UInt8], width: Int, height: Int, size: Double) -> [UInt8]? {
        let count = width * height
        var gray = [UInt8](repeating: 0, count: count)
        for i in 0..<count {
            let sum = Int(pixels[4 * i]) + Int(pixels[4 * i + 1]) + Int(pixels[4 * i + 2])
            gray[i] = UInt8(sum / 3)
        }
        let kernel = 2 * max(6, Int(size / 8)) + 1
        guard let smooth = blur(gray, width: width, height: height, kernel: 3),
              let light = grow(smooth, width: width, height: height, kernel: kernel),
              let paper = blur(light, width: width, height: height, kernel: kernel) else { return nil }
        var histogram = [Int](repeating: 0, count: 256)
        for i in 0..<count {
            let share = 255 * Int(gray[i]) / max(1, Int(paper[i]))
            let depth = max(0, 255 - share)
            gray[i] = UInt8(depth)
            histogram[depth] += 1
        }
        let strength = InkMask.strength(of: histogram, count: count)
        // Hebt sich fast nichts ab, bleibt der einfache Streifen.
        guard strength >= 16 else { return nil }
        let limit = Int(0.35 * Double(strength))
        var covered = 0
        for i in 0..<count {
            let isInk = Int(gray[i]) > limit
            gray[i] = isInk ? 1 : 0
            if isInk { covered += 1 }
        }
        guard covered > 0, Double(covered) < InkMask.maxCoverage * Double(count) else { return nil }
        return gray
    }

    // MARK: Eigene und fremde Striche

    private struct Shape {
        var pixels: [Int] = []
        var minX = Int.max, maxX = 0, minY = Int.max, maxY = 0
        /// Bildpunkte zwischen Ober- und Unterkante der Zeile, in ihrer Mitte und weit darüber oder darunter.
        var inside = 0, core = 0, far = 0
        var coreTop = Int.max, coreBottom = 0
    }

    /// Trennt die Tinte dieser Zeile (`own`) von der ihrer Nachbarn (`foreign`). `upper` und `lower`: Kanten der Zeile, `size`: Höhe
    /// einer einzelnen Zeile, alles in Bildpunkten.
    static func split(_ mask: [UInt8], width: Int, height: Int, upper: Double, lower: Double, size: Double) -> (own: [UInt8], foreign: [UInt8]) {
        var own = [UInt8](repeating: 0, count: mask.count)
        var foreign = own
        var seen = own
        var specks: [Shape] = [], tops: [Shape] = [], feet: [Shape] = []
        let core = (upper + 0.2 * size)..<(lower - 0.2 * size)
        let farUp = upper - 0.45 * size, farDown = lower + 0.45 * size

        for start in mask.indices where mask[start] == 1 && seen[start] == 0 {
            var shape = Shape()
            shape.pixels = [start]
            seen[start] = 1
            var next = 0
            while next < shape.pixels.count {
                let place = shape.pixels[next]
                next += 1
                let x = place % width, row = place / width, y = Double(row)
                shape.minX = min(shape.minX, x); shape.maxX = max(shape.maxX, x)
                shape.minY = min(shape.minY, row); shape.maxY = max(shape.maxY, row)
                if y >= upper && y < lower { shape.inside += 1 }
                if core.contains(y) {
                    shape.core += 1
                    shape.coreTop = min(shape.coreTop, row); shape.coreBottom = max(shape.coreBottom, row)
                }
                if y < farUp || y >= farDown { shape.far += 1 }
                for ny in max(0, row - 1)...min(height - 1, row + 1) {
                    for nx in max(0, x - 1)...min(width - 1, x + 1) {
                        let other = ny * width + nx
                        if mask[other] == 1 && seen[other] == 0 { seen[other] = 1; shape.pixels.append(other) }
                    }
                }
            }
            // Dunkler Rand der Seite, kein Strich.
            if isPageEdge(shape, width: width) {
                for place in shape.pixels { foreign[place] = 1 }
                continue
            }
            switch belongs(shape, upper: upper, lower: lower, size: size) {
            case .own:
                for place in shape.pixels { own[place] = 1 }
                let isLow = Double(shape.minY) > lower - 0.4 * size
                if isLow, Double(shape.maxX - shape.minX) > 0.5 * size { feet.append(shape) }
                if shape.core == 0, Double(shape.maxY) < (upper + lower) / 2 { tops.append(shape) }
            case .foreign: for place in shape.pixels { foreign[place] = 1 }
            case .speck: specks.append(shape)
            case .both:
                var mine = share(shape, width: width, height: height, middle: (upper + lower) / 2, core: core, farUp: farUp, farDown: farDown)
                dropEnds(of: shape, &mine, width: width, height: height, upper: upper, lower: lower, size: size)
                for (index, place) in shape.pixels.enumerated() {
                    if mine[index] { own[place] = 1 } else { foreign[place] = 1 }
                }
            }
        }
        // Breiter Bogen am Fuß der Zeile, über dem kaum eigene Schrift steht: gehört zur nächsten Zeile.
        for shape in feet where !hangsBelow(own, shape, size: size, width: width) {
            for place in shape.pixels { own[place] = 0; foreign[place] = 1 }
        }
        // Das abgesetzte Ende einer Unterlänge der Zeile darüber ist kein Bogen dieser Zeile.
        let reach = max(2, Int(0.12 * size))
        for shape in tops where touches(foreign, shape, reach: reach, width: width) {
            for place in shape.pixels { own[place] = 0; foreign[place] = 1 }
        }
        dropLoneDots(&own, &foreign, width: width, height: height, size: size)
        addSmall(specks, to: &own, foreign: foreign, width: width, height: height, upper: upper, lower: lower, core: core, size: size)
        dropLeadingDots(&own, &foreign, width: width, height: height, size: size)
        return (own, foreign)
    }

    /// Verbundene Striche zweier Zeilen: Ein loses Stück, das nur oben hereinhängt oder unten an der Nachbarzeile endet, gehört ihr.
    private static func dropEnds(of shape: Shape, _ mine: inout [Bool], width: Int, height: Int, upper: Double, lower: Double, size: Double) {
        guard mine.contains(true), mine.contains(false) else { return }
        var index: [Int: Int] = [:]
        index.reserveCapacity(shape.pixels.count)
        for (i, place) in shape.pixels.enumerated() { index[place] = i }
        var seen = mine.map { !$0 }
        for start in mine.indices where !seen[start] {
            var part = [start], next = 0
            var top = height, bottom = 0, contact = -1
            seen[start] = true
            while next < part.count {
                let place = shape.pixels[part[next]]
                next += 1
                let x = place % width, row = place / width
                top = min(top, row)
                bottom = max(bottom, row)
                for ny in max(0, row - 1)...min(height - 1, row + 1) {
                    for nx in max(0, x - 1)...min(width - 1, x + 1) {
                        guard let other = index[ny * width + nx] else { continue }
                        if !mine[other] { contact = max(contact, row) } else if !seen[other] { seen[other] = true; part.append(other) }
                    }
                }
            }
            let high = Double(bottom - top)
            let isFromAbove = Double(top) < upper && Double(bottom) < upper + 0.4 * size && high > 0.12 * size
            let isFromBelow = Double(top) > lower - 0.45 * size && contact > bottom - 3 && high > 0.1 * size
            guard isFromAbove || isFromBelow else { continue }
            // Erst nach dem Zählen umtragen: `mine` entscheidet oben über die Berührung.
            for i in part { mine[i] = false }
        }
    }

    /// Steht dicht über dieser Form genug eigene Schrift, an der sie als Unterlänge hängen kann?
    private static func hangsBelow(_ own: [UInt8], _ shape: Shape, size: Double, width: Int) -> Bool {
        let reach = Int(0.25 * size), side = Int(0.1 * size)
        let left = max(0, shape.minX - side), right = min(width - 1, shape.maxX + side)
        var count = 0
        for y in max(0, shape.minY - reach)..<shape.minY {
            for x in left...right where own[y * width + x] == 1 { count += 1 }
        }
        return 5 * count >= shape.pixels.count
    }

    /// Spalten mit Tinte, zusammenhängend: von … bis, beide eingeschlossen.
    private static func inkRuns(_ own: [UInt8], width: Int) -> [(from: Int, to: Int)] {
        var isInked = [Bool](repeating: false, count: width)
        for place in own.indices where own[place] == 1 { isInked[place % width] = true }
        var runs: [(from: Int, to: Int)] = []
        for x in 0..<width where isInked[x] {
            if let last = runs.last, last.to == x - 1 { runs[runs.count - 1].to = x } else { runs.append((from: x, to: x)) }
        }
        return runs
    }

    /// Kleine Punkte links vor dem ersten Wort sind Flecken des Papiers, kein Satzzeichen.
    private static func dropLeadingDots(_ own: inout [UInt8], _ foreign: inout [UInt8], width: Int, height: Int, size: Double) {
        guard width > 0 else { return }
        let runs = inkRuns(own, width: width)
        func isDot(_ index: Int) -> Bool { Double(runs[index].to - runs[index].from) < 0.15 * size }
        var last = 0
        while last + 1 < runs.count, isDot(last), Double(runs[last + 1].from - runs[last].to) <= 0.3 * size { last += 1 }
        guard last + 1 < runs.count, isDot(last) else { return }
        let left = runs[0].from, right = runs[last].to
        guard Double(right - left) < 0.6 * size else { return }
        var places: [Int] = []
        for y in 0..<height {
            for x in left...right where own[y * width + x] == 1 { places.append(y * width + x) }
        }
        guard let first = places.first, let end = places.last, Double(end / width - first / width) < 0.25 * size else { return }
        for place in places { own[place] = 0; foreign[place] = 1 }
    }

    /// Ein kleiner Fleck, neben dem weit und breit keine Schrift dieser Zeile steht (Tintenpunkt am Seitenrand), gehört nicht zu ihr.
    private static func dropLoneDots(_ own: inout [UInt8], _ foreign: inout [UInt8], width: Int, height: Int, size: Double) {
        guard width > 0 else { return }
        let reach = Int(0.9 * size)
        let limit = Int(0.3 * size)
        let runs = inkRuns(own, width: width)
        guard runs.count > 1 else { return }
        for index in runs.indices {
            let run = runs[index]
            guard run.to - run.from < limit else { continue }
            if index > 0, run.from - runs[index - 1].to <= reach { continue }
            if index + 1 < runs.count, runs[index + 1].from - run.to <= reach { continue }
            var places: [Int] = []
            for y in 0..<height {
                for x in run.from...run.to where own[y * width + x] == 1 { places.append(y * width + x) }
            }
            guard let first = places.first, let last = places.last, last / width - first / width < limit else { continue }
            for place in places { own[place] = 0; foreign[place] = 1 }
        }
    }

    private static func isPageEdge(_ shape: Shape, width: Int) -> Bool {
        let rim = Int(0.02 * Double(width))
        if shape.maxX == width - 1 { return shape.minX >= width - 1 - rim }
        return shape.minX == 0 && shape.maxX <= rim
    }

    /// Liegt dicht über oder neben dem oberen Ende dieser Form ein fremder Strich?
    private static func touches(_ foreign: [UInt8], _ shape: Shape, reach: Int, width: Int) -> Bool {
        let left = max(0, shape.minX - reach), right = min(width - 1, shape.maxX + reach)
        for y in max(0, shape.minY - reach)...shape.minY {
            for x in left...right where foreign[y * width + x] == 1 { return true }
        }
        return false
    }

    /// Punkte, Kommas und Bruchstücke dünner Buchstaben gehören dazu, wenn sie nah bei der Schrift stehen. Einzelne Flecken nicht, auch
    /// nicht, was dicht an fremden Strichen oder unter der Schrift ohne Berührung liegt.
    private static func addSmall(_ specks: [Shape], to own: inout [UInt8], foreign: [UInt8], width: Int, height: Int, upper: Double, lower: Double,
                                 core: Range<Double>, size: Double) {
        guard !specks.isEmpty, width > 0 else { return }
        var isInked = [Bool](repeating: false, count: width)
        for place in own.indices where own[place] == 1 { isInked[place % width] = true }
        let kernel = 2 * max(1, Int(0.12 * size)) + 1
        guard let nearOwn = grow(own, width: width, height: height, kernel: kernel),
              let nearForeign = grow(foreign, width: width, height: height, kernel: kernel) else { return }
        for shape in specks where shape.pixels.count >= 3 {
            let total = shape.pixels.reduce(0) { $0 + $1 / width }
            let middle = Double(total) / Double(shape.pixels.count)
            guard middle >= upper, middle < lower else { continue }
            let isBesideOwn = shape.pixels.contains { nearOwn[$0] == 1 }
            let isBesideForeign = shape.pixels.contains { nearForeign[$0] == 1 }
            guard isBesideOwn || (!isBesideForeign && middle <= core.upperBound) else { continue }
            let isLetter = Double(shape.pixels.count) >= 0.001 * size * size && core.contains(middle)
            let reach = Int((isLetter ? 0.9 : 0.35) * size)
            let left = max(0, shape.minX - reach), right = min(width - 1, shape.maxX + reach)
            guard isInked[left...right].contains(true) else { continue }
            for place in shape.pixels { own[place] = 1 }
        }
    }

    private enum Owner { case own, foreign, both, speck }

    private static func belongs(_ shape: Shape, upper: Double, lower: Double, size: Double) -> Owner {
        let total = Double(shape.pixels.count)
        let top = Double(shape.minY), bottom = Double(shape.maxY)
        if total < 0.003 * size * size {
            // Sprenkel im Papier bleiben, kleine Reste außerhalb der Zeile nicht.
            return bottom < upper - 0.1 * size || top >= lower - 0.05 * size ? .foreign : .speck
        }
        // Hängt von weit oben herein und endet früh: Unterlänge der Zeile darüber. So weit hinauf reicht kein Bogen und kein Punkt dieser Zeile.
        if top < upper - 0.12 * size, bottom < upper + 0.35 * size, bottom - top > 0.3 * size { return .foreign }
        let isInside = Double(shape.inside) >= 0.5 * total
        if shape.core == 0 {
            // Oben: Punkte und Bögen dieser Zeile. Unten: nur schmale Satzzeichen; breite Bögen gehören zur nächsten Zeile.
            let isAbove = bottom < (upper + lower) / 2
            let isComma = top < lower - 0.25 * size && Double(shape.maxX - shape.minX) <= 0.3 * size
            return isInside && (isAbove || isComma) ? .own : .foreign
        }
        if shape.far == 0 { return isInside || Double(shape.core) >= 0.3 * total ? .own : .foreign }
        // Ein Strich der Nachbarzeile, der nur ein Stück hineinragt.
        let reach = Double(shape.coreBottom - shape.coreTop)
        let isShallow = reach < 0.75 * (lower - upper - 0.4 * size)
        if Double(shape.core) < 0.2 * total, shape.far > shape.core, isShallow { return .foreign }
        return .both
    }

    /// Verbundene Striche zweier Zeilen: Von beiden Seiten wird den Strichen gefolgt, bis man sich trifft. Oben hängen fast immer
    /// Unterlängen der Zeile darüber herein, unten die eigenen: Dort kommt jeweils die Zeile schneller voran, der sie gehören.
    private static func share(_ shape: Shape, width: Int, height: Int, middle: Double, core: Range<Double>, farUp: Double, farDown: Double) -> [Bool] {
        var index: [Int: Int] = [:]
        index.reserveCapacity(shape.pixels.count)
        for (i, place) in shape.pixels.enumerated() { index[place] = i }
        /// 0 = offen, 1 = diese Zeile, 2 = Zeile darüber, 3 = Zeile darunter
        var owner = [UInt8](repeating: 0, count: shape.pixels.count)
        var waiting: [[(Int, UInt8)]] = [[], [], [], []]
        for (i, place) in shape.pixels.enumerated() {
            let y = Double(place / width)
            if core.contains(y) { waiting[0].append((i, 1)) } else if y < farUp { waiting[0].append((i, 2)) } else if y >= farDown { waiting[0].append((i, 3)) }
        }
        var step = 0, idle = 0
        while idle < 4 {
            let current = waiting[step % 4]
            waiting[step % 4] = []
            idle = current.isEmpty ? idle + 1 : 0
            for (i, who) in current where owner[i] == 0 {
                owner[i] = who
                let place = shape.pixels[i]
                let x = place % width, row = place / width
                let isUpper = Double(row) < middle
                let cost: Int
                switch who {
                case 1: cost = isUpper ? 3 : 1
                case 2: cost = 1
                default: cost = 3
                }
                for ny in max(0, row - 1)...min(height - 1, row + 1) {
                    for nx in max(0, x - 1)...min(width - 1, x + 1) {
                        guard let other = index[ny * width + nx], owner[other] == 0 else { continue }
                        waiting[(step + cost) % 4].append((other, who))
                    }
                }
            }
            step += 1
        }
        return owner.map { $0 == 1 }
    }

    // MARK: Ausschnitt

    /// Oberste und unterste Reihe mit Tinte der Zeile.
    private static func extent(_ own: [UInt8], width: Int, height: Int, from: Double, to: Double) -> ClosedRange<Double>? {
        let first = max(0, Int(from)), last = min(height, Int(to.rounded(.up)))
        guard first < last else { return nil }
        var top: Int?, bottom = 0
        for y in first..<last {
            var count = 0
            for x in 0..<width where own[y * width + x] == 1 { count += 1 }
            guard count >= 2 else { continue }
            if top == nil { top = y }
            bottom = y + 1
        }
        guard let top else { return nil }
        return Double(top)...Double(bottom)
    }

    private static func columns(_ own: [UInt8], width: Int, height: Int, window: ClosedRange<Double>) -> [ClosedRange<Double>?] {
        let high = max(1, window.upperBound - window.lowerBound)
        var first = [Int](repeating: -1, count: width), last = first
        for y in max(0, Int(window.lowerBound))..<min(height, Int(window.upperBound.rounded(.up))) {
            for x in 0..<width where own[y * width + x] == 1 {
                if first[x] < 0 { first[x] = y }
                last[x] = y
            }
        }
        return (0..<width).map { x in
            guard first[x] >= 0 else { return nil }
            let low = min(1, max(0, (Double(first[x]) - window.lowerBound) / high))
            let up = min(1, max(0, (Double(last[x] + 1) - window.lowerBound) / high))
            return low...max(low, up)
        }
    }

    /// Fläche um die eigenen Striche, etwas breiter und am Rand weich.
    private static func keep(_ own: [UInt8], width: Int, height: Int, window: ClosedRange<Double>) -> InkArea {
        let first = max(0, Int(window.lowerBound)), last = min(height, Int(window.upperBound.rounded(.up)))
        let full = own.map { $0 * 255 }
        guard first < last, let wide = grow(full, width: width, height: height, kernel: 5),
              let soft = blur(wide, width: width, height: height, kernel: 3) else { return InkArea() }
        return InkArea(width: width, height: last - first, values: Array(soft[(first * width)..<(last * width)]))
    }

    // MARK: Abdecken

    /// Papier über den fremden Strichen, am Rand weich, mit der Farbe der nächsten Umgebung.
    private static func cover(_ pixels: [UInt8], mask: [UInt8], own: [UInt8], foreign: [UInt8], width: Int, height: Int, size: Double) -> CGImage? {
        guard foreign.contains(1) else { return nil }
        let count = width * height
        let soft = max(3, Int(0.05 * size)) | 1
        let around = Int(0.5 * size) | 1
        guard let wide = grow(foreign.map { $0 * 255 }, width: width, height: height, kernel: soft),
              let veil = blur(wide, width: width, height: height, kernel: soft),
              let near = grow(own, width: width, height: height, kernel: 3),
              let inked = grow(mask, width: width, height: height, kernel: 3) else { return nil }
        let free = inked.map { $0 == 0 ? UInt8(255) : 0 }
        guard let weight = blur(free, width: width, height: height, kernel: around) else { return nil }
        var out = [UInt8](repeating: 0, count: count * 4)
        for i in 0..<count where near[i] == 0 && weight[i] >= 16 { out[4 * i + 3] = veil[i] }
        for channel in 0..<3 {
            var plane = [UInt8](repeating: 0, count: count)
            for i in 0..<count where inked[i] == 0 { plane[i] = pixels[4 * i + channel] }
            guard let mean = blur(plane, width: width, height: height, kernel: around) else { return nil }
            for i in 0..<count where out[4 * i + 3] > 0 {
                let color = min(255, 255 * Int(mean[i]) / Int(weight[i]))
                out[4 * i + channel] = UInt8(color * Int(out[4 * i + 3]) / 255)
            }
        }
        guard let provider = CGDataProvider(data: Data(out) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                       space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    // MARK: Werkzeuge

    /// Mittel der Umgebung (`kernel` ungerade).
    private static func blur(_ values: [UInt8], width: Int, height: Int, kernel: Int) -> [UInt8]? {
        filter(values, width: width, height: height) { source, target in
            vImageBoxConvolve_Planar8(&source, &target, nil, 0, 0, UInt32(kernel), UInt32(kernel), 0, vImage_Flags(kvImageEdgeExtend))
        }
    }

    /// Größter Wert der Umgebung (`kernel` ungerade).
    private static func grow(_ values: [UInt8], width: Int, height: Int, kernel: Int) -> [UInt8]? {
        filter(values, width: width, height: height) { source, target in
            vImageMax_Planar8(&source, &target, nil, 0, 0, vImagePixelCount(kernel), vImagePixelCount(kernel), vImage_Flags(kvImageNoFlags))
        }
    }

    private static func filter(_ values: [UInt8], width: Int, height: Int, _ work: (inout vImage_Buffer, inout vImage_Buffer) -> vImage_Error) -> [UInt8]? {
        var input = values
        var output = [UInt8](repeating: 0, count: values.count)
        let rows = vImagePixelCount(height), columns = vImagePixelCount(width)
        let error = input.withUnsafeMutableBytes { a in
            output.withUnsafeMutableBytes { b -> vImage_Error in
                var source = vImage_Buffer(data: a.baseAddress, height: rows, width: columns, rowBytes: width)
                var target = vImage_Buffer(data: b.baseAddress, height: rows, width: columns, rowBytes: width)
                return work(&source, &target)
            }
        }
        return error == kvImageNoError ? output : nil
    }
}
