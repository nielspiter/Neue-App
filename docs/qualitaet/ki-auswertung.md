# KI-Auswertung mit Testfotos

Stand: 2026-11-28 17:00 UTC. 29 von 36 Fällen ok, 5 Befunde, 34 KI-Aufrufe in diesem Lauf, 61 im Monat 2026-11 (Grenze 700, geschätzt höchstens 0.61 €).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| listing/kaffeemaschine | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Person_making_coffee_with_an_espresso_machine_in_a_kitchen_setting.jpg) |
| listing/kinderwagen | Befund | is_sellable ist False, erwartet True; item.kind ist 'other', erwartet eins von ['kids'] | [Foto](https://commons.wikimedia.org/wiki/File:Baby_pram_stroller_parking_foyer_Silkeborg_Library_Denmark_02.jpg) |
| listing/fahrrad | übersprungen | kein freies Foto gefunden |  |
| listing/buecherstapel | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Stack_of_Books_for_decor.jpg) |
| listing/sofa | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Couch-furniture-living-room-sofa_(24300293356).jpg) |
| listing/landschaft | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| resale/jeans | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Denimjeans2.JPG) |
| resale/sneaker | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:A_pair_of_white_shoes.jpg) |
| resale/lederjacke | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Black_worn_leather_jacket_detail_1.jpg) |
| resale/kleid | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Tent_dress.jpg) |
| resale/handtasche | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Kelly_Bag.jpg) |
| resale/toaster | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Hamilton_Beach_Toaster_Oven_Model_31300_-_In_corner.jpg) |
| fridge/kuehlschrank | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/gemuese | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Frans_Snijders-Le_garde-manger.jpg) |
| fridge/eier-milch | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Peanuts,_Egg,_and_Milk_(33000737773).jpg) |
| fridge/vegan | Befund | verbotene Zutaten trotz Vorgabe: joghurt | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/auto | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Red_Lodge_Museum_and_The_Knot_Garden_from_Trenchard_Street_car_park_-_June_2026.jpg) |
| cards/baseballkarte | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| cards/spielkarten | Befund | is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Magic_the_Gathering_-_Trade.jpg) |
| cards/katze | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Cat_playing_with_a_lizard.jpg) |
| pethealth/hund-auge | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Toby_-_German_Shepherd_-_Andy_Mabbett_-_01.JPG) |
| pethealth/katze-fell | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Older_Cat_Jasmine_Close_Up.jpg) |
| pethealth/kaninchen | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Heimtier_004_2023_08_26.jpg) |
| pethealth/sofa | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Couch-furniture-living-room-sofa_(24300293356).jpg) |
| repair/schimmel | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Moldy_Shower_-_Black_Mold_Growth_in_Bathroom_(46195388355).jpg) |
| repair/wasserschaden | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Ceiling_water_damage.jpg) |
| repair/riss | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Cracked_Cream_Walls_(Unsplash).jpg) |
| repair/torte | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:My_birthday_cake!_Oops_there%27s_only_half_left!.jpg) |
| gainplate/pasta | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| gainplate/fruehstueck | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Milano%27s_Caf%C3%A9_egg_on_toast_Russell_Street_Stroud_Gloucestershire_England.jpg) |
| gainplate/salat | Befund | is_food ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Salad_Bowl_MET_DP258642.jpg) |
| gainplate/laptop | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Laptop_on_desk_book_stacks_(Unsplash).jpg) |
| correction/matheheft | übersprungen | kein freies Foto gefunden |  |
| correction/blume | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:D%C3%BClmen,_Weddern,_Sonnenblumen_--_2026_--_2005.jpg) |
| letter/brief | Befund | is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Metal_movable_type.jpg) |
| letter/hund | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spelende_hond_van_Engelsen_(2).jpg) |
