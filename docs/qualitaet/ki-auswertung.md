# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-28 21:46 UTC. 8 von 11 Prüfungen ok, 3 Befunde. 13 KI-Aufrufe in diesem Lauf (geschätzt 0.08 €), im Monat 2026-11 zusammen 448 Aufrufe, 2.29 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| antique (antique) | 11 | 9 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 1 | 0 | 0 von 0 |

## Alle Fälle

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| antique/meissen | ok | 8 s | [Foto](https://commons.wikimedia.org/wiki/File:Blue_Onion_Pattern.jpg) |
| antique/taschenuhr | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Pocket_watch_of_William_S._Haynes.jpg) |
| antique/biedermeier | ok | 8 s | [Foto](https://commons.wikimedia.org/wiki/File:1820_Schreibsekret%C3%A4r_Empire-Biedermeier_anagoria.JPG) |
| antique/jugendstil | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Vase_Tristan_et_Yseult.jpg) |
| antique/gemaelde | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Gale_Turnbull_Afternoon_in_Cagnes_Painting_1922.jpg) |
| antique/silberleuchter | ok | 8 s | [Foto](https://commons.wikimedia.org/wiki/File:Byzantine_-_Pair_of_Lampstands_-_Walters_57634,_57635.jpg) |
| antique/punze | Befund | nicht beurteilbar: is_antique_or_art ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:WMID-89CE08,_Post_Medieval_to_Modern,_Thimble_-_hallmark_close_up_(FindID_535269).jpg) |
| antique/alltagsware | Befund | nicht beurteilbar: is_antique_or_art ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Ceramic_mug_Antiksy_ceramic_mug.jpg) |
| antique/hund | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:FBI_dog_dolce_running.jpg) |
| antique/landschaft | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Zagedan_Lakes,_Mountain_cirque,_Caucasus_Mountains.jpg) |
| antique/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 34% | [Foto](https://commons.wikimedia.org/wiki/File:Blue_Onion_Pattern.jpg) |
