import UIKit

/// Was an einem Foto so schlecht ist, dass eine Auswertung nur raten könnte.
public enum PhotoIssue: Equatable, Sendable {
    case tooDark
    case tooBlurry

    public var title: String {
        switch self {
        case .tooDark: return L("quality.dark.title")
        case .tooBlurry: return L("quality.blurry.title")
        }
    }

    /// Konkreter Tipp für das nächste Foto.
    public var tip: String {
        switch self {
        case .tooDark: return L("quality.dark.tip")
        case .tooBlurry: return L("quality.blurry.tip")
        }
    }
}

/// Prüft ein Foto auf dem iPhone, bevor es verschickt wird: zu dunkel oder unscharf?
/// So wird kein schlechtes Foto ausgewertet und keine Gratis-Auswertung verschwendet.
public enum PhotoQuality {
    /// Unter dieser mittleren Helligkeit (0 bis 255) gilt ein Foto als zu dunkel.
    static let darkLimit = 30.0
    /// Unter dieser Kantenschärfe gilt ein Foto als unscharf. Bewusst niedrig: lieber ein
    /// mäßiges Foto durchlassen als ein gutes ablehnen.
    static let blurLimit = 12.0

    public static func issue(in image: UIImage) -> PhotoIssue? {
        guard let full = image.cgImage else { return nil }
        // Mittlerer Ausschnitt in fast voller Auflösung: Unschärfe sieht man nur dort, nicht im verkleinerten Bild.
        let crop = min(full.width, full.height, 768)
        guard crop >= 64 else { return nil }
        let rect = CGRect(x: (full.width - crop) / 2, y: (full.height - crop) / 2, width: crop, height: crop)
        guard let center = full.cropping(to: rect) else { return nil }
        let side = min(256, crop)
        var pixels = [UInt8](repeating: 0, count: side * side)
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(
                data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue
            ) else { return false }
            context.interpolationQuality = .medium
            context.draw(center, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return nil }
        return issue(gray: pixels, width: side, height: side)
    }

    /// Reine Rechnung auf Graustufen (0 bis 255), getrennt, damit sie testbar ist.
    static func issue(gray: [UInt8], width: Int, height: Int) -> PhotoIssue? {
        guard width >= 3, height >= 3, gray.count == width * height else { return nil }
        var total = 0.0
        for value in gray { total += Double(value) }
        let mean = total / Double(gray.count)
        if mean < darkLimit { return .tooDark }

        // Kantenschärfe: Streuung des Laplace-Filters. Scharfe Fotos haben viele harte Kanten.
        var sum = 0.0
        var sumOfSquares = 0.0
        var count = 0.0
        for y in 1..<(height - 1) {
            let row = y * width
            for x in 1..<(width - 1) {
                let index = row + x
                let centerValue = 4 * Int(gray[index])
                let neighbours = Int(gray[index - 1]) + Int(gray[index + 1]) + Int(gray[index - width]) + Int(gray[index + width])
                let value = Double(centerValue - neighbours)
                sum += value
                sumOfSquares += value * value
                count += 1
            }
        }
        guard count > 0 else { return nil }
        let average = sum / count
        let variance = sumOfSquares / count - average * average
        return variance < blurLimit ? .tooBlurry : nil
    }
}
