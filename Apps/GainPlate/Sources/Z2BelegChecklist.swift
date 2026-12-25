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
        1: ["kern.consent.title", "gp375.consent.send.t", "gp375.consent.keep.d", "gp375.consent.exact"],
        // Kamera: kurzer Satz mit Tageswerten, Vermittler und Dienst (GP-0375); der volle Satz steht hinter „Mehr“.
        2: ["gp375.camera.short"],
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
        all[3] = ergebnis
        return all
    }()

    /// GP-0234 (Neubewertung 15:30, Lücke 3): Nr. 3 hat doch eine feste Liste. Unabhängig von der Auswertung zeigt jedes
    /// Ergebnis einer Mahlzeit die Zeilen „Alles gegessen“ und Zutaten mit „Ändern“ (GP-0376, `MealResultView`), dazu aus dem Kern die Herkunft
    /// „KI-Schätzung aus dem Foto“ mit Quelle und Stand (GP-0225) und den Hinweis „keine medizinische Beratung“
    /// (`kernZeigt`, Texte des Kerns). Was die Auswertung selbst ergibt (Name, Zahlen, Grund), bleibt außen vor.
    /// GP-0246 (Bewertung 18:15, Lücke 1): dazu der Circa-Hinweis der neuen Oberfläche (Messlatte Nr. 38a); das Beispiel
    /// im Fotolauf liegt über 300 kcal, darum die lange Fassung (`ApproxDisplay.photoHint(kcal:)`).
    static let ergebnis: [String] = ["gp376.eaten.all", "gp374.result.change", "one.hint.ns"]

    /// Texte aus dem Kern (`PhotoCore`), die das Foto zeigen muss; der Kern ändert sich nicht.
    static let kernZeigt: [Int: [String]] = [3: ["trust.kind.estimated", "disclaimer.medical"]]

    /// Nummern ohne feste Liste: seit GP-0234 keine mehr.
    static let ohneListe: Set<Int> = []
}
