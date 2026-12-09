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
