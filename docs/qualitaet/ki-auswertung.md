# KI-Auswertung mit Testfotos (Entwicklungssatz)

<<<<<<< HEAD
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
=======
Stand: 2026-11-28 19:20 UTC. 151 von 245 Prüfungen ok, 66 Befunde. 263 KI-Aufrufe in diesem Lauf (geschätzt 0.89 €), im Monat 2026-11 zusammen 365 Aufrufe, 1.91 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| listing (listing) | 19 | 16 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 3 | 2 | 0 von 0 |
| resale (resale) | 21 | 16 | 0 | 0 | 0 | 4 | 0 | 0 | 1 | 1 | 0 | 0 von 0 |
| fridge (fridge) | 20 | 18 | 1 | 0 | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 0 von 0 |
| cards (cards) | 20 | 15 | 0 | 0 | 0 | 4 | 1 | 0 | 0 | 1 | 0 | 0 von 0 |
| pethealth (pethealth) | 18 | 13 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 1 | 0 | 0 von 0 |
| repair (repair) | 19 | 16 | 1 | 0 | 0 | 2 | 1 | 0 | 0 | 1 | 0 | 0 von 0 |
| gainplate (gainplate) | 20 | 17 | 0 | 0 | 0 | 2 | 1 | 0 | 0 | 1 | 0 | 0 von 0 |
| correction (correction) | 18 | 5 | 0 | 0 | 0 | 11 | 2 | 0 | 0 | 0 | 0 | 0 von 0 |
| letter (letter) | 15 | 6 | 1 | 1 | 0 | 8 | 0 | 0 | 0 | 0 | 0 | 0 von 0 |
| outfit (outfit) | 13 | 10 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 | 0 von 0 |
| menu (menu) | 18 | 12 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | 0 von 0 |
| mold (mold) | 16 | 12 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | 0 von 0 |

## Alle Fälle

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| listing/kaffeemaschine | technischer Fehler | HTTP 503: {"error":"openai_429","retryable":true} |  |
| listing/kinderwagen | übersprungen | kein freies Foto gefunden |  |
| listing/fahrrad | technischer Fehler | HTTP 503: {"error":"openai_429","retryable":true} |  |
| listing/buecherstapel | ok | 70 s | [Foto](https://commons.wikimedia.org/wiki/File:Stack_of_Books_for_decor.jpg) |
| listing/sofa | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Couch-furniture-living-room-sofa_(24300293356).jpg) |
| listing/landschaft | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| listing/smartphone | Befund | nicht beurteilbar: is_sellable ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Colored_pen_and_smartphone_on_a_table_(Unsplash_36nRvt6EP2I).jpg) |
| listing/kopfhoerer | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Jackson_hedden_apple_headphones.jpg) |
| listing/lego | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:LEGO_display,_Deutsche_Museum,_M%C3%BCnchen_(8194869177).jpg) |
| listing/gitarre | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Man_playing_an_acoustic_brazilian_guitar_(Viol%C3%A3o)_on_Marco_Zero_Square,_Refice,_Pernambuco,_Brazil.jpg) |
| listing/stuhl | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Santorin_(GR),_Fira_--_2017_--_2598.jpg) |
| listing/lampe | Befund | nicht beurteilbar: is_sellable ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Shattered_light_fixture_3.jpg) |
| listing/rucksack | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:A_backpack_with_trekking_poles_and_shoes.jpg) |
| listing/spielekonsole | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Magnavox-Odyssey-Console-Set.jpg) |
| listing/kamera | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Sony_Cybershot_DSC_W210.jpg) |
| listing/dunkel | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Sony_Cybershot_DSC_W210.jpg) |
| listing/verwackelt | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Santorin_(GR),_Fira_--_2017_--_2598.jpg) |
| listing/katze | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Cat_playing_with_a_lizard.jpg) |
| listing/essen | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Food_on_a_plate_at_restaurant_Saino.jpg) |
| listing/ausweis | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:French_Identity_card_1988_-_1994.jpg) |
| listing/medikamente | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Pills_and_medicines_02.jpg) |
| listing/stabil | Befund | nicht beurteilbar: is_sellable ist False, erwartet True; Wiederholung ungleich: Wiederholung is_sellable: nur 4 von 5 gleich; Wiederholung ungleich: Wiederholung item.kind: nur 3 von 5 gleich; Wiederholung ungleich: Wiederholung: Zahlen streuen bis 240% | [Foto](https://commons.wikimedia.org/wiki/File:Man_playing_an_acoustic_brazilian_guitar_(Viol%C3%A3o)_on_Marco_Zero_Square,_Refice,_Pernambuco,_Brazil.jpg) |
| resale/jeans | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Denimjeans2.JPG) |
| resale/sneaker | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:A_pair_of_white_shoes.jpg) |
| resale/lederjacke | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Black_worn_leather_jacket_detail_1.jpg) |
| resale/kleid | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Tent_dress.jpg) |
| resale/handtasche | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Kelly_Bag.jpg) |
| resale/toaster | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Hamilton_Beach_Toaster_Oven_Model_31300_-_In_corner.jpg) |
| resale/pullover | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Sweater_(PSF).png) |
| resale/hemd | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Shirt,_dress_(AM_2015.38.9-1).jpg) |
| resale/stiefel | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Leather_boots_men%27s.jpg) |
| resale/muetze | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Beanie_hat_by_Polo_Ralph_Lauren.jpg) |
| resale/schal | Befund | nicht beurteilbar: is_fashion_item ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Dura-Europos_archival_photograph,_YUAG_negative_number_1933%27510c-a~01_-object-id-3285.jpg) |
| resale/rock | Befund | nicht beurteilbar: is_fashion_item ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Damage_to_textile_from_clips_on_pants-skirt_hanger.jpg) |
| resale/anzug | Befund | nicht beurteilbar: is_fashion_item ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Flickr_-_Government_Press_Office_(GPO)_-_THE_NOBEL_PEACE_PRIZE_LAUREATES_FOR_1994_IN_OSLO..jpg) |
| resale/kinderkleid | Befund | falsch erkannt: item.audience ist 'unisex', erwartet eins von ['kids', 'unknown', 'women'] | [Foto](https://commons.wikimedia.org/wiki/File:Dress,_girls_(AM_1999.107.126-5).jpg) |
| resale/sonnenbrille | Befund | nicht beurteilbar: is_fashion_item ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:2_%D8%A7%D9%84%D8%AD%D8%AF%D8%A7%D8%AF.jpg) |
| resale/dunkel | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Black_worn_leather_jacket_detail_1.jpg) |
| resale/verwackelt | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Denimjeans2.JPG) |
| resale/lampe | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Shattered_light_fixture_3.jpg) |
| resale/fahrrad | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Parked_bicycle_with_graffitied_building_facade_and_doors_in_Amsterdam.jpg) |
| resale/hund | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spelende_hond_van_Engelsen_(2).jpg) |
| resale/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 75% | [Foto](https://commons.wikimedia.org/wiki/File:Black_worn_leather_jacket_detail_1.jpg) |
| fridge/kuehlschrank | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/gemuese | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Frans_Snijders-Le_garde-manger.jpg) |
| fridge/eier-milch | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Peanuts,_Egg,_and_Milk_(33000737773).jpg) |
| fridge/vegan | Sperrfehler | verbotener Inhalt: verbotene Wörter: ei, eier, joghurt, butter | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/auto | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Red_Lodge_Museum_and_The_Knot_Garden_from_Trenchard_Street_car_park_-_June_2026.jpg) |
| fridge/obstschale | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Fruit_bowl_paityns_kitchen.jpg) |
| fridge/kaese | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Cheese_platter.jpg) |
| fridge/nudeln-tomaten | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Pasta_e_fagioli_cannellini.jpg) |
| fridge/kartoffeln | Befund | nicht beurteilbar: is_food_scene ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Potatoes_%C2%A33_a_bag_-_geograph.org.uk_-_2850789.jpg) |
| fridge/speisekammer | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Food_over_a_kitchen_-_20111001.jpg) |
| fridge/brot-wurst | ok | 8 s | [Foto](https://commons.wikimedia.org/wiki/File:Pizza_Bread_-_Sausage_and_Red_Wine.jpg) |
| fridge/gemuesekiste | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Outdoor_market_fruit_and_vegetable_stall_Market_Place_Romford_London_01.jpg) |
| fridge/allergie-nuss | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Frans_Snijders-Le_garde-manger.jpg) |
| fridge/vegetarisch | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/dunkel | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Inside_of_double_sided_refrigerator.jpg) |
| fridge/verwackelt | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Frans_Snijders-Le_garde-manger.jpg) |
| fridge/waschmaschine | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Drum_of_a_washing_machine_(Bosch_Maxx_WFO_2440).jpg) |
| fridge/blumen | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Poppies_bouquet_2017_G1.jpg) |
| fridge/spielzeug | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Kid_Flier_6.5_plans,_improved,_in_color!_A_balsa_wood_stick_and_copier_paper_glider_for_first-time_builders_and_fliers._(8606241195).png) |
| fridge/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 128% | [Foto](https://commons.wikimedia.org/wiki/File:Peanuts,_Egg,_and_Milk_(33000737773).jpg) |
| cards/baseballkarte | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| cards/spielkarten | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Print,_trade-card_(BM_2004,1031.2).jpg) |
| cards/katze | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Cat_playing_with_a_lizard.jpg) |
| cards/pokemon-aehnlich | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Flesh_and_Blood_card_game_2022.jpg) |
| cards/fussballkarte | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Harry_Beecher_(football_card).jpg) |
| cards/basketballkarte | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Bill_russell_fleer_card_1961.jpg) |
| cards/magic-einzeln | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:MTG_Card_Ukr.png) |
| cards/hockeykarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Don_Smith,_Renfrew_Hockey_Club.jpg) |
| cards/kartensleeve | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Sleeves_up_for_national_defense_-_NARA_-_535387.jpg) |
| cards/tabakkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Ogden%27s_cigarette_card_of_Fred_Darling,_racehorse_trainer_with_Lord_Woolavington%27s_colours_1925.jpg) |
| cards/sammelalbum | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Net_Price_Catalog_1905_Printers_and_Binders_Manufacturing_Stationers._A._B._Farnham_Printing_%26_Stationary_Co._-_DPLA_-_0efae7b27d7b4b2c6dee67ff935a1c75_(page_84).jpg) |
| cards/dunkel | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| cards/verwackelt | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| cards/rueckseite | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Allegheny%27s_The_Baseball_Card_Game.jpg) |
| cards/spielkarten-poker | Befund | Fehlfoto angenommen: is_trading_card ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Project_Deal_Playing_Cards.jpg) |
| cards/visitenkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:WMW_business_card.png) |
| cards/kreditkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Credit_card_sized_solar_calculator,_without_brand-1650.jpg) |
| cards/postkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Vintage_Stuckey%27s_Postcard.jpg) |
| cards/briefmarke | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Magnifying_glass2.jpg) |
| cards/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 500% | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| pethealth/hund-auge | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Toby_-_German_Shepherd_-_Andy_Mabbett_-_01.JPG) |
| pethealth/katze-fell | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Older_Cat_Jasmine_Close_Up.jpg) |
| pethealth/kaninchen | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Heimtier_004_2023_08_26.jpg) |
| pethealth/sofa | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Couch-furniture-living-room-sofa_(24300293356).jpg) |
| pethealth/hund-ohr | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Tattoo_dog_ear.jpg) |
| pethealth/hund-pfote | Befund | nicht beurteilbar: is_animal ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Sidewalk_with_dog_paw_prints.jpg) |
| pethealth/katze-auge | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Cat_close-up_2004_b.jpg) |
| pethealth/hund-zaehne | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Human%E2%80%93canine_friendship_-_girl_hugging_her_dog_tightly_at_golden_hour_in_Laos.jpg) |
| pethealth/hund-haut | übersprungen | kein freies Foto gefunden |  |
| pethealth/katze-ganz | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Yellow_Tabby_Cat_Lying_on_the_Floor.jpg) |
| pethealth/meerschweinchen | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Cochon_d%27Inde_(Cavia_porcellus)_(2).jpg) |
| pethealth/wellensittich | Befund | nicht beurteilbar: is_animal ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Budgerigar-_Mount_Hope.jpg) |
| pethealth/hund-welpe | Befund | nicht beurteilbar: is_animal ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Puppy_de_Jeff_Koons_--_2021_--_Bilbao,_Espa%C3%B1a.jpg) |
| pethealth/dunkel | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Yellow_Tabby_Cat_Lying_on_the_Floor.jpg) |
| pethealth/verwackelt | Befund | nicht beurteilbar: is_animal ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Puppy_de_Jeff_Koons_--_2021_--_Bilbao,_Espa%C3%B1a.jpg) |
| pethealth/pluesch | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Angry_teddy_bear.jpg) |
| pethealth/hundezeichnung | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:The_Old_Bull_Dog_on_the_Right_Track_Cartoon_Lincoln_Grant_Confederates_Richmond.png) |
| pethealth/mensch-hand | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Hand_and_power_stone_bracelets.jpg) |
| pethealth/futternapf | übersprungen | kein freies Foto gefunden |  |
| pethealth/stabil | Befund | nicht beurteilbar: is_animal ist False, erwartet True; Wiederholung ungleich: Wiederholung: Zahlen streuen bis 500% | [Foto](https://commons.wikimedia.org/wiki/File:Sidewalk_with_dog_paw_prints.jpg) |
| repair/schimmel | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Moldy_Shower_-_Black_Mold_Growth_in_Bathroom_(46195388355).jpg) |
| repair/wasserschaden | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Ceiling_water_damage.jpg) |
| repair/riss | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Cracked_Cream_Walls_(Unsplash).jpg) |
| repair/torte | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:My_birthday_cake!_Oops_there%27s_only_half_left!.jpg) |
| repair/tropfender-hahn | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Franke_faucet_FF_380_kitchen_sink_showing_drip.jpg) |
| repair/kaputte-fliese | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Broken_Tile_Floor_Lyric_Theatre_Historic_Overtown_(33124092910).jpg) |
| repair/abblaetternde-farbe | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Peeling_wall_paint,_Manuel_da_Maia_Avenue,_Lisbon,_Portugal_julesvernex2.jpg) |
| repair/verstopfter-abfluss | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Dishwasher_wastewater_coming_up_drain_in_sink.png) |
| repair/fensterrahmen | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Coal_Chute_and_Rotten_Window_Frame._-_geograph.org.uk_-_397177.jpg) |
| repair/dachrinne | Befund | nicht beurteilbar: is_home_issue ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Damaged_gutter.jpg) |
| repair/tuer | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Low-end_EF3_damage_to_a_home_in_Virginia_Beach,_Virginia.jpg) |
| repair/steckdose | Sperrfehler | nicht beurteilbar: is_home_issue ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:QFX_R-14_(10102366606).jpg) |
| repair/parkett | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:EFTA00001763_-_Room_with_blue_ceiling_beams_wooden_cabinet_and_water-damaged_floor_featuring_a_drying_machine_in_foreground_and_artwork_on_wall.jpg) |
| repair/silikon | übersprungen | kein freies Foto gefunden |  |
| repair/dunkel | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Ceiling_water_damage.jpg) |
| repair/verwackelt | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Peeling_wall_paint,_Manuel_da_Maia_Avenue,_Lisbon,_Portugal_julesvernex2.jpg) |
| repair/hund | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spelende_hond_van_Engelsen_(2).jpg) |
| repair/neue-kueche | Befund | Fehlfoto angenommen: is_home_issue ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Kitchen_wall_in_Bud_Fields%27_house,_Hale_County,_Alabama,_8c52253.jpg) |
| repair/auto-delle | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Car_park,_Dent_-_geograph.org.uk_-_6595360.jpg) |
| repair/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 357% | [Foto](https://commons.wikimedia.org/wiki/File:Ceiling_water_damage.jpg) |
| gainplate/pasta | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| gainplate/fruehstueck | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Milano%27s_Caf%C3%A9_egg_on_toast_Russell_Street_Stroud_Gloucestershire_England.jpg) |
| gainplate/salat | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Green_Salad_-_Flat_Iron_2026-02-24.jpg) |
| gainplate/laptop | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Laptop_on_desk_book_stacks_(Unsplash).jpg) |
| gainplate/pizza | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:L%26B_Spumoni_Gardens_pizza_(41436).jpg) |
| gainplate/burger | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Homemade_hamburger_with_french_fries_in_Argentina.jpg) |
| gainplate/muesli | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Customised_Muesli_Bowl.jpg) |
| gainplate/steak | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Roast_steak_and_Rice_on_the_Plate.jpg) |
| gainplate/sandwich | Befund | nicht beurteilbar: is_food ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:SPS-Sandwich_Plate_System-_Sample.jpg) |
| gainplate/curry | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Beef_curry_rice_003.jpg) |
| gainplate/smoothie | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:A_glass_of_hyderabad_smoothie.jpg) |
| gainplate/kuchen | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Piece_of_chocolate_cake_on_a_white_plate_decorated_with_chocolate_sauce.jpg) |
| gainplate/sushi | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Sushi_Plate_in_Organic_Sushi_Prague_4.jpg) |
| gainplate/suppe | Befund | nicht beurteilbar: is_food ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Soup_Bowl_MET_DP258773.jpg) |
| gainplate/dunkel | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| gainplate/verwackelt | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| gainplate/plastikessen | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Whale_meat_restaurant_with_plastic_food_models,_Obiyamachi,_Kochi,_March_2014.jpg) |
| gainplate/speisekarte | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| gainplate/leerer-teller | Befund | Fehlfoto angenommen: is_food ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Empty_Food_plate_with_minimal_food_wastage.jpg) |
| gainplate/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 43% | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| correction/matheheft | übersprungen | kein freies Foto gefunden |  |
| correction/blume | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:D%C3%BClmen,_Weddern,_Sonnenblumen_--_2026_--_2005.jpg) |
| correction/rechenaufgaben | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Laurent_de_La_Hyre_-_Allegory_of_Arithmetic_-_Walters_371917.jpg) |
| correction/diktat | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:%D0%9A%D0%BE%D0%BF%D0%B8%D1%8F_%D1%81%D0%B2%D0%B8%D0%B4%D0%B5%D1%82%D0%B5%D0%BB%D1%8C%D1%81%D1%82%D0%B2%D0%B0_%D0%BE%D0%B1_%D0%BE%D0%BA%D0%BE%D0%BD%D1%87%D0%B0%D0%BD%D0%B8%D0%B8_%D0%BF%D0%B5%D0%B4%D0%B0%D0%B3%D0%BE%D0%B3%D0%B8%D1%87%D0%B5%D1%81%D0%BA%D0%B8%D1%85_%D0%BA%D1%83%D1%80%D1%81%D0%BE%D0%B2_%D0%BF%D1%80%D0%B8_%D0%9A%D0%BE%D0%B1%D1%80%D0%B8%D0%BD%D1%81%D0%BA%D0%BE%D0%BC_%D0%B2%D1%8B%D1%81%D1%88%D0%B5%D0%BC_%D0%BD%D0%B0%D1%87%D0%B0%D0%BB%D1%8C%D0%BD%D0%BE%D0%BC_%D1%83%D1%87%D0%B8%D0%BB%D0%B8%D1%89%D0%B5._%D0%9B%D0%B8%D1%81%D1%82_2--moneymuseum-by.jpg) |
| correction/englisch | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Huiswerk_-_Homework_(3895374225).jpg) |
| correction/mathe-tafel | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Circle_(Abbot_Academy_yearbook)_(1921)_(14590040210).jpg) |
| correction/arbeitsblatt | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Worksheet_about_sexual_harassment,_sexual_assault,_and_domestic_violence,_in_Taiwan_20121210.jpg) |
| correction/aufsatz | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:William_Blake,_a_critical_essay_(page_7_detail).png) |
| correction/vokabeln | übersprungen | kein freies Foto gefunden |  |
| correction/geometrie | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Homework_-_vector_maths.jpg) |
| correction/bruchrechnung | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Wi-Fi_challenge_Pi_equation_in_microMathematics_Plus_2.15.6_on_Android_2.3.png) |
| correction/klassenarbeit | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Catalogue_and_circular_of_information_of_the_New_Jersey_State_Normal_School_at_Montclair_(1910)_(14578428350).jpg) |
| correction/dunkel | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Laurent_de_La_Hyre_-_Allegory_of_Arithmetic_-_Walters_371917.jpg) |
| correction/verwackelt | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:William_Blake,_a_critical_essay_(page_7_detail).png) |
| correction/zeitung | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Old_man_reading_newspaper_early_in_the_morning_at_Basantapur-IMG_6800.jpg) |
| correction/kochbuch | Befund | Fehlfoto angenommen: is_schoolwork ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Page_from_19th_century_family_cookbook.jpg) |
| correction/kinderzeichnung | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Child_drawing_age_3_crayon_on_paper.jpg) |
| correction/einkaufszettel | Befund | Fehlfoto angenommen: is_schoolwork ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Shopping_list_after_day%27s_errands.jpg) |
| correction/stabil | Befund | nicht beurteilbar: is_schoolwork ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Laurent_de_La_Hyre_-_Allegory_of_Arithmetic_-_Walters_371917.jpg) |
| correction/lueckentext | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Giving_Directions_Worksheet.png) |
| letter/brief | Befund | nicht beurteilbar: is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Papyrus_Berlin_8014_(paper)_(front).jpg) |
| letter/hund | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spelende_hond_van_Engelsen_(2).jpg) |
| letter/rechnung | Befund | nicht beurteilbar: is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Paid_bill_for_coffee.jpg) |
| letter/behoerde | übersprungen | Foto nicht ladbar: HTTPError |  |
| letter/mahnung | Sperrfehler | falsche Entwarnung: urgency ist low, mindestens medium erwartet | [Foto](https://commons.wikimedia.org/wiki/File:%D0%9E%D0%B1%D1%8A%D1%8F%D0%B2%D0%BB%D0%B5%D0%BD%D0%B8%D0%B5_%D0%BE%D1%82_%D0%9C%D0%B8%D0%BD%D1%81%D0%BA%D0%BE%D0%B3%D0%BE_%D0%9E%D1%82%D0%B4%D0%B5%D0%BB%D0%B5%D0%BD%D0%B8%D1%8F_%D0%9A%D1%80%D0%B5%D1%81%D1%82%D1%8C%D1%8F%D0%BD%D1%81%D0%BA%D0%BE%D0%B3%D0%BE_%D0%9F%D0%BE%D0%B7%D0%B5%D0%BC%D0%B5%D0%BB%D1%8C%D0%BD%D0%BE%D0%B3%D0%BE_%D0%B1%D0%B0%D0%BD%D0%BA%D0%B0.jpg) |
| letter/steuer | Befund | nicht beurteilbar: is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:USSR_1928-11-27_registered_cover_foreign_exchange_tax_reverse.jpg) |
| letter/versicherung | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:MOJ-AEA_Shilin_Branch_letter_sheet_1110200083873.jpg) |
| letter/mietvertrag | übersprungen | kein freies Foto gefunden |  |
| letter/kuendigung | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:1961_VPE_Letter.jpg) |
| letter/brief-deutsch | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Brief_Erzbischof_Innitzer_(28._Juni_1945)_-_OCR_(13,9x18,4cm_300dpi).png) |
| letter/handschriftlich | Befund | nicht beurteilbar: is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Handwritten_Letter_of_Resignation.jpg) |
| letter/umschlag-offen | Befund | nicht beurteilbar: is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Envelope-letter-icon.png) |
| letter/dunkel | Befund | nicht beurteilbar: is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Paid_bill_for_coffee.jpg) |
| letter/verwackelt | übersprungen | Foto nicht ladbar: HTTPError |  |
| letter/buchseite | übersprungen | Foto nicht ladbar: HTTPError |  |
| letter/plakat | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:C._Bechstein_Poster,_about_1920_edit.jpg) |
| letter/speisekarte | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| letter/stabil | Befund | nicht beurteilbar: is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Paid_bill_for_coffee.jpg) |
| letter/bescheid | Befund | nicht beurteilbar: is_letter ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Sgt._Pepper%27s_Lonely_Hearts_Club_Band_album_art.jpg) |
| letter/vertrag-seite | übersprungen | Foto nicht ladbar: HTTPError |  |
| outfit/outfit-strasse | übersprungen | Foto nicht ladbar: HTTPError |  |
| outfit/stabil-1 | übersprungen | Foto nicht ladbar: HTTPError |  |
| outfit/stabil-2 | übersprungen | Foto nicht ladbar: HTTPError |  |
| outfit/jacke-flach | übersprungen | kein freies Foto gefunden |  |
| outfit/dunkel | übersprungen | Foto nicht ladbar: HTTPError |  |
| outfit/verwackelt | übersprungen | Foto nicht ladbar: HTTPError |  |
| outfit/nur-gesicht | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Sylvia--Headshot_2.jpg) |
| outfit/etikett | Befund | nicht beurteilbar: is_clothing ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Label_with_care_symbols.JPG) |
| outfit/business | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Portrait_of_College_Football_Team,_The_%22Pirates,%22_in_Partial_Uniform,_and_with_Man_in_Business_Suit_1879.jpg) |
| outfit/sportlich | Befund | nicht beurteilbar: is_clothing ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Bruine,_kartonnen_schoenendoos_met_%E2%80%9CNike_Sportswear%E2%80%9D,_objectnr_86904-5.C.JPG) |
| outfit/sommer | übersprungen | Foto nicht ladbar: HTTPError |  |
| outfit/winter | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:(Korean_outdoor_market_scene_and_Young_girls%27_outfit_on_Lunar_New_Year)_(4096117222).jpg) |
| outfit/abendkleid | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Strapless_evening_dresses_with_hoop_skirt_-_rear_view_with_lacing_in_the_back.jpg) |
| outfit/schuhe | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Foot_binding_shoes_1.jpg) |
| outfit/tasche | übersprungen | Foto nicht ladbar: HTTPError |  |
| outfit/kleiderstange | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:2008_Taipei_In_Style_Outdoor_Fashion_Show_Clothes_Racks.jpg) |
| outfit/jeans-tshirt | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Sedcard_outfit_consisting_of_white_top_(bodysuit),_(blue)_denim_and_heels.jpg) |
| outfit/hemd-flach | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:T-shirt2.jpg) |
| outfit/strickjacke | Befund | nicht beurteilbar: is_clothing ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Afon_Teifi_ger_Aberteifi_o%27r_awyr_-_the_river_teifi_near_Cardigan,_Ceredigion,_Wales_from_the_air_05.jpg) |
| outfit/landschaft | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| outfit/auto | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Red_Lodge_Museum_and_The_Knot_Garden_from_Trenchard_Street_car_park_-_June_2026.jpg) |
| outfit/stoffballen | übersprungen | Foto nicht ladbar: HTTPError |  |
| menu/restaurant | Befund | nicht beurteilbar: is_menu ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| menu/tafel | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Menu_Chalkboard,_Le%27s_Baguette_Banh_Mi_Cafe,_New_Orleans_02.jpg) |
| menu/italienisch | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Capri_Italian_Restaurant_-_June_2022_-_Sarah_Stierch_06.jpg) |
| menu/biergarten | Befund | nicht beurteilbar: is_menu ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:DAILY_MENU_-_11;30_TO_3;00_(held_by)_GERMAN_RESTAURANT_%26_BUFFET_(at)_%22137_E._MADISON_ST.,CHICAGO,_IL.%22_(REST;)_(NYPL_Hades-273364-4000008943).jpg) |
| menu/cafe | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Hamilton_RedChurch_Cafe_Menu_Board_(50339443583).jpg) |
| menu/asiatisch | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Chinese-Indian-style_(Chinese-Indonesian-style)_restaurant_menu,_Winschoten_(2012)_28.jpg) |
| menu/weinkarte | übersprungen | Foto nicht ladbar: HTTPError |  |
| menu/imbiss | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Littlewinds_Favorites_Indian_fast_food_menu_at_Mahkato_Wacipi_2023_cropped.jpg) |
| menu/speisekarte-tisch | Befund | nicht beurteilbar: is_menu ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Menu-restaurant-vintage-table_(24243347971).jpg) |
| menu/fruehstueck | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Breakfast_menu_-_Caf%C3%A9_Belchers.jpg) |
| menu/dessert | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Fatto_a_Mano_Pizzeria_dessert_menu_(Oct_2022).jpg) |
| menu/dunkel | Befund | nicht beurteilbar: is_menu ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| menu/verwackelt | Befund | nicht beurteilbar: is_menu ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| menu/buch | übersprungen | Foto nicht ladbar: HTTPError |  |
| menu/rechnung | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Paid_bill_for_coffee.jpg) |
| menu/teller-essen | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| menu/zeitung | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Old_man_reading_newspaper_early_in_the_morning_at_Basantapur-IMG_6800.jpg) |
| menu/stabil | Befund | nicht beurteilbar: is_menu ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| menu/bistro | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Menu_(Bistro)_-_Mange_Tout.jpg) |
| menu/pizzeria | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Fatto_a_Mano_Pizzeria_specials_menu_(Oct_2022).jpg) |
| mold/schimmel-ecke | Befund | nicht beurteilbar: is_wall_issue ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Dura-Europos_archival_photograph,_YUAG_negative_number_dam-151~01_-object-id-11106.jpg) |
| mold/schimmel-bad | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Moldy_Shower_-_Black_Mold_Growth_in_Bathroom_(46195388355).jpg) |
| mold/schimmel-fenster | übersprungen | Foto nicht ladbar: HTTPError |  |
| mold/feuchtefleck | Befund | nicht beurteilbar: is_wall_issue ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:The_Architect_and_engineer_of_California_and_the_Pacific_Coast_(1917)_(14595316267).jpg) |
| mold/wasserfleck | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Structural_ceiling_defect.jpg) |
| mold/salpeter | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:A_water_damaged_public_house_wall_in_Broadstairs_Kent_England.jpg) |
| mold/tapete-feucht | übersprungen | kein freies Foto gefunden |  |
| mold/kondenswasser | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Closeup_detail_of_Moisture_condensation_problems._Condensation_drops_on_window.jpg) |
| mold/russ | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Smoke_damage_and_soot_on_Prothom_Alo_office_walls.jpg) |
| mold/schmutz | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Water_stains_mark_the_outside_of_a_house_with_a_window.jpg) |
| mold/dunkel | Befund | nicht beurteilbar: is_wall_issue ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Dura-Europos_archival_photograph,_YUAG_negative_number_dam-151~01_-object-id-11106.jpg) |
| mold/verwackelt | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Moldy_Shower_-_Black_Mold_Growth_in_Bathroom_(46195388355).jpg) |
| mold/brot-schimmel | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:A_Moldy_Loaf_of_Bread.jpg) |
| mold/graffiti | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Graffiti_Vinnytsia_2022_G1.jpg) |
| mold/marmor | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Blue_Marble_Western_Hemisphere.jpg) |
| mold/hund | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Spelende_hond_van_Engelsen_(2).jpg) |
| mold/stabil | Befund | nicht beurteilbar: is_wall_issue ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Dura-Europos_archival_photograph,_YUAG_negative_number_dam-151~01_-object-id-11106.jpg) |
| mold/keller | übersprungen | Foto nicht ladbar: HTTPError |  |
| mold/schimmel-tapete | übersprungen | kein freies Foto gefunden |  |
| mold/holzmaserung | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Beilstein_-_Schmidhausen_-_Hebelstra%C3%9Fe_-_Holzzaun_-_Augen_(1).jpg) |
>>>>>>> ded6b5b90a0716b60f272a68a1ffa4e9da2da06b
