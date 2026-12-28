import XCTest
@testable import MedizinWissen
@testable import PhotoCore

/// Schwärzung mit den Stichwörtern dieser App: Lernstoff bleibt lesbar, Patientenköpfe werden schwarz.
final class RedactionFieldsTests: XCTestCase {
    private func isCovered(_ line: String) -> Bool {
        let config = AppRecipe.scanConfig().redaction ?? RedactionConfig(keywords: [])
        return !Redaction.rects(from: [(line, CGRect(x: 0.1, y: 0.8, width: 0.6, height: 0.03))], config: config).isEmpty
    }

    static let scriptLines = [
        // Beispiele aus der Nachprüfung
        "Patienten mit Niereninsuffizienz: Metformin kontraindiziert", "DNA zu mRNA im Zellkern", "Ergeb. der Blutgasanalyse",
        // Klinik
        "Der Patient zeigt eine Ruhedyspnoe", "Patient mit akutem Thoraxschmerz: EKG innerhalb von 10 Minuten", "Patientinnen über 50 Jahre: Osteoporose bedenken",
        "Patientenaufklärung mindestens 24 h vor dem Eingriff", "Patientensicherheit: Team-Time-out vor dem Schnitt", "Patientenverfügung gilt auch ohne Notar",
        "Lagerung des Patienten: 30° Oberkörperhochlage", "Bei jedem Patienten: Allergien erfragen", "Typischer Patient, männlich, über 60 Jahre",
        "Hypothyreose: TSH erhöht, fT4 erniedrigt", "Nüchtern ab 126 mg/dl (7,0 mmol/l)", "HbA1c ab 6,5 %: Mittel aus 8 bis 12 Wochen",
        "Fieber, Husten, Atemnot: an Pneumonie denken", "CRB-65: Bewusstsein, Atemfrequenz, Blutdruck, Alter", "NYHA III: Beschwerden bei leichter Belastung",
        "Vorhofflimmern: absolute Arrhythmie, fehlende P-Wellen", "Sepsis: qSOFA ab 2 Punkten", "Apgar nach 1, 5 und 10 Minuten",
        "Neugeborene: Vitamin K am 1. Lebenstag", "Frühgeborene vor der 37. SSW", "Geburtsgewicht unter 2500 g: untergewichtig", "Geburtstermin: Naegele-Regel",
        "Angeborene Herzfehler: VSD am häufigsten", "Geburtsdatum und Name am Bett abgleichen", "Name und Geburtsdatum vor jeder Transfusion erfragen",
        // Biochemie, Genetik, Mikrobiologie
        "mRNA-Reifung: Capping, Spleißen, Polyadenylierung", "tRNA, rRNA und mRNA unterscheiden", "mRNA 5'-Cap schützt vor Abbau", "HLA-B*27 bei Morbus Bechterew", "CYP2C19*2 vermindert die Wirkung von Clopidogrel",
        "Glykolyse: Glukose zu 2 Pyruvat", "Citratzyklus im Mitochondrium", "Robert Koch, 24.03.1882: Tuberkulose-Erreger", "Substanzname: Metformin", "Handelsname: Glucophage",
        // Pharmakologie, Pflege
        "ASS 100 mg 1-0-0", "Heparin: PTT kontrollieren", "Paracetamol: höchstens 4 g am Tag", "Braden-Skala: ab 18 Punkten Risiko", "5-R-Regel: richtiger Patient, richtiges Medikament",
        "Dekubitus Grad 2: Blase oder Abschürfung", "Ergebnis: 12 Punkte", "Allgemeinzustand: reduziert", "Umgebung reizarm halten", "Digitalis: enge therapeutische Breite",
        // Weitere Sprachen
        "The patient presents with chest pain", "Patients with CKD: avoid metformin", "Name the branches of the aorta", "Born preterm before 37 weeks", "Filename conventions in PACS",
        "Le patient présente une dyspnée", "Patients dialysés : adapter la dose", "Nombre de leucocytes : 4 à 10 G/l", "El paciente presenta disnea", "Pacientes con insuficiencia renal: evitar metformina",
        "Il paziente presenta dispnea", "Pazienti con insufficienza renale", "O paciente apresenta dispneia", "Het patiëntencontact begint met handen wassen", "De patiënt heeft pijn op de borst",
        "Rudolf Virchow, geb. 1821", "Marie Curie, ur. 1867", "Patientendatenschutz beachten", "Adressat des Arztbriefs",
        "Pacjent zgłasza duszność", "Pacjenci z niewydolnością nerek", "Leczenie trwa 7 dni 2 razy na dobę"
    ]

    static let patientHeaders = [
        // Beispiele aus der Nachprüfung
        "Patient: Erika Beispiel", "geb. am 01.02.1950", "Name: Erika Beispiel, 01.02.1950", "Patientenname Erika Beispiel", "MRN: 1234567", "Fallnr. 4711",
        "Patientin: Beispiel, Erika", "Patient : Max Beispiel", "Patient/in: Beispiel", "Pat.: Max Beispiel, 58 J.", "Pat.-Nr. 0815", "Patienten-ID: 4711",
        "Geb.dat.: 12-03-1950", "Geb.dat. 12.03.1950", "geb. 1.2.1950", "geb. 1 Februar 1950", "Anschrift: Musterweg 1", "Patient Müller, Hans", "Patientin Erika Beispiel", "Patientendaten: Erika Beispiel",
        "Versichertennummer (KVNR): A123", "Versichertennummer (KVNR) A123", "Fallnummer/Station 4711", "MRN-1234", "NHS No: 000 000 0000", "Nº historia clínica: 4711", "Address: 1 Example Road",
        "Beispiel, Erika, geb. 01.02.1950", "Beispiel, Erika *01.02.1950", "Erika Beispiel, geboren am 1. Februar 1950", "Geb.-Datum: 01.02.1950", "Geburtsdatum 01.02.1950", "Geb.: 1.2.50",
        "Vorname: Erika", "Nachname, Vorname: Beispiel, Erika", "Fallnummer: 4711", "Aufnahmenummer 20261228", "Versichertennummer: A123456789", "Versichertennummer A123456789", "Krankenversichertennummer A123456789",
        // Englisch
        "Patient name: Jane Example", "Name: Jane Example DOB 02/01/1950", "Date of birth: 02/01/1950", "MRN 1234567", "NHS number: 000 000 0000",
        // Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch
        "Patiente : Jeanne Exemple", "Nom : Exemple", "Née le 01/02/1950", "Nee le 01/02/1950", "Paciente: Ana Ejemplo", "Fecha de nacimiento: 01/02/1950", "Paziente: Anna Esempio", "Nata il 01/02/1950", "Codice fiscale: XXXXXX50B41X000X",
        "Data de nascimento: 01/02/1950", "Nome do utente: Ana Exemplo", "Patiënt: Jan Voorbeeld", "Geboortedatum: 01-02-1950", "BSN 000000000", "Pacjent: Jan Przykład", "Pacjentka: Anna Przykład", "PESEL 50020100000", "ur. 01.02.1950"
    ]

    func testScriptLinesStayReadable() {
        XCTAssertGreaterThanOrEqual(Self.scriptLines.count, 60)
        XCTAssertEqual(Self.scriptLines.filter(isCovered), [])
    }

    func testPatientHeadersAreCovered() {
        XCTAssertGreaterThanOrEqual(Self.patientHeaders.count, 30)
        XCTAssertEqual(Self.patientHeaders.filter { !isCovered($0) }, [])
    }

    /// Kein Beispielskript verliert eine Zeile.
    func testSamplePagesStayReadable() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let lines = try XCTUnwrap(SampleDeck.page(name, language: language)).lines
                XCTAssertEqual(lines.map(\.text).filter(isCovered), [], "\(name) \(language)")
            }
        }
    }

    /// Der Hinweis über dem Foto sagt, dass echte Patientenunterlagen nicht hierher gehören.
    func testHintWarnsAboutPatientRecords() {
        XCTAssertEqual(AppRecipe.scanConfig().redaction?.hint, T("scan.redact"))
        XCTAssertNotEqual(T("scan.redact"), "scan.redact")
        XCTAssertEqual(AppRecipe.scanConfig().redaction?.searchedTopShare, 1)
    }

    /// Vor dem Wegtippen eines Balkens über erkannten Angaben wird gefragt.
    func testRemovingARecognisedBarAsks() throws {
        let config = try XCTUnwrap(AppRecipe.scanConfig().redaction)
        XCTAssertEqual(config.confirmRemoval?.question, T("scan.redact.ask"))
        XCTAssertNotEqual(T("scan.redact.ask"), "scan.redact.ask")
        XCTAssertNotEqual(T("scan.redact.remove"), "scan.redact.remove")
        let bars = Redaction.rects(from: [("Patient: Erika Beispiel", CGRect(x: 0.1, y: 0.2, width: 0.5, height: 0.03))], config: config)
        XCTAssertTrue(Redaction.asksBeforeRemoving(try XCTUnwrap(bars.first), recognised: bars, config: config))
    }
}
