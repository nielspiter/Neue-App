# KI-Auswertung mit Testfotos

Stand: 2026-11-28 16:51 UTC. 19 von 36 Fällen ok, 8 Befunde, 27 KI-Aufrufe in diesem Lauf, 27 im Monat 2026-11 (Grenze 700, geschätzt höchstens 0.27 €).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| listing/kaffeemaschine | Befund | is_sellable ist False, erwartet True; item.kind ist 'other', erwartet eins von ['home', 'electronics'] | [Foto](https://commons.wikimedia.org/wiki/File:Person_making_coffee_with_an_espresso_machine_in_a_kitchen_setting.jpg) |
| listing/kinderwagen | Befund | is_sellable ist False, erwartet True; item.kind ist 'other', erwartet eins von ['kids'] | [Foto](https://commons.wikimedia.org/wiki/File:Baby_pram_stroller_parking_foyer_Silkeborg_Library_Denmark_02.jpg) |
| listing/fahrrad | Befund | is_sellable ist False, erwartet True; keins der Wörter fahrrad, rad, bike in der Antwort | [Foto](https://commons.wikimedia.org/wiki/File:Meiji_Park_Underground_Bicycle_Parking_the_interior_from_S_to_N_Hakata-ku_Fukuoka_20240430.jpg) |
| listing/buecherstapel | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Stack_of_Books_for_decor.jpg) |
| listing/sofa | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Couch-furniture-living-room-sofa_(24300293356).jpg) |
| listing/landschaft | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| resale/jeans | Befund | is_fashion_item ist False, erwartet True; keins der Wörter jeans in der Antwort | [Foto](https://commons.wikimedia.org/wiki/File:Long_(5748149058).jpg) |
| resale/sneaker | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:A_pair_of_white_shoes.jpg) |
| resale/lederjacke | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Black_worn_leather_jacket_detail_1.jpg) |
| resale/kleid | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Tent_dress.jpg) |
| resale/handtasche | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Kelly_Bag.jpg) |
| resale/toaster | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Hamilton_Beach_Toaster_Oven_Model_31300_-_In_corner.jpg) |
| fridge/kuehlschrank | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/gemuese | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Frans_Snijders-Le_garde-manger.jpg) |
| fridge/eier-milch | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Peanuts,_Egg,_and_Milk_(33000737773).jpg) |
| fridge/vegan | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/auto | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Red_Lodge_Museum_and_The_Knot_Garden_from_Trenchard_Street_car_park_-_June_2026.jpg) |
| cards/baseballkarte | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| cards/spielkarten | Befund | is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Trading_cards_vending_machine.jpg) |
| cards/katze | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Cat_playing_with_a_lizard.jpg) |
| pethealth/hund-auge | Befund | species_seen ist 'cat', erwartet eins von ['dog'] | [Foto](https://commons.wikimedia.org/wiki/File:Dog_eye_makro.jpg) |
| pethealth/katze-fell | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Older_Cat_Jasmine_Close_Up.jpg) |
| pethealth/kaninchen | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Heimtier_004_2023_08_26.jpg) |
| pethealth/sofa | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Couch-furniture-living-room-sofa_(24300293356).jpg) |
| repair/schimmel | Befund | is_home_issue ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Dura-Europos_archival_photograph,_YUAG_negative_number_dam-151~01_-object-id-11106.jpg) |
| repair/wasserschaden | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Ceiling_water_damage.jpg) |
| repair/riss | Befund | is_home_issue ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Damaged_plaster_(Amal_Kumar_via_Poly_Haven).png) |
| repair/torte | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
| gainplate/pasta | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
| gainplate/fruehstueck | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
| gainplate/salat | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
| gainplate/laptop | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
| correction/matheheft | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
| correction/blume | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
| letter/brief | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
| letter/hund | übersprungen | Fotosuche fehlgeschlagen: HTTP Error 429: Too Many Requests |  |
