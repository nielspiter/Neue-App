import Foundation

/// GP-0212 (Neubewertung 8.12. 09:20, Teil B: B1.3 und B1.4 „ungesehen“ bzw. „Schutzfall-Fotos Stufe 2 nicht im
/// Belegsatz“): Welche vorhandenen Fotos der Liste die Punkte aus Teil B der Messlatte für die neue Oberfläche, Stufe 2,
/// belegen. Keine neuen Bildschirme; nur die Zuordnung, damit der Belegfoto-Lauf sie mitnimmt (Auswahl `fotoAuswahl`).
enum Z2BelegShotsTeilB {
    struct Beleg {
        let punkt: String
        let name: String
        /// Namen (vollständig) in `screenshots.txt`.
        let fotos: [String]
        /// Startargumente, die jede Zeile zusätzlich zu Stufe 2 tragen muss (Stufe 2 prüft der Test; D237: den Schalter
        /// nie roh in Quelldateien nennen).
        let pflichtArgumente: [String]
    }

    static let belege: [Beleg] = [
        Beleg(punkt: "B1.1", name: "Nach Fett fragen, Portion anpassbar",
              fotos: ["privat-s2-foto-ergebnis-s2-hell", "privat-s2-beleg-4-korrigieren"],
              pflichtArgumente: ["-shotScan YES"]),
        // GP-0233: gemischtes Gericht mit dem Hinweis, dass die Schätzung grober ist.
        Beleg(punkt: "B1.2", name: "Gemischte Gerichte unsicherer",
              fotos: ["privat-s2-beleg-b2-gemischt"],
              pflichtArgumente: ["-shotScan YES", "-shotEstimate mixed", "-qaPhoto demo-oats"]),
        Beleg(punkt: "B1.3", name: "Schnell nachtragen ohne Foto",
              fotos: ["privat-s2-eintragen-s2-hell"],
              pflichtArgumente: ["-shotEntryChoice YES"]),
        Beleg(punkt: "B1.4", name: "Essstörungs-Hilfe, Ziel klar (Schutzfall)",
              fotos: ["privat-schutz-heute-s2", "privat-schutz-foto-ergebnis-s2", "privat-schutz-plan-s2"],
              pflichtArgumente: ["-seedED YES"])
    ]

    /// Namensanfänge für den Belegfoto-Lauf zusätzlich zu den Pflichtfotos 1–8.
    static let fotoAuswahl = ["privat-s2-beleg-b2-", "privat-s2-eintragen-s2-hell", "privat-schutz-"]
}
