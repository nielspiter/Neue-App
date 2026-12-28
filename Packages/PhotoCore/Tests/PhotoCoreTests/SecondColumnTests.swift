import XCTest
@testable import PhotoCore

/// Der Balken endet vor einer zweiten Spalte, die sicher nichts Persönliches ist, und nie vor etwas Unklarem.
final class SecondColumnTests: XCTestCase {
    private let fields = RedactionConfig.nameFields.filter { $0 != "datum" && $0 != "date" } + [
        "nom :", "nombre:", "nome:", "naam", "imię", "anschrift", "adresse", "address", "dirección", "indirizzo", "endereço", "adres", "kundennummer"
    ]

    private func box(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat) -> CGRect { CGRect(x: x, y: y, width: width, height: 0.025) }

    private func bars(_ lines: [(String, CGRect)]) -> [CGRect] {
        Redaction.rects(from: lines, config: RedactionConfig(keywords: fields, searchedTopShare: 1), year: 2026)
    }

    private func isCovered(_ entry: CGRect, _ lines: [(String, CGRect)]) -> Bool { bars(lines).contains { Redaction.covers($0, entry) } }
    private func isFree(_ entry: CGRect, _ lines: [(String, CGRect)]) -> Bool { !bars(lines).contains { $0.intersects(entry) } }

    private let tasks = [
        "5) 3 + 4 =", "12 · 3 = 36", "Aufgabe 2", "2. Rechne aus", "Wie heißt der Fluss?", "Bruchrechnen", "120,00 €", "Aufgabe 3: Brüche kürzen",
        "Exercise 2", "2. Solve the equation", "What is the longest river?", "Exercice 2", "2. Calcule les produits", "Quelle est la capitale ?",
        "Ejercicio 2", "2. Completa las frases", "¿Cuál es la capital?", "Esercizio 2", "2. Completa le frasi", "Qual è la capitale?",
        "Exercício 2", "2. Completa as frases", "Qual é a capital?", "Opdracht 2", "2. Bereken de som", "Wat is de hoofdstad?",
        "Zadanie 2", "2. Oblicz sumę", "Jaka jest stolica Polski?"
    ]

    func testSecondColumnWithTasksStaysReadable() {
        let right = box(0.55, 0.052, 0.3)
        for task in tasks {
            let filled = [("Name: Mia Muster", box(0.08, 0.05, 0.3)), (task, right)]
            XCTAssertTrue(isFree(right, filled), task)
            // Bis kurz vor die Spalte bleibt alles schwarz: Dort kann nicht erkannte Handschrift stehen.
            XCTAssertTrue(isCovered(box(0.08, 0.05, 0.46), filled), task)
            // Eintrag getrennt erkannt, daneben oder unter dem leeren Feldwort; Vordruck mit Schreiblinie.
            for entry in [box(0.18, 0.048, 0.2), box(0.09, 0.085, 0.2)] {
                let split = [("Name", box(0.08, 0.05, 0.08)), ("Mia Muster", entry), (task, right)]
                XCTAssertTrue(isCovered(entry, split), task)
                XCTAssertTrue(isFree(right, split), task)
            }
            XCTAssertTrue(isFree(right, [("Name ________", box(0.08, 0.05, 0.35)), (task, right)]), task)
        }
    }

    func testAnythingUnclearOnTheRightStaysCovered() {
        let right = box(0.5, 0.055, 0.25)
        let personal = [
            "Muster", "Mia Muster", "mia muster", "Muster, Mia", "7b", "3.5.2015", "3·5·2015", "03.05.2026", "3. Mai 2026", "*04.05.1961", "12 mars 1961", "Mia Muster, 3. Mai 2026", "Wien, 3. Mai 1961",
            "Lindenweg 12", "12 rue des Lilas", "Via Roma 5", "1010 Wien", "+43 660 000 000", "0660/123 45 67", "mia@example.com", "4711", "A123456789", "1. Mia Muster", "12. Muster Mia", "Mia?",
            "Mia = krank", "Mark Muster", "Lees Muster", "Page 12", "Muster 3", "Rechnung Mia Muster", "Wer ist Mia Muster?", "Aufgabe 2: Mia Muster", "Nenne deinen Lehrer: Mia", "De Vries", "ul. Lipowa 12 m. 4"
        ]
        for text in personal {
            for (field, entry) in [("Name", "Mia"), ("Anschrift", "Lindenweg 12"), ("Kundennummer", "471100")] {
                XCTAssertTrue(isCovered(right, [(field + ": " + entry, box(0.08, 0.05, 0.25)), (text, right)]), field + " | " + text)
                XCTAssertTrue(isCovered(right, [(field, box(0.08, 0.05, 0.12)), (text, right)]), field + " leer | " + text)
                // Eine Aufgabe dazwischen beendet den Balken nicht, wenn dahinter noch etwas Unklares steht.
                let behind = box(0.65, 0.055, 0.25)
                XCTAssertTrue(isCovered(behind, [(field + ": " + entry, box(0.08, 0.05, 0.25)), ("3 + 4 =", box(0.4, 0.05, 0.1)), (text, behind)]), field + " | 3 + 4 = | " + text)
            }
        }
        // Zu nah oder gleich neben einem leeren Feldwort: kann der schlecht gelesene Eintrag sein.
        XCTAssertTrue(isCovered(box(0.35, 0.05, 0.1), [("Name: Mia", box(0.08, 0.05, 0.25)), ("11 + 1", box(0.35, 0.05, 0.1))]))
        XCTAssertTrue(isCovered(box(0.25, 0.05, 0.1), [("Name", box(0.08, 0.05, 0.08)), ("11 + 1", box(0.25, 0.05, 0.1))]))
    }

    /// Schiefes Foto: Die Zeile wandert nach oben, der Name hinter der Aufgabe gehört trotzdem noch dazu.
    func testTiltedRowKeepsTheNameCovered() {
        let name = box(0.734, 0.021, 0.18)
        let tilted = [("Anschrift", box(0.098, 0.05, 0.1)), ("Aufgabe 2", box(0.48, 0.033, 0.1)), ("Mia Muster", name)]
        XCTAssertTrue(bars(tilted).contains { $0.minX <= name.minX && $0.maxX > 0.99 && $0.minY <= name.minY + 0.2 * name.height && $0.maxY >= name.maxY })
        // Der schmale Balken unter dem ersten Feld erspart nicht den breiten neben dem zweiten.
        let entry = box(0.293, 0.173, 0.13), last = box(0.775, 0.185, 0.13)
        let page = [("Anschrift", box(0.082, 0.099, 0.1)), ("1010 Wien", box(0.152, 0.13, 0.1)), ("Anschrift", box(0.053, 0.158, 0.07)),
                    ("Muster 3", entry), ("Bruchrechnen", box(0.454, 0.176, 0.24)), ("Top 12", last)]
        XCTAssertTrue(isCovered(entry, page))
        XCTAssertTrue(bars(page).contains { $0.minY <= last.minY && $0.maxY >= last.minY + 0.6 * last.height && $0.maxX > 0.99 })
    }

    func testLetterDateNextToTheAddressStaysReadable() {
        let date = box(0.65, 0.1, 0.25)
        let letters = [
            ("Anschrift", "Lindenweg 12", "1010 Wien", "Wien, 3. Mai 2026"), ("Address", "12 Example Road", "London N1 1AA", "London, 3 May 2026"),
            ("Adresse", "12 rue des Lilas", "75011 Paris", "Paris, le 3 mai 2026"), ("Dirección", "Calle Mayor 5", "28013 Madrid", "Madrid, a 3 de mayo de 2026"),
            ("Indirizzo", "Via Roma 5", "00184 Roma", "Roma, 3 maggio 2026"), ("Endereço", "Rua Augusta 5", "1100-048 Lisboa", "Lisboa, 3 de maio de 2026"),
            ("Adres", "Lindelaan 12", "1011 AB Amsterdam", "Amsterdam, 3 mei 2026"), ("Adres", "ul. Lipowa 12", "00-316 Warszawa", "Warszawa, dnia 3 maja 2026 r.")
        ]
        for (field, street, city, text) in letters {
            XCTAssertTrue(isFree(date, [(field + ": " + street, box(0.08, 0.1, 0.35)), (text, date)]), text)
            let block = [box(0.08, 0.132, 0.2), box(0.08, 0.164, 0.2), box(0.08, 0.196, 0.2)]
            let page = [(field, box(0.08, 0.1, 0.1)), ("Erika Beispiel", block[0]), (street, block[1]), (city, block[2]), (text, date)]
            for entry in block { XCTAssertTrue(isCovered(entry, page), text) }
            XCTAssertTrue(isFree(date, page), text)
        }
        // Neben einem Namen und in einem früheren Jahr kann es ein Geburtsdatum sein.
        XCTAssertTrue(isCovered(date, [("Name: Mia Muster", box(0.08, 0.1, 0.35)), ("Wien, 3. Mai 2026", date)]))
        XCTAssertTrue(isCovered(date, [("Anschrift: Lindenweg 12", box(0.08, 0.1, 0.35)), ("Wien, 3. Mai 2024", date)]))
    }

    /// „Muster, 3. Mai 2026“ ist kein Ort, wenn Muster auch im überdeckten Namen steht; der eigene Ort bleibt lesbar.
    func testNameBeforeTheDateStaysCovered() {
        let date = box(0.65, 0.1, 0.25)
        for (field, day, native) in [("Anschrift", "3. Mai 2026", "Wien, 3. Mai 2026"), ("Address", "3 May 2026", "London, 3 May 2026"), ("Adresse", "le 3 mai 2026", "Paris, le 3 mai 2026"),
                                     ("Dirección", "3 de mayo de 2026", "Madrid, 3 de mayo de 2026"), ("Indirizzo", "3 maggio 2026", "Roma, 3 maggio 2026"),
                                     ("Endereço", "3 de maio de 2026", "Lisboa, 3 de maio de 2026"), ("Adres", "3 mei 2026", "Amsterdam, 3 mei 2026"), ("Adres", "3 maja 2026", "Warszawa, 3 maja 2026")] {
            func block(_ text: String) -> [(String, CGRect)] {
                [(field, box(0.08, 0.1, 0.1)), ("Erika Müster", box(0.08, 0.132, 0.2)), ("Lindenweg 12", box(0.08, 0.164, 0.2)),
                 ("1010 " + native.prefix { $0 != "," }, box(0.08, 0.196, 0.2)), (text, date)]
            }
            for name in ["Müster", "Muster", "Erika"] { XCTAssertTrue(isCovered(date, block(name + ", " + day)), name + " " + day) }
            XCTAssertTrue(isFree(date, block(native)), native)
            // Der Name steht in einem anderen Feld.
            let filled = [("Name: Mia Muster", box(0.08, 0.05, 0.3)), (field + ": Lindenweg 12", box(0.08, 0.1, 0.35))]
            XCTAssertTrue(isCovered(date, filled + [("Muster, " + day, date)]), day)
            XCTAssertTrue(isFree(date, filled + [(native, date)]), native)
        }
        XCTAssertTrue(isCovered(date, [("Name: Mia Muster", box(0.08, 0.05, 0.3)), ("Kundennummer: 471100", box(0.08, 0.1, 0.35)), ("Muster, den 3. Mai 2026", date)]))
    }

    func testStreetBelowTheAddressFieldIsCovered() {
        let entry = box(0.1, 0.135, 0.25)
        for street in ["Lindenweg 12", "Lindenweg 12a", "Lange Straße 5, Tür 3", "Hauptstr. 7", "12 Example Road", "12 rue des Lilas", "Calle Mayor 5", "Via Roma 5", "Rua Augusta 5", "Lindelaan 12", "ul. Lipowa 12", "Los Olivos 3"] {
            XCTAssertTrue(isCovered(entry, [("Anschrift", box(0.1, 0.1, 0.12)), (street, entry)]), street)
        }
        XCTAssertTrue(isCovered(entry, [("Name:", box(0.1, 0.1, 0.12)), ("Lindenweg 12", entry)]))
        for text in ["Aufgabe 1", "1. Rechne aus", "Kapitel 4", "Exercise 3", "Sehr geehrte Damen und Herren,"] {
            XCTAssertTrue(isFree(entry, [("Anschrift", box(0.1, 0.1, 0.12)), (text, entry)]), text)
        }
    }
}
