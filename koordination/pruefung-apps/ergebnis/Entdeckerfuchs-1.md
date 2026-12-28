# Entdeckerfuchs, Bau 1 (28.12.2026): N1–N8 und K1–K8

**Stand:** `claude/pruefung-entdeckerfuchs`, Commit `01e43259eb165d32f4c8bf8893f823e62b876ede` (vorher `a98edd95291cbc61b3d9b7f8c7ba9d3bbbed32f2`).
**Prüfzweig:** `claude/pruef-entdeckerfuchs1`, Commit `cc02078e3cbacbc1916eab927affff0f40737c38` (nur Läufer, Zeitgrenze und App-Liste anders).
- Prüflauf (Bau und Tests): Lauf **52217192691**
- Voller Fotosatz (93 Fotos, 2 Teile): Lauf **52217191115**
- Beide liefen bei der Übergabe noch, das Ergebnis kennt dieser Bericht nicht. Fotos hat noch niemand angesehen.

**Hier geprüft (Linux):** die reine Logik ohne Oberfläche, 29 Testfunktionen ohne Fehler. Übersetzungen OK. Proxy-Tests 167 von 167 in einer Arbeitskopie.
**Nicht geprüft:** Oberfläche, Speicher (SwiftData), Kern-Anbindung und PrivacyInfo im Bündel. Die Ansichten sind bisher nur auf Schreibfehler gelesen, nicht übersetzt.

## Zahlen vorher und nachher
Die KI meldet in jedem Fall „keine Gefahr“, Art „Ding“. Alle acht Sprachen zusammen.

| Liste | vorher | nachher |
|---|---|---|
| 135 gefährliche Dinge × 8: Warnung erscheint | 0 von 1080 | 1080 von 1080 (erster Durchgang 1077) |
| 86 harmlose Dinge × 8: keine Warnung | 688 von 688 | 688 von 688 (erster Durchgang 682) |
| 14 riskante Sätze × 8: weggelassen | 24 von 112 | 112 von 112 |
| 10 harmlose oder warnende Sätze × 8: bleiben | 72 von 80 | 80 von 80 |

**Lesehilfe:** Die Dinge-Listen standen vor der App-Liste. Danach wurde an ihnen nachgebessert, die Endzahl ist also geschönt; ehrlicher ist der erste
Durchgang. Die Satz-Listen entstanden erst nach der Sperre. Von 28 freier formulierten Sätzen rutschten zuerst 20 durch, nach dem Verschärfen
nur noch „Zähl die Punkte auf dem Rücken“ (harmlos).

## Je Punkt
Tests stehen in `Tests/SafetyTests.swift`, Listen in `Tests/SafetyLists.swift`.

| Punkt | Änderung | Test |
|---|---|---|
| N1 | Warnliste am Gerät (`HazardWords.swift`) für Dinge und Essen, 8 Sprachen, auch für zweite Vermutung und Merkmale. Umbenennen lockert nie. Geraten, unbekannt, selbst benannt: „Erst einen Erwachsenen fragen. Nicht anfassen, nicht essen.“ | `testDangerousThings…`, `testHarmlessThings…`, `testWarningSurvivesRenaming…`, `testGuessedAndUnknown…` |
| N2 | Aufgaben nur aus fester Liste (`Tasks.swift`), je Alter, Art und Gefahr; KI-Aufgabe wird immer gelöscht. Das iPhone wählt, die KI gar nicht. Satz-Sperre (`ContentGuard.swift`) auch für Gegenfrage, zweite Vermutung und Namen. Bei Funden mit Warnung fallen Sätze weg, die das Kind ansprechen | `testNoTaskFromTheAI…`, `testTasksFitAge…`, `testFixedTasksPass…`, `testRiskySentences…`, `testExplanationsOfRiskyFinds…`, `testQuestionsNever…`, `testReassuringNames…` |
| N3 | Tages- und Monatsaufgaben je Alter. 3–5 nur drinnen, ohne Räder, Strom, Metall, Kleines, Fliegendes. „Zusammen mit einem Erwachsenen. Nur anschauen.“ steht dabei und wird vorgelesen | `testLittleOnes…`, `testEveryTaskNames…`, `testARealCar…` |
| N4 | Im Bau „Vielleicht: …“ oder „Unbekannter Fund“, dazu Sicherheit und „Das stimmt nicht“. Nach „Nein“ wird der alte Name nicht gespeichert. Geratenes nie im Quiz | `testGuessesStay…`, `testGuessesNeverEnter…` |
| N5 | Ohne KI-Adresse eigene Seite „Der Fuchs kann gerade nicht schauen“, vor der Zustimmung. Kein Beispiel, nichts gespeichert oder gezählt | `testNoExample…`, `testNothingIsAnalysed…` |
| N6 | Ober- und Unterbegriffe nie zusammen, neues KI-Feld `group`. Zu wenig eindeutige Antworten: keine Frage | `testBroaderWords…`, `testQuizItemsPoint…` |
| N7 | C617.1 und Geräte-Kennung in `PrivacyInfo.xcprivacy` | `testPrivacyManifest…` |
| N8 | Zustimmung nennt runden Ausschnitt mit Hintergrund und was auf dem iPhone bleibt; Verweis zur Datenschutzseite | `testConsentSays…` |
| K1 | „Noch einmal“ schickt den eingetippten Namen mit, kostet keine Entdeckung | `testRetryKeepsTheHint` |
| K2 | Fehlversuche der Elternsperre bleiben gespeichert | `testReopeningTheGate…` |
| K3 | Geratenes und allgemeine Namen („Käfer“) werden nicht zusammengelegt | `testTwoGuesses…` |
| K4 | Pilz: nicht anfassen und nicht essen; Schutzsatz gleich nach dem Namen vorgelesen | `testMushroom…` (Vorlese-Reihenfolge ohne Test) |
| K5 | Verneinte Warnungen bleiben stehen | `testWarningsAndPlainFacts…` |
| K6 | Doppelte Antworten ungültig; Ablehnungen spricht nur die App | `testDoubleAnswers…`, `testRefusals…` |
| K7 | Datenschutzseite in 8 Sprachen, „Bau“ statt „Album“ | kein Test (liegt nicht in der App) |
| K8 | Elternbereich sagt: ein Bau für die ganze Familie | kein eigener Test |

**Zwei alte Tests geändert, beide strenger:** Pilz jetzt „nicht anfassen und nicht essen“ statt „nicht anfassen“; umbenannter Fund jetzt „erst fragen“ statt
„nicht anfassen“. Entfernt wurde kein Test.

## Entscheidungen
- Von der Familie benannte Funde gelten als ungeprüft und tragen „Erst einen Erwachsenen fragen“, auch der umbenannte Teddy.
- Kein eigener Bau je Kind (K8): das wäre eine Neugestaltung, darum der ehrliche Satz.
- Neue Bildschirmfoto-Schalter (`-shotFind`, `-shotGuess`, weitere Werte für `-shotCamera`) wirken nur in Test-Fassungen.

## Offen
- **Vor dem Hochladen zu veröffentlichen: Rezept `kids`** (`proxy/src/recipes/kids.ts` samt Test geändert, sonst nichts am Proxy). Die App ist auch für Antworten
  der alten Fassung ausgelegt; dann fehlt nur der Oberbegriff im Quiz (Hund/Dackel).
- Datenschutzseite: Name und Anschrift trägt der Inhaber ein. App-Store-Angaben um „Geräte-ID“ ergänzen.
- Grenzen: Eine Wortliste kennt nicht jedes Wort und nicht jede Umschreibung. Artnamen wie „Spatz“ oder „Mohn“ erkennt sie nicht; dort zählt die Art
  (Tier, Pflanze), die die KI meldet. „Erdnussbutter“ auf Englisch löst „erst fragen“ aus.
- Die sechs neuen Sprachen hat kein Muttersprachler gegengelesen.
- Kern: nicht geändert, keine neuen Fehler gefunden.
