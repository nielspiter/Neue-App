import SwiftUI
import UIKit
import PhotoCore

/// Das Planbuch auf „Pläne“: Jedes stehende Blatt ist ein Tag des Plans, golden = gelesen, blau = jetzt dran (bei Rückstand jeder
/// offene Tag bis gestern), weiß = kommt noch.
/// Je Planlänge liegen vier Dateien bei: `mappe-N-weiss` (ganzes Buch), `-gold` und `-blau` (nur die Blätter) und `-karte.dat`
/// (Nummer des Blatts je Bildpunkt), dazu je Sprache `mappe-text-<Sprache>` (Bibeltext der liegenden Seiten). Daraus setzt die App
/// jeden Lesestand selbst zusammen.
enum PlanBook {
    enum Leaf: UInt8 { case open = 0, read = 1, now = 2 }

    /// Planlängen mit eigenem Bild.
    static let sets = [10, 14, 16, 21, 30, 31, 40]
    /// Maß des Bildes in Punkt und in Bildpunkten.
    static let size = CGSize(width: 393, height: 256)
    static let pixelWidth = 1179
    static let pixelHeight = 768

    /// Stand je Blatt für Pläne ab acht Tagen. `done`, `current` und `overdue` (offene Tage vor heute) 0-basiert; blau geht vor.
    /// Bis 40 Tage ist ein Blatt ein Tag, bei längeren Plänen stehen 30 Blätter für je 3 bzw. 12 bis 13 Tage und werden golden, wenn alle gelesen sind.
    static func leaves(length: Int, done: Set<Int>, current: Int?, overdue: Set<Int> = []) -> [Leaf] {
        let count = sets.contains(length) ? length : 30
        return (0..<count).map { leaf in
            let days = span(leaf, of: count, length: length)
            if let current, days.contains(current) { return .now }
            if days.contains(where: overdue.contains) { return .now }
            return !days.isEmpty && days.allSatisfy(done.contains) ? .read : .open
        }
    }

    /// Die Tage, für die ein Blatt steht.
    static func span(_ leaf: Int, of count: Int, length: Int) -> Range<Int> {
        (leaf * length / count)..<((leaf + 1) * length / count)
    }

    /// Nummer des Blatts je Bildpunkt, zeilenweise (0 = kein Blatt).
    static func map(_ count: Int) -> [UInt8]? {
        guard let url = Bundle.main.url(forResource: "mappe-\(count)-karte", withExtension: "dat"),
              let packed = try? Data(contentsOf: url),
              let raw = try? (packed as NSData).decompressed(using: .zlib) else { return nil }
        let bytes = [UInt8](raw as Data)
        return bytes.count == pixelWidth * pixelHeight ? bytes : nil
    }

    static func key(_ leaves: [Leaf], night: Bool) -> String {
        "\(AppLang.current)-\(leaves.count)-" + leaves.map { "\($0.rawValue)" }.joined() + (night ? "-dunkel" : "")
    }

    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 6
        return cache
    }()

    /// Schon einmal zusammengesetzt?
    static func known(_ leaves: [Leaf], night: Bool) -> UIImage? {
        cache.object(forKey: key(leaves, night: night) as NSString)
    }

    /// Setzt das Bild zusammen (im Hintergrund aufrufen). An der Grenze zweier Farben mischt jeder Bildpunkt seine neun Nachbarn:
    /// So bleibt die Kante des blauen Blatts glatt statt treppig.
    static func image(_ leaves: [Leaf], night: Bool) -> UIImage? {
        if let ready = known(leaves, night: night) { return ready }
        let count = leaves.count
        guard let numbers = map(count), let white = BookPixels.context("mappe-\(count)-weiss"),
              let gold = BookPixels.context("mappe-\(count)-gold"), let blue = BookPixels.context("mappe-\(count)-blau"),
              [white, gold, blue].allSatisfy({ $0.width == pixelWidth && $0.height == pixelHeight }) else { return nil }
        var states = [UInt8](repeating: 0, count: 256)
        for (index, leaf) in leaves.enumerated() where index < 255 { states[index + 1] = leaf.rawValue }
        merge(state: numbers.map { states[Int($0)] }, white: white, gold: gold, blue: blue)
        if let text = BookPixels.context("mappe-text-\(AppLang.current)"), text.width == pixelWidth, text.height == pixelHeight {
            write(text, on: white, around: numbers)
        }
        if night { BookPixels.toNight(white) }
        guard let made = white.makeImage() else { return nil }
        let image = UIImage(cgImage: made, scale: 3, orientation: .up)
        cache.setObject(image, forKey: key(leaves, night: night) as NSString)
        return image
    }

    /// Legt den Bibeltext auf die liegenden Seiten, nur dort, wo kein Blatt davorsteht.
    private static func write(_ text: CGContext, on page: CGContext, around numbers: [UInt8]) {
        guard let p = BookPixels.bytes(page), let t = BookPixels.bytes(text) else { return }
        for y in 0..<pixelHeight {
            for x in 0..<pixelWidth where numbers[y * pixelWidth + x] == 0 {
                let from: Int = y * text.bytesPerRow + x * 4
                let ink = Int(t[from + 3])
                if ink == 0 { continue }
                let to: Int = y * page.bytesPerRow + x * 4
                for c in 0..<4 {
                    let sum: Int = Int(t[from + c]) + Int(p[to + c]) * (255 - ink) / 255
                    p[to + c] = UInt8(min(255, sum))
                }
            }
        }
    }

    private static func merge(state: [UInt8], white: CGContext, gold: CGContext, blue: CGContext) {
        guard let w = BookPixels.bytes(white), let g = BookPixels.bytes(gold), let b = BookPixels.bytes(blue) else { return }
        let width = pixelWidth
        let stride = white.bytesPerRow, goldStride = gold.bytesPerRow, blueStride = blue.bytesPerRow
        state.withUnsafeBufferPointer { s in
            for y in 1..<(pixelHeight - 1) {
                for x in 1..<(width - 1) {
                    let i = y * width + x
                    // Der größte Teil des Bildes bleibt weiß.
                    let row: UInt8 = s[i - 1] | s[i] | s[i + 1]
                    let column: UInt8 = s[i - width] | s[i + width]
                    if (row | column) == 0 { continue }
                    let share = shares(s, at: i, width: width)
                    if share.gold == 0 && share.blue == 0 { continue }
                    let rest = 16 - share.gold - share.blue
                    let to: Int = y * stride + x * 4
                    let fromGold: Int = y * goldStride + x * 4
                    let fromBlue: Int = y * blueStride + x * 4
                    for c in 0..<4 {
                        var sum: Int = Int(w[to + c]) * rest
                        sum += Int(g[fromGold + c]) * share.gold
                        sum += Int(b[fromBlue + c]) * share.blue
                        w[to + c] = UInt8((sum + 8) / 16)
                    }
                }
            }
        }
    }

    /// Anteile von Gold und Blau in Sechzehnteln: die Mitte zählt vierfach, gerade Nachbarn doppelt, schräge einfach.
    static func shares(_ s: UnsafeBufferPointer<UInt8>, at i: Int, width: Int) -> (gold: Int, blue: Int) {
        let middle = s[i]
        let up = i - width, down = i + width
        let sides: (UInt8, UInt8, UInt8, UInt8) = (s[up], s[down], s[i - 1], s[i + 1])
        let corners: (UInt8, UInt8, UInt8, UInt8) = (s[up - 1], s[up + 1], s[down - 1], s[down + 1])
        if sides == (middle, middle, middle, middle) && corners == (middle, middle, middle, middle) {
            return (gold: middle == 1 ? 16 : 0, blue: middle == 2 ? 16 : 0)
        }
        var gold = 0, blue = 0
        func add(_ value: UInt8, _ weight: Int) {
            if value == 1 { gold += weight } else if value == 2 { blue += weight }
        }
        add(middle, 4)
        add(sides.0, 2)
        add(sides.1, 2)
        add(sides.2, 2)
        add(sides.3, 2)
        add(corners.0, 1)
        add(corners.1, 1)
        add(corners.2, 1)
        add(corners.3, 1)
        return (gold: gold, blue: blue)
    }
}

/// Zeigt das Planbuch: zuerst das weiße Buch, nach dem Zusammensetzen weich überblendet den Lesestand.
struct PlanBookPicture: View {
    let leaves: [PlanBook.Leaf]
    @Environment(\.colorScheme) private var colorScheme
    @State private var made: UIImage?
    @State private var madeKey = ""

    var body: some View {
        let night = colorScheme == .dark
        let key = PlanBook.key(leaves, night: night)
        let ready = PlanBook.known(leaves, night: night) ?? made
        ZStack {
            if let ready {
                Image(uiImage: ready).resizable().interpolation(.high).id(madeKey).transition(.opacity)
            } else if let white = BookImage.load("mappe-\(leaves.count)-weiss", night: night) {
                Image(uiImage: white).resizable().interpolation(.high).transition(.opacity)
            }
        }
        .aspectRatio(PlanBook.size.width / PlanBook.size.height, contentMode: .fit)
        .background { GroundGlow(middle: 0.84, height: 0.5) }
        .accessibilityHidden(true)
        .task(id: key) {
            let wanted = leaves
            let image = await Task.detached(priority: .userInitiated) { PlanBook.image(wanted, night: night) }.value
            guard !Task.isCancelled, let image else { return }
            withAnimation(.easeInOut(duration: 0.3)) {
                made = image
                madeKey = key
            }
        }
    }
}
