import Foundation

/// GP-0227 (Neubewertung 8.12. 14:00, Top 3): Welche vorhandenen Fotos der Liste die Teil-A-Punkte der Messlatte mit
/// Foto-Beleg für die neue Oberfläche, Stufe 2, belegen (wie `Z2BelegShotsTeilB` für Teil B). Neu ist nur
/// `privat-s2-beleg-a-daten` (Profil › Daten: Export ohne Abo und „Zustimmung zurücknehmen“ aus GP-0190).
/// Stufe 2 prüft der Test (D237: den Schalter nie roh in Quelldateien nennen). GP-0232: A17 „Export ohne Abo“ belegt
/// `privat-s2-beleg-a-daten-gratis` (dieselbe Seite mit `-shotFree YES`; ohne den Schalter zeigen Fotoläufe Premium).
enum Z2BelegShotsTeilA {
    struct Beleg {
        let punkt: String
        let name: String
        /// Namen (vollständig) in `screenshots.txt`.
        let fotos: [String]
    }

    static let belege: [Beleg] = [
        Beleg(punkt: "A14", name: "Ein klarer Hauptschritt im Ergebnis",
              fotos: ["privat-s2-foto-ergebnis-s2-hell", "privat-s2-foto-ergebnis-s2-hell-3-ende"]),
        Beleg(punkt: "A15", name: "Verlauf und Erinnerung",
              fotos: ["privat-gp0152-gewichtsverlauf-s2-hell", "privat-d291-erinnerungen-s2-hell"]),
        Beleg(punkt: "A17", name: "Datenschutz-Satz vor dem Foto; Export ohne Abo",
              fotos: ["privat-s2-beleg-2-kamera", "privat-s2-beleg-a-daten-gratis"]),
        Beleg(punkt: "A21", name: "Zustimmung vor dem ersten Foto, Rücknahme unter Daten",
              fotos: ["privat-s2-beleg-1-zustimmung", "privat-s2-beleg-a-daten"])
    ]

    /// Namensanfänge für den Belegfoto-Lauf zusätzlich zu `privat-s2-beleg-` und `privat-s2-foto-ergebnis-`.
    static let fotoAuswahl = ["privat-gp0152-gewichtsverlauf-s2-", "privat-d291-erinnerungen-s2-"]
}
