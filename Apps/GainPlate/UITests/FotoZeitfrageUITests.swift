// Nachprüfung 28.12.2026 (K18): Foto aus der Mediathek, Zeitpunkt unbekannt. Der ganze Weg mit Tippern: „Ins Tagebuch eintragen“ →
// Frage „Wann hast du das gegessen?“ → „Andere Zeit wählen“ → gestern → „Fertig“ → „Ins Tagebuch eintragen“. Der Eintrag gilt für
// gestern, an „Heute“ ändert sich nichts.
// `-qaAsksWhen YES` (nur Debug, `LibraryPhoto.isAutomated`) schaltet die Frage ein, die sonst in Bedien-Tests aus ist: Das Beispielfoto
// von `-qaShutter YES` gilt dann als Mediathek-Foto. Der Bildwähler von iOS selbst wird nicht bedient.
// Eigenes Ziel `GainPlateUITests`, läuft nicht im normalen Bau.
import XCTest

@MainActor
final class FotoZeitfrageUITests: XCTestCase {
    private let book = "Ins Tagebuch eintragen"

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAndereZeitBisZumEintragAmVortag() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-newSurface", "YES", "-surfaceStage2", "YES", "-seedDemo", "YES", "-shotStage", "2", "-qaShutter", "YES",
            "-qaAsksWhen", "YES", "-ns.photoIntroSeen", "YES", "-core.devUnlock", "YES",
            "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
        ]
        app.launch()
        let middle = app.buttons["Essen fotografieren"]
        XCTAssertTrue(middle.waitForExistence(timeout: 30))
        let eatenBefore = eaten(app)
        XCTAssertFalse(eatenBefore.isEmpty, "Tagessumme auf „Heute“ nicht gefunden")

        // Foto; davor kann einmalig die Zustimmung kommen.
        middle.tap()
        let shutter = app.buttons["Foto aufnehmen"]
        let agree = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Passt, Teller fotografieren")).firstMatch
        let end = Date().addingTimeInterval(40)
        while !shutter.exists, Date() < end {
            if agree.exists, agree.isSafelyHittable { agree.tap() }
            _ = shutter.waitForExistence(timeout: 1)
        }
        XCTAssertTrue(shutter.exists, "Auslöser nicht erreicht")
        shutter.tap()

        // Eintragen auf der fertigen Karte: Statt zu buchen, fragt die App.
        try tap(app, book, timeout: 60)
        XCTAssertTrue(app.staticTexts["Wann hast du das gegessen?"].waitForExistence(timeout: 15), "Die Frage erscheint nicht")
        shot(app, "zeitfrage-01-frage")
        try tap(app, "Andere Zeit wählen", timeout: 5)

        // Gestern wählen.
        let sheet = app.navigationBars["Wohin eintragen?"]
        XCTAssertTrue(sheet.waitForExistence(timeout: 10), "Zeitwahl öffnet nicht")
        try chooseYesterday(app)
        shot(app, "zeitfrage-02-gestern")
        sheet.buttons["Fertig"].tap()
        XCTAssertTrue(sheet.waitForNonExistence(timeout: 10), "Zeitwahl schließt nicht")

        // Der Kopf nennt gestern; jetzt wird gebucht, ohne zweite Frage.
        let yesterdayLabel = NSPredicate(format: "label CONTAINS %@", "Gestern")
        XCTAssertTrue(app.buttons.matching(yesterdayLabel).firstMatch.waitForExistence(timeout: 10), "Kopf nennt nicht „Gestern“")
        try tap(app, book, timeout: 10)
        let receipt = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@",
                                                                          "Gestern · ", "Gestern · ")).firstMatch
        let booked = receipt.waitForExistence(timeout: 10)
        shot(app, "zeitfrage-03-gebucht")
        XCTAssertFalse(app.staticTexts["Wann hast du das gegessen?"].exists, "Die Frage kommt ein zweites Mal")
        XCTAssertTrue(booked, "Der Beleg nennt nicht „Gestern“")

        // Zurück auf „Heute“: Die Karte ist weg, die heutige Summe ist unverändert.
        XCTAssertTrue(middle.waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["Ansehen und eintragen"].waitForNonExistence(timeout: 10), "Die Karte ist nach dem Eintragen noch da")
        XCTAssertEqual(eaten(app), eatenBefore, "Für heute eingetragen statt für gestern")
        QAProtokoll.melden("QA-ZEITFRAGE Frage → Andere Zeit → Gestern → eingetragen · Heute unverändert „\(eatenBefore)“")
    }

    // MARK: Hilfen

    /// Tag im Kalender des Datumsfelds antippen; am Monatsersten einen Monat zurück.
    private func chooseYesterday(_ app: XCUIApplication) throws {
        let calendar = Calendar(identifier: .gregorian)
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: Date()))
        let german = DateFormatter()
        german.locale = Locale(identifier: "de_DE")
        german.dateFormat = "d. MMMM"
        let picker = app.datePickers.firstMatch
        XCTAssertTrue(picker.waitForExistence(timeout: 5), "Kein Datumsfeld")
        let field = picker.buttons.firstMatch
        if field.exists { field.tap() } else { picker.tap() }
        let day = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", german.string(from: yesterday))).firstMatch
        if !day.waitForExistence(timeout: 5) {
            let back = app.buttons.matching(NSPredicate(format: "label IN %@", ["Vorheriger Monat", "Voriger Monat", "Previous Month"])).firstMatch
            XCTAssertTrue(back.waitForExistence(timeout: 5), "Kalender zeigt weder gestern noch „Vorheriger Monat“. \(labels(app))")
            back.tap()
        }
        XCTAssertTrue(day.waitForExistence(timeout: 5), "Gestern fehlt im Kalender. \(labels(app))")
        day.tap()
        // Kalender schließen: neben ihn tippen.
        let outside = app.otherElements["PopoverDismissRegion"].firstMatch
        if outside.exists { outside.tap() } else { app.navigationBars["Wohin eintragen?"].staticTexts.firstMatch.tap() }
    }

    private func tap(_ app: XCUIApplication, _ label: String, timeout: TimeInterval) throws {
        let end = Date().addingTimeInterval(timeout)
        repeat {
            let all = app.buttons.matching(NSPredicate(format: "label == %@", label)).allElementsBoundByIndex
            if let match = all.first(where: { $0.isSafelyHittable }) { match.tap(); return }
            _ = app.buttons.firstMatch.waitForExistence(timeout: 0.5)
        } while Date() < end
        shot(app, "zeitfrage-fehler")
        XCTFail("„\(label)“ nicht gefunden. \(labels(app))")
    }

    private func labels(_ app: XCUIApplication) -> String {
        "Knöpfe: " + app.buttons.allElementsBoundByIndex.prefix(40).map(\.label).filter { !$0.isEmpty }.joined(separator: " | ")
    }

    private func eaten(_ app: XCUIApplication) -> String {
        let predicate = NSPredicate(format: "label CONTAINS %@", "kcal gegessen")
        let button = app.buttons.matching(predicate).firstMatch
        if button.exists { return String(button.label.prefix(40)) }
        let text = app.staticTexts.matching(predicate).firstMatch
        return text.exists ? String(text.label.prefix(40)) : ""
    }

    private func shot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
