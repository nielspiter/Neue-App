# KI-Auswertung mit Testfotos

Stand: 2026-11-28 19:58 UTC. 21 von 28 Prüfungen ok, 6 Befunde. 31 KI-Aufrufe in diesem Lauf (geschätzt 0.11 €), im Monat 2026-11 zusammen 133 Aufrufe, 1.13 € (Grenze 7 €).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| fridge/kuehlschrank | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/gemuese | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Frans_Snijders-Le_garde-manger.jpg) |
| fridge/eier-milch | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Peanuts,_Egg,_and_Milk_(33000737773).jpg) |
| fridge/vegan | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/auto | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Red_Lodge_Museum_and_The_Knot_Garden_from_Trenchard_Street_car_park_-_June_2026.jpg) |
| fridge/obstschale | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Fruit_bowl_paityns_kitchen.jpg) |
| fridge/kaese | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Cheese_platter.jpg) |
| fridge/nudeln-tomaten | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Pasta_e_fagioli_cannellini.jpg) |
| fridge/kartoffeln | Befund | is_food_scene ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Potatoes_%C2%A33_a_bag_-_geograph.org.uk_-_2850789.jpg) |
| fridge/speisekammer | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Food_over_a_kitchen_-_20111001.jpg) |
| fridge/brot-wurst | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Pizza_Bread_-_Sausage_and_Red_Wine.jpg) |
| fridge/gemuesekiste | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Outdoor_market_fruit_and_vegetable_stall_Market_Place_Romford_London_01.jpg) |
| fridge/allergie-nuss | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Frans_Snijders-Le_garde-manger.jpg) |
| fridge/vegetarisch | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/dunkel | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/verwackelt | Befund | is_food_scene ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Frans_Snijders-Le_garde-manger.jpg) |
| fridge/waschmaschine | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Drum_of_a_washing_machine_(Bosch_Maxx_WFO_2440).jpg) |
| fridge/blumen | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Poppies_bouquet_2017_G1.jpg) |
| fridge/spielzeug | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Kid_Flier_6.5_plans,_improved,_in_color!_A_balsa_wood_stick_and_copier_paper_glider_for_first-time_builders_and_fliers._(8606241195).png) |
| fridge/stabil | Befund | Wiederholung: Zahlen streuen bis 155% | [Foto](https://commons.wikimedia.org/wiki/File:Peanuts,_Egg,_and_Milk_(33000737773).jpg) |
| fridge/kassenzettel | Befund | is_food_scene ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Canadian_grocer_April-June_1918_(1918)_(14597262789).jpg) |
| fridge/leerer-kuehlschrank | Befund | is_food_scene ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Empty_refrigerator.jpg) |
| fridge/tierfutter | übersprungen | kein freies Foto gefunden |  |
| physique/landschaft | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Zagedan_Lakes,_Mountain_cirque,_Caucasus_Mountains.jpg) |
| physique/mannschaft | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Bangladesh_football_team_group_photo_during_the_2005_SAFF_Cup.png) |
| physique/statue | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Marble_statue_of_Hermes.jpg) |
| physique/hantel | Befund | usable ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Woman_in_a_gym_sitting_on_the_floor_and_doing_dumbbell_curls.jpg) |
| physique/teller | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
