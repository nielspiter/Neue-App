import SwiftUI
import UIKit
import CoreImage
import PhotoCore

// Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026), nur neue Oberfläche: Was die Ansicht über ein Foto wissen muss, damit
// die Preis-Ecke die Ware nicht verdeckt und schwache Fotos ordentlich aussehen. Alles läuft auf dem iPhone, nichts wird
// gesendet, und das gespeicherte Foto bleibt unverändert: Aufgehellt wird nur die Anzeige.

/// Grobe Karte eines Fotos (32 × 32 Felder): Helligkeit und, wenn der Hintergrund ruhig genug ist, wo die Ware liegt.
struct PhotoMap: Equatable {
    static let side = 32
    /// Helligkeit je Feld, 0 bis 1, zeilenweise von oben links.
    let luma: [Double]
    /// Gehört das Feld zur Ware? `nil` = Hintergrund zu unruhig, um es zu sagen.
    let ware: [Bool]?

    init(luma: [Double], ware: [Bool]?) {
        self.luma = luma
        self.ware = ware
    }

    /// Aus Farbwerten (0 bis 1, je Feld Rot, Grün, Blau). Hintergrund = mittlere Farbe am Rand oben, links und rechts.
    init(rgb: [SIMD3<Double>]) {
        let side = Self.side
        luma = rgb.map { $0.x * 0.299 + $0.y * 0.587 + $0.z * 0.114 }
        guard rgb.count == side * side else { ware = nil; return }
        var ring: [SIMD3<Double>] = Array(rgb[0..<side])
        for row in 0..<side {
            ring.append(rgb[row * side])
            ring.append(rgb[row * side + side - 1])
        }
        func median(_ values: [Double]) -> Double { values.sorted()[values.count / 2] }
        let ground = SIMD3<Double>(median(ring.map(\.x)), median(ring.map(\.y)), median(ring.map(\.z)))
        func far(_ color: SIMD3<Double>) -> Bool {
            let d = color - ground
            return (d.x * d.x + d.y * d.y + d.z * d.z).squareRoot() > 0.22
        }
        let even = Double(ring.filter { !far($0) }.count) / Double(ring.count)
        let mask = rgb.map(far)
        let share = Double(mask.filter { $0 }.count) / Double(mask.count)
        ware = even >= 0.7 && share > 0.04 && share < 0.9 ? mask : nil
    }

    /// Felder, deren Mitte in `rect` liegt (Einheiten 0 bis 1 im Foto).
    func cells(in rect: CGRect) -> [Int] {
        let side = Self.side
        return (0..<side * side).filter { index in
            let point = CGPoint(x: (CGFloat(index % side) + 0.5) / CGFloat(side), y: (CGFloat(index / side) + 0.5) / CGFloat(side))
            return point.x >= rect.minX && point.x <= rect.maxX && point.y >= rect.minY && point.y <= rect.maxY
        }
    }

    /// Oberkante der Ware (0 bis 1): die erste Reihe mit mehr als zwei Feldern, einzelne Flecken zählen nicht.
    var wareTop: CGFloat? {
        guard let ware else { return nil }
        let side = Self.side
        return (0..<side).first { row in ware[(row * side)..<((row + 1) * side)].filter { $0 }.count > 2 }.map { CGFloat($0) / CGFloat(side) }
    }

    /// Anteil der Ware in `rect` (0 bis 1).
    func wareShare(in rect: CGRect) -> Double {
        guard let ware else { return 0 }
        let inside = cells(in: rect)
        guard !inside.isEmpty else { return 0 }
        return Double(inside.filter { ware[$0] }.count) / Double(inside.count)
    }

    /// Wie viel der Ware `rect` überhaupt zeigt (1 = alles).
    func wareKept(in rect: CGRect) -> Double {
        guard let ware else { return 1 }
        let all = ware.filter { $0 }.count
        return all == 0 ? 1 : Double(cells(in: rect).filter { ware[$0] }.count) / Double(all)
    }

    /// Unruhe in `rect`: Streuung der Helligkeit.
    func noise(in rect: CGRect) -> Double {
        let values = cells(in: rect).map { luma[$0] }
        guard !values.isEmpty else { return 0 }
        let mean = values.reduce(0, +) / Double(values.count)
        return (values.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / Double(values.count)).squareRoot()
    }
}

/// Schwaches Foto: eine ruhige Zeile unter dem Foto mit dem Weg zum neuen Foto.
enum PhotoWeakness: Equatable {
    case dark, blurry

    var text: String { T(self == .dark ? "show.photo.dark" : "show.photo.blurry") }

    /// Unter dieser mittleren Helligkeit (0 bis 1) ist auf dem Foto zu wenig zu erkennen.
    static let darkLimit = 0.16

    static func of(meanLuma: Double, issue: PhotoIssue?) -> PhotoWeakness? {
        if meanLuma < darkLimit || issue == .tooDark { return .dark }
        return issue == .tooBlurry ? .blurry : nil
    }
}

/// Anzeigefassung eines Fotos: sanft aufgehellt, mit Karte und Zustand.
final class PhotoLook: @unchecked Sendable {
    let image: UIImage
    let map: PhotoMap
    let weakness: PhotoWeakness?

    init(image: UIImage, map: PhotoMap, weakness: PhotoWeakness?) {
        self.image = image
        self.map = map
        self.weakness = weakness
    }

    /// Belichtungsstufen fürs sanfte Aufhellen: gleichmäßig für alle Farben (keine Farbverschiebung, Flecken und Kratzer
    /// bleiben sichtbar), höchstens +0,55 und nur so weit, dass helle Stellen nicht ausreißen.
    static func exposure(luma: [Double]) -> Double {
        guard !luma.isEmpty else { return 0 }
        let mean = luma.reduce(0, +) / Double(luma.count)
        guard mean > 0.02, mean < 0.42 else { return 0 }
        let bright = max(luma.sorted()[Int(Double(luma.count - 1) * 0.95)], 0.05)
        return max(0, min(log2(0.46 / mean), log2(0.96 / bright), 0.55))
    }

    private static let cache: NSCache<NSString, PhotoLook> = {
        let cache = NSCache<NSString, PhotoLook>()
        cache.countLimit = 200
        return cache
    }()
    private static let context = CIContext(options: [.useSoftwareRenderer: false])

    private static func key(_ data: Data, points: CGFloat) -> NSString { ThumbCache.key(data, pixels: points) as NSString }

    static func cached(for data: Data, points: CGFloat) -> PhotoLook? { cache.object(forKey: key(data, points: points)) }

    static func load(for data: Data, points: CGFloat) async -> PhotoLook? {
        if let hit = cached(for: data, points: points) { return hit }
        return await Task.detached(priority: .userInitiated) { make(data, points: points) }.value
    }

    /// Verkleinern, Karte rechnen, aufhellen. Läuft im Hintergrund (`load`), direkt nur in Tests.
    static func make(_ data: Data, points: CGFloat) -> PhotoLook? {
        guard let image = ImagePrep.downsampled(data: data, maxSide: ThumbCache.pixels(for: points)) else { return nil }
        let map = PhotoMap(rgb: colors(of: image))
        let mean = map.luma.isEmpty ? 1 : map.luma.reduce(0, +) / Double(map.luma.count)
        // Schärfe an der größeren Fassung prüfen, nicht am kleinen Vorschaubild.
        let sharp = points >= 300 ? ImagePrep.downsampled(data: data, maxSide: 1280) ?? image : nil
        let weakness = PhotoWeakness.of(meanLuma: mean, issue: sharp.flatMap { PhotoQuality.issue(in: $0) })
        let look = PhotoLook(image: brightened(image, by: exposure(luma: map.luma)), map: map, weakness: weakness)
        cache.setObject(look, forKey: key(data, points: points))
        return look
    }

    static func colors(of image: UIImage) -> [SIMD3<Double>] {
        let side = PhotoMap.side
        var bytes = [UInt8](repeating: 0, count: side * side * 4)
        guard let source = image.cgImage else { return [] }
        let drawn: Bool = bytes.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
            else { return false }
            context.interpolationQuality = .high
            context.draw(source, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return [] }
        var result: [SIMD3<Double>] = []
        result.reserveCapacity(side * side)
        for start in stride(from: 0, to: bytes.count, by: 4) {
            let red = Double(bytes[start]), green = Double(bytes[start + 1]), blue = Double(bytes[start + 2])
            result.append(SIMD3<Double>(red, green, blue) / 255.0)
        }
        return result
    }

    private static func brightened(_ image: UIImage, by stops: Double) -> UIImage {
        guard stops > 0.03, let source = CIImage(image: image) else { return image }
        let output = source.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: stops])
        guard let result = context.createCGImage(output, from: source.extent) else { return image }
        return UIImage(cgImage: result)
    }
}

/// Art der Ware, soweit sie die Darstellung ändert: Möbel und Geräte werden ganz gezeigt statt beschnitten und fragen
/// nach Maßen bzw. „Funktioniert es?“ statt nach der Größe.
enum ItemShape: Equatable {
    case wearable, furniture, device, other

    var showsWhole: Bool { self == .furniture || self == .device }

    private static let furnitureWords = ["stuhl", "sessel", "sofa", "couch", "tisch", "regal", "schrank", "kommode", "bett", "hocker", "möbel",
                                    "vitrine", "sideboard", "chair", "table", "shelf", "wardrobe", "drawer", "furniture", "stool", "cabinet",
                                    "teppich", "spiegel"]
    private static let deviceWords = ["toaster", "ofen", "radio", "kamera", "handy", "telefon", "tablet", "laptop", "notebook", "monitor", "fernseher",
                                 "drucker", "lautsprecher", "kopfhörer", "konsole", "maschine", "mixer", "gerät", "staubsauger", "lampe",
                                 "camera", "phone", "speaker", "headphone", "console", "machine", "device", "vacuum", "lamp", "wecker", "uhr", "watch", "clock"]
    // Verglichen wird das Wortende: „Handytasche“ ist kein Gerät, „Tischdecke“ kein Möbel.

    static func of(group: String?, category: String, title: String) -> ItemShape {
        if let group, !group.isEmpty, group != "other" { return .wearable }
        let words = (category + " " + title).lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { $0.count > 2 }
        func hit(_ list: [String]) -> Bool { words.contains { word in list.contains { word.hasSuffix($0) || word.hasSuffix($0 + "s") } } }
        if hit(furnitureWords) { return .furniture }
        if hit(deviceWords) { return .device }
        return group == "other" ? .other : .wearable
    }

    static func of(_ analysis: ResaleAnalysis?) -> ItemShape {
        guard let analysis else { return .other }
        return of(group: analysis.itemGroup, category: analysis.item.category, title: analysis.item.title)
    }
}

/// „Funktioniert es?“ bei Geräten: nur die Angabe des Verkäufers, gespeichert wie die übrigen Bestätigungen am Teil
/// (`confirmedFacts`), eine Zeile im Inserat. Nichts wird geschätzt.
enum ItemFunction: String, CaseIterable, Identifiable {
    case yes, no, untested

    static let prefix = "works."
    var id: String { rawValue }
    var label: String { T("show.works.\(rawValue)") }

    static func read(_ facts: Set<String>) -> ItemFunction? { allCases.first { facts.contains(prefix + $0.rawValue) } }

    static func set(_ value: ItemFunction, in facts: Set<String>) -> Set<String> {
        facts.filter { !$0.hasPrefix(prefix) }.union([prefix + value.rawValue])
    }

    static func line(_ facts: Set<String>) -> String? { read(facts).map { T("show.listing.works.\($0.rawValue)") } }
}

extension ClosetItem {
    /// Bestes gespeichertes Foto für große Darstellung; Zuschnitt und freigestelltes Bild gehen vor, wie bei der Übergabe.
    var showcasePhoto: Data? {
        useStudioPhoto || croppedPhoto != nil ? handoverPhoto : (scanPhotos.first ?? photo)
    }
}
