# Abgleich Cal AI (Inventar) gegen die neue Oberfläche von GainPlate, neu gezählt

Stand: 6.12.2026, Code-Stand `580957e7`. Nur gelesen, nichts im Repo geändert.
Methode genau wie `abgleich-calai-5-12.md`: Quelle Cal AI = `calai-bildschirm-inventar.md` (109 Bildschirme), Quelle GainPlate = Quelltext
(`Apps/GainPlate/Sources`, besonders `Views/New*`, `RootView`, `MealResultView`, `HelpCenterView`, `OwnDishViews`, `OwnFoodViews`) und Kern `Packages/PhotoCore`.
Es wurde kein Lauf auf dem iPhone ausgewertet, alles stammt aus dem Code. Was ich im Code nicht gefunden habe, zählt als „fehlt“.
Strenge: „ähnlich“ nur, wenn Aufbau und Ablauf klar dem Inventar entsprechen. Im Zweifel die schlechtere Stufe.

Kurzschreibweise: **ähnlich** = vorhanden, ähnlich. **anders** = vorhanden, sieht deutlich anders aus. **fehlt**. **absichtlich** = absichtlich anders (nicht nachgebaut, zählt nicht als Lücke).

## 1. Zählung

| Stufe | 5.12. | 6.12. |
|---|---|---|
| vorhanden, ähnlich | 26 | **43** |
| vorhanden, sieht deutlich anders aus | 28 | **35** |
| fehlt | 35 | **11** |
| absichtlich anders | 20 | **20** |
| **Summe** | 109 | **109** |

Nachzubauen sind 109 minus 20 = **89** Bildschirme (wie am 5.12.).

- (a) Anteil „vorhanden“ (ähnlich + anders) an den 89: 78 von 89 = **87,6 %** (am 5.12.: 60,7 %)
- (b) Anteil „vorhanden, ähnlich“ an den 89: 43 von 89 = **48,3 %** (am 5.12.: 29,2 %)

Nach Bereich (Nummern aus dem Inventar):

| Bereich | ähnlich | anders | fehlt | absichtlich |
|---|---|---|---|---|
| Einstieg, Fragebogen, Plan, Konto (1–32) | 10 (vorher 8) | 4 (3) | 7 (10) | 11 (11) |
| Bezahlseite und System (33–38) | 4 (4) | 1 (1) | 0 (0) | 1 (1) |
| Startseite (39–48) | 2 (1) | 7 (2) | 1 (7) | 0 (0) |
| Erfassen und Ergebnis (49–74) | 14 (8) | 12 (13) | 0 (5) | 0 (0) |
| Fortschritt (75–84) | 6 (1) | 3 (3) | 1 (6) | 0 (0) |
| Gruppen (85–90) | 0 (0) | 0 (0) | 0 (0) | 6 (6) |
| Profil, Web, Rest (91–109) | 7 (4) | 8 (6) | 2 (7) | 2 (2) |
| **Summe** | **43** (26) | **35** (28) | **11** (35) | **20** (20) |

Einordnung: Die Startseite ist jetzt in der Form da (Wisch-Karten, Umschalter, Wasser, Training in der Liste), aber nur ein Teil davon sieht „ähnlich“ aus.
Von den 10 Startseiten-Bildschirmen sind 9 vorhanden, aber nur 2 ähnlich. Die Fortschritt-Seite steht bei 9 von 10 vorhanden, 6 ähnlich.
Größte offene Punkte sind jetzt nicht mehr „es gibt es gar nicht“, sondern „es sieht anders aus“ (35 Bildschirme) und die Bedeutung hinter den Zahlen
(Training erhöht das Tagesziel nicht, keine Punktzahl, keine Serie).

## 2. Neu dazugekommen seit 5.12. (mit Inventar-Nummer und Code-Datei)

**Von „fehlt“ zu „ähnlich“ (10: 19, 20, 40, 59, 65, 78, 82, 83, 100, 102)**

| Nr. | Bildschirm | Wo im Code | Aufgabe |
|---|---|---|---|
| 19 | Ernährungsform | `NewQuestionnaire.swift` (id `diet`, Klassisch/Pescetarisch/Vegetarisch/Vegan) | D41 |
| 20 | Was möchtest du erreichen? | `NewQuestionnaire.swift` (id `wishes`, Mehrfachwahl, vier Wünsche) | D41 |
| 59 | Meine Lebensmittel (Reiter, Leerzustand, Anlegen-Knopf) | `Views/NewSearchSheet.swift` (`foodsContent`, `createRow`) | D25 |
| 65 | Bestandteil per Strichcode zu eigener Mahlzeit | `Views/OwnDishViews.swift` mit `FoodLookupSection` (Kamera-Scanner) | D25 |
| 82 | Änderungen im Energieverbrauch (3 bis 90 Tage) | `Views/NewProgressView.swift` (`energyCard`) | D68 |
| 83 | BMI-Karte (Zahl, Einstufung, Farbleiste) | `Views/NewProgressView.swift` (`bmiCard`, nur mit Gewichtszahlen, im Schutzfall aus) | D28 |
| 78 | Fortschrittsfotos (Karte mit „Foto hinzufügen“) | `Views/NewProgressView.swift` bindet `ProgressPhotosCard` ein | D29 |
| 100 | Gewichtsverlauf (Liste Datum, Gewicht) | `WeightLogView`, Knopf „Alle Wiegungen“ in `NewProgressView` | D32, D88 |
| 40 | Umschalter übrig / gegessen (Antippen der Kalorienzahl) | `Views/NewTodayView.swift` (`showsEatenBig`) | D23 |
| 102 | Widgets-Seite (Vorschau, „Wie hinzufügen?“) | Profil → Einstellungen → Widgets (`NewProfileView` `.settings`, `AppDataScreen` `.widgets`, `WidgetShowcase`, `WidgetSetupSteps`) | D31 |

**Von „anders“ zu „ähnlich“ (7: 56, 60, 68, 70, 77, 80, 98)**

| Nr. | Bildschirm | Wo im Code | Aufgabe |
|---|---|---|---|
| 68 | Kurzanleitung vor dem ersten Foto (3 Seiten, einmalig) | `Views/NewPhotoIntroView.swift` | D54, D82 |
| 70 | Barcode-Einweisung mit „Alles klar“ (einmalig) | `Views/NewBarcodeFlowView.swift` (`introSeen`) | D64 |
| 77 | Gewichtsveränderungen 3/7/14/30/90 Tage/gesamt | `NewProgressView.swift` (`changesCard`) | D50, D67 |
| 80 | Durchschnittliche Tageskalorien (Makro-Stapel, Durchschnitt, Wochen-Umschalter Diese/Letzte/vor 2/vor 3) | `NewProgressView.swift` (`weekCard`, `weekChart`) | D28, D63, D72 |
| 98 | Apple Health: 3-Schritt-Anleitung mit Knopf zu den iPhone-Einstellungen | `Views/HealthViews.swift` (`HealthSettingsView`) | D65 |
| 60 | Meine Mahlzeiten (Reiter mit „Mahlzeit erstellen“) | `Views/NewSearchSheet.swift` (`dishesContent`) | D25 |
| 56 | Gespeicherte Lebensmittel (Leerzustand mit Symbol, Plus-Zeile öffnet Reiter) | `NewSearchSheet.swift` (`savedContent`), `NewEntryChoice.swift` (`.saved`), `NewEntrySheet.swift` | D62, D78 |

**Von „fehlt“ zu „anders“ (vorhanden, aber sieht deutlich anders aus), 14 Stück**

| Nr. | Bildschirm | Wo im Code | Aufgabe | Was noch anders ist |
|---|---|---|---|---|
| 46 | Karte 2 Mikronährstoffe | `Views/NewTodayPages.swift` (`microPage`), `NewTodayMicros.swift` | D22 | Ballaststoffe, Zucker, Salz als Zahlen ohne Ringe; kein Gesundheitswert |
| 47 | Karte 3 Aktivität + Wasser | `NewTodayPages.swift` (`waterPage`) | D22 | nur Wasser; keine Schritte, kein „Verbrannte Kalorien“, kein Health-verbinden |
| 48 | Wasser-Blatt | `NewTodayPages.swift` (`NewWaterAmounts`) | D24 | Schnellknöpfe 250/500/750 ml auf der Karte, kein Blatt, kein Zahlfeld |
| 41 | Blatt Tagesscore | `Views/NewDaySheet.swift` | D30 | Tagesübersicht mit Ringen, bewusst ohne Punktzahl |
| 42 | Erklärseite Tagesscore | `Views/NewRingsExplainedView.swift` | D33 | erklärt Ringfarben, keine 0–100-Stufen; nur über die Tagesübersicht erreichbar |
| 55 | Startseite mit Training | `NewTodayView.swift` (`ExerciseRow`) | D26 | Training steht in der Liste; Tagesziel steigt nicht (D7 offen) |
| 64 | Mahlzeit erstellen | `Views/OwnDishViews.swift` (`OwnDishEditor`), erreichbar über `NewSearchSheet` | D25 | Formular der alten Oberfläche mit vielen Zusatzfeldern, ohne Summenkopf |
| 67 | Lebensmittel anlegen | `Views/OwnFoodViews.swift` (`OwnFoodEditor`), direkt aus Reiter und leerem Treffer | D25, D106 | eine lange Formularseite statt zwei Seiten |
| 94 | Einstellungen | `NewProfileView.swift` (`.settings`: Einheiten, Widgets, Aufbau von Heute) | D31 | kein Hell/Dunkel, keine Abzeichenfeiern, keine Live-Aktivität, kein „Verbrannte kcal“, kein Übertrag |
| 95 | Sprache | `NewProfileView.swift` (`NewProfileSubpage`, `showsLanguage`) | D43 | öffnet die iPhone-Einstellungen, keine eigene Liste in der App |
| 101 | Ringfarben erklärt | `NewRingsExplainedView.swift` | D33 | Seite da, aber nicht im Profil, nur aus der Tagesübersicht |
| 79 | Datenschutz-Seite vor Fortschrittsfotos | `ProgressPhotosCard.swift` (Hinweis `photos.private`) | D29 | nur ein Hinweistext, keine eigene Seite |
| 84 | BMI-Erklärung | `NewProgressView.swift` (`bmiCard`, Satz `ns.bmi.note`) | D28 | nur ein Satz in der Karte, keine Legende mit Grenzwerten |
| 25 | Mitteilungs-Vorschau | `MealResultView.swift` (`rem.ask`), `ReminderPreviewCard.swift`; auch auf Seite Erinnerungen | D48, D89 | Vorschau-Karte vor dem iPhone-Dialog, aber nach dem ersten Foto statt im Fragebogen |

**Von „anders“ zu „anders“, aber näher gekommen (zählt nicht):** 49 Plus-Blatt (Zeile „Gespeichert“, D78), 52/53 Training (Eigener Wert D52, Bestätigung mit Ring D74, nicht änderbar danach),
57 Suche (Reiter D25, noch keine Vorschlagsliste, keine Knöpfe über der Tastatur), 61/62 Mengen-Blatt (großer Kopf D34/D75, ½/1/1½/2-Knöpfe D53, Plakette D56, noch kein Zahlfeld Anzahl und kein Bruchteil/Dezimal-Umschalter),
63 Kalorien ändern (Kopf antippen springt zu den Werten D55, ohne „Zurücksetzen“), 74 Eintrag-Detail (Kopf `NewMealSummaryHeader`, Hintergrund D70, noch Formular), 75 Fortschritt oben („Nächstes Wiegen“ D51, Zielzeile D101; Serie und Abzeichen fehlen),
1 Willkommen / 16 Tempo / 30 Plan („Werte jetzt anpassen“ D42, Karten D71, Mikronährstoffe und „Deine Angaben“ fehlen noch).

**Gleich geblieben:** 4, 5, 6, 10, 11, 13, 14, 28 (jetzt mit Prozentzahl D60), 35–38, 39, 50, 54, 58, 66, 69, 71, 72, 73, 76, 93 (+ Ernährungsform D44), 99, 107, 109 bleiben „ähnlich“ (kurz gegengeprüft, Dateien wie am 5.12.).
43, 44 (jetzt mit Themen-Knöpfen D61, aber ohne aufklappbare Fragen), 34, 91, 97, 103, 105, 106 bleiben „anders“.

## 3. Liste „fehlt“ (11 Bildschirme), nach Wichtigkeit

**Startseite**
1. Nr. 45 Blatt „Serie und Abzeichen“ (Flamme im Kopf, Abzeichen-Wand). Serie ist ausgeschaltet (`NewProgressSummary.showsStreaks = false`), `BadgeGrid` kommt nur in der alten Seite (`ProgressAreas`) vor.

**Fortschritt**
2. Nr. 81 „Wöchentliche Energie“ (Verbrannt, Aufgenommen, Bilanz je Tag). Hängt an D7 (Schritte und Verbrauch auf Heute).

**Profil**
3. Nr. 96 Familienabo. Nicht gefunden.
4. Nr. 104 „Feature anfragen“. Nicht gefunden.

**Einstieg und Fragebogen**
5. Nr. 23 „Verbrannte Kalorien zum Tagesziel hinzufügen?“ (D47, bewusst offen bis Niels Frage 7 beantwortet; steht auch hinter Nr. 55 und 94).
6. Nr. 18 „Was hält dich ab?“.
7. Nr. 3 Vorname im Fragebogen (geht im Kern nicht, steht erst unter Profil → Meine Angaben).
8. Nr. 2 Sprachauswahl am Einstieg.
9. Nr. 8 „Schon andere Kalorien-Apps probiert?“.
10. Nr. 12 Trainer/Ernährungsberatung ja/nein.
11. Nr. 15 Bestätigungsseite „[Ziel] [X] kg beginnt mit einem Plan“.

## 4. Liste „sieht deutlich anders aus“ (35), mit dem, was noch fehlt

| Nr. | Bildschirm | Was noch anders ist |
|---|---|---|
| 1 | Willkommen | Standbild statt Vorführ-Animation |
| 16 | Wöchentliches Tempo | drei Auswahlzeilen statt Zahl mit Schieber und Kasten „erreichst du in …“ |
| 25 | Mitteilungs-Vorschau | nach dem ersten Foto statt im Fragebogen |
| 30 | Fertiger Plan | Werte nur über Knopf „Werte jetzt anpassen“; keine Mikronährstoffe, keine Zusammenfassung „Deine Angaben“, keine Vorteile-Liste |
| 34 | Bezahlseite Seite 2 | keine eigene Seite, Zeitleiste auf der einen Seite |
| 41 | Blatt Tagesscore | Tagesübersicht ohne Punktzahl (Absicht, Schutz vor Druck) |
| 42 | Erklärseite Tagesscore | erklärt Ringfarben, keine Stufen |
| 43 | „Science behind the app“ | Quellenliste in der App statt Webseite |
| 44 | FAQ | Hilfe-Zentrum mit Themen-Knöpfen, keine aufklappbaren Fragen |
| 46 | Karte 2 Mikronährstoffe | Zahlen ohne Ringe, kein Gesundheitswert |
| 47 | Karte 3 Aktivität + Wasser | nur Wasser; Schritte und Verbrannte Kalorien fehlen |
| 48 | Wasser-Blatt | Schnellknöpfe auf der Karte; kein Blatt, kein Zahlfeld |
| 49 | Plus-Menü | breite Zeilen statt Kacheln |
| 51 | Training: Art wählen | 7 Chips; „Beschreiben“ fehlt, „Manuell“ nur als Feld „Eigener Wert“ |
| 52 | Training: Intensität + Dauer | Dreier-Umschalter und Schritt-Knopf statt Schieber und Chips |
| 53 | Ergebnis Training | Ring und Richtwert nach dem Speichern, kcal danach nicht änderbar |
| 55 | Startseite mit Training | Zeile in der Liste da, Tagesziel steigt nicht |
| 57 | Suche (Start) | keine Vorschlagsliste, kein „Manuell hinzufügen“/„Sprachprotokoll“ über der Tastatur |
| 61 | Lebensmittel-Detail | Mengen-Blatt (Formular), nicht wischbar, kein „Weitere Nährwertangaben“ |
| 62 | Portion ändern | Knöpfe ½/1/1½/2 und Gramm statt Zahlfeld mit Bruchteil/Dezimal |
| 63 | Kalorien von Hand ändern | Antippen des Kopfs führt zum Feld, kein „Zurücksetzen“ |
| 64 | Mahlzeit erstellen | Formular der alten Oberfläche |
| 67 | Lebensmittel anlegen | eine lange Formularseite |
| 74 | Eintrag-Detail | Formularseite, keine Umschalter Serving/g/oz |
| 75 | Fortschritt oben | Serie und Abzeichen fehlen |
| 79 | Datenschutz-Seite Fortschrittsfotos | nur Hinweistext |
| 84 | BMI-Erklärung | nur ein Satz |
| 91 | Profil oben | Liste aus Karten mit Erklärsatz, keine Gruppen |
| 94 | Einstellungen | nur Einheiten, Widgets, Aufbau von Heute, Sprache; kein Hell/Dunkel, Übertrag, Live-Aktivität |
| 95 | Sprache | öffnet iPhone-Einstellungen |
| 97 | Ziele und Tracking (Liste) | verteilt auf drei Zeilen; „Gewichtsverlauf“ und „Ringfarben“ nicht dort |
| 101 | Ringfarben erklärt | nur aus der Tagesübersicht erreichbar, nicht aus dem Profil |
| 103 | Support und Rechtliches | „Feature anfragen“ und „Daten synchronisieren“ fehlen |
| 105 | Support-E-Mail | Link zur Support-Webseite, kein Mail-Entwurf |
| 106 | PDF-Bericht | „Arztbericht“ im Export, kein E-Mail-Feld |

## 5. Absichtlich anders (20, unverändert)

7, 9, 17, 21, 22, 24, 26, 27, 29, 31, 32, 33, 85, 86, 87, 88, 89, 90, 92, 108 (Begründungen wie in `abgleich-calai-5-12.md`, Abschnitt 3b).

## 6. Wo ich unsicher war (im Zweifel die schlechtere Stufe genommen)

- Nr. 46 (Mikronährstoffe-Karte): Aufbau (Wisch-Karte, drei Werte) passt, aber ohne Ringe und ohne Gesundheitswert. Als „anders“ gezählt. Wer großzügig zählt, macht daraus „ähnlich“ (+1).
- Nr. 53 (Ergebnis Training): Ring und Richtwert sind da, der Stift zum Ändern danach nicht. „anders“.
- Nr. 61 (Lebensmittel-Detail): Inhalt (Kalorien groß, Makros, Ballaststoffe, Zucker, Salz, Eintragen-Knopf) ist da, aber als Formular-Blatt. „anders“.
- Nr. 64, 67 (eigene Mahlzeit, eigenes Lebensmittel): Wege sind jetzt direkt erreichbar, die Seiten sind aber noch das alte Formular. „anders“.
- Nr. 98 (Apple Health), 100 (Gewichtsverlauf), 102 (Widgets): als „ähnlich“ gezählt, obwohl der Weg dorthin ein anderer ist (Health: Schalter plus Anleitung; Gewichtsverlauf: aus Fortschritt statt aus Profil; Widgets: unter Einstellungen). Strenger gezählt wären es „anders“ (−3 bei ähnlich).
- Nr. 78 (Fortschrittsfotos) „ähnlich“: Karte mit Hinzufügen-Knopf und Hinweis ist da, die Illustration und die eigene Datenschutz-Seite (79) nicht.
- Nr. 65 (Strichcode-Bestandteil) „ähnlich“: der Scanner liegt im Suchabschnitt des Gericht-Formulars (`FoodLookupSection`), nicht als eigener „Artikel hinzufügen“-Knopf; ich habe nicht jede Zeile des Ablaufs im Code nachverfolgt.
- Nr. 19 (Ernährungsform): vier Auswahlen statt sechs. Nr. 20: vier Wünsche, Wortlaut eigen. Beide als „ähnlich“.
- Nr. 44 (FAQ): Themen-Knöpfe sind da (D61); aufklappbare Fragen habe ich im Code nicht gefunden, daher „anders“.
- Alles stammt aus dem Quelltext, kein Lauf und kein Bildschirmfoto-Vergleich. Ob die ausgelieferte TestFlight-Fassung mit `NewSurface.isOn` startet (laut Verlauf „ab Werk ein“), habe ich nicht geprüft.
- Die Fotolauf-Befunde (D162–D170) und die Prüf-Dateien der Fotoläufe habe ich nicht neu ausgewertet. Die Datei `qa/testfotos/wertung_teller_gainplate.json` wurde nicht geöffnet.

## Was außer Bildschirmen bis zur einreichbaren Fassung offen ist (Ergänzung GainPlate-Strang, 6.12.)
- Stufe 1 fertig machen: 11 fehlende und 35 „anders“ gezählte Bildschirme. Bei einigen davon fehlt eine Antwort von Niels (D7 Wöchentliche Energie, D20, D47 und Frage 7 zu verbrannten Kalorien).
- Stufe 2 „Verfremdung“: Sie beginnt erst nach Niels' Ja und macht etwa 10 bis 20 % der Oberflächenarbeit aus.
- Schutzprüfung: Alter 18+, Essstörungs-Hilfe, Hinweise, Zustimmung zur KI und die Freigaberegel der Messlatte. Das wird erst an der fertigen Fassung geprüft.
- Bezahlseite und Grenzen: Daran wird erst ab 12.12. gearbeitet. Die Preise stehen fest (31,99 € im Jahr, 8,99 € im Monat).
- Test auf dem iPhone: Eine TestFlight-Runde mit der neuen Oberfläche muss Niels selbst durchklicken. Danach kommen die Nacharbeiten.
- Store-Texte und Bilder: Die Texte sind vorbereitet. Die Bildschirmfotos kommen erst nach Stufe 2.

## Ehrliche Gesamtzahl
- Bildschirme: Ein „ähnlich“ zählt voll, ein „anders“ zählt halb. Das ergibt (43 + 17,5) / 89 = **ca. 68 %**.
- Ganze App bis zur einreichbaren Fassung: Hier sind Stufe 2, Schutzprüfung, Bezahlseite und der iPhone-Test eingerechnet. Das ergibt **ca. 60 %**. Das ist eine Schätzung, keine Messung.
