import Foundation

/// GP-0168 (D314): Kaskade der neuen Oberfläche (Stufe 2) als prüfbare Liste. Nur Liste und Vorschlag, keine Oberfläche:
/// Nichts hier schaltet etwas um und keine Funktion fällt weg (Regel „keine Funktion fällt weg“).
/// Je Funktion: wo sie steht, wie sichtbar sie heute ist (`now`) und wie sichtbar sie nach dem Vorschlag wäre (`proposed`).
/// Bericht mit Belegen: `Apps/GainPlate/docs/kaskade.md`. Ziel des Vorschlags: Heute zeigt als Inhalt nur Tagesziel,
/// Makros, Einträge und das Plus; seltene Funktionen erscheinen erst bei Bedarf oder stehen im Profil.
enum Z2Cascade {
    /// Die drei Stufen der Kaskade. Eine vierte Stufe „weg“ gibt es absichtlich nicht.
    enum Tier: String, CaseIterable {
        /// Immer sichtbar, ohne Antippen oder Wischen.
        case always
        /// Erst wenn gebraucht: erscheint von selbst bei Bedarf, oder liegt eine Ebene tiefer (Wischen, Antippen, Plus-Blatt).
        case whenNeeded
        /// Nur im Profil (Einstellungen, Daten, Hilfe).
        case profileOnly
    }

    /// Wo die Funktion in der neuen Oberfläche wohnt.
    enum Place: String, CaseIterable {
        case today, plus, progress, profile
    }

    struct Item: Equatable {
        let id: String
        let place: Place
        let now: Tier
        let proposed: Tier
        /// Kopf von Heute (Datum, Serie, Wochenleiste): Navigation wie im Vorbild, kein Inhalt.
        var isHeader: Bool = false
        /// Von Niels als selten genannt (Wasser, Rezepte, PDF, Export, Widgets, Fasten).
        var isRare: Bool = false
    }

    /// Der Kern von Heute nach dem Vorschlag (Wunsch D314).
    static let todayCore: [String] = ["dailyGoal", "macros", "entries", "plus"]

    /// Von Niels genannte seltene Funktionen.
    static let rareIDs: [String] = ["water", "recipes", "pdfReport", "export", "widgets", "fastingDay"]

    static let items: [Item] = [
        // Heute: Kopf
        Item(id: "dateHeader", place: .today, now: .always, proposed: .always, isHeader: true),
        Item(id: "streakChip", place: .today, now: .always, proposed: .always, isHeader: true),
        Item(id: "weekStrip", place: .today, now: .always, proposed: .always, isHeader: true),
        // Heute: Kern
        Item(id: "dailyGoal", place: .today, now: .always, proposed: .always),
        Item(id: "macros", place: .today, now: .always, proposed: .always),
        Item(id: "entries", place: .today, now: .always, proposed: .always),
        Item(id: "plus", place: .today, now: .always, proposed: .always),
        // Heute: erst wenn gebraucht
        Item(id: "safetyNotice", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "microNutrients", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "water", place: .today, now: .whenNeeded, proposed: .whenNeeded, isRare: true),
        Item(id: "activity", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "pendingScans", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "expiredScanHint", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "trainingRows", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "emptyState", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "undo", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "daySheet", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "entryDetail", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "ideas", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        // Vorschlag 1: die ruhige Zeile „Wieder einschalten“ bei pausierten Ideen steht täglich auf Heute.
        Item(id: "ideasPausedLine", place: .today, now: .always, proposed: .profileOnly),
        // Vorschlag 2: leere Mahlzeit-Kopfzeilen (Frühstück … Zwischendurch ohne Eintrag) stehen immer da.
        Item(id: "emptyMealHeaders", place: .today, now: .always, proposed: .whenNeeded),
        // Plus-Blatt
        Item(id: "photo", place: .plus, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "barcode", place: .plus, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "search", place: .plus, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "saved", place: .plus, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "quickEntry", place: .plus, now: .whenNeeded, proposed: .whenNeeded),
        // GP-0180 (Masterplan Nr. 1, E13): Training und Gewicht stehen auf „Fortschritt“, nicht mehr im Plus-Blatt.
        Item(id: "training", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "weight", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "recipes", place: .plus, now: .whenNeeded, proposed: .whenNeeded, isRare: true),
        // Fortschritt (eigener Reiter, alles eine Ebene tiefer als Heute)
        Item(id: "weightCurve", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "weekBars", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "bmi", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "progressPhotos", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "weekReview", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        Item(id: "weeklyCheck", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        // Profil
        Item(id: "goals", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "reminders", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "health", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "units", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "language", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "appearance", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "widgets", place: .profile, now: .profileOnly, proposed: .profileOnly, isRare: true),
        Item(id: "liveActivity", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "pdfReport", place: .profile, now: .profileOnly, proposed: .profileOnly, isRare: true),
        Item(id: "export", place: .profile, now: .profileOnly, proposed: .profileOnly, isRare: true),
        Item(id: "backup", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "ownFoods", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "weightHistory", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "ringsExplained", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "science", place: .profile, now: .profileOnly, proposed: .profileOnly),
        Item(id: "help", place: .profile, now: .profileOnly, proposed: .profileOnly),
        // Vorschlag 3 (Befund): „Nichts gegessen / Fastentag“ hat in der neuen Oberfläche keinen sichtbaren Weg,
        // weil der Tagebuch-Reiter dort abgeschaltet ist. Vorschlag: erst wenn gebraucht in der Tagesübersicht vergangener Tage.
        // GP-0172: umgesetzt, Zeile „Erfassungsstand“ an vergangenen Tagen auf Heute.
        Item(id: "fastingDay", place: .today, now: .whenNeeded, proposed: .whenNeeded, isRare: true),
        // GP-0181 (E11): ganzer Kalender (Woche, Monat, Jahr) über den Knopf im Kopf.
        Item(id: "calendar", place: .today, now: .whenNeeded, proposed: .whenNeeded),
        // GP-0175: Serie im Serien-Blatt und unter „Heute anpassen“ abschaltbar.
        Item(id: "streakSwitch", place: .profile, now: .profileOnly, proposed: .profileOnly),
        // GP-0173: weitere Auswertungen (Verbrauch, Alltag, Rückblick, Weg) unten auf Fortschritt.
        Item(id: "moreAreas", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
        // GP-0171: Körperwerte (Taille, Körperfett) auf Fortschritt.
        Item(id: "bodyValues", place: .progress, now: .whenNeeded, proposed: .whenNeeded),
    ]

    static func item(_ id: String) -> Item? { items.first { $0.id == id } }

    /// Was nach dem Vorschlag auf einem Ort immer sichtbar ist (ohne Kopf).
    static func proposedAlways(on place: Place) -> [String] {
        items.filter { $0.place == place && $0.proposed == .always && !$0.isHeader }.map(\.id)
    }

    /// Funktionen, deren Stufe der Vorschlag ändert.
    static var changes: [Item] { items.filter { $0.now != $0.proposed } }
}
