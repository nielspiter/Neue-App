# Haarbild · Bau-Lauf 3 · 28.12.2026

**Stand:** Zweig `claude/pruefung-haarbild`, Commit `5c66a9daa420749a8a8962b616cd8c191bf75ccc` (vorher `77cb4448834de5865f5092ea3ca00a2ad47195c4`).
Kern `Packages/PhotoCore`, Vermittler und Vergleichsschwellen unverändert. Es bleibt bei drei Gratis-Checks.

## Prüflauf
- Prüfzweig `claude/pruef-haarbild3`, Commit `f2386eb00750c0110ded6feeaf4bf3314e7a2276` (App-Stand wie oben, macos-26-intel, nur Haarbild).
  - **Bau und Tests: Lauf 52266974216**, gestartet, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52266973221**, gestartet, Ergebnis offen. Keine Fotos gesehen.
- 52221095467 und 52221104145 abgebrochen: Bei beiden stand der App-Bau noch in der Warteschlange, also gibt es daraus keine Baufehler.
- **Linux:** alle Logik-Tests (8 neue in `Tests/PraxisTests.swift`) mit dem echten Quelltext und einem kleinen XCTest-Ersatz, 0 Fehler. 16 Änderungen einzeln
  zurückgebaut, jedes Mal scheitert ein Test. Alle zusammen brauchen ohne Optimierung 19 Sekunden Rechenzeit.
- `check_strings.py`: Übersetzungen OK (dazu die Warnung zu 10 Texten über Fotos auf dem Gerät, nicht bearbeitet).
- **Die Ansichten (SwiftUI) sind weiter nirgends übersetzt**, nur auf Schreibfehler geprüft. `DataSheetTests` lief noch nicht.

## Je Punkt
| Punkt | Änderung | Test |
|---|---|---|
| **N8** | „Mehrere Checks zeigen weniger Haar. Lass die Ursache in einer Hautarztpraxis klären, bei plötzlichem oder starkem Ausfall bald.“ steht immer an Ergebnis, Heute, Vergleich, Einzelansicht und bei zwei Checks im Großen. Auch wenn ein anderer Bereich dichter wurde oder das neueste Foto unsicher ist. | `testEveryLossNamesTheDermatologistEverywhere`: acht Arten von „lichter“ x jeder Ort x acht Sprachen |
| **N8** | Ab 3 Punkten „deutlich lichter“, in Überschrift, Bereichen und PDF. | `testThreePointsAreCalledClear` |
| **K14** | Das Startbild wird am Mittel aller späteren Checks gemessen (ab 1,5 Punkten). Dann heißt es „Noch kein sicherer Unterschied“, kein Abzeichen, und der Rat spricht von plötzlichem oder starkem Ausfall. | `testAJumpAfterTheStartEarnsNoBadge` (Beispiel des Prüfers) |
| **K15** | Ausweg im Text: das misslungene erste Foto unter „Vergleich“ öffnen und bei „Stimmt etwas nicht?“ einen Grund wählen, dann gilt das nächste gute Foto. | derselbe, dazu `testMarkingTheFirstPhotoStartsFromTheSecond` (der Weg wirkt) |
| **K16** | Nach einem einzelnen Neubeginn „damals/jetzt“ erst ab 3 Punkten. „Neues Startbild“ statt „Startbild“. | `testARestartNeedsThreePointsForThenAndNow` |
| **K17** | Planseite vor dem ersten Check: Preis-Satz plus „Ein sicherer Vergleich ist frühestens ab dem vierten Check möglich …“ (derselbe Text wie auf der Bezahlseite). | `testTheOfferNamesTheFourthCheckBeforeTheFirst` |
| **K11** | Starker Ausfall wird in acht Sprachen erkannt, „coçar“ auch. „Fotos auf einmal gemacht“ zählt nicht mehr. Die Beschwerde heißt jetzt „plötzlicher oder starker Ausfall“. | `testHeavyLossIsRecognisedAndPhotosAtOnceAreNot` |
| **„Nicht sicher“** | „Das kommt oft vor. Jedes Foto fällt etwas anders aus, deshalb legt sich Haarbild erst fest, wenn mehrere Checks dasselbe zeigen.“ Darunter: „Was dein nächstes Foto besser macht: gleicher Ort, gleiches Licht, trockenes Haar und der Scheitel wie beim letzten Mal.“ Der erste Satz steht jetzt auch im Vergleich. | `testUncertainMeansSomethingAndHelps` |

## Gerechnet: Abzeichen „Gleich geblieben“ (3.000 Reihen je Wert, echter Quelltext)
| Reihe | Streuung | 7 Checks, vorher → jetzt | 13 Checks, vorher → jetzt |
|---|---|---|---|
| 8 → 5 nach dem Startbild | 0,6 / 0,4 | 9,1 → 1,4 % | 23,7 → 2,2 % |
| 8 → 5 nach dem Startbild | 0,75 / 0,5 | 12,1 → 3,3 % | 29,7 → 5,7 % |
| unverändertes Haar | 0,6 / 0,4 | 75 → 67 % | 97 → 89 % |
| langsam 8 → 5 (13 Checks: 8 → 2) | 0,6 / 0,4 | 8,2 → 6,8 % | 8,2 → 7,1 % |

**Preis von K14:** Bei unverändertem Haar stehen rund 4 Prozentpunkte mehr Checks auf „nicht sicher“ (0,6 / 0,4, über alle Checks der Reihe: 40 → etwa 44 %; der Prüfer
kam mit seiner Zählung auf 46 %, die läge jetzt entsprechend höher). Der Hinweis zum Startbild erscheint dort in etwa einem Drittel der Halbjahre mindestens einmal.
Diese 4 Punkte sind vor der letzten Änderung ausgezählt und dazugerechnet, nicht neu gerechnet.

## Entscheidungen
- „Deutlich“ nur bei „lichter“. „Etwas dichter“ bleibt immer zurückhaltend, damit die App keinen Erfolg verspricht.
- Mit vier oder fünf Checks steht fast immer „deutlich“, weil die Regel dort ohnehin 3 Punkte verlangt. „Etwas lichter“ gibt es ab dem sechsten Check.
- K15 als Text statt als neuer Knopf: Der Weg war schon da, und ein Knopf „ab dem zweiten Foto“ würde einen echten Rückgang zu leicht wegwischen.
- Kommt gar kein Vergleich zustande (zwei Unterbrechungen), bleiben die Stufen von damals und jetzt stehen (N5). Neu steht dabei, dass auch jedes einzelne Foto beitragen kann.
- Zwei Fotomotive umbenannt, weil dort jetzt „deutlich“ steht: `verlauf-deutlich-lichter`, `z1-deutlich-lichter`.
- `APP.md` und `docs/haarbild/support.html` angepasst.

## Offen
- Ergebnis beider Läufe. Vor allem Vergleich, Ergebnis und Planseite in größter Schrift ansehen: Dort steht jetzt mehr Text.
- Ein Sprung unter 3 Punkten über einen Neubeginn hinweg wird nicht mehr genannt.
- Die Worterkennung bleibt eine Wortliste: Andere Formulierungen kann sie verfehlen, und langjähriger starker Ausfall löst den Hinweis auch aus.
- Streuung der echten KI ungemessen. Die neuen Texte hat kein Muttersprachler gelesen.
- Rezept `hair` (Fassung 2, dazu `c9bbd5ca4`) vor dem Hochladen veröffentlichen.
- Zahl der Gratis-Checks: Entscheidung beim Inhaber (Prüfer empfiehlt vier).
