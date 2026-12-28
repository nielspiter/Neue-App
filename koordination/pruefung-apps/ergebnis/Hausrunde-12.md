# Hausrunde (Lapio) Lauf 12: Bericht des Bau-Helfers (28.12.2026)

**Stand: noch nicht vollständig geprüft.** Die erste Runde (5bd2596e3) lief mit Tests und vollem Fotosatz grün. Beim Ansehen der Fotos fielen Mängel auf; die Nachbesserung (217b4f460) ist gepusht, ihr Prüflauf wartet noch auf einen Mac.

| Was | Lauf | Programmstand | Ergebnis |
|---|---|---|---|
| Tests | 52161242583 | 5bd2596e3 | grün, 179 Tests, 0 Fehler (8 neue in `Tests/Runde14Tests.swift`) |
| Fotos | 52174304256 | 5bd2596e3 | 225 aufgenommen, 172 geändert, 53 bytegleich mit Runde 11; alle auf Bögen angesehen |
| Tests, zweite Runde | 52213573508 | 217b4f460 | **wartet seit 28.12. 03:00 UTC, kein Ergebnis** |
| Fotos, zweite Runde | nicht gestartet | 217b4f460 | erst nach grünen Tests: `gh workflow run screenshots.yml --ref claude/pruef-hausrunde13 -f apps=Hausrunde -f teile=1` (60 betroffene Bilder sind dort eingestellt) |

## Gebaut
- **E1** „Bestzeit“ steht mit Strich am grünen Ring; „gleich“ grau; schneller und langsamer je 4 pt, genannter Kilometer 8 pt; „schneller“ hat einen hohlen Punkt wie in der Tafel (ohne Farbe erkennbar). Legende: nur schneller und langsamer. Tests: Lage des Worts, Farben.
- **E2** Name bricht um statt gekürzt zu werden; Herkunft nur bei Apple Health; unter 350 pt steht die Länge in der zweiten Zeile. Test: Herkunft. Umbruch: Foto (neues Bild 8d mit langen Namen).
- **E3** Fester Abstand, Ring 24 pt niedriger; Überschrift und erste Zeile ohne Wischen sichtbar (k4, s4). Nur per Foto belegt.
- **E4** „Deine erste Runde“, keine leere Woche, Satz 18 pt, „Start“ am Punkt, Bogen 40 pt höher (14, 14b spanisch, 14c größte Schrift). Nur per Foto belegt. Die dunkle Fassung ist nicht fotografiert.
- **E5** Eigene Leiste `Sources/Views/PageTabs.swift`; der Kern ist unverändert. Test: Wörter in 8 Sprachen auf 320 pt.
- **Y1** Passt der erste Ort nicht zur Haustür, wird der Start aus dem Weg nach 8 s zurückgerechnet.
- **Y2** Je Ort zählt höchstens der Weg in doppeltem Bestzeit-Tempo.
- Y1 und Y2 mit altem und neuem `Rival.swift` auf Linux gerechnet: alt scheitern die Tests (Y1 bis 8,1 s daneben oder ohne Abstand, Y2 bis 16,1 s), neu halten sie. Der Y1-Test umfasst zwei Verläufe des Abklingens: in 4 s auf null und langsamer (alle 4 s auf gut ein Drittel).

## Auffälligkeiten in den 225 Fotos
1. **6f, k6f, s6f:** „Gepunktet: ohne Vergleich.“ steht da, obwohl der Ring keine Punkte hat. Mein Fehler aus dieser Runde; in 217b4f460 behoben, noch ohne Foto. Kein eigener Test.
2. **6c und weitere Ergebnisbilder:** „Bestzeit“ steht über einem dunkelgrünen Stück und könnte dieses meinen. In 217b4f460 weicht das Wort auf ein graues Stück aus, die Runde wird dafür bei Bedarf bis 24 pt je Seite kleiner. Neuer Test und die bestehenden Lagetests auf Linux gerechnet, 0 Fehler; ohne die Änderung scheitert der neue Test.
3. **k8d, s8d:** Der lange Name braucht drei Zeilen, weil er nur einen Teil der Breite bekam. In 217b4f460 bekommt er den freien Platz; ob zwei Zeilen reichen, zeigt erst das Foto.
4. **3-plan:** schwarze Streifen im Bild. k3 und s3 sind sauber und der Bildschirm wurde nicht geändert, daher vermutlich ein Aufnahmefehler des Simulators; nicht belegt. Steht auf der Nachfoto-Liste.
5. **k7f:** nicht nach unten gerollt, in Runde 11 schon. Ursache ungeklärt; die neue Menüleiste kann beteiligt sein (ihre Höhe ändert sich beim ersten Aufbau). 7f und s7f sind richtig. Steht auf der Nachfoto-Liste.
6. **k35, s35, s29** (kleines iPhone mit offener Frage): Die Woche oder die Antwortknöpfe stoßen an die Leiste, „Weitere Runden“ ist erst nach Wischen zu sehen. k35 war in Runde 11 gleich; nicht Teil von E3, nicht geändert.
7. **14c** (größte Schrift): Der Erklärsatz läuft unter die festen Knöpfe und ist nur durch Wischen ganz zu lesen.

## Offen
- Ergebnis von 52213573508 abwarten, dann die 60 Fotos starten und einsammeln. Bis dahin zeigen die Fotos auf dem App-Zweig den Stand **vor** den Nachbesserungen.
- Das waren zwei Runden statt des einen beauftragten Prüflaufs.
