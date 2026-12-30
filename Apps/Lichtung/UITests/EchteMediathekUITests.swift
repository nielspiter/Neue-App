import Vision
import XCTest

/// Läuft mit echten Bildern in der Fotos-Mediathek des Simulators: Zugriff, Durchsicht, Video abspielen, Abbruch und
/// Bestätigung der iOS-Rückfrage, Schutz des letzten Bildes einer Serie, wenn das beste außerhalb der App gelöscht wurde.
final class EchteMediathekUITests: XCTestCase {
    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    private let args = ["-shotStage", "2", "-uiTestSeed", "YES", "-uiTestVideoLimit", "1000",
                        "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"]

    override func setUp() { continueAfterFailure = false }

    private func launch(_ extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = args + extra
        app.launch()
        return app
    }

    /// Tippt in einer Systemabfrage auf den ersten passenden Knopf. Findet die Bedienhilfen-Abfrage ihn nicht (iOS 26 zeigt manche
    /// Abfragen in einem eigenen Prozess), wird der Knopf auf dem Bildschirm gelesen und an seiner Stelle getippt.
    // Die Abfragen kommen in der Sprache des iPhones, nicht der App: alle acht Sprachen der App.
    private static let refuse = ["Don’t Allow", "Don't Allow", "Nicht erlauben", "Ne pas autoriser", "No permitir", "Non consentire", "Não permitir", "Não Permitir", "Sta niet toe", "Nie pozwalaj"]
    private static let delete = ["Delete", "Löschen", "Supprimer", "Eliminar", "Elimina", "Apagar", "Verwijder", "Usuń"]
    private static let fullAccess = ["Allow Full Access", "Vollen Zugriff erlauben", "Allow Access to All Photos", "Zugriff auf alle Fotos erlauben",
                                     "Autoriser l’accès complet", "Permitir acceso total", "Consenti accesso completo", "Permitir acesso total",
                                     "Sta volledige toegang toe", "Pozwalaj na pełny dostęp"]

    /// Gelesen wird erst nach 30 Sekunden und dann selten: Eine Texterkennung braucht auf dem Prüfrechner über 20 Sekunden Rechenzeit. Im Lauf
    /// vom 28.12.2026 (52403228986) bremste sie den Simulator so, dass die Lösch-Rückfrage erst nach dem Ende der Wartezeit erschien.
    private func answer(_ labels: [String], in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let match = NSPredicate(format: "label IN %@", labels)
        let end = Date().addingTimeInterval(240)
        var nextReading = Date().addingTimeInterval(30)
        var seen: [String] = []
        while Date() < end {
            usleep(700_000)
            let button = springboard.buttons.matching(match).firstMatch
            if button.exists, button.isHittable {
                button.tap()
                // Ein Tipp in die Einblendung der Abfrage hinein geht verloren: Steht sie noch da, noch einmal.
                if isGone(button) { return }
                continue
            }
            guard Date() > nextReading else { continue }
            let words = read()
            seen = words.map(\.text)
            if let hit = words.first(where: { word in labels.contains { plain($0) == plain(word.text) } }) {
                springboard.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: hit.center.x, dy: hit.center.y)).tap()
                return
            }
            nextReading = Date().addingTimeInterval(45)
        }
        XCTFail("Systemabfrage nicht gefunden: \(labels). Auf dem Bildschirm: \(seen.joined(separator: " | "))", file: file, line: line)
    }

    private func isGone(_ element: XCUIElement) -> Bool {
        let end = Date().addingTimeInterval(8)
        while Date() < end {
            if !element.exists { return true }
            usleep(300_000)
        }
        return false
    }

    private func plain(_ s: String) -> String {
        s.replacingOccurrences(of: "’", with: "'").lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Text auf dem Bildschirm mit Mittelpunkt in Punkten.
    private func read() -> [(text: String, center: CGPoint)] {
        let image = XCUIScreen.main.screenshot().image
        guard let cg = image.cgImage else { return [] }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["en-US", "de-DE"]
        try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([request])
        return (request.results ?? []).compactMap { found in
            guard let text = found.topCandidates(1).first?.string else { return nil }
            let box = found.boundingBox
            return (text, CGPoint(x: box.midX * image.size.width, y: (1 - box.midY) * image.size.height))
        }
    }

    /// Leer, solange die Prüfleiste nicht zu sehen ist (etwa während sich eine Seite darüber schließt). `label` allein bräche den Test dann ab.
    private func label(_ id: String, _ app: XCUIApplication) -> String {
        let text = app.staticTexts[id].firstMatch
        return text.exists ? text.label : ""
    }

    private func count(_ app: XCUIApplication) -> Int? { Int(label("ui.count", app)) }

    private func wait(_ what: String, timeout: TimeInterval, _ condition: () -> Bool) {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end { if condition() { return }; usleep(400_000) }
        XCTFail(what + ". Auf dem Bildschirm: " + read().map(\.text).joined(separator: " | "))
    }

    private func photo(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    /// Fragt nach dem Zugriff und erlaubt ihn, falls er nicht schon vom Prüf-Lauf erteilt ist (Schema: `simctl privacy grant`).
    private func allowAccess(_ app: XCUIApplication) {
        let allow = app.buttons["access.ask"]
        guard allow.waitForExistence(timeout: 15) else { return }
        allow.tap()
        answer(Self.fullAccess, in: app)
    }

    /// Läuft nach dem großen Ablauf: Zugriff zurücksetzen, „Weiter“ muss die iOS-Abfrage zeigen und danach durchsehen.
    func testZugriffWirdErfragt() {
        let app = XCUIApplication()
        app.resetAuthorizationStatus(for: .photos)
        app.launchArguments = args
        app.launch()
        allowAccess(app)
        wait("Durchsicht nach dem Erlauben", timeout: 180) { label("ui.state", app) == "fertig" }
        XCTAssertGreaterThan(count(app) ?? 0, 0)
    }

    /// „Alle Daten löschen“ unter „Ich“, „Abo, Datenschutz und Hilfe“: Die Rückfrage nennt, was gelöscht wird und was bleibt, danach beginnt die App von vorn.
    func testAlleDatenLoeschen() {
        let app = XCUIApplication()
        app.launchArguments = ["-shotStage", "2", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"]
        app.launch()
        app.buttons["Ich"].firstMatch.tap()
        let about = app.buttons["me.about"].firstMatch
        XCTAssertTrue(about.waitForExistence(timeout: 30))
        for _ in 0..<4 where !about.isHittable { app.swipeUp() }
        about.tap()
        let delete = app.buttons["Alle Daten löschen"].firstMatch
        for _ in 0..<8 where !(delete.exists && delete.isHittable) { app.swipeUp() }
        XCTAssertTrue(delete.waitForExistence(timeout: 30))
        delete.tap()
        let confirm = app.buttons["Alles löschen"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 30), "Rückfrage fehlt")
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Gratis-Zähler dieses Monats'")).firstMatch.exists)
        photo("alle-daten-loeschen")
        confirm.tap()
        XCTAssertTrue(app.staticTexts["Aufräumen mit Begründung"].waitForExistence(timeout: 15), "Die App sollte von vorn beginnen")
    }

    func testDurchsichtUndLoeschenMitEchtenBildern() throws {
        // Eigene Bilder je Lauf, auch wenn die App vom letzten Lauf noch installiert ist: Dort fehlen die damals gelöschten.
        let run = ["-uiTestSeedRun", UUID().uuidString]
        var app = launch(run)
        allowAccess(app)
        wait("Durchsicht wird nicht fertig", timeout: 180) { label("ui.state", app) == "fertig" && label("ui.series", app) != "-1" }
        XCTAssertGreaterThanOrEqual(Int(label("ui.series", app)) ?? 0, 2, "Zwei Serien angelegt")
        XCTAssertGreaterThanOrEqual(Int(label("ui.duplicates", app)) ?? 0, 1, "Eine exakte Kopie angelegt")
        let before = count(app) ?? 0
        XCTAssertGreaterThan(before, 8)

        // P5: Video vor dem Löschen abspielen
        app.buttons["start.area.videos"].tap()
        let play = app.buttons["video.play"].firstMatch
        XCTAssertTrue(play.waitForExistence(timeout: 30))
        // Eine Geste überall: Antippen wählt aus, Halten öffnet groß.
        play.press(forDuration: 1)
        XCTAssertTrue(app.staticTexts["viewer.playing"].waitForExistence(timeout: 60), "Video spielt nicht")
        photo("video-spielt")
        app.buttons["viewer.close"].tap()
        // Unterseiten zeigen kein Menü: erst zurück zum Start.
        XCTAssertTrue(app.buttons["nav.back"].firstMatch.waitForExistence(timeout: 30))
        app.buttons["nav.back"].firstMatch.tap()

        // Erste Serie: großes Bild öffnen, die übrigen vormerken. Dabei wird noch nichts gelöscht.
        app.buttons["Serien"].firstMatch.tap()
        let row = app.buttons["series.row"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        let keeper = app.buttons["series.keeper"]
        XCTAssertTrue(keeper.waitForExistence(timeout: 30))
        keeper.tap()
        XCTAssertTrue(app.buttons["viewer.close"].waitForExistence(timeout: 30))
        app.buttons["viewer.close"].tap()
        let mark = app.buttons["series.mark"].firstMatch
        XCTAssertTrue(mark.waitForExistence(timeout: 30))
        mark.tap()
        sleep(1)
        XCTAssertEqual(count(app), before, "Vormerken löscht nichts")
        app.buttons["nav.back"].firstMatch.tap()

        // Weg-Stapel: Löschen abbrechen – nichts gezählt, kein Fehler
        let open = app.buttons["marked.open"].firstMatch
        XCTAssertTrue(open.waitForExistence(timeout: 30), "Vorgemerktes fehlt in der Liste")
        // Der Start bleibt im Hintergrund stehen, darf für VoiceOver aber nicht da sein: Auch er hat diese Zeile.
        XCTAssertEqual(app.buttons.matching(identifier: "marked.open").count, 1, "Die verdeckte Seite ist noch bedienbar")
        XCTAssertFalse(app.buttons["start.primary"].exists, "Knopf der verdeckten Seite")
        open.tap()
        let delete = app.buttons["pass.delete"].firstMatch
        XCTAssertTrue(delete.waitForExistence(timeout: 30))
        // „2 löschen“. Liegt vorn der Rest einer Serie aus einem früheren Lauf, ist es eins.
        let marked = Int(delete.label.filter(\.isNumber)) ?? 0
        XCTAssertGreaterThan(marked, 0, "Anzahl fehlt auf dem Löschknopf: \(delete.label)")
        delete.tap()
        answer(Self.refuse, in: app)
        // Der Knopf ist gesperrt, bis die App die Antwort verarbeitet hat; ein früherer Tipp ginge verloren.
        wait("Knopf nach dem Abbruch wieder frei", timeout: 60) { delete.isEnabled && count(app) == before }
        XCTAssertFalse(app.staticTexts["Nicht gelöscht"].exists, "Abbruch ist kein Fehler")

        // Bestätigen: die vorgemerkten Bilder weg, die Bilanz zählt genau diese
        delete.tap()
        answer(Self.delete, in: app)
        let balance = app.staticTexts["balance.count"].firstMatch
        XCTAssertTrue(balance.waitForExistence(timeout: 60), "Bilanz fehlt")
        XCTAssertTrue(balance.label.hasPrefix("\(marked) "), "Bilanz: \(balance.label)")
        photo("bilanz")
        app.buttons["balance.done"].tap()
        wait("\(marked) Bilder sollten weg sein", timeout: 60) { count(app) == before - marked }

        // Zweite Serie: bestes Bild wird außerhalb gelöscht, die App erfährt davon nichts (Beobachter aus)
        app.terminate()
        app = launch(run + ["-uiTestNoObserver", "YES", "-uiTestDeleteKeeper", "YES"])
        answer(Self.delete, in: app)
        wait("Bestes Bild sollte weg sein", timeout: 60) { count(app) == before - marked - 1 }
        XCTAssertGreaterThanOrEqual(Int(label("ui.series", app)) ?? 0, 1, "Die alte Liste zeigt die Serie noch")
        app.buttons["Serien"].firstMatch.tap()
        XCTAssertTrue(app.buttons["series.row"].firstMatch.waitForExistence(timeout: 30))
        // „Alle löschen“ steht am Ende der Liste.
        let all = app.buttons["bar.delete"].firstMatch
        for _ in 0..<8 where !(all.exists && all.isHittable) { app.swipeUp() }
        all.tap()
        let changed = app.staticTexts["Nichts gelöscht"]
        XCTAssertTrue(changed.waitForExistence(timeout: 60), "Hinweis fehlt")
        photo("nichts-geloescht")
        app.buttons["dialog.0"].tap()
        sleep(2)
        XCTAssertEqual(count(app), before - marked - 1, "Die übrigen Bilder der Serie müssen noch da sein")
    }
}
