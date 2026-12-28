import Foundation

/// GP-0203 (Messlatte A18, zweite Selbstbewertung 8.12. Top 4): Bremse gegen neues Anwachsen des Einstiegs.
/// Jede Seite des Fragebogens der neuen Oberfläche, die in Stufe 2 bleibt, steht hier mit der Datei, die ihre Antwort
/// nutzt, und dem Merkmal, an dem man das im Code sieht. Hinweisseiten ohne Antwort stehen als `info`. Die Tests in
/// `Z2Gp0203StartUsersTests` prüfen, dass jede Seite hier steht, dass die genannte Datei das Merkmal enthält und dass
/// die Zahl der Seiten in Stufe 2 nicht über `ceiling` wächst. Eine neue Seite braucht also einen Nutzer und eine
/// bewusste Änderung der Obergrenze. Keine Vergleichszahl anderer Apps (der Vergleich bleibt eine Messung).
enum Z2StartUsers {
    enum Kind: Equatable { case answer, info }

    struct User: Equatable {
        let kind: Kind
        /// Dateiname unter `Sources/` (ohne Pfad).
        let file: String
        /// Text, der in dieser Datei steht, wenn sie die Antwort liest.
        let needle: String
        let purpose: String
    }

    /// Seiten des Einstiegs in Stufe 2 am Stand von GP-0202 (Willkommen bis „Verbrannte Kalorien“, ohne die von
    /// `Z2StartTrim` ausgeblendeten). Höher nur mit einem Paket, das den Nutzen der neuen Seite belegt.
    static let ceiling = 17

    static let users: [String: User] = [
        "welcome": User(kind: .info, file: "Recipe.swift", needle: "\"welcome\"", purpose: "Beispiel-Ergebnis vorab"),
        Z2StartExtras.languageID: User(kind: .answer, file: "Z2StartExtras.swift", needle: "languageID",
                                       purpose: "App-Sprache"),
        "goal": User(kind: .answer, file: "Plan.swift", needle: "\"goal\"", purpose: "Plan: Ziel"),
        NewQuestionnaire.motivationID: User(kind: .info, file: "NewQuestionnaire.swift", needle: "motivationPage",
                                            purpose: "Mut-Seite ohne Antwort"),
        "sex": User(kind: .answer, file: "Plan.swift", needle: "\"sex\"", purpose: "Plan: Grundumsatz"),
        "birthYear": User(kind: .answer, file: "Plan.swift", needle: "\"birthYear\"", purpose: "Plan: Grundumsatz"),
        "height": User(kind: .answer, file: "Plan.swift", needle: "\"height\"", purpose: "Plan: Grundumsatz"),
        "weight": User(kind: .answer, file: "Plan.swift", needle: "\"weight\"", purpose: "Plan: Grundumsatz"),
        "target": User(kind: .answer, file: "Plan.swift", needle: "\"target\"", purpose: "Plan: Zielgewicht"),
        "activity": User(kind: .answer, file: "Plan.swift", needle: "\"activity\"", purpose: "Plan: Bedarf"),
        "trainingDays": User(kind: .answer, file: "Plan.swift", needle: "\"trainingDays\"", purpose: "Plan: Eiweiß"),
        NewQuestionnaire.paceID: User(kind: .answer, file: "NewQuestionnaire.swift", needle: "answers[paceID]",
                                      purpose: "Plan: Tempo"),
        NewQuestionnaire.dietID: User(kind: .answer, file: "NewSearchSheet.swift", needle: "dietID",
                                      purpose: "Suche: Ernährungsform"),
        "loseHealth": User(kind: .answer, file: "Plan.swift", needle: "\"loseHealth\"", purpose: "Plan: Eiweiß beim Körperumbau, Hinweis bei jedem Ziel"),
        "edHistory": User(kind: .answer, file: "Plan.swift", needle: "\"edHistory\"", purpose: "Schutzfall"),
        NewQuestionnaire.healthID: User(kind: .answer, file: "NewQuestionnaire.swift", needle: "answers[healthID]",
                                        purpose: "Apple Health gleich verbinden"),
        Z2Activity.burnedAnswerID: User(kind: .answer, file: "Z2Activity.swift", needle: "burnedAnswerID",
                                        purpose: "verbrannte Kalorien")
    ]

    /// Seiten, die in Stufe 2 überhaupt erscheinen können (Fragebogen ohne die ausgeblendeten).
    static func stage2PageIDs(_ ids: [String], trimmed: [String] = Z2StartTrim.pageIDs) -> [String] {
        ids.filter { !trimmed.contains($0) }
    }
}
