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

    /// Der Aufnahmeknopf steht nur auf „Gespräche“. iOS öffnet die App sonst dort, wo ein früherer Test aufgehört hat (`-startTab home`).
    private func tapRecord() {
        let record = app.buttons["tab.record"]
        let isThere = record.waitForExistence(timeout: 20)
        XCTAssertTrue(isThere, "Kein Aufnahmeknopf. Zu sehen: " + (isThere ? "" : app.buttons.allElementsBoundByIndex.map(\.label).joined(separator: ", ")))
        record.tap()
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
        // Was hilft, ist der große Knopf; „Schließen“ steht darunter, und ein Menü ohne Inhalt gibt es nicht.
        let close = app.buttons["rec.close"]
        XCTAssertTrue(close.exists)
        XCTAssertGreaterThanOrEqual(button.frame.height, 55)
        XCTAssertLessThan(button.frame.maxY, close.frame.minY + 1)
        XCTAssertFalse(app.buttons["Mehr"].exists)
        button.tap()
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        XCTAssertTrue(settings.wait(for: .runningForeground, timeout: 20), "Die Einstellungen öffnen sich")
        settings.terminate()
    }

    /// Spracherkennung abgelehnt: Der Ton wird trotzdem aufgenommen, und die App sagt, dass der Text fehlt.
    func testDeniedSpeechStillRecords() {
        launch(["-qaRecord", "YES", "-qaMic", "tone", "-qaSpeech", "denied"])
        XCTAssertTrue(text(containing: "Die Spracherkennung ist nicht erlaubt").waitForExistence(timeout: 20))
        // Ein Wechsel der Erlaubnis in den Einstellungen würde die App und damit die Aufnahme beenden.
        XCTAssertFalse(app.buttons["rec.openSettings"].exists, "Während der Aufnahme führt kein Knopf hinaus")
        XCTAssertTrue(app.descendants(matching: .any)["Nimmt auf"].firstMatch.exists, "Die Aufnahme läuft")
    }

    /// Der Text folgt dem Ton: Beim Öffnen an einer Stelle und nach jedem Sprung steht der gerade gesprochene Absatz oben, der Anfang nicht.
    func testTranscriptFollowsTheSound() {
        launch(["-seedDemo", "YES", "-openFirst", "YES", "-shotTime", "345"])
        let first = text(containing: "Guten Morgen"), now = text(containing: "rufen Sie mich bitte gleich an")
        XCTAssertTrue(now.waitForExistence(timeout: 20), "05:38 ist zu sehen")
        XCTAssertTrue(waitUntil { self.isBelowTheHead(now) }, "05:38 steht oben: \(now.frame)")
        XCTAssertFalse(first.exists && first.isHittable, "Der Anfang ist weggerollt")
        // Zweimal 15 Sekunden weiter: 06:15 liegt im Absatz von 06:06.
        let forward = app.buttons["15 Sekunden vor"]
        forward.tap()
        forward.tap()
        let next = text(containing: "Machen Sie vorn bitte einen Termin")
        XCTAssertTrue(waitUntil { next.exists && self.isBelowTheHead(next) }, "06:06 rückt nach: \(next.frame)")
    }

    private func isBelowTheHead(_ element: XCUIElement) -> Bool {
        let height = app.windows.firstMatch.frame.height
        return element.frame.minY > height * 0.15 && element.frame.minY < height * 0.45
    }

    private func waitUntil(seconds: TimeInterval = 15, _ condition: @escaping () -> Bool) -> Bool {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        }
        return condition()
    }

    /// Bildschirmfotos und nachgebautes Mikrofon stellen keine Frage des Systems; eine offene läge über allen weiteren Bildern.
    func testPhotosNeverAskTheSystem() {
        app.resetAuthorizationStatus(for: .microphone)
        launch(["-seedDemo", "YES", "-shotDay", "2026-12-17", "-qaRecord", "YES", "-qaMic", "tone", "-qaStorage", "full"])
        XCTAssertTrue(text(containing: "zu wenig Speicher frei").waitForExistence(timeout: 25), "Ohne Antwort auf eine Frage geht es weiter")
        XCTAssertFalse(XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch.exists)
    }

    /// Ein Tipp führt zum Einverständnis; das iPhone fragt erst danach, und eine Seite dazwischen gibt es nicht.
    func testFirstStartIsOneTapAndConsent() {
        // Beispiele früherer Tests würden die Gratis-Woche verbrauchen.
        launch(["-seedEmpty", "YES", "-startTab", "home"])
        XCTAssertTrue(text(containing: "Noch kein Gespräch").waitForExistence(timeout: 20))
        app.terminate()
        app.resetAuthorizationStatus(for: .microphone)
        app.launchArguments = ["-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-shotStage", "0", "-qaPlan", "free", "-wortlaut.recordedAt", "()"]
        app.launch()
        let start = app.buttons["welcome.next"]
        XCTAssertTrue(start.waitForExistence(timeout: 20))
        XCTAssertTrue(text(containing: "Gespräche je Woche").exists, "Was gratis ist, steht vor dem ersten Tipp da")
        start.tap()
        let consent = app.buttons["consent.go"]
        XCTAssertTrue(consent.waitForExistence(timeout: 20), "Als Nächstes kommt das Einverständnis")
        let alert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        XCTAssertFalse(alert.waitForExistence(timeout: 3), "Zu früh gefragt")
        consent.tap()
        XCTAssertTrue(answerSystemAlert(allow: false), "Jetzt kommt die Frage nach dem Mikrofon")
        XCTAssertTrue(text(containing: "Ohne Zugriff auf das Mikrofon").waitForExistence(timeout: 20))
    }

    /// „Tonaufnahme übernehmen“ steht auf der Startseite und ist groß genug zum Treffen.
    func testImportIsOnTheHomePage() {
        launch(["-seedDemo", "YES", "-startTab", "home", "-qaPlan", "free"])
        let button = app.buttons["home.import"].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 20))
        XCTAssertGreaterThanOrEqual(button.frame.height, 43)
        XCTAssertGreaterThanOrEqual(button.frame.width, 43)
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

    /// „Wer spricht?“ beginnt mit der Liste; Mehrfachauswahl und Namen liegen darin, der Pfeil führt zurück.
    func testSpeakerSheetStartsWithTheList() {
        launch(["-seedDemo", "YES", "-openFirst", "YES", "-demoNaming", "YES", "-shotSheet", "speaker"])
        let many = app.buttons["speaker.many"]
        XCTAssertTrue(many.waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["speaker.skip"].exists)
        XCTAssertTrue(app.buttons["speaker.new"].exists)
        many.tap()
        XCTAssertTrue(app.buttons["speaker.single"].waitForExistence(timeout: 5))
        app.buttons["speaker.back"].tap()
        XCTAssertTrue(many.waitForExistence(timeout: 5))
    }

    /// Vor der allerersten Aufnahme kommt die Frage nach dem Einverständnis auch dann, wenn der Hinweis abgeschaltet ist.
    func testConsentComesBeforeTheFirstRecording() {
        launch(["-seedEmpty", "YES", "-startTab", "home", "-qaMic", "tone", "-qaSpeech", "denied", "-wortlaut.consentEachTime", "NO", "-wortlaut.recordedAt", "()"])
        tapRecord()
        let go = app.buttons["consent.go"]
        XCTAssertTrue(go.waitForExistence(timeout: 10), "Die Frage kommt vor der Aufnahme")
        XCTAssertTrue(text(containing: "aufnehmen und mitschreiben").exists)
        XCTAssertFalse(app.descendants(matching: .any)["Nimmt auf"].firstMatch.exists)
        go.tap()
        XCTAssertTrue(app.descendants(matching: .any)["Nimmt auf"].firstMatch.waitForExistence(timeout: 20), "Danach läuft die Aufnahme")
    }

    /// Abgeschaltet und nicht die erste: Die Aufnahme beginnt sofort.
    func testSwitchedOffConsentIsNotAskedAgain() {
        launch(["-seedDemo", "YES", "-demoCount", "1", "-startTab", "home", "-qaMic", "tone", "-qaSpeech", "denied", "-wortlaut.consentEachTime", "NO", "-wortlaut.recordedAt", "()"])
        tapRecord()
        XCTAssertTrue(app.descendants(matching: .any)["Nimmt auf"].firstMatch.waitForExistence(timeout: 20))
        XCTAssertFalse(app.buttons["consent.go"].exists)
    }

    /// Ohne Abo führen PDF und ein dritter Ordner zur Bezahlseite. `-qaPlan free`: Ein abgebrochener Kauf-Test kann im Simulator ein Abo
    /// hinterlassen; davon hängt dieser Test nicht ab.
    func testPDFNeedsPlus() {
        launch(["-seedDemo", "YES", "-openFirst", "YES", "-qaPlan", "free"])
        let share = app.buttons["Teilen"].firstMatch
        XCTAssertTrue(share.waitForExistence(timeout: 20))
        share.tap()
        let pdf = app.buttons["PDF"].firstMatch
        XCTAssertTrue(pdf.waitForExistence(timeout: 10))
        pdf.tap()
        XCTAssertTrue(app.buttons["plus.close"].waitForExistence(timeout: 10))
    }

    func testThirdFolderNeedsPlus() {
        launch(["-seedDemo", "YES", "-startTab", "folders", "-qaPlan", "free"])
        let new = app.buttons["Neuer Ordner"].firstMatch
        XCTAssertTrue(new.waitForExistence(timeout: 20))
        new.tap()
        XCTAssertTrue(app.buttons["plus.close"].waitForExistence(timeout: 10))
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
