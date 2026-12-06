# Abgleich Cal AI (Inventar) gegen die neue Oberfläche von GainPlate

Stand: 5.12.2026. Nur gelesen, nichts im Repo geändert. Quelle Cal AI: `calai-bildschirm-inventar.md` (Tabelle Abschnitt 2, 109 Bildschirme).
Quelle GainPlate: Quelltext in `Apps/GainPlate/Sources` (Dateien `New*`, `RootView`, `MealResultView`, `DiaryView`, Fragebogen, `PlanRevealView`)
und der Kern in `Packages/PhotoCore` (Fragebogen-Rahmen, Bezahlseite, Kamera). Es wurde kein Lauf auf dem iPhone ausgewertet, alles stammt aus dem Code.
Was ich im Code nicht gefunden habe, zählt als „fehlt“ und ist mit „nicht gefunden“ vermerkt.

Kurzschreibweise: **ähnlich** = vorhanden, ähnlich. **anders** = vorhanden, sieht deutlich anders aus. **fehlt**. **absichtlich** = absichtlich anders (nicht nachgebaut, zählt nicht als Lücke).

## 1. Zählung

| Stufe | Bildschirme |
|---|---|
| vorhanden, ähnlich | 26 |
| vorhanden, sieht deutlich anders aus | 28 |
| fehlt | 35 |
| absichtlich anders | 20 |
| **Summe** | **109** |

Nachzubauen sind 109 minus 20 = **89** Bildschirme.

- (a) Anteil „vorhanden“ (ähnlich + anders) an den 89: 54 von 89 = **60,7 %**
- (b) Anteil „vorhanden, ähnlich“ an den 89: 26 von 89 = **29,2 %**

Nach Bereich (Nummern aus dem Inventar):

| Bereich | ähnlich | anders | fehlt | absichtlich |
|---|---|---|---|---|
| Einstieg, Fragebogen, Plan, Konto (1–32) | 8 | 3 | 10 | 11 |
| Bezahlseite und System (33–38) | 4 | 1 | 0 | 1 |
| Startseite (39–48) | 1 | 2 | 7 | 0 |
| Erfassen und Ergebnis (49–74) | 8 | 13 | 5 | 0 |
| Fortschritt (75–84) | 1 | 3 | 6 | 0 |
| Gruppen (85–90) | 0 | 0 | 0 | 6 |
| Profil, Web, Rest (91–109) | 4 | 6 | 7 | 2 |
| **Summe** | **26** | **28** | **35** | **20** |

Wichtige Einordnung zur Prozentzahl: Sie zählt jeden Bildschirm gleich. Im Alltag zählt der Bereich „Heute“ (Startseite) am meisten. Dort sind
von 10 Bildschirmen nur 3 vorhanden (1 ähnlich, 2 anders, und die zwei „anders“ sind Webseiten-Ersatz, keine Heute-Bildschirme).
Von den echten Heute-Bildschirmen (39–42, 45–48) ist nur die erste Karte (39) vorhanden. Ehrlich gesagt: die Startseite ist
nur zu etwa einem Achtel nachgebaut. Die Fortschritt-Seite (75–84) steht bei 4 von 10.

## 2. Liste „fehlt“ (nach Wichtigkeit für den Alltag)

Erfassen und Heute zuerst, dann Fortschritt, dann Profil, dann Einstieg.

**Erfassen**
1. Nr. 64 Mahlzeit erstellen (Name, Bestandteile, Summe). In der neuen Oberfläche nicht gefunden. Der alte Gericht-Baukasten (`OwnDishViews`, `FixedMeals`) ist in der neuen Oberfläche abgeschaltet (`NewProfileRows.hiddenOldPages`).
2. Nr. 65 Bestandteil per Barcode zu einer eigenen Mahlzeit hinzufügen (hängt an Nr. 64).
3. Nr. 59 Reiter „Meine Lebensmittel“ (Verzeichnis, Leerzustand, „Lebensmittel hinzufügen“). Eigene Lebensmittel erscheinen nur als Treffer beim Tippen (`NewSearchSheet`, Abschnitt „Meine Lebensmittel“), es gibt keine Liste und keinen Knopf zum Anlegen.
4. Nr. 67 Lebensmittel anlegen als eigener Weg. Das Formular „Eigenes Lebensmittel“ gibt es nur nach einem unbekannten Strichcode (`NewBarcodeFlowView`, `ManualRequest`). Weder aus „Suchen“ noch aus dem Plus-Blatt erreichbar.
5. Nr. 55 Training auf Heute: Der Trainingseintrag erscheint nicht in der Liste „Heute eingetragen“, und das Kalorienziel steigt nicht um die verbrannten kcal (`NewTodayView` und `NewTodaySummary` kennen kein Training; nicht gefunden). Die Option „verbrannte kcal zum Budget“ (Nr. 23, Nr. 94) fehlt ebenfalls.

**Heute**
6. Nr. 48 Wasser-Blatt (Schnellknöpfe 250/500/750 ml, Zahlfeld) und Nr. 47 Karte 3 „Aktivität + Wasser“ (Schritte, Verbrannte Kalorien, Wasser). Auf der neuen Heute-Seite nicht gefunden. `WaterCard` und Wasser-Zeile gibt es nur in der alten Oberfläche (`EverydayViews`). Auf Wunsch von Niels (Punkt 12 der 17) ist Wasser dort bewusst weg; Cal AI hat es aber auf der Startseite.
7. Nr. 40 Umschalter „übrig / gegessen“ auf der großen Zahl. Heute zeigt feste Zeilen („übrig“, „gegessen“, „Ziel“), kein Umschalten.
8. Nr. 41 Blatt Tagesscore und Nr. 42 Erklärseite Tagesscore. „Tagesscore“ kommt im Quelltext der neuen Oberfläche nicht vor (nicht gefunden).
9. Nr. 46 Karte 2 „Mikronährstoffe“ (Ballaststoffe, Zucker, Natrium, Gesundheitswert). Es gibt auf Heute keine Wisch-Karten; die Seite ist eine einzige Liste.
10. Nr. 45 Blatt „Serie und Abzeichen“ (Flamme im Kopf, Abzeichen-Wand). Kein Kopf mit Flamme auf Heute. Die Serie auf Fortschritt ist ausgeschaltet (`NewProgressSummary.showsStreaks = false`, „Serien offen“ seit Fassung 4.1), und die Abzeichen-Wand (`BadgeGrid`) kommt nur in der alten Fortschritt-Seite (`ProgressAreas`) vor. Es bleibt nur die Feier-Einblendung (`badgeCelebration`).

**Fortschritt**
11. Nr. 78 und Nr. 79 Fortschrittsfotos mit Datenschutz-Hinweis. `ProgressPhotosCard` steht nur in der alten Seite (`ProgressAreas`), die neue Seite (`NewProgressView`) hat sie nicht.
12. Nr. 81 „Wöchentliche Energie“ (Verbrannt, Aufgenommen, Bilanz je Tag). Nicht gefunden.
13. Nr. 82 „Änderungen im Energieverbrauch“ (3 bis 90 Tage). Nicht gefunden; nur der „Wochen-Vorschlag“ (`WeeklyCheckCard`) erscheint, wenn heute einer fällig ist, und das ist etwas anderes.
14. Nr. 83 und Nr. 84 BMI-Karte und BMI-Erklärung. In `NewProgressView` nicht gefunden. (Bei Essstörungs-Vorsicht wäre sie ohnehin zu sperren; das müsste beim Bau bedacht werden.)
15. Nr. 100 Gewichtsverlauf als Liste (Datum, Gewicht). Es gibt `WeightLogView` nur in der alten Oberfläche; in der neuen nicht erreichbar.
16. Nr. 101 „Ringfarben erklärt“. Die Tagesringe in der Wochenleiste gibt es, eine Erklärung dazu nicht.

**Profil**
17. Nr. 94 Einstellungen (Hell/Dunkel, Abzeichenfeiern, Tagesscore-Hinweise, Live-Aktivität, verbrannte kcal hinzufügen, Übertrag bis 200 kcal). Nicht in `NewProfileRows`. `RolloverCard` liegt auf einer Seite des alten Plans, Einheiten (`UnitsSettingsSection`) sind in der neuen Liste nicht verlinkt. Live-Aktivität: nicht gefunden.
18. Nr. 102 Widgets-Seite (Vorschau, „Wie hinzufügen?“). Die Widgets selbst gibt es (`Apps/GainPlate/Widget`), die Seite ist aber im neuen Profil nicht verlinkt.
19. Nr. 95 Sprache wählen. Die App folgt der Systemsprache (DE/EN); eine Auswahl in der App nicht gefunden.
20. Nr. 96 Familienabo. Nicht gefunden.
21. Nr. 104 „Feature anfragen“. Nicht gefunden.

**Einstieg und Fragebogen** (im Alltag am wenigsten wichtig, für den ersten Eindruck wichtig)
22. Nr. 3 Vorname im Fragebogen (der Name steht erst später unter Profil → Meine Angaben → Name).
23. Nr. 18 „Was hält dich ab?“, Nr. 19 Ernährungsform, Nr. 20 „Was möchtest du erreichen?“. Im neuen Fragebogen (`NewQuestionnaire`) nicht enthalten.
24. Nr. 23 „Verbrannte Kalorien zum Tagesziel hinzufügen?“.
25. Nr. 12 Trainer/Ernährungsberatung ja/nein; Nr. 8 „Schon andere Kalorien-Apps probiert?“; Nr. 15 Bestätigungsseite „[Ziel] [X] kg“.
26. Nr. 25 Mitteilungs-Vorschau vor dem echten Dialog (nicht gefunden; es gibt die Erinnerungs-Frage nach dem ersten Foto-Ergebnis, `rem.ask` in `MealResultView`, und den Probezeit-Hinweis auf der Bezahlseite).
27. Nr. 2 Sprachauswahl am Einstieg.

## 3. Liste „sieht deutlich anders aus“

| Nr. | Bildschirm | Was genau anders ist (GainPlate-Ort) |
|---|---|---|
| 1 | Willkommen | Standbild (Foto `demo-scan` mit drei Beispielzeilen) statt Vorführ-Animation; Kern-Fragebogen `Recipe.questions[0]`, davor `FirstStartViews` (Willkommen mit „Sicherung einlesen“). |
| 16 | Wöchentliches Tempo | Drei Auswahlzeilen (langsam, Standard, schnell) mit Folge im Untertitel statt einer großen Zahl mit Schieber und Kasten „erreichst du in …“; nur beim Ziel „Aufbauen“ (`NewQuestionnaire`, `nq6.pace.*`). |
| 30 | Fertiger Plan | Große kcal-Zahl, drei Nährwert-Kacheln, Weg-Kurve mit Wochenzahl (`PlanRevealView`). Es fehlen: Werte antippen und ändern (nur Satz „später unter Profil ändern“), Mikronährstoffe, Zusammenfassung „Deine Angaben“, „So erreichst du deine Ziele“, Vorteile-Liste. |
| 34 | Bezahlseite Seite 2 (Erinnerung) | Keine eigene Seite: Zeitleiste und Satz „Erinnerung vor Ende“ stehen auf der einen ruhigen Bezahlseite (`PaywallView`, `TrialTimeline`). |
| 43 | „Science behind the app“ | Keine Webseite, sondern die Quellenliste in der App (Profil → Rechtliches → Quellen, `SettingsPage.sources`); von einer Score-Erklärung aus nicht verlinkt, weil es sie nicht gibt. |
| 44 | FAQ | In der App: Hilfe-Zentrum mit Artikeln (`HelpCenterView`), Profil → Hilfe; keine Themen-Knöpfe wie bei Cal AI. |
| 49 | Plus-Menü | Großes Blatt „Eintragen“ mit fünf breiten Zeilen (Foto, Strichcode, Suchen, Training, Gewicht) statt Kachel-Menü über der abgedunkelten Seite (`NewEntrySheet`). Kein „Gespeicherte Lebensmittel“ als eigene Kachel. |
| 51 | Training: Art wählen | Waagrechte Reihe mit 7 Arten (Gehen, Laufen, Rad, Schwimmen, Kraft, Workout, Sonstiges) als Chips, auf demselben Blatt wie Dauer. Die Cal-AI-Wege „Beschreiben (Text)“ und „Manuell (kcal direkt)“ fehlen (`NewQuickSheets`). |
| 52 | Training: Intensität + Dauer | Dreiteiliger Umschalter (leicht, mittel, hoch) statt senkrechtem Schieber mit Beispielen; Dauer als Schritt-Knopf in 5-Minuten-Schritten mit großer Zahl statt Chips 15/30/60/90 plus Zahlfeld. |
| 53 | Ergebnis Training | Keine eigene Ergebnis-Seite: nur die Zeile „Richtwert: etwa N kcal“ über dem Speichern-Knopf; kein Ring mit Flamme, kcal nicht änderbar. |
| 56 | Gespeicherte Lebensmittel | Kein eigener Bildschirm: Abschnitt „Gespeichert“ im Suchen-Blatt (Lesezeichen setzt man im Mahlzeit-Detail, auf Heute per Wischen oder Langdruck). Leerer Zustand ist nur ein Satz (`ns.search.emptyIdle`), kein Bild mit Pfeil. Gespeichert werden ganze Mahlzeiten, nicht einzelne Lebensmittel. |
| 57 | Suche (Start) | Suchfeld mit „Gespeichert“, „Zuletzt“ und „Mit Worten beschreiben“ statt Vorschlagsliste mit Grundnahrungsmitteln. „Manuell hinzufügen“ und „Sprachprotokoll“ nicht als Knöpfe über der Tastatur; Sprache steckt im Blatt „Mit Worten beschreiben“ (`TextEntrySection`, `P1Speech`). |
| 60 | Meine Mahlzeiten | Es gibt keinen Reiter. Die gespeicherten Mahlzeiten stehen als Abschnitt „Gespeichert“ in derselben Liste und lassen sich mit einem Tipp wieder eintragen; ein „Mahlzeit erstellen“-Knopf fehlt (siehe Nr. 64). |
| 61 | Lebensmittel-Detail | Mengen-Blatt `PortionSheet` / `AmountSheet` im Stil der alten Oberfläche (Gramm-Eingabe, „Eintragen“); kein Wisch-Detail mit Ballaststoffen, Zucker, Natrium und Gesundheitswert, kein „Weitere Nährwertangaben“. |
| 62 | Portion ändern | Gramm-Eingabe statt Anzahl Portionen mit Bruchteil/Dezimal-Umschalter; keine Differenz-Plakette („-38“) an den Werten. |
| 63 | Kalorien von Hand ändern | Nur im Mahlzeit-Detail unter „Werte“ (Zahlenfeld, `MealDetailView`) oder „Menge selbst angeben“ im Foto-Ergebnis; kein Antippen der großen Zahl, kein „Zurücksetzen“. |
| 68 | Kurzanleitung Scan | Keine 4-Seiten-Anleitung beim ersten Mal; stattdessen wechselnde Tipps im Kamerabild (`CaptureView`). |
| 70 | Barcode-Einweisung | Dauerhafter Hinweistext im Rahmen (`np11.scan.hint`) statt Einweisungs-Overlay mit „Alles klar“. Zusätzlich: Code von Hand eintippen. |
| 74 | Eintrag-Detail | Eigene Seite im Formular-Stil der alten Oberfläche (`MealDetailView` in `DiaryView.swift`: Liste, Abschnitte, Felder, Anteil „servedShare“) statt Blatt über dem Foto; Lesezeichen oben rechts ist da. Keine Umschalter Serving / g / oz / Total Package, keine Differenz-Plakette. |
| 75 | Fortschritt oben | Gewichtskarte (Zahl, Ziel, erwarteter Monat, Balken „Weg zum Ziel“) ist da (`NewProgressView`). Es fehlen: Tages-Streak (Wochentage) und „Verdiente Abzeichen“ (Serie aus, siehe Nr. 45), „Nächstes Wiegen: 7d“. |
| 77 | Gewichtsveränderungen | Nur eine Zeile für den gewählten Zeitraum („Veränderung im Zeitraum“) unter der Kurve statt der Liste 3 / 7 / 14 / 30 / 90 Tage / gesamt. |
| 80 | Durchschnittliche Tageskalorien | „Kalorien der Woche“: einfarbige Säulen je Tag mit gestrichelter Ziellinie (`weekChart`), keine Makro-Stapelung, keine Durchschnittszahl, kein Wochen-Umschalter (Diese / Letzte / vor 2 / vor 3 Wochen), nur die laufende Woche. |
| 91 | Profil oben | Liste aus neun Karten mit Erklärsatz (Meine Angaben, Meine Ziele, Erinnerungen, Apple Health, Abo, Export und Sicherung, Hilfe, Rechtliches, Alles löschen), keine Gruppen „Konto“, „Ziele und Tracking“, „Support und Rechtliches“ (`NewProfileView`). |
| 97 | Ziele und Tracking (Liste) | Verteilt auf drei Zeilen (Meine Ziele, Erinnerungen, Apple Health). „Gewichtsverlauf“ und „Ringfarben erklärt“ fehlen. |
| 98 | Apple Health verwalten | Schalter je Datenart (`HealthSettingsView`) statt 4-Schritt-Anleitung zu den iOS-Einstellungen. |
| 103 | Support und Rechtliches | Zeilen „Hilfe“, „Rechtliches“, „Export und Sicherung“. Kein „Feature anfragen“, kein „Daten synchronisieren“ mit Zeitstempel, keine Social-Links (die sind absichtlich weg). |
| 105 | Support-E-Mail | Link auf die Support-Webseite im Hilfe-Zentrum (`HelpCenterView`), kein vorbereiteter E-Mail-Entwurf mit Log-Datei. |
| 106 | PDF-Bericht | „Arztbericht“ in Profil → Export und Sicherung (`DoctorReportSection`, Zeitraum wählbar, 4 Wochen als Standard), kein E-Mail-Feld, andere Inhaltsliste. |

## 3a. Zeilen „vorhanden, ähnlich“ (mit Ort)

| Nr. | Bildschirm | GainPlate-Ort | Anmerkung |
|---|---|---|---|
| 4 | Geschlecht | `NewQuestionnaire` (id `sex`) | Auswahlzeilen ohne Symbole |
| 5 | Training pro Woche | `NewQuestionnaire` (`activity`, `trainingDays`) | zwei Fragen statt einer |
| 6 | Geburtsdatum | `NewQuestionnaire` (`birthYear`) | nur Jahr, Altersgrenze 18 |
| 10 | Größe | `NewQuestionnaire` (`height`), Kern `NumberInput` | große Zahl mit Schieber und plus/minus statt Drehrad, nur cm |
| 11 | Aktuelles Gewicht | `NewQuestionnaire` (`weight`) | Schieber statt Lineal |
| 13 | Ziel | `NewQuestionnaire` (`goal`) | Aufbauen, Halten, Körperumbau; Abnehmen bewusst aus |
| 14 | Zielgewicht | `NewQuestionnaire` (`target`) | nur beim Aufbauen, ohne schraffierten Bereich |
| 28 | Plan wird erstellt | `PlanRevealView.buildingView` | Ring und drei Häkchenzeilen, ohne Prozentzahl und ohne Namen |
| 35 | Bezahlseite Angebot | Kern `PaywallView` | Probezeit, Preis, Abbuchungstag auf einer ruhigen Seite |
| 36 | Apple-Kaufblatt | StoreKit 2 (`Purchases`) | System |
| 37 | Kauf erfolgreich | StoreKit 2 | System |
| 38 | Apple-Health-Angebot | `P8StartSteps` (`BasicsLessonsView.swift`) | kommt vor dem Plan statt nach dem Kauf |
| 39 | Startseite Karte 1 | `NewTodayView` (`kcalCard`, `macroTiles`) | große Zahl, Ring, drei Kacheln mit kleinen Ringen, Wochenleiste, Liste |
| 50 | Kamera-Erlaubnis | System (Info.plist-Text) | |
| 54 | Apple-Health-Freigabe | `HealthSync` | System |
| 58 | Suche mit Treffern | `NewSearchSheet` (`resultsCard`) | Name, kcal, Protein; deutsche Grundlebensmittel vor Open Food Facts; „Mit Worten beschreiben“ ersetzt „Ergebnisse per KI erstellen“ |
| 66 | Gespeicherte Mahlzeit (Zeile) | `NewSearchSheet` (`savedCard`) | |
| 69 | Kamera-Sucher | Kern `CaptureView` | Eckrahmen, Mediathek, Auslöser; keine Modus-Leiste (Essen, Barcode, Etikett, Galerie) |
| 71 | Mitteilungen erlauben | `MealResultView` (`rem.ask`) | System-Dialog nach Rückfrage |
| 72 | Eintrag wird analysiert | `NewTodayView.pendingCard` | Foto, Hinweis, „Erneut versuchen“, schließen |
| 73 | Fertiger Eintrag | `NewTodayView.mealRow` | Foto, Name, Makros, Uhrzeit, kcal; Wischen für Merken, Nochmal, Löschen |
| 76 | Gewichtsfortschritt | `NewProgressView.weightChart` | 1 M / 3 M / 6 M / Alles (Cal AI: 90T / 6M / 1J / Alle) |
| 93 | Persönliche Angaben | `NewPersonalDataView` | Geschlecht, Geburtsjahr, Größe, Name; ohne Gewicht und Schrittziel |
| 99 | Ernährungsziele bearbeiten | `NewNutritionGoalsSection` | vier Zeilen mit Eingabeblatt statt Ring-Feldern; Mikronährstoffe eine Seite tiefer |
| 107 | Nutzungsbedingungen / Datenschutz | `NewProfileLegalPage` | Links |
| 109 | Startseite mit echtem Essen | `NewTodayView` | wie Nr. 39 |

## 3b. Absichtlich anders (20 Zeilen, nicht als Lücke gezählt)

7, 9, 17, 21, 22, 24, 26, 27, 29, 31, 32, 33, 85, 86, 87, 88, 89, 90, 92, 108.
Begründung je Zeile: 7 Woher kennst du uns; 9, 17, 21 Schaubilder und Animationen aus Abschnitt 5; 22, 27 Hände-Illustrationen und Wortlaut aus Abschnitt 5;
24 Bewertungs-Bitte; 26 und 92 Einladungs- und Promo-Code; 29 App-Tracking-Frage; 31, 32 Konto mit Apple, Google, E-Mail; 33 Telefon-Attrappe;
85 bis 90 Gruppen; 108 Werbe- und Tracking-Einwilligung (GainPlate hat keine). Nicht abgedeckt, aber „absichtlich“: Ziel Abnehmen in Nr. 13 (Teil einer ähnlichen Zeile).

## 4. Besonders geprüft

| Punkt | Ergebnis |
|---|---|
| Suche mit Reitern (Alle / Meine Mahlzeiten / Meine Lebensmittel / Gespeichert) | **Keine Reiter.** Ein Blatt (`NewSearchSheet`): Suchfeld; bei leerem Feld die Abschnitte „Gespeichert“ (Lesezeichen-Mahlzeiten), „Zuletzt“ und „Mit Worten beschreiben“; beim Tippen eine Trefferliste (eigene Lebensmittel, deutsche Grundlebensmittel, Open Food Facts). Das war eine bewusste Vereinfachung (Niels Punkt 6, PRUEFLISTE). Abstand zu Cal AI: Reiter „Alle“, „Meine Mahlzeiten“, „Meine Lebensmittel“ fehlen, „Gespeichert“ ist ein Abschnitt. Es gibt keine Vorschlagsliste, kein „Manuell hinzufügen“ über der Tastatur. |
| Mahlzeit erstellen | **fehlt** (Nr. 64, 65, 66 nur als Zeile). Nicht gefunden in der neuen Oberfläche. Ersatz: Teller fotografieren, eintragen, Lesezeichen setzen. Mehrere Lebensmittel selbst zu einer Mahlzeit bündeln geht nicht. |
| Lebensmittel anlegen | **fehlt als Weg** (Nr. 67). Das Formular gibt es, aber nur nach einem unbekannten Strichcode. |
| Gespeicherte Lebensmittel | **anders** (Nr. 56). Abschnitt im Suchen-Blatt; es werden ganze Mahlzeiten gemerkt, einzelne Lebensmittel aus der Datenbank per Lesezeichen in der Trefferzeile (`foodRow` mit `onBookmark`), keine eigene Kachel im Plus-Blatt. |
| Wisch-Karten auf Heute (3 Seiten) | **fehlt.** Heute ist eine einzige Liste (`NewTodayView`), keine Seitenpunkte, keine zweite oder dritte Karte. Mikronährstoffe, Gesundheitswert, Schritte, verbrannte Kalorien und Wasser stehen nicht auf Heute. |
| Tagesscore | **fehlt** (Nr. 41, 42). Nicht gefunden. |
| Wasser-Blatt | **fehlt** (Nr. 48). Nur in der alten Oberfläche; auf Heute und Fortschritt der neuen bewusst weggelassen. |
| Training erfassen | **anders** (Nr. 51 bis 53). Blatt mit Art, Dauer, Intensität und Richtwert; erscheint nicht in der Heute-Liste und erhöht das Ziel nicht (Nr. 55 fehlt). Beschreiben und Manuell nicht vorhanden. |
| Fortschritt: Durchschnitt Tageskalorien | **anders** (Nr. 80). Einfarbige Wochensäulen mit Ziellinie; ohne Makro-Stapel, ohne Durchschnitt, ohne Wochenumschalter. |
| Fortschritt: Wöchentliche Energie | **fehlt** (Nr. 81). |
| Fortschritt: BMI | **fehlt** (Nr. 83, 84). |
| Fortschritt: Fortschrittsfotos | **fehlt** (Nr. 78, 79). In der neuen Seite nicht eingebunden. |
| Profil-Unterseiten | Vorhanden: Meine Angaben (Name, Geschlecht, Geburtsjahr, Größe, „Fragen neu beantworten“), Meine Ziele (Ziel und Tempo, Tagesziele), Erinnerungen, Apple Health, Abo, Export und Sicherung, Hilfe, Rechtliches, Alles löschen. Es fehlen: Einstellungen (Hell/Dunkel, Übertrag, Live-Aktivität), Sprache, Widgets, Gewichtsverlauf, Ringfarben, Freunde einladen (absichtlich), Familienabo, Feature anfragen. |

## Zur Frage „sieht das nicht eins zu eins aus“

Beim Aufbau und bei den Zahlen (Wochenleiste, Kalorien-Karte, drei Kacheln, Fortschritt mit Gewichtskurve) ist die nahe Fassung erkennbar angelehnt.
Beim Aussehen im Detail gibt es zwei Gründe, warum es nicht eins zu eins wirkt:
- Mehrere Seiten stecken noch im Stil der alten Oberfläche (Foto-Ergebnis `MealResultView`, Mahlzeit-Detail `MealDetailView`, Mengen-Blatt `PortionSheet`, Bezahlseite und Fragebogen aus dem Kern, Plan nach dem Fragebogen). Sie nutzen die Schrift- und Kartenregeln von `GPText`/`Card`, nicht `SurfaceStyle`.
- Die Mittelpunkte der Cal-AI-Startseite (Wisch-Karten, Tagesscore, Wasser, Serie, Training in der Liste) fehlen.
Die Stufe-2-Verfremdung (`SurfaceStyle.stage2`) ist noch eine Kopie von Stufe 1; das Aussehen ändert sich dadurch nicht gegenüber gestern.

## Hinweise zur Zuverlässigkeit
- Alles stammt aus dem Quelltext, kein Lauf. Ob eine Seite im Stil „ähnlich“ aussieht, ist aus dem Code abgeleitet (Aufbau, Elemente), nicht aus Bildschirmfotos verglichen.
- Das Cal-AI-Inventar sagt selbst, dass Kopfzeilen und Menüleiste im Video abgeschnitten waren; Nr. 45 und 49 sind teilweise erschlossen.
- „Wasser“, „Serie“ und „BMI“ fehlen teils aus Absicht von Niels oder aus Schutzgründen. Das ist hier als „fehlt“ gezählt, weil sie nicht auf der Liste „absichtlich anders“ stehen; ob sie nachgebaut werden, ist deine Entscheidung.
