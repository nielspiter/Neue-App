# Hausrunde (Lapio) – Ergebnis Runde 7
- Zweig `claude/laufen-leitbild`, App-Stand `559c22536` (Fotosatz danach: `e1d8e06d9`), Kern unverändert
- Bau und Tests des letzten Stands: Lauf 51698391125 grün, 96 Tests, 0 Fehler (Prüfstand `8a12d19d0`, macos-26-intel; im ersten Anlauf verlor der Mac die Verbindung, neu gestartet)
- Davor: 51665282018 grün, 96 Tests, 0 Fehler (`d7198704c`, Prüfstand `e276ba69c`); 51634187703 grün, 96 Tests, 0 Fehler (`a0c54d59f`, Prüfstand `293668980`)
- Fotos: volle Serie 51634508961 (Prüfstand `293668980`, 70 Bilder, alle angesehen, 3 Mängel behoben), volle Serie 51665387478 (Prüfstand `e276ba69c`, alle angesehen: Bild 6e zeigte nur den Verlauf, weil es zu früh aufgenommen war), volle Serie 51698529717 (Prüfstand `8a12d19d0`, 70 Bilder, alle angesehen, kein Mangel mehr; das ist der abgelegte Satz)
- Entwürfe: `scratchpad/entwurf7/Hausrunde/ring.html` und `ring.jpg`

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| R7 Pausen der Apple Watch | umgesetzt | `HealthLink.swift` (`pauses`, `track`, `points`): Punkte in der Pause fallen weg, Pausenzeit wird abgezogen, danach steht die Lücke. Gedrückte und von der Uhr erkannte Pausen; es gilt, was zur Dauer passt. Früher übernommene Läufe werden neu gelesen (`rereadPauses`, `Library.replaceTrack`), nichts geht verloren. 5 Tests über die gelesenen Punkte | Am Gerät ungeprüft. Neu gelesen wird nur, solange „Apple Health“ in Lapio eingeschaltet ist |
| R8 Farben gespiegelt | umgesetzt | `RouteBook.verdicts`, `RouteMath.reversed`; Test über alle 8 Kombinationen aus Referenz, Bestzeit und letztem Lauf | Dazu behoben: „Du“ stand beim Aufzeichnen andersherum an der falschen Stelle (`RouteMatcher.startsReversed`, Test) |
| R9 40 m vor der Wende | nicht eingebaut, als Grenze genannt | Selbst nachgerechnet, 100 Läufe je Fall: Bei 8 m Streuung blieben mit der Regel nur 80 bis 96 statt 99 bis 100 % der ehrlichen Runden ganz, auch die mildere Fassung (1,5 %) kostete bis 11 Punkte | Grenze steht in `APP.md` |
| R10 „Das war die ganze Runde“ | umgesetzt | `Activity.ownWhole`, `Library.setOwnWhole`, `SummaryView.claim`; Bild 6e. Geht vor Messung, bleibt beim Neumessen, rücknehmbar, steht als „nach deiner Angabe“ da. Warum ein Lauf nicht zählt, steht jetzt auch gratis. Pause zählt erst ab 30 m, dann ganz. 2 Tests | Drei Pausen zu je 60 s bei 8 m: 85 bis 92 % bleiben ganz (vorher 55 bis 63 %) |
| R11 Dateien einer Einheit | umgesetzt | `Export.removeFiles(of:)`; Test | – |
| D1 Der neue Ring | umgesetzt | Bilder 6c, 6d, 17b, 24b, k6c; `NewRing`, 2 Tests. Bei neuer Bestzeit ganz grün | Die Bewegung selbst habe ich nicht gesehen, nur das Endbild |
| D2 Frage ohne Antworten | umgesetzt | k29: beide Antworten ganz sichtbar | – |
| D3 Dritte Aussage | umgesetzt | k1 | – |
| D4 Farben ohne Erklärung | umgesetzt | k6, k21, k24: Farberklärung und „Alle Kilometer“ über „Speichern“ | – |
| D5 Größte Schrift | umgesetzt | 15, k15 | – |

**Selbst gefunden und behoben**
- k4: „noch 14,4 km bis Sonntag“ halb hinter der Menüleiste, 4 und 11: „zuletzt +42 s“ angeschnitten.
- k15: nur Buchstabenspitzen über dem Startknopf. k29: Wochenbalken angeschnitten.
- Nach „Speichern“ wird die Sicherung sofort gelöscht, sonst böte Lapio die Einheit nach einem Abbruch doppelt an.
- Trainings mit mehreren Streckenstücken: Bisher las Lapio nur das erste.

**Grenzen**
- 40 m vor der Wende umgedreht: bei 4 m Streuung zählen in meiner Rechnung noch 28 % als ganz (Prüfbericht: 69 %, der rechnet die Streuung anders).
- Nennt eine App in Health nur eine kürzere Dauer ohne Pausen und ohne Zeitlücke in der Spur, zählt die Pause mit. Die Zeit in Lapio ist dann länger als in jener App, aber nie eine falsche Bestzeit.
- Bei sehr schlechtem GPS (12 m) fallen je nach Form bis rund 35 % der ehrlichen Runden heraus; dafür gibt es jetzt die eigene Angabe.

**Tests:** 81 → 96, 15 neu, kein älterer geändert oder gelöscht.

**Nicht geprüft:** echtes iPhone, GPS, Apple Watch und Apple Health; VoiceOver und „Bewegung reduzieren“ nur im Quelltext; fr, es, it, pt, nl nicht im Bild; Übersetzungen nicht von Muttersprachlern gelesen.
