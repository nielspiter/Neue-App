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
    /// GP-0286: Rahmen über `snapshot()` lesen. `frame`, `isEnabled` und `isHittable` melden einen Testfehler, wenn das Element
    /// zwischen Suchen und Lesen verschwindet („Failed to get matching snapshot“, Lauf 48306429102) oder keinen gültigen
    /// Punkt hat („Activation point invalid“, Lauf 48302276475). `snapshot()` wirft stattdessen nur einen Fehler.
    private var safeSnapshot: XCUIElementSnapshot? { try? snapshot() }

    /// Gültiger Rahmen, der das Fenster berührt; ohne Schnappschuss gilt das Element als nicht vorhanden.
    var hasValidFrame: Bool {
        guard let snap = safeSnapshot else { return false }
        let frame = snap.frame
        guard !frame.isEmpty, frame.width.isFinite, frame.height.isFinite else { return false }
        let window = (try? XCUIApplication().windows.firstMatch.snapshot())?.frame ?? .zero
        return window.isEmpty || window.intersects(frame)
    }

    /// Sichtbar und antippbar ohne `isHittable`: eingeschaltet und Mitte im Fenster.
    var isSafelyHittable: Bool {
        guard let snap = safeSnapshot, snap.isEnabled else { return false }
        let frame = snap.frame
        guard !frame.isEmpty, frame.width.isFinite, frame.height.isFinite else { return false }
        let window = (try? XCUIApplication().windows.firstMatch.snapshot())?.frame ?? .zero
        return window.isEmpty || window.contains(CGPoint(x: frame.midX, y: frame.midY))
    }
}
