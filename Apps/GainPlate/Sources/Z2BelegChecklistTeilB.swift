import Foundation

/// GP-0230 (Neubewertung 8.12., Lücke „Prüfliste für Teil B“): Was die Teil-B-Fotos aus `Z2BelegShotsTeilB` zeigen
/// müssen, damit ein Zugang mit Leseschlüssel sie abhaken kann. Wie `Z2BelegChecklist` nur Textschlüssel, die der Code
/// auf diesem Bildschirm sicher zeigt (Test `Z2Gp0230BelegChecklistTeilBTests`). Stufe-2-Fassungen (`s2.…`) entstehen
/// über `Stage2Wording.key`.
enum Z2BelegChecklistTeilB {
    static let mussZeigen: [String: [String]] = [
        // B1.2 (GP-0233): Name des Beispielgerichts und der Hinweis „gemischtes Gericht, Schätzung grober“.
        "privat-s2-beleg-b2-gemischt": ["gp233.shot.name", "result.mixed"],
        // B1.3: Blatt „Eintragen“ mit den Wegen ohne Foto (Strichcode, Suchen) in der Wortwahl der Stufe 2.
        "privat-s2-eintragen-s2-hell": ["np45.sheet.title", "s2.np45.choice.barcode", "s2.np45.choice.search"],
        // B1.4: Heute im Schutzfall ohne Kalorienzahl, ruhiger Satz statt Zahl, Liste der Mahlzeiten bleibt.
        "privat-schutz-heute-s2": ["prot4.today.calm.d", "nt3.list.title"]
    ]

    /// Teil-B-Fotos ohne feste Liste: Ergebnis und Plan hängen von Auswertung bzw. Plan-Daten ab; dort zählt, dass
    /// keine Energiezahl erscheint (`ProtectionGate`, Tests der Schutzprüfung), nicht ein bestimmter Text.
    static let ohneListe: Set<String> = [
        "privat-s2-foto-ergebnis-s2-hell", "privat-s2-beleg-4-korrigieren",
        "privat-schutz-foto-ergebnis-s2", "privat-schutz-plan-s2"
    ]
}
