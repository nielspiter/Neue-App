// WW-0175: Weitere Wege der neuen Oberfläche im Simulator (Bewertung 02:15 Nr. 3 und 4), je Weg eine Zeile
// „QA-TIPPS <Weg> n/Grenze: …“ im Log und eine feste Grenze:
//  - Erststart: Fragebogen (5 Seiten, WW-0158) bis zum Ergebnis des ersten Fotos. Grenze 8 = 5 Seiten + Zustimmung +
//    Foto-Knopf + Auslöser (der Masterplan nennt keine Zahl; „Einrichtungsfragen raus aus dem Hauptweg“).
//  - Zweites Teil (Hauptaufgabe, Messlatte Nr. 33): Foto-Knopf bis Inserat. Grenze 4 = Soll Abschnitt 11 „schnell 5 + 1“
//    ohne den Teilen-Knopf in der Vorschau und ohne das Teilen-Menü.
//  - Häkchen-Tafel (Masterplan Kaskade „ab 2 Teilen und 2 Börsen“): drei Teile im Stapel, dann vom Stapel bis zur Tafel
//    Teile × Börsen. Grenze 3 („Mehr“, „Bei mehreren Börsen einstellen“, „Weiter (n)“ nach „Teile wählen“); der
//    Masterplan nennt keine Zahl, die Grenze ist der heutige Aufbau (WW-0082), damit ein zusätzlicher Schritt auffällt.
//  - Übergabe an eine Börse (WW-0179): Beim ersten Teil wird die Börse auf der Karte gewählt (2 Tipps, „ErsteUebergabe“);
//    ab dem zweiten Teil öffnet „Inserat weitergeben“ die zuletzt benutzte Börse direkt. Grenze 1 (Messlatte Nr. 33,
//    Übergabe „mit einem Tipper“). „Andere Börse wählen“ muss dort sichtbar sein.
//    WW-0183: danach der große Knopf bis in die Börse selbst (Webseite in Safari, die App fehlt im Simulator), Grenze 2
//    vom Ergebnis aus; Rückkehr in die Einstell-Hilfe.
// Start mit `-qaReset YES` (frische Installation), Kamera über `-qaShutter YES`, Auswertung mit dem Beispiel-Ergebnis
// ohne Netz. Eigenes Ziel `WiederwertUITests`, nicht in der normalen CI. Nur vorhandene deutsche Beschriftungen.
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
        let order = ["Einverstanden", "Foto aufnehmen", "Überspringen", "Weiter", "Anfänger", "Kein Ziel", "Fairer Preis",
                     "Erstes Teil fotografieren", "#createListing", "Fotografieren"]
        try walk(order, once: ["Foto aufnehmen", "Erstes Teil fotografieren", "#createListing", "Fotografieren"],
                 until: { self.resultVisible() }, taps: &taps, shotPrefix: "privat-erststart")
        report("Erststart", taps, limit: 8)
    }

    func testDreiTeileZweitesTeilUndTafel() throws {
        launch(stage: 2)
        // Teil 1 (mit der einmaligen Zustimmung), abgelegt über „Inserat weitergeben“.
        var first: [String] = []
        try photograph(taps: &first, shotPrefix: "privat-tafel-teil1")
        try tapButton("Inserat weitergeben", taps: &first)
        try closeResult(taps: &first)

        // Teil 2: die Hauptaufgabe beim zweiten Mal (Messlatte Nr. 33).
        var second: [String] = []
        try photograph(taps: &second, shotPrefix: "privat-tafel-teil2")
        try tapButton("Inserat weitergeben", taps: &second)
        XCTAssertTrue(goalAfterHandover(), "Teil 2: weder Vorschau noch Börsen-Hilfe")
        shot("privat-tafel-teil2-inserat")
        report("ZweitesTeil", second, limit: 4)
        var rest: [String] = []
        try closeResult(taps: &rest)

        // Teil 3: auch weitergeben. Beim dritten Teil kommt einmal die Börsen-Einrichtung (WW-0163), mit „Fertig“
        // übernommen (Vorauswahl des Landes). Nur „Schließen“ reicht nicht: Ein Beispiel-Ergebnis (ohne Vermittler) legt die
        // App beim Schließen bewusst nicht ab (`ResultClose.shouldAsk`, `isDemo`); das dritte Teil fehlte sonst auf der Tafel.
        try photograph(taps: &rest, shotPrefix: "privat-tafel-teil3")
        try tapButton("Inserat weitergeben", taps: &rest)
        // WW-0178: erst die Einrichtungsseite an ihrem Titel erkennen, nicht an irgendeinem „Fertig“.
        XCTAssertTrue(app.staticTexts["Wo stellst du ein?"].waitForExistence(timeout: 10),
                      "Börsen-Einrichtung beim dritten Teil fehlt. \(visibleButtons())")
        let finish = app.buttons["Fertig"].firstMatch
        XCTAssertTrue(finish.waitForExistence(timeout: 5), "Kein „Fertig“ in der Einrichtung. \(visibleButtons())")
        shot("privat-tafel-einrichtung")
        finish.tap()
        rest.append("Fertig")
        if goalAfterHandover() == false, button(startingWith: "Inserat weitergeben").exists {
            try tapButton("Inserat weitergeben", taps: &rest)
        }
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

    /// WW-0190 (Bewertung 11:07, 5b „Tafel mit abgehaktem Teil“): Teil 1 wird in der Einstell-Hilfe bei Kleinanzeigen als
    /// eingestellt abgehakt. Die Tafel zeigt dort „schon eingestellt“ statt eines Schalters und lässt die übrigen Felder
    /// wählbar; danach läuft „Inserate erstellen“ mit „Inserat 1 von n“ bis „Fertig“ durch. Grenze: je Inserat ein Tipp
    /// („Weiter zum nächsten“ bzw. „Fertig“) plus „Inserate erstellen“.
    func testTafelMitAbgehaktemTeilBisFertig() throws {
        launch(stage: 2)
        var setup: [String] = []
        // Teil 1: Börse auf der Karte wählen und dort „Bei Kleinanzeigen eingestellt“ abhaken.
        try photograph(taps: &setup, shotPrefix: "privat-haken-teil1")
        try tapButton("Inserat weitergeben", taps: &setup)
        let row = try scrollTo(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@",
                                                               "Kleinanzeigen", "offen")).firstMatch)
        row.tap()
        XCTAssertTrue(app.staticTexts["Bei Kleinanzeigen einstellen"].waitForExistence(timeout: 10), "Einstell-Hilfe nicht offen")
        let listed = try scrollTo(app.switches["Bei Kleinanzeigen eingestellt"].firstMatch)
        listed.tap()
        XCTAssertEqual(listed.value as? String, "1", "Abhaken bei Kleinanzeigen hat nicht gegriffen")
        shot("privat-haken-abgehakt")
        try leaveHandover(taps: &setup)
        // Teil 2 und 3: weitergeben (Teil 3 mit der einmaligen Börsen-Einrichtung) und zurück in den Stapel.
        for part in 2...3 {
            try photograph(taps: &setup, shotPrefix: "privat-haken-teil\(part)")
            try tapButton("Inserat weitergeben", taps: &setup)
            if app.staticTexts["Wo stellst du ein?"].waitForExistence(timeout: 4) {
                app.buttons["Fertig"].firstMatch.tap()
                setup.append("Fertig")
            }
            try leaveHandover(taps: &setup)
        }

        // Tafel: drei Teile, bei Teil 1 steht Kleinanzeigen als „schon eingestellt“.
        var board: [String] = []
        try tapButton("Mehr", taps: &board)
        try tapButton("Bei mehreren Börsen einstellen", taps: &board)
        XCTAssertTrue(button(startingWith: "Weiter (3)").waitForExistence(timeout: 10), "Nicht alle drei Teile vorgewählt. \(visibleButtons())")
        try tapButton("Weiter (", taps: &board)
        XCTAssertTrue(app.staticTexts["Wo einstellen?"].waitForExistence(timeout: 10), "Häkchen-Tafel nicht offen. \(visibleButtons())")
        XCTAssertTrue(app.staticTexts["Kleinanzeigen: schon eingestellt"].waitForExistence(timeout: 5),
                      "Abgehaktes Teil nicht als „schon eingestellt“ auf der Tafel")
        shot("privat-haken-tafel")
        let create = button(startingWith: "Inserate erstellen (")
        XCTAssertTrue(create.waitForExistence(timeout: 5), "Kein „Inserate erstellen“. \(visibleButtons())")
        let total = Int(create.label.filter(\.isNumber)) ?? 0
        XCTAssertGreaterThan(total, 0, "Tafel ohne vorgewählte Felder: \(create.label)")
        try tapButton("Inserate erstellen (", taps: &board)
        // Durchlauf: je Inserat die Einstell-Hilfe mit „Inserat k von n“, dann weiter.
        var steps: [String] = []
        for k in 1...max(total, 1) {
            XCTAssertTrue(app.staticTexts["Inserat \(k) von \(total)"].waitForExistence(timeout: 10),
                          "Fortschritt „Inserat \(k) von \(total)“ fehlt. \(visibleButtons())")
            if k < total { try tapButton("Weiter zum nächsten", taps: &steps) } else { try tapButton("Fertig", taps: &steps) }
        }
        XCTAssertTrue(app.buttons["Mehr"].waitForExistence(timeout: 10), "Nach „Fertig“ nicht zurück im Stapel. \(visibleButtons())")
        report("TafelDurchlauf", board + steps, limit: 3 + total + 1,
               note: "\(total) Inserate; Kleinanzeigen bei Teil 1 als „schon eingestellt“")
    }

    /// Aus Einstell-Hilfe oder Börsen-Karte zurück und, falls das Ergebnis noch offen ist, dieses schließen. Die Einstell-Hilfe
    /// kann im Ergebnis oder (nach dem Abhaken, Lauf 48328181394) über dem Stapel liegen; erkannt wird sie an „Andere Börse
    /// wählen“ bzw. am Schalter „Bei … eingestellt“, nicht am Titel.
    private func leaveHandover(taps: inout [String]) throws {
        func inHelper() -> Bool {
            button(startingWith: "Andere Börse wählen").exists
                || app.switches.matching(NSPredicate(format: "label BEGINSWITH %@", "Bei ")).firstMatch.exists
        }
        // Untersuchung (Wiederwert-Strang 9.12.): Kommt ein Nutzer mit „Zurück“ aus der direkt geöffneten Einstell-Hilfe?
        // Erst „Zurück“ tippen und den Zustand vorher und nachher festhalten (zwei Bildschirmfotos, Textzeilen
        // „QA-ZURUECK“ am Protokoll-Ende), nicht abbrechen. Danach, falls nötig, der bewährte Umweg
        // „Andere Börse wählen“ → „Schließen“ (Lauf 48401794103), damit der Rundgang weiterläuft.
        if inHelper() {
            let label = "Teil \(QABefunde.helperVisits + 1)"
            QABefunde.helperVisits += 1
            shot("privat-zurueck-\(QABefunde.helperVisits)-vorher")
            QABefunde.add("\(label) vorher: \(screenState())")
            let back = app.navigationBars.buttons.matching(NSPredicate(format: "label == %@", "Zurück"))
                .allElementsBoundByIndex.first(where: { $0.exists && $0.isHittable })
            if let back {
                back.tap()
                taps.append("Zurück")
                _ = app.buttons["Schließen"].firstMatch.waitForExistence(timeout: 3)
                Thread.sleep(forTimeInterval: 1.0)
            }
            shot("privat-zurueck-\(QABefunde.helperVisits)-nachher")
            QABefunde.add("\(label) nach Zurück (\(back == nil ? "kein Zurück-Knopf" : "getippt")): "
                          + (inHelper() ? "NOCH IN DER HILFE – " : "verlassen – ") + screenState())
        }
        let other = button(startingWith: "Andere Börse wählen")
        if inHelper(), other.exists, other.isHittable {
            other.tap()
            taps.append("Andere Börse wählen")
            _ = app.buttons["Schließen"].firstMatch.waitForExistence(timeout: 5)
        }
        var backs = 0
        while inHelper() && backs < 3 {
            // Lauf 48395679905: Liegt die Einstell-Hilfe über dem Stapel, ist der erste Leisten-Knopf nicht immer „Zurück“.
            let back = app.navigationBars.buttons.matching(NSPredicate(format: "label == %@", "Zurück"))
                .allElementsBoundByIndex.first(where: { $0.exists && $0.isHittable })
            if let back { back.tap(); taps.append("Zurück") } else { try goBack(taps: &taps) }
            backs += 1
            _ = app.buttons["Schließen"].firstMatch.waitForExistence(timeout: 3)
        }
        XCTAssertFalse(inHelper(), "Einstell-Hilfe nicht verlassen. \(visibleButtons())")
        if app.buttons["Schließen"].firstMatch.exists { try closeResult(taps: &taps) }
        XCTAssertTrue(app.buttons["Mehr"].waitForExistence(timeout: 10), "Nicht zurück im Stapel. \(visibleButtons())")
    }

    func testUebergabeAnEineBoerse() throws {
        launch(stage: 2)
        // Erstes Teil: Börse auf der Karte wählen (danach ist Kleinanzeigen die zuletzt benutzte).
        var setup: [String] = []
        try photograph(taps: &setup, shotPrefix: "privat-boerse-1")
        var first: [String] = []
        try tapButton("Inserat weitergeben", taps: &first)
        // Zeile der Börsen-Karte („Kleinanzeigen, offen“), nicht der Plattform-Wahl weiter oben im Ergebnis.
        let row = try scrollTo(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@",
                                                               "Kleinanzeigen", "offen")).firstMatch)
        let label = row.label
        row.tap()
        first.append(label)
        XCTAssertTrue(app.staticTexts["Bei Kleinanzeigen einstellen"].waitForExistence(timeout: 10), "Einstell-Hilfe nicht offen")
        shot("privat-boerse-hilfe-1")
        report("ErsteUebergabe", first, limit: 2)
        var rest: [String] = []
        try goBack(taps: &rest)
        try closeResult(taps: &rest)

        // Zweites Teil: ein Tipp bis zur Einstell-Hilfe der zuletzt benutzten Börse.
        try photograph(taps: &setup, shotPrefix: "privat-boerse-2")
        var handover: [String] = []
        try tapButton("Inserat weitergeben", taps: &handover)
        XCTAssertTrue(app.staticTexts["Bei Kleinanzeigen einstellen"].waitForExistence(timeout: 10),
                      "Einstell-Hilfe öffnet nicht direkt. \(visibleButtons())")
        XCTAssertTrue(button(startingWith: "Andere Börse wählen").waitForExistence(timeout: 5), "„Andere Börse wählen“ fehlt")
        shot("privat-boerse-hilfe-direkt")
        report("UebergabeBoerse", handover, limit: 1, note: "Messlatte Nr. 33: Übergabe mit einem Tipper")

        // WW-0183: bis in die Börse. Der große Knopf kopiert das erste Feld und öffnet Kleinanzeigen; im Simulator fehlt
        // die App, also geht die Webseite in Safari auf. Die Frage nach dem Ablegen der Fotos wird verneint (die Börse
        // öffnet trotzdem, WW-0073).
        var into = handover
        let main = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "und Kleinanzeigen öffnen")).firstMatch
        XCTAssertTrue(main.waitForExistence(timeout: 10), "Großer Knopf fehlt. \(visibleButtons())")
        let mainLabel = main.label
        main.tap()
        into.append(mainLabel)
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        // Lauf 48361210092: auf einem überlasteten Mac hing hier die SpringBoard-Abfrage (30 s) bzw. Safari brauchte länger.
        // Darum erst auf Safari warten (Zustand der App, keine Abfrage der Oberfläche) und nur zwischendurch nach einer
        // Systemfrage sehen; insgesamt bis 60 s.
        var opened = false
        let until = Date().addingTimeInterval(60)
        while Date() < until {
            if safari.wait(for: .runningForeground, timeout: 8) { opened = true; break }
            dismissAlerts()
        }
        XCTAssertTrue(opened, "Börse (Webseite in Safari) nicht geöffnet")
        let onKleinanzeigen = safari.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS[c] %@ OR value CONTAINS[c] %@", "kleinanzeigen", "kleinanzeigen"))
            .firstMatch.waitForExistence(timeout: 15)
        XCTAssertTrue(onKleinanzeigen, "Safari zeigt nicht Kleinanzeigen")
        let shotSafari = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shotSafari.name = "privat-boerse-safari"
        shotSafari.lifetime = .keepAlways
        add(shotSafari)
        report("BisInDieBoerse", into, limit: 2, note: "vom Ergebnis bis zur Börse selbst (Webseite, App fehlt im Simulator)")
        // Zurück in Wiederwert: Die Einstell-Hilfe steht noch da, das nächste Feld ist bereit.
        app.activate()
        XCTAssertTrue(app.staticTexts["Bei Kleinanzeigen einstellen"].waitForExistence(timeout: 15), "Rückkehr nicht in die Einstell-Hilfe")

        // Andere Börse: ein Tipp zurück zur Karte mit allen gewählten Börsen.
        var other: [String] = []
        // Lauf 48511502089: Nach der Rückkehr fügt die Einstell-Hilfe Karten ein (Foto-Hinweis, „App im App Store laden“).
        // Erst auf sie warten und darauf, dass der Knopf ruhig steht; vorher konnte der Tipp neben den Knopf gehen.
        _ = app.buttons["App im App Store laden"].firstMatch.waitForExistence(timeout: 10)
        try tapSettled(button(startingWith: "Andere Börse wählen"), taps: &other)
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@", "Vinted", "offen"))
                        .firstMatch.waitForExistence(timeout: 10), "Karte mit den anderen Börsen nicht erreicht. \(visibleButtons())")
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

    private func resultVisible() -> Bool { button(startingWith: "Inserat weitergeben").exists }

    private func goalAfterHandover() -> Bool {
        ["Vorschau deines Inserats", "Bei den Börsen einstellen"].contains { goal in
            app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", goal)).firstMatch.waitForExistence(timeout: 5)
        }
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

    /// Sichtbarer Zustand als Text: Navigationsleisten (Titel und Knöpfe), ob „Schließen“ und „Andere Börse wählen“ da sind.
    private func screenState() -> String {
        let bars = app.navigationBars.allElementsBoundByIndex.filter(\.exists).prefix(3).map { bar in
            "[\(bar.identifier): " + bar.buttons.allElementsBoundByIndex.filter(\.exists).prefix(4).map(\.label).joined(separator: ", ") + "]"
        }.joined(separator: " ")
        let close = app.buttons["Schließen"].firstMatch.exists ? "Schließen da" : "kein Schließen"
        let other = button(startingWith: "Andere Börse wählen").exists ? "Andere Börse da" : "keine Andere Börse"
        return "Leisten \(bars); \(close); \(other)"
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
