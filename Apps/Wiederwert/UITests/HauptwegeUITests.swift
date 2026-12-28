// WW-0175: Weitere Wege der neuen Oberfläche im Simulator (Bewertung 02:15 Nr. 3 und 4), je Weg eine Zeile
// „QA-TIPPS <Weg> n/Grenze: …“ im Log und eine feste Grenze:
//  - Erststart: Fragebogen (5 Seiten, WW-0158) bis zum Ergebnis des ersten Fotos. Grenze 8 = 5 Seiten + Zustimmung +
//    Foto-Knopf + Auslöser (der Masterplan nennt keine Zahl; „Einrichtungsfragen raus aus dem Hauptweg“).
//  - Zweites Teil (Hauptaufgabe, Messlatte Nr. 33): Foto-Knopf bis Inserat. Grenze 4 = Soll Abschnitt 11 „schnell 5 + 1“
//    ohne den Teilen-Knopf in der Vorschau und ohne das Teilen-Menü. WW-0277: Inserat = Inserate je Börse nach
//    „Angebot erstellen“ (`createOffers`).
//  - Häkchen-Tafel (Masterplan Kaskade „ab 2 Teilen und 2 Börsen“): drei Teile im Stapel, dann vom Stapel bis zur Tafel
//    Teile × Börsen. Grenze 3 („Mehr“, „Bei mehreren Börsen einstellen“, „Weiter (n)“ nach „Teile wählen“); der
//    Masterplan nennt keine Zahl, die Grenze ist der heutige Aufbau (WW-0082), damit ein zusätzlicher Schritt auffällt.
//  - Übergabe an eine Börse (WW-0277, neuer Weg ab Werk; der bisherige Weg „Inserat weitergeben“ mit Einstell-Hilfe liegt
//    im Archiv `resultHandover`): vom Ergebnis „Angebot erstellen“ und „Veröffentlichen“ bis zum Blatt mit „An Kleinanzeigen
//    übergeben“ (2 Tipps, „ErsteUebergabe“); dann der Knopf bis in die Börse selbst (Webseite in Safari, die App fehlt im
//    Simulator, WW-0183), Grenze 3 vom Ergebnis aus; Rückkehr in das Blatt und ein Tipp zum nächsten Inserat (Vinted).
//    Feste Namen (`Video12OfferViews.swift`): `createOffers`, `offerRow.<Börse>`, `publishOffers`, `handOver.<Börse>`,
//    `publishNext`, `closePublish`, `isOnline.<Börse>`.
// Start mit `-qaReset YES` (frische Installation), Kamera über `-qaShutter YES`, Auswertung mit dem Beispiel-Ergebnis
// ohne Netz. Eigenes Ziel `WiederwertUITests`, nicht in der normalen CI. Vorhandene deutsche Beschriftungen, ab dem
// Ergebnis feste Namen (WW-0277, siehe oben).
import XCTest

/// Untersuchung „Zurück aus der Einstell-Hilfe“: Zustand vorher/nachher; ausgegeben von `PruefBedienhilfenUITests.tearDown`.
enum QABefunde {
    nonisolated(unsafe) static var lines: [String] = []
    nonisolated(unsafe) static var helperVisits = 0
    static func add(_ line: String) { lines.append(line) }
}

/// Untersuchung „Rundgang Foto bis Inserat hängt“ (Läufe 48456350449, 48456637582): Schritte mit Zeit, sichtbare Knöpfe und
/// der Schritt, nach dem es hing; ausgegeben von `PruefBedienhilfenUITests.tearDown` als „QA-ABLAUF“.
enum QAAblauf {
    nonisolated(unsafe) static var lines: [String] = []
    nonisolated(unsafe) static var current = "Start"
    static func add(_ line: String) { lines.append(line) }
}

/// WW-0192: Zeiten „Foto bis Ergebnis“ aller Rundgänge; ausgegeben von `PruefBedienhilfenUITests.tearDown` (läuft zuletzt,
/// nur sein Ende bleibt im gekürzten CI-Protokoll).
enum QAZeiten {
    nonisolated(unsafe) static var lines: [String] = []  // Tests laufen nacheinander
    static func add(_ line: String) { lines.append(line) }
}

@MainActor
final class HauptwegeUITests: XCTestCase {
    private var app: XCUIApplication!
    /// Alle QA-TIPPS-Zeilen dieser Klasse; am Ende noch einmal zusammen ausgegeben, weil die CI nur das Ende des
    /// Protokolls behält (die Zeilen früherer Wege wären sonst abgeschnitten).
    nonisolated(unsafe) private static var lines: [String] = []  // nur nacheinander laufende Tests

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override class func tearDown() {
        for line in lines { print("QA-TIPPS-ZUSAMMEN " + line) }
        super.tearDown()
    }

    private func launch(stage: Int) {
        app = XCUIApplication()
        app.launchArguments = [
            "-qaReset", "YES", "-newSurface", "YES", "-shotStage", String(stage), "-qaShutter", "YES",
            "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
        ]
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
    }

    // MARK: Wege

    func testErststartBisErstesErgebnis() throws {
        launch(stage: 0)
        var taps: [String] = []
        let order = ["Einverstanden", "Foto aufnehmen", "Überspringen", "Weiter", "Fairer Preis",
                     "Erstes Teil fotografieren", "#createListing", "Fotografieren"]
        try walk(order, once: ["Foto aufnehmen", "Erstes Teil fotografieren", "#createListing", "Fotografieren"],
                 until: { self.resultVisible() }, taps: &taps, shotPrefix: "privat-erststart")
        // FM3: ohne die Fragen Erfahrung und Monatsziel; gezählt 5 (Weiter, Überspringen, Fairer Preis, Zustimmung, Auslöser).
        report("Erststart", taps, limit: 5)
    }

    func testDreiTeileZweitesTeilUndTafel() throws {
        launch(stage: 2)
        // Teil 1 (mit der einmaligen Zustimmung), abgelegt über „Angebot erstellen“ (WW-0277, `createOffers`).
        var first: [String] = []
        try photograph(taps: &first, shotPrefix: "privat-tafel-teil1")
        try createOffers(taps: &first)
        try closeResult(taps: &first)

        // Teil 2: die Hauptaufgabe beim zweiten Mal (Messlatte Nr. 33): Foto bis Inserate je Börse.
        var second: [String] = []
        try photograph(taps: &second, shotPrefix: "privat-tafel-teil2")
        try createOffers(taps: &second)
        XCTAssertTrue(offersVisible(), "Teil 2: keine Inserate je Börse")
        shot("privat-tafel-teil2-inserat")
        report("ZweitesTeil", second, limit: 4)
        var rest: [String] = []
        try closeResult(taps: &rest)

        // Teil 3: ebenso. „Angebot erstellen“ legt das Teil ab; nur „Schließen“ reichte nicht (ein Beispiel-Ergebnis ohne
        // Vermittler legt die App beim Schließen bewusst nicht ab, `ResultClose.shouldAsk`, `isDemo`). WW-0277: Die
        // Börsen-Einrichtung beim dritten Weitergeben (WW-0163) gehört zum bisherigen Weg (Archiv `resultHandover`); ab Werk
        // stehen die Börsen aus dem Profil (Vorauswahl des Landes) als Häkchen im Ergebnis.
        try photograph(taps: &rest, shotPrefix: "privat-tafel-teil3")
        try createOffers(taps: &rest)
        try closeResult(taps: &rest)

        // Vom Stapel zur Häkchen-Tafel.
        var board: [String] = []
        try tapButton("Mehr", taps: &board)
        try tapButton("Bei mehreren Börsen einstellen", taps: &board)
        // Erst „Teile wählen“ (alle tafelfähigen vorgewählt), dann die Tafel Teile × Börsen.
        XCTAssertTrue(app.staticTexts["Teile wählen"].waitForExistence(timeout: 10), "Auswahl der Teile nicht offen. \(visibleButtons())")
        shot("privat-tafel-teile")
        XCTAssertTrue(button(startingWith: "Weiter (3)").waitForExistence(timeout: 5), "Nicht alle drei Teile vorgewählt. \(visibleButtons())")
        try tapButton("Weiter (", taps: &board)
        XCTAssertTrue(app.staticTexts["Wo einstellen?"].waitForExistence(timeout: 10), "Häkchen-Tafel nicht offen. \(visibleButtons())")
        shot("privat-tafel-offen")
        report("Tafel", board, limit: 3)
    }

    /// WW-0190 (Bewertung 11:07, 5b „Tafel mit abgehaktem Teil“): Teil 1 wird bei Kleinanzeigen als eingestellt abgehakt
    /// (WW-0277: nach der Übergabe mit „Ist bei Kleinanzeigen online“ im Ergebnis). Die Tafel zeigt dort „schon eingestellt“ statt eines Schalters und lässt die übrigen Felder
    /// wählbar; danach läuft „Inserate erstellen“ mit „Inserat 1 von n“ bis „Fertig“ durch. Grenze: je Inserat ein Tipp
    /// („Weiter zum nächsten“ bzw. „Fertig“) plus „Inserate erstellen“.
    func testTafelMitAbgehaktemTeilBisFertig() throws {
        launch(stage: 2)
        var setup: [String] = []
        // Teil 1: Inserate je Börse erstellen, an Kleinanzeigen übergeben (Webseite in Safari, die App fehlt im Simulator)
        // und danach „Ist bei Kleinanzeigen online“ (`isOnline.kleinanzeigen`) tippen. WW-0277: früher der Schalter
        // „Bei Kleinanzeigen eingestellt“ in der Einstell-Hilfe des bisherigen Wegs (Archiv `resultHandover`); beides setzt
        // dasselbe (`markListed` wie `setListed`), und „online“ setzt nur der Tipp des Nutzers.
        try photograph(taps: &setup, shotPrefix: "privat-haken-teil1")
        try createOffers(taps: &setup)
        try openPublish(taps: &setup)
        let opened = handOverInSafari("kleinanzeigen", taps: &setup)
        XCTAssertNotNil(opened, "Börse (Webseite in Safari) nicht geöffnet")
        app.activate()
        try closePublish(taps: &setup)
        let online = app.buttons["isOnline.kleinanzeigen"].firstMatch
        XCTAssertTrue(reveal(online), "„Ist bei Kleinanzeigen online“ fehlt nach der Übergabe. \(visibleButtons())")
        online.tap()
        setup.append("isOnline.kleinanzeigen")
        shot("privat-haken-abgehakt")
        try closeResult(taps: &setup)
        // Teil 2 und 3: Inserate erstellen (legt das Teil ab) und zurück in den Stapel.
        for part in 2...3 {
            try photograph(taps: &setup, shotPrefix: "privat-haken-teil\(part)")
            try createOffers(taps: &setup)
            try closeResult(taps: &setup)
        }

        // Tafel: drei Teile, bei Teil 1 steht Kleinanzeigen als „schon eingestellt“.
        var board: [String] = []
        try tapButton("Mehr", taps: &board)
        try tapButton("Bei mehreren Börsen einstellen", taps: &board)
        XCTAssertTrue(button(startingWith: "Weiter (3)").waitForExistence(timeout: 10), "Nicht alle drei Teile vorgewählt. \(visibleButtons())")
        try tapButton("Weiter (", taps: &board)
        XCTAssertTrue(app.staticTexts["Wo einstellen?"].waitForExistence(timeout: 10), "Häkchen-Tafel nicht offen. \(visibleButtons())")
        XCTAssertTrue(app.staticTexts["Kleinanzeigen: online"].waitForExistence(timeout: 5),
                      "Abgehaktes Teil nicht als „online“ auf der Tafel")
        shot("privat-haken-tafel")
        let create = button(startingWith: "Veröffentlichen (")
        XCTAssertTrue(create.waitForExistence(timeout: 5), "Kein „Veröffentlichen“. \(visibleButtons())")
        let total = Int(create.label.filter(\.isNumber)) ?? 0
        XCTAssertGreaterThan(total, 0, "Tafel ohne vorgewählte Felder: \(create.label)")
        try tapButton("Veröffentlichen (", taps: &board)
        // Seit Runde 6: erst fehlende Angaben (hier alle übersprungen), dann dieselbe Reihe wie überall.
        var steps: [String] = []
        while app.buttons["missingSkip"].firstMatch.waitForExistence(timeout: 3) { app.buttons["missingSkip"].firstMatch.tap() }
        XCTAssertTrue(app.buttons["closePublish"].firstMatch.waitForExistence(timeout: 10), "Reihe „Veröffentlichen“ nicht offen. \(visibleButtons())")
        app.buttons["closePublish"].firstMatch.tap()
        steps.append("closePublish")
        XCTAssertTrue(app.buttons["Mehr"].waitForExistence(timeout: 10), "Nach „Fertig“ nicht zurück im Stapel. \(visibleButtons())")
        report("TafelDurchlauf", board + steps, limit: 3 + total + 1,
               note: "\(total) Inserate; Kleinanzeigen bei Teil 1 als „schon eingestellt“")
    }

    func testUebergabeAnEineBoerse() throws {
        launch(stage: 2)
        var setup: [String] = []
        try photograph(taps: &setup, shotPrefix: "privat-boerse-1")
        // WW-0277: vom Ergebnis „Angebot erstellen“ und „Veröffentlichen“ bis zum Blatt mit „An Kleinanzeigen übergeben“
        // (früher: „Inserat weitergeben“ → Börse auf der Karte → Einstell-Hilfe; liegt im Archiv `resultHandover`).
        var first: [String] = []
        try createOffers(taps: &first)
        try openPublish(taps: &first)
        shot("privat-boerse-hilfe-1")
        report("ErsteUebergabe", first, limit: 2)

        // WW-0183: bis in die Börse. „An Kleinanzeigen übergeben“ legt die Fotos ab, kopiert Titel und Beschreibung und
        // öffnet Kleinanzeigen; im Simulator fehlt die App, also geht die Webseite in Safari auf. Die Frage nach dem Ablegen
        // der Fotos wird verneint (die Börse öffnet trotzdem, WW-0073).
        var into = first
        let opened = handOverInSafari("kleinanzeigen", taps: &into)
        XCTAssertNotNil(opened, "Börse (Webseite in Safari) nicht geöffnet")
        guard let safari = opened else { return }
        let onKleinanzeigen = safari.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS[c] %@ OR value CONTAINS[c] %@", "kleinanzeigen", "kleinanzeigen"))
            .firstMatch.waitForExistence(timeout: 15)
        XCTAssertTrue(onKleinanzeigen, "Safari zeigt nicht Kleinanzeigen")
        let shotSafari = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shotSafari.name = "privat-boerse-safari"
        shotSafari.lifetime = .keepAlways
        add(shotSafari)
        report("BisInDieBoerse", into, limit: 3,
               note: "vom Ergebnis bis zur Börse selbst: Angebot erstellen, Veröffentlichen, übergeben (Webseite, App fehlt im Simulator)")
        // Zurück in Wiederwert: Das Blatt „Veröffentlichen“ steht noch da.
        app.activate()
        XCTAssertTrue(app.buttons["handOver.kleinanzeigen"].firstMatch.waitForExistence(timeout: 15),
                      "Rückkehr nicht in das Blatt „Veröffentlichen“. \(visibleButtons())")

        // Nächste Börse: ein Tipp zum nächsten Inserat (Vinted, Reihenfolge der Börsen).
        var other: [String] = []
        let next = app.buttons["publishNext"].firstMatch
        XCTAssertTrue(reveal(next), "„Nächstes Inserat“ (publishNext) fehlt. \(visibleButtons())")
        try tapSettled(next, taps: &other)
        XCTAssertTrue(reveal(app.buttons["handOver.vinted"].firstMatch),
                      "Nächstes Inserat (Vinted) nicht erreicht. \(visibleButtons())")
        report("AndereBoerse", other, limit: 1)
    }

    /// Eine Seite zurück (Zurück-Knopf der Navigationsleiste).
    private func goBack(taps: inout [String]) throws {
        let back = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(back.waitForExistence(timeout: 5), "Kein Zurück-Knopf. \(visibleButtons())")
        let label = back.label
        back.tap()
        taps.append(label)
    }

    // MARK: Bausteine

    /// Foto-Knopf (Stapel), ggf. Zustimmung, Auslöser, bis das Ergebnis steht.
    /// WW-0192 (Lauf 48386336882: Ergebnis erst an der 120-s-Grenze): Zeit je Foto vom Foto-Knopf bis zum Ergebnis messen und
    /// als „QA-ZEIT“ festhalten; die Bedienhilfen-Klasse gibt die Zeilen am Ende des Protokolls aus (`QAZeiten`).
    private func photograph(taps: inout [String], shotPrefix: String) throws {
        let order = ["Einverstanden", "Foto aufnehmen", "Nächstes Teil fotografieren", "Erstes Teil fotografieren",
                     "#createListing", "Fotografieren"]
        let start = Date()
        defer {
            let seconds = Date().timeIntervalSince(start)
            QAZeiten.add(String(format: "%@ %.1f s%@", shotPrefix, seconds, resultVisible() ? "" : " (kein Ergebnis)"))
        }
        try walk(order, once: ["Foto aufnehmen", "Nächstes Teil fotografieren", "Erstes Teil fotografieren",
                               "#createListing", "Fotografieren"],
                 until: { self.resultVisible() }, taps: &taps, shotPrefix: shotPrefix)
    }

    /// Ergebnis schließen; fragt die App „Teil im Stapel ablegen?“, wird abgelegt.
    private func closeResult(taps: inout [String]) throws {
        let close = app.buttons["Schließen"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 10), "Kein „Schließen“ im Ergebnis. \(visibleButtons())")
        close.tap()
        taps.append("Schließen")
        let keep = app.buttons[UIAreaName.keepButton].firstMatch
        if keep.waitForExistence(timeout: 3) {
            keep.tap()
            taps.append(UIAreaName.keepButton)
        }
        XCTAssertTrue(app.buttons["Mehr"].waitForExistence(timeout: 15) || button(startingWith: "Nächstes Teil").exists,
                      "Nicht zurück im Stapel. \(visibleButtons())")
    }

    /// WW-0277: Ergebnisseite steht, sobald „Angebot erstellen“ (`createOffers`) da ist.
    private func resultVisible() -> Bool { app.buttons["createOffers"].firstMatch.exists }

    /// WW-0277: Inserate je Börse (`offerRow.<Börse>`) und „Veröffentlichen“ (`publishOffers`) sind da.
    private func offersVisible() -> Bool {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "offerRow.")).firstMatch.waitForExistence(timeout: 10)
            && app.buttons["publishOffers"].firstMatch.waitForExistence(timeout: 5)
    }

    /// WW-0277: im Ergebnis „Angebot erstellen“ tippen (je angehakter Börse ein Inserat; legt das Teil ab).
    private func createOffers(taps: inout [String]) throws {
        let create = app.buttons["createOffers"].firstMatch
        XCTAssertTrue(reveal(create), "„Angebot erstellen“ (createOffers) fehlt. \(visibleButtons())")
        create.tap()
        taps.append("createOffers")
        XCTAssertTrue(offersVisible(), "Keine Inserate je Börse nach „Angebot erstellen“. \(visibleButtons())")
    }

    /// WW-0277: „Veröffentlichen“ tippen, bis das Blatt mit „An Kleinanzeigen übergeben“ (`handOver.kleinanzeigen`) steht.
    private func openPublish(taps: inout [String]) throws {
        let publish = app.buttons["publishOffers"].firstMatch
        XCTAssertTrue(reveal(publish), "„Veröffentlichen“ (publishOffers) fehlt. \(visibleButtons())")
        publish.tap()
        taps.append("publishOffers")
        XCTAssertTrue(reveal(app.buttons["handOver.kleinanzeigen"].firstMatch),
                      "Blatt „Veröffentlichen“ ohne „An Kleinanzeigen übergeben“. \(visibleButtons())")
    }

    /// WW-0277: Blatt „Veröffentlichen“ über „Schließen“ (`closePublish`) zu.
    private func closePublish(taps: inout [String]) throws {
        let close = app.buttons["closePublish"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 15), "Blatt „Veröffentlichen“ nicht da. \(visibleButtons())")
        close.tap()
        taps.append("closePublish")
        Thread.sleep(forTimeInterval: 1.0)
    }

    /// WW-0277: im Blatt „An <Börse> übergeben“ (`handOver.<id>`) tippen und warten, bis Safari vorn ist (die App der Börse
    /// fehlt im Simulator). Lauf 48361210092: auf einem überlasteten Mac dauert es; darum auf den Zustand von Safari warten
    /// und nur zwischendurch Systemfragen (Fotos) verneinen, insgesamt bis 60 s. Gibt Safari zurück, wenn es aufging.
    private func handOverInSafari(_ id: String, taps: inout [String]) -> XCUIApplication? {
        let button = app.buttons["handOver." + id].firstMatch
        XCTAssertTrue(reveal(button), "„An … übergeben“ (handOver.\(id)) fehlt. \(visibleButtons())")
        let label = button.label
        button.tap()
        taps.append(label)
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        let until = Date().addingTimeInterval(60)
        while Date() < until {
            if safari.wait(for: .runningForeground, timeout: 8) { return safari }
            dismissAlerts()
        }
        return nil
    }

    /// WW-0277: Wischt nach oben, bis das Element da ist und seine Mitte im Fenster liegt (Ergebnisseite und Liste im Blatt
    /// legen weiter unten Liegendes erst beim Scrollen an). Nur `waitForExistence` und `snapshot()`, kein `isHittable`.
    private func reveal(_ element: XCUIElement, swipes: Int = 8) -> Bool {
        for _ in 0..<swipes {
            if element.waitForExistence(timeout: 2), inWindow(element) { return true }
            app.swipeUp()
        }
        return element.waitForExistence(timeout: 2) && inWindow(element)
    }

    /// Vorhanden, endlicher, nicht leerer Rahmen, Mitte im Fenster (über `snapshot()`, abfangbar).
    private func inWindow(_ element: XCUIElement) -> Bool {
        guard let frame = (try? element.snapshot())?.frame, frame.minX.isFinite, frame.minY.isFinite, !frame.isEmpty else {
            return false
        }
        let window = (try? app.windows.firstMatch.snapshot())?.frame ?? .zero
        return window.isEmpty || window.contains(CGPoint(x: frame.midX, y: frame.midY))
    }

    /// Tippt der Reihe nach den ersten sichtbaren, bedienbaren Knopf aus `order`, bis `until` stimmt (höchstens 120 s).
    private func walk(_ order: [String], once: Set<String>, until done: () -> Bool, taps: inout [String],
                      shotPrefix: String) throws {
        var used = Set<String>()
        // WW-0192: 180 s statt 120 s (überlasteter Mac; Zeiten stehen als QA-ZEIT im Protokoll).
        let deadline = Date().addingTimeInterval(180)
        while Date() < deadline {
            if done() { return }
            dismissAlerts()
            var tapped = false
            for prefix in order where !used.contains(prefix) {
                // WW-0277: „#name“ sucht einen Knopf über seinen festen Namen (z. B. „Angebot einstellen +“ = `createListing`).
                let candidates = prefix.hasPrefix("#")
                    ? app.buttons.matching(identifier: String(prefix.dropFirst())).allElementsBoundByIndex
                    : app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).allElementsBoundByIndex
                guard let target = candidates.first(where: { $0.exists && $0.isHittable && $0.isEnabled }) else { continue }
                let label = target.label
                target.tap()
                taps.append(label)
                if once.contains(prefix) { used.insert(prefix) }
                shot(String(format: "%@-%02d", shotPrefix, taps.count))
                tapped = true
                break
            }
            if !tapped { _ = app.buttons.firstMatch.waitForExistence(timeout: 1) }
            if taps.count > 25 { break }
        }
        XCTAssertTrue(done(), "Ziel nicht erreicht nach \(taps). \(visibleButtons())")
    }

    private func tapButton(_ prefix: String, taps: inout [String]) throws {
        let target = try scrollTo(button(startingWith: prefix))
        let label = target.label
        target.tap()
        taps.append(label)
    }

    /// Tippt erst, wenn der Rahmen des Knopfes in zwei Messungen (0,5 s Abstand) gleich ist. Nur `snapshot()` (abfangbar),
    /// kein `isHittable` und kein Wischen: für Knöpfe oben auf der Seite, die eingefügte Karten verschieben können.
    private func tapSettled(_ element: XCUIElement, taps: inout [String]) throws {
        XCTAssertTrue(element.waitForExistence(timeout: 15), "Nicht gefunden: \(element). \(visibleButtons())")
        var last = (try? element.snapshot())?.frame
        let until = Date().addingTimeInterval(8)
        while Date() < until {
            Thread.sleep(forTimeInterval: 0.5)
            let now = (try? element.snapshot())?.frame
            if let now, now == last, !now.isEmpty { break }
            last = now
        }
        let label = element.label
        element.tap()
        taps.append(label)
    }

    private func button(startingWith prefix: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).firstMatch
    }

    /// Wartet auf das Element und scrollt, bis es antippbar ist.
    private func scrollTo(_ element: XCUIElement) throws -> XCUIElement {
        XCTAssertTrue(element.waitForExistence(timeout: 15), "Nicht gefunden: \(element). \(visibleButtons())")
        var swipes = 0
        while !element.isHittable && swipes < 8 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(element.isHittable, "Nicht antippbar: \(element.label)")
        return element
    }

    private func dismissAlerts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for label in ["Nicht erlauben", "Don’t Allow", "Don't Allow", "OK"] {
            let button = springboard.alerts.buttons[label]
            if button.exists { button.tap() }
        }
    }

    private func visibleButtons() -> String {
        "Knöpfe: " + app.buttons.allElementsBoundByIndex.filter(\.exists).prefix(30).map(\.label).joined(separator: " | ")
    }

    private func report(_ path: String, _ taps: [String], limit: Int, note: String? = nil) {
        let line = "QA-TIPPS \(path) \(taps.count)/\(limit): " + taps.joined(separator: " → ") + (note.map { " (\($0))" } ?? "")
        print(line)
        Self.lines.append(line)
        let attachment = XCTAttachment(string: line)
        attachment.name = "privat-tipps-\(path)"
        attachment.lifetime = .keepAlways
        add(attachment)
        XCTAssertLessThanOrEqual(taps.count, limit, line)
    }

    private func shot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
