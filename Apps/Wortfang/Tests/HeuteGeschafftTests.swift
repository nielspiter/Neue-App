import XCTest
@testable import Wortfang

/// „Für heute geschafft“: welche Fotos und Wörter dort stehen und wie sie nebeneinander liegen.
final class HeuteGeschafftTests: XCTestCase {
    private func wort(_ lemma: String, zuletzt: Date?) -> WordCard {
        var word = WordCard(language: "it", lemma: lemma, article: "il", plural: "", example: "", exampleTranslation: "",
                            translation: lemma + " de", confidence: "high", needsReview: false, due: Date())
        word.lastSeen = zuletzt
        return word
    }

    private func szene(_ titel: String, _ words: [WordCard]) -> SceneEntry {
        SceneEntry(title: titel, language: "it", date: Date(), photoFile: nil, starterID: nil, symbol: "photo", words: words)
    }

    func testOnlyWordsPractisedToday() {
        let heute = Date()
        let frueher = heute.addingTimeInterval(-3 * 86_400)
        let park = szene("Park", [wort("naso", zuletzt: heute), wort("erba", zuletzt: frueher), wort("collare", zuletzt: nil)])
        let alt = szene("Alt", [wort("pane", zuletzt: frueher)])
        let fotos = GeuebtesFoto.heute([park, alt], tag: Kalendertag.text(heute))
        XCTAssertEqual(fotos.map(\.szene.title), ["Park"])
        XCTAssertEqual(fotos.first?.geuebt, [park.words[0].id])
        XCTAssertTrue(GeuebtesFoto.heute([alt], tag: Kalendertag.text(heute)).isEmpty)
    }

    /// Dasselbe Wort in zwei Fotos zählt einmal.
    func testSameWordCountsOnce() {
        let heute = Date()
        let eins = szene("Eins", [wort("mela", zuletzt: heute)])
        let zwei = szene("Zwei", [wort("mela", zuletzt: heute), wort("pane", zuletzt: heute)])
        let fotos = GeuebtesFoto.heute([eins, zwei], tag: Kalendertag.text(heute))
        XCTAssertEqual(fotos.map(\.geuebt.count), [1, 1])
    }

    /// Hochformate zu zweit, Querformate über die ganze Breite; jedes Foto genau einmal.
    func testRowsShowEveryPhotoOnce() {
        XCTAssertEqual(GeuebtesFoto.reihen(hochformat: [true, true, false]), [[0, 1], [2]])
        XCTAssertEqual(GeuebtesFoto.reihen(hochformat: [false, true, true]), [[1, 2], [0]])
        XCTAssertEqual(GeuebtesFoto.reihen(hochformat: [true, false, true, true]), [[0, 2], [3], [1]])
        XCTAssertEqual(GeuebtesFoto.reihen(hochformat: [false]), [[0]])
        XCTAssertTrue(GeuebtesFoto.reihen(hochformat: []).isEmpty)
    }

    func testCountIsTranslated() {
        XCTAssertNotEqual(T("scene.practised"), "scene.practised")
        XCTAssertTrue(TN("scene.practised", 3).contains("3"))
    }
}
