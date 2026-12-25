// WW-0172: Der echte Foto-Hauptweg der neuen Oberfläche im Simulator, vom Stapel bis zum fertigen Inserat. Belege für das,
// was bisher nur am Gerät ging (Bewertung 23:38 Nr. 9).
// WW-0277 (Video 10.12., Teil C): neuer Weg ab Werk. Foto → Ergebnis mit Börsen-Häkchen → „Angebot erstellen“ → Inserate je
// Börse → „Veröffentlichen“; Ziel ist das Blatt „Veröffentlichen“ mit dem Knopf „An <Börse> übergeben“. Die echte Übergabe
// an eine fremde App wird hier nicht getippt (in der CI nicht möglich).
// Kamera über `-qaShutter YES` (Kern, nur Debug): Der Auslöser liefert das Beispielfoto. Ausgewertet wird ohne Netz mit
// dem Beispiel-Ergebnis der App (`DemoItem.json`; ohne Vermittler-Adresse nimmt der Kern es statt einer Anfrage).
// Eigenes Ziel `WiederwertUITests` mit eigenem Schema: läuft nicht im normalen Bau und nicht in der CI-Prüfung.
// Bis zum Ergebnis vorhandene Beschriftungen (Deutsch, `Resources/de.lproj` und Kern); ab dem Ergebnis feste Namen
// (`accessibilityIdentifier`, `Video12OfferViews.swift`): `offerMarket.<Börse>`, `createOffers`, `offerRow.<Börse>`,
// `publishOffers`, `handOver.<Börse>`.
import XCTest

@MainActor
final class FotoBisInseratUITests: XCTestCase {
    /// Knöpfe in Vorrang-Reihenfolge (Anfang der Beschriftung). Der erste sichtbare, der passt, wird angetippt.
    private let order = [
        "Einverstanden",                 // consent.agree (Kern)
        "Jetzt auswerten",               // capture.analyze (Kern)
        "Auswerten",                     // capture.analyzeNow (Kern), nach Etikett/Mängel
        "Foto aufnehmen",                // capture.shutter (Kern), nur einmal
        "Teil fotografieren",            // stack.scan.first.new / scan.title.new
        "Erstes Teil fotografieren",     // stack.scan.first
        "Nächstes Teil fotografieren",   // stack.scan.next
        "#createListing",                // WW-0277: „Angebot einstellen +“ über seinen festen Namen
        "Fotografieren",                 // scan.button.new
    ]
    /// Nur einmal antippen (sonst nähme der Rundgang weitere Fotos auf).
    private let once: Set<String> = ["Foto aufnehmen", "Teil fotografieren", "Erstes Teil fotografieren",
                                     "Nächstes Teil fotografieren", "#createListing", "Fotografieren"]
    /// Masterplan „drei Schritte“: großzügige Grenze, damit ein zusätzlicher Tipp auffällt, ohne bei jeder Kleinigkeit rot zu werden.
    private let maxTaps = 8

    private var begin = Date()
    private var reachedGoal = false

    override func setUpWithError() throws {
        continueAfterFailure = false
        begin = Date()
        reachedGoal = false
    }

    /// Untersuchung: Eine Zeitüberschreitung einer Abfrage beendet den Test sofort (nicht abfangbar). Darum steht vor jeder
    /// Abfrage, was gerade geschieht; scheitert der Test, landet der letzte Schritt als „hängt nach“ im Protokoll.
    override func tearDownWithError() throws {
        if !reachedGoal { QAAblauf.add(String(format: "hängt nach: %@ (%.0f s)", QAAblauf.current, Date().timeIntervalSince(begin))) }
    }

    private func step(_ text: String) {
        QAAblauf.current = text
    }

    private func note(_ text: String) {
        QAAblauf.add(String(format: "%.0f s %@", Date().timeIntervalSince(begin), text))
    }

    func testFotoBisInserat() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-qaReset", "YES",  // WW-0175: jeder Rundgang wie nach frischer Installation
            "-newSurface", "YES", "-shotStage", "2", "-qaShutter", "YES",
            "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
        ]
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
        // Zwei Fristen (Wiederwert-Strang 10.12.): Start bis zum ersten Knopf des Rundgangs höchstens 180 s (gemessen, im
        // Protokoll), danach 120 s für den Ablauf. Ein langsamer Start bleibt sichtbar und begrenzt, macht den Rundgang aber
        // nicht zufällig rot. Nur eine wartende Abfrage, kein `isHittable`.
        step("warten auf den ersten Knopf nach dem Start")
        let launched = Date()
        // WW-0277: erster Knopf über seinen festen Namen „Angebot einstellen +“ (`createListing`), nicht den sichtbaren Text.
        let firstButton = app.buttons["createListing"].firstMatch
        let started = firstButton.waitForExistence(timeout: 180)
        note(String(format: "Start bis erster Knopf: %.1f s", Date().timeIntervalSince(launched)))
        XCTAssertTrue(started, "Kein Startknopf innerhalb von 180 s nach dem Start")
        shot(app, "privat-ablauf-00-start")

        var taps: [String] = []
        var used = Set<String>()
        let deadline = Date().addingTimeInterval(120)  // ab dem ersten Knopf
        while Date() < deadline {
            step("Systemabfragen schließen nach „\(taps.last ?? "Start")“")
            dismissAlerts(app)
            // WW-0277: Ergebnis erreicht, sobald „Angebot erstellen“ (`createOffers`) da ist; weiter unten gezielt.
            step("Ergebnis suchen nach „\(taps.last ?? "Start")“")
            if resultVisible(app) { break }
            step("nächsten Knopf suchen nach „\(taps.last ?? "Start")“")
            guard let (prefix, button) = nextButton(app, used: used) else {
                step("auf Knöpfe warten nach „\(taps.last ?? "Start")“")
                _ = app.buttons.firstMatch.waitForExistence(timeout: 2)
                continue
            }
            if once.contains(prefix) { used.insert(prefix) }
            // Beschriftung vor dem Tippen lesen: danach ist der Knopf oft schon weg (neue Seite).
            let label = button.label
            step("tippen auf „\(label)“")
            button.tap()
            taps.append(label)
            // Lauf 48465525459: Nach dem Auslöser liegt die Startseite mit „Erstes Teil fotografieren“ verdeckt hinter dem
            // Ergebnis und stand in der Vorrang-Liste vor „Inserat …“. Es wird ohnehin nur ein Foto gemacht: alle Start- und
            // Kamera-Knöpfe sind damit erledigt (wie `once` gemeint).
            if label.hasPrefix("Foto aufnehmen") {
                used.formUnion(once)
                used.insert("Einverstanden")
                measureAfterShutter(app, until: deadline)
            }
            // Läufe 48456350449/48460750089: Abfragen mitten im Wechsel Kamera → Auswertung scheiterten (Knopf verschwindet,
            // `isHittable` wirft). Kurz Ruhe lassen wie bei der Prüfung „Zurück“ (WW-0194).
            Thread.sleep(forTimeInterval: 1.0)
            step("sichtbare Knöpfe lesen nach „\(label)“")
            let visible = app.buttons.allElementsBoundByIndex.prefix(12).compactMap { element -> String? in
                guard usable(element, in: app), let snap = try? element.snapshot() else { return nil }
                return snap.label
            }
            note("getippt „\(label)“; sichtbar: \(visible.joined(separator: " | "))")
            shot(app, String(format: "privat-ablauf-%02d-%@", taps.count, slug(prefix)))
            if taps.count > 20 { break }
        }

        // WW-0277: vom Ergebnis zum Inserat je Börse. Häkchen der Börsen (Vorauswahl des Landes) → „Angebot erstellen“ →
        // Inserate je Börse → „Veröffentlichen“ → Blatt mit „An <Börse> übergeben“. Nur feste Namen, kein `isHittable`.
        step("Ergebnis prüfen")
        XCTAssertTrue(resultVisible(app), "Ergebnis mit „Angebot erstellen“ nicht erreicht. \(taps)")
        // Die Börsen stehen in einer Zeile, ein Tipp klappt sie auf.
        let choose = app.buttons["draft.markets"].firstMatch
        if choose.waitForExistence(timeout: 10) { choose.tap() }
        let markets = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "offerMarket."))
        XCTAssertTrue(markets.firstMatch.waitForExistence(timeout: 10), "Keine Börsen mit Häkchen im Ergebnis")
        note("Börsen mit Häkchen: \(markets.count)")
        step("tippen auf „Angebot erstellen“")
        let create = app.buttons["createOffers"].firstMatch
        XCTAssertTrue(reveal(create, in: app), "„Angebot erstellen“ (createOffers) nicht erreichbar")
        create.tap()
        taps.append("createOffers")
        step("warten auf die Inserate je Börse")
        let listing = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "offerRow.")).firstMatch
        XCTAssertTrue(listing.waitForExistence(timeout: 15), "Kein Inserat je Börse nach „Angebot erstellen“")
        shot(app, "privat-ablauf-inserate")
        step("tippen auf „Veröffentlichen“")
        let publish = app.buttons["publishOffers"].firstMatch
        XCTAssertTrue(reveal(publish, in: app), "„Veröffentlichen“ (publishOffers) nicht erreichbar")
        publish.tap()
        taps.append("publishOffers")
        step("warten auf das Blatt „Veröffentlichen“")
        let handOver = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "handOver.")).firstMatch
        let sheetOpen = reveal(handOver, in: app)
        if sheetOpen { note("Blatt „Veröffentlichen“ offen, Übergabe: \(handOver.identifier)") }

        let summary = "QA-TIPPS \(taps.count): " + taps.joined(separator: " → ")
        print(summary)
        let tapsNote = XCTAttachment(string: summary)
        tapsNote.name = "privat-ablauf-tipps"
        tapsNote.lifetime = .keepAlways
        add(tapsNote)
        shot(app, "privat-ablauf-ziel")

        step("Ziel prüfen am Ende")
        reachedGoal = sheetOpen
        XCTAssertTrue(reachedGoal, "Ziel (Blatt „Veröffentlichen“ mit „An <Börse> übergeben“) nicht erreicht. \(summary)")
        XCTAssertTrue(taps.contains("Foto aufnehmen"), "Auslöser wurde nicht benutzt. \(summary)")
        XCTAssertLessThanOrEqual(taps.count, maxTaps, summary)
    }

    // MARK: Hilfen

    private func nextButton(_ app: XCUIApplication, used: Set<String>) -> (String, XCUIElement)? {
        for prefix in order where !used.contains(prefix) {
            // WW-0277: „#name“ sucht einen Knopf über seinen festen Namen.
            let query = prefix.hasPrefix("#")
                ? app.buttons.matching(identifier: String(prefix.dropFirst()))
                : app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix))
            let match = query.allElementsBoundByIndex
                .first { usable($0, in: app) }
            if let match { return (prefix, match) }
        }
        return nil
    }

    /// Untersuchung (Wiederwert-Strang 03:38): Zeit vom Auslöser bis zum ersten Knopf der nächsten Seite. Eine einzige
    /// wartende Abfrage (kein wiederholtes Lesen aller Knöpfe mitten im Wechsel).
    private func measureAfterShutter(_ app: XCUIApplication, until deadline: Date) {
        let start = Date()
        step("warten auf die Seite nach dem Auslöser")
        // Erster Knopf der Ergebnisseite (WW-0277: „Angebot erstellen“, `createOffers`) oder der Auswerte-Schritte; nicht die
        // Leiste hinter der Kamera.
        let next = app.buttons.matching(NSPredicate(format: "identifier == 'createOffers' OR label BEGINSWITH 'Jetzt auswerten' OR label == 'Auswerten'")).firstMatch
        // Nie über die Frist des Rundgangs hinaus warten (sonst sähe ein langsamer Lauf wie ein App-Fehler aus).
        let appeared = next.waitForExistence(timeout: max(1, deadline.timeIntervalSinceNow))
        let seconds = Date().timeIntervalSince(start)
        let name = appeared ? ((try? next.snapshot())?.label ?? "weg") : "keiner"
        note(String(format: "Auslöser bis nächste Seite: %.1f s (erster Knopf: %@)", seconds, name))
    }

    /// Sichtbar und antippbar, ohne `isHittable` (wirft bei einem gerade verschwindenden Knopf, nicht abfangbar): vorhanden,
    /// endlicher, nicht leerer Rahmen, Mitte im Fenster.
    private func usable(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        // `snapshot()` wirft einen gewöhnlichen Fehler (abfangbar), statt den Test wie `frame` oder `isHittable` zu beenden.
        guard let snap = try? element.snapshot() else { return false }
        let frame = snap.frame
        guard frame.minX.isFinite, frame.minY.isFinite, !frame.isEmpty else { return false }
        let window = (try? app.windows.firstMatch.snapshot())?.frame ?? .zero
        return window.isEmpty || window.contains(CGPoint(x: frame.midX, y: frame.midY))
    }

    /// WW-0277: Ergebnisseite steht, sobald „Angebot erstellen“ (`createOffers`) da ist.
    private func resultVisible(_ app: XCUIApplication) -> Bool {
        app.buttons["createOffers"].firstMatch.waitForExistence(timeout: 1)
    }

    /// WW-0277: Wischt nach oben, bis das Element da ist und seine Mitte im Fenster liegt (Ergebnisseite und Liste im Blatt
    /// legen weiter unten Liegendes erst beim Scrollen an). Nur `waitForExistence` und `snapshot()`, kein `isHittable`.
    private func reveal(_ element: XCUIElement, in app: XCUIApplication, swipes: Int = 8) -> Bool {
        for _ in 0..<swipes {
            if element.waitForExistence(timeout: 2), usable(element, in: app) { return true }
            app.swipeUp()
        }
        return element.waitForExistence(timeout: 2) && usable(element, in: app)
    }

    /// Systemabfragen (Mitteilungen, Fotos) schließen, ohne etwas zu erlauben, was der Rundgang nicht braucht.
    private func dismissAlerts(_ app: XCUIApplication) {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for label in ["Nicht erlauben", "Don’t Allow", "Don't Allow", "OK"] {
            let button = springboard.alerts.buttons[label]
            if button.exists { button.tap() }
        }
    }

    private func shot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func slug(_ text: String) -> String {
        let allowed = Set("abcdefghijklmnopqrstuvwxyz0123456789")
        let lower = text.lowercased().replacingOccurrences(of: "ä", with: "ae").replacingOccurrences(of: "ö", with: "oe")
            .replacingOccurrences(of: "ü", with: "ue").replacingOccurrences(of: "ß", with: "ss")
        return String(lower.map { allowed.contains($0) ? $0 : "-" }.prefix(30))
    }
}
