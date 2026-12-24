# Hausrunde (Lapio) – Ergebnis Runde 6
- Zweig `claude/laufen-leitbild`, App-Stand `69cf463c6` (Fotosatz danach: `525a2c3d4`), Kern unverändert
- Bau und Tests des letzten Stands: Lauf 51597002864 grün, 81 Tests, 0 Fehler (Prüfstand `cd700ab9d`, macos-26-intel)
- Davor rot: 51547391165 (Baufehler), 51563803375 (Test zu schwer für den Compiler), 51587629410 (81 Tests, 2 Tests rot). Der letzte fand zwei echte Fehler: VoiceOver nannte am äußeren Ring einen Kilometer zu viel, und am geraden Weg sprang „zuletzt …“ nach oben in die Mitte. Beide behoben
- Fotos: volle Serie 51566464347 (Prüfstand `be810e9c8`, 62 Bilder, alle angesehen), danach die geänderten Ansichten 4, 15, 19 auf beiden Größen: 51597160127 (Prüfstand `cd700ab9d`, angesehen). Vollständiger Satz mit 62 Bildern liegt unter `docs/screenshots`, die 13 alten sind entfernt; 56 davon stammen aus der vollen Serie, ihre Ansichten sind seither unverändert
- STORE.md: „7 Tage gratis beim Jahresabo“, englisch „7-day free trial with the yearly plan“

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| R1 Fehlender Weg zählt als ganze Runde | umgesetzt | `Track/RouteFit.swift`; 3 Tests über `Library.save` (Pause 100 m, zu früh umgedreht, 3 Ecken); gespeicherte Läufe werden neu gemessen (`HomeRoute.currentRule = 2`, Test) | Grenzen unten |
| R2 Viele Bahnrunden | umgesetzt | Zählt, wie oft der Lauf am Start vorbeikommt; Test `testEineBahnrundeZuWenigIstKuerzer` | Nur gerechnet, keine echte Bahn |
| R3 Frage bleibt hängen | umgesetzt | `Library.delete`; Test `testFrageEndetMitDenGeloeschtenLaeufen` | – |
| R4 Alter Name | umgesetzt | `Library.nameFollowing`, eigene Namen bleiben; Test | – |
| R5 „Alle Einheiten löschen“ | umgesetzt | Teilen-Dateien und Merkliste werden gelöscht, Apple Health wird als bleibend genannt. Test über alle Schlüssel: `testAllesLoeschenLaesstNurGenanntesUebrig` | – |
| R6 STORE.md | umgesetzt | siehe oben | – |
| D1 Lupe verdeckt Kreuz | umgesetzt | Bild k23 stammte von vor `beeb03e4c`. Feste Anordnung, Kreuz mit eigener 44-pt-Fläche; Test über alle Sprachen, Bilder 10, 23, k10, k23, 25, k25 | – |
| D2 Startknopf bei größter Schrift | umgesetzt | Fest über der Menüleiste; 15, k15 | – |
| D3 Kaufseite klein | umgesetzt | Unter 700 pt kompakt, alles ohne Rollen; k10, k23 | – |
| D4 Zwei Kaufseiten | umgesetzt | Die Standard-Seite des Kerns ist in der App nicht erreichbar, nur über einen Foto-Schalter. Bild deshalb weggelassen. Knopf nennt „danach 24,99 € im Jahr“; 19, k19 | Bei größter Schrift läuft die Zeile „Live-Abstand“ über dem Knopf weich aus, dort wird gerollt |
| D5 Ringe erzählen den letzten Lauf | umgesetzt | Äußerster Ring farbig, dazu „zuletzt +36 s“ und ein Satz; „schneller“ hat im Hellen auch eine dunkle Kante; ohne vergleichbaren Lauf keine Farbe. 4, 11, 29, k4, k11, k29; Test | Bei Hin-und-zurück-Strecken liegen beide Richtungen übereinander, sichtbar ist nur die zuletzt gezeichnete Farbe |
| D6 Auswertung bei größter Schrift | umgesetzt | Satz, Runde, Zahlen, Legende; 17, k17 | – |

**Nachweis R1/R2 (eigene Zufallsdaten, je 300 Läufe, 9 Streckenformen, in Python nachgebaut)**
- Ehrliche Runden bleiben ganz: 100 % bei 4 m GPS-Streuung, mindestens 99 % bei 8 m, auch mit 3 Pausen im Stehen.
- Falsch als ganz gezählt: Pause ab 40 m Weg 0 %; drei abgeschnittene Ecken 89 → 3 %; Bahn 16/17, 19/20, 24/25 Runden 39/87/99 → 0 %.

**Grenzen**
- 40 m vor der Wende umgedreht: bei 4 m Streuung zählen noch 47 % (3 km) bzw. 27 % (1,5 km) als ganz, vorher 100 und 63 %.
- 20 m Weg in einer Pause bleiben ganz; das ist von GPS-Drift nicht zu trennen.
- Bei sehr schlechtem GPS (12 m) fallen je nach Form 3 bis 45 % der ehrlichen Runden heraus.

**Geänderte Tests:** aus dieser Runde nur `testZuletztAmRing`: Runden weiter untere Hälfte, beim geraden Weg jetzt „unter der Bestzeit“, weil das Ziel dort rechts oben liegt. Kein älterer Test geändert.

**Nicht geprüft:** echtes iPhone und echtes GPS; VoiceOver und „Bewegung reduzieren“ nur im Quelltext; fr, es, it, pt, nl nicht im Bild; Übersetzungen nicht von Muttersprachlern gelesen; Apple Health am Gerät.
