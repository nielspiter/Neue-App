import XCTest
@testable import Verabredet

/// Plan-Karte mit Person, Ort und einer Antwort aus ihrem Steckbrief.
final class VorteileTests: XCTestCase {
    func testPromptTakesTheFirstAnsweredQuestion() throws {
        let first = try XCTUnwrap(ProfilePrompt(sentences: ["Ich koche gern", "Am Kanal.", "Etwas Ernstes."]))
        XCTAssertEqual(first.number, 1)
        XCTAssertEqual(first.answer, "Ich koche gern.")
        XCTAssertEqual(first.rest, "Am Kanal. Etwas Ernstes.")
        XCTAssertEqual(first.questionKey, "prompt.1")

        let later = try XCTUnwrap(ProfilePrompt(sentences: ["  ", "", "Ruhe."]))
        XCTAssertEqual(later.number, 3)
        XCTAssertEqual(later.answer, "Ruhe.")
        XCTAssertEqual(later.rest, "")
    }

    func testNoPromptWithoutAnAnswer() {
        XCTAssertNil(ProfilePrompt(sentences: []))
        XCTAssertNil(ProfilePrompt(sentences: ["", " ", "\n"]))
        XCTAssertNil(ProfilePrompt(sentences: ["", "", "", "Ein vierter Satz zählt nicht."]))
    }

    func testEverySamplePersonOffersSomethingToTalkAbout() {
        for person in SampleContent.people {
            XCTAssertNotNil(ProfilePrompt(sentences: person.sentences), person.firstName)
            XCTAssertNotNil(person.portrait, person.firstName)
        }
    }

    func testQuestionsExistInEveryLanguageWithTheName() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let bundle = try XCTUnwrap(Bundle(path: path))
            for number in 1...3 {
                let key = "prompt.\(number)"
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertNotEqual(text, key, code)
                XCTAssertTrue(text.contains("%@"), code + " " + key)
            }
        }
    }
}
