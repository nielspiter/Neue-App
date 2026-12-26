import XCTest

/// Wege, die sich nur in der laufenden App zeigen: abgelehnte Erlaubnisse, Menüs und Löschen.
/// Die Systemfragen sind echt, nur das Mikrofon ist bei Bedarf nachgebaut (der Simulator der Prüfung hat keines).
final class WortlautUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launch(_ arguments: [String]) {
        app.launchArguments = ["-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-shotStage", "2"] + arguments
        app.launch()
    }

    /// Beantwortet die nächste Systemfrage. Der ablehnende Knopf steht bei zwei Knöpfen immer zuerst.
    private func answerSystemAlert(allow: Bool, timeout: TimeInterval = 20) -> Bool {
        let alert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        guard alert.waitForExistence(timeout: timeout) else { return false }
        let labels = allow ? ["Allow", "OK", "Erlauben", "Allow While Using App"] : ["Don’t Allow", "Don't Allow", "Nicht erlauben"]
        // iOS 27 führt denselben Knopf doppelt auf, darum der erste Treffer.
        let button = labels.map { alert.buttons.matching(identifier: $0).firstMatch }.first { $0.exists } ?? alert.buttons.element(boundBy: allow ? alert.buttons.count - 1 : 0)
        button.tap()
        return true
    }

    private func text(containing part: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", part)).firstMatch
    }

    /// Mikrofon wirklich abgelehnt: Die App sagt es, und der Knopf führt in die iPhone-Einstellungen.
    func testDeniedMicrophoneLeadsToSettings() {
        app.resetAuthorizationStatus(for: .microphone)
        launch(["-qaRecord", "YES"])
        XCTAssertTrue(answerSystemAlert(allow: false), "Die Frage nach dem Mikrofon kommt")
        XCTAssertTrue(text(containing: "Ohne Zugriff auf das Mikrofon").waitForExistence(timeout: 20))
        let button = app.buttons["rec.openSettings"]
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        button.tap()
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        XCTAssertTrue(settings.wait(for: .runningForeground, timeout: 20), "Die Einstellungen öffnen sich")
        settings.terminate()
    }

    /// Spracherkennung abgelehnt: Der Ton wird trotzdem aufgenommen, und die App sagt, dass der Text fehlt.
    func testDeniedSpeechStillRecords() {
        launch(["-qaRecord", "YES", "-qaMic", "tone", "-qaSpeech", "denied"])
        XCTAssertTrue(text(containing: "Die Spracherkennung ist nicht erlaubt").waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["rec.openSettings"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["Nimmt auf"].firstMatch.exists, "Die Aufnahme läuft")
    }

    func testRedoMenuOffersTheLanguage() {
        launch(["-seedDemo", "YES", "-openFirst", "YES"])
        let more = app.buttons["Mehr"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout: 20))
        more.tap()
        let redo = app.buttons["Abschrift neu erstellen"].firstMatch
        XCTAssertTrue(redo.waitForExistence(timeout: 10), "Der Menüpunkt ist da")
        redo.tap()
        XCTAssertTrue(app.buttons["redo.go"].waitForExistence(timeout: 10))
        XCTAssertTrue(text(containing: "In welcher Sprache").exists)
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Englisch")).firstMatch.exists)
    }

    /// „Wer spricht?“ fragt nach einem Satz; Liste und Mehrfachauswahl liegen dahinter, der Pfeil führt zurück.
    func testSpeakerStepLeadsToTheListAndBack() {
        launch(["-seedDemo", "YES", "-openFirst", "YES", "-demoNaming", "YES", "-shotSheet", "speaker"])
        let list = app.buttons["speaker.list"]
        XCTAssertTrue(list.waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["speaker.skip"].exists)
        XCTAssertFalse(app.buttons["speaker.many"].exists)
        list.tap()
        XCTAssertTrue(app.buttons["speaker.many"].waitForExistence(timeout: 5))
        app.buttons["speaker.back"].tap()
        XCTAssertTrue(list.waitForExistence(timeout: 5))
    }

    func testDeleteAllAsksAndDeletes() {
        launch(["-seedDemo", "YES", "-startTab", "me", "-shotSheet", "deleteAll"])
        XCTAssertTrue(text(containing: "die letzten Suchbegriffe").waitForExistence(timeout: 20), "Die Rückfrage nennt, was gelöscht wird")
        app.buttons["Alles löschen"].firstMatch.tap()
        XCTAssertTrue(text(containing: "Alles gelöscht").waitForExistence(timeout: 20))
        app.buttons["OK"].firstMatch.tap()
        app.buttons["Gespräche"].firstMatch.tap()
        XCTAssertTrue(text(containing: "Noch kein Gespräch").waitForExistence(timeout: 10))
    }
}

/// P3: Läuft eine wirklich gesprochene Datei durch die Abschrift? Kann der Simulator keine Sprache auf dem Gerät erkennen,
/// wird der Test mit Begründung übersprungen und nie grün; es bleibt dann eine Prüfung am iPhone.
final class ZSpeechFileUITests: XCTestCase {
    func testSpokenFileIsTranscribed() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-qaSpeechFile", "YES"]
        app.launch()
        let alert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        if alert.waitForExistence(timeout: 15) { alert.buttons.element(boundBy: alert.buttons.count - 1).tap() }
        let result = app.staticTexts["qa.speech"]
        XCTAssertTrue(result.waitForExistence(timeout: 20))
        let done = expectation(for: NSPredicate(format: "label BEGINSWITH %@", "Ergebnis"), evaluatedWith: result)
        wait(for: [done], timeout: 400)
        print("P3-BEFUND: \(result.label)")
        let measured = result.label.components(separatedBy: " · ").filter { $0.contains("Prozent") }
        // Lief die Erkennung, lieferte aber nichts, ist das ein Fehler und kein Grund zum Überspringen.
        XCTAssertFalse(result.label.contains("lieferte aber keinen Text"), result.label)
        try XCTSkipIf(measured.isEmpty, "Keine Spracherkennung auf diesem Gerät, nichts geprüft. \(result.label)")
        for line in measured {
            let share = line.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }.last ?? 0
            XCTAssertGreaterThanOrEqual(share, 80, line)
        }
    }
}
