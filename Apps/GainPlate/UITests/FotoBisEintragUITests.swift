// GP-0263 (Bewertung 8.12. 19:45, Lücke 2; Vorbild WW-0172): Der Foto-Hauptweg der neuen Oberfläche, Stufe 2, im Simulator:
// Mitte → Kamera → Auslöser → Ergebnis → „Ins Tagebuch eintragen“. Gezählt werden die Tipps bis zum gespeicherten Eintrag,
// mit fester Grenze (SOLL „Hauptaufgabe mit Tippern“, G-23: höchstens drei Aktionen).
// Kamera über `-qaShutter YES` (Kern, nur Debug): Der Auslöser liefert das Beispielfoto. Ausgewertet wird ohne Netz mit dem
// Beispiel-Ergebnis der App (`DemoMeal.json`; ohne Vermittler-Adresse nimmt der Kern es statt einer Anfrage).
// `-shotStage 2` gibt wie bei den Bildschirmfotos Zugang (`PremiumGate.premiumForShots`), damit die Mitte die Kamera öffnet;
// `-core.devUnlock YES` gibt dem Kern Zugang (Entwickler-Freischaltung, nur Debug).
// Eigenes Ziel `GainPlateUITests` mit eigenem Schema: läuft nicht im normalen Bau und nicht in der CI-Prüfung.
// Nur vorhandene Beschriftungen (Deutsch, `Resources/de.lproj` und Kern); keine zusätzlichen Kennungen in der App.
import XCTest

@MainActor
final class FotoBisEintragUITests: XCTestCase {
    /// Mittelknopf (`scan.title`, Vorlesetext) bzw. Wort darunter (`scan.short`).
    private let middle = ["Essen fotografieren", "Foto"]
    /// Einmalige Zustimmung vor dem ersten Foto: GainPlates eigene Seite „Bevor du deinen ersten Teller fotografierst“
    /// („Passt, Teller fotografieren“) oder die des Kerns (`consent.agree`). Zählt nicht zu den Tipps der Hauptaufgabe,
    /// steht aber in der Protokollzeile (Lauf 48212603027).
    private let consent = ["Passt, Teller fotografieren", "Einverstanden"]
    /// Auslöser (`capture.shutter`, Kern).
    private let shutter = "Foto aufnehmen"
    /// Nur falls mehrere Fotos eingeschaltet sind (ab Werk aus): „Jetzt auswerten“ (`capture.analyze`, Kern).
    private let analyze = "Jetzt auswerten"
    /// Buchen im Ergebnis (`book4.log`).
    private let book = "Ins Tagebuch eintragen"
    /// Neue Oberfläche (P4, `handOff`): Nach dem Foto geht es zurück zu „Heute“, die Auswertung läuft dort als Karte weiter;
    /// „Ansehen und eintragen“ öffnet das fertige Ergebnis (Lauf 48217117244).
    private let openPending = "Ansehen und eintragen"
    /// Gespeichert: „Heute ansehen“ (`book4.result.showDay`), „Fertig“ (`result.done`) oder die Erinnerungs-Frage
    /// nach der ersten Mahlzeit (`rem.ask.no`).
    private let goals = ["Heute ansehen", "Fertig", "Nein, danke"]
    /// SOLL „Hauptaufgabe mit Tippern“, G-23: Foto = 3 (Mitte, Auslöser, „Ins Tagebuch eintragen“ auf der Karte). Vor
    /// GP-0266 gemessen 4 (Lauf 48219118937: „Ansehen und eintragen“ dazwischen); seit GP-0267 Grenze 3.
    private let maxTaps = 3

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testFotoBisEintrag() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-newSurface", "YES", "-surfaceStage2", "YES", "-seedDemo", "YES", "-shotStage", "2", "-qaShutter", "YES",
            // Einmalige Foto-Einführung (`NewSurfacePrefs.photoIntroKey`) als schon gesehen: gehört nicht zur Hauptaufgabe.
            "-ns.photoIntroSeen", "YES",
            // Zugang auch für den Kern (`Purchases.developerUnlock`, nur Debug): `-shotStage` gibt nur GainPlate Zugang,
            // der Foto-Ablauf des Kerns prüft `core.gate.canScan` selbst (Lauf 48210615966: „Foto-Schätzungen … aufgebraucht“).
            "-core.devUnlock", "YES",
            "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
        ]
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
        shot(app, "privat-tipps-00-start")
        // Einträge auf „Heute“ vor dem Foto (Zeilen mit „geschätzt“); danach muss einer mehr dastehen.
        _ = first(app, middle, timeout: 20)
        let entriesBefore = estimatedEntries(app)
        let eatenBefore = eatenLabel(app)

        var taps: [String] = []
        var extra: [String] = []

        // 1. Mitte
        let mid = try XCTUnwrap(first(app, middle, timeout: 20), "Mittelknopf nicht gefunden")
        // A16: Zeit vom Tipp auf die Mitte bis zum gespeicherten Eintrag, im Simulator (kein Gerät, kein Vergleich).
        let startedAt = Date()
        taps.append(mid.label)
        mid.tap()
        shot(app, "privat-tipps-01-mitte")

        // 2. Auslöser. Davor kann einmalig die Zustimmung kommen (nicht Teil der Hauptaufgabe); sie erscheint
        // unterschiedlich schnell, darum beides in einer Schleife.
        var foundShutter: XCUIElement?
        let end = Date().addingTimeInterval(40)
        while foundShutter == nil, Date() < end {
            if let agree = first(app, consent, timeout: 1) {
                // Beschriftung vor dem Tipp lesen: Danach ist die Seite weg (Lauf 48215037111).
                extra.append(agree.label)
                agree.tap()
                continue
            }
            foundShutter = first(app, [shutter], timeout: 1)
        }
        let screen1 = foundShutter == nil ? dumpScreen(app, "kein Auslöser") : ""
        let trigger = try XCTUnwrap(foundShutter, "Auslöser nicht gefunden (Kern `-qaShutter`?). \(screen1)")
        XCTAssertTrue(trigger.isEnabled, "Auslöser gesperrt; `-qaShutter YES` wirkt nicht")
        taps.append(trigger.label)
        trigger.tap()
        shot(app, "privat-tipps-02-ausloeser")

        // Nur bei eingeschalteten Zusatzfotos nötig; ab Werk wertet der Kern nach dem ersten Foto selbst aus.
        if let go = first(app, [analyze], timeout: 3) {
            taps.append(go.label)
            go.tap()
        }

        // 3. Eintragen: seit GP-0266 direkt auf der Karte auf „Heute“ (Werte stehen dort). Nur falls die Karte keinen
        // Eintragen-Knopf hat (alte Oberfläche, ohne Zahlen), geht es über „Ansehen und eintragen“.
        var found: XCUIElement?
        let resultEnd = Date().addingTimeInterval(60)
        while found == nil, Date() < resultEnd {
            found = first(app, [book], timeout: 1)
            if found == nil, let card = first(app, [openPending], timeout: 1) {
                // Erst warten, ob der Eintragen-Knopf der Karte doch noch erscheint.
                if let direct = first(app, [book], timeout: 2) { found = direct; break }
                taps.append(card.label)
                card.tap()
            }
        }
        let screen2 = found == nil ? dumpScreen(app, "kein Eintragen") : ""
        let save = try XCTUnwrap(found, "„\(book)“ erscheint nicht (Ergebnis?). \(screen2)")
        shot(app, "privat-tipps-03-ergebnis")
        taps.append(save.label)
        save.tap()

        // Gespeichert: Entweder zeigt die Ergebnis-Seite den gespeicherten Zustand, oder der Ablauf ist zurück auf „Heute“
        // (aus einer Karte geöffnet schließt er nach dem Eintragen, Lauf 48219118937) und dort steht ein Eintrag mehr.
        var reached = false
        let savedEnd = Date().addingTimeInterval(20)
        while !reached, Date() < savedEnd {
            if first(app, goals, timeout: 1) != nil { reached = true; break }
            let back = first(app, [book, openPending], timeout: 0.5) == nil
            if back, estimatedEntries(app) > entriesBefore || eatenLabel(app) != eatenBefore { reached = true }
        }
        let entriesAfter = estimatedEntries(app)
        let seconds = Int(Date().timeIntervalSince(startedAt).rounded())
        let screen3 = reached ? "" : " " + dumpScreen(app, "nicht gespeichert")
        shot(app, "privat-tipps-ziel")

        let summary = "QA-TIPPS \(taps.count): " + taps.joined(separator: " → ")
            + (extra.isEmpty ? "" : " (einmalig dazu: " + extra.joined(separator: ", ") + ")")
            + " · \(seconds) s im Simulator (inkl. Wartezeiten des Tests)"
            + " · Einträge Heute \(entriesBefore) → \(entriesAfter) · „\(eatenBefore)“ → „\(eatenLabel(app))“"
        QAProtokoll.melden(summary)
        let note = XCTAttachment(string: summary)
        note.name = "privat-tipps"
        note.lifetime = .keepAlways
        add(note)

        XCTAssertTrue(reached, "Eintrag nicht gespeichert (kein „Heute ansehen“, „Fertig“ oder „Nein, danke“). \(summary)\(screen3)")
        XCTAssertTrue(taps.contains(shutter), "Auslöser wurde nicht benutzt. \(summary)")
        XCTAssertLessThanOrEqual(taps.count, maxTaps, summary)
    }

    // MARK: Hilfen

    /// Vorlesetext der Tagesübersicht („ca. 1.600 kcal gegessen, …“); ändert sich, sobald etwas eingetragen ist.
    private func eatenLabel(_ app: XCUIApplication) -> String {
        let predicate = NSPredicate(format: "label CONTAINS %@", "kcal gegessen")
        let button = app.buttons.matching(predicate).firstMatch
        if button.exists { return String(button.label.prefix(40)) }
        let text = app.staticTexts.matching(predicate).firstMatch
        return text.exists ? String(text.label.prefix(40)) : ""
    }

    /// Zahl der geschätzten Einträge auf „Heute“ (Zeilen, deren Vorlesetext „geschätzt“ enthält).
    private func estimatedEntries(_ app: XCUIApplication) -> Int {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", ", geschätzt,")).count
    }

    /// Erster treffbarer Knopf, dessen Beschriftung mit einem der Anfänge beginnt. Steht er nur unterhalb des sichtbaren
    /// Bereichs (z. B. auf der Karte unter dem Circa-Hinweis, GP-0271), wird einmal gescrollt; Scrollen ist kein Tipp.
    private func first(_ app: XCUIApplication, _ prefixes: [String], timeout: TimeInterval) -> XCUIElement? {
        let end = Date().addingTimeInterval(timeout)
        repeat {
            dismissAlerts()
            for prefix in prefixes {
                let all = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).allElementsBoundByIndex
                if let match = all.first(where: { $0.exists && $0.isHittable }) { return match }
                if all.contains(where: { $0.exists }) {
                    app.swipeUp()
                    if let match = all.first(where: { $0.exists && $0.isHittable }) { return match }
                }
            }
            _ = app.buttons.firstMatch.waitForExistence(timeout: 0.5)
        } while Date() < end
        return nil
    }

    /// Bei einem Fehler: sichtbare Knöpfe und Texte ins Protokoll, damit der Lauf zeigt, wo der Weg hängt.
    /// Liefert die Zeile auch zurück, damit sie in der Fehlermeldung steht (das CI-Protokoll zeigt die Fehlerzeilen).
    private func dumpScreen(_ app: XCUIApplication, _ reason: String) -> String {
        let buttons = app.buttons.allElementsBoundByIndex.prefix(30).map(\.label).filter { !$0.isEmpty }
        let texts = app.staticTexts.allElementsBoundByIndex.prefix(20).map(\.label).filter { !$0.isEmpty }
        let line = "QA-BILDSCHIRM (\(reason)) Knöpfe: " + buttons.joined(separator: " | ")
            + " · Texte: " + String(texts.joined(separator: " | ").prefix(800))
        print(line)
        shot(app, "privat-tipps-fehler")
        return line
    }

    /// Systemabfragen (Mitteilungen, Fotos) schließen, ohne etwas zu erlauben.
    private func dismissAlerts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for label in ["Nicht erlauben", "Don’t Allow", "Don't Allow"] {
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
}
