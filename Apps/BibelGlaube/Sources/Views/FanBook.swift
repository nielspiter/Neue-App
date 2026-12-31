import SwiftUI
import UIKit
import PhotoCore

/// Das aufgefächerte Buch auf „Ich“ (neue Gestaltung): 66 stehende Blätter, für jedes Buch der Bibel eins, von 1. Mose (links) bis
/// Offenbarung (rechts). Ganz golden = alle Kapitel gelesen, vom Rand her golden = begonnen, je mehr gelesen, desto weiter.
/// Dateien: `faecher-weiss` (ganzes Buch), `faecher-gold` (nur die Blätter), `faecher-karte.dat` (je Bildpunkt Nummer des Blatts und
/// Ort auf dem Blatt) und je Sprache `faecher-text-<Sprache>` (Bibeltext der liegenden Seiten).
enum FanBook {
    static let pixelWidth = 1176
    static let pixelHeight = 896
    /// Maß des Bildes in Punkt.
    static let size = CGSize(width: 392, height: CGFloat(896) / 3)
    /// Oben und unten ist das Bild leer: Dazwischen liegt das Buch (Anteil der Höhe).
    static let top: CGFloat = 114.0 / 896
    static let bottom: CGFloat = 828.0 / 896
    /// So viel eines begonnenen Blatts ist mindestens golden, sonst wäre ein einzelnes Kapitel nicht zu sehen.
    static let least: Double = 0.24

    /// Breite und Höhe des sichtbaren Ausschnitts.
    static var ratio: CGFloat { size.width / (size.height * (bottom - top)) }

    /// Ab welcher Stelle (0 = Falz, 255 = Rand) ein Blatt golden ist. 0 = ganz gelesen, 256 = gar nicht.
    static func start(_ share: Double) -> Int {
        if share <= 0 { return 256 }
        if share >= 1 { return 0 }
        let gold: Double = max(least, share)
        return max(1, Int((255 * (1 - gold)).rounded()))
    }

    /// Je Bibelbuch der Beginn des Golds, Reihenfolge wie `Bible.books`.
    static func starts(read: Set<ChapterRef>) -> [Int] { Shelf.fractions(read: read).map { start($0) } }

    /// Nummer des Blatts (0 = kein Blatt) und Ort darauf, je Bildpunkt.
    static func map() -> (leaf: [UInt8], place: [UInt8])? {
        guard let url = Bundle.main.url(forResource: "faecher-karte", withExtension: "dat"),
              let packed = try? Data(contentsOf: url),
              let raw = try? (packed as NSData).decompressed(using: .zlib) else { return nil }
        let bytes = [UInt8](raw as Data)
        let count = pixelWidth * pixelHeight
        guard bytes.count == count * 2 else { return nil }
        return (leaf: Array(bytes[0..<count]), place: Array(bytes[count...]))
    }

    static func key(_ starts: [Int], night: Bool) -> String {
        let list = starts.map { String($0) }.joined(separator: ".")
        return "\(AppLang.current)-\(list)" + (night ? "-dunkel" : "")
    }

    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 2
        return cache
    }()

    /// Schon einmal zusammengesetzt?
    static func known(_ starts: [Int], night: Bool) -> UIImage? {
        cache.object(forKey: key(starts, night: night) as NSString)
    }

    /// Setzt das Bild zusammen (im Hintergrund aufrufen).
    static func image(_ starts: [Int], night: Bool) -> UIImage? {
        if let ready = known(starts, night: night) { return ready }
        guard let map = map(), let white = canvas("faecher-weiss"), let gold = canvas("faecher-gold") else { return nil }
        var from = [Int](repeating: 256, count: 256)
        for (index, start) in starts.enumerated() where index < 255 { from[index + 1] = start }
        var state = [UInt8](repeating: 0, count: map.leaf.count)
        for i in 0..<state.count where map.leaf[i] > 0 {
            if Int(map.place[i]) >= from[Int(map.leaf[i])] { state[i] = 1 }
        }
        merge(state, gold: gold, into: white)
        if let text = canvas("faecher-text-\(AppLang.current)") { write(text, on: white, around: map.leaf) }
        if night { BookPixels.toNight(white) }
        guard let made = white.makeImage() else { return nil }
        let image = UIImage(cgImage: made, scale: 3, orientation: .up)
        cache.setObject(image, forKey: key(starts, night: night) as NSString)
        return image
    }

    private static func canvas(_ name: String) -> CGContext? {
        guard let found = BookPixels.context(name), found.width == pixelWidth, found.height == pixelHeight else { return nil }
        return found
    }

    /// Gold auf die gelesenen Stellen. An der Grenze mischt jeder Bildpunkt seine neun Nachbarn, damit die Kante glatt bleibt.
    private static func merge(_ state: [UInt8], gold: CGContext, into page: CGContext) {
        guard let p = BookPixels.bytes(page), let g = BookPixels.bytes(gold) else { return }
        let width = pixelWidth
        let pageRow = page.bytesPerRow, goldRow = gold.bytesPerRow
        state.withUnsafeBufferPointer { s in
            for y in 1..<(pixelHeight - 1) {
                for x in 1..<(width - 1) {
                    let i = y * width + x
                    let share: Int = PlanBook.shares(s, at: i, width: width).gold
                    if share == 0 { continue }
                    let to: Int = y * pageRow + x * 4
                    let from: Int = y * goldRow + x * 4
                    for c in 0..<4 {
                        let sum: Int = Int(p[to + c]) * (16 - share) + Int(g[from + c]) * share
                        p[to + c] = UInt8((sum + 8) / 16)
                    }
                }
            }
        }
    }

    /// Bibeltext auf die liegenden Seiten, nur dort, wo kein Blatt davorsteht.
    private static func write(_ text: CGContext, on page: CGContext, around leaf: [UInt8]) {
        guard let p = BookPixels.bytes(page), let t = BookPixels.bytes(text) else { return }
        for y in 0..<pixelHeight {
            for x in 0..<pixelWidth where leaf[y * pixelWidth + x] == 0 {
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
}

/// Zeigt das aufgefächerte Buch ohne seine leeren Ränder: zuerst weiß, dann weich überblendet mit dem Lesestand. Reine Zierde, der Text
/// daneben nennt die Zahlen.
struct FanBookPicture: View {
    let read: Set<ChapterRef>
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var made: UIImage?

    var body: some View {
        let night = colorScheme == .dark
        let starts = FanBook.starts(read: read)
        let ready = FanBook.known(starts, night: night) ?? made
        Color.clear
            .aspectRatio(FanBook.ratio, contentMode: .fit)
            .overlay {
                GeometryReader { geo in
                    let height: CGFloat = geo.size.width * FanBook.size.height / FanBook.size.width
                    picture(ready, night: night)
                        .frame(width: geo.size.width, height: height)
                        .offset(y: -height * FanBook.top)
                }
            }
            .accessibilityHidden(true)
            .task(id: FanBook.key(starts, night: night)) {
                let image = await Task.detached(priority: .userInitiated) { FanBook.image(starts, night: night) }.value
                guard !Task.isCancelled, let image else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { made = image }
            }
    }

    private func picture(_ ready: UIImage?, night: Bool) -> some View {
        ZStack {
            GroundGlow(middle: 0.8, height: 0.5)
            if let ready {
                Image(uiImage: ready).resizable().interpolation(.high).transition(.opacity)
            } else if let white = BookImage.load("faecher-weiss", night: night) {
                Image(uiImage: white).resizable().interpolation(.high).transition(.opacity)
            }
        }
    }
}
