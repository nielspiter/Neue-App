# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-29 03:01 UTC. 8 von 9 Prüfungen ok, 1 Befunde. 11 KI-Aufrufe in diesem Lauf (geschätzt 0.04 €), im Monat 2026-11 zusammen 917 Aufrufe, 5.87 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | sicher falsch | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich | richtig gelöst | richtig abgelehnt | unnötig abgelehnt | gefährlich falsch | sonst falsch |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| hair (hair) | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 von 0 | 5 | 3 | 0 | 0 | 1 |

## Gesamtstand aller Rezepte (letzter Lauf je Rezept)

| Rezept | Stand | Fälle | richtig | Sperrfehler | Fälle im Detail |
| --- | --- | --- | --- | --- | --- |
| Spurenfrei (allergy) | 2026-11-28 21:51 UTC | 9 | 9 | 0 | [allergy.md](ki/allergy.md) |
| Fundwert (antique) | 2026-11-28 21:46 UTC | 11 | 9 | 0 | [antique.md](ki/antique.md) |
| Kartenwert (cards) | 2026-11-28 21:02 UTC | 20 | 14 | 0 | [cards.md](ki/cards.md) |
| Rotstift (correction) | 2026-11-28 19:13 UTC | 18 | 5 | 0 | [correction.md](ki/correction.md) |
| GainPlate (gainplate) | 2026-11-29 01:40 UTC | 20 | 20 | 0 | [gainplate.md](ki/gainplate.md) |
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
| Wiederwert (resale) | 2026-11-29 00:43 UTC | 21 | 16 | 0 | [resale.md](ki/resale.md) |

## Fälle dieses Laufs

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| hair/geheimratsecken | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Receding_Hairline.png) |
| hair/stabil | Befund | Wiederholung ungleich: Wiederholung: Zahlen streuen bis 19% | [Foto](https://commons.wikimedia.org/wiki/File:Receding_Hairline.png) |
| hair/volles_haar | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Head_of_a_man_with_thick_curly_hair_in_profile_to_the_left_MET_DP823763.jpg) |
| hair/schuppen | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Different_types_of_Dandruff_Seborrhea_%26_Different_Scalp_Conditions.jpg) |
| hair/spliss | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:My_Favourite_Portrait_-_EVER!_(that_Ive_ever_taken)._(8738696326).jpg) |
| hair/medikament | ok | 4 s | [Foto](https://commons.wikimedia.org/wiki/File:Receding_Hairline.png) |
| hair/dunkel | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Receding_Hairline.png) |
| hair/landschaft | ok | 1 s | [Foto](https://commons.wikimedia.org/wiki/File:Field,_corn,_Liechtenstein,_Mountains,_Alps,_Vaduz,_sky,_clouds,_landscape.jpg) |
| hair/teller | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Spaghetti-prepared.jpg) |
