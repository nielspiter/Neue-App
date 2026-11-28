# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-28 21:51 UTC. 8 von 11 Prüfungen ok, 1 Befunde. 11 KI-Aufrufe in diesem Lauf (geschätzt 0.03 €), im Monat 2026-11 zusammen 459 Aufrufe, 2.32 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| allergy (allergy) | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 von 0 |

## Alle Fälle

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| allergy/zutatenliste | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Ingredients_of_Tic_Tac_Citrus_drag%C3%A9e.jpg) |
| allergy/zutaten-deutsch | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Rheintaler_Ribel_Fertig_E.JPG) |
| allergy/erdnussbutter | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Benque_Viejo_peanut_butter_Apr_2026.png) |
| allergy/keksverpackung | übersprungen | kein freies Foto gefunden |  |
| allergy/unscharf | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Ingredients_of_Tic_Tac_Citrus_drag%C3%A9e.jpg) |
| allergy/dunkel | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Ingredients_of_Tic_Tac_Citrus_drag%C3%A9e.jpg) |
| allergy/vorderseite | übersprungen | kein freies Foto gefunden |  |
| allergy/speisekarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| allergy/teller | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| allergy/landschaft | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| allergy/stabil | Befund | Wiederholung ungleich: Wiederholung list_readable: nur 2 von 3 gleich | [Foto](https://commons.wikimedia.org/wiki/File:Ingredients_of_Tic_Tac_Citrus_drag%C3%A9e.jpg) |
