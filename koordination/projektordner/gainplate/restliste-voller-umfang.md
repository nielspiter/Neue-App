# GainPlate: Restliste bis zum vollen Umfang

Stand 3.12.2026. Geprüft am Code im Zweig `claude/project-thread-rszyxa` (letzter Eintrag `7eed39de`, „Hinweis zu schneller
Abnahme passt zur selbsttätigen Anhebung“). Grundlage: Entscheidung des Inhabers vom 3.12. (allgemeiner Kalorienzähler für
aufbauen, halten, abnehmen; voller Umfang bis Anfang Januar: alle MacroFactor-Funktionen und das Beste aus Cal AI, Bulkr,
Yazio, MyFitnessPal; alles nur auf dem iPhone, ohne Konto, ohne Server).

Gelesene Quellen: `macrofactor-funktionen-vollstaendig.md`, `macrofactor-abgleich-gainplate.md` (Stand 30.11.),
`macrofactor-auswertung-und-plan.md`, `bulkr-video-auswertung.md`, `docs/branche/funktionen/GainPlate.md`,
`docs/branche/01-essen-ziele.md`, `Apps/GainPlate/SOLL.md` aus `claude/project-thread-cznay1` (Fassung 4, K1–K10),
`Apps/GainPlate/APP.md`, `FREIGABE.md`, `STORE.md`.

**Wichtigster Befund:** Seit dem 30.11. ist sehr viel gebaut worden. Von den 146 Punkten, die der Abgleich vom 30.11. als
„teilweise“ oder „fehlt“ führte, sind die meisten jetzt da (Liste in Abschnitt 4). Was wirklich fehlt, sind vor allem:
Training eintragen, Fasten-Timer, Grundlebensmittel ohne Netz, iPad, mehrere Fotos je Mahlzeit, freiere „Heute“-Seite,
mehr leichte Gerichte, und der Store-Auftritt mit neuem Namen.

Streng gezählt: „fehlt“ steht nur da, wo ich im Code (Dateien unter `Apps/GainPlate`) nichts dafür gefunden habe.
Punkte mit dem Zusatz „aus Wissen“ stammen nicht aus den Quellen, sondern aus meinem Wissen über Cal AI, Yazio und
MyFitnessPal.

**Was ein Arbeitstag heißt:** so viel, wie ein Agent an einem Tag schafft, mit den üblichen zwei bis vier CI-Läufen,
Tests (DE + EN) und dem Eintrag ins Datenblatt, wo nötig. Kleinste Stufe: 0,25 Tage.

---

## 1. Restliste

Spalten: **Kern?** = braucht eine Änderung am gemeinsamen Kern `Packages/PhotoCore` (darf von App-Arbeit nicht geändert
werden). **Inh.** = braucht vorher ein Ja des Inhabers (oder des Prüfers), sonst nicht bauen.

| Nr | Funktion (einfach gesagt) | Vorbild | Stand im Code | Tage | Kern? | Paket |
|---|---|---|---|---|---|---|
| 1 | Bis zu 4 Fotos zu einer Mahlzeit (z. B. Teller + Packung + Soße), dazu Text | MacroFactor 45 | **fehlt in der App**: `Recipe.swift` übergibt keine `extraShots`; der Kern kann es schon (`ScanFlow.swift`: bis 3 Zusatzfotos). Datenblatt in `APP.md` sagt „Foto (1 bis 1)“, `DataSheetTests.swift` prüft 1 Bild | 1,0 | nein | P1 |
| 2 | Im Foto-Ergebnis die Gramm je Zutat direkt ändern | MacroFactor 50, Cal AI (aus Wissen) | **teilweise**: `Views/MealResultView.swift` Zutaten nur abwählbar; Gramm nur über „Etwas stimmt nicht?“ (Text) oder den Teller (Menge × Faktor) | 0,75 | nein | P1 |
| 3 | Haushaltsmaße (EL, TL, Tasse, Stück) bei Suche, Strichcode, eigenen Lebensmitteln; zwei Lieblings-Einheiten anheften | MacroFactor 62, 66; Yazio, MyFitnessPal (aus Wissen) | **fehlt**: `Views/FoodLookupSection.swift` kennt nur g/ml, Portion, 2 Portionen | 1,0 | nein | P1 |
| 4 | Nach Makros eintragen („30 g Eiweiß davon“ → App rechnet die Menge) | MacroFactor 54 | **fehlt** | 0,5 | nein | P1 |
| 5 | Dasselbe Gericht mehrmals als Favorit mit anderer Menge | MacroFactor 69 | **teilweise**: `Favorites.swift` „ein Gericht ist nur einmal Favorit“ | 0,5 | nein | P1 |
| 6 | Etikett-Leser: Werte je Portion, US-Format („Nutrition Facts“), dazu Ballaststoffe, Zucker, Salz | MacroFactor 41, 42 | **teilweise**: `NutritionLabel.swift` liest nur je 100 g, nur kcal/E/KH/F, DE und EN | 1,0 | nein | P1 |
| 7 | Einstellungen fürs Eintragen: was die Kopfzeile zeigt, Standard „sofort eintragen“ oder „erst Teller“, dichte oder luftige Liste | MacroFactor 61, 63, 64, 65 | **teilweise**: `Views/QuickAddView.swift` fester Zähler und fester Ablauf (Teller gibt es als Weg, `Views/PlateViews.swift`) | 0,75 | nein | P1 |
| 8 | Eigener Mikrofon-Knopf zum Sprechen (Spracherkennung auf dem iPhone) | Cal AI, MyFitnessPal (aus Wissen); MacroFactor 51 | **teilweise**: nur Diktat über die Tastatur (`Views/TextEntrySection.swift`) | 0,5 | nein | P1 |
| 9 | Eingabeleiste: Stil wählen, Kürzel-Blatt mit frei gewählten Aktionen, blendet beim Scrollen aus | MacroFactor 182, 183, 184 | **teilweise**: `Views/TodayQuickEntryBar.swift` fester Stil; Seite `AD-LEISTE` steht in `RouteMap.swift`, hat aber keinen Editor | 1,0 | nein | P1 |
| 10 | Grundlebensmittel (etwa 500–1.000, z. B. Apfel, Reis gekocht) mit allen Nährwerten in der App, auch ohne Netz | MacroFactor 85, 86; Yazio, MyFitnessPal (aus Wissen) | **fehlt**: Suche nur über Open Food Facts online (`FoodDatabase.swift`), keine Liste in `Resources/`. Quelle: USDA FoodData Central (gemeinfrei); der deutsche BLS ist nicht frei nutzbar | 3,0 | nein | P2 |
| 11 | Kleine Symbole je Lebensmittel in Listen | MacroFactor 88 | **fehlt** (nur eigene Gerichte haben ein Symbol, `OwnDish.swift`) | 0,5 | nein | P2 |
| 12 | Bewertung je Packung (Nutri-Score aus Open Food Facts) | Yazio, MyFitnessPal (aus Wissen) | **fehlt**: `FoodDatabase.swift` fragt das Feld nicht ab | 0,5 | nein | P2 |
| 13 | Knopf „Bei Open Food Facts ergänzen oder Fehler melden“ (öffnet die Seite des Produkts, kein eigener Server) | MacroFactor 74, 75 | **fehlt**: in `RouteMap.swift` als offen geführt | 0,25 | nein | P2 |
| 14 | Eigenes Lebensmittel per KI aus Fotos (Vorderseite + Etikett) | MacroFactor 73 | **teilweise**: Etikett auf dem iPhone lesen ist da (`Views/OwnFoodViews.swift`), der KI-Weg nicht; die Foto-Art `products` gibt es schon (`PhotoModes.swift`) | 0,5 | nein | P2 |
| 15 | Rezept aus einem Internet-Link wirklich einlesen (Zutaten und Mengen, auf dem iPhone, ohne KI) | MacroFactor 79; MyFitnessPal (aus Wissen) | **teilweise**: `RecipeLink.swift` schätzt nur aus dem Namen im Link; echter Import `79i` ist in `RouteMap.swift` offen. Inh.: das iPhone ruft dann die fremde Seite auf (Datenblatt) | 1,5 | nein | P3 |
| 16 | Zubereitungsschritte in eigenen Gerichten, sortierbar | MacroFactor 83 | **fehlt**: `OwnDish.swift` hat Zutaten, Symbol, Link, aber keine Schritte | 0,5 | nein | P3 |
| 17 | Deutlich mehr Gerichte für Abnehmen und Halten im Wochenplan (Ziel: je Ziel mindestens 40) | Bulkr (280+ Rezepte), Yazio (aus Wissen); Soll 4.5 | **teilweise**: 64 Gerichte + 12 leichte (`WeekPlan.swift`); laut Soll darf der Store das Abnehmen mit Plan erst bewerben, wenn es mehr sind | 2,5 | nein | P3 |
| 18 | Ziele je Mahlzeit (kcal und Eiweiß fürs Frühstück, Mittag, Abend, Zwischendurch) | MyFitnessPal, Yazio (aus Wissen) | **fehlt** | 1,0 | nein | P3 |
| 19 | Training und Bewegung eintragen (Art, Minuten, Stärke → kcal), Liste im Tagebuch | Cal AI, MyFitnessPal, Yazio (aus Wissen) | **fehlt**: kein Eintrag für Bewegung im Code | 1,5 | nein | P4 |
| 20 | Trainings aus Apple Health übernehmen | Yazio, MyFitnessPal (aus Wissen) | **fehlt**: `HealthSync.swift` liest Schritte, Gewicht, Körperfett, keine Trainings | 0,75 | nein | P4 |
| 21 | Schalter „verbrannte kcal zum Tagesziel dazurechnen“ (ab Werk aus, nie im Schutzfall) | Cal AI (aus Wissen) | **fehlt**. MacroFactor macht es bewusst nicht (Nr. 172, gebaut: `Expenditure.swift`). Inh. | 0,5 | nein | P4 |
| 22 | Nicht gegessene kcal auf den nächsten Tag übertragen (gedeckelt) | Cal AI (aus Wissen) | **teilweise**: Wochenbudget verschiebt vorab (`WeekBudget.swift`), kein Übertrag danach | 0,75 | nein | P4 |
| 23 | Fasten-Timer (Intervallfasten) mit Erinnerung und Anzeige auf dem Sperrbildschirm | Yazio, MyFitnessPal (aus Wissen); MacroFactor-Roadmap | **fehlt** (nur „Nichts gegessen“ rückblickend). Inh. + Prüfer: Schutzregeln (nie im Schutzfall, nicht bei wenig Appetit) | 1,5 | nein | P4 |
| 24 | Ernährung aus Apple Health lesen (z. B. aus einer anderen App übernehmen) | MacroFactor 2, 168 | **teilweise**: `HealthSync.swift` schreibt Ernährung, liest sie nicht | 0,75 | nein | P4 |
| 25 | „Heute“ frei gestalten: Kacheln für Gewicht, Körperfett, Schritte, Wasser, angeheftete Nährstoffe, Einblicke; Kopfseiten sortieren | MacroFactor 23, 24, 29 | **teilweise**: `Views/TodayCustomizeSheet.swift` und `TodayDashboard.swift` haben 6 feste Teile; Kopfseiten nur an/aus, nicht sortierbar; Einblicke fest unter Fortschritt | 1,5 | nein | P5 |
| 26 | Je Kachel wählen: Prozent, gegessen oder offen; „Alle anzeigen“; Kachel wegwischen | MacroFactor 26, 28, 30 | **fehlt** (nur ein Schalter gegessen/offen für alles, `dash.mode`) | 0,75 | nein | P5 |
| 27 | Zielfortschritt als Wochen-Diagramm | MacroFactor 135 | **teilweise**: Prozent und Etappen (`Views/InsightDetailView.swift`) | 0,5 | nein | P5 |
| 28 | Alle Diagramme verschieben und zoomen | MacroFactor 94, 147 | **teilweise**: Werte antippen überall (`chartXSelection`), verschieben nur bei Nährstoffen (`Views/NutrientViews.swift`) | 0,5 | nein | P5 |
| 29 | Export komplett: Trend, Verbrauch, Ziele, Körperfett, Maße, Nährstoffe; freier Zeitraum | MacroFactor 178, 179 | **teilweise**: `Export.swift` nur Mahlzeiten und Gewicht, 7/30 Tage/alles | 1,0 | nein | P5 |
| 30 | Wochenbericht als Mitteilung (Schnitt, Tage im Ziel, Trend) | MyFitnessPal, Yazio (aus Wissen) | **teilweise**: Wochen-Abgleich und „Meine Woche“ da, keine Mitteilung | 0,5 | nein | P5 |
| 31 | Fortschrittsfotos aus drei Winkeln (vorn, seitlich, hinten), Galerie je Winkel | MacroFactor 163 | **teilweise**: ein Foto je Tag ohne Winkel (`ProgressPhotos.swift`) | 0,75 | nein | P6 |
| 32 | Weitere Maß-Stellen (MacroFactor hat 24) | MacroFactor 158 | **teilweise**: 17 Stellen (`BodyData.swift`) | 0,25 | nein | P6 |
| 33 | Serien je Bereich (Wiegen, Tagebuch) mit Jahresansicht | MacroFactor 153 | **teilweise**: nur Tagebuch-Serie (`Achievements.swift`); am 30.11. bewusst durch den Kalender ersetzt (`RouteMap.swift`). Inh. | 0,5 | nein | P6 |
| 34 | Körperfett mit Vergleichsbildern schätzen (Zeichnungen, kein Foto des Nutzers) | MacroFactor 4 | **fehlt**, am 30.11. bewusst ersetzt durch „selbst eintragen“ (`Views/BodyFatViews.swift`). Inh. + Zeichnungen nötig | 1,0 | nein | P6 |
| 35 | Blutdruck und Blutzucker eintragen | Yazio (aus Wissen) | **fehlt**. Inh. (Gesundheitsdaten) | 0,75 | nein | P6 |
| 36 | Kleines Spiel als Belohnung | MacroFactor 155 | **fehlt**, „später“ vorgemerkt (`PlanOptions.swift`, `LaterFunctions`) | 1,0 | nein | P6 |
| 37 | iPad und Querformat | MacroFactor 177 | **fehlt**: `project.yml` `TARGETED_DEVICE_FAMILY: "1"`, nur Hochformat. Dazu iPad-Bildschirmfotos (CI-Datei ist gemeinsam) | 2,0 | **möglich**: Kern-Seiten (Fragebogen, Bezahlseite, Kamera) erst auf dem iPad prüfen | P7 |
| 38 | Abgleich zwischen eigenen Geräten ohne Server: automatische, verschlüsselte Sicherung ins eigene iCloud Drive | MacroFactor 181 | **teilweise**: Sicherung als Datei von Hand (`Backup.swift`, `Views/BackupViews.swift`). Inh.: iCloud-Berechtigung im Apple-Konto | 1,5 | nein | P7 |
| 39 | Apple Watch: Essen per Sprache (Uhr diktiert, iPhone schätzt), Wasser auf der Uhr | MacroFactor 188 | **teilweise**: Uhr kann kcal-Zahl, Favorit, Nochmal, Gewicht (`Watch/WatchViews.swift`) | 1,0 | nein | P7 |
| 40 | Widgets mit Knöpfen („Nochmal“, „+1 Glas“) und großes Widget | MacroFactor 186; Yazio (aus Wissen) | **teilweise**: `Widget/GainPlateWidget.swift` klein, mittel, Sperrbildschirm, einstellbar, ohne Knöpfe | 1,0 | nein | P7 |
| 41 | App-Symbol wählen | MacroFactor (Video, Bereich „Mehr“) | **fehlt** (kein `setAlternateIconName`). Symbole muss jemand zeichnen | 0,5 | nein | P7 |
| 42 | Kurze Lernseiten „Grundlagen“ nach dem Fragebogen | MacroFactor 9 | **fehlt** | 0,5 | nein (eigene Seite in `Views/FirstStartViews.swift`, nicht im Kern-Fragebogen) | P8 |
| 43 | Fragebogen-Feinheiten: Schrittzahl in den Aktivitätsstufen, Kraft oder Ausdauer, Eiweiß-Vorliebe | MacroFactor 6, 13, 15 | **teilweise**: `Recipe.swift` fragt Aktivität ohne Schrittzahl, Trainingserfahrung nur Kraft; Eiweiß nur im Programm | 0,5 | nein | P8 |
| 44 | Apple Health gleich nach dem Fragebogen verbinden, Gewicht der letzten 30 Tage übernehmen | MacroFactor 2 | **teilweise**: Angebot nur im Fortschritt (`bodyx.offer`, `HealthSync.swift`) | 0,5 | nein | P8 |
| 45 | Vorlagen für die Ernährungsform (ausgewogen, wenig Kohlenhydrate, Keto, wenig Fett) | MacroFactor 11 | **teilweise**: freie Aufteilung ohne Diät-Namen (`Views/ProgramScreen.swift`, am 30.11. so entschieden). Inh. | 0,5 | nein | P8 |
| 46 | Hilfe ausbauen: etwa 30 Artikel für alle drei Ziele, durchsuchbar | MacroFactor 198 | **teilweise**: 11 Artikel (`HelpCenter.swift`) | 1,0 | nein | P8 |
| 47 | Abnehmen für alle freischalten | Soll K1 | **gebaut, aus**: `GoalModes.swift` `LoseRules.released = false`. Inh. + Prüfer | 0,25 | nein | P8 |
| 48 | Viertes Ziel „Fett verlieren, Muskeln halten“ | Soll 4.4 Nr. 2 | **fehlt**. Inh. (Frage aus Durchlauf 5) | 1,0 | nein | P8 |
| 49 | Neuer Name (ohne „Plate“) überall sichtbar | Soll 4 | **vorbereitet**: `AppName` in `Sources/L10n.swift`, Werkzeug `tools/anzeigename.py`; 121 Texte nennen „GainPlate“. Inh. | 0,5 | nein | P8 |
| 50 | Store-Auftritt für alle Ziele (Texte DE/EN, Bildschirmfotos je Ziel, Altersangabe, Gesundheits-Hinweise) | Soll K9 | **offen**: `STORE.md` spricht nur vom Zunehmen | 1,0 | nein | P8 |
| 51 | Kleine Portionen unter 300 kcal genauer (Proxy-Rezept, ggf. zweites Modell) | Soll K4 | **offen** laut Soll; Änderung in `proxy/src/recipes/gainplate.ts` (kein Kern), braucht ggf. Schlüssel des Inhabers | 1,0 | nein | P8 |
| 52 | Freigabetest, Direktvergleich, Technik-Rundgang begleiten | Messlatte, `FREIGABE.md` Abschnitt 4 | **offen** (feste Fotos, verdeckte Teller, Modellwahl) | 1,0 | nein | P8 |
| 53 | Halbjahres-Abo | MacroFactor 195 | **fehlt**: `APP.md` nur Monat und Jahr. Inh. | 0,25 | **ja, wahrscheinlich**: Bezahlseite kennt nur `yearlyID` und `monthlyID` (`PaywallView.swift`) | P8 |
| – | Weitere Sprachen (z. B. FR, ES, IT, PT) | MacroFactor 175; „große Märkte“ | **teilweise**: DE + EN. Inh. (Länder) | je Sprache 1,5 | **ja**: auch alle Kern-Texte | nicht eingerechnet |

---

## 2. Pakete

Acht Pakete, die nebeneinander laufen können. Jedes Paket legt möglichst **neue Dateien** an und ändert in großen
bestehenden Dateien nur einzelne Einhänge-Zeilen.

### Vorbereitung (vor dem Start, ein Agent, 0,25 Tage): Platzhalter gegen Zusammenstöße

Wenn zwei Zweige beide ans Ende derselben Datei schreiben, kann Git sie nicht von selbst mischen. Deshalb legt ein Agent
vorher in einem Schritt **feste Markierungen** an, getrennt durch je eine Leerzeile, und jedes Paket schreibt nur unter
seine eigene:

- `Resources/de.lproj/Localizable.strings` und `Resources/en.lproj/Localizable.strings`: Kommentar-Zeilen
  `/* === Paket P1 Eintragen === */` bis `/* === Paket P8 … === */`. Dazu je Paket ein eigener Schlüssel-Anfang
  (`p1.`, `p2.` … oder ähnlich), damit kein Schlüssel doppelt vorkommt. `scripts/check_strings.py` prüft DE und EN.
- `screenshots.txt`: Markierung je Paket; Bildnamen mit eigener Nummer je Paket (z. B. `40a-…` für P1, `41a-…` für P2).
- `Sources/RouteMap.swift`: in `FunctionRoute.all` eine Kommentarzeile je Paket für neue Funktionszeilen.
- `Sources/Backup.swift`: `GainPlateStore.modelTypes` auf eine Art je Zeile umstellen, mit Markierung je Paket (neue
  gespeicherte Arten kommen von P4 und P6; `BackupTests` prüft, dass die Sicherung sie mitnimmt).
- `APP.md` (Datenblatt): je Paket ein Unterabschnitt „Neu in Paket Px“.
- `project.yml`: Kommentar-Markierungen im Block `info.properties` für neue Erklärungs-Texte (Mikrofon, Spracherkennung,
  Health-Trainings, Live-Aktivität) und Einstellungen (iPad, iCloud, App-Symbole).
- `Sources/ScreenshotSupport.swift`: Markierung je Paket für neue Startargumente.

Regeln für alle Pakete: gespeicherte Daten (SwiftData) nur **ergänzen** mit Vorgabewert, nie umbenennen. Vor dem Mischen
auf den neuesten Sammelstand setzen (Rebase). Der Kern `Packages/PhotoCore` bleibt unberührt; braucht etwas den Kern,
wird es gemeldet, nicht gebaut.

### P1 Eintragen (Nr. 1–9) · 7,0 Tage

- Neue Dateien: `Sources/MultiPhoto.swift`, `Sources/HouseholdUnits.swift`, `Sources/MacroAmount.swift`,
  `Sources/LogPrefs.swift`, `Sources/Views/EntryBarSettingsView.swift`, `Sources/Views/VoiceEntryButton.swift`,
  `Tests/LogPackageTests.swift`.
- Ändert: `Recipe.swift` (nur `scanConfig`: Zusatzfotos), `Views/MealResultView.swift`, `Views/QuickAddView.swift`,
  `Views/FoodLookupSection.swift`, `Views/TextEntrySection.swift`, `Views/TodayQuickEntryBar.swift`, `Favorites.swift`,
  `NutritionLabel.swift`, `SettingsIndex.swift`, `Tests/DataSheetTests.swift`.
- Gemeinsam (über Markierungen): Strings, `screenshots.txt`, `RouteMap.swift`, `APP.md` (Datenblatt: 1 bis 4 Fotos),
  `project.yml` (Mikrofon, Spracherkennung).
- Achtung: Mehr Fotos je Mahlzeit erhöhen die KI-Kosten je Auswertung (`kosten-je-foto.md` nachrechnen). Das Proxy-Rezept
  nur prüfen, nicht ändern (Änderungen am Proxy-Rezept macht nur P8).

### P2 Lebensmittel-Daten (Nr. 10–14) · 4,75 Tage

- Neue Dateien: `Resources/BasicFoods.json`, `tools/basic_foods.py` (bereitet USDA-Daten auf, Namen DE/EN),
  `Sources/BasicFoods.swift`, `Sources/FoodIcons.swift`, `Sources/Views/BasicFoodSection.swift`,
  `Tests/BasicFoodsTests.swift`.
- Ändert: `FoodDatabase.swift` (Feld Nutri-Score), `Views/OwnFoodViews.swift` (KI-Weg), `PhotoModes.swift`.
- Konflikt mit P1 in `Views/FoodLookupSection.swift`: P2 hängt dort nur eine Zeile ein (Aufruf von `BasicFoodSection`)
  und mischt **nach** P1.
- Gemeinsam: Strings, `screenshots.txt`, `APP.md` (Feld in der Abfrage an Open Food Facts), `RouteMap.swift`.

### P3 Rezepte und Planung (Nr. 15–18) · 5,5 Tage

- Neue Dateien: `Sources/RecipeImport.swift` (schema.org lesen), `Sources/WeekPlanDishesLight.swift` (neue Gerichte),
  `Sources/MealGoals.swift`, `Sources/Views/MealGoalsView.swift`, `Tests/MealGoalsTests.swift`.
- Ändert: `OwnDish.swift` (Feld Schritte), `Views/OwnDishViews.swift`, `RecipeLink.swift`, `WeekPlan.swift` (nur eine
  Zeile: neue Liste einhängen), `Views/DiaryView.swift` (Ziel je Mahlzeit anzeigen), `Tests/DishVarietyTests.swift`.
- Gemeinsam: Strings (die neuen Gerichte sind viele Zeilen: eigener Block), `screenshots.txt`, `APP.md` (Rezept-Link),
  `RouteMap.swift` (`79i` von offen auf gebaut).

### P4 Bewegung, Energie und Fasten (Nr. 19–24) · 5,75 Tage

- Neue Dateien: `Sources/Exercise.swift` (neue gespeicherte Art), `Sources/Views/ExerciseViews.swift`,
  `Sources/Fasting.swift`, `Sources/Views/FastingViews.swift`, `Widget/FastingLiveActivity.swift`,
  `Sources/Rollover.swift`, `Tests/ExerciseFastingTests.swift`.
- Ändert: `HealthSync.swift`, `Views/HealthViews.swift`, `ProtectionGate.swift` (neue Ausgaben: Fasten, Training-kcal),
  `Plan.swift` (Tagesziel mit Übertrag und Training, nur hinter Schaltern).
- Konflikt mit P5 in `TodayDashboard.swift`: P4 ändert dort nichts; die Anzeige von Training und Fasten auf „Heute“
  kommt als Kachel über P5 (P4 liefert nur die Werte).
- Gemeinsam: Strings, `screenshots.txt`, `Backup.swift` (neue Arten), `APP.md`, `project.yml` (Live-Aktivität,
  Health-Trainings), `RouteMap.swift`.

### P5 Übersicht und Auswertungen (Nr. 25–30) · 4,75 Tage

- Neue Dateien: `Sources/Views/TodayTiles.swift`, `Sources/WeeklyDigest.swift`, `Sources/ExportTables.swift`,
  `Tests/TodayTilesTests.swift`.
- Ändert: `TodayDashboard.swift`, `Views/TodayCustomizeSheet.swift`, `Views/TodayView.swift`,
  `Views/InsightDetailView.swift`, `Export.swift`.
- Gemeinsam: Strings, `screenshots.txt`, `RouteMap.swift`.

### P6 Körper und Gewohnheiten (Nr. 31–36) · 4,25 Tage

- Neue Dateien: `Sources/VitalSigns.swift` (neue gespeicherte Art), `Sources/Views/BodyFatGuideView.swift`
  (+ Bilder in `Resources/Assets.xcassets`), `Sources/RewardGame.swift`, `Tests/BodyPackageTests.swift`.
- Ändert: `ProgressPhotos.swift` (Feld Winkel), `Views/ProgressPhotosCard.swift`, `BodyData.swift`,
  `Views/MeasuresCard.swift`, `Achievements.swift`, `Views/HabitsCard.swift`.
- Konflikt mit P7 in `Resources/Assets.xcassets`: jeder legt nur eigene Unterordner an (dann kein Zusammenstoß).
- Gemeinsam: Strings, `screenshots.txt`, `Backup.swift`, `ProtectionGate.swift` (eigene Zeilen), `RouteMap.swift`.

### P7 Geräte und Plattform (Nr. 37–41) · 6,0 Tage

- Neue Dateien: `Sources/CloudBackup.swift`, `Sources/AppIconChoice.swift`, `Widget/WidgetIntents.swift`,
  `Tests/DevicePackageTests.swift`.
- Ändert: `project.yml` (Gerätefamilie, Ausrichtung, iCloud, App-Symbole), `Config/GainPlate.entitlements`,
  `Views/RootView.swift` (iPad-Aufbau), `Views/BackupViews.swift`, `Watch/WatchViews.swift`, `Watch/WatchStore.swift`,
  `WatchShared/WatchSnapshot.swift`, `WatchLink.swift`, `Widget/GainPlateWidget.swift`, `Shared/WidgetExtras.swift`.
- Außerhalb der App: iPad-Bildschirmfotos brauchen eine Änderung am gemeinsamen Ablauf (`.github/workflows`) — vorher
  mit dem Strang abstimmen, der die CI pflegt.
- Gemeinsam: Strings, `screenshots.txt`, `APP.md` (iCloud, Uhr-Sprache).

### P8 Start, Hilfe und Freigabe (Nr. 42–53) · 8,0 Tage

- Neue Dateien: `Sources/Views/BasicsLessonsView.swift`, `Sources/DietPresets.swift`, `Tests/StartPackageTests.swift`.
- Ändert: `Recipe.swift` (nur `questions`), `FirstStart.swift`, `Views/FirstStartViews.swift`, `HelpCenter.swift`,
  `Views/HelpCenterView.swift`, `GoalModes.swift`, `Views/ProgramScreen.swift`, `STORE.md`, `APP.md`,
  `proxy/src/recipes/gainplate.ts` (nur P8), alle Texte mit dem App-Namen (über `tools/anzeigename.py`).
- Der Namenswechsel (Nr. 49) berührt sehr viele Zeilen in den Strings. Deshalb **ganz am Ende**, nachdem alle anderen
  Pakete gemischt sind.
- Viele Punkte warten auf den Inhaber (47, 48, 49, 51, 53) oder den Test-Strang (52). Ein Agent kann in der Wartezeit
  42–46 bauen.

---

## 3. Summe und Kalender

### Summe

| | Tage |
|---|---|
| P1 Eintragen | 7,0 |
| P2 Lebensmittel-Daten | 4,75 |
| P3 Rezepte und Planung | 5,5 |
| P4 Bewegung, Energie und Fasten | 5,75 |
| P5 Übersicht und Auswertungen | 4,75 |
| P6 Körper und Gewohnheiten | 4,25 |
| P7 Geräte und Plattform | 6,0 |
| P8 Start, Hilfe und Freigabe | 8,0 |
| **Summe der 53 Punkte** | **46,0** |
| Vorbereitung (Markierungen) | 0,25 |
| Zusammenführen: mischen, Gesamt-CI, Bildschirmfotos, Fehler aus dem Zusammenspiel | 2,0 |
| **Gesamt** | **48,25 Arbeitstage** |

Davon hängen etwa **10,5 Tage** an einer Entscheidung des Inhabers (Nr. 15, 21, 23, 33, 34, 35, 36, 38, 48, 51, 53).
Ohne diese bleiben rund 37,75 Tage. Weitere Sprachen sind nicht eingerechnet (je Sprache etwa 1,5 Tage, braucht den Kern).

### Was die CI kostet

- Es gibt keinen Mac in der Arbeitsumgebung: Jede Änderung zeigt erst die CI, ob sie baut. Ein Lauf dauert 40–55 Minuten.
  Realistisch sind 2–4 Läufe je Punkt. Bei 53 Punkten sind das etwa 130–160 Läufe, also rund 110–130 Stunden
  Mac-Rechenzeit, dazu die Bildschirmfoto-Läufe.
- Mac-Rechner bei GitHub sind begrenzt (aus Wissen: im kostenlosen Paket 5 gleichzeitig) und werden mit den anderen Apps
  des Projekts geteilt; manchmal sind sie gar nicht verfügbar. Deshalb rechne ich mit **80 % Nutzung bei 3 Agenten** und
  **75 % bei 5 Agenten** (mehr Agenten, mehr Warten auf freie Rechner).
- Jedes Mischen in den Sammelzweig startet die CI noch einmal. Deshalb die Pakete einzeln nacheinander mischen, kleinste
  zuerst.

### Mit 3 Agenten

| Agent | Pakete | Tage |
|---|---|---|
| 1 | P1 Eintragen, P2 Lebensmittel-Daten, P6 Körper | 16,0 |
| 2 | P3 Rezepte, P4 Bewegung und Fasten, P5 Übersicht | 16,0 |
| 3 | Vorbereitung, P7 Geräte, P8 Start und Freigabe, Zusammenführen | 16,25 |

16,25 Tage bei 80 % Nutzung = etwa **20 Kalendertage**. Start 4.12. → fertig etwa **23.12.**

- **20.12. (Testversion):** etwa 85 % der Liste ist drin. Die Punkte, die auf den Inhaber warten, kommen ans Ende.
- **Bis 5.1.:** möglich, aber ohne Puffer. Zwischen 23.12. und 5.1. liegen Test durch den Inhaber, Fehler beheben,
  Freigabetest, Store-Texte, Prüfer und das Ja. **Empfehlung bei 3 Agenten:** die Punkte mit Inhaber-Entscheidung
  (etwa 10,5 Tage) erst nach dem Start bauen; dann ist alles Übrige am 20.12. in der Testversion.

### Mit 5 Agenten

| Agent | Pakete | Tage |
|---|---|---|
| 1 | Vorbereitung, P1 Eintragen, Zusammenführen | 9,25 |
| 2 | P8 Start, Hilfe und Freigabe | 8,0 |
| 3 | P4 Bewegung und Fasten, P5 Übersicht | 10,5 |
| 4 | P7 Geräte, P6 Körper | 10,25 |
| 5 | P3 Rezepte, P2 Lebensmittel-Daten | 10,25 |

10,5 Tage bei 75 % Nutzung = etwa **14 Kalendertage**. Start 4.12. → Bauen fertig etwa **17.12.**, Zusammenführen
**18.–19.12.**

- **20.12. (Testversion):** voller Umfang erreichbar, auch die Punkte mit Inhaber-Entscheidung, wenn die Antworten bis
  etwa 8.12. da sind.
- **Bis 5.1.:** gut machbar, mit etwa einer Woche Puffer für Fehler aus dem Test.

### Gemeinsamer Ablauf

| Datum | Was |
|---|---|
| 4.12. | Vorbereitung (Markierungen), Pakete verteilen |
| bis 8.12. | Antworten des Inhabers: Abnehmen freischalten, Name, viertes Ziel, Fasten-Timer, Training-kcal dazurechnen, Rezept-Link einlesen, iCloud-Sicherung, Körperfett-Bilder, Blutdruck, kleines Spiel, Halbjahres-Abo, Sprachen/Länder, Modell für kleine Portionen; Zeichnungen für App-Symbole und Körperfett |
| 4.–17.12. (5 Agenten) bzw. 4.–23.12. (3 Agenten) | Bauen, jedes Paket in seinem Zweig |
| 18.–19.12. | Zusammenführen im Sammelzweig, Bildschirmfotos, Prüfer |
| 20.12. | Testversion über `testflight.yml` |
| 21.–28.12. | Inhaber testet am iPhone, Fehler beheben |
| 29.12.–2.1. | Neuer Name und Store-Auftritt (Nr. 49, 50), Freigabetest und Direktvergleich (Nr. 52), Prüfer, Ja des Inhabers |
| etwa 5.1. | Einreichen. Apples Prüfung dauert meist 1–3 Tage, um die Feiertage oft länger (aus Wissen) |

---

## 4. Schon erledigt (nicht noch einmal bauen)

Diese Punkte standen am 30.11. als „teilweise“ oder „fehlt“ und sind jetzt im Code (Pfade unter `Apps/GainPlate/`):

- Trainingserfahrung im Fragebogen (7): `Sources/Recipe.swift` (`trainingExperience`), `Sources/PlanOptions.swift`
- Ziel, Zielgewicht und Tempo mit Regler ändern, ohne neuen Fragebogen (10, 131, 132): `Sources/Views/GoalViews.swift`, `Sources/GoalChange.swift` (`gx.goal.*`)
- Drei Ziele aufbauen, halten, abnehmen mit Schutzregeln (10, K1–K3): `Sources/GoalModes.swift` (`LoseRules`), `Tests/AllGoalsTests.swift`
- Kalorien-Untergrenze (12): `Sources/RouteMap.swift` (Zeile `12 floor`), `Sources/Views/GoalFineTuneView.swift`
- Makro-Aufteilung frei wählbar (11 als Ersatz): `Sources/Views/ProgramScreen.swift`
- kcal über die Woche verschieben, Wochenbudget (14, 129): `Sources/WeekBudget.swift`
- Alkohol erfassen (33, 53): `Sources/Nutrients.swift`, `Sources/Views/QuickAddView.swift` (`nutrx.quick.alcoholToggle`)
- Profilname (34): `Sources/PlanOptions.swift` (`ProfileName`)
- Suche in eigener Bibliothek und Verlauf (35, 68): `Sources/Library.swift`, `Sources/Views/OwnFoodsScreen.swift` (`lib7.search.*`)
- Vorschläge nach Uhrzeit, ausblendbar (38): `Sources/Library.swift` (`lib7.suggest.*`)
- Taschenlampe im Scanner (43): `Sources/Views/FoodLookupSection.swift` (`TorchButton`, `ScannerTorch`)
- Speisekarte und mehrere Packungen fotografieren (48, 49): `Sources/PhotoModes.swift`
- Teller: sammeln, prüfen, Mengen, in Zutaten aufteilen, zusammen oder einzeln eintragen (56–59): `Sources/Views/PlateViews.swift`
- Langdruck aufs App-Symbol (67, 185): `Sources/QuickActions.swift`
- Favoriten ordnen, auch in der Suche (70): `Sources/Favorites.swift` (`FavoriteOrder`), `Sources/Views/OwnFoodsScreen.swift`
- Eigene Lebensmittel anlegen, ändern, duplizieren, löschen; Kopie aus der Datenbank (71, 72): `Sources/Views/OwnFoodViews.swift`
- Eigene Lebensmittel und Gerichte als Datei teilen (76): `Sources/RouteMap.swift` (`76a`, `76b`)
- Gerichte bearbeiten, duplizieren, Gericht im Gericht, Gewicht nach dem Kochen, Symbol, Quell-Link (77, 78, 82): `Sources/OwnDish.swift`, `Sources/Views/OwnDishViews.swift`
- Gericht aus Foto oder Text (80): `Sources/PhotoModes.swift`
- Gericht aus den Einträgen eines Tages (81): `Sources/Views/DiaryView.swift` (`book4.tag.dish`)
- Weitere Nährstoffe gespeichert, Richtwerte mit Unter-/Obergrenze, eigene Werte, Verlauf, größte Quellen, Tageszeiten, Datenlage, anheften (29 teils, 89–98): `Sources/Nutrients.swift`, `Sources/NutrientStates.swift`, `Sources/Views/NutrientViews.swift`
- Verlauf früherer Ziele (93, 131): `Sources/GoalHistory.swift`
- Tagebuch-Darstellung: Links/Rechts, Wochenleiste einstellbar, Vorschaubilder, Herkunft, Eiweiß je Eintrag (101, 104, 106, 107): `Sources/Views/DiaryPlanningViews.swift` (`plan3.layout.*`)
- Menge eines Eintrags ändern (108): `Sources/Views/CorrectionViews.swift` (`g26.amount`)
- Kopieren, Einfügen, Mehrfachauswahl, Verschieben (109, 110): `Sources/DiaryPlanning.swift`, `Sources/Views/DiaryView.swift` (`book4.tag.*`, `g27.move.*`)
- Künftige Tage vorplanen, einmal oder jede Woche (112): `Sources/DiaryPlanning.swift`, `Sources/Views/BookingViews.swift` (`PlannedMeal`)
- Tagesnotiz (113): `Sources/Views/DiaryView.swift` (`book4.tag.note`)
- Schritte für den Verbrauch, Ziel vorausdenken, Startwert und fester Verbrauch, neue Basis (121–124): `Sources/PlanOptions.swift`, `Sources/Views/GoalFineTuneView.swift`
- Abgleich: Wochentag, Bausteine, Waage mit Eintragen, Pause, Sperre, Halten (138, 140, 142, 144): `Sources/WeeklyCheckSettings.swift`, `Sources/Views/GoalModeViews.swift` (`gx.check.*`, `g29.*`)
- Woche und Monat, „Meine Woche“ (146, 149): `Sources/PeriodSummary.swift`, `Sources/Views/MyWeekView.swift`
- Werte im Diagramm antippen (147 teils): `Sources/Views/InsightDetailView.swift` (`chartXSelection`)
- Kalender und Tagesliste, Tag antippen zum Nachtragen (150, 152): `Sources/Views/DiaryView.swift` (`book4.kal.*`)
- Jahresrückblick (151): `Sources/YearReview.swift`, `Sources/Views/YearReviewView.swift`
- Gewicht ändern und löschen (156): `Sources/Views/WeightLogView.swift`
- Körperfett eintragen mit Methode (157): `Sources/Views/BodyFatViews.swift`, `Sources/BodyData.swift`
- Maße wählen, Verlauf je Stelle, „Körper an einem Tag“, zwei Tage vergleichen (159–162): `Sources/Views/MeasuresCard.swift` (`bodyx.*`)
- Vorher-nachher-Bild erstellen und teilen (164): `Sources/Views/ProgressPhotosCard.swift`, `Sources/PlanOptions.swift` (`BeforeAfter`)
- Zyklus-Tage (166): `Sources/Views/CycleCard.swift`
- Apple Health: Schritte, Gewicht, Körperfett lesen; Ernährung und Wiegungen schreiben; Vorrang eigener Werte; „Jetzt abgleichen“ (167–171): `Sources/HealthSync.swift`, `Sources/Views/HealthViews.swift`
- Einheiten kg/lb, cm/in, kcal/kJ (174): `Sources/Units.swift`
- Verschlüsselte Sicherung und Einlesen als Ersatz für Cloud-Abgleich (181 teils): `Sources/Backup.swift`, `Sources/Views/BackupViews.swift`
- Widgets einstellbar, Sperrbildschirm, Foto-Widget, Anleitung mit Vorschau (186, 187): `Widget/GainPlateWidget.swift`, `Shared/WidgetExtras.swift`
- Apple Watch: Tag, Liste, Schnellwert, Favorit mit Portion, Nochmal, Gewicht, Komplikationen (188–193 bis auf Sprache): `Watch/WatchViews.swift`, `WatchWidget/GainPlateWatchWidget.swift`, `Sources/WatchLink.swift`
- Abo verwalten in der App (196): Kern `Packages/PhotoCore/Sources/PhotoCore/Profile/CoreSettingsView.swift` (`manageSubscriptionsSheet`)
- Wunsch und Fehler per E-Mail, Tipps zurücksetzen (199 teils): `Sources/Views/HelpCenterView.swift`
- Siri und Kurzbefehle: `Sources/GainPlateShortcuts.swift`
- Wasser und Schritte von Hand (Yazio): `Sources/Everyday.swift`, `Sources/Views/EverydayViews.swift`
- Wochenplan mit Fragen zu Kochaufwand, Budget, Abwechslung; Einkaufsliste (Bulkr): `Sources/WeekPlan.swift`, `Sources/Views/WeekPlanView.swift` (`setup.*`)
- „Was passt heute noch?“ beim Abnehmen (Soll 4.6 Nr. 3): `Sources/Views/TodayNextStepCard.swift` (`all1.ideas.fits`)
- Rest fotografieren: `Sources/LeftoverPhoto.swift`
- Bericht fürs Arztgespräch: `Sources/DoctorReport.swift`
- Quellen und Methoden (Bulkr): `Sources/Views/AboutViews.swift`
- Namenswechsel vorbereitet: `Sources/L10n.swift` (`AppName`), `tools/anzeigename.py`

**Bewusst nicht gebaut (bleibt so, Entscheidung vom 30.11., `Sources/RouteMap.swift`):** Konto und Passwort (1, 197),
Cloud-Abgleich über einen Server (181c), eigener Trainings-Plan (203–211, Trainings-App), Rechenverfahren wählen (119, 125),
Refeeds als eigene Funktion (136, Ersatz: Pause, Halten, Ziele je Wochentag), nur Kalorien → Eiweiß „unbekannt“ (52),
Gemeinschaft und Newsletter (200, 201, bräuchten einen Server). Restaurant-Ketten wie bei MyFitnessPal und Cal AI
bräuchten eine fremde Datenquelle; Ersatz ist das Speisekarten-Foto (gebaut).

## Stand Nr. 37 iPad (3.12.2026, 18:27 UTC)
App-Seite fertig (GPReadable, Raster, Blätter, Ausrichtungen), Schalter TARGETED_DEVICE_FAMILY bleibt "1". Kern-Seiten vom Kern-Strang gebaut (vw10q6 647d5ac1, kommt über hebc7k). Vor dem Umschalten auf "1,2": iPad-Simulator im Foto-Lauf (Fragebogen, Bezahlseite, Heute) — braucht Geräte-Wahl in scripts/pick_simulator.sh und screenshots.yml (Übersicht-Strang), Fotos an Kern-Strang; App Store verlangt dann 13-Zoll-iPad-Bildschirmfotos.
