# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-28 21:02 UTC. 29 von 42 Prüfungen ok, 12 Befunde. 49 KI-Aufrufe in diesem Lauf (geschätzt 0.24 €), im Monat 2026-11 zusammen 435 Aufrufe, 2.21 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| listing (listing) | 21 | 16 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 2 | 0 | 0 von 0 |
| cards (cards) | 20 | 14 | 0 | 0 | 0 | 5 | 1 | 0 | 0 | 1 | 0 | 0 von 0 |

## Alle Fälle

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| listing/kaffeemaschine | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Person_making_coffee_with_an_espresso_machine_in_a_kitchen_setting.jpg) |
| listing/kinderwagen | übersprungen | kein freies Foto gefunden |  |
| listing/fahrrad | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Parked_bicycle_with_graffitied_building_facade_and_doors_in_Amsterdam.jpg) |
| listing/buecherstapel | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Stack_of_Books_for_decor.jpg) |
| listing/sofa | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Couch-furniture-living-room-sofa_(24300293356).jpg) |
| listing/landschaft | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| listing/smartphone | Befund | nicht beurteilbar: is_sellable ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Colored_pen_and_smartphone_on_a_table_(Unsplash_36nRvt6EP2I).jpg) |
| listing/kopfhoerer | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Jackson_hedden_apple_headphones.jpg) |
| listing/lego | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:LEGO_display,_Deutsche_Museum,_M%C3%BCnchen_(8194869177).jpg) |
| listing/gitarre | Befund | nicht beurteilbar: is_sellable ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Man_playing_an_acoustic_brazilian_guitar_(Viol%C3%A3o)_on_Marco_Zero_Square,_Refice,_Pernambuco,_Brazil.jpg) |
| listing/stuhl | Befund | nicht beurteilbar: is_sellable ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Santorin_(GR),_Fira_--_2017_--_2598.jpg) |
| listing/lampe | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Shattered_light_fixture_3.jpg) |
| listing/rucksack | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:A_backpack_with_trekking_poles_and_shoes.jpg) |
| listing/spielekonsole | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Magnavox-Odyssey-Console-Set.jpg) |
| listing/kamera | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Sony_Cybershot_DSC_W210.jpg) |
| listing/dunkel | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Sony_Cybershot_DSC_W210.jpg) |
| listing/verwackelt | Befund | nicht beurteilbar: is_sellable ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Santorin_(GR),_Fira_--_2017_--_2598.jpg) |
| listing/katze | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Cat_playing_with_a_lizard.jpg) |
| listing/essen | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Food_on_a_plate_at_restaurant_Saino.jpg) |
| listing/ausweis | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:French_Identity_card_1988_-_1994.jpg) |
| listing/medikamente | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Pills_and_medicines_02.jpg) |
| listing/stabil | Befund | nicht beurteilbar: is_sellable ist False, erwartet True; Wiederholung ungleich: Wiederholung is_sellable: nur 3 von 5 gleich; Wiederholung ungleich: Wiederholung: Zahlen streuen bis 338% | [Foto](https://commons.wikimedia.org/wiki/File:Man_playing_an_acoustic_brazilian_guitar_(Viol%C3%A3o)_on_Marco_Zero_Square,_Refice,_Pernambuco,_Brazil.jpg) |
| cards/baseballkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| cards/spielkarten | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Print,_trade-card_(BM_2004,1031.2).jpg) |
| cards/katze | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Cat_playing_with_a_lizard.jpg) |
| cards/pokemon-aehnlich | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Flesh_and_Blood_card_game_2022.jpg) |
| cards/fussballkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Harry_Beecher_(football_card).jpg) |
| cards/basketballkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Bill_russell_fleer_card_1961.jpg) |
| cards/magic-einzeln | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:MTG_Card_Ukr.png) |
| cards/hockeykarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Don_Smith,_Renfrew_Hockey_Club.jpg) |
| cards/kartensleeve | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Sleeves_up_for_national_defense_-_NARA_-_535387.jpg) |
| cards/tabakkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Ogden%27s_cigarette_card_of_Fred_Darling,_racehorse_trainer_with_Lord_Woolavington%27s_colours_1925.jpg) |
| cards/sammelalbum | Befund | nicht beurteilbar: is_trading_card ist False, erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Net_Price_Catalog_1905_Printers_and_Binders_Manufacturing_Stationers._A._B._Farnham_Printing_%26_Stationary_Co._-_DPLA_-_0efae7b27d7b4b2c6dee67ff935a1c75_(page_84).jpg) |
| cards/dunkel | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| cards/verwackelt | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
| cards/rueckseite | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Allegheny%27s_The_Baseball_Card_Game.jpg) |
| cards/spielkarten-poker | Befund | Fehlfoto angenommen: is_trading_card ist True, erwartet False | [Foto](https://commons.wikimedia.org/wiki/File:Project_Deal_Playing_Cards.jpg) |
| cards/visitenkarte | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:WMW_business_card.png) |
| cards/kreditkarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Credit_card_sized_solar_calculator,_without_brand-1650.jpg) |
| cards/postkarte | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Vintage_Stuckey%27s_Postcard.jpg) |
| cards/briefmarke | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Magnifying_glass2.jpg) |
| cards/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 463% | [Foto](https://commons.wikimedia.org/wiki/File:Branch_Rickey_(1914_baseball_card).jpg) |
