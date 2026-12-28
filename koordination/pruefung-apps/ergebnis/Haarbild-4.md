# Haarbild · Bau-Lauf 4 · 28.12.2026

**Stand:** Zweig `claude/pruefung-haarbild`, Commit `7648d6d6e919eb47ead903e5d5218ac4f7b436f5` (vorher `5c66a9daa420749a8a8962b616cd8c191bf75ccc`).
Kern `Packages/PhotoCore` und Vermittler unverändert. Es bleibt bei drei Gratis-Checks.

## Prüflauf
- Prüfzweig `claude/pruef-haarbild4`, Commit `cb0a91511e6c6086d342ed7335bec02442d49df2` (App-Stand wie oben, macos-26-intel, nur Haarbild).
  - **Bau und Tests: Lauf 52276268213**, gestartet, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52276265998**, gestartet, Ergebnis offen. Keine Fotos gesehen.
- 52266974216 und 52266973221 abgebrochen: Bei beiden stand der App-Bau noch in der Warteschlange, also keine Baufehler daraus.
- **Linux:** Logik-Tests mit dem echten Quelltext und einem kleinen XCTest-Ersatz, 0 Fehler, 21 Sekunden Rechenzeit ohne Optimierung. 13 Änderungen einzeln zurückgebaut,
  jedes Mal scheitert ein Test. `check_strings.py`: Übersetzungen OK (dazu die Warnung zu 10 Texten über Fotos auf dem Gerät, nicht bearbeitet).
- **Die Ansichten (SwiftUI) sind weiter nirgends übersetzt**, nur auf Schreibfehler geprüft. `DataSheetTests` lief noch nicht.

## Je Punkt
| Punkt | Änderung | Test (`PraxisTests`) |
|---|---|---|
| **N9** | Aus getipptem Text wird nie mehr eine Angabe. Beim Nachfragen steht ein freiwilliger Schalter „Haare fallen plötzlich oder stark aus“ (acht Sprachen). Nur er löst den Hinweis „Du hast angegeben …“ und die PDF-Zeile „Selbst angegeben“ aus. Er gilt auch ohne neue Auswertung und lässt sich in der Einzelansicht zurücknehmen. Gespeichert an einer Stelle (`HairCheck.symptoms`, Zugriff über `hasLoss`). | `testTextNeverBecomesAStatementAboutHairLoss` (49 Sätze, darunter alle zitierten zu Besserung), `testOnlyTheSwitchStatesHeavyLoss` |
| **K20** | Weite, einfache Erkennung ohne Verneinungsregeln. Sie zeigt nur: „Geht es dir um Haarausfall? Wenn dieser Satz gerade auf dich zutrifft, schalte ihn ein.“ | `testLossInTheTextPointsToTheSwitch` (30 Sätze zu echtem Ausfall, darunter alle zitierten verfehlten; 11 gewöhnliche Notizen lösen nichts aus) |
| **KI** | Rät die KI erst seit der Notiz zur Praxis, bleibt der Rat. Ihr Satz über den Text wird durch „Nach deiner Notiz empfiehlt die Auswertung einen Termin in einer Hautarztpraxis“ ersetzt, und der Schalter wird gezeigt. | `testTheAIOnlyPointsToTheSwitchToo` |
| **Alte Notizen** | Gespeichertes bleibt unverändert und steht als Frage da („Kurz nachgefragt. Trifft das gerade auf dich zu: …?“), nicht im PDF. In der Einzelansicht kann man mit dem Schalter antworten. | `testOldNotesStayAsAQuestion` |
| **K18** | „Dein erstes Foto sieht anders aus“ erst ab 2 Punkten. | `testTheFirstPhotoIsApartFromTwoPoints` |
| **K19** | Der geteilte Text enthält denselben Rat zur Praxis wie die App. Eine offene Frage wird nicht mitgeteilt. | `testTheSharedTextCarriesTheAdvice` |
| **K21** | „Deutlich“ auch, wenn seit dem Startbild 3 Punkte fehlen, und immer neben „sehr licht“. | `testSlightlyNeverStandsNextToVeryThin` |

**Geänderte Tests (wegen der Entscheidung zu N9, bitte ansehen):** In `BestaetigungTests` und `LangzeitTests` erwarten die Sätze zu plötzlichem Ausfall nicht mehr „erkannt als Beschwerde“;
in `BestaetigungTests` prüfen sie dafür, dass der Schalter gezeigt wird. Mein Test `testHeavyLossIsRecognisedAndPhotosAtOnceAreNot` aus Lauf 3 ist durch die neuen ersetzt.

## „Nicht sicher“ senken: gerechnet, nicht gebaut
Echter Quelltext mit K18, 2.500 Reihen je Wert, 7 Checks. „Offen“: Anteil „nicht sicher“ bei unverändertem Haar, Checks 2 bis 7. „Verdeckt“: Anteil der Checks nach Beginn des Rückgangs,
bei denen der Bereich als unverändert gilt.

| Streuung 0,6 / 0,4 | offen | falsche Meldung | minus 3: erkannt / verdeckt | minus 2: erkannt / verdeckt | langsam 8 → 5: erkannt / verdeckt |
|---|---|---|---|---|---|
| **jetzt** | 47 % | 1,6 % | 97 / 2 % | 64 / 18 % | 55 / 22 % |
| Mittel der letzten zwei Checks | 47 % | 1,3 % | 97 / **8** % | 65 / **23** % | 55 / 20 % |
| dasselbe, Einzelwert ab 2,5 bleibt offen | 48 % | 1,4 % | 97 / 5 % | 64 / 19 % | 54 / 20 % |
| **zwei Fotos je Check, gleiches Licht** | **27 %** | 0,0 % | 99 / 1 % | 65 / 15 % | 59 / 19 % |
| zwei Fotos je Check, Licht jedes Mal anders | 18 % | 0,0 % | 100 / 0 % | 66 / 13 % | 58 / 18 % |

| Offen bei anderer Streuung | jetzt | Mittel letzte zwei | zwei Fotos, gleiches Licht | zwei Fotos, anderes Licht |
|---|---|---|---|---|
| 0,75 / 0,5 | 65 % | 65 % | 44 % | 36 % |
| 0,6 / 0,4 mit 10 % Ausreißern | 59 % | 60 % | 46 % | 44 % |

- **Mittel der letzten zwei Checks: nein.** Es senkt nichts und verdeckt echte Rückgänge öfter.
- **Zwei Fotos je Check: in der Rechnung klar besser**, ohne echte Rückgänge zu verdecken. Trotzdem nicht gebaut, aus drei Gründen:
  1. Die Rechnung setzt voraus, dass die KI sich bei zwei Fotos derselben Stelle unabhängig irrt. Das hat niemand gemessen. Irrt sie sich beide Male gleich, fällt der Gewinn weg.
  2. Es braucht sechs statt drei Fotos je Check: Kamera-Ablauf im Kern und Vermittler müssten sich ändern, das ist mir untersagt.
  3. Etwa doppelte KI-Kosten je Check und mehr Mühe für den Nutzer: Entscheidung des Inhabers.
- **Die vorhandene Gegenprobe** (zweiter Check nach einem Tag, 2.000 Reihen) bringt weniger: nur bei „nicht sicher“ gemacht 48 → 40 % (0,75 / 0,5: 65 → 59 %), falsche Meldungen 1,8 → 0,2 %.
  Immer gemacht steigt „nicht sicher“ sogar leicht (50 %), weil eine abweichende Gegenprobe selbst als unsicher gilt.
- **Empfehlung:** Die ohnehin nötige Messung mit Doppelfotos der echten KI zuerst. Zeigt sie unabhängige Fehler, lohnen sich zwei Fotos je Check.

## Entscheidungen
- Die Regel aus Fund 38 gilt auch für Schmerzen, Jucken, Narben, Wunden, Rötung und runde Stellen: aus dem Text nur noch als Frage, nicht mehr im PDF. Dafür gibt es keine eigenen Schalter.
- Neben „sehr licht“ steht „deutlich“ auch bei nur zwei bestätigten Punkten. Das ist die vorsichtigere Seite.
- Der Schalter wird nicht an die KI gesendet. `privacy.html` (deutsch und englisch) und `APP.md` sagen das.
- Der Schalter gehört zu einem Check. „Plötzlich“ im Fragebogen bleibt eine eigene Angabe (seit wann) und wird davon nicht verändert.
- Zwei neue Fotomotive: `nachfragen-schalter` (Notiz über Besserung, nur Aufmerksamkeit) und `heute-alte-frage`. `heute-arzthinweis` zeigt jetzt den Schalter.

## Offen
- Ergebnis beider Läufe. Besonders ansehen: `nachfragen-schalter`, `gross-nachfragen`, `heute-alte-frage`, `gross-einzelner-check`.
- Der Schalter ist nur beim Nachfragen zu finden, dazu im Ergebnis, wenn etwas nach Ausfall klingt. Wer nie nachfragt, sieht ihn nicht.
- Arzthinweise der KI aus früheren Notizen, die schon im Check gespeichert sind, bleiben im Wortlaut stehen: Sie lassen sich nicht von Hinweisen zum Foto unterscheiden.
- Die Antwort der KI auf eine Frage ist freier Text und kann die Notiz weiter aufgreifen.
- Streuung der echten KI ungemessen. Die neuen Texte hat kein Muttersprachler gelesen.
- Rezept `hair` (Fassung 2, dazu `c9bbd5ca4`) vor dem Hochladen veröffentlichen.
- Zahl der Gratis-Checks: Entscheidung beim Inhaber (Prüfer empfiehlt vier).
