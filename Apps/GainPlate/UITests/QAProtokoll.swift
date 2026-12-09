// GP-0276: Sammelt die QA-Zeilen der UI-Tests (Tipps, Sekunden, Audit, Beenden) und gibt sie am Ende des Laufs aus.
// Grüne Tests stehen im CI-Protokoll nur als Zusammenfassung; ihre `print`-Zeilen fehlen dort. Darum meldet der letzte Test
// (`ZZQABerichtUITests`, Klassen laufen alphabetisch im selben Prozess) alle Zeilen als *erwarteten* Fehler: Sie erscheinen
// in den Fehlerzeilen des Protokolls, der Lauf bleibt grün.
import XCTest

@MainActor
enum QAProtokoll {
    static var zeilen: [String] = []

    static func melden(_ zeile: String) {
        zeilen.append(zeile)
        print(zeile)
    }
}

@MainActor
final class ZZQABerichtUITests: XCTestCase {
    func testQABericht() {
        let text = QAProtokoll.zeilen.isEmpty ? "QA-BERICHT: keine Zeilen" : "QA-BERICHT: " + QAProtokoll.zeilen.joined(separator: " ‖ ")
        XCTExpectFailure("Nur Ausgabe der QA-Zeilen, kein Fehler", strict: false) {
            XCTFail(String(text.prefix(6000)))
        }
    }
}

extension XCUIElement {
    /// GP-0286: `isHittable` meldet einen Testfehler („Failed to determine hittability … Activation point invalid“), wenn das
    /// Element gerade keinen gültigen Rahmen hat (Lauf 48297115807, „Heute ansehen“ während des Übergangs). Darum erst Rahmen
    /// und Lage im Fenster prüfen; ohne gültigen Rahmen gilt das Element als nicht treffbar.
    var hasValidFrame: Bool {
        guard exists else { return false }
        let frame = self.frame
        guard !frame.isEmpty, frame.width.isFinite, frame.height.isFinite else { return false }
        let window = XCUIApplication().windows.firstMatch.frame
        return window.isEmpty || window.intersects(frame)
    }

    /// Sichtbar und antippbar, ohne `isHittable` zu fragen: Auch mit gültigem Rahmen meldete `isHittable` während des
    /// Übergangs nach dem Eintragen einen Testfehler (Lauf 48302276475). Darum: Rahmen ganz im Fenster und eingeschaltet.
    var isSafelyHittable: Bool {
        guard hasValidFrame, isEnabled else { return false }
        let window = XCUIApplication().windows.firstMatch.frame
        return window.isEmpty || window.contains(CGPoint(x: frame.midX, y: frame.midY))
    }
}
