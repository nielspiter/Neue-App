import UIKit

/// Fotos des Startpakets (`Resources/Startbilder`, zwölf mit KI erzeugt, acht echte und freie, siehe `BILDNACHWEISE.md`) und die Lage der Wörter darin:
/// Mitte und Größe, Anteile 0…1. Wörter ohne Ding im Bild („morgen“, „danke“) haben keine Lage und bekommen kein Schild.
enum StartBild {
    static func bild(_ starterID: String) -> UIImage? { UIImage(named: "start-\(starterID).jpg") }

    static let lagen: [String: [Double]] = {
        guard let url = Bundle.main.url(forResource: "Startlagen", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: [Double]].self, from: data)) ?? [:]
    }()

    static func lage(_ wordID: String?) -> CGPoint? {
        guard let wordID, let xy = lagen[wordID], xy.count == 4 else { return nil }
        return CGPoint(x: xy[0], y: xy[1])
    }

    static func umfang(_ wordID: String?) -> CGSize? {
        guard let wordID, let xy = lagen[wordID], xy.count == 4 else { return nil }
        return CGSize(width: xy[2], height: xy[3])
    }
}
