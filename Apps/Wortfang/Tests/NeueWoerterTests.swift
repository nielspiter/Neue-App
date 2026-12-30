import XCTest
@testable import Wortfang

/// Gleich nach dem Sichern: eine Übung nur mit den neuen Wörtern, mit Hören, Nachsprechen und Satz.
final class NeueWoerterTests: XCTestCase {
    private func wort(_ lemma: String) -> WordCard {
        WordCard(language: "it", lemma: lemma, article: "il", plural: "", example: "Il \(lemma) è qui.", exampleTranslation: "",
                 translation: lemma + " de", confidence: "high", needsReview: false, due: Date())
    }

    func testRoundUsesOnlyTheNewWordsAndIncludesSpeaking() {
        let neu = [wort("caffè"), wort("piatto")]
        let vorrat = neu + [wort("uovo"), wort("libro"), wort("tavolo")]
        var rng = Rundenzufall(fest: 1)
        let aufgaben = RundenPlan.neu(neu, vorrat: vorrat, sprechen: true, rng: &rng)
        let ids = Set(neu.map(\.id))
        XCTAssertTrue(aufgaben.allSatisfy { ids.contains($0.ziel.id) })
        XCTAssertEqual(aufgaben.filter { $0.art == .hoeren }.count, 2)
        XCTAssertEqual(aufgaben.filter { $0.art == .sprechen }.count, 2)
        XCTAssertTrue(aufgaben.contains { $0.art == .satz })
    }

    func testWithoutSpeechRecognitionThereIsNoSpeakingTask() {
        var rng = Rundenzufall(fest: 1)
        let neu = [wort("caffè")]
        let aufgaben = RundenPlan.neu(neu, vorrat: neu, sprechen: false, rng: &rng)
        XCTAssertFalse(aufgaben.contains { $0.art == .sprechen })
        XCTAssertFalse(aufgaben.isEmpty)
    }
}
