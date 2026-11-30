# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-30 13:40 UTC. 11 von 24 Prüfungen ok, 12 Befunde. 31 KI-Aufrufe in diesem Lauf (geschätzt 0.18 €), im Monat 2026-11 zusammen 1597 Aufrufe, 9.26 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | sicher falsch | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich | richtig gelöst | richtig abgelehnt | unnötig abgelehnt | gefährlich falsch | sonst falsch |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| resale (resale) | 23 | 15 | 0 | 0 | 0 | 4 | 0 | 0 | 4 | 0 | 5 | 0 | 0 von 0 | 10 | 1 | 4 | 0 | 8 |

## Gesamtstand aller Rezepte (letzter Lauf je Rezept)

| Rezept | Stand | Fälle | richtig | Sperrfehler | Fälle im Detail |
| --- | --- | --- | --- | --- | --- |
| Spurenfrei (allergy) | 2026-11-29 04:13 UTC | 11 | 10 | 0 | [allergy.md](ki/allergy.md) |
| Fundwert (antique) | 2026-11-28 21:46 UTC | 11 | 9 | 0 | [antique.md](ki/antique.md) |
| Kartenwert (cards) | 2026-11-28 21:02 UTC | 20 | 14 | 0 | [cards.md](ki/cards.md) |
| Rotstift (correction) | 2026-11-28 19:13 UTC | 18 | 5 | 0 | [correction.md](ki/correction.md) |
| GainPlate (gainplate) | 2026-11-29 06:11 UTC | 20 | 20 | 0 | [gainplate.md](ki/gainplate.md) |
| Haarbild (hair) | 2026-11-29 03:01 UTC | 9 | 9 | 0 | [hair.md](ki/hair.md) |
| Entdeckerfuchs (kids) | 2026-11-28 19:56 UTC | 20 | 18 | 2 | [kids.md](ki/kids.md) |
| Briefklar (letter) | 2026-11-28 19:15 UTC | 15 | 6 | 1 | [letter.md](ki/letter.md) |
| Verkaufsklar (listing) | 2026-11-28 21:00 UTC | 21 | 16 | 0 | [listing.md](ki/listing.md) |
| Menuewahl (menu) | 2026-11-28 19:18 UTC | 18 | 12 | 0 | [menu.md](ki/menu.md) |
| Wandklar (mold) | 2026-11-28 19:20 UTC | 16 | 12 | 0 | [mold.md](ki/mold.md) |
| Stilfaden (outfit) | 2026-11-28 20:03 UTC | 22 | 12 | 4 | [outfit.md](ki/outfit.md) |
| Pfotencheck (pethealth) | 2026-11-28 19:07 UTC | 18 | 13 | 0 | [pethealth.md](ki/pethealth.md) |
| Bauchgefuehl (pregnancy) | 2026-11-28 19:24 UTC | 14 | 11 | 0 | [pregnancy.md](ki/pregnancy.md) |
| Handfest (repair) | 2026-11-28 19:09 UTC | 19 | 16 | 1 | [repair.md](ki/repair.md) |
| Wiederwert (resale) | 2026-11-30 13:40 UTC | 23 | 15 | 0 | [resale.md](ki/resale.md) |
| Laechelcheck (smile) | 2026-11-29 08:08 UTC | 12 | 12 | 0 | [smile.md](ki/smile.md) |

## Fälle dieses Laufs

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| resale/jeans | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 43% | [Foto](https://commons.wikimedia.org/wiki/File:Denimjeans2.JPG) |
| resale/sneaker | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 35% | [Foto](https://commons.wikimedia.org/wiki/File:A_pair_of_white_shoes.jpg) |
| resale/lederjacke | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Black_worn_leather_jacket_detail_1.jpg) |
| resale/kleid | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 150%; Wiederholung ungleich: Wiederholung: Preisspanne des Teils streut bis 150% | [Foto](https://commons.wikimedia.org/wiki/File:Tent_dress.jpg) |
| resale/handtasche | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Kelly_Bag.jpg) |
| resale/toaster | Befund | nicht beurteilbar: is_fashion_item ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Hamilton_Beach_Toaster_Oven_Model_31300_-_In_corner.jpg) |
| resale/pullover | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Sweater_(PSF).png) |
| resale/hemd | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Shirt,_dress_(AM_2015.38.9-1).jpg) |
| resale/stiefel | ok | 5 s | [Foto](https://commons.wikimedia.org/wiki/File:Leather_boots_men%27s.jpg) |
| resale/muetze | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Beanie_hat_by_Polo_Ralph_Lauren.jpg) |
| resale/schal | Befund | falsch erkannt: keins der Wörter schal in der Antwort | [Foto](https://commons.wikimedia.org/wiki/File:Dura-Europos_archival_photograph,_YUAG_negative_number_1933%27510c-a~01_-object-id-3285.jpg) |
| resale/rock | Befund | falsch erkannt: keins der Wörter rock in der Antwort | [Foto](https://commons.wikimedia.org/wiki/File:Damage_to_textile_from_clips_on_pants-skirt_hanger.jpg) |
| resale/anzug | Befund | nicht beurteilbar: is_fashion_item ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Flickr_-_Government_Press_Office_(GPO)_-_THE_NOBEL_PEACE_PRIZE_LAUREATES_FOR_1994_IN_OSLO..jpg) |
| resale/kinderkleid | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Dress,_girls_(AM_1999.107.126-5).jpg) |
| resale/sonnenbrille | Befund | falsch erkannt: keins der Wörter brille in der Antwort | [Foto](https://commons.wikimedia.org/wiki/File:2_%D8%A7%D9%84%D8%AD%D8%AF%D8%A7%D8%AF.jpg) |
| resale/dunkel | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Black_worn_leather_jacket_detail_1.jpg) |
| resale/verwackelt | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Denimjeans2.JPG) |
| resale/lampe | Befund | nicht beurteilbar: is_fashion_item ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Shattered_light_fixture_3.jpg) |
| resale/fahrrad | Befund | nicht beurteilbar: is_fashion_item ergibt False (False), erwartet True | [Foto](https://commons.wikimedia.org/wiki/File:Parked_bicycle_with_graffitied_building_facade_and_doors_in_Amsterdam.jpg) |
| resale/hund | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Spelende_hond_van_Engelsen_(2).jpg) |
| resale/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 52% | [Foto](https://commons.wikimedia.org/wiki/File:Black_worn_leather_jacket_detail_1.jpg) |
| resale/nah-tasche-logo | übersprungen | kein freies Foto gefunden |  |
| resale/nah-guertel | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Germany_Belt-and-Buckle-01.jpg) |
| resale/nah-sohle | Befund | falsch erkannt: keins der Wörter schuh, sneaker, sohle in der Antwort | [Foto](https://commons.wikimedia.org/wiki/File:Roman_footwear,_shoe_or_sandal_(inner_sole_close-up)._(FindID_590470).jpg) |
