import Foundation

/// GP-0208 (Neubewertung 8.12., Top 5): Prüfliste je Pflicht-Belegfoto. Wer die verschlüsselten Fotos ansieht (Zugang
/// mit Leseschlüssel), hakt je Foto ab, ob diese Texte zu sehen sind. Die Schlüssel stehen in beiden Sprachen in
/// `Localizable.strings`, und der Code zeigt sie (Test `Z2Gp0208BelegChecklistTests`). Nr. 3 (ganzes Ergebnis) hängt
/// von der Auswertung ab: dort keine feste Liste. GP-0229: Nr. 7 und 8 zeigen die Bildschirme von Nr. 1, 2, 4, 5, 6 dunkel
/// bzw. in größter Schrift (`privat-s2-beleg-dunkel-*`, `privat-s2-beleg-xxl-*`, GP-0207): dieselben Texte.
enum Z2BelegChecklist {
    /// Texte der Grundfotos, die auch dunkel und in größter Schrift zu sehen sein müssen.
    private static let grundfotos: [Int: [String]] = [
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

    static let mussZeigen: [Int: [String]] = {
        var all = grundfotos
        let gleich: [String] = [1, 2, 4, 5, 6].flatMap { grundfotos[$0] ?? [] }
        var seen = Set<String>()
        let ohneDoppelte = gleich.filter { seen.insert($0).inserted }
        all[7] = ohneDoppelte
        all[8] = ohneDoppelte
        return all
    }()

    /// Nummern ohne feste Liste (siehe oben).
    static let ohneListe: Set<Int> = [3]
}
