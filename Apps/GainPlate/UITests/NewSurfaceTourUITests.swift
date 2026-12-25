// UI-Rundgang durch den Hauptablauf der neuen Oberfläche (GainPlate, Paket P15, erster Teil).
// Eigenes Ziel `GainPlateUITests` mit eigenem Schema (D6); läuft nicht im normalen Bau und nicht in der CI-Prüfung.
// Nur vorhandene Beschriftungen werden benutzt (keine zusätzlichen Kennungen in der App). Start immer auf Deutsch,
// damit die Texte aus `Resources/de.lproj/Localizable.strings` stimmen.
import XCTest

@MainActor
final class NewSurfaceTourUITests: XCTestCase {

    // Texte aus Resources/de.lproj/Localizable.strings
    private let tabToday = "Heute"            // tab.today
    private let tabProgress = "Fortschritt"   // tab.progress
    private let tabProfile = "Profil"         // ns.tab.profile
    private let scanLabel = "Essen fotografieren"   // scan.title (Mittelknopf, Vorlesetext)
    private let scanShort = "Foto"                  // scan.short (Wort unter dem Mittelknopf)
    private let sheetTitle = "Eintragen"            // np45.sheet.title
    /// Die sechs Wege im Blatt „Eintragen“ (np45.choice.*)
    private let entryChoices = ["Foto", "Strichcode", "Suchen", "Gespeichert", "Training", "Gewicht"]
    /// Stufe 2 (GP-0025, `-surfaceStage2 YES`): Tätigkeitswörter, „Gemerkte wählen“ statt „Gespeichert“ (s2.np45.choice.*)
    /// Seit E13 (`Z2PlusSheet.tileOrder`) nur noch die vier Wege für Mahlzeiten; Training und Gewicht stehen anderswo.
    private let entryChoicesStage2 = ["Foto machen", "Strichcode scannen", "Suchen", "Gemerkte wählen"]
    private let rowDetails = "Meine Angaben"        // np13.row.angaben

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: Start

    private func launchNewSurface(stage2: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-newSurface", "YES", "-seedDemo", "YES", "-shotStage", "2",
            "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
        ]
        // GP-0263: In Stufe 2 öffnet die Mitte mit Zugang die Kamera (GP-0245). `-shotFree YES` nimmt den Zugang der
        // Bildschirmfotos weg, damit die Mitte wie ohne Abo das Blatt „Eintragen“ öffnet, das diese Tests prüfen.
        if stage2 { app.launchArguments += ["-surfaceStage2", "YES", "-shotFree", "YES"] }
        app.launch()
        return app
    }

    /// Erstes Element mit dieser Beschriftung (Knopf oder Text); die Menüleiste ist selbst gebaut, nicht die von iOS.
    private func element(_ app: XCUIApplication, _ label: String) -> XCUIElement {
        let button = app.buttons[label]
        if button.exists { return button }
        let text = app.staticTexts[label]
        if text.exists { return text }
        return button
    }

    /// Knopf, dessen Beschriftung so beginnt (Karten im Blatt fassen Titel und Erklärung zusammen).
    private func button(startingWith label: String, in app: XCUIApplication) -> XCUIElement {
        let predicate = NSPredicate(format: "label BEGINSWITH %@", label)
        return app.buttons.matching(predicate).firstMatch
    }

    // MARK: Rundgang

    /// Punkt 5 der Prüfliste: drei Reiter statt vier (Tagebuch ist abgeschaltet).
    func testReiterVorhanden() throws {
        let app = launchNewSurface()
        XCTAssertTrue(element(app, tabToday).waitForExistence(timeout: 20), "Reiter „Heute“ fehlt")
        XCTAssertTrue(element(app, tabProgress).exists, "Reiter „Fortschritt“ fehlt")
        XCTAssertTrue(element(app, tabProfile).exists, "Reiter „Profil“ fehlt")
        XCTAssertFalse(app.buttons["Tagebuch"].exists, "Reiter „Tagebuch“ darf in der neuen Oberfläche nicht stehen")
    }

    /// Plus-Knopf in der Mitte öffnet das Blatt „Eintragen“ mit sechs Wegen (Name des Tests bleibt).
    func testEintragenBlattHatFuenfWege() throws {
        let app = launchNewSurface()
        XCTAssertTrue(element(app, tabToday).waitForExistence(timeout: 20))
        var scan = app.buttons[scanLabel]
        if !scan.exists { scan = app.buttons[scanShort] }
        XCTAssertTrue(scan.waitForExistence(timeout: 10), "Mittelknopf (Foto/Plus) nicht gefunden")
        scan.tap()
        XCTAssertTrue(app.staticTexts[sheetTitle].waitForExistence(timeout: 10), "Blatt „Eintragen“ öffnet nicht")
        for choice in entryChoices {
            XCTAssertTrue(button(startingWith: choice, in: app).waitForExistence(timeout: 5),
                          "Weg „\(choice)“ fehlt im Blatt „Eintragen“")
        }
    }

    /// Stufe 2: dasselbe Blatt mit Tätigkeitswörtern, weiter sechs Wege in fester Reihenfolge.
    func testEintragenBlattStufe2HatTaetigkeitswoerter() throws {
        let app = launchNewSurface(stage2: true)
        XCTAssertTrue(element(app, tabToday).waitForExistence(timeout: 20))
        // Ohne Zugang (`-shotFree`) heißt der Mittelknopf „Essen fotografieren, gehört zu Premium“ (`pay5.scan.a11y`).
        let scan = button(startingWith: scanLabel, in: app)
        XCTAssertTrue(scan.waitForExistence(timeout: 10), "Mittelknopf (Foto/Plus) nicht gefunden")
        scan.tap()
        XCTAssertTrue(app.staticTexts[sheetTitle].waitForExistence(timeout: 10), "Blatt „Eintragen“ öffnet nicht")
        for choice in entryChoicesStage2 {
            XCTAssertTrue(button(startingWith: choice, in: app).waitForExistence(timeout: 5),
                          "Weg „\(choice)“ fehlt im Blatt „Eintragen“ (Stufe 2)")
        }
        XCTAssertFalse(button(startingWith: "Gespeichert", in: app).exists, "„Gespeichert“ darf in Stufe 2 nicht mehr stehen")
    }

    /// GP-0372 (P8): „Weitere Wege“ führt wirklich zu Speisekarte, Packung und Text (nach dem Antippen, nicht nur der Startreiter).
    func testWeitereWegeFuehrenZuSpeisekartePackungUndText() throws {
        let app = launchNewSurface(stage2: true)
        XCTAssertTrue(element(app, tabToday).waitForExistence(timeout: 20))
        button(startingWith: scanLabel, in: app).tap()
        let more = button(startingWith: "Speisekarte, Packung oder Text", in: app)
        XCTAssertTrue(more.waitForExistence(timeout: 10), "Zeile „Speisekarte, Packung oder Text“ fehlt")
        var tries = 0
        while !more.isHittable, tries < 4 { app.swipeUp(); tries += 1 }
        more.tap()
        XCTAssertTrue(button(startingWith: "Speisekarte fotografieren", in: app).waitForExistence(timeout: 10))
        XCTAssertTrue(button(startingWith: "Mehrere Packungen fotografieren", in: app).exists)
        let text = app.staticTexts.matching(NSPredicate(format: "label ==[c] %@", "Beschreiben statt fotografieren")).firstMatch
        tries = 0
        while !text.exists, tries < 4 { app.swipeUp(); tries += 1 }
        XCTAssertTrue(text.exists, "Feld zum Beschreiben fehlt")
    }

    /// Profil → „Meine Angaben“ öffnet die eigene Angaben-Seite.
    func testProfilMeineAngaben() throws {
        let app = launchNewSurface()
        XCTAssertTrue(element(app, tabProfile).waitForExistence(timeout: 20))
        element(app, tabProfile).tap()
        let row = button(startingWith: rowDetails, in: app)
        XCTAssertTrue(row.waitForExistence(timeout: 10), "Zeile „Meine Angaben“ fehlt im Profil")
        // GP-0356: „Meine Angaben“ steht jetzt unter „Selten gebraucht“ (Platz 3), ggf. unterhalb des sichtbaren Bereichs.
        var tries = 0
        while !row.isHittable, tries < 6 { app.swipeUp(); tries += 1 }
        row.tap()
        XCTAssertTrue(app.navigationBars[rowDetails].waitForExistence(timeout: 10),
                      "Seite „Meine Angaben“ öffnet nicht")
    }

    // MARK: Noch nicht verlässlich erreichbar

    func testFotoKameraOeffnet() throws {
        throw XCTSkip("wartet auf einen Testweg für die Kamera im Simulator (Foto über `-qaPhoto` aus dem Kern, siehe qa/UIAblauf)")
    }

    func testStrichcodeNummerEintragen() throws {
        throw XCTSkip("wartet auf eine Kennung am Eingabefeld „Strichcode-Nummer“ und auf einen Testweg ohne Netz (Open Food Facts)")
    }

    func testSuchenFindetDeutschenTreffer() throws {
        throw XCTSkip("wartet auf Paket P9/P10 (deutsche Lebensmittel-Datenbank und neues Suchen-Blatt)")
    }

    func testTestSchalterImProfil() throws {
        throw XCTSkip("wartet auf eine Kennung am Schalter „Neue Oberfläche (Test)“; er steht nur in der Test-Fassung (DepthTestLog.isAvailable)")
    }

    func testGewichtEintragenUndFortschritt() throws {
        throw XCTSkip("wartet auf Kennungen im Gewichts-Blatt (Zahlenfeld, Speichern) und stabile Beispieldaten")
    }
}
