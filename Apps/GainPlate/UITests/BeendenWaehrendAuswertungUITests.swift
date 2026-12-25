// GP-0277 (Bewertung 9.12., U-1; Auftrag Koordinator): Foto auslösen, die App gleich danach beenden und neu starten.
// Erwartung: kein Geister-Eintrag (nichts ohne Tipp gebucht), höchstens eine Karte für dieses Foto (keine doppelte), und
// die Karte ist in einem klaren Zustand (fertig mit Werten oder weg, nie „läuft“ ohne laufende Auswertung).
// Kamera über `-qaShutter YES`, Auswertung ohne Netz mit dem Beispiel-Ergebnis der App. Eigenes Ziel, nicht in der CI-Prüfung.
import XCTest

@MainActor
final class BeendenWaehrendAuswertungUITests: XCTestCase {
    private let args = [
        "-newSurface", "YES", "-surfaceStage2", "YES", "-seedDemo", "YES", "-shotStage", "2", "-qaShutter", "YES",
        "-ns.photoIntroSeen", "YES", "-core.devUnlock", "YES",
        "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
    ]

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testBeendenGleichNachDemFoto() throws {
        let app = XCUIApplication()
        app.launchArguments = args
        app.launch()
        let middle = app.buttons["Essen fotografieren"]
        XCTAssertTrue(middle.waitForExistence(timeout: 20))
        let entriesBefore = entries(app)
        let eatenBefore = eaten(app)

        middle.tap()
        let shutter = app.buttons["Foto aufnehmen"]
        let agree = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Passt, Teller fotografieren")).firstMatch
        let end = Date().addingTimeInterval(30)
        while !shutter.exists, Date() < end {
            if agree.exists, agree.isHittable { agree.tap() }
            _ = shutter.waitForExistence(timeout: 1)
        }
        XCTAssertTrue(shutter.exists, "Auslöser nicht erreicht")
        shutter.tap()
        // Gleich beenden, während die Auswertung läuft oder gerade fertig wird.
        app.terminate()

        // Neu starten, ohne Beispieldaten neu anzulegen (sonst wäre der Vergleich mit vorher wertlos).
        let again = XCUIApplication()
        again.launchArguments = args
        if let i = again.launchArguments.firstIndex(of: "-seedDemo") { again.launchArguments[i + 1] = "NO" }
        again.launch()
        XCTAssertTrue(again.buttons["Essen fotografieren"].waitForExistence(timeout: 20))
        _ = again.staticTexts.firstMatch.waitForExistence(timeout: 3)

        let cardsReady = again.staticTexts.matching(NSPredicate(format: "label == %@", "Fertig ausgewertet")).count
        let cardsRunning = again.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Wird ausgewertet")).count
        let entriesAfter = entries(again)
        let eatenAfter = eaten(again)
        let line = "QA-BEENDEN Karten fertig \(cardsReady), laufend \(cardsRunning) · Einträge \(entriesBefore) → \(entriesAfter)"
            + " · „\(eatenBefore)“ → „\(eatenAfter)“"
        QAProtokoll.melden(line)
        let note = XCTAttachment(string: line)
        note.name = "privat-beenden"
        note.lifetime = .keepAlways
        add(note)
        let shot = XCTAttachment(screenshot: again.screenshot())
        shot.name = "privat-beenden-neustart"
        shot.lifetime = .keepAlways
        add(shot)

        XCTAssertLessThanOrEqual(cardsReady + cardsRunning, 1, "Doppelte Karte nach Neustart. \(line)")
        XCTAssertEqual(cardsRunning, 0, "Karte „läuft“ nach Neustart, obwohl keine Auswertung mehr läuft. \(line)")
        XCTAssertEqual(entriesAfter, entriesBefore, "Geister-Eintrag: ohne Tipp gebucht. \(line)")
        XCTAssertEqual(eatenAfter, eatenBefore, "Tagessumme ohne Tipp verändert. \(line)")
    }

    private func entries(_ app: XCUIApplication) -> Int {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", ", geschätzt,")).count
    }

    private func eaten(_ app: XCUIApplication) -> String {
        let predicate = NSPredicate(format: "label CONTAINS %@", "kcal gegessen")
        let button = app.buttons.matching(predicate).firstMatch
        return button.exists ? String(button.label.prefix(40)) : ""
    }
}
