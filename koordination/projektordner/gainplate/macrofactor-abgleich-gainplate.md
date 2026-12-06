# MacroFactor gegen GainPlate: Funktionsabgleich

Stand 30.11.2026, geprüft am Code von GainPlate (lokaler Stand, letzter Eintrag „Haken bei Wiegungen erst, wenn sie weit genug auseinander liegen“) und am gemeinsamen Kern. Grundlage ist die Liste `macrofactor-funktionen-vollstaendig.md` (211 Zeilen). Gezählt wird streng: Wenn etwas nur zum Teil da ist, steht es unter „teilweise“, mit dem Grund daneben.

## Ergebnis

**202 Funktionen in der Ernährungs-App (Nr. 1–202), davon gebaut 56, teilweise 68, fehlt 78.**

- Ganz oder teilweise vorhanden: 124 von 202 (etwa 61 %). Vollständig gebaut: etwa 28 %.
- 3 der fehlenden Punkte sind mit Absicht weggelassen, weil GainPlate ohne Konto arbeitet: Anmeldung (1), E-Mail und Passwort (197), Cloud-Abgleich (181). Für 181 gibt es eine lokale Ersatzlösung.
- Fast alles, was fehlt, lässt sich **ohne Server auf dem iPhone bauen**. Nur diese Punkte brauchen einen Server oder die KI: 45, 47, 48, 49, 52 (zum Teil), 74, 75, 79 (zum Teil), 80, 188 (KI-Teil), 200, 201.
- Nr. 203–211 gehören zur getrennten Trainings-App von MacroFactor. Sie stehen unten mit „eigene App“ und sind in den Zahlen oben nicht enthalten.

### Nach Bereich

| Bereich | gebaut | teilweise | fehlt |
|---|---|---|---|
| Einrichtung | 5 | 6 | 6 |
| Übersicht | 8 | 4 | 5 |
| Erfassen | 9 | 12 | 12 |
| Bibliothek | 0 | 3 | 0 |
| Eigene Lebensmittel | 0 | 1 | 5 |
| Rezepte | 1 | 1 | 6 |
| Datenbank | 0 | 2 | 2 |
| Nährstoffe | 0 | 3 | 2 |
| Nährstoff-Entdecker | 0 | 3 | 2 |
| Tagesverlauf | 8 | 3 | 6 |
| Verbrauch & Trend | 5 | 1 | 5 |
| Ziele & Programm | 6 | 3 | 1 |
| Wochen-Check-in | 3 | 3 | 2 |
| Auswertungen | 3 | 3 | 1 |
| Gewohnheiten | 1 | 3 | 0 |
| Körper | 1 | 6 | 5 |
| Verbindungen | 1 | 2 | 3 |
| Einheiten & Sprache | 1 | 1 | 2 |
| Daten | 1 | 2 | 1 |
| Bedienung | 0 | 1 | 3 |
| Widgets | 1 | 1 | 0 |
| Apple Watch | 0 | 0 | 6 |
| Hinweise | 1 | 0 | 0 |
| Konto & Abo | 0 | 2 | 1 |
| Hilfe | 0 | 2 | 2 |
| Datenschutz | 1 | 0 | 0 |
| **Summe** | **56** | **68** | **78** |

### Stärken und größte Lücken

- **Gut abgedeckt:** Kopf von „Heute“ (Heute, Woche, Bilanz, gegessen/offen), Zeitleiste im Tagebuch, Tag als Summe, Fastentag und unvollständiger Tag, Energieverbrauch, Gewichtstrend, Energiebilanz, drei Programmstile mit Zielen je Wochentag, Wochen-Abgleich, Strichcode, Suche, Foto und Text mit KI, Export, Sperrbildschirm-Widgets.
- **Größte Lücken:** Mikronährstoffe werden nicht gespeichert (eine Mahlzeit kennt nur kcal, Eiweiß, Kohlenhydrate und Fett), deshalb fehlt der ganze Nährstoff-Entdecker. Außerdem fehlen: Teller zum Sammeln, Kopieren und Einfügen, Einträge für künftige Tage, eigene Lebensmittel als feste Einträge, Rezepte bearbeiten und nach gekochtem Gewicht rechnen, Gewicht ändern und löschen, Körperfett, Apple-Health-Abgleich über das Gewicht hinaus, Apple Watch, iPad sowie Pfund und Zoll.

## Tabelle

Status: gebaut, teilweise, fehlt. Spalte „Lücke / lokale Lösung“: „ja“ heißt, es lässt sich auf dem iPhone ohne Konto und ohne Server bauen.

| Nr | Funktion (kurz) | GainPlate | Beleg (Datei) | Lücke / lokale Lösung |
|---|---|---|---|---|
| 1 | Anmeldung (Apple/Google/E-Mail) | fehlt | – | bewusst kein Konto (Vorteil); nur mit Server, nicht geplant |
| 2 | Apple Health beim Start verbinden, 30 Tage übernehmen | fehlt | ProgressScreen.swift (Health nur im Gewichts-Blatt) | ja: HealthKit-Lesen im Fragebogen, Gewichte der letzten 30 Tage übernehmen |
| 3 | Grunddaten (Geschlecht, Geburt, Größe, Gewicht) | gebaut | Recipe.swift (Fragebogen) | – |
| 4 | Körperfett mit Vergleichsbildern schätzen | fehlt | – | ja: eigene Zeichnungen je Körperfett-Stufe, Wert lokal speichern |
| 5 | Trainingshäufigkeit pro Woche | gebaut | Recipe.swift (q.training) | – |
| 6 | Alltagsaktivität nach Schritten | teilweise | Recipe.swift (q.activity) | Stufen beschrieben, nicht nach Schrittzahl; ja: Schrittbereiche in die Antworten schreiben |
| 7 | Erfahrung Ausdauer/Kraft abfragen | fehlt | – | ja: eine Frage mehr im Fragebogen |
| 8 | Start-Verbrauch per Formel, eigener Wert möglich | gebaut | Plan.swift (Mifflin-St-Jeor), ProfileScreen.swift (kcal-Regler) | – |
| 9 | Ernährungsgrundlagen als Lernschritte | teilweise | AboutViews.swift (Quellen und Methoden) | nicht im Fragebogen; ja: 2–3 kurze Lernseiten |
| 10 | Ziel + Zielgewicht + Tempo-Schieberegler | teilweise | Recipe.swift (q.goal, q.target), Plan.swift | nur Zunehmen (gewollt); Tempo wird berechnet, kein Regler; ja: Tempo-Regler mit empfohlenem Bereich |
| 11 | Ernährungsform (ausgewogen, low carb, keto …) | teilweise | ProgramScreen.swift (Verhältnis KH zu Fett) | nur als Schieberegler im Programm, keine Vorlagen; ja: Vorlagen-Knöpfe |
| 12 | Kalorien-Untergrenze wählen | fehlt | – | für Zunehmen kaum nötig; ja: Untergrenze im Programm |
| 13 | Trainingsart (Kraft/Ausdauer) für Makros | fehlt | – | ja: Frage + Eiweiß-Vorschlag danach |
| 14 | Kalorien über die Woche verschieben | teilweise | Program.swift (Ziele je Wochentag, Trainingstag-Zuschlag) | Zuschlag ja, aber kein Verschieben bei gleicher Wochensumme; ja |
| 15 | Eiweiß-Vorliebe (niedrig bis sehr hoch) | teilweise | ProgramScreen.swift (Eiweiß g/kg) | nur im kooperativen/manuellen Programm, nicht im Fragebogen; ja |
| 16 | Frühere Gewichte/Ernährung nachtragen | gebaut | InsightDetailView.swift (Vergangenes Gewicht), DiaryParts.swift (Tag als Summe) | – |
| 17 | Kostenlose Probezeit 7 Tage | gebaut | APP.md (Jahresabo 7 Tage gratis), PaywallView | – |
| 18 | Startseite mit Bereichen (Auswertungen, Gewohnheiten …) | teilweise | TodayView.swift, TodayDashboard.swift | Heute hat Kopf, Tag, Oft gegessen, Wochenplan, Gewohnheiten; Auswertungen liegen getrennt unter Fortschritt |
| 19 | Kopf-Karte Woche (Tag/Woche wählbar) | gebaut | TodayHeaderCard.swift (Seite Woche) | – |
| 20 | Kopf-Karte Energiebilanz (Ziel oder Verbrauch) | gebaut | TodayHeaderCard.swift (Seite Bilanz), InsightDetailView.swift | – |
| 21 | Kopf-Karte Heute (groß, kcal + Makros) | gebaut | TodayHeaderCard.swift | – |
| 22 | Umschalten gegessen ↔ verbleibend | gebaut | TodayHeaderCard.swift (dash.mode) | – |
| 23 | Kopf-Karten sortieren/ausblenden/abschalten | teilweise | TodayCustomizeSheet.swift | ausblenden und ganzen Kopf abschalten ja; Seiten umsortieren nein |
| 24 | Kacheln ein-/ausblenden und sortieren | teilweise | TodayCustomizeSheet.swift | Teile von Heute ja; Einblick-Kacheln unter Fortschritt fest |
| 25 | Bereiche untereinander sortieren | gebaut | TodayCustomizeSheet.swift (onMove) | – |
| 26 | Details je Kachel, Kachel wegwischen | fehlt | – | ja |
| 27 | Startseite zurücksetzen | gebaut | TodayCustomizeSheet.swift (layout.reset) | – |
| 28 | „Alle anzeigen“-Unterseite je Bereich | fehlt | – | ja (erst sinnvoll mit mehr Kacheln) |
| 29 | Beliebige Nährstoffe/Maße anheften | fehlt | – | Mikronährstoffe werden nicht gespeichert (siehe 89); ja, danach |
| 30 | Je Nährstoff-Kachel % / gegessen / verbleibend | teilweise | TodayHeaderCard.swift | nur ein Schalter für alle, kein %-Modus |
| 31 | Wochen-Durchschnitte | gebaut | PeriodCard.swift (7/30 Tage), InsightsSection.swift | – |
| 32 | Überschreitungen sichtbar machen | gebaut | DiaryParts.swift (Keine negativen Restzahlen) | – |
| 33 | Alkohol erfassen, abschaltbar | fehlt | – | ja: Feld Alkohol (7 kcal/g) im Schnell-Eintrag |
| 34 | Profilname/Monogramm | fehlt | – | ja (unwichtig) |
| 35 | Suche über Verlauf, eigene, allgemeine, Marken | teilweise | QuickAddView.swift (Suchen), FoodDatabase.swift | Verlauf + Open Food Facts; keine geprüften allgemeinen Lebensmittel, eigene Gerichte nicht in der Suche |
| 36 | Eigene Treffer oben | gebaut | QuickAddView.swift (Aus deinem Verlauf) | – |
| 37 | „Zuletzt“ vor dem Tippen | gebaut | QuickAddView.swift (Zuletzt eingetragen) | – |
| 38 | Vorschläge nach Uhrzeit, löschbar | fehlt | – | ja: Verlauf nach Stunde gewichten (FrequentMeals erweitern) |
| 39 | Mehrfach-„+“ aus Trefferliste | gebaut | QuickAddView.swift (QuickPlusButton) | – |
| 40 | Strichcode scannen, Menge/Einheit anpassen | gebaut | FoodLookupSection.swift, QuickAddView.swift (Scannen) | – |
| 41 | Nährwerttabelle auslesen, Wechsel bei unbekanntem Code | teilweise | NutritionLabel.swift (auf dem iPhone) | liest nur je 100 g, Wechsel von Hand; ja: automatisch auf Etikett springen |
| 42 | Etikett-Leser viele Länder/Formate | teilweise | NutritionLabel.swift | nur einfache Tabelle je 100 g; ja: Apple-Texterkennung erweitern (je Portion, EN/FR) |
| 43 | Taschenlampe im Scanner | fehlt | – | ja: Licht-Knopf (AVCaptureDevice torch) |
| 44 | Foto vom Essen, KI erkennt Bestandteile | gebaut | Kern ScanFlow, MealResultView.swift | – |
| 45 | Mehrere Fotos + Text kombinieren | teilweise | ScanFlow (Beschreibung zum Foto) | ein Foto + Text; Kern kann 4 Fotos, GainPlate nutzt 1; nur mit Server |
| 46 | Foto aus Mediathek | gebaut | Kern CaptureView.swift (PhotosPicker) | – |
| 47 | Anweisungen an die KI | teilweise | ScanFlow (Beschreibung), MealResultView.swift (Ergänzen, Fett-/Portionsfrage) | kein Hervorheben/Ausschließen im Bild; nur mit Server |
| 48 | Speisekarte fotografieren | fehlt | – | nur mit Server (neuer Prompt) |
| 49 | Mehrere Markenprodukte auf einem Foto | fehlt | – | nur mit Server |
| 50 | Ergebnis als bearbeitbare Einzelzutaten | teilweise | MealResultView.swift (Erkannt, Antippen zum Abwählen) | Zutaten abwählbar, Mengen nicht änderbar, gespeichert als ein Eintrag; ja (Teil lokal) |
| 51 | Mahlzeit in Worten/Diktat | gebaut | TextEntrySection.swift (Beschreiben statt fotografieren; Diktat über Tastatur) | – |
| 52 | Nur Kalorien bekannt → passender Eintrag | teilweise | QuickAddView.swift (Schnell: nur kcal Pflicht) | Makros werden nicht ergänzt; nur mit Server (oder lokal: Durchschnitts-Verteilung) |
| 53 | Schnell-Eintrag kcal/E/F/KH/Alkohol | teilweise | QuickAddView.swift (LogQuickTab) | ohne Alkohol; ja |
| 54 | Nach Makros erfassen (App rechnet Menge) | fehlt | – | ja: im Mengen-Blatt Ziel-Eiweiß eingeben → Gramm rechnen |
| 55 | Ganzen Tag pauschal setzen | gebaut | DiaryParts.swift (Tag als Summe) | – |
| 56 | Teller: sammeln, prüfen, dann eintragen | fehlt | QuickAddView.swift trägt sofort ein | ja: Sammel-Liste im Eintragen-Blatt |
| 57 | Teller-/Tagesansicht, alle Nährstoffe des Tellers | fehlt | – | ja (mit 56) |
| 58 | Rezept auf Teller aufklappen, Zutaten ändern | fehlt | – | ja |
| 59 | Rezept in Zutaten zerlegen | fehlt | – | ja |
| 60 | Eintrag auf anderen Tag/Uhrzeit legen | gebaut | QuickAddView.swift (Uhrzeit), DiaryParts.swift (Verschieben) | – |
| 61 | Kopfleiste beim Erfassen passt sich an | teilweise | QuickAddView.swift (Zähler x / y kcal) | nur kcal des Tages, nicht wählbar |
| 62 | Zwei Lieblings-Einheiten anheften | fehlt | – | ja |
| 63 | Kachel-Dichte und Inhalte wählbar | fehlt | – | ja |
| 64 | Hervorgehobenes Element je Kachel | fehlt | – | ja |
| 65 | Erfass-Stil schnell / mit Überblick | teilweise | QuickAddView.swift (bleibt offen, Hinweis „Eingetragen“) | nur ein fester Stil; ja |
| 66 | Mehrere Einheiten je Produkt | teilweise | FoodLookupSection.swift (g/ml, Portion, 2 Portionen) | keine Haushaltsmaße (EL, Tasse); ja |
| 67 | Erfassen aus Widget, App-Symbol, Leiste, „+“, Stunde | teilweise | TodayQuickEntryBar.swift, DiaryParts.swift (+ je Stunde), GainPlateShortcuts.swift (Siri) | kein Langdruck aufs App-Symbol, Widget ohne Eintrag-Knopf; ja |
| 68 | Bibliothek durchsuch- und sortierbar | teilweise | QuickAddView.swift (Bibliothek: Gerichte, Lebensmittel, Favoriten) | nicht durchsuchbar/sortierbar, kein Teilen; ja |
| 69 | Favorit mit Portion, mehrfach mit anderen Mengen | teilweise | Favorites.swift | gemerkte Portion ja; je Name nur ein Favorit |
| 70 | Favoriten-Leiste in der Suche, sortierbar | teilweise | FrequentMealsRow.swift (auf Heute) | Leiste auf Heute, nicht in der Suche, nicht sortierbar; ja |
| 71 | Eigenes Lebensmittel anlegen/ändern/duplizieren/löschen | teilweise | QuickAddView.swift (Schnell, nicht gespeichert), OwnDishViews.swift | kein gespeichertes eigenes Lebensmittel; ja |
| 72 | Datenbank-Eintrag als eigene Kopie ändern | fehlt | – | ja |
| 73 | Eigenes Lebensmittel per KI aus 2 Fotos | fehlt | – | lokale Ersatzlösung: Etikett lesen (schon da) + Name von Hand → als eigenes Lebensmittel speichern |
| 74 | Etiketten an offene Datenbank geben | fehlt | – | nur mit Server (Open-Food-Facts-Konto) |
| 75 | Produkte/Korrekturen an Datenbank melden | fehlt | – | nur mit Server; lokal: Link zur Open-Food-Facts-Seite des Produkts |
| 76 | Lebensmittel/Rezepte mit anderen teilen | fehlt | – | lokale Ersatzlösung: als Datei über das Teilen-Menü senden und importieren |
| 77 | Rezept anlegen, ändern, duplizieren, verschachteln | teilweise | OwnDishViews.swift, OwnDish.swift | anlegen und löschen ja; ändern, duplizieren, Rezept im Rezept nein; ja |
| 78 | Gekochtes Gesamtgewicht, Portion danach | fehlt | OwnDish.swift (nur Anzahl Portionen) | ja |
| 79 | Rezept aus Internet-Link | fehlt | – | teilweise lokal (Standardformat schema.org ohne KI), sonst Server |
| 80 | Rezept per KI aus Foto/Text | fehlt | – | nur mit Server |
| 81 | Rezept aus eingetragenen Lebensmitteln | fehlt | – | ja |
| 82 | Symbol und Quell-Link je Rezept | fehlt | – | ja |
| 83 | Schritte und Zutaten umsortieren | fehlt | – | ja (eigene Gerichte haben keine Schritte) |
| 84 | Werte je ganzes Rezept / je Portion | gebaut | OwnDishViews.swift (Ganzes Gericht / Eine Portion) | – |
| 85 | Geprüfte Datenbank 1,36 Mio. | teilweise | FoodDatabase.swift (Open Food Facts) | offene, ungeprüfte Datenbank, nur online |
| 86 | Allgemeine Lebensmittel mit vollen Mikros | fehlt | – | lokale Ersatzlösung: Grundlebensmittel aus BLS/USDA als Liste in die App packen |
| 87 | Regionale Abdeckung | teilweise | FoodDatabase.swift (Land als Filter) | hängt an Open Food Facts |
| 88 | Food-Icons | fehlt | – | ja |
| 89 | Rund 60 Nährstoffe erfasst | teilweise | FoodNutrients.swift, FoodLookupSection.swift (nutr.*) | rund 35 Werte werden beim Produkt gezeigt, aber nicht gespeichert und nicht aufsummiert (Meal kennt nur kcal/E/KH/F); ja |
| 90 | Netto-KH, Alkohol/Zuckeralkohole getrennt | teilweise | FoodNutrients.swift (Polyole) | nur Anzeige beim Produkt; ja |
| 91 | Unter-/Ziel-/Obergrenze je Nährstoff | fehlt | – | ja (DGE-Referenzwerte) |
| 92 | Eigene Zielwerte je Nährstoff | teilweise | ProgramScreen.swift | nur kcal, Eiweiß, KH, Fett |
| 93 | Verlauf früherer Ziele | fehlt | – | ja (Program kennt schon „seit“) |
| 94 | Verlauf je Nährstoff gegen Ziel, zoombar | teilweise | InsightDetailView.swift (Zielbereich) | nur 4 Hauptwerte, nicht zoom-/verschiebbar |
| 95 | Top-Quellen eines Nährstoffs | fehlt | – | ja |
| 96 | Zeitpunkte im Tag (Verteilung) | teilweise | DiaryParts.swift (Summen je Stunde) | nur kcal + Eiweiß je Stunde im Tagebuch, keine eigene Auswertung |
| 97 | Vollständigkeits-Wert | fehlt | – | ja |
| 98 | Mikro-/Makro-Details eines Tages aus Protokoll | teilweise | DiaryView.swift (Tageskopf mit Makros) | Makros ja, Mikros nein |
| 99 | Zeitleiste nach Stunden | gebaut | DiaryParts.swift, DiaryView.swift (Zeitleiste) | – |
| 100 | Stundenbereich, leere Stunden | gebaut | DiaryParts.swift (Von/Bis) | – |
| 101 | Links-/Rechtshänder | fehlt | – | ja |
| 102 | „+“ neben der Stunde | gebaut | DiaryParts.swift (diary.addAt) | – |
| 103 | Genaue Uhrzeit oder nur Stunde | gebaut | DiaryParts.swift (Uhrzeit zeigen) | – |
| 104 | Wochen-Leiste oben, einstellbar | teilweise | DiaryParts.swift (Tagesleiste) | immer sichtbar, nicht einstellbar |
| 105 | Einträge in andere Stunde verschieben | gebaut | DiaryParts.swift (Verschieben, Zu gestern) | – |
| 106 | Kachel-Gestaltung mit Live-Vorschau | fehlt | – | ja |
| 107 | Details je Lebensmittel ein-/ausblenden | fehlt | – | ja |
| 108 | Menge ändern, Werte ansehen, löschen | teilweise | DiaryView.swift (Bearbeiten: Werte, Zeit, Löschen) | Zahlen änderbar, aber keine Menge/Portion, die alles mitrechnet |
| 109 | Kopieren (Eintrag, Stunde, Tag, Mehrfach) | teilweise | DiaryView.swift (Noch einmal eintragen) | nur ein Eintrag, nur auf „jetzt“; ja |
| 110 | Einfügen auf Datum/mehrere Tage | fehlt | – | ja |
| 111 | Vergangene Tage ansehen/nachtragen, wischen | gebaut | DiaryView.swift, TodayView.swift (Tag wechseln) | – |
| 112 | Künftige Tage vorab eintragen | fehlt | DiaryParts.swift (Datum nur bis heute) | ja (Wochenplan zeigt schon Gerichte vorab) |
| 113 | Tagesnotiz | fehlt | – | ja |
| 114 | Fastentag markieren | gebaut | DiaryParts.swift (Fastentag) | – |
| 115 | Tag als unvollständig markieren | gebaut | YesterdayCheckCard.swift, DayCompleteness.swift | – |
| 116 | Mitlaufende Verbrauchs-Schätzung | gebaut | Expenditure.swift | als Spanne, aus 4 Wochen |
| 117 | Verbrauchs-Diagramm | gebaut | InsightDetailView.swift | – |
| 118 | Geglätteter Gewichtstrend | gebaut | WeeklyCheck.swift (WeightTrend.smooth), ProgressScreen.swift | – |
| 119 | Neuer Trend mit wählbarer Basis | fehlt | – | ja |
| 120 | Veränderung kg/Woche | gebaut | InsightDetailView.swift (Veränderung), WeeklyCheck.swift | – |
| 121 | Schritte berücksichtigen | fehlt | – | ja (HealthKit-Schritte) |
| 122 | Ziel vorausdenken | fehlt | – | ja |
| 123 | Start-Schätzung/Startdatum von Hand | fehlt | – | ja |
| 124 | Verbrauch fest statt mitlaufend | teilweise | Program.swift (Manuell: nichts wird geändert) | nur über Programmstil |
| 125 | Version des Rechenverfahrens | fehlt | – | ja (unwichtig) |
| 126 | Keine Strafe für Lücken/Überschreiten | gebaut | DayCompleteness.swift, WeeklyCheck.swift | – |
| 127 | Drei Programm-Arten | gebaut | Program.swift, ProgramScreen.swift (Geführt/Kooperativ/Manuell) | – |
| 128 | Programm-Art wechseln ohne Datenverlust | gebaut | Program.swift (setStyle) | – |
| 129 | Wochen-Kalorienbudget | fehlt | – | ja |
| 130 | Makro-Ziele je Wochentag | gebaut | ProgramScreen.swift (Je Wochentag) | – |
| 131 | Ziel ändern, Tempo fein, frühere Ziele | teilweise | ProfileScreen.swift (Plan neu erstellen) | Zielgewicht/Tempo nur über neuen Fragebogen, keine Ziel-Historie; ja |
| 132 | Tempo-Empfehlung überstimmbar | teilweise | ProfileScreen.swift (kcal-Regler) | kcal frei, Tempo selbst nicht; ja |
| 133 | Makro-Programm erstellen/bearbeiten | gebaut | ProgramScreen.swift | – |
| 134 | Voraussichtliches Zieldatum | gebaut | PlanRevealView.swift, ProgressScreen.swift (road.eta) | – |
| 135 | Zielfortschritt (Wasserfall je Woche) | teilweise | InsightDetailView.swift (Zielfortschritt), Kern RoadmapView | Prozent + Etappen, kein Wochen-Diagramm |
| 136 | Refeeds/Carb-Cycling über Ziele | gebaut | Program.swift (Ziele je Wochentag, Trainingstage) | – |
| 137 | Wöchentlicher Vorschlag, annehmen/ablehnen | gebaut | WeeklyCheck.swift, ProgressScreen.swift | – |
| 138 | Countdown, früher, Wochentag ändern | teilweise | WeeklyCheckProgress.swift (Zähler) | Countdown ja; Wochentag/früher nein |
| 139 | Baustein Lücken | gebaut | WeeklyCheck.swift (weekly.gaps, unvollständige Tage) | – |
| 140 | Baustein Wiegen | teilweise | WeeklyCheck.swift (weekly.scale) | zeigt Waage, kein direktes Eintragen im Abgleich |
| 141 | Baustein Fasten (leere Tage klären) | teilweise | YesterdayCheckCard.swift, DiaryParts.swift (Fastentag) | nur für gestern bzw. von Hand, nicht im Abgleich |
| 142 | Baustein Pause | fehlt | – | ja |
| 143 | Baustein Programm-Update | gebaut | ProgressScreen.swift (Übernehmen) | – |
| 144 | Bausteine abschalten, Schnell-Check-in | fehlt | – | ja |
| 145 | Zeiträume 3/7/14/30/90+ Tage | gebaut | Insights.swift (1W, 1M, 3M, 6M, 1J, Alle) | – |
| 146 | Zusammenfassung Tag/Woche/Monat | teilweise | PeriodCard.swift (7/30 Tage) | keine Gruppierung nach Woche/Monat |
| 147 | Vollbild, Zoom, Werte per Tippen | teilweise | InsightDetailView.swift (Detailseite, Durchschnitt) | kein Zoom, kein Antippen einzelner Werte; ja |
| 148 | Energiebilanz beliebige Zeiträume | gebaut | InsightDetailView.swift | – |
| 149 | Wochen-/Monats-/Langzeit-Schnitte | gebaut | Insights.swift, PeriodCard.swift | – |
| 150 | Ernährungsdaten-Verwaltung (Tabelle) | teilweise | DiaryParts.swift (Tag als Summe, Fasten, unvollständig) | keine Tabelle aller Tage |
| 151 | Jahresrückblick | fehlt | – | ja: lokal aus Tagebuch rechnen |
| 152 | Gewohnheits-Kalender, Tag antippen | teilweise | HabitsCard.swift (30 Tage Wiegen/Tagebuch) | Antippen zum Nachtragen fehlt |
| 153 | Serien je Bereich, Jahresansicht | teilweise | Kern Gamification, ProgressScreen.swift (Serie, beste Serie) | nur Tagebuch-Serie, keine Jahresansicht |
| 154 | Kacheln Waage/Ernährung mit Woche | gebaut | HabitsCard.swift (x/7 diese Woche) | – |
| 155 | Mini-Spiel als Belohnung | teilweise | Achievements.swift (Abzeichen) | Abzeichen statt Spiel |
| 156 | Gewicht eintragen, ändern, löschen | teilweise | ProgressScreen.swift (WeightEntrySheet) | nur eintragen; ändern/löschen fehlt; ja (wichtig) |
| 157 | Körperfett eintragen, Vergleichsbild | fehlt | – | ja |
| 158 | 24 Umfangsmaße | teilweise | MeasuresCard.swift | 4 Maße (Arm, Brust, Taille, Oberschenkel) |
| 159 | Verfolgte Maße/Fotos wählen | fehlt | – | ja |
| 160 | Verlauf je Maß | teilweise | MeasuresCard.swift (seit erster Messung) | nur Differenz, kein Diagramm |
| 161 | Ganzkörper-Seite je Tag | fehlt | – | ja |
| 162 | Maße zweier Tage vergleichen | teilweise | MeasuresCard.swift (erste ↔ letzte) | Tage nicht wählbar |
| 163 | Fortschrittsfotos aus drei Winkeln, Galerie | teilweise | ProgressPhotosCard.swift, ProgressPhotos.swift | ein Winkel, aus Mediathek; ja |
| 164 | Vorher-nachher-Bild erstellen und teilen | teilweise | ProgressPhotosCard.swift (erstes/neuestes nebeneinander) | kein Bild erzeugen/teilen; ja |
| 165 | Tipps für Fotos/Messungen | gebaut | MeasuresCard.swift, ProgressPhotosCard.swift, ProgressScreen.swift (Hinweise) | – |
| 166 | Periode tageweise eintragen | fehlt | – | ja (lokal; heikle Gesundheitsdaten, nur auf dem iPhone) |
| 167 | Schrittzahl anzeigen | fehlt | – | ja (HealthKit) |
| 168 | Apple Health beidseitig, Ernährung einlesen | teilweise | PhotoCoreHealth HealthReader, ProgressScreen.swift | nur Gewicht lesen auf Tipp; nichts schreiben; ja |
| 169 | Datenquelle je Datenart wählen | fehlt | – | ja |
| 170 | Vorrang eigene Eingabe vor Import | fehlt | – | ja (erst mit Import nötig) |
| 171 | Abgleich von Hand anstoßen | teilweise | ProgressScreen.swift (Aus Apple Health übernehmen) | nur Gewicht |
| 172 | Uhr-Verbrauch bewusst nicht nutzen | gebaut | Expenditure.swift (nur Waage + Tagebuch) | – |
| 173 | Austausch mit Trainings-App | fehlt | – | setzt eigene Trainings-App voraus; über Apple Health lokal möglich |
| 174 | Metrisch oder imperial | fehlt | – | ja |
| 175 | Mehrere Sprachen | teilweise | Resources/de.lproj, en.lproj | Deutsch + Englisch |
| 176 | Hell/Dunkel | gebaut | Kern Theme.swift (dunkel) | – |
| 177 | iPad/Mac, Querformat | fehlt | project.yml (TARGETED_DEVICE_FAMILY 1) | ja |
| 178 | Export schnell (eine Tabelle, Zeitraum) | teilweise | Export.swift (Tagessummen, Zeitraum) | ohne Trend, Verbrauch, Ziele |
| 179 | Export genau (Tabellen je Datenart) | teilweise | Export.swift (jede Mahlzeit) | keine eigenen Tabellen für Maße, Fotos, Ziele |
| 180 | Konto und alle Daten löschen | gebaut | ProfileScreen.swift (Alle Daten löschen) | ohne Konto: Daten auf dem iPhone löschen |
| 181 | Synchronisieren über Geräte | fehlt | – | bewusst kein Server; lokale Ersatzlösung: Sicherung als Datei oder privates iCloud des Nutzers |
| 182 | Werkzeugleiste mit Stilen | teilweise | TodayQuickEntryBar.swift (Suche + Strichcode) | ein fester Stil |
| 183 | Kürzel-Blatt 1–14 Aktionen | fehlt | – | ja |
| 184 | Leiste blendet beim Scrollen aus | fehlt | – | ja |
| 185 | Langdruck aufs App-Symbol | fehlt | – | ja (UIApplicationShortcutItems) |
| 186 | Home-Widgets, einstellbar | teilweise | Widget/GainPlateWidget.swift (systemSmall) | ein kleines Widget, nicht einstellbar |
| 187 | Sperrbildschirm-Widgets | gebaut | Widget/GainPlateWidget.swift (rechteckig, rund, Zeile) | – |
| 188 | Essen auf der Uhr erfassen | fehlt | – | ja ohne KI (Favoriten, Zahlen); KI per Sprache nur mit Server |
| 189 | Favoriten/Rezepte auf der Uhr | fehlt | – | ja |
| 190 | Portion ändern, kopieren auf der Uhr | fehlt | – | ja |
| 191 | Tagesverlauf auf der Uhr | fehlt | – | ja |
| 192 | Komplikationen | fehlt | – | ja (aus Widget ableitbar) |
| 193 | Gewicht auf der Uhr | fehlt | – | ja |
| 194 | Check-in-Hinweis in der App | gebaut | ProgressScreen.swift (Zähler), Kern Reminders (Essen/Wiegen) | GainPlate hat zusätzlich Erinnerungen |
| 195 | Abo monatlich/halbjährlich/jährlich, Paket | teilweise | APP.md (monatlich, jährlich) | kein Halbjahr, kein Paket |
| 196 | Abo verwalten, Erstattung | teilweise | – | über die Abo-Seite von Apple, kein Knopf in der App; ja (manageSubscriptionsSheet) |
| 197 | E-Mail/Passwort ändern, abmelden | fehlt | – | entfällt ohne Konto |
| 198 | Wissensdatenbank | teilweise | AboutViews.swift (Quellen und Methoden), InsightDetailView.swift (Erklärungen) | kurz, keine Artikel-Sammlung; ja |
| 199 | E-Mail-Hilfe, Fehler, Wünsche, Roadmap | teilweise | Kern CoreSettingsView (Support-Link) | nur Support-Link |
| 200 | Gemeinschaft | fehlt | – | nur mit Server / externe Gruppe |
| 201 | Newsletter, Fachartikel | fehlt | – | nur mit Server / Webseite |
| 202 | Werbefrei, keine Datenweitergabe | gebaut | APP.md (Datenblatt), PrivacyInfo.xcprivacy | – |

### Trainings-App (getrennte App bei MacroFactor, nicht mitgezählt)

| Nr | Funktion (kurz) | GainPlate | Hinweis |
|---|---|---|---|
| 203 | Persönliches Kraft-Programm, automatische Steigerung | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |
| 204 | Programme selbst bauen, Splits, Periodisierung | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |
| 205 | Sätze erfassen (Pausen, Drop-Sets, RIR …) | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |
| 206 | Pausen-Timer, Live-Aktivität | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |
| 207 | Über 900 Übungen mit Videos | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |
| 208 | Studio-Profile, Scheibenrechner, Geräte per KI | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |
| 209 | Auswertungen je Muskel, Bestleistungen | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |
| 210 | Programme teilen/importieren | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |
| 211 | Ausdauer, Apple Health, Watch | eigene App | GainPlate erfasst nur Trainingstage (Kalorien-Zuschlag), kein Training |

## Was GainPlate zusätzlich hat (bei MacroFactor nicht vorhanden)

- **Ehrliche Spanne statt Scheinwert:** Jede KI-Schätzung zeigt eine Spanne für kcal und Eiweiß und eine Sicherheitsstufe. Die Spanne bleibt im Tagebuch, auf „Heute“, im Export und im Widget sichtbar, bis man die Zahl bestätigt (Models.swift, MealResultView.swift).
- **Höchstens eine Rückfrage je Teller:** Portion klein/mittel/groß und „War Öl, Butter oder Soße dabei?“. Danach wird die Spanne enger. Dazu „Etwas stimmt nicht? Ergänzen und neu schätzen“ (MealResultView.swift).
- **Herkunft je Wert:** Foto, Text, Packung, Etikett, feste Liste, eigener Wert, eigenes Gericht, von dir bestätigt. Das steht überall gleich da (Models.swift).
- **Hilfe bei wenig Appetit:** Frage im Fragebogen. Auf „Heute“ steht eine kleine Idee, wie man die offenen kcal füllt, mit Vorrang für Getränke. Dazu „Teller aufwerten“ mit festen Extras (TodayNextStepCard.swift, MealResultView.swift).
- **Wochenplan mit Rezepten und Einkaufsliste:** Rund 48 Gerichte mit Mengen und Zubereitung. Die Portionen werden auf das Tagesziel umgerechnet. Filter nach Zeit, Budget und Zutaten, Einkaufsliste nach Ladenbereichen zum Abhaken und Teilen (WeekPlan.swift, WeekPlanView.swift, RecipeViews.swift). MacroFactor hat „echte Essensplanung“ erst in Prüfung.
- **„Das esse ich nicht“:** Ausschlüsse (Fleisch, Fisch, Milch, Gluten, Nüsse, Eier) gelten für alle Vorschläge (FoodExclusion.swift).
- **Schutz bei Essstörungen:** Frage beim Start und Hinweis bei sehr niedrigem BMI. Im Schutzfall gibt es keine Essens-Ideen, keine Restkalorien und keine Ziel-Vorschläge, dazu ruhigere Erinnerungen und Hilfe-Adressen. Ab 18 Jahren (Protection.swift).
- **Kein Konto, Daten nur auf dem iPhone.** Ein offenes Datenblatt zeigt, was das Gerät verlässt, und ein Test prüft es. Tagebuch, Plan, Einkauf und Export sind gratis (APP.md, DataSheetTests.swift).
- **Erinnerungen** an Mittag- und Abendessen und ans wöchentliche Wiegen. Bei MacroFactor ist eine Wiege-Erinnerung erst in Prüfung.
- **Siri und Kurzbefehle**: „Mahlzeit fotografieren“, „Heute“ (GainPlateShortcuts.swift). Bei MacroFactor erst angekündigt.
- **Nährwert-Etikett auf dem iPhone lesen**, ohne Senden. Bei MacroFactor läuft das über den Server.
- **Abzeichen und Weg zum Ziel in Etappen** (Kern Gamification, RoadmapView).
- **„Zu gestern verschieben“** für Essen nach Mitternacht und die tägliche Frage „War gestern vollständig eingetragen?“.
- **Quellen und Methoden:** Für jede Zahl steht, woher sie kommt und wie sie gerechnet wird (AboutViews.swift).
