# Lächelcheck: Nachbesserung 3 (M5, S5, S6) nach der Nachprüfung vom 28.12. (Lauf 2)

**Stand:** Zweig `claude/laechelcheck-leitbild`, Commit `d6fccaf13dac65ad2a176b768a0844ae00f0fe89` (vorher `18061229ec49d991c92cce8c31b91acaeecdada5`).
**Prüfzweig:** `claude/pruef-laechelcheck3`, Commit `f4a353c04d67ce720342d7f1b6130e92a243a017`, gebaut aus genau diesem Stand.
**Läufe:** Bau und Tests [52221500099](https://github.com/nielspiter/Neue-App/actions/runs/52221500099), voller Fotosatz [52221517200](https://github.com/nielspiter/Neue-App/actions/runs/52221517200) (146 Fotos). Nicht abgewartet: **Ob die App baut und die Tests durchlaufen, ist offen.**
**Abgebrochen:** 52218781897 und 52218797479. Vorher nachgesehen: Der App-Bau hatte in beiden noch nicht begonnen, also keine Baufehler zum Mitnehmen.
**Übernommen:** `c9bbd5ca4` (Antworten auf Niederländisch und Polnisch). `41a6a9c07` war dem Inhalt nach schon drin.
**Vor dem Hochladen zu veröffentlichen:** Rezept `smile` (geändert: „zu hell“).

## Was geprüft ist
- Unter Linux mit dem echten App-Code: Lichtmessung, Vergleichsregel, dazu sieben Rechen-Tests aus `NachpruefungTests` mit nachgebauten Prüf-Befehlen, ohne Fehler. Der langsamste braucht dort ohne Optimierung rund eine Sekunde.
- KI-Dienst: 168 von 168 Tests ohne Fehler, Typprüfung ohne Meldung. `check_strings.py`: „Übersetzungen OK“.
- Ansichten und übrige Tests: nur Schreibweise. Echte Selfies und die KI selbst: nicht geprüft.

## M5: Überbelichtet zählt nicht
**Regel:** Ist neben dem Gesicht etwas ausgebrannt und liegt kein normal belichtetes, neutrales Blatt näher am Mund, heißt es „Das Foto ist zu hell“, mit Rat (einen Schritt vom Fenster weg, Fenster vor dir und nicht im Bild). Der Text sagt „eine Stelle“, weil es auch ein Fenster sein kann.
**Zwei Ergänzungen von mir nach der ersten Messung:** Eine Wand zwischen Wange und Blatt gilt nicht als Blatt. Ist schon die Haut ausgebrannt, ist das Foto zu hell.

Gerechnete Selfies, acht Wände, 2.000 Bilder je Zeile, wechselnde Kopfgröße, Haut, Haare, Kleidung, Lichtverlauf. Erste Zahl Blatt auf der Wange, zweite daneben. Es sind meine Bilder, nicht die des Prüfers.
| Helligkeit | alter Stand | erste Messung (nur die Regel) | jetzt, neue Bilder |
| --- | --- | --- | --- |
| 1,2-fach erkannt | 39 / 39 % | 87 / 79 % | 93 / 96 % |
| 1,3-fach erkannt | 57 / 57 % | 88 / 80 % | 93 / 96 % |
| 1,4-fach erkannt | 57 / 57 % | 79 / 73 % | 96 / 95 % |

- Die Ergänzungen entstanden an den Bildern der ersten Messung. Die Spalte „jetzt“ ist mit anderen Zufallsbildern gerechnet.
- **Rund 4 bis 7 von 100 überbelichteten Fotos gelten weiter als neutral und zählen.**

**Gute Selfies fälschlich als zu hell abgelehnt:**
| Blatt | kein Fenster | Fenster weiter oben | Fenster bis auf Mundhöhe |
| --- | --- | --- | --- |
| auf der Wange | 0,4 % | 1,2 % | 0,8 % |
| neben der Wange | 1,4 % | 1,9 % | 4,3 % |
| halb im Bild | 2,8 % | 2,8 % | **29,4 %** |

- Erste Messung: 0,2 bis 3,6 %, halbes Blatt mit Fenster auf Mundhöhe 30,2 %. Dort liegt das Fenster oft näher am Mund als das Blatt, die Regel lehnt dann ab. Das ist der falsche Aufbau, der Rat passt.

**KI-Anweisung:** neuer Wert `too_bright`; ein helles Fenster im Hintergrund allein ist es nicht. Alte App mit neuem Dienst: Der unbekannte Wert zählt nicht, der Grund heißt dort nur „Licht unklar“. Neue App mit altem Dienst: Der Wert kommt nie, die Messung am Blatt bleibt.

**Tests:** `testBurntPaperNeverCounts` (vier Wände, drei Helligkeiten, vier Abstände, dazu Fenster), `testTooBrightFromTheServiceNeverCounts`, ein neuer Test im KI-Dienst. Mit der alten Lichtmessung melden die Rechen-Tests 34 Fehler.

**Zwei Erwartungen berichtigt:**
- `testWallIsNeverTheYellowPaper`, „überbelichtetes Blatt vor Creme“: war „unklar“, jetzt „überbelichtet“. „Unklar“ zählt als mittel, das Foto wäre also mitgezählt worden; genau das ist M5.
- `testYellowPaperIsStillFound`, gelbes Blatt mit Fenster auf Mundhöhe: war „unklar“, jetzt „überbelichtet“. Folgt aus der neuen Regel und ist strenger: Das Foto bei Lampenlicht zählt nicht mehr.

## S5: Besserer Anfang
Ergeben die ersten zwei Fotos keine Aussage, weil eines nur mittel ist, dürfen die ersten zwei guten der ersten vier Wochen der Anfang sein. Schranken:
- Weiter nie eine Aussage unter vier zählenden Fotos; Anfang und Ende teilen sich kein Foto.
- Der zweite Anfang nimmt keine Aussage des ersten weg und gilt nie gegen dessen Richtung.
- Titel, Datum und gezeigtes Foto nennen den Anfang, der wirklich gilt.
- Die Bilanz der Aufhellung behält ihren Anfang vor der Aufhellung.

**Schätzfehler angenommen, nicht gemessen.** 100.000 Reihen, neun Wochenfotos, 11 % davon mittel (Fehler dort 1,67-mal so groß). Prozent in Woche 8, in Klammern mindestens einmal in acht Wochen, vorher → jetzt:
| Fehler je Foto | Fehlalarm | 4 Stufen erkannt | 5 Stufen erkannt |
| --- | --- | --- | --- |
| 0,8 | 0,0 (0,0) → 0,0 (0,0) | 43 (68) → 46 (74) | 70 (89) → 74 (94) |
| 1,2 | 0,6 (2,6) → 0,7 (3,0) | 44 (71) → 47 (76) | 66 (88) → 70 (92) |
| 1,5 | 2,4 (9,8) → 2,9 (11,4) | 45 (72) → 48 (77) | 64 (87) → 67 (90) |

- **Der Gewinn ist klein** (3 Punkte in Woche 8), weil mittlere Fotos am Ende die höhere Grenze weiter auslösen. Mit nur guten Fotos wären es 58 % bei 4 Stufen und Fehler 1,2.
- Beide Richtungen in einer Reihe, also erst „heller“, später „dunkler“ oder umgekehrt: höchstens 9 von 100.000 bei 11 % mittleren Fotos, höchstens 39 von 100.000 bei 33 %. Vorher höchstens 3. Es passiert nur, wenn auch gegen die ersten zwei Fotos die Richtung wechselt.

**Tests:** `testGoodPhotosOfTheFirstWeeksCanBeTheStart`, `testNewStartNeverTurnsTheVerdict` (1.000 Zufallsreihen, jede Länge von 1 bis 9).

## S6: Plan
Unter „Erster Vergleich ab …“ steht: „3 Einschätzungen sind gratis. Der Vergleich braucht mindestens eine vierte, dafür ist ein Abo nötig.“ Acht Sprachen, auch bei größter Schrift vor dem Knopf. `testPlanNamesTheFourthPhoto` prüft Text und Zahl, die Lage zeigt erst das Foto (`21-…-plan`).

## Offen
1. Prüflauf und Fotos ansehen, vor allem Plan und Bezahlseite bei größter Schrift.
2. Lichtmessung, „zu hell“ der KI und Schätzfehler mit echten Fotos messen.
3. Name, Anschrift und E-Mail auf den Hilfeseiten (Inhaber); Muttersprachler, Zahnarztpraxis.
