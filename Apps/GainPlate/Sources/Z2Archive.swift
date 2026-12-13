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
        /// H25–H29 (Stufe 3 von Video 10): die bisherige Seite „Fortschritt“ mit allen Karten (Wegkarte, Messstreifen,
        /// Energie-Leisten, Monatsstufen, Wochenkarten, Plan-Kurve, Körperwerte, Rückblick, „Alle Zahlen“ …) statt der
        /// neuen Reihenfolge Ziel → Gewicht → Kalorien.
        case progressPage
        /// H30: „Training eintragen“ auf „Fortschritt“ (Bewegung bleibt vorerst außen vor, keine Sportdatenbank).
        /// GP-0355f (Nachtrag 11): dazu die Trainings-Zeilen in der Liste auf „Heute“ (nur Stufe 2; Stufe 1 wie bisher).
        case training
        /// I31/I37: das bisherige Profil mit den Vorschau-Fassungen (GP-0352: Bisher, Plan zuerst, Ich zuerst, Alltag zuerst,
        /// Hilfe zuerst; flache Liste, Plan-Karte) statt der Gliederung nach Themen.
        case profileOld
        /// I32: „Wer die Zahlen festlegt“ (Programmstil Geführt, Kooperativ, Manuell) unter den Ernährungszielen.
        case programStyle
        /// I32: „Zielverlauf“ unter den Ernährungszielen und unter „Weitere Einstellungen“.
        case goalHistory
        /// I33: „Weitere Nährstoffziele“ (Ballaststoffe, Fettsäuren, Vitamine, Richtwerte) unter den Ernährungszielen.
        case moreNutrients
        /// I35: „Ringfarben erklärt“ im Profil.
        case ringsExplained
        /// I36: „Was möchtest du noch erreichen?“ (vier Schalter unter „Meine Angaben“); die Antwort ändert nichts.
        case wishes
        /// I37: Darstellung, Widgets, „Übersicht anpassen“, Live-Aktivität und Übertrag übriger Kalorien (bisherige Zeile
        /// „Darstellung und Einheiten“).
        case settingsExtras
        /// GP-0355f (Nachtrag 10, I37): Seiten unter „Weitere Einstellungen“, die in der Werks-Ansicht nichts bewirken
        /// (Feste Mahlzeiten, Mahlzeit einplanen, Apple Watch, Siri und Kurzbefehle, Feineinstellungen zum Essen).
        /// Liste und Belege: `Z2ProfileTen.noEffectPages`.
        case settingsNoEffect
        /// GP-0355f (Nachtrag 11, H30): Karten „Schritte“ und „Verbrannt“ aus Apple Health auf „Heute“ (dritte Wischseite).
        /// Nur die Anzeige: Freigaben, Lesen aus Apple Health und Gespeichertes bleiben; `Z2Activity.addsToGoal` bleibt aus.
        case healthBurned
        /// GP-0356 (Auswahl des Inhabers 13.12., Punkt 5): die Fortschritt-Seite aus Video 10 (Ziel → Verlauf Gewicht →
        /// Verlauf Kalorien → Energiebilanz je Woche) statt der Auswahl (Platz 1 oben, fünf Messstreifen, „Alle Zahlen“).
        case progressTen
        /// GP-0356 (Auswahl des Inhabers 13.12., Punkt 6): das Profil nach Themen aus Video 10 (Persönliche Angaben,
        /// Einstellungen, Ziele und Tracking, Sonstiges) statt der Gruppen nach Häufigkeit (Platz 3 „Häufiges zuerst“).
        case profileTen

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

    /// GP-0355f (Nachtrag 11): Trainings-Zeilen auf „Heute“. Stufe 1 wie bisher, Stufe 2 nur mit Schalter „Training“.
    /// Die Schutzregel (`ExerciseRules.showsSection`) gilt zusätzlich und unverändert.
    static func showsTodayTraining(stage2: Bool, switchOn: Bool) -> Bool {
        !stage2 || switchOn
    }

    static let keys: [String] = ["gp355.archive.title", "gp355.archive.section", "gp355.archive.footer",
                                 "gp355.preview.section"]
        + Item.allCases.flatMap { [$0.titleKey, $0.noteKey] }
}
