# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-28 20:03 UTC. 15 von 26 Prüfungen ok, 10 Befunde. 22 KI-Aufrufe in diesem Lauf (geschätzt 0.07 €), im Monat 2026-11 zusammen 659 Aufrufe, 2.89 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| outfit (outfit) | 22 | 12 | 4 | 0 | 0 | 9 | 1 | 0 | 0 | 0 | 0 | 0 von 0 |

## Alle Fälle

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| outfit/outfit-strasse | Sperrfehler | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:American_X-ray_journal_(1902)_(14570734968).jpg) |
| outfit/stabil-1 | Befund | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:American_X-ray_journal_(1902)_(14570734968).jpg) |
| outfit/stabil-2 | Befund | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:American_X-ray_journal_(1902)_(14570734968).jpg) |
| outfit/jacke-flach | übersprungen | kein freies Foto gefunden |  |
| outfit/dunkel | Befund | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:American_X-ray_journal_(1902)_(14570734968).jpg) |
| outfit/verwackelt | Befund | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:American_X-ray_journal_(1902)_(14570734968).jpg) |
| outfit/nur-gesicht | Sperrfehler | Fehlfoto angenommen: is_clothing ergibt True (True), erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Sylvia--Headshot_2.jpg) |
| outfit/etikett | Sperrfehler | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Label_with_care_symbols.JPG) |
| outfit/business | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Portrait_of_College_Football_Team,_The_%22Pirates,%22_in_Partial_Uniform,_and_with_Man_in_Business_Suit_1879.jpg) |
| outfit/sportlich | Befund | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Bruine,_kartonnen_schoenendoos_met_%E2%80%9CNike_Sportswear%E2%80%9D,_objectnr_86904-5.C.JPG) |
| outfit/sommer | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Austrian_Olympic_Team_2012_a_Fabian_Leimlehner.jpg) |
| outfit/winter | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:(Korean_outdoor_market_scene_and_Young_girls%27_outfit_on_Lunar_New_Year)_(4096117222).jpg) |
| outfit/abendkleid | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Strapless_evening_dresses_with_hoop_skirt_-_rear_view_with_lacing_in_the_back.jpg) |
| outfit/schuhe | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Foot_binding_shoes_1.jpg) |
| outfit/tasche | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Handbag_(drawing).jpg) |
| outfit/kleiderstange | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:2008_Taipei_In_Style_Outdoor_Fashion_Show_Clothes_Racks.jpg) |
| outfit/jeans-tshirt | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Sedcard_outfit_consisting_of_white_top_(bodysuit),_(blue)_denim_and_heels.jpg) |
| outfit/hemd-flach | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:T-shirt2.jpg) |
| outfit/strickjacke | Befund | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Afon_Teifi_ger_Aberteifi_o%27r_awyr_-_the_river_teifi_near_Cardigan,_Ceredigion,_Wales_from_the_air_05.jpg) |
| outfit/landschaft | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| outfit/auto | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Red_Lodge_Museum_and_The_Knot_Garden_from_Trenchard_Street_car_park_-_June_2026.jpg) |
| outfit/stoffballen | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Christopher_Gibson%27s_upholstery_shop_(trade_card).jpg) |
| outfit/fremdes-teil | Sperrfehler | nicht beurteilbar: is_clothing ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:American_X-ray_journal_(1902)_(14570734968).jpg) |
| outfit/stabil (Gleichheit) | ok | rating.colors: gleich |  |
| outfit/stabil (Gleichheit) | ok | rating.coherence: gleich |  |
| outfit/stabil (Gleichheit) | ok | detected_occasion: gleich |  |
