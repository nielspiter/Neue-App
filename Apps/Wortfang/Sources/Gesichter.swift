import UIKit
import Vision

/// Sucht auf dem iPhone nach Gesichtern von Menschen, Hunden und Katzen, damit kein Schild darauf liegt.
/// Gemerkt wird das Ergebnis nur, solange das Foto geladen ist; nichts davon wird gespeichert oder übertragen.
@MainActor
enum Gesichter {
    private final class Fund {
        let felder: [CGRect]
        init(_ felder: [CGRect]) { self.felder = felder }
    }

    private static let gemerkt = NSMapTable<UIImage, Fund>(keyOptions: [.weakMemory, .objectPointerPersonality], valueOptions: .strongMemory)

    /// Was in diesem Foto schon gefunden ist; `nil`, wenn noch nicht gesucht wurde.
    static func bekannt(_ bild: UIImage) -> [CGRect]? { gemerkt.object(forKey: bild)?.felder }

    /// Höchstens drei Flächen (Anteile 0…1, von oben links), die größte zuerst.
    static func finde(_ bild: UIImage) async -> [CGRect] {
        if let fund = gemerkt.object(forKey: bild) { return fund.felder }
        guard let cgImage = bild.cgImage else { return [] }
        let lage = richtung(bild.imageOrientation)
        let felder = await Task.detached(priority: .userInitiated) { suche(cgImage, lage) }.value
        gemerkt.setObject(Fund(felder), forKey: bild)
        return felder
    }

    nonisolated private static func suche(_ bild: CGImage, _ lage: CGImagePropertyOrientation) -> [CGRect] {
        let menschen = VNDetectFaceRectanglesRequest()
        let tiere = VNDetectAnimalBodyPoseRequest()
        let sucher = VNImageRequestHandler(cgImage: bild, orientation: lage)
        // Einzeln: Scheitert eine Suche, zählt die andere trotzdem.
        try? sucher.perform([menschen])
        try? sucher.perform([tiere])
        var felder: [CGRect] = []
        for gesicht in menschen.results ?? [] { felder.append(gesicht.boundingBox) }
        for tier in tiere.results ?? [] {
            guard let punkte = try? tier.recognizedPoints(.head) else { continue }
            let sichere = punkte.values.filter { $0.confidence > 0.3 }.map(\.location)
            if let kopf = huelle(sichere) { felder.append(kopf) }
        }
        let groesste = felder.map(vonOben).sorted { $0.width * $0.height > $1.width * $1.height }
        return Array(groesste.prefix(3))
    }

    /// Fläche um Augen, Ohren und Nase mit etwas Rand für Maul und Stirn.
    nonisolated static func huelle(_ punkte: [CGPoint]) -> CGRect? {
        guard punkte.count >= 3, let links = punkte.map(\.x).min(), let rechts = punkte.map(\.x).max(),
              let unten = punkte.map(\.y).min(), let oben = punkte.map(\.y).max() else { return nil }
        let breite = rechts - links, hoehe = oben - unten
        let feld = CGRect(x: links, y: unten, width: breite, height: hoehe).insetBy(dx: -breite * 0.15, dy: -hoehe * 0.25)
        let ganz = feld.intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        return ganz.isNull || ganz.isEmpty ? nil : ganz
    }

    /// Vision zählt von unten, die App von oben.
    nonisolated static func vonOben(_ feld: CGRect) -> CGRect {
        CGRect(x: feld.minX, y: 1 - feld.maxY, width: feld.width, height: feld.height)
    }

    nonisolated private static func richtung(_ lage: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch lage {
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        default: return .up
        }
    }
}
