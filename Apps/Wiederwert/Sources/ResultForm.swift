import Foundation

/// Paket WW-0003 (Bauplan WW-2): Ergebnis als Inserat-Formular, Teil 1. Nur hinter dem Schalter `NewSurface.isOn`.
/// Hier steht ohne Oberfläche, in welcher Reihenfolge `ItemResultView` die Abschnitte zeigt; der Test
/// `ResultFormTests` prüft genau diese Liste. Die Bausteine selbst (`ListingDraftSection`, `FactsCheckSection`,
/// Preis-Schritt, `ShippingSection`) bleiben unverändert, sie werden nur neu gereiht.
/// Ist der Schalter aus, zeigt `ItemResultView` die bisherige Fassung wie vorher.
enum ResultForm {
    /// Ein Abschnitt des Formulars, von oben nach unten. Der feste Knopf unten gehört nicht zur Liste:
    /// Er steht immer in der Leiste unter dem Inhalt (`safeAreaInset`).
    enum Section: String, CaseIterable, Hashable {
        /// Fotoleiste mit allen Fotos (Teil, Etikett, Mängel); Antippen vergrößert.
        case photos
        /// Kurze Zeilen zum Stand (Vorlage übernommen, übergeben, rückgängig, gesichert). Oft leer.
        case status
        /// Titel und Beschreibung (`ListingDraftSection`).
        case listing
        /// Die eine Rückfrage „Größe fehlt“, direkt vor den Angaben.
        case sizeQuestion
        /// Angaben prüfen (`FactsCheckSection`).
        case facts
        /// Preis-Schritt; mit gewähltem Preis steht der Versand darin.
        case price
        /// Versand als eigene Karte, solange er nicht im Preis-Schritt steht.
        case shipping
        /// Alles Weitere wie bisher: Echtheits-Hinweise, Nahaufnahme, Verlässlichkeit, Tipps, Hinweis, Haftung,
        /// „Im Stapel ablegen und nächstes Teil“.
        case more
    }

    /// Reihenfolge im Formular: Fotos → Titel und Beschreibung → Angaben → Preis → Versand.
    /// - Parameters:
    ///   - showPrice: Preis-Orientierung eingeschaltet (sonst kein Preis-Schritt, wie bisher).
    ///   - sizeQuestionOpen: Die Größe fehlt und ist weder ergänzt noch übersprungen.
    ///   - shippingInPriceStep: Der Versand steht schon im Preis-Schritt (Preis gewählt).
    static func sections(showPrice: Bool, sizeQuestionOpen: Bool, shippingInPriceStep: Bool) -> [Section] {
        var list: [Section] = [.photos, .status, .listing]
        if sizeQuestionOpen { list.append(.sizeQuestion) }
        list.append(.facts)
        if showPrice { list.append(.price) }
        if !(showPrice && shippingInPriceStep) { list.append(.shipping) }
        list.append(.more)
        return list
    }

    /// Höchstens so viele Fotos zeigt die Leiste (Teil, Etikett, Mängel; der Kern nimmt bis zu drei Zusatzfotos,
    /// Wiederwert fragt nach zwei).
    static let maxPhotos = 3

    /// Fotos der Leiste: zuerst das Foto für die Übergabe (`main`, ggf. freigestellt), danach die Zusatzfotos der
    /// Aufnahme in ihrer Reihenfolge. `all` enthält alle Fotos der Aufnahme, das erste ist das Hauptfoto.
    static func stripPhotos<Photo>(main: Photo, all: [Photo]) -> [Photo] {
        [main] + Array(all.dropFirst().prefix(maxPhotos - 1))
    }

    /// WW-0040: Fotos, die beim Teilen mitgehen. Mit neuer Oberfläche alle Fotos des Teils in der Reihenfolge der Leiste
    /// (Teil, Etikett, Mängel, höchstens `maxPhotos`), sonst wie bisher nur das eine Foto. Die Vorschau nutzt dieselbe Liste.
    static func sharePhotos<Photo>(main: Photo, all: [Photo], surfaceOn: Bool) -> [Photo] {
        surfaceOn ? stripPhotos(main: main, all: all) : [main]
    }

    /// WW-0026 (Leitfaden Frage 5): Zeile „Im Stapel abgelegt“ mit „Rückgängig“ im Formular. Nur, wenn das Teil abgelegt,
    /// aber noch nicht übergeben ist (z. B. nach „Zurück und ändern“ in der Vorschau) und keine Sicherung beim Verlassen
    /// der App vorliegt (die hat ihre eigene Zeile). Nach der Übergabe zeigt die eigene Seite „Rückgängig“.
    static func showsSavedNote(saved: Bool, handedOver: Bool, autoSaved: Bool) -> Bool {
        saved && !handedOver && !autoSaved
    }

    /// Beschriftung je Foto in der Leiste, in der Reihenfolge der Kamera: Teil, Etikett, Mängel.
    static func photoLabels(count: Int) -> [String] {
        Array([T("form.photo.item"), T("form.photo.label"), T("form.photo.flaw")].prefix(max(0, min(count, maxPhotos))))
    }
}
