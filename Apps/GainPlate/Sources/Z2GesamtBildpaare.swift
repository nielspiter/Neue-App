import Foundation

/// GP-0073 (D243, Grundlage für das zweite Blindurteil GP-0043/D214): eine Liste aller Hauptbildschirme und der neuen
/// Stufe-2-Seiten als Bildpaare Stufe 1 / Stufe 2, je hell und dunkel. Nur Zuordnung vorhandener Zeilen aus
/// `screenshots.txt` (Namensanfänge vor „-hell“/„-dunkel“); keine neuen Bildschirme. Seiten ohne Stufe-1-Gegenstück
/// haben `s1 = nil`. Seiten ohne Startargument stehen in `nichtAnsteuerbar` (Durchklick am Gerät).
enum Z2GesamtBildpaare {
    struct Paar {
        let seite: String
        let s1: String?
        let s2: String
    }

    static let paare: [Paar] = [
        Paar(seite: "Heute", s1: "privat-s2-heute-s1", s2: "privat-s2-heute-s2"),
        Paar(seite: "Eintragen (Plus-Blatt)", s1: "privat-s2-eintragen-s1", s2: "privat-s2-eintragen-s2"),
        Paar(seite: "Foto-Ergebnis", s1: "privat-s2-foto-ergebnis-s1", s2: "privat-s2-foto-ergebnis-s2"),
        Paar(seite: "Suche", s1: "privat-s2-suche-s1", s2: "privat-s2-suche-s2"),
        Paar(seite: "Strichcode", s1: "privat-s2-strichcode-s1", s2: "privat-s2-strichcode-s2"),
        Paar(seite: "Fortschritt", s1: "privat-s2-fortschritt-s1", s2: "privat-s2-fortschritt-s2"),
        Paar(seite: "Profil", s1: "privat-s2-profil-s1", s2: "privat-s2-profil-s2"),
        Paar(seite: "Wasser", s1: nil, s2: "privat-wasser-nachher"),
        Paar(seite: "BMI", s1: "privat-bmi-s1", s2: "privat-bmi-s2"),
        Paar(seite: "Fotos-Datenschutz", s1: "privat-s2-fotoseite-s1", s2: "privat-s2-fotoseite-s2"),
        Paar(seite: "Wochenrückblick", s1: "privat-s2-leer-fortschritt-s1", s2: "privat-s2-leer-fortschritt-s2"),
        Paar(seite: "Eintrag-Detail", s1: "privat-gp0152-eintrag-detail-s1", s2: "privat-gp0152-eintrag-detail-s2")
    ]

    /// Ohne Startargument (bewusst nicht ergänzt, siehe Kommentar zu GP-0152 in `screenshots.txt`): Durchklick am Gerät.
    static let nichtAnsteuerbar = ["Tagesübersicht", "eigene Formulare (Eigenes Lebensmittel, Eigenes Gericht)"]

    /// Auswahl für den Fotolauf (Namensanfänge).
    static var fotoAuswahl: [String] {
        Array(Set(paare.flatMap { [$0.s1, $0.s2].compactMap { $0 } }.map { $0 + "-" })).sorted()
    }
}
