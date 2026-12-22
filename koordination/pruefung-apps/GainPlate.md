# Funktionsbericht GainPlate (Store-Name „Kalorama“)
App GainPlate · Zweig claude/gp-0356-auswahl · Commit a20aa6853 · Stand vor dem Bau, 22.12.2026
**Urteil:** Rechnen, Schutz, Strichcode und Datenhaltung sind gründlich gebaut, aber die App-Store-Fassung zeigt noch die alte orange Oberfläche, und mehrere bezahlte Funktionen (Wochenplan, feste Mahlzeiten, tiefe Auswertungen, Speisekarte) haben in der gültigen Fassung keinen sichtbaren Weg.
Stufen: „geht“ nur mit Test/Bild; allein aus dem Code höchstens „halb“. Letzter voller grüner Lauf: 49828911382.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Gültige Oberfläche (Kobalt) auch im App Store | Auswahl 13.12. | fehlt | NewSurface.swift:11 `released=false`, :16–24 nur TestFlight |
| Foto auswerten (KI) | Cal AI | halb (KI ungeprüft) | RootView.swift:166 ff., Bild s2pub-3 |
| Ergebnis berichtigen, Menge, Zutaten in g | Cal AI | geht | MealResultView, Tests ItemGrams/PortionScale |
| Speisekarte, Packungen, Rezept per Foto | Bezahlseite | halb | nur über Mahlzeiten › Eintragen › Reiter Foto (QuickAddView.swift:1091) |
| Text-Schätzung | Cal AI, Bezahlseite | halb | wie oben, im Blatt „Eintragen“ kein Weg |
| Strichcode | Cal AI | halb (Kamera am Gerät) | FoodDatabase.swift, echte Quelle Open Food Facts, Prüfziffer getestet |
| Lebensmittelsuche | Cal AI | halb | Open Food Facts echt; 475 Grundlebensmittel im App Store AUS (P2BasicFoods.swift:97) |
| Etikett, eigene Lebensmittel, Gemerktes | Cal AI | geht | Tests P2FoodData, Favorites |
| Tagesziel-Rechnung (Mifflin-St Jeor, Untergrenze) | Cal AI | geht | Plan.swift, Tests Plan/KcalFloor/Z2TargetRange |
| Sollbereich als grünes Band auf Heute | Auswahl 13.12. Pkt. 1 | fehlt | NewTodayView: Z2IntakeCard ohne Band, Band nur im Archiv |
| Tagebuch, Wochenleiste, Kalender W/M/J | Cal AI, Auswahl | geht | Z2Gp0355VideoTenTests, Bild s2pub-1 |
| Gewicht, Verlauf, BMI, Prognose | Cal AI | geht | Z2WeightTenCard, Tests NewProgress |
| Fortschrittsfotos | Cal AI | halb | ProgressPhotosCard, Dateitest |
| Wochen-Abgleich (Ziel an die Waage) | Bezahlseite, MacroFactor | halb | nur bei Vorschlag (NewProgressView.swift:379), sonst kein Hinweis |
| Tiefe Auswertungen | Bezahlseite | Schein | Z2MoreAreasCard in der gültigen Fortschritt-Seite nicht eingebunden (NewProgressView.swift:320–392) |
| Wochenplan mit Einkaufsliste | Bezahlseite, Yazio | halb | WeekPlanView rechnet, nur Profil › Weitere Einstellungen |
| Feste Mahlzeiten / Vorplanen | Bezahlseite, MacroFactor | Schein | wird gespeichert, erscheint aber nirgends (Z2ProfileTen.swift:230 `noEffectPages`) |
| Wasser | Cal AI | halb | Schalter nur unter „Alltag“, dahin kein Weg |
| Serien | Cal AI | halb | gerechnet; Anzeige vom Inhaber am 10.12. abgewählt |
| Erinnerungen Essen/Wiegen/Pause | Cal AI | geht | MealReminders, Tests ReminderTimes; Hinweis bei gesperrten Mitteilungen fehlt |
| Apple Health lesen/schreiben | Cal AI | halb | Berechtigung vorhanden (project.yml), am Gerät ungeprüft |
| Widgets, Live-Aktivität | Cal AI | halb | GainPlateWidget.swift:163 noch orange |
| Ausgabe CSV/PDF, Sicherung | MacroFactor | geht | Export-/Backup-Tests, gratis |
| Alles löschen | Pflicht | geht | AppDataWipe, Tests Gp0344 |
| Essstörungs-Schutz, Alter, Untergrenze | Schutz | geht | ProtectionGate, >100 Tests |
| Apple-Watch-App | Texte der App | Schein | project.yml: Uhr-Ziel nicht eingebettet; Text `devsync.watch` verspricht sie |

**Die 8 abgeschalteten Teile** 1 NewSurface.released → P1. 2 P2BasicFoods.sourceVerified → P2 (USDA-Lauf 50998872430 grün). 3 Z2AnalysisSteps.showsPercent bleibt aus (kein erfundener Fortschritt). 4 LoseRules.released (Abnehmen) bleibt aus, braucht Inhaber und Fachprüfung. 5 Exercise.changesDailyTarget / Z2Activity.addsToGoal bleibt aus (Inhaber 9.12.). 6 NewProgressSummary.showsStreaks bleibt aus (Inhaber 10.12.). 7 DepthSensor.defaultOnForDepthDevices bleibt aus, bis gewogene Testfotos vorliegen (Nutzer kann einschalten). 8 NewDayScore.enabled bleibt aus (Tagesnote, Schutz vor Druck). Dazu reine Nutzer-Vorgaben (Wasser, Wochenbrief, zahlenarm).
**„Noch nicht möglich“:** `dec5.mode.demo` („Auswertung ist noch nicht eingerichtet“) und zwei Sätze „Abnehmen bietet Kalorama noch nicht an“ → P7.

| ID | Problem | Änderung | Abnahme | Inhaber? |
|---|---|---|---|---|
| GainPlate-P1 | App Store bekäme die alte Fassung | NewSurface/SurfaceStyle/Z2Look: in ausgelieferten Fassungen immer Kobalt, Schalter ohne Wirkung | Test: gespeichertes „aus“ gilt nicht | nein |
| P2 | Grundlebensmittel fehlen im App Store; fr/es/… sahen deutsche Namen | `sourceVerified=true`, Sprache sonst Englisch | Test Suche, Sprache | nein |
| P3 | feste Mahlzeiten und Wochenplan ohne Wirkung/Weg | „Geplant“ auf Heute mit „Gegessen/Entfällt“; Karte „Planen“ im Reiter Mahlzeiten; Profil-Seiten wieder sichtbar | Test: planen → Heute → bestätigen → Eintrag nach Neuladen | nein |
| P4 | tiefe Auswertungen, Alltag (Wasser), Rückblick ohne Weg | „Weitere Auswertungen“ unter „Alle Zahlen“ | Test Wege, Bild | nein |
| P5 | grünes Band fehlt auf Heute | mit D2 | Test Geometrie, Bild | nein |
| P6 | Uhr-App versprochen, nicht geliefert | Texte in 8 Sprachen, Seite „Apple Watch“ weg | Texttest | nein |
| P7 | „noch nicht“-Texte | neuer Wortlaut in 8 Sprachen | Texttest | nein |
| P8 | Speisekarte, Packungen, Text im Blatt „Eintragen“ nicht auffindbar | Menü „Weitere Wege“ | Test, Bild | nein |
| P9 | Widget orange | Kobalt hell/dunkel | Bild am Gerät | nein |
| P10 | Erinnerung „an“, obwohl iPhone Mitteilungen sperrt | Hinweis mit Weg in die Einstellungen | Test | nein |
| D1/D2 | Heute austauschbar | Teller 260 pt: Segmente je Mahlzeit, grüner Sollbereich-Rand, große Zahl | Tests + Bilder | nein |
| D3 | Ergebnis überladen | Foto 280 pt, Zahl 56 pt, Spanne als Skala, Erklärung hinter „i“ | Bild | nein |
| D4 | Eintragen vier gleiche Kacheln | Suchfeld mit Strichcode, „Oft um diese Zeit“, Foto | Test, Bild | nein |
| D5 | Fortschritt | nur entmutigende „0 von x“-Zeile; Farben/Reihenfolge = Wahl 13.12. | Test | nein |
| D6 | Wochenplan überladen, alter Stil | Zeilen 88 pt, Zutaten erst nach Tipp, eine Nährwert-Zeile | Bild | nein |
| P11 | Abnehmen freigeben; Uhr-App ausliefern; Preis 29,99/8,99 oder 30,99/5,99 | – | – | **ja** |

## Umsetzung Lauf 1 (22.12., laut Bauer, noch nicht nachgeprüft)
Code 4de7fadf9, CI 51085922813 grün (2761 Tests, 1 übersprungen), Fotos 51139710346 (21 Bilder GainPlate-kalorama-01…21). P1–P10, D1–D4, D6 umgesetzt, D5 teilweise (Farben und Reihenfolge = Wahl des Inhabers vom 13.12.).
Offen: „pausierbar“ auf „Erinnerungen“ angeschnitten, „Nüs-sen“ im Wochenplan getrennt.
Braucht Inhaber (P11): Abnehmen freigeben (vorher Fachprüfung), Uhr-App mitliefern, Preis (App 30,99/5,99 €, APP.md 29,99/8,99 €), Name/Anschrift/E-Mail auf der Datenschutzseite.
