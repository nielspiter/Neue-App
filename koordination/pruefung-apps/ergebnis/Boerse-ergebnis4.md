# Boerse (Belego): Ergebnis Lauf 4

- Zweig: `claude/boerse-leitbild` · Commit: `4461e1574ae8b388badf1131f22f20026ad90df5`
- Bau und Tests: Lauf 51238625056, grün, 64 Tests, 0 Fehler (Prüf-Zweig, Unterschied nur `scripts/aktive_apps.txt`)
- Fotolauf: 51241032951 (zweiter Anlauf), grün, volle Serie · Foto-Zweig `claude/pruef-boerse`, `docs/screenshots/Boerse-*.jpg`
- Entwürfe: `scratchpad/entwurf4/Boerse/` (v1, v2 neben dem alten Bildschirm)
- „umgesetzt“ bei Design heißt: auf den neuen Fotos angesehen, sofern im Rest nichts anderes steht. Nichts auf einem echten iPhone geprüft.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Funktion | keine O-Aufgaben | – | P1 echte Belege: Inhaber |
| D1 + neu gedacht: Belegblatt | umgesetzt | Titel, Papier, eine Marke, Rechnung darunter; Fotos 3b, 3c, dunkel; Test `testSheetNamesSlipAndShowsOnlyTrueSums` (keine Rechnung, wenn sie nicht aufgeht) | Papierkante scheint schwach durch die Marke, siehe unten; Bewegung nur am iPhone sichtbar |
| D2 | umgesetzt | Textmarker statt Rahmen, 44 pt, „Aus 16 Belegen · Stand …“; Tests `testCountsUseTheRightWord`, `testDepotSourceSaysWhereTheValueComesFrom` | – |
| D3 | umgesetzt | klar getrennte Töne, 37,08 € nur einmal, Rest hinter „So gerechnet“; Foto 3d | – |
| D4 + neu gedacht: Startplan | umgesetzt | Beleg oben, Schritte 1–3; Foto 2 | – |
| D5 | umgesetzt | Titel, kleiner Beleg, ein Kleintext; dazu „entspricht 1,67 € im Monat“; Foto 8 | Netto steht unten statt in der Mitte, weil sich die Rechnung so liest |
| D6 | umgesetzt | „5 Positionen, 16 Belege“, 2 Zeilen bei größter Schrift; Fotos 7, 9-pl-ich, 10-ich | „Freistellungsauftrag“ bricht bei größter Schrift im Wort |
| Zusatz | umgesetzt | graublauer Kasten „Was ist das?“ weg; Foto 3e | – |

## Offen
- **Foto 5-ausschuettungen ist ganz weiß** (App lief). Der Bildschirm wurde nicht geändert, in größter Schrift ist er auf 10-ertraege zu sehen. Vermutlich der Simulator, nicht bewiesen.
- Kleine Nachbesserung nach den Fotos, **nicht eingespielt, nicht gebaut** (je App war nur ein Lauf erlaubt): `scratchpad/bau/Boerse-naechster-lauf.patch`: Papierkante liegt unter der Marke.
