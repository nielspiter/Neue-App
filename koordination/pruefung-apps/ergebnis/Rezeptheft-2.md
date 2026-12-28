# Rezeptheft (CookTab), Lauf 2 nach der Nachprüfung vom 28.12.

**Stand:** Zweig `claude/rezepte-leitbild`, Commit `728a185c0f34a6343257e66831233ec122ffabea`
**Prüfzweig:** `claude/pruef-rezeptheft2`, Commit `b6f834025fa342239e042c812dff205c8d38b6c2`
**Prüflauf (Bau, Tests):** 52202368454, gestartet, Ergebnis nicht abgewartet.
**Fotos:** 52199400648 läuft weiter, zeigt aber den Stand von Lauf 1. Neu und dort nicht zu sehen: der längere Satz unter „Alle Rezepte sichern“, der Zusatz bei unbekannter Portionenzahl, der Hinweis bei älteren Rezepten.
**Abgebrochen:** 52199355127 (Bau hatte noch nicht begonnen, kein Mac zugeteilt).

## Messung
Zeilen des Prüfers und eigene Zeilen wurden vor der Änderung geschrieben. Falsch gelesen am Stand von Lauf 1, danach:

| Liste | vorher | nachher |
|---|---|---|
| Zeilen des Prüfers | 25 von 25 | 0 von 23 |
| eigene Zeilen, 8 Sprachen | 39 von 53 | 0 von 48 |
| Zeiten | 28 von 40 | 0 von 40 |
| Temperatur oder Zeit als Zutat | 29 von 30 | 0 von 30 |
| unklar, aber still als sicher gelesen | 5 von 8 | 0 von 15 |
| fälschlich zusammengezählt | 10 von 13 | 0 von 13 |

**Nach der ersten Messung geänderte Erwartungen** (deshalb andere Gesamtzahlen):
- Sieben Mengen mit Schrägstrich („4/5 cucchiai“, „5/6 Tomaten“, „8/10 olive“ …): erst als Spanne erwartet, jetzt als Rückfrage.
- „2 c. flour“: erst Tasse erwartet, jetzt bleibt „c.“ wörtlich stehen.
- „1/2 minuto“: erst 60, jetzt 30 Sekunden (echter Bruch).
- „3 min. gereifte Bananen“ gestrichen (Zeile mit Zeitangabe am Anfang gilt als Schritt).

Danach schrieb ich noch 26 weitere Zeilen. Sie zeigten eine Lücke derselben Art wie R1 („1 vaso y medio de agua“ still als 1); sie fragt jetzt nach.

**Grenze:** Alle eigenen Zeilen sind selbst geschrieben, und die Regeln wurden mit ihnen verbessert. 0 falsch heißt nicht, dass fremde Rezepte fehlerfrei gelesen werden.

**Linux:** 100 alte und 53 neuere Rechenproben ohne Fehler (Speicher und Timer mit Platzhaltern statt SwiftData), Übersetzungsprüfung in Ordnung. Nicht gerechnet: Ansichten, 41 alte Tests, der Datenschutz-Datei-Test und der Abgleich der Zutatenzahl (`zutaten.count`). Die Ansichten sind bisher nie auf einem Mac übersetzt worden.

## Je Punkt
Tests in `Tests/NachpruefungTests.swift`, wenn nicht anders genannt.

| Punkt | Änderung | Test |
|---|---|---|
| R1 | „und eine halbe“, „y media“, „e mezzo“, „et demie“, „e meia“, „en een half“, „i pół“, „and a half“ zählen auch nach der Einheit, ebenso „1 kg 500“. Bleibt danach ein Mengenrest stehen: Rückfrage. | testLinesOfTheReviewer, testOwnLines, testHalvesDouble (×2) |
| R2 | Nur 1/2, 1/3, 2/3, 1/4, 3/4, 1/8, 3/8, 5/8, 7/8, 1/5, 1/6, 1/16 sind Brüche; andere Mengen fragen nach. Vor Minuten gilt der kleinere Wert als Dauer („8/10 minuti“ = 8, „2/3 min“ = 2), nur 1/2 und 1/4 bleiben Brüche. Vor Stunden bleiben echte Brüche. | testTimes, testNeverSure |
| R3 | Steht eine Angabe mit Wörtern da, entscheidet nur sie. | testYieldWithWordsDecides |
| R4 | Zeilen, die mit Temperatur, Gasstufe oder Zeit beginnen, sind keine Zutat: nie umgerechnet, nie eingekauft. Aus Text oder Foto werden sie ein Schritt, bei Webseiten bleiben sie wörtlich in der Liste. | testTemperatureIsNoIngredient, testRealIngredientsStay, testHeatAndAllergyAreNeverBoughtOrScaled |
| K1 | Genannte Kürzel ergänzt, auch „250 gMehl“. „1 Msp.“ bleibt „1 Msp.“ (nur im Einkauf „1 Prise“). Ausnahme „c.“, siehe unten. | testLinesOfTheReviewer, testFewerNeedlessQuestions |
| K2 | glutenfrei, laktosefrei, vegan, „ohne“ trennen immer, auch nach „für“ und „nach Wunsch“. | testAllergyWordsAlwaysSeparate |
| K3 | „le jus d’un citron“ hat eine Menge, „l EL Senf“ fragt nach. | testLinesOfTheReviewer, testNeverSure |
| K4 | Alle genannten Zeiten; „3 Minuten 30 Sekunden“ ist ein Timer. | testTimes |
| K5 | „Als Textdatei ohne Fotos, Kochbücher und Plan. Zum Aufheben, nicht zum Zurückspielen.“, 8 Sprachen. | testBackupSentenceNamesWhatIsMissing |
| K6 | „Alle Daten löschen“ entfernt die Sicherungsdatei; ein neuer Export entfernt ältere. Der Test prüft das Entfernen, nicht den Knopf. | testBackupFileIsRemoved |
| K7 | Ältere eingelesene Rezepte mit 1 oder 2 Portionen zeigen einen Hinweis, bis sie einmal unter „Bearbeiten“ gesichert wurden. Gespeicherte Werte bleiben unverändert. | testOldGuessedServingsAreMentioned |
| K8 | Rezeptseite nennt „Bearbeiten“ als Ort zum Nachtragen. | nur Übersetzungsprüfung, kein eigener Test |
| K9 | „Für eine Springform (26 cm)“ ist eine Angabe, keine Zutat. | testYieldWithNumberWord |
| K10 | Allergiehinweise bleiben wörtlich stehen und werden nicht eingekauft. | testAllergyNoteIsNoIngredient |
| K11 | Mehligkochende Kartoffeln stehen beim Gemüse. | testFlouryPotatoesAreVegetables |
| K12 | Die vier genannten Rückfragen entfallen. | testFewerNeedlessQuestions |

## Geänderte alte Tests (`ZeilenTests.swift`)
- Neue Erwartung: „1 Msp. Muskat“ (Msp. statt Prise), „Farina 00 250 g“ (250 g), „le zeste d’un citron“ (1), „un etto di prosciutto“ (100 g).
- Von „unsicher“ zu „gelesen“: „evtl. 2 EL Zucker“, „eventuell 1 Chili“; „Farina 00 250 g“ aus „unsicher“ entfernt.
- „12/15 Minuten“ steht nicht mehr unter „kein Timer“: gleiche Form wie „8/10 minuti“.
- Sechs neue unsichere Zeilen ergänzt; die Mindestzahl 200 blieb.

## Entscheidungen
- Mengen mit ungewöhnlichem Schrägstrich fragen nach: „5/6 cup“ kann auch ein echter Bruch sein.
- „2 c.“ bleibt wörtlich: auf Englisch Tasse, auf Französisch oder Spanisch oft Löffel. „T“, „t“ und „C“ ohne Punkt gelten als amerikanische Kürzel.
- „500 g Tomaten und eine halbe Zwiebel“ fragt jetzt nach, weil zwei Zutaten in einer Zeile stehen.

## Offen
- Ergebnis von 52202368454 und Fotos des neuen Stands.
- Der Hinweis aus K7 kann auch bei älteren Rezepten erscheinen, deren 1 oder 2 Portionen stimmten.
- „5 min 30“ ohne Einheit dahinter wird als 5 Minuten gelesen.
