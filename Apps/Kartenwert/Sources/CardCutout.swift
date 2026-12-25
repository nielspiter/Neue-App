import CoreImage
import SwiftUI
import UIKit
import Vision

/// Die ausgeschnittene Karte und ihre vier Ecken mit einem Streifen Tisch ringsum.
struct CardCut {
    let card: UIImage
    /// Oben links, oben rechts, unten links, unten rechts; leer, wenn ringsum kein Platz auf dem Foto ist.
    let corners: [UIImage]
}

/// Schneidet die Karte aus dem Foto und richtet sie gerade (Vision auf dem iPhone, nichts wird verschickt). Ohne sicher
/// erkannte Kanten bleibt das Foto, wie es ist.
enum CardCutout {
    static func cut(_ image: UIImage) async -> CardCut? {
        await Task.detached(priority: .userInitiated) { cutNow(image) }.value
    }

    private static func cutNow(_ image: UIImage) -> CardCut? {
        guard let source = straightened(image)?.cgImage else { return nil }
        let request = VNDetectRectanglesRequest()
        // Karte 63 × 88 mm (0,72), mit etwas Spielraum für schräge Aufnahmen.
        request.minimumAspectRatio = 0.6
        request.maximumAspectRatio = 0.82
        request.minimumSize = 0.35
        request.minimumConfidence = 0.7
        request.quadratureTolerance = 20
        request.maximumObservations = 3
        try? VNImageRequestHandler(cgImage: source, options: [:]).perform([request])
        guard let card = (request.results ?? []).max(by: { area($0.boundingBox) < area($1.boundingBox) }) else { return nil }
        let size = CGSize(width: source.width, height: source.height)
        let quad = [card.topLeft, card.topRight, card.bottomLeft, card.bottomRight].map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
        guard let result = flattened(source, quad) else { return nil }
        // Derselbe Ausschnitt etwas größer: So sieht man an den Ecken, wo die Karte aufhört.
        let outer = widened(quad)
        let isInside = outer.allSatisfy { $0.x >= 0 && $0.y >= 0 && $0.x <= size.width && $0.y <= size.height }
        let wide = isInside ? flattened(source, outer) : nil
        return CardCut(card: UIImage(cgImage: result), corners: wide.map { corners($0) } ?? [])
    }

    /// Rückt die vier Punkte um 4 % der Kartengröße nach außen.
    static func widened(_ quad: [CGPoint]) -> [CGPoint] {
        guard !quad.isEmpty else { return [] }
        let center = CGPoint(x: quad.map(\.x).reduce(0, +) / CGFloat(quad.count), y: quad.map(\.y).reduce(0, +) / CGFloat(quad.count))
        return quad.map { CGPoint(x: center.x + ($0.x - center.x) * 1.08, y: center.y + ($0.y - center.y) * 1.08) }
    }

    private static func flattened(_ source: CGImage, _ quad: [CGPoint]) -> CGImage? {
        guard quad.count == 4, let filter = CIFilter(name: "CIPerspectiveCorrection") else { return nil }
        filter.setValue(CIImage(cgImage: source), forKey: kCIInputImageKey)
        for (point, key) in zip(quad, ["inputTopLeft", "inputTopRight", "inputBottomLeft", "inputBottomRight"]) {
            filter.setValue(CIVector(x: point.x, y: point.y), forKey: key)
        }
        guard let output = filter.outputImage, output.extent.width >= 100, output.extent.height > output.extent.width else { return nil }
        return CIContext().createCGImage(output, from: output.extent)
    }

    /// Vier Eckausschnitte, je 27 % der Breite: oben links, oben rechts, unten links, unten rechts.
    static func corners(_ image: CGImage) -> [UIImage] {
        let width = (CGFloat(image.width) * 0.27).rounded(), height = (width * 0.85).rounded()
        let right = CGFloat(image.width) - width, bottom = CGFloat(image.height) - height
        let origins = [CGPoint.zero, CGPoint(x: right, y: 0), CGPoint(x: 0, y: bottom), CGPoint(x: right, y: bottom)]
        return origins.compactMap { origin in
            image.cropping(to: CGRect(origin: origin, size: CGSize(width: width, height: height))).map { UIImage(cgImage: $0) }
        }
    }

    /// Wo die gelesene Nummer auf der Karte steht (0 bis 1, oben links beginnend); `nil`, wenn sie dort nicht zu finden ist.
    /// Gelesen wird nur auf dem iPhone.
    static func numberSpot(_ number: String, in image: UIImage) async -> CGRect? {
        await Task.detached(priority: .userInitiated) { numberSpotNow(number, in: image) }.value
    }

    private static func numberSpotNow(_ number: String, in image: UIImage) -> CGRect? {
        guard !number.isEmpty, let source = straightened(image)?.cgImage else { return nil }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        // Nummern sind keine Wörter; die Wortkorrektur machte aus „12“ sonst Buchstaben.
        request.usesLanguageCorrection = false
        try? VNImageRequestHandler(cgImage: source, options: [:]).perform([request])
        let boxes: [CGRect] = (request.results ?? []).compactMap { line -> CGRect? in
            guard let text = line.topCandidates(1).first, let range = numberRange(number, in: text.string) else { return nil }
            return (try? text.boundingBox(for: range))?.boundingBox ?? line.boundingBox
        }
        // Steht sie mehrmals auf der Karte, zählt die unterste. Vision misst von unten.
        guard let box = boxes.min(by: { $0.minY < $1.minY }) else { return nil }
        return CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
    }

    /// Fundstelle der ganzen Nummer: „12“ steckt nicht in „112“.
    static func numberRange(_ number: String, in text: String) -> Range<String.Index>? {
        guard let found = text.range(of: number, options: .caseInsensitive) else { return nil }
        let before = text[..<found.lowerBound].last, after = text[found.upperBound...].first
        return before?.isNumber == true || after?.isNumber == true ? nil : found
    }

    private static func area(_ box: CGRect) -> CGFloat { box.width * box.height }

    /// Drehung des Fotos einrechnen und auf höchstens 2.400 Pixel verkleinern.
    private static func straightened(_ image: UIImage) -> UIImage? {
        let longest = max(image.size.width, image.size.height) * image.scale
        guard longest > 0 else { return nil }
        let factor = min(2_400 / longest, 1) * image.scale
        let target = CGSize(width: image.size.width * factor, height: image.size.height * factor)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}

/// Sucht die Ecke, die man zuerst ansehen sollte: helle Punkte am äußersten Rand, wo die anderen drei keine haben.
/// Das ist nur der Anfang der Ansicht, kein Urteil; ist nichts auffällig, geht es oben links los.
enum CornerPick {
    /// Auffällige Ecke und wo auf ihrem Bild die hellsten Punkte liegen (0 bis 1, oben links beginnend).
    struct Finding: Equatable {
        var index: Int
        var spot: UnitPoint
    }

    static func first(_ images: [UIImage]) -> Int { finding(images)?.index ?? 0 }

    /// `nil`, wenn keine Ecke heraussticht. Dann zeigt die App auch auf nichts.
    static func finding(_ images: [UIImage]) -> Finding? {
        guard images.count == 4 else { return nil }
        let looks = images.enumerated().map { look($0.element, corner: $0.offset) }
        return standout(contrast: looks.map(\.contrast)).map { Finding(index: $0, spot: looks[$0].spot) }
    }

    static func first(contrast: [Double]) -> Int { standout(contrast: contrast) ?? 0 }

    /// `contrast`: wie weit die hellsten Punkte je Ecke über der Umgebung liegen (0 bis 255).
    static func standout(contrast: [Double]) -> Int? {
        guard contrast.count == 4, let top = contrast.max(), let index = contrast.firstIndex(of: top) else { return nil }
        let others = (contrast.reduce(0, +) - top) / 3
        return top >= 40 && top >= others + 25 ? index : nil
    }

    private static func look(_ image: UIImage, corner: Int) -> (contrast: Double, spot: UnitPoint) {
        let nothing = (contrast: 0.0, spot: UnitPoint.center)
        guard let source = image.cgImage else { return nothing }
        let width = CGFloat(source.width) * 0.3, height = CGFloat(source.height) * 0.3
        let area = CGRect(x: corner % 2 == 0 ? 0 : CGFloat(source.width) - width, y: corner < 2 ? 0 : CGFloat(source.height) - height,
                          width: width, height: height)
        let side = 24
        var pixels = [UInt8](repeating: 0, count: side * side)
        guard let patch = source.cropping(to: area) else { return nothing }
        let isDrawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(patch, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard isDrawn else { return nothing }
        let sorted = pixels.sorted()
        let middle = Double(sorted[sorted.count / 2]), contrast = Double(sorted[sorted.count - 6]) - middle
        // Mitte der hellen Punkte; die erste Zeile im Speicher ist die oberste des Bildes.
        let bright = pixels.indices.filter { contrast > 0 && Double(pixels[$0]) >= middle + contrast * 0.6 }
        guard !bright.isEmpty else { return nothing }
        let column = bright.reduce(0.0) { $0 + Double($1 % side) + 0.5 } / Double(bright.count) / Double(side)
        let row = bright.reduce(0.0) { $0 + Double($1 / side) + 0.5 } / Double(bright.count) / Double(side)
        let spot = UnitPoint(x: (area.minX + CGFloat(column) * width) / CGFloat(source.width),
                             y: (area.minY + CGFloat(row) * height) / CGFloat(source.height))
        return (contrast, spot)
    }
}
