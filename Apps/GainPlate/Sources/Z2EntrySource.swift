import Foundation

/// GP-0235 (Neubewertung 8.12. 15:30, Lücke 5; MESSLATTE A13 und Nr. 37 „dieselbe Angabe in allen Ansichten“): Auch der
/// gespeicherte Eintrag nennt bei einer KI-Schätzung (Foto oder Text) den Dienst, wie das Foto-Ergebnis (GP-0225).
/// Der Name kommt aus der Info.plist der App (`Z2ResultSource`); bestätigte und belegte Werte bekommen keine Zeile.
enum Z2EntrySource {
    static func line(isEstimate: Bool, service: String? = Z2ResultSource.source()) -> String? {
        guard isEstimate, let service else { return nil }
        return T("gp235.entry.source", service)
    }
}
