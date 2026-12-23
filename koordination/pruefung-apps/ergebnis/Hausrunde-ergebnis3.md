# Hausrunde (Lapio) – Ergebnis Lauf 3
- Zweig `claude/laufen-leitbild`, Commit `05dbbe990` (Kern unverändert)
- Bau und Tests: Lauf 51233959956 grün, 50 Tests, 0 Fehler, auf Stand `e3db807ac`
- Fotos: Lauf 51236149740 grün (volle Serie), Zweig `claude/pruef-hausrunde`, `docs/screenshots/Hausrunde-*.jpg`
- **Nicht gebaut und nicht fotografiert:** der letzte Commit `05dbbe990` (3 Dateien, 13 Zeilen, nur Anordnung bei größter Schrift und Abstände im Plan). Nur ein Lauf je App war erlaubt. Auf den Fotos ist deshalb noch „Woch-e“ umgebrochen (26) und das Schloss mittig (27) zu sehen.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| M1 Abkürzung ohne grünen Abstand | umgesetzt | `Library.gap`/`isWhole`: Auswertung, Teilen-Bild, „Runden“ und „Heute“; statt „−1:45“ steht „kürzere Runde“. Test `testAbkuerzungHatKeinenAbstand` (auch umgekehrt: ganze gegen abgekürzte) | – |
| M2 Echte Bestzeiten zählen | umgesetzt | `Library.length`: Mittel aller Einheiten. Test `testZuLangeErsteMessungSperrtKeineBestzeit` (5150 m, dreimal 5000 m → 1480 s; 4500 m weiter nicht) | – |
| D1 Lupe in der Auswertung | umgesetzt | Bilder 6, 21, 24: Lupe mit Strich an km 6; Test `testLupeLiegtNebenDerLinie` (Runde und gerader Arbeitsweg) | Rot ist #C9372F statt #D6453D, sonst nur 4,3:1 |
| D2 Farben erklärt | umgesetzt | Bilder 6, 24: schneller · langsamer · gleich; beide Farben 6 pt; „Bestzeit 39:43“ steht dabei | – |
| D3 Runden bei größter Schrift | umgesetzt | Bild 18: Form, Name, Zeit bündig links | „Arbeitsweg“ liegt unter dem Bildrand, gleicher Aufbau |
| D4 Fragebogen in Hausschrift | umgesetzt | Bilder 1, 2, 28; eigene Seiten `StartFragen.swift`, auch „So entstehen Hausrunden“ (3) | – |
| D5 Erster Tag | umgesetzt | Bild 14: offene gestrichelte Runde, kein zweiter Kasten | Runde 200 statt 120 pt hoch, damit die Seite unten nicht leer bleibt |
| D6 Aufzeichnen bei größter Schrift | umgesetzt | Bild 16: Zeit und Strecke, kleinste Schrift 20 pt | Rundenbild nutzt den freien Platz (170 bis 280 pt) |

Zusätzlich gefunden und behoben: Der letzte Teilkilometer wurde gegen einen ganzen Kilometer der Bestzeit gerechnet und dadurch falsch grün (`compareSplits`, Test `testLetzterTeilkilometer`). „Ende“ und Nebentexte jetzt mindestens 4,5:1. Verlauf, Heute-Liste und Tafel je Kilometer für größte Schrift umgestellt.
Offen beim Inhaber: P2 Apple Health in TestFlight, P8 Feldtest.
