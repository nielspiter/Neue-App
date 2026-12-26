import SwiftUI

/// Zwei Beispielpersonen für den Einstieg. Die Fotos sind mit KI erzeugt, diese Menschen gibt es nicht (siehe BILDNACHWEISE.md).
/// Die Linien sind aus genau diesen Fotos vermessen, in denselben Maßen wie `BodyOutline`.
enum ExamplePerson: String, CaseIterable {
    case man = "beispiel-mann", woman = "beispiel-frau"

    /// Breite durch Höhe beider Fotos.
    static let aspect: CGFloat = 640.0 / 1536.0

    /// Einmal geladen, in fester Reihenfolge.
    static let pictures: [(image: UIImage, outline: BodyOutline)] = allCases.compactMap(\.picture)

    var picture: (image: UIImage, outline: BodyOutline)? { ExampleFile.load(rawValue) }
}

/// Dieselbe Beispielperson am ersten Tag und heute, für die Beispiel-Check-ins der Bildschirmfotos. Ebenfalls mit KI erzeugt.
/// Schultern und Taille sind an der echten Kante im Foto gemessen; die gezeichnete Linie läuft drei Bildpunkte weiter außen.
enum ExampleCheckIn: String, CaseIterable {
    case first = "beispiel-anfang", now = "beispiel-heute"

    var picture: (image: UIImage, outline: BodyOutline)? { ExampleFile.load(rawValue) }
}

/// Foto und zugehörige Linie aus dem Ordner `Beispielpersonen`.
private enum ExampleFile {
    static func load(_ name: String) -> (image: UIImage, outline: BodyOutline)? {
        guard let picture = data(name, "jpg"), let image = UIImage(data: picture) else { return nil }
        guard let line = data(name, "json") else { return nil }
        guard let outline = try? JSONDecoder().decode(BodyOutline.self, from: line) else { return nil }
        // Wie bei jedem Foto eines Nutzers: ohne Ärmelkanten, auf dem Foto selbst mit (`onPhoto`).
        return (image: image, outline: outline.withoutSleeves())
    }

    private static func data(_ name: String, _ type: String) -> Data? {
        Bundle.main.url(forResource: name, withExtension: type).flatMap { try? Data(contentsOf: $0) }
    }
}

/// Steht unter jedem Beispielfoto, wie auf dem Einstieg.
struct ExampleNote: View {
    /// Stehen Zahlen auf derselben Seite, sagt der Satz, dass sie nicht aus diesen Fotos stammen.
    var hasNumbers = true
    /// Der Wert direkt auf dem Foto stammt aus dessen eigener Linie; nur die übrigen Zahlen sind Beispiele.
    var isMeasured = false

    private var text: String {
        guard hasNumbers else { return T("example.person") }
        return T("example.person") + " " + (isMeasured ? T("example.numbers.photo") : T("example.numbers"))
    }

    var body: some View {
        Text(text).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
    }
}

/// Steht bei den Werten der Beispiel-Check-ins, solange sie im Verlauf liegen. Bei eigenen Fotos nie.
struct ExampleValuesNote: View {
    var body: some View {
        if ScreenshotSupport.showsExamples {
            Text(T("example.values")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
        }
    }
}
