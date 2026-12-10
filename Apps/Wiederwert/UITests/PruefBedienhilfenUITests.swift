// WW-0181: Gerätepunkte im Simulator vorbereiten (Auftrag Steuerung 9.12., Bewertung: A19 nur am Gerät belegt).
//     (WW-0185: geprüft wird erst 2 s nach dem Erscheinen, damit keine Einblendung mitgemessen wird.)
//  1. Bedienhilfen-Prüfung von Apple (`performAccessibilityAudit`, iOS 17) auf den Hauptseiten der neuen Oberfläche, je in
//     hell, dunkel und größter Schrift. Alle Befunde werden gesammelt und am Ende als „QA-A11Y …“-Zeilen ausgegeben.
//     Seit WW-0188 scheitert der Test an neuen echten Befunden: „Contrast failed“ und „Text clipped“ frei auf der Seite,
//     der nicht in `knownClipped` steht, jeweils nur wenn eine zweite Messung nach 3 s ihn bestätigt.
//  2. Beenden während der Auswertung: App wird beim Warten auf das Ergebnis beendet und neu gestartet; sie muss sauber
//     im Stapel starten, ohne hängenden Zustand.
// Start mit `-qaReset YES`, Kamera `-qaShutter YES`, Beispiel-Ergebnis ohne Netz. Eigenes Ziel, nicht in der normalen CI.
import XCTest

@MainActor
/// Name mit „Pruef“: Die Klasse läuft nach den anderen (alphabetisch), damit ihre Zusammenfassung am Ende des Protokolls
/// steht (die CI behält nur die letzten Zeilen).
final class PruefBedienhilfenUITests: XCTestCase {
    private var app: XCUIApplication!
    nonisolated(unsafe) private static var lines: [String] = []  // Zählzeilen je Seite und Aussehen
    nonisolated(unsafe) private static var types: [String: Int] = [:]  // Befunde je Art
    nonisolated(unsafe) private static var details: [String] = []  // verschiedene Befunde, höchstens 25 ausgegeben
    /// WW-0185: Kontrast-Befunde der Ergebnisseite mit Aussehen und Apples Beschreibung (für gezielte Abhilfe).
    nonisolated(unsafe) private static var resultContrast: [String] = []
    /// WW-0188: „Text clipped“ je Lage (frei, am Leistenrand, außerhalb, System-Suchfeld).
    nonisolated(unsafe) private static var places: [String: Int] = [:]
    /// WW-0210: neue Befunde auf den Seiten hinter `-newFlow` (ohne Scheitern).
    nonisolated(unsafe) private static var newFlowFindings: [String] = []
    /// WW-0211: alle Befunde der Seiten hinter `-newFlow`, ohne „Text clipped“ (stehen schon in den Befund-Zeilen).
    nonisolated(unsafe) private static var newFlowAll: [String] = []
    /// WW-0216 (Messhilfe): Kontrast-Befunde ohne Element mit Apples voller Beschreibung und den sichtbaren Texten.
    nonisolated(unsafe) private static var noElement: [String] = []
    /// Messhilfe: Rahmen der Kontrast-Befunde mit Element (höchstens 4).
    nonisolated(unsafe) private static var contrastFrames: [String] = []
    private var strict = true
    /// WW-0188: Befunde, die die zweite Messung nicht bestätigt (schwankende Messung, kein Abbruch).
    nonisolated(unsafe) private static var wobbly: [String] = []

    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    /// Reiter der Menüleiste (Kern, `TabShell`): kommen auf jeder Seite vor und sind Sache des Kerns; einmal zählen reicht.
    /// WW-0188: Bekannte „abgeschnitten“-Meldungen ohne Grenze im Aufbau (Lauf 48299924469, 19 freie in 7 Texten). Keiner
    /// dieser Texte hat eine Zeilengrenze oder einen Zuschnitt, alle nutzen Systemschrift und dürfen in die Höhe wachsen;
    /// gemeldet werden sie in allen Aussehen, auch einzeilig mit 20 pt Höhe. Sie gelten als Prüf-Irrtum, bis ein Gerät
    /// etwas anderes zeigt. Jede neue freie Meldung lässt den Test scheitern.
    /// WW-0271 (Lauf log256): Die gemeldeten Höhen sind genau die natürlichen Zeilenhöhen (z. B. 20 = eine Zeile, 42 = zwei
    /// Zeilen Grundschrift, 81 = zwei Zeilen Titel). Ausnahmen: „Klassischer Aran-Pullover“ ist wirklich auf 6 Zeilen
    /// gekürzt (gewollt, mit „Mehr zeigen“); „Teil fotografieren“ bei größter Schrift brach mitten im Wort (behoben mit
    /// `WholeWordLabel`, der Eintrag bleibt für hell und dunkel).
    static let knownClipped: [String] = [
        "Fotografiere ein Teil, Wiederwert schreibt", "Teil fotografieren", "Lindholm Strick", "Klassischer Aran-Pullover",
        "Bei Kleinanzeigen einstellen", "Der erste Tipper legt", "Den Titel schlägt die App", "Preis kopieren und",
        "Nicht angeben",
    ]

    private static let tabLabels: Set<String> = ["„\(UIAreaName.tab)“", "„Angebot prüfen“", "„Fotografieren“", "„Einnahmen“", "„Profil“"]

    override class func tearDown() {
        // WW-0192: Zeiten „Foto bis Ergebnis“ der Rundgänge (höchstens 8 Zeilen).
        for line in QAZeiten.lines.suffix(8) { print("QA-ZEIT " + line) }
        for line in QABefunde.lines.suffix(6) { print("QA-ZURUECK " + String(line.prefix(330))) }
        for line in QAAblauf.lines.suffix(10) { print("QA-ABLAUF " + String(line.prefix(330))) }
        print("QA-A11Y-NEUFLOW \(newFlowFindings.count) neue Befunde")
        for line in newFlowFindings.prefix(12) { print("QA-A11Y-NEUFLOW " + String(line.prefix(200))) }
        for line in newFlowAll.filter({ !$0.hasPrefix("Text clipped") }).prefix(14) { print("QA-A11Y-NEUFLOW-ALLE " + String(line.prefix(200))) }
        for line in noElement.prefix(4) { print("QA-A11Y-OHNE " + String(line.prefix(400))) }
        for line in contrastFrames.prefix(6) { print("QA-A11Y-RAHMEN " + String(line.prefix(200))) }
        // WW-0184: knapp, damit möglichst viele Einzelbefunde in die 80 Zeilen passen, die die CI behält.
        let total = lines.compactMap { line -> Int? in
            guard let range = line.range(of: ": "), let count = Int(line[range.upperBound...].prefix { $0.isNumber }) else { return nil }
            return count
        }.reduce(0, +)
        print("QA-A11Y-SUMME \(total) Befunde; " + lines.filter { $0.hasPrefix("Beenden") }.joined())
        for (type, count) in types.sorted(by: { $0.value > $1.value }) { print("QA-A11Y-ARTEN \(type): \(count)") }
        // WW-0185: Kontrast auf der Ergebnisseite zuerst und ausführlich, dann die übrigen Befunde knapp.
        for line in resultContrast.prefix(30) { print("QA-A11Y-KONTRAST " + line) }
        // WW-0187: Ergebnisseite nicht mehr ausfiltern (nur deren Kontrast steht schon oben ausführlich).
        let own = details.filter { detail in
            !tabLabels.contains { detail.contains("– \($0) (") } && !(detail.contains("(Ergebnis)") && detail.hasPrefix("Contrast"))
        }
        // WW-0188: Lage der „abgeschnitten“-Befunde zählen und die freien (echte Kandidaten) zuerst zeigen.
        print("QA-A11Y-LAGE " + places.sorted { $0.key < $1.key }.map { "\($0.key): \($0.value)" }.joined(separator: ", "))
        for item in wobbly.prefix(8) { print("QA-A11Y-WACKEL " + item) }
        let free = own.filter { $0.contains("[frei ") }
        let ordered = free + own.filter { !$0.contains("[frei ") }
        for detail in ordered.prefix(20) { print("QA-A11Y-BEFUND " + detail) }
        if own.count > 20 { print("QA-A11Y-BEFUND … und \(own.count - 20) weitere") }
        super.tearDown()
    }

    private enum Look: String, CaseIterable { case hell, dunkel, xxl }

    private func launch(_ look: Look, reset: Bool = true, extra: [String] = []) {
        app = XCUIApplication()
        var args = ["-newSurface", "YES", "-shotStage", "2", "-qaShutter", "YES", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"]
        if reset { args += ["-qaReset", "YES"] }
        args += extra
        switch look {
        case .hell: args += ["-AppleInterfaceStyle", "Light"]
        case .dunkel: args += ["-AppleInterfaceStyle", "Dark"]
        case .xxl: args += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        }
        app.launchArguments = args
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
    }

    // MARK: 1. Bedienhilfen-Prüfung

    func testBedienhilfenHell() throws { try auditMainScreens(.hell) }
    func testBedienhilfenDunkel() throws { try auditMainScreens(.dunkel) }
    func testBedienhilfenGroessteSchrift() throws { try auditMainScreens(.xxl) }

    /// WW-0210: neue Ansichten hinter `-newFlow YES` einmal zeigen und prüfen (Startseite hell/dunkel/größte Schrift;
    /// Zuordnung, Profil „Deine Börsen“ und eine Börsen-Seite hell und größte Schrift). Befunde dieser Seiten stehen als
    /// „QA-A11Y-NEUFLOW“ im Protokoll und lassen den Lauf nicht scheitern (noch vor der Wahl des Inhabers; erst sehen).
    /// Beispielbestand (`-seedDemo YES`): fünf Teile, davon zwei ohne Börse – die Startseite zeigt „Börsen wählen“.
    func testBedienhilfenNeuerAblauf() throws {
        strict = false
        defer { strict = true }
        for look in [Look.hell, .xxl, .dunkel] {
            launch(look, extra: ["-newFlow", "YES", "-seedDemo", "YES"])
            let assign = button(startingWith: "Börsen wählen")
            XCTAssertTrue(assign.waitForExistence(timeout: 20), "Startseite (neu) ohne „Börsen wählen“")
            try audit("Start-neu", look)
            if look == .dunkel { continue }
            try tap("Börsen wählen")
            XCTAssertTrue(app.navigationBars["Börsen wählen"].waitForExistence(timeout: 10), "Zuordnung nicht offen")
            try audit("Zuordnung", look)
            let close = app.navigationBars["Börsen wählen"].buttons["Schließen"].firstMatch
            if close.exists { close.tap() }
            let profileTab = app.tabBars.buttons["Profil"].firstMatch
            if profileTab.waitForExistence(timeout: 10) { profileTab.tap() } else { try tap("Profil") }
            XCTAssertTrue(app.navigationBars["Profil"].waitForExistence(timeout: 10), "Profil nicht offen")
            try audit("Profil-Börsen", look)
            contrastAfterSwipe("Profil-Börsen", look)
            try tap("Kleinanzeigen")
            XCTAssertTrue(app.navigationBars["Kleinanzeigen"].waitForExistence(timeout: 10), "Börsen-Seite nicht offen")
            try audit("Börsen-Angaben", look)
        }
    }

    private func auditMainScreens(_ look: Look) throws {
        launch(look)
        try audit("Stapel-leer", look)
        // Erstes Teil bis zum Ergebnis. WW-0277: über den festen Namen von „Angebot einstellen +“.
        try tapCreateListing()
        try tap("Einverstanden")
        try audit("Kamera", look)
        try tap("Foto aufnehmen")
        // WW-0277: Ergebnis an „Angebot erstellen“ (`createOffers`) erkennen; „Inserat weitergeben“ liegt ab Werk im Archiv.
        XCTAssertTrue(app.buttons["createOffers"].firstMatch.waitForExistence(timeout: 30), "kein Ergebnis")
        try audit("Ergebnis", look)
        // WW-0277: statt der Einstell-Hilfe (ab Werk auf diesem Weg nicht mehr erreichbar, Archiv `resultHandover`) das Blatt
        // „Veröffentlichen“: „Angebot erstellen“ → „Veröffentlichen“ → Blatt mit „An Kleinanzeigen übergeben“.
        let create = app.buttons["createOffers"].firstMatch
        XCTAssertTrue(reveal(create), "„Angebot erstellen“ (createOffers) nicht erreichbar")
        if create.exists {
            create.tap()
            let publish = app.buttons["publishOffers"].firstMatch
            XCTAssertTrue(reveal(publish), "„Veröffentlichen“ (publishOffers) nicht erreichbar")
            if publish.exists {
                publish.tap()
                let handOver = app.buttons["handOver.kleinanzeigen"].firstMatch
                XCTAssertTrue(reveal(handOver), "Blatt „Veröffentlichen“ ohne „An Kleinanzeigen übergeben“")
                if handOver.exists { try audit("Veröffentlichen", look) }
            }
        }
        // Profil.
        app.terminate()
        launch(look, reset: false)
        if button(startingWith: "Profil").waitForExistence(timeout: 10) {
            // WW-0190: Lauf 48328181394 prüfte unter „Profil“ den Stapel (Wechsel nicht übernommen). Erst prüfen, wenn die
            // Profil-Seite steht; sonst einmal neu tippen, und ohne Profil-Seite nichts als „Profil“ zählen.
            let profile = app.navigationBars["Profil"]
            for _ in 0..<2 where !profile.exists {
                let tab = app.tabBars.buttons["Profil"].firstMatch
                if tab.exists { tab.tap() } else { button(startingWith: "Profil").tap() }
                _ = profile.waitForExistence(timeout: 5)
            }
            XCTAssertTrue(profile.exists, "Profil-Seite nicht erreicht")
            if profile.exists { try audit("Profil", look) }
        }
    }

    /// Messhilfe (Wiederwert-Strang 10.12.): Lage von Element, Fenster und unterer Leiste als Zeile.
    private func frameNote(_ snap: any XCUIElementSnapshot) -> String {
        let window = (try? app.windows.firstMatch.snapshot())?.frame.height ?? 0
        // Die eigene untere Leiste (TabShell) ist keine System-Leiste; ihre Lage zeigt der Knopf „Profil“ darin.
        let bar = (try? app.tabBars.firstMatch.snapshot()).map { "Leiste y=\(Int($0.frame.minY))+\(Int($0.frame.height))" }
            ?? (try? app.buttons["Profil"].firstMatch.snapshot()).map { "Profil-Knopf y=\(Int($0.frame.minY))+\(Int($0.frame.height))" }
            ?? "keine Leiste"
        return "„\(snap.label.prefix(30))“ y=\(Int(snap.frame.minY))+\(Int(snap.frame.height)) Fenster=\(Int(window)) \(bar)"
    }

    /// Messhilfe: einmal hochwischen und nur den Kontrast neu prüfen. Liest und protokolliert, lässt den Test nie scheitern.
    private func contrastAfterSwipe(_ screen: String, _ look: Look) {
        app.swipeUp()
        Thread.sleep(forTimeInterval: 2.0)
        var count = 0
        do {
            try app.performAccessibilityAudit(for: [.contrast]) { issue in
                count += 1
                if Self.contrastFrames.count < 6 {
                    let note = issue.element.flatMap { try? $0.snapshot() }.map { self.frameNote($0) } ?? "ohne Element"
                    Self.contrastFrames.append("\(screen) nach Hochwischen, \(look.rawValue): " + note)
                }
                return true  // nur protokollieren
            }
        } catch {
            Self.contrastFrames.append("\(screen) nach Hochwischen: Prüfung nicht gelaufen (\(error))")
            count = -1
        }
        if count == 0 { Self.contrastFrames.append("\(screen) nach Hochwischen, \(look.rawValue): kein Kontrastbefund") }
        // Zurück an den Anfang der Seite (wie beim Öffnen), damit der nächste Schritt sie wie vorher findet; am Anfang
        // federt ein weiteres Herunterwischen nur zurück.
        for _ in 0..<3 { app.swipeDown() }
        Thread.sleep(forTimeInterval: 1.0)
    }

    /// Prüft die sichtbare Seite und merkt jeden Befund als Zeile; nichts wird übergangen, nichts bricht ab.
    private func audit(_ screen: String, _ look: Look) throws {
        // WW-0185: erst prüfen, wenn die Seite steht. Seitenwechsel blenden mit Durchsichtigkeit ein; mitten darin misst die
        // Prüfung jeden Text halbdurchsichtig und meldet Kontrast auch bei Schwarz auf Weiß (Lauf 48269663713).
        _ = app.wait(for: .runningForeground, timeout: 5)
        Thread.sleep(forTimeInterval: 2.0)
        var found = 0
        var fresh: [String] = []  // WW-0188: neue echte Befunde, an denen der Test scheitert
        // Lauf 48524352531: Apples Prüfung lief einmal nicht fertig (Fehler −56). Dann einmal neu prüfen, sonst rot.
        var auditTry = 0
        while true {
        do {
        try app.performAccessibilityAudit(for: .all) { issue in
            found += 1
            // WW-0211: Auf den Seiten hinter `-newFlow` jeden Befund mit Art und Element festhalten (zum Finden der Stelle).
            if !self.strict {
                let label = issue.element.map { "„\($0.label.prefix(50))“ t\($0.elementType.rawValue)" } ?? "ohne Element"
                Self.newFlowAll.append("\(issue.compactDescription) – \(label) (\(screen), \(look.rawValue))")
            }
            Self.types[issue.compactDescription, default: 0] += 1
            if issue.element == nil, issue.auditType == .contrast, Self.noElement.count < 4 {
                // Über `snapshot()` (abfangbar), nicht `isHittable`/`frame` direkt (beenden den Test bei verschwindenden Elementen).
                let texts = self.app.staticTexts.allElementsBoundByIndex.prefix(30)
                    .compactMap { try? $0.snapshot() }
                    .map { "\($0.label.prefix(24))@\(Int($0.frame.minY))" }.joined(separator: " | ")
                Self.noElement.append("\(screen), \(look.rawValue): \(issue.detailedDescription) || sichtbar: \(texts)")
            }
            // Messhilfe Kontrast „Deine Börsen“ (Wiederwert-Strang 10.12.): Lage des gemeldeten Elements zum Fenster, um zu sehen,
            // ob es an der eigenen unteren Leiste (Kamera-Kreis) liegt. Nur Protokoll, ändert keine Prüfung.
            // Nur „Deine Börsen“: sonst füllen die früheren Prüfungen (Dunkel, Größte Schrift, Hell) die Plätze.
            if issue.auditType == .contrast, screen == "Profil-Börsen", let el = issue.element, Self.contrastFrames.count < 3,
               let snap = try? el.snapshot() {
                Self.contrastFrames.append("\(screen), \(look.rawValue): " + self.frameNote(snap))
            }
            // WW-0189: Ohne Element (z. B. Tippfläche im Profil) steht Apples Beschreibung dabei, damit die Stelle erkennbar ist.
            let element = issue.element.map { "„\($0.label)“" } ?? "ohne Element: \(issue.detailedDescription.prefix(70))"
            // WW-0188: Bei „abgeschnitten“ vermerken, ob das Element ganz im sichtbaren Bereich liegt. Liegt es teils außerhalb
            // (unter dem Bildschirmrand einer Liste), ist es kein echtes Abschneiden.
            // Teil 2 (Lauf 48294839410: alle 25 „sichtbar“): genauer trennen. Ein Text, der eine Leiste oben/unten berührt, wird
            // vom Rollbereich verdeckt, nicht gekürzt; das Suchfeld gehört dem System. Nur „frei“ ist ein Kandidat für echtes Kürzen.
            var place = ""
            if issue.auditType == .textClipped, let el = issue.element {
                let frame = el.frame
                let window = self.app.windows.firstMatch.frame
                let bars = [self.app.navigationBars.firstMatch, self.app.tabBars.firstMatch, self.app.toolbars.firstMatch]
                    .filter(\.exists).map(\.frame)
                let kind: String
                if el.elementType == .searchField { kind = "System-Suchfeld" }
                else if !window.contains(frame) { kind = "außerhalb" }
                else if bars.contains(where: { $0.intersects(frame) }) { kind = "am Leistenrand" }
                else { kind = "frei" }
                Self.places[kind, default: 0] += 1
                if kind == "frei", !Self.knownClipped.contains(where: { el.label.hasPrefix($0) }) {
                    fresh.append("abgeschnitten „\(el.label.prefix(60))“")
                }
                place = " [\(kind) \(Int(frame.minY))+\(Int(frame.height)) t\(el.elementType.rawValue)]"
            }
            let detail = "\(issue.compactDescription)\(place) – \(element.prefix(issue.element == nil ? 95 : 60)) (\(screen), \(look.rawValue))"
            if !Self.details.contains(detail) { Self.details.append(detail) }
            if screen == "Ergebnis", issue.auditType == .contrast {
                Self.resultContrast.append("\(look.rawValue) \(element.prefix(40)): \(issue.detailedDescription.prefix(110))")
            }
            if issue.compactDescription == "Contrast failed" { fresh.append("Kontrast \(element.prefix(60))") }
            return true  // erst sammeln (siehe Kopf), nicht abbrechen
        }
        break
        } catch let error as NSError where error.code == -56 && auditTry == 0 {
            // „Audit failed to complete in time“: einmal 3 s warten und dieselbe Seite neu prüfen.
            auditTry += 1
            found = 0
            fresh = []
            Thread.sleep(forTimeInterval: 3.0)
        } catch {
            // Nichts übergehen: zweites Scheitern (oder ein anderer Fehler) bleibt rot, mit eigener Zeile.
            XCTFail("Prüfung nicht gelaufen (\(screen), \(look.rawValue)): \(error.localizedDescription)")
            throw error
        }
        }
        // Zweite Messung: Kontrast über bewegtem Hintergrund (Kamera-Vorschau, Einblendung) schwankt von Lauf zu Lauf
        // (Lauf 48299924469: 0 „Contrast failed“, Lauf 48304213155 auf gleichem Stand: 4). Scheitern nur, wenn ein Befund
        // nach 3 s erneut auftritt; einmalige stehen als „QA-A11Y-WACKEL“ im Protokoll.
        // WW-0210: Im Durchgang „neuer Ablauf“ nur festhalten, nicht scheitern.
        if !strict {
            for item in fresh { Self.newFlowFindings.append("\(item) (\(screen), \(look.rawValue))") }
            fresh = []
        }
        if !fresh.isEmpty {
            Thread.sleep(forTimeInterval: 3.0)
            var again: Set<String> = []
            try app.performAccessibilityAudit(for: [.contrast, .textClipped]) { issue in
                let element = issue.element.map { "„\($0.label)“" } ?? "ohne Element"
                if issue.compactDescription == "Contrast failed" { again.insert("Kontrast \(element.prefix(60))") }
                if issue.auditType == .textClipped, let el = issue.element { again.insert("abgeschnitten „\(el.label.prefix(60))“") }
                return true
            }
            let confirmed = fresh.filter { again.contains($0) }
            for item in fresh where !again.contains(item) { Self.wobbly.append("\(item) (\(screen), \(look.rawValue))") }
            XCTAssertTrue(confirmed.isEmpty, "Neue Bedienhilfen-Befunde, zweimal gemessen (\(screen), \(look.rawValue)): \(confirmed)")
        }
        Self.lines.append("\(look.rawValue) \(screen): \(found) Befund(e)")
    }

    // MARK: 2. Beenden während der Auswertung

    func testBeendenWaehrendDerAuswertung() throws {
        launch(.hell)
        try tapCreateListing()
        try tap("Einverstanden")
        try tap("Foto aufnehmen")
        // Das Beispiel-Ergebnis braucht rund 2,6 s; jetzt mitten in der Auswertung beenden.
        app.terminate()
        launch(.hell, reset: false)
        let back = app.buttons["createListing"].firstMatch.waitForExistence(timeout: 20)
            || button(startingWith: "Nächstes Teil fotografieren").exists || button(startingWith: "Fotografieren").exists
        XCTAssertTrue(back, "Nach dem Beenden nicht sauber im Stapel. \(app.buttons.allElementsBoundByIndex.prefix(20).map(\.label))")
        XCTAssertFalse(app.buttons["createOffers"].firstMatch.exists, "kein halbes Ergebnis offen")
        // Und es geht normal weiter: neues Foto bis zum Ergebnis.
        var path: [String] = []
        let create = app.buttons["createListing"].firstMatch
        if create.waitForExistence(timeout: 5) { create.tap(); path.append("createListing") }
        for label in ["Fotografieren", "Foto aufnehmen"] {
            let b = button(startingWith: label)
            if b.waitForExistence(timeout: 5), b.isHittable { b.tap(); path.append(label) }
            if app.buttons["createOffers"].firstMatch.exists { break }
        }
        XCTAssertTrue(app.buttons["createOffers"].firstMatch.waitForExistence(timeout: 30), "nach Neustart kein Ergebnis: \(path)")
        Self.lines.append("Beenden während der Auswertung: Neustart sauber, danach Ergebnis über \(path.joined(separator: " → "))")
    }

    // MARK: Bausteine

    private func button(startingWith prefix: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).firstMatch
    }

    /// WW-0277: „Angebot einstellen +“ über seinen festen Namen (`createListing`), nicht über den sichtbaren Text.
    private func tapCreateListing() throws {
        let b = app.buttons["createListing"].firstMatch
        XCTAssertTrue(b.waitForExistence(timeout: 15), "„Angebot einstellen +“ (createListing) fehlt")
        b.tap()
    }

    /// WW-0277: Wischt nach oben, bis das Element da ist und seine Mitte im Fenster liegt (Ergebnisseite und Liste im Blatt
    /// legen weiter unten Liegendes erst beim Scrollen an). Nur `waitForExistence` und `snapshot()`, kein `isHittable`.
    private func reveal(_ element: XCUIElement, swipes: Int = 8) -> Bool {
        func inWindow() -> Bool {
            guard let frame = (try? element.snapshot())?.frame, frame.minX.isFinite, frame.minY.isFinite, !frame.isEmpty else {
                return false
            }
            let window = (try? app.windows.firstMatch.snapshot())?.frame ?? .zero
            return window.isEmpty || window.contains(CGPoint(x: frame.midX, y: frame.midY))
        }
        for _ in 0..<swipes {
            if element.waitForExistence(timeout: 2), inWindow() { return true }
            app.swipeUp()
        }
        return element.waitForExistence(timeout: 2) && inWindow()
    }

    private func tap(_ prefix: String) throws {
        let b = button(startingWith: prefix)
        XCTAssertTrue(b.waitForExistence(timeout: 15), "„\(prefix)“ fehlt")
        var swipes = 0
        while b.exists && !b.isHittable && swipes < 8 { app.swipeUp(); swipes += 1 }
        b.tap()
    }
}
