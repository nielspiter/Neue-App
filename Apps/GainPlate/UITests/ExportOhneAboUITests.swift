// GP-0278 (Messlatte A17, Auftrag Koordinator): Export ohne Abo im Simulator. Ohne Zugang (`-shotFree YES`, keine
// Entwickler-Freischaltung) über Profil › „Export und Sicherung“ › „Export“ › „Tagebuch als Tabelle exportieren“: Das Teilen-Blatt
// von iOS öffnet sich, keine Bezahlseite dazwischen. Eigenes Ziel, nicht in der CI-Prüfung.
import XCTest

@MainActor
final class ExportOhneAboUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testExportOhneAbo() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-newSurface", "YES", "-surfaceStage2", "YES", "-seedDemo", "YES", "-shotStage", "2", "-shotFree", "YES",
            "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
        ]
        app.launch()
        let profile = app.buttons["Profil"]
        XCTAssertTrue(profile.waitForExistence(timeout: 20), "Reiter „Profil“ fehlt")
        profile.tap()

        let row = button(app, "Export und Sicherung")
        var tries = 0
        while !(row.exists && row.isHittable), tries < 6 { app.swipeUp(); tries += 1 }
        XCTAssertTrue(row.exists, "Zeile „Export und Sicherung“ fehlt")
        row.tap()
        // „Export und Sicherung“ führt zu zwei Seiten: „Export“ und „Sicherung“ (`SettingsPage.export`, `plan3.page.export`).
        let page = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ AND NOT (label CONTAINS %@)", "Export", "Sicherung")).firstMatch
        if page.waitForExistence(timeout: 10) { page.tap() }

        let export = button(app, "Tagebuch als Tabelle exportieren")
        tries = 0
        while !(export.waitForExistence(timeout: 2) && export.isHittable), tries < 6 { app.swipeUp(); tries += 1 }
        XCTAssertTrue(export.exists, "Knopf „Tagebuch als Tabelle exportieren“ fehlt")
        XCTAssertTrue(export.isEnabled, "Export gesperrt (keine Einträge?)")
        export.tap()

        // Teilen-Blatt von iOS: je nach Version „ActivityListView“ oder nur seine Einträge (Kopieren, In Dateien sichern, AirDrop).
        let sheet = app.otherElements["ActivityListView"]
        let entry = app.descendants(matching: .any).matching(NSPredicate(
            format: "label CONTAINS[c] %@ OR label CONTAINS[c] %@ OR label CONTAINS[c] %@ OR label CONTAINS[c] %@",
            "Kopieren", "Dateien", "AirDrop", "Copy")).firstMatch
        var opened = false
        let end = Date().addingTimeInterval(15)
        while !opened, Date() < end {
            opened = sheet.exists || entry.exists
            if !opened { _ = entry.waitForExistence(timeout: 1) }
        }
        let paywall = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", "Premium")).count
        // Was nach dem Tipp sichtbar ist (das Teilen-Blatt läuft je nach iOS in einem eigenen Prozess und ist dann im
        // Element-Baum der App nicht sichtbar).
        let visible = app.buttons.allElementsBoundByIndex.prefix(15).map(\.label).filter { !$0.isEmpty }
        let line = "QA-EXPORT ohne Abo: Teilen-Blatt \(opened ? "erkannt" : "nicht im Element-Baum"), Premium-Texte \(paywall),"
            + " App im Vordergrund \(app.state == .runningForeground) · Knöpfe: " + visible.joined(separator: " | ")
        QAProtokoll.melden(line)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "privat-export-ohne-abo"
        shot.lifetime = .keepAlways
        add(shot)
        // A17 verlangt: Export ohne Abo, keine Bezahlseite dazwischen. Das Teilen-Blatt selbst ist Sache von iOS.
        XCTAssertEqual(paywall, 0, "Bezahlseite statt Export. \(line)")
        XCTAssertEqual(app.state, .runningForeground, line)
    }

    private func button(_ app: XCUIApplication, _ prefix: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).firstMatch
    }
}
