# Soll-Tabelle: Restlos

Stand 2026-11-30 · erzeugt aus `daten/Restlos.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Kühlschrank fotografieren, Reste verkochen, weniger wegwerfen und Geld sparen

Seit November 2026 gibt es unser Konzept auf Deutsch und gut gemacht: Foodoholic (Kühlschrank per Foto, Zutaten mit Mengen, Rezepte, Einkaufsliste, Wochenplan). Daneben stehen zwei Lager, die nicht zusammenfinden: Rezept-Apps (SuperCook, Zu gut für die Tonne, Restegourmet) und Vorrats-Apps (FoodShiner). Keine schätzt die Haltbarkeit aus dem Foto. Verglichen wird mit dem direkten Gegner (Foodoholic), dem weltweiten Maßstab für „Rezepte aus dem, was da ist“ (SuperCook), der kostenlosen App des Bundesministeriums (Zu gut für die Tonne), der bestbewerteten Vorrats-App (FoodShiner) und der verbreiteten deutschen Reste-App (Restegourmet). Unser Platz ist „Reste-Retter“ mit Euro-Bilanz, nicht Koch-App.

**Unser Preis:** Monat 5,99 €, Jahr 26,99 €, 7 Tage kostenlos (laut Preisliste; im Steckbrief steht noch der ältere Vorschlag 2,99 € und 14,99 €) · **Geprüfte Punktzahl:** 47,0 von 100 (unabhängiger Prüfer, 28.11.); gilt nach Messlatte 3.0 als nicht neu bewertet, noch nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Foodoholic | Deutschland | 4,8 Sterne (1.337 DE), geschrieben 4,0 | Monat 6,99–9,99 €, Jahr 39,99–59,99 € | Direkter Gegner: Kühlschrank per Foto, deutsch |
| SuperCook | international | 4,8 Sterne (21.907 USA) | gratis | Maßstab „nur was ich jetzt kochen kann“ |
| Zu gut für die Tonne | Deutschland | 4,5 Sterne (1.834 DE), geschrieben 3,0 | gratis (Bundesministerium) | Bekannteste deutsche Reste-App, Haltbarkeitstipps |
| FoodShiner | Deutschland / Europa | 4,7 Sterne (1.005 DE), geschrieben 4,9 | nur Trinkgeld 0,99–22,99 € | Bester Vorrat mit Erinnerung |
| Restegourmet | Deutschland | 4,6 Sterne (467 DE), geschrieben 3,6 | 0,99–2,99 € im Monat, 5,99–17,99 € im Jahr; sonst Werbung | Verbreitete deutsche Reste-App |

## Design und Optik

| Unterkategorie | Merkmal | Foodoholic | SuperCook | Zu gut für die Tonne | FoodShiner | Restegourmet | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhig, ein Gedanke je Bildschirm | ●●● dunkles Grün, große Fotos | k. A. | k. A. | ● Finden im Vorrat beklagt (US) | ● Weg schwer zu finden | Ruhig und klar, große Zahl oben | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Erscheinungsbild | Echte Essensfotos an den Rezepten | ●●● eigene Fotos | k. A. | ● „Bilder fehlen!“ | – keine Rezepte | ●● KI-Bild | Später ein Bild je Rezept, nie ein erfundenes ohne Kennzeichnung | **Geplant** | Bisher nur Zeichen statt Bild |
| Erscheinungsbild | Eigenes Foto im Ergebnis statt leerer Fläche | ●●● Fotos klein oben | k. A. | k. A. | k. A. | k. A. | Das eigene Kühlschrank-Foto oben im Ergebnis | **Umgesetzt** | Im Code vorhanden; neues Bildschirmfoto steht aus |
| Erscheinungsbild | Ohne Werbung | k. A. | k. A. | ●●● | ●●● | ● Werbevideo oder zahlen | Nie Werbung | **Umgesetzt** |  |
| Tonfall | Ergebnis nennt zuerst die Zahl („22 Zutaten erkannt“) | ●●● | k. A. | k. A. | k. A. | k. A. | Oben große Zahl der erkannten Zutaten, dann die Rezepte | **Umgesetzt** | Zahl der Rezepte steht nicht mit oben |
| Tonfall | Ehrlich bei Haltbarkeit („etwa“, Packung gilt) | k. A. | k. A. | ●● Tipps vom Ministerium | ● nur Datum von Hand | k. A. | „etwa 2 Tage“, „Das Datum auf der Packung gilt“ | **Teilweise** | Anzeige sagt „noch 2 Tage“ ohne „etwa“; Hinweis auf Schätzung nur im Vorrat |

## Usability

| Unterkategorie | Merkmal | Foodoholic | SuperCook | Zu gut für die Tonne | FoodShiner | Restegourmet | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erstes Rezept ohne Bezahlen | k. A. | ●●● gratis | ●●● gratis | ●●● | ● Werbevideo oder zahlen | Drei Gratis-Fotos, Bezahlseite erst danach | **Umgesetzt** |  |
| Einstieg | Ohne Konto nutzbar | ● Konto zum Teilen | ● Konto nötig, Anmeldung scheitert | ●●● | ●●● | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Kurzer Fragebogen, jede Frage nützt | k. A. | k. A. | k. A. | k. A. | k. A. | Sechs Fragen: Ernährung, Allergien, Personen, Zeit, Können, Wochenziel | **Umgesetzt** |  |
| Alltag | Wenige Tipper vom Öffnen bis zum Rezept | ●● etwa 7 | ● alles zusammentippen | ● höchstens drei Zutaten | – | ●● | Kamera-Knopf, Foto, Rezept | **Teilweise** | Tipper und Zeit noch nicht gemessen |
| Alltag | Mehrere Fotos mit Ansage je Fach | ●●● „Foto 2 von 3“ | – | – | – | k. A. | Bis vier Fotos, je Foto ein Satz „Jetzt das Gemüsefach“ | **Teilweise** | Bis vier Fotos gebaut, Ansage je Fach fehlt |
| Alltag | Vorrat wischen: verbraucht, weggeworfen | k. A. | – | – | ●● | k. A. | Nach rechts verbraucht, nach links weggeworfen | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Foodoholic | SuperCook | Zu gut für die Tonne | FoodShiner | Restegourmet | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Kühlschrank-Foto erkennt Zutaten richtig | ●●● „22 Zutaten erkannt“ | – kein Foto | – kein Foto | – kein Foto | ●● | Mindestens 8 von 10 sichtbaren Zutaten richtig | **Teilweise** | 8 von 10 am Entwicklungssatz; Freigabe-Satz fehlt, Modellwahl vor dem Einreichen |
| Auswertung | Unsicher Erkanntes gekennzeichnet | k. A. | k. A. | k. A. | k. A. | k. A. | Fragezeichen bei „nur vermutet“ | **Umgesetzt** |  |
| Auswertung | Rezepte, die man wirklich kochen würde | ●● Auswahl begrenzt | ●● „sehr wiederholend“ | ●●● mit Fachleuten | k. A. | ●● | Vertraute Alltagsgerichte, mit Testfotos geprüft | **Teilweise** | Nicht gemessen |
| Auswertung | Gleiches Foto, gleiches Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | Gespeichertes Ergebnis gilt, Streuung gemessen | **Teilweise** | Wert und Haltbarkeit streuen bei Wiederholung stark |
| Daten | Daten gehen nicht verloren | k. A. | ● „alle Daten verloren“ | k. A. | ●●● Sicherung, kein Konto | k. A. | Alles lokal; Export als Tabelle | **Umgesetzt** |  |
| Daten | Sichern und Wiederherstellen sichtbar | k. A. | k. A. | k. A. | ●●● über Dateien-App | k. A. | Sichern und Wiederherstellen im Profil, erklärt | **Teilweise** | Export gebaut; Wiederherstellen aus einer Sicherung fehlt |

## Funktionsumfang

| Unterkategorie | Merkmal | Foodoholic | SuperCook | Zu gut für die Tonne | FoodShiner | Restegourmet | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erfassen | Zutaten aus dem Kühlschrank-Foto, mit Menge | ●●● | – | – | – | ●● | Zutaten mit Menge und Haltbarkeit | **Umgesetzt** |  |
| Erfassen | Erkanntes abhaken und ergänzen, dann neue Rezepte | k. A. | k. A. | k. A. | k. A. | k. A. | „Stimmt das?“ mit Haken, Zutat ergänzen, neue Rezepte ohne neues Foto | **Umgesetzt** |  |
| Erfassen | Einkauf oder Kassenzettel fotografieren füllt den Vorrat | ●● Einkauf | – | – | ●● Bon zuordnen | ●● | Kassenzettel oder Einkauf fotografieren, Vorrat füllt sich | **Teilweise** | Kassenzettel wird erkannt; Testfoto im Satz fehlt |
| Erfassen | Grundzutaten einmal eintragen („Das habe ich immer da“) | k. A. | ●●● über 2.000 Zutaten | ● | k. A. | k. A. | Liste im Profil, nie auf der Einkaufsliste | **Umgesetzt** |  |
| Erfassen | Strichcode scannen | k. A. | – | – | ●●● | k. A. | Bewusst nicht: Stück für Stück scannen ist die Arbeit, die das Foto erspart | **Bewusst nicht** |  |
| Erfassen | Fragen in Worten oder gesprochen („Was koche ich heute?“) | ●● Küchenhelfer | – | – | – | – | Küchenhelfer, der den Vorrat kennt | **Geplant** | Braucht Text-Modus im Kern; Freitext vor dem Foto gibt es schon |
| Rezepte | Getrennt „alles da“ und „es fehlt wenig“, „5 von 6 da“ | ●●● | ●●● Filter „eine Zutat fehlt“ | k. A. | – | k. A. | Zwei Gruppen, Balken „5 von 6 da“ | **Umgesetzt** | Bildschirmfoto steht aus |
| Rezepte | Zuerst aufbrauchen, was bald verdirbt | ●● | – | – | – | – | Rezept mit „rettet 2 bald fällige Zutaten“; Fälliges geht als Hinweis an die KI | **Teilweise** | Rezepte selbst nicht nach „rettet am meisten“ geordnet |
| Rezepte | Grund am Rezept („weil der Frischkäse bald weg muss“) | ●●● | – | – | – | – | Ein Satz je Rezept, warum gerade dieses | **Teilweise** | Nur Zahl „rettet x“, kein Satz mit Namen |
| Rezepte | Ernährungsweise und Allergien werden eingehalten | ●● | k. A. | ● „für vegan zu wenig“ | – | k. A. | Rezept auf dem iPhone geprüft, unpassende ausgeblendet | **Teilweise** | Prüfung gebaut; neuer KI-Testlauf nach Joghurt-Befund steht aus |
| Rezepte | Kochmodus: Schritt für Schritt, Timer, Bildschirm bleibt an | ●●● Menge im Schritt | k. A. | k. A. | – | k. A. | Kochmodus mit Timer aus dem Schritt, Bildschirm bleibt an | **Umgesetzt** |  |
| Rezepte | Portionen wählen | ●● Personenzahl | k. A. | k. A. | – | k. A. | Personenzahl im Profil | **Umgesetzt** |  |
| Rezepte | „Kauf Eier, dann gehen drei Gerichte mehr“ | ●●● | – | – | – | – | Ein Satz: die eine Zutat, die die meisten Rezepte bringt | **Geplant** | Im Soll als Kür, nicht gebaut |
| Rezepte | Rezepte merken, „gekocht“ abhaken | k. A. | k. A. | k. A. | – | ●● | Merken und als gekocht abhaken | **Umgesetzt** |  |
| Rezepte | Kalorien je Rezept | ●● Nährwert-Ringe | k. A. | k. A. | – | k. A. | Kalorien je Portion als Spanne, keine Nährwert-Ringe | **Umgesetzt** |  |
| Rezepte | Eigene Rezepte anlegen | ●● | k. A. | k. A. | – | k. A. | Eigenes Rezept speichern, Vorrat prüft mit | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Rezepte | Wochenplan mit Tagen | ●●● Tage tauschen | k. A. | k. A. | – | ●● | Bewusst nicht: anderes Produkt; wir haben ein Wochenziel „3 Reste-Gerichte“ | **Bewusst nicht** |  |
| Rezepte | Rezepte anderer Nutzer | k. A. | ●● | k. A. | – | k. A. | Bewusst nicht: braucht Konto und Aufsicht | **Bewusst nicht** |  |
| Vorrat | Vorrat sortiert nach „bald fällig“ | ●● | – | – | ●●● kluge Listen | ● gratis begrenzt | Heute, in 1 bis 2 Tagen, hält noch | **Umgesetzt** |  |
| Vorrat | Haltbarkeit ohne Tippen, frei änderbar | ● | – | – | ● nur von Hand | – | Aus dem Foto geschätzt, Datum antippen und ändern | **Umgesetzt** | Hat sonst niemand |
| Vorrat | Erinnerung, bevor etwas verdirbt | k. A. | – | – | ●●● frei einstellbar | k. A. | Erinnerung am Vortag, abschaltbar | **Gebaut, Test offen** | Am iPhone ungeprüft |
| Vorrat | Mehrere Orte: Gefrierfach, Vorratsschrank | k. A. | – | – | ●●● Orte und Unter-Orte | k. A. | Drei feste Orte, beim Foto wählbar | **Geplant** | Im Soll als Kür, nicht gebaut |
| Vorrat | „Geöffnet“ und Restmenge | k. A. | – | – | ●● | k. A. | Merken „geöffnet“, Restmenge ändern | **Geplant** | Im Vergleich als „später“; Menge heute nur als Text |
| Vorrat | Einkaufsliste aus dem, was fehlt, zum Teilen | ●●● nur die Differenz | ● | k. A. | ●● | ●● | Fehlendes mit einem Tipp auf die Liste, Liste teilen | **Umgesetzt** |  |
| Vorrat | Einkaufsliste nach Abteilung sortiert, Erinnerung am Einkaufstag | ●●● | k. A. | k. A. | k. A. | k. A. | Liste nach Abteilung im Laden | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |

## Drumherum

| Unterkategorie | Merkmal | Foodoholic | SuperCook | Zu gut für die Tonne | FoodShiner | Restegourmet | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Bilanz: verbraucht gegen weggeworfen | k. A. | – | – | ●● Abfall-Wert und Erfolge | – | Rettungsquote, Wochen-Bilanz in Euro als Schätzung | **Umgesetzt** |  |
| Verlauf und Weitergeben | Serie, Abzeichen, Wochenziel | k. A. | – | – | ●● | k. A. | Wochenziel, Serie ohne Strafe, Abzeichen | **Umgesetzt** |  |
| Verlauf und Weitergeben | Export | k. A. | k. A. | k. A. | ●● Sicherung | k. A. | Vorrat und gekochte Rezepte als Tabelle für Excel oder Numbers | **Umgesetzt** |  |
| Verlauf und Weitergeben | Mit dem Haushalt teilen | ●●● gleichzeitig aktuell | ● Daten weg | k. A. | ●● über iCloud | k. A. | Später, nur über die iCloud des Nutzers; bis dahin Liste als Text | **Geplant** | Im Vergleich als „später“ |
| Verlauf und Weitergeben | Kleines Fenster auf dem Startbildschirm | k. A. | k. A. | k. A. | k. A. | k. A. | „Heute verbrauchen: 3 Sachen“ | **Geplant** | Im Vergleich als „später“ |
| Verlauf und Weitergeben | App sperren (Face ID) | k. A. | k. A. | k. A. | ●● | k. A. | Sperre mit Face ID im Profil | **Neu aufgenommen** | Bisher nicht geplant; niedrige Priorität |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Foodoholic | SuperCook | Zu gut für die Tonne | FoodShiner | Restegourmet | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 6,99–9,99 € | gratis | gratis | Trinkgeld | 0,99–2,99 € | 5,99 € | **Gebaut, Test offen** | Preis legt Niels bei Apple fest; Steckbrief nennt noch 2,99 € |
| Preis | Preis im Jahr | 39,99–59,99 € | gratis | gratis | Trinkgeld | 5,99–17,99 € | 26,99 € | **Gebaut, Test offen** | Steckbrief nennt noch 14,99 €; eine Zahl festlegen |
| Fairness | Kostenlos testen | k. A. | ●●● gratis | ●●● gratis | ●●● | ● Werbung als Preis | 7 Tage kostenlos, Abbuchungstag sichtbar | **Gebaut, Test offen** | Abbuchungstag im Code; die Testzeit muss bei Apple eingetragen sein, am iPhone ungeprüft |
| Fairness | Wenige, klare Stufen, kein Wochenabo | ●● Monat, Quartal, Jahr | ●●● | ●●● | ●●● | ● viele Stufen plus Werbung | Genau zwei: Monat und Jahr | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | Foodoholic | SuperCook | Zu gut für die Tonne | FoodShiner | Restegourmet | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Vorsicht bei Fleisch, Fisch, Ei | k. A. | k. A. | ●● Tipps | – | k. A. | Eigener Hinweis „zu verbrauchen bis, danach nicht mehr essen“ | **Umgesetzt** |  |
| Verantwortung | Nie „noch gut“ oder „verdorben“ als Urteil | k. A. | k. A. | k. A. | k. A. | k. A. | Nur Schätzung, „ansehen, Packung gilt“ | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Foodoholic | SuperCook | Zu gut für die Tonne | FoodShiner | Restegourmet | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Reste retten statt Kochbuch | Vorrat ohne Tippen mit geschätzter Haltbarkeit | ● | – | – | – | – | Ein Foto, die App weiß, was bis wann weg muss | **Umgesetzt** | Hat sonst niemand |
| Reste retten statt Kochbuch | Geld statt Punkte: „Diese Woche ca. 6 € gerettet“ | – | – | – | ● Abfall-Wert | – | Euro-Bilanz je Woche auf dem Start, ehrlich als Schätzung | **Umgesetzt** |  |
| Reste retten statt Kochbuch | „Mindestens haltbar“ gegen „zu verbrauchen bis“ erklärt | – | – | ●● | – | – | Erklärung im Vorrat, bei Fleisch und Fisch Warnung | **Umgesetzt** |  |
| Reste retten statt Kochbuch | Lagerungs-Tipp je Zutat | k. A. | k. A. | ●●● Tipps vom Ministerium | – | k. A. | Je Zutat ein kurzer Satz, wie man sie lagert | **Teilweise** | Heute nur ein allgemeiner Tipp je Foto, nicht je Zutat |
| Reste retten statt Kochbuch | „Was muss heute weg?“ als ein Tipp vom Start | ●● | – | – | ● | – | Knopf auf dem Start: Rezept für die fälligen Sachen | **Teilweise** | Karte auf dem Start öffnet nur den Vorrat; der Rezept-Knopf steht erst dort |
| Reste retten statt Kochbuch | Nach dem Kochen wird der Vorrat abgehakt | k. A. | – | – | – | – | Passende Vorrats-Dinge als verbraucht markiert | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Großer Wochenplaner mit Nährwerten (Foodoholic) gegen schmale Reste-App: Wir nehmen ein Wochenziel und den Vorrat, keinen Tagesplaner. Foodoholic ist beim Planen weit voraus, wir sind es beim Wegwerfen.
- Strichcode für jedes Teil (FoodShiner) gegen ein Foto für alles: Das Foto erspart genau diese Tipparbeit. Strichcode lassen wir weg.
- Gratis mit Werbung (Restegourmet) gegen ehrliche Bezahlseite: Keine Werbung, dafür wenige Gratis-Fotos und ein niedriges Abo.
- Riesige Zutaten-Liste zum Antippen (SuperCook) gegen Foto: Wir nehmen nur die kleine Liste „Das habe ich immer da“; der Rest kommt aus dem Foto.
