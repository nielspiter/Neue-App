import Foundation

/// Ist ein einzelnes Foto als Ganzes verwackelt oder unscharf? Reine Rechnung auf dem Graubild der vorhandenen Schärfemessung
/// (256 Punkte, `LibraryScanner.grayscale`).
///
/// Eine Schärfezahl allein genügt nicht: Himmel, Nebel und eine weiße Wand haben auch wenige Kanten. Verglichen werden darum die stärksten
/// Kanten im Bild mit denselben Kanten im viermal kleineren Bild. Sind sie dort kräftig und im großen Bild weich, ist das Foto verwischt.
/// Je Richtung einzeln, weil Verwackeln meist nur in eine Richtung wischt. Irgendwo scharf (Porträt vor weichem Hintergrund) heißt: scharf.
///
/// Die Schwelle ist vorsichtig: Ein gutes Foto unter „Unscharf“ ist schlimmer als ein übersehenes. An 1.323 Bildern nachgerechnet
/// (28.12.2026): Unter 0,34 lag nur ein wirklich verwackeltes, das nächste scharfe Bild lag bei 0,41.
enum BlurCheck {
    static let limit = 0.34
    /// So kräftig muss eine Kante im kleinen Bild sein, damit sie etwas aussagt.
    static let edge = 20
    /// Sehr dunkle und ausgebrannte Bilder: keine Aussage.
    static let brightness = 0.12...0.92

    /// nil = keine Aussage möglich (kaum Kanten, zu dunkel, zu hell, zu klein).
    static func isBlurred(_ pixels: [UInt8], width: Int, height: Int) -> Bool? {
        guard width >= 64, height >= 64, pixels.count >= width * height else { return nil }
        let fine = pixels.prefix(width * height).map { Int($0) }
        let mean = Double(fine.reduce(0, +)) / Double(fine.count) / 255
        guard brightness.contains(mean) else { return nil }
        let small = shrunk(fine, width: width, height: height)
        var softest: Double?
        for step in [(1, 0), (0, 1), (1, 1), (1, -1)] {
            let strong = edges(small.pixels, width: small.width, height: small.height, dx: step.0, dy: step.1, share: 0.98)
            guard strong >= edge else { continue }
            let same = edges(fine, width: width, height: height, dx: step.0, dy: step.1, share: 0.995)
            softest = min(softest ?? .infinity, Double(same) / Double(strong))
        }
        return softest.map { $0 < limit }
    }

    /// Viermal kleiner, je Feld der Mittelwert.
    private static func shrunk(_ pixels: [Int], width: Int, height: Int) -> (pixels: [Int], width: Int, height: Int) {
        let w = width / 4, h = height / 4
        var result = [Int](repeating: 0, count: w * h)
        for y in 0..<(h * 4) {
            for x in 0..<(w * 4) { result[(y / 4) * w + x / 4] += pixels[y * width + x] }
        }
        return (result.map { $0 / 16 }, w, h)
    }

    /// Stärke der Kanten quer zu einer Richtung: der Wert, unter dem der Anteil `share` aller Punkte liegt.
    private static func edges(_ pixels: [Int], width: Int, height: Int, dx: Int, dy: Int, share: Double) -> Int {
        var counts = [Int](repeating: 0, count: 511)
        var total = 0
        let offset = dy * width + dx
        for y in 1..<(height - 1) {
            for x in 1..<(width - 1) {
                let i = y * width + x
                counts[min(510, abs(pixels[i - offset] + pixels[i + offset] - 2 * pixels[i]))] += 1
                total += 1
            }
        }
        let place = Int(Double(total) * share)
        var below = 0
        for value in counts.indices {
            below += counts[value]
            if below > place { return value }
        }
        return 510
    }
}
