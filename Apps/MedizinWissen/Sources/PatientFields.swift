import Foundation

/// Stichwörter für die Schwärzung vor dem Senden. Ein Feld zählt nur, wenn gleich eine Angabe folgt: ein Doppelpunkt („Patient: …“) oder eine
/// Zahl („geb. am 01.02.1950“, „Fallnr. 4711“). Fließtext wie „Patienten mit Niereninsuffizienz“ oder „Der Patient zeigt …“ bleibt lesbar.
/// Gesucht wird im Kern nach ganzen Wörtern; geschwärzt wird die Zeile ab ihrem Anfang.
enum PatientFields {
    /// Felder, hinter denen ein Name oder eine Angabe steht. Zählen nur mit Doppelpunkt.
    private static let labels = [
        // Deutsch
        "patient", "patientin", "patient/in", "patient/-in", "patient*in", "patient:in", "patient(in)", "pat.", "pat", "name", "vorname", "nachname", "familienname", "geburtsname",
        "name des patienten", "name der patientin", "versicherte", "versicherter", "versicherte/r", "angehörige", "angehöriger",
        // Englisch
        "patient name", "patient's name", "full name", "first name", "last name", "surname",
        // Französisch
        "patiente", "patient(e)", "nom", "prénom", "nom du patient", "nom de la patiente",
        // Spanisch
        "paciente", "nombre", "apellido", "apellidos", "nombre del paciente", "nombre y apellidos", "dni",
        // Italienisch
        "paziente", "nome", "cognome", "nome del paziente", "nome e cognome",
        // Portugiesisch
        "utente", "nome do paciente", "nome do utente", "nome completo", "apelido", "sobrenome",
        // Niederländisch
        "patiënt", "patiënte", "naam", "voornaam", "achternaam", "naam patiënt", "naam van de patiënt",
        // Polnisch
        "pacjent", "pacjentka", "imię", "nazwisko", "imię i nazwisko", "imię i nazwisko pacjenta"
    ]

    /// Felder, hinter denen ein Datum oder eine Nummer steht. Zählen mit Doppelpunkt oder wenn eine Zahl folgt.
    private static let numbered = [
        "geb.", "geb", "geb. am", "geb am", "geboren am", "geburtsdatum", "geb.-datum", "geb.-dat.", "geburtstag",
        "fallnummer", "fallnr.", "fallnr", "fall-nr.", "fall-nr", "patientennummer", "patienten-nr.", "patienten-nr", "patienten-id", "patientennr.", "pat.-nr.", "pat.-nr", "pat.-id",
        "aufnahmenummer", "aufnahme-nr.", "versichertennummer", "versicherten-nr.", "versichertennr.", "versicherungsnummer", "krankenversichertennummer", "sozialversicherungsnummer", "svnr", "sv-nr.",
        "mrn", "mrn#", "mrn #", "dob", "d.o.b.", "date of birth", "born on", "patient id", "patient no.", "patient number", "medical record number", "hospital number", "nhs number", "nhs no.", "insurance number",
        "date de naissance", "né le", "née le", "né(e) le", "n° de dossier", "numéro de dossier", "n° de sécurité sociale", "numéro de sécurité sociale",
        "fecha de nacimiento", "nacido el", "nacida el", "número de historia", "historia clínica n.º", "nhc", "nuhsa",
        "data di nascita", "nato il", "nata il", "nato/a il", "codice fiscale", "numero di cartella", "tessera sanitaria",
        "data de nascimento", "nascido em", "nascida em", "nascido a", "nascida a", "número de utente", "n.º de utente", "nº de utente", "nº do processo", "cpf",
        "geboortedatum", "geb.datum", "geboren op", "patiëntnummer", "patiëntnr.", "bsn", "burgerservicenummer",
        "data urodzenia", "data ur.", "ur.", "urodzony", "urodzona", "pesel", "nr pacjenta", "nr historii choroby", "numer historii choroby"
    ]

    /// Nummern, die mit einem Buchstaben beginnen („Versichertennummer A123456789“).
    private static let lettered = ["versichertennummer", "versicherten-nr.", "krankenversichertennummer", "codice fiscale", "tessera sanitaria"]

    /// Für `RedactionConfig(keywords:)`. Die Texterkennung lässt Akzente oft weg, deshalb steht jedes Feld auch ohne sie da.
    static let keywords: [String] = {
        var all: Set<String> = [
            // Eindeutig auch ohne Doppelpunkt: So steht es nur in einem Formularfeld.
            "patientenname", "patientennamen:"
        ]
        func add(_ field: String, _ endings: [String]) {
            for form in [field, field.folding(options: .diacriticInsensitive, locale: Locale(identifier: "en"))] {
                for ending in endings { all.insert(form + ending) }
            }
        }
        let digits = (0...9).map { "\($0)" }
        for field in labels { add(field, [":", " :"]) }
        for field in numbered { add(field, [":", " :"] + digits.flatMap { [" " + $0, $0] }) }
        for field in lettered { add(field, "abcdefghijklmnopqrstuvwxyz".flatMap { letter in digits.map { " \(letter)\($0)" } }) }
        // Geburtsdatum mit Stern hinter dem Namen: „Erika Beispiel, *01.02.1950“. Tag und Monat, damit Fußnoten frei bleiben.
        for day in 1...31 {
            let two = day < 10 ? "0\(day)" : "\(day)"
            for month in ["0", "1"] {
                for star in [" *", " * "] { all.insert("\(star)\(two).\(month)") }
            }
        }
        return all.sorted()
    }()
}
