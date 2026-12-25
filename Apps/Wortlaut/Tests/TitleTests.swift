import XCTest
@testable import Wortlaut

/// Titel aus dem Inhalt statt aus dem ersten Satz.
final class TitleTests: XCTestCase {
    private func title(_ texts: [String], marked: Int? = nil, language: String = "de-DE") -> String {
        let segments = texts.enumerated().map { index, text in
            Segment(start: Double(index), end: Double(index) + 1, text: text, marked: index == marked)
        }
        return TitleSuggestion.make(from: segments, languageCode: language, fallback: "X")
    }

    func testTitleNamesTheTopicsOfADoctorsVisit() {
        XCTAssertEqual(title([
            "Guten Morgen. Ihre Blutwerte sind so weit unauffällig, nur das Eisen ist etwas niedrig.",
            "Muss ich da etwas einnehmen oder reicht die Ernährung?",
            "Ich würde zunächst drei Monate Eisentabletten empfehlen und dann noch einmal messen.",
            "Nehmen Sie die Tabletten bitte morgens, eine halbe Stunde vor dem Frühstück."
        ]), "Blutwerte, Eisentabletten")
    }

    func testGreetingsAndNamesAreNoTitle() {
        XCTAssertEqual(title(["Guten Morgen Frau Weber, Ihre Blutwerte sind gut."]), "Blutwerte")
        XCTAssertEqual(title(["Guten Morgen, Herr Doktor.", "Hallo Frau Weber."]), "X")
        XCTAssertEqual(title([]), "X")
        XCTAssertEqual(title(["ja genau", "Verstehe."]), "X", "Ohne Thema bleibt das Datum")
    }

    func testRepeatedAndMarkedTopicsWin() {
        XCTAssertEqual(title(["Wir haben kurz über den Parkplatz gesprochen.", "Dann kam die Heizung dran.", "Die alte Heizung ist laut.",
                              "Also wird die Heizung getauscht."]).contains("Heizung"), true)
        let texts = ["Erst ging es um den Urlaub und den Garten.", "Dann ganz kurz um die Kündigung der Wohnung, die zum Sommer kommt."]
        XCTAssertTrue(title(texts, marked: 1).contains("Kündigung"), title(texts, marked: 1))
    }

    /// Am Satzanfang ist jedes Wort groß; „Vielleicht“ ist trotzdem kein Thema.
    func testSentenceStartsAreNotMistakenForTopics() {
        XCTAssertEqual(title(["Vielleicht klappt es. Natürlich reden wir über den Mietvertrag. Natürlich bald."]), "Mietvertrag")
        XCTAssertEqual(title(["Wir warten noch auf das MRT."]), "MRT")
    }

    func testTitlesStayShort() {
        let long = title(["Es geht um die Haftpflichtversicherungsbedingungen und die Grundstücksverkehrsgenehmigung."])
        XCTAssertLessThanOrEqual(long.count, TitleSuggestion.maxLength)
        XCTAssertFalse(long.hasSuffix(","))
    }

    /// Je nach iPhone kennt Apple die Wortarten einer Sprache oder nicht. Nie darf der abgeschnittene Satzanfang herauskommen.
    func testOtherLanguagesNeverCutTheFirstSentence() {
        let samples = [("en-GB", "Good morning. Your blood results look fine, only your iron is a little low."),
                       ("fr-FR", "Bonjour. Vos analyses de sang sont plutôt normales, seul le fer est un peu bas."),
                       ("pl-PL", "Dzień dobry. Wyniki badania krwi są w zasadzie w normie."),
                       ("nl-NL", "Goedemorgen. Uw bloedwaarden zijn verder in orde.")]
        for (language, text) in samples {
            let result = title([text], language: language)
            print("TITEL \(language): \(result)")
            XCTAssertLessThanOrEqual(result.count, TitleSuggestion.maxLength, result)
            for greeting in ["Good", "Bonjour", "Dzień", "Goedemorgen"] { XCTAssertFalse(result.hasPrefix(greeting), result) }
        }
    }

    // MARK: Titel vom Modell auf dem iPhone

    private let text = "Ihre Blutwerte sind gut, nur das Eisen ist niedrig. Nehmen Sie drei Monate Tabletten."

    func testModelTitleIsTidiedAndUsed() async {
        let title = await OnDeviceTitle.write([text], languageCode: "de-DE") { _, _ in "„Blutwerte und Eisen“\nWeitere Worte" }
        XCTAssertEqual(title, "Blutwerte und Eisen")
    }

    func testInventedModelTitlesAreRefused() async {
        XCTAssertNil(OnDeviceTitle.accepted("Planung der Hochzeitsreise", for: text))
        XCTAssertNil(OnDeviceTitle.accepted("Blutwerte am 14.", for: text), "Die Zahl kommt im Gespräch nicht vor")
        XCTAssertNil(OnDeviceTitle.accepted("In diesem Gespräch geht es um die Blutwerte und das Eisen", for: text))
        XCTAssertNil(OnDeviceTitle.accepted("", for: text))
        let failed = await OnDeviceTitle.write([text], languageCode: "de-DE") { _, _ in throw OnDeviceSummary.Failure.failed }
        XCTAssertNil(failed)
    }

    // MARK: Neu abgeschrieben

    func testSuggestedTitleFollowsTheNewTextButOwnTitleStays() {
        let old = [Segment(start: 0, end: 1, text: "Es geht um den Mietvertrag.")]
        let new = TranscriptVersion(segments: [Segment(start: 0, end: 1, text: "Es geht um den Arbeitsvertrag.")], gaps: [], languageCode: "de-DE")
        let suggested = Conversation(title: "Mietvertrag", segments: old)
        suggested.replaceTranscript(with: new)
        XCTAssertEqual(suggested.title, "Arbeitsvertrag")
        let own = Conversation(title: "Anruf bei Oma", segments: old)
        own.replaceTranscript(with: new)
        XCTAssertEqual(own.title, "Anruf bei Oma")
    }

    // MARK: Zeile am Kaufknopf

    /// Der Tag der ersten Abbuchung und der Betrag stehen in jeder Sprache da.
    func testDueLineNamesTheDayOfTheCharge() {
        let saved = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        defer { UserDefaults.standard.set(saved, forKey: AppLanguageChoice.storageKey) }
        let today = Date(timeIntervalSince1970: 1_797_940_800) // 22.12.2026
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let text = PlusPlan.due(isYearly: true, price: "4,99 €", trialDays: 7, today: today)
            XCTAssertTrue(text.contains("29") && text.contains("4,99 €"), "\(code): \(text)")
            for need in [T("plus.f.ai"), T("plus.f.noSummary")] {
                XCTAssertTrue(need.contains("Apple Intelligence") && need.contains("iOS 26"), "Die Voraussetzung steht vor dem Kauf da, \(code): \(need)")
            }
        }
    }
}
