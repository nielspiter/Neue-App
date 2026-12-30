import XCTest
@testable import PhotoCore
@testable import Rotstift

/// Was auf Schulheften geschwärzt wird und was lesbar bleibt, mit den Wörtern dieser App. Alle Namen sind erfunden.
final class SchwaerzungTests: XCTestCase {
    private let config = RedactionConfig(keywords: AppRecipe.redactionKeywords)

    /// Zeilen untereinander, beginnend oben auf der Seite; zurück kommen die überdeckten.
    private func covered(_ lines: [String]) -> [String] {
        let placed = lines.enumerated().map { ($1, CGRect(x: 0.08, y: 0.05 + 0.045 * Double($0), width: 0.4, height: 0.03)) }
        let bars = Redaction.rects(from: placed, config: config)
        return placed.filter { line in bars.contains { Redaction.covers($0, line.1) } }.map(\.0)
    }

    func testNameClassSchoolAndAddressAreCovered() {
        let headers = [
            "Name: Mia Muster", "Name Mia", "Vor- und Zuname: Mia Muster", "Klasse 4b", "Kl. 4a", "Datum: 3.5.2026", "Schüler: Mia", "Schülerin Mia Muster", "Schülernummer 4711",
            "Schule: Volksschule Musterdorf", "Schule: Am Park", "Volksschule Musterdorf", "Gymnasium Musterstadt", "Anschrift: Lindenweg 12", "Adresse: Lindenweg 12", "Straße: Lindenweg 12",
            "Wohnort: Musterdorf", "Telefon: 0660 000000", "Lehrerin: Frau Muster", "Dieses Heft gehört Mia Muster", "Mathematik-Heft von Mia Muster",
            "Student: Tom", "School: Sample Primary School", "Address: 12 Oak Lane", "Élève : Léa", "École : Jules Exemple", "Adresse : 12 rue du Parc", "Alumno: Leo", "Colegio: San Ejemplo",
            "Dirección: Calle Mayor 3", "Alunna: Sara", "Scuola: Esempio", "Indirizzo: Via Roma 5", "Aluno: Rui", "Escola: Exemplo", "Morada: Rua Direita 4", "Leerling: Sem", "Adres: Dorpsstraat 1",
            "Uczeń: Jan", "Szkoła: SP nr 5",
            "Tel. 0664 000000", "Tel: 0664 000000", "Telefonnummer: 0664 000000", "E-Mail: mia@example.com", "geb. am 1.2.2015", "Geburtstag: 1. Februar", "Unterschrift: Muster", "Kl 5b",
            "Wohnhaft in Musterdorf", "NMS Musterdorf", "GS Musterdorf", "VS Musterdorf Nord", "Montessorischule Musterdorf"
        ]
        XCTAssertEqual(headers.filter { covered([$0]).isEmpty }, [])
        XCTAssertEqual(covered(["Name", "Mia Muster", "7 · 8 = 56"]), ["Name", "Mia Muster"])
    }

    func testTasksAndSolutionsStayReadable() {
        let tasks = [
            "7 · 8 = 56", "50 : 6 = 8 Rest 2", "2/3 + 1/6 = 5/6", "Umfang: 24 cm", "Kürze den Bruch 6/8", "Diktat: Der Hund", "Klassenarbeit Nr. 3", "Namen der Bundesländer",
            "Ein Schüler kauft 3 Hefte zu 1,20 €", "24 Schüler teilen sich in 4 Gruppen.", "Der Lehrer verteilt 30 Blätter.", "Meine Schule ist groß.", "Die Straße ist 3 km lang.",
            "Each student gets 3 apples", "The teacher is nice.", "Les élèves mangent à midi.", "L'école commence à 8 heures.", "Los alumnos leen 3 libros.", "La scuola è bella",
            "Mein Geburtstag ist im Mai.", "Write an email to your friend.", "Dogs vs cats", "Miss 5 ms ab", "Os alunos leem 3 livros.", "De leerlingen lezen een boek.", "Szkoła jest duża",
            "Klebe Bild 3 ein", "Kläre Aufgabe 4", "Klammern: Rechne 3 · (4 + 5)", "Kleidung: Hose, Hemd", "Klee, Rose, Tulpe"
        ]
        XCTAssertEqual(tasks.filter { !covered([$0]).isEmpty }, [])
        for header in ["Name: Mia Muster", "Name:", "Datum:", "Schule:"] {
            XCTAssertEqual(covered([header, "7 · 8 = 56", "1. Rechne aus", "Dort liegt ein kleiner Stein."]), [header], header)
        }
    }

    /// Bekannte Lücke des Kerns: Ein Feldwort mitten im Satz überdeckt die Aufgabe. Richtig wäre „bleibt frei“, deshalb steht es so
    /// da und schlägt erwartet fehl. Meist fragt die App dann nach (`VerdeckteAufgabenTests`), aber nicht, wenn nur die Frage verdeckt ist
    /// und die KI es nicht meldet (Nachtrag 3 im Bericht). Wird eine Zeile frei, meldet Xcode das.
    func testSentencesWithFieldWordsShouldStayReadable() {
        let sentences = [
            "Die Klasse 4b sammelt 120 Euro.", "In der Klasse sind 24 Kinder.", "Ich gehe in die 3. Klasse.", "Mein Name ist Ben.", "Wie heißt der Name des Flusses?", "Schreibe Name und Beruf auf.",
            "Schreibe das Datum in Worten.", "Welches Datum hat der letzte Schultag?", "My name is Ben.", "What is your name?", "The class has 24 children.", "What is the date today?",
            "La classe compte 24 enfants.", "La classe ha 24 bambini.", "A turma tem 24 crianças.", "De naam van het dier"
        ]
        for sentence in sentences {
            XCTExpectFailure("Kern: Feldwort mitten im Satz") { XCTAssertEqual(covered([sentence]), [], sentence) }
        }
    }

    /// Ebenso bekannt und hingenommen (U3): Feldwörter für Geburtstag, Unterschrift und E-Mail treffen auch solche Zeilen.
    func testFieldWordsInOtherMeaningShouldStayReadable() {
        for line in ["Mozart, geb. 1756", "Deine Unterschrift fehlt.", "Email: Write to Tom", "Geburtstag: Wie alt ist Ben?"] {
            XCTExpectFailure("Feldwort in anderer Bedeutung") { XCTAssertEqual(covered([line]), [], line) }
        }
    }

    /// Seit Kern-Paket 1 überdeckt der Kern unter einem leeren Feld auch die nächste kurze Zeile (dort kann der Name stehen).
    /// Die Hausadresse unter „Anschrift“ ist damit geschützt. Bekannte Lücke: Eine kurze Lösung direkt unter „Name:“ wird
    /// mit überdeckt; der Balken lässt sich antippen, und die App fragt nach (`VerdeckteAufgabenTests`).
    func testKnownGapsBelowEmptyFields() {
        XCTAssertEqual(covered(["Anschrift", "Lindenweg 12"]), ["Anschrift", "Lindenweg 12"])
        XCTAssertEqual(covered(["Name:", "Mia Muster"]), ["Name:", "Mia Muster"])
        for solution in ["83", "Hund", "Diktat Nr. 4"] {
            XCTExpectFailure("Kern: kurze Lösung unter leerem Feld") { XCTAssertEqual(covered(["Name:", solution]), ["Name:"], solution) }
        }
    }
}
