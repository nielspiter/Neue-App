# KI-Auswertung mit Testfotos

Stand: 2026-11-28 18:26 UTC. 7 von 11 Prüfungen ok, 2 Befunde. 11 KI-Aufrufe in diesem Lauf (geschätzt 0.06 €), im Monat 2026-11 zusammen 113 Aufrufe, 1.08 € (Grenze 7 €).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| antique/meissen | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Blue_Onion_Pattern.jpg) |
| antique/taschenuhr | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Pocket_watch_of_William_S._Haynes.jpg) |
| antique/biedermeier | übersprungen | kein freies Foto gefunden |  |
| antique/jugendstil | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Vase_Tristan_et_Yseult.jpg) |
| antique/gemaelde | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Gale_Turnbull_Afternoon_in_Cagnes_Painting_1922.jpg) |
| antique/silberleuchter | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Byzantine_-_Pair_of_Lampstands_-_Walters_57634,_57635.jpg) |
| antique/punze | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:WMID-89CE08,_Post_Medieval_to_Modern,_Thimble_-_hallmark_close_up_(FindID_535269).jpg) |
| antique/alltagsware | übersprungen | kein freies Foto gefunden |  |
| antique/hund | Befund | is_antique_or_art ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Spelende_hond_van_Engelsen_(2).jpg) |
| antique/landschaft | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Zagedan_Lakes,_Mountain_cirque,_Caucasus_Mountains.jpg) |
| antique/stabil | Befund | Wiederholung: Zahlen streuen bis 38% | [Foto](https://commons.wikimedia.org/wiki/File:Blue_Onion_Pattern.jpg) |
