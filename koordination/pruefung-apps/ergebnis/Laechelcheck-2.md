# Lächelcheck: Nachbesserung 2 (M1 bis M4, S1 bis S4, Vergleichsregel) nach der Nachprüfung vom 28.12.

**Stand:** Zweig `claude/laechelcheck-leitbild`, Commit `8da3efc6440a0e0a2e621e3e7cd9df4215b09961` (vorher `4d31e4c30b53926424d43215db7f2e96e15a9075`).
**Prüfzweig:** `claude/pruef-laechelcheck2`, Commit `9f68793a452c174de9b7f599b52ab158212637ff`, gebaut aus genau diesem Stand.
**Läufe:** Bau und Tests [52217923142](https://github.com/nielspiter/Neue-App/actions/runs/52217923142), voller Fotosatz [52217940119](https://github.com/nielspiter/Neue-App/actions/runs/52217940119) (142 Fotos).
**Ob die App baut und die Tests durchlaufen, ist offen.** Nicht abgewartet, Fotos nicht angesehen.
**Abgebrochen:** 52215282264 und 52215298623; der App-Bau hatte in beiden noch keinen Mac.
**Vor dem Hochladen zu veröffentlichen:** Rezept `smile` (seit Nachbesserung 1 unverändert).

## Was geprüft ist und was nicht
- Unter Linux mit dem echten App-Code gerechnet: Lichtmessung, Erinnerungen, Vergleichsregel, Stufen der Beispielbilder. Eigenes Prüfprogramm, nicht die XCTest-Tests.
- Ansichten und Tests: nur Schreibweise geprüft. `check_strings.py`: „Übersetzungen OK“.
- Dass der alte Stand scheitert, ist nur für M1 mit denselben Bildern gezeigt. Für M2 stützt es sich auf die Rechnung des Prüfers.
- Die KI ist weiter ungeprüft.

## Punkte
| Punkt | Änderung | Test (`NachpruefungTests`) |
| --- | --- | --- |
| M1 Wand statt Blatt | Beide Seiten werden bis zum Bildrand abgesucht, es gilt die hellste, farbloseste Fläche. Bei Widerspruch, oder wenn das „Blatt“ wie die Wand aussieht: „nicht gemessen“ mit Tipp, höchstens mittel. | `testWallIsNeverTheYellowPaper`, `testYellowPaperIsStillFound` |
| M2 Erinnerung | Die geplante Reihe wird gemerkt. Ein Neustart verschiebt nichts, Überfälliges wird einmal nachgeholt. | `testWeeklyReminderSurvivesDailyRestarts`, `testNewPhotoStartsANewSeries` |
| M3 Beispiele | 11, 11, 8, 8 (Lampe 9), an den Bildern gemessen. Die App zeigt dafür „Kein sicherer Unterschied“, auch auf der Bezahlseite. Kein Bild verändert. | `testDemoStagesAreMeasured`, `testDemoSeriesShowsTheRealAnswer` |
| M4 Bezahlseite | „Kleine Veränderungen bleiben oft unerkannt.“ in 8 Sprachen über den Preisen, auch bei größter Schrift. | `testLimitsAreNamedInEveryLanguage` prüft nur, dass der Text da ist; die Lage zeigt erst das Foto |
| N5-Rest, S2 | Hinweise zu Schwangerschaft, Dauer und Schmerz offen im Plan und im Ergebnis. | `testCareShowsWhereWhiteningIsMeant` (Plan); Ergebnis nur Ansicht |
| S1 | Unter 18 mit Ziel „Aufhellung“: eigene Seite direkt nach dem Geburtsjahr. | derselbe |
| S3 | Beim Wechsel der Methode fragt die App nach dem Beginn. | `testNewMethodStartsItsOwnTime` (Rechnung); Frage nur Ansicht |
| S4 | „Mitteilungen sind aus“ auch bei Takt und Aufhellung. | **kein Test**, nur Ansicht |

## M1 gerechnet
- Neutrales Blatt neben der Wange, 6 Abstände, Wand creme und hellcreme (12 Fälle): 12 richtig, vorher 7 von 12 falsch „gelblich“. Das sind eigene Bilder nach der Beschreibung des Prüfers, nicht seine Dateien.
- Wand grau, blau, weiß: immer neutral. Halbes Blatt oder kein Blatt: neutral oder „nicht gemessen“, nie gelb oder blau.
- **Preis:** Lampenlicht vor weißer Wand misst das iPhone jetzt nicht mehr, weil Blatt und Wand gleich aussehen. Ebenso gelbes Blatt mit hellem Fenster auf Mundhöhe (der Prüfer wollte dort „gelblich“). Ob das Foto dann zählt, hängt allein an der KI.
- Farbige Wand kann einen Farbstich aufheben: blaue Wand unter der Lampe, Blatt kaum im Bild, ergab „neutral“.

## M2 gerechnet
2.520 Reihen über 8 Wochen, täglicher Start zu sechs festen und zufälligen Uhrzeiten, mit und ohne zählendes Foto, sechs Zeitzonen, Takt 7, 14 und 28: 0 Fehler. Takt 7 mit Start um 8 oder 12 Uhr: immer 8 Mitteilungen.

## Vergleichsregel gerechnet
**Der Schätzfehler ist angenommen, nicht gemessen.** Neun wöchentliche gute Fotos, Zahlen in Prozent. Erste Zahl: Woche 8, in Klammern: mindestens einmal in acht Wochen.
| Fehler je Foto | Fehlalarm neu | Fehlalarm vorher | 3 Stufen erkannt, neu | 5 Stufen erkannt, neu |
| --- | --- | --- | --- | --- |
| 0,8 | 0,0 (0,5) | 0,2 (1,5) | 23 (46) | 91 (99) |
| 1,2 | 0,8 (8,9) | 3,4 (17,7) | 31 (59) | 82 (96) |
| 1,5 | 3,1 (24,0) | 8,7 (38,4) | 34 (66) | 77 (95) |

- In acht Wochen sind es bei 1,2 rund 9 statt der 3,4 des Prüfers: Unter vier zählenden Fotos gilt weiter die alte Regel. Mit „noch zu früh“ bis zum vierten Foto wären es 3,5. Nicht gewählt, weil dann keines der drei Gratis-Fotos eine Aussage bekäme.
- Mittel vergleichbare Fotos (Fehler 2,0): 1,8 (8,9), vorher 1,0 (6,0); 5 Stufen erkannt 42 statt 19.
- Genannt werden nur volle Stufen: 3,5 heißt „3 Stufen heller“. Der Vergleich zweier selbst gewählter Fotos behält die alte Regel und kann deshalb vom Verlauf abweichen.

## M3: wie gemessen
Farbe der mittleren Schneidezähne im Verhältnis zum Blatt, gegen die Farbleiste der App: 11,0 / 11,4 / 8,2 / 7,9, Lampe 8,4 bis 8,8. Ohne Bezug zum Blatt kämen rund 14 / 14 / 12 / 10 heraus. Die App selbst misst keine Zähne, das macht die KI; sie hat diese Bilder nicht eingeschätzt.
Die beiden späteren Bilder wurden schon früher mit helleren Zähnen erzeugt (steht in `BILDNACHWEISE.md`).

## Außerdem
- Ein alter Test (`testWindowIsNeverThePaper`) hatte ein Bild mit gelbem Blatt, aber Haut im Tageslicht. Nach meiner Rechnung fände die Messung dort gar kein Blatt. Die Haut liegt jetzt auch im Lampenlicht, die Erwartung ist gleich.
- Der alte Beispiel-Test erwartete „4 Stufen heller“ und heißt jetzt `testDemoSeriesShowsTheRealAnswer`.
- `scripts/check_strings.py` wie in `41a6a9c07`.

## Offen
1. Prüflauf und Fotos ansehen, vor allem Bezahlseite bei größter Schrift.
2. Schätzfehler, KI und Lichtmessung mit echten Fotos messen.
3. Name, Anschrift und E-Mail auf den Hilfeseiten (Inhaber).
4. Muttersprachler, Zahnarztpraxis, Quellen im Original.
