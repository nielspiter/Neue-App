import UIKit

/// Gezeichnete Bilder des Startpakets (`Resources/Startbilder`, erzeugt mit `marke/demo/startbilder.py`) und die Lage der
/// gezeichneten Wörter darin. Wörter ohne Ding im Bild („morgen“, „danke“) haben keine Lage und bekommen kein Schild.
enum StartBild {
    static func bild(_ starterID: String) -> UIImage? { UIImage(named: "start-\(starterID).jpg") }

    static let lagen: [String: [Double]] = {
        guard let url = Bundle.main.url(forResource: "Startlagen", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: [Double]].self, from: data)) ?? [:]
    }()

    static func lage(_ wordID: String?) -> CGPoint? {
        guard let wordID, let xy = lagen[wordID], xy.count == 2 else { return nil }
        return CGPoint(x: xy[0], y: xy[1])
    }
}
