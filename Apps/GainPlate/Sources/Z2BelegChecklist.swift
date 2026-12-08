import Foundation

/// GP-0208 (Neubewertung 8.12., Top 5): Prüfliste je Pflicht-Belegfoto. Wer die verschlüsselten Fotos ansieht (Zugang
/// mit Leseschlüssel), hakt je Foto ab, ob diese Texte zu sehen sind. Die Schlüssel stehen in beiden Sprachen in
/// `Localizable.strings`, und der Code zeigt sie (Test `Z2Gp0208BelegChecklistTests`). Nr. 3 (ganzes Ergebnis) hängt
/// von der Auswertung ab, Nr. 7 und 8 zeigen dieselben Bildschirme dunkel bzw. groß: dort keine feste Liste.
enum Z2BelegChecklist {
    static let mussZeigen: [Int: [String]] = [
        // Zustimmung vor dem ersten Foto: Titel, Empfänger mit Namen des Dienstes, Zusatz zu Speichern und Training.
        1: ["kern.consent.title", "kern.consent.who.title", "kern.consent.who.detail"],
        // Kamera: einheitlicher Satz, Fakten aus dem Datenblatt, Zusatz der Zustimmung (GP-0201, GP-0205).
        2: ["priv9.sentence", "gp201.capture.privacy", "kern.consent.who.detail"],
        // Korrigieren: Blatt „Mahlzeit ergänzen“ mit Gericht und Posten (GP-0206).
        4: ["correct.title", "correct.meal", "correct.items"],
        // Profil › Ich › Abo: kündigen sichtbar.
        5: ["np13.sub.manage", "np13.sub.footer"],
        // Bezahlseite: Vorteil aus GainPlates eigener Liste (Preise kommen aus StoreKit, kein Textschlüssel).
        6: ["paywall.b.range"]
    ]

    /// Nummern ohne feste Liste (siehe oben).
    static let ohneListe: Set<Int> = [3, 7, 8]
}
