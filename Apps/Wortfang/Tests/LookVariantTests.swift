import PhotoCore
import XCTest
@testable import Wortfang

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die ersten Wörter und der Abschluss einer schwachen Runde.
@MainActor
final class LookVariantTests: XCTestCase {
    func testStoreBuildAlwaysShowsTheCurrentLook() {
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false))
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("unbekannt", testBuild: true), .classic)
    }

    func testDeletingEverythingResetsTheLook() {
        XCTAssertTrue(AppDaten.schluessel.contains(LookVariant.storageKey))
    }

    func testWeakRoundMeansHalfOrLess() {
        XCTAssertTrue(SchwacheRunde.gilt(richtig: 2, gesamt: 8))
        XCTAssertTrue(SchwacheRunde.gilt(richtig: 4, gesamt: 8))
        XCTAssertFalse(SchwacheRunde.gilt(richtig: 5, gesamt: 8))
        XCTAssertTrue(SchwacheRunde.gilt(richtig: 0, gesamt: 1))
        XCTAssertFalse(SchwacheRunde.gilt(richtig: 0, gesamt: 0), "ohne Antwort gibt es nichts zu zeigen")
    }

    /// „Kommen morgen wieder“ stimmt: Ein falsches Wort ist genau am nächsten Tag dran.
    func testWrongWordsAreDueTomorrow() throws {
        let heute = Date()
        let word = WordCard(language: "it", lemma: "naso", article: "il", plural: "", example: "", exampleTranslation: "",
                            translation: "die Nase", confidence: "high", needsReview: false, due: heute)
        let danach = Wiederholung.falsch(word, now: heute)
        let morgen = try XCTUnwrap(TextLanguage.calendar.date(byAdding: .day, value: 1, to: heute))
        XCTAssertEqual(danach.dueDay, Kalendertag.text(morgen))
    }

    func testNewTextsExistInEveryForm() {
        for key in ["words.first.title", "words.first.body", "round.weak.title"] {
            for zahl in [1, 3, 8] { XCTAssertFalse(TN(key, zahl).contains(key)) }
        }
        XCTAssertTrue(TN("round.weak.title", 6).contains("6"))
        for look in LookVariant.allCases { XCTAssertFalse(look.title.hasPrefix("look.")) }
    }
}
