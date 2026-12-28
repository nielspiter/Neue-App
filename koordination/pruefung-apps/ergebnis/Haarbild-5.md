# Haarbild · Bau-Lauf 5 · 28.12.2026

**Stand:** Zweig `claude/pruefung-haarbild`, Commit `075f9777babef6c1b47a07d875e88aea0abace3c` (vorher `7648d6d6e919eb47ead903e5d5218ac4f7b436f5`).
Kern `Packages/PhotoCore` und Vermittler unverändert. Es bleibt bei drei Gratis-Checks.

## Prüflauf
- Prüfzweig `claude/pruef-haarbild5`, Commit `44156de90e10cc2d5712aff3d910152ef8e98e15` (App-Stand wie oben, macos-26-intel, nur Haarbild).
  - **Bau und Tests: Lauf 52281955581**, gestartet, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52281955278**, gestartet, Ergebnis offen. Keine Fotos gesehen.
- 52276268213 (Lauf 4, Bau und Tests) steht weiter in der Warteschlange, nicht angefasst. Fotosatz 52276265998 abgebrochen: Der App-Bau hatte nicht begonnen.
- **Linux:** Logik-Tests mit dem echten Quelltext und einem kleinen XCTest-Ersatz, 0 Fehler, 20 Sekunden Rechenzeit ohne Optimierung. 15 Änderungen einzeln
  zurückgebaut, jedes Mal scheitert ein Test.
  `check_strings.py`: Übersetzungen OK (dazu die Warnung zu 10 Texten anderer Apps, nicht bearbeitet).
- **Die Ansichten (SwiftUI) sind weiter nirgends übersetzt**, nur auf Schreibfehler geprüft. `DataSheetTests` lief noch nicht.

## Je Punkt
| Punkt | Änderung | Test (`PraxisTests`) |
|---|---|---|
| **N10** | Die Frage lautet jetzt „Geht es dir um Haarausfall? Plötzlicher oder starker Ausfall gehört bald in eine Hautarztpraxis, auch wenn auf dem Foto nichts zu sehen ist.“ (acht Sprachen), Überschrift „Kurz nachgefragt“. Sie wird am Check gemerkt (`Symptom.lossAsked`, nur die Art, nicht der Text) und steht mit dem Schalter beim Tippen, am Ergebnis, bei unbrauchbarem Foto, auf „lieber noch einmal“, auf „Heute“ und in der Einzelansicht. Nicht im PDF, nicht im geteilten Text. | `testSeriousTextAlwaysBringsTheAdvice` (KI ohne Arzthinweis, Schalter aus, acht Sprachen, auch unbrauchbares Foto, neue Aufnahme und gespeicherter Check); `testTextNeverBecomesAStatementAboutHairLoss` ergänzt: höchstens diese Frage, nie eine Angabe |
| **K22** | Wieder erkannt: von heute auf morgen, über Nacht, overnight, de um dia para o outro, z dnia na dzień, raptownie, all at once und die übrigen alten Wendungen; neu łysieję, careca, calvo, going bald. „Auf einmal“ zählt nicht, wenn es im selben Satzteil um Fotos oder Checks geht und kein Wort für weniger Haar vorkommt. | `testSuddenChangesAreRecognized` |
| **K23** | Knopf „Trifft nicht zu“ an jeder offenen Frage (auch Schmerzen, Narben usw.): am Ergebnis, auf „Heute“, in der Einzelansicht. Die Notiz bleibt gespeichert, ebenso Angetipptes und Hinweise der KI. | `testDoesNotApplyClosesTheQuestion`, `testDoesNotApplyAtTheResult` |

## Alt gegen neu (Fund 40)
Worterkennung aus Lauf 3 (`5c66a9daa`, damals mit Rat) gegen jetzt: 73 Sätze und Grenzfälle (leer, 50.000 Zeichen, Emoji) sowie 60.000 zufällige Texte in acht Sprachen.
- Von 7.659 Texten, bei denen die alte Fassung wegen Ausfalls zur Praxis riet, tut es die neue bei allen bis auf **einen**: „Alle Checks auf einmal nachgeholt“.
  Das ist gewollt; „auf einmal“ heißt dort „gleichzeitig“.
- 14.108 Texte bekommen den Rat zusätzlich, weil die Erkennung weit ist und Verneinung nicht beachtet. Die anderen Beschwerden werden genau wie vorher erkannt.
- Der erste Durchgang fand zwei Lücken, beide behoben: „all’improvviso“ und „Auf einmal viel weniger Haar, siehe Foto“.
- Verglichen ist die Erkennung. Dass der Rat an allen Stellen erscheint, prüfen die Tests nur über die gemeinsame Regel, nicht am Bildschirm.

## Entscheidungen
- **Geänderter Test, bitte ansehen:** `testOldNotesStayAsAQuestion` erwartete, dass Ein- und Ausschalten des Schalters die alte Frage löscht. Jetzt steht sie danach wieder da,
  ein Versehen nimmt den Rat also nicht weg. Schließen kann sie nur „Trifft nicht zu“.
- „Trifft nicht zu“ gilt nur für das, was gerade gefragt wird. Ist der Schalter an, bleibt die Frage nach Ausfall für später erhalten.
- Schreibt jemand später im selben Durchgang wieder von Ausfall, fragt die App noch einmal.
- Auch bei „Haarausfall ist besser geworden“ kommt die Frage mit dem allgemeinen Rat. Sie behauptet nichts und lässt sich mit einem Tipp schließen.
- Die Antwort steht in einem neuen Feld am Check (`declined`, leer vorbelegt). `privacy.html` (deutsch und englisch) und `APP.md` sind ergänzt.
- Zwei neue Fotomotive: `heute-offene-frage`, `einzelner-check-offene-frage`.

## Offen
- Ergebnis der drei Läufe. Besonders ansehen: die zwei neuen Motive, `heute-alte-frage`, `nachfragen-schalter`, `gross-nachfragen`.
- Für die Frage bei unbrauchbarem Foto und auf „lieber noch einmal“ gibt es kein eigenes Motiv.
- Checks aus der Fassung von Lauf 4 haben die Frage nicht gemerkt. Soweit mir bekannt, wurde sie nie veröffentlicht.
- Die Antwort der KI auf eine Frage ist freier Text und kann die Notiz weiter aufgreifen.
- Streuung der echten KI ungemessen. Die neuen Texte hat kein Muttersprachler gelesen.
- Rezept `hair` (Fassung 2, dazu `c9bbd5ca4`) vor dem Hochladen veröffentlichen.
- Zahl der Gratis-Checks: Entscheidung beim Inhaber (Prüfer empfiehlt vier).
