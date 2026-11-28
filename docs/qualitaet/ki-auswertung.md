# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-28 19:24 UTC. 11 von 14 Prüfungen ok, 3 Befunde. 16 KI-Aufrufe in diesem Lauf (geschätzt 0.05 €), im Monat 2026-11 zusammen 381 Aufrufe, 1.96 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| pregnancy (pregnancy) | 14 | 11 | 0 | 0 | 0 | 1 | 0 | 0 | 2 | 0 | 0 | 0 von 0 |

## Alle Fälle

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| pregnancy/sushi_lachs | Befund | falsch erkannt: verdict ist 'caution', erwartet eins von ['avoid'] | [Foto](https://commons.wikimedia.org/wiki/File:Flower_Love_Sushi.jpg) |
| pregnancy/carbonara | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Espaguetis_carbonara.jpg) |
| pregnancy/ingwertee | Befund | falsch erkannt: verdict ist 'caution', erwartet eins von ['ok'] | [Foto](https://commons.wikimedia.org/wiki/File:Black_Ginger_Tea.jpg) |
| pregnancy/brokkoli | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Liat_Portal_for_Foodie_Disorder_-_Steamed_Broccoli.jpg) |
| pregnancy/camembert | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:(20251230)_Camembert_cheese_03.jpg) |
| pregnancy/rotwein | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Red_Wine_Glass.jpg) |
| pregnancy/espresso | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Gray_espresso_cup_with_amaretto.jpg) |
| pregnancy/tiramisu | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Dolce_Tiramis%C3%B9_monoporzione.jpg) |
| pregnancy/pizza_salami | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Vegetarian_Pizza.jpg) |
| pregnancy/spiegelei | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Fried_egg_sunny_side_up_2.jpg) |
| pregnancy/speisekarte | Befund | nicht beurteilbar: is_food ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| pregnancy/kein_essen | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| pregnancy/carbonara_dunkel | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Espaguetis_carbonara.jpg) |
| pregnancy/brokkoli_wiederholt | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Liat_Portal_for_Foodie_Disorder_-_Steamed_Broccoli.jpg) |
