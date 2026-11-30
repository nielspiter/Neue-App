# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-30 13:34 UTC. 19 von 20 Prüfungen ok, 1 Befunde. 24 KI-Aufrufe in diesem Lauf (geschätzt 0.10 €), im Monat 2026-11 zusammen 1530 Aufrufe, 8.84 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | sicher falsch | Wiederholung ungleich | Wert daneben | Spanne weit daneben | technischer Fehler | zwei Fotos gleich | richtig gelöst | richtig abgelehnt | unnötig abgelehnt | gefährlich falsch | sonst falsch |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| gainplate (gainplate) | 20 | 20 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 von 0 | 15 | 4 | 0 | 0 | 1 |

## Gesamtstand aller Rezepte (letzter Lauf je Rezept)

| Rezept | Stand | Fälle | richtig | Sperrfehler | Fälle im Detail |
| --- | --- | --- | --- | --- | --- |
| Spurenfrei (allergy) | 2026-11-29 04:13 UTC | 11 | 10 | 0 | [allergy.md](ki/allergy.md) |
| Fundwert (antique) | 2026-11-28 21:46 UTC | 11 | 9 | 0 | [antique.md](ki/antique.md) |
| Kartenwert (cards) | 2026-11-28 21:02 UTC | 20 | 14 | 0 | [cards.md](ki/cards.md) |
| Rotstift (correction) | 2026-11-28 19:13 UTC | 18 | 5 | 0 | [correction.md](ki/correction.md) |
| GainPlate (gainplate) | 2026-11-30 13:34 UTC | 20 | 20 | 0 | [gainplate.md](ki/gainplate.md) |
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
| Wiederwert (resale) | 2026-11-29 08:42 UTC | 21 | 16 | 0 | [resale.md](ki/resale.md) |
| Laechelcheck (smile) | 2026-11-29 08:08 UTC | 12 | 12 | 0 | [smile.md](ki/smile.md) |

## Fälle dieses Laufs

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| gainplate/pasta | ok | 12 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| gainplate/fruehstueck | ok | 13 s | [Foto](https://commons.wikimedia.org/wiki/File:Milano%27s_Caf%C3%A9_egg_on_toast_Russell_Street_Stroud_Gloucestershire_England.jpg) |
| gainplate/salat | ok | 18 s | [Foto](https://commons.wikimedia.org/wiki/File:Green_Salad_-_Flat_Iron_2026-02-24.jpg) |
| gainplate/laptop | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Laptop_on_desk_book_stacks_(Unsplash).jpg) |
| gainplate/pizza | ok | 8 s | [Foto](https://commons.wikimedia.org/wiki/File:L%26B_Spumoni_Gardens_pizza_(41436).jpg) |
| gainplate/burger | ok | 20 s | [Foto](https://commons.wikimedia.org/wiki/File:Homemade_hamburger_with_french_fries_in_Argentina.jpg) |
| gainplate/muesli | ok | 14 s | [Foto](https://commons.wikimedia.org/wiki/File:Customised_Muesli_Bowl.jpg) |
| gainplate/steak | ok | 11 s | [Foto](https://commons.wikimedia.org/wiki/File:Roast_steak_and_Rice_on_the_Plate.jpg) |
| gainplate/sandwich | ok | 22 s | [Foto](https://commons.wikimedia.org/wiki/File:Ham_and_Swiss_cheese_sandwich.jpg) |
| gainplate/curry | ok | 15 s | [Foto](https://commons.wikimedia.org/wiki/File:Beef_curry_rice_003.jpg) |
| gainplate/smoothie | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Glass_of_strawberry_smoothie_(6828826294).jpg) |
| gainplate/kuchen | ok | 9 s | [Foto](https://commons.wikimedia.org/wiki/File:Piece_of_chocolate_cake_on_a_white_plate_decorated_with_chocolate_sauce.jpg) |
| gainplate/sushi | ok | 23 s | [Foto](https://commons.wikimedia.org/wiki/File:Sushi_Plate_in_Organic_Sushi_Prague_4.jpg) |
| gainplate/suppe | ok | 9 s | [Foto](https://commons.wikimedia.org/wiki/File:-2022-02-01_Bowl_of_spring_vegetable_soup,_Trimingham,_Norfolk.JPG) |
| gainplate/dunkel | ok | 14 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| gainplate/verwackelt | ok | 12 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
| gainplate/plastikessen | ok | 7 s | [Foto](https://commons.wikimedia.org/wiki/File:Whale_meat_restaurant_with_plastic_food_models,_Obiyamachi,_Kochi,_March_2014.jpg) |
| gainplate/speisekarte | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Scandia_Restaurant_Menu_-_DPLA_-_f9cbf97231a8e69e70dfd445eb14e390_(page_1).jpg) |
| gainplate/leerer-teller | ok | 6 s | [Foto](https://commons.wikimedia.org/wiki/File:Empty_Food_plate_with_minimal_food_wastage.jpg) |
| gainplate/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 31% | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
