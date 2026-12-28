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
            "Uczeń: Jan", "Szkoła: SP nr 5"
        ]
        XCTAssertEqual(headers.filter { covered([$0]).isEmpty }, [])
        XCTAssertEqual(covered(["Name", "Mia Muster", "7 · 8 = 56"]), ["Name", "Mia Muster"])
    }

    func testTasksAndSolutionsStayReadable() {
        let tasks = [
            "7 · 8 = 56", "50 : 6 = 8 Rest 2", "2/3 + 1/6 = 5/6", "Umfang: 24 cm", "Kürze den Bruch 6/8", "Diktat: Der Hund", "Klassenarbeit Nr. 3", "Namen der Bundesländer",
            "Ein Schüler kauft 3 Hefte zu 1,20 €", "24 Schüler teilen sich in 4 Gruppen.", "Der Lehrer verteilt 30 Blätter.", "Meine Schule ist groß.", "Die Straße ist 3 km lang.",
            "Each student gets 3 apples", "The teacher is nice.", "Les élèves mangent à midi.", "L'école commence à 8 heures.", "Los alumnos leen 3 libros.", "La scuola è bella",
            "Os alunos leem 3 livros.", "De leerlingen lezen een boek.", "Szkoła jest duża"
        ]
        XCTAssertEqual(tasks.filter { !covered([$0]).isEmpty }, [])
        for header in ["Name: Mia Muster", "Name:", "Datum:", "Schule:"] {
            XCTAssertEqual(covered([header, "7 · 8 = 56", "1. Rechne aus", "Dort liegt ein kleiner Stein."]), [header], header)
        }
    }
}
