import Foundation

/// GP-0355 (Video des Inhabers 10.12.2026, „Mein Film 10“): „Archiv“ heißt aus der Werks-Ansicht heraus, der Code bleibt.
/// Jedes archivierte Teil hat hier genau einen Schalter `gp.archive.<name>` (ab Werk AUS = Teil nicht sichtbar) und eine
/// Zeile im Bereich „Archiv“ im Profil (nur Test-Fassungen, `Z2PreviewPage`). Die Liste steht auch in `APP.md`, Abschnitt
/// „Archiv (Video 10.12.)“. Spätere Bauschritte ergänzen nur einen Fall hier, zwei Texte (DE + EN) und die Zeile in APP.md;
/// die Seite zeigt jeden Fall von selbst. „Alle Daten löschen“ entfernt die Schalter über das Präfix `gp.` (`AppDataWipe`).
/// Schutz bleibt unberührt: Ein eingeschaltetes Teil zeigt im Schutzfall so wenig wie vorher.
enum Z2Archive {
    enum Item: String, CaseIterable, Identifiable {
        /// B2: Serien-Zeichen (Blatt) in der Kopfzeile von „Heute“.
        case streak
        /// C8–C10: bisherige Kalorien-Karte (Bilanz-Formen A bis F bzw. Sollbereich-Karte) statt „Zugeführt / Verbleibend“.
        case balanceCard
        /// D12: Zeile „Erfassungsstand“ (z. B. „Nicht erfasst“) unter der Liste an vergangenen Tagen.
        case dayStatus
        /// E13 (Stufe 2 von Video 10): „Passt noch in deinen Tag“ mit Vorschlägen und die Zeile „Heute noch … offen“ im
        /// Reiter „Mahlzeiten“.
        case mealsFits
        /// E13: Ideen-Karte auf „Heute“ („Was passt heute noch?“ bzw. „Ideen für heute“).
        case todayIdeas
        /// F15: „Mit Worten beschreiben“ in der Suche (Zeile und Knopf „Einsprechen“ über der Tastatur).
        case searchDescribe
        /// F15: Liste „Vorschläge“ in der Suche bei leerem Feld.
        case searchSuggestions
        /// G21: „Weniger / Passt / Mehr“ mit Summenzeile im Lebensmittel-Blatt der Suche.
        case amountNudge
        /// G22: bisherige Mengen-Hilfen für jedes Lebensmittel (EL, TL, Tasse, Glas mit festen Gramm, „Menge nach
        /// Makros“) statt nur der für dieses Lebensmittel belegten Haushaltsmaße.
        case amountTools

        var id: String { rawValue }
        /// Schlüssel in den Einstellungen; Präfix `gp.archive.`.
        var key: String { Z2Archive.prefix + rawValue }
        /// Deutscher Name der Zeile im Archiv (DE + EN).
        var titleKey: String { "gp355.archive." + rawValue }
        /// Ein Satz: was zurückkommt.
        var noteKey: String { "gp355.archive." + rawValue + ".note" }
    }

    static let prefix = "gp.archive."

    /// Teil wieder eingeschaltet? Ab Werk aus.
    static func isOn(_ item: Item, defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: item.key)
    }

    static let keys: [String] = ["gp355.archive.title", "gp355.archive.section", "gp355.archive.footer",
                                 "gp355.preview.section"]
        + Item.allCases.flatMap { [$0.titleKey, $0.noteKey] }
}
