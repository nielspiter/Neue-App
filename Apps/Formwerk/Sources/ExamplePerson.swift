import UIKit

/// Zwei Beispielpersonen für den Einstieg. Die Fotos sind mit KI erzeugt, diese Menschen gibt es nicht (siehe BILDNACHWEISE.md).
/// Die Linien sind aus genau diesen Fotos vermessen, in denselben Maßen wie `BodyOutline`.
enum ExamplePerson: String, CaseIterable {
    case man = "beispiel-mann", woman = "beispiel-frau"

    /// Breite durch Höhe beider Fotos.
    static let aspect: CGFloat = 640.0 / 1536.0

    /// Einmal geladen, in fester Reihenfolge.
    static let pictures: [(image: UIImage, outline: BodyOutline)] = allCases.compactMap(\.picture)

    var picture: (image: UIImage, outline: BodyOutline)? {
        guard let image = data("jpg").flatMap({ UIImage(data: $0) }),
              let outline = data("json").flatMap({ try? JSONDecoder().decode(BodyOutline.self, from: $0) }) else { return nil }
        return (image: image, outline: outline)
    }

    private func data(_ type: String) -> Data? {
        Bundle.main.url(forResource: rawValue, withExtension: type).flatMap { try? Data(contentsOf: $0) }
    }
}
