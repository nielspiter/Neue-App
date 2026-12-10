import XCTest
@testable import Wiederwert

/// WW-0271: Bedienhilfen bei größter Schrift. Leerer Stapel: Knopf-Etikett bricht nicht mitten im Wort; Profil: Feld
/// „fester Satz“ hat mindestens 44 Tippfläche. Quelltext-Proben, weil es ohne Mac keine Bildschirmprüfung gibt.
final class WW0271LargeTextTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar: \(path)")
        }
        return text
    }

    func testWoerterGetrennt() {
        XCTAssertEqual(LargeType.words("Teil fotografieren"), ["Teil", "fotografieren"])
        XCTAssertEqual(LargeType.words("Photograph  an item"), ["Photograph", "an", "item"], "doppelte Leerzeichen ohne leeres Wort")
        XCTAssertEqual(LargeType.words("Foto"), ["Foto"])
    }

    func testStapelKnopfWortFuerWort() throws {
        let stack = try source("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains("WholeWordLabel(title: NewSurface.isOn ? T(\"stack.scan.first.new\") : T(\"stack.scan.first\"), systemImage: \"camera\")"))
        let large = try source("Sources/Views/LargeType.swift")
        XCTAssertTrue(large.contains("ViewThatFits(in: .horizontal)"))
        XCTAssertTrue(large.contains("Label(title, systemImage: systemImage)"), "passt es, bleibt das Etikett wie bisher")
        XCTAssertTrue(large.contains(".minimumScaleFactor(0.6)"))
        XCTAssertTrue(large.contains(".accessibilityLabel(title)"), "VoiceOver liest den ganzen Titel")
    }

    func testSignaturFeldTippflaeche() throws {
        let text = try source("Sources/Views/SignatureCard.swift")
        XCTAssertTrue(text.contains(".lineLimit(1...3)\n                .frame(minHeight: 44, alignment: .leading)"))
        XCTAssertFalse(text.contains("reservesSpace"), "Feld bleibt optisch einzeilig")
        XCTAssertTrue(text.contains("set: { draft = ListingSignature.typing($0) }"), "Eingabe unverändert (WW-0130)")
    }
}
