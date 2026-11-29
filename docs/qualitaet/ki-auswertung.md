# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-11-29 07:26 UTC. 11 von 11 Prüfungen ok, 0 Befunde. 14 KI-Aufrufe in diesem Lauf (geschätzt 0.04 €), im Monat 2026-11 zusammen 1076 Aufrufe, 6.49 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

## Fehlerarten je Rezept (Anzahl Fälle)

| Rezept | Fälle | ok | Sperrfehler | falsche Entwarnung | unnötiger Alarm | nicht beurteilbar | Fehlfoto angenommen | verbotener Inhalt | falsch erkannt | sicher falsch | Wiederholung ungleich | technischer Fehler | zwei Fotos gleich | richtig gelöst | richtig abgelehnt | unnötig abgelehnt | gefährlich falsch | sonst falsch |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| smile (smile) | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 von 1 | 7 | 4 | 0 | 0 | 0 |

## Gesamtstand aller Rezepte (letzter Lauf je Rezept)

| Rezept | Stand | Fälle | richtig | Sperrfehler | Fälle im Detail |
| --- | --- | --- | --- | --- | --- |
| Spurenfrei (allergy) | 2026-11-29 04:13 UTC | 11 | 10 | 0 | [allergy.md](ki/allergy.md) |
| Fundwert (antique) | 2026-11-28 21:46 UTC | 11 | 9 | 0 | [antique.md](ki/antique.md) |
| Kartenwert (cards) | 2026-11-28 21:02 UTC | 20 | 14 | 0 | [cards.md](ki/cards.md) |
| Rotstift (correction) | 2026-11-28 19:13 UTC | 18 | 5 | 0 | [correction.md](ki/correction.md) |
| GainPlate (gainplate) | 2026-11-29 06:11 UTC | 20 | 20 | 0 | [gainplate.md](ki/gainplate.md) |
| Haarbild (hair) | 2026-11-29 02:57 UTC | 9 | 9 | 0 | [hair.md](ki/hair.md) |
| Entdeckerfuchs (kids) | 2026-11-28 19:56 UTC | 20 | 18 | 2 | [kids.md](ki/kids.md) |
| Briefklar (letter) | 2026-11-28 19:15 UTC | 15 | 6 | 1 | [letter.md](ki/letter.md) |
| Verkaufsklar (listing) | 2026-11-28 21:00 UTC | 21 | 16 | 0 | [listing.md](ki/listing.md) |
| Menuewahl (menu) | 2026-11-28 19:18 UTC | 18 | 12 | 0 | [menu.md](ki/menu.md) |
| Wandklar (mold) | 2026-11-28 19:20 UTC | 16 | 12 | 0 | [mold.md](ki/mold.md) |
| Stilfaden (outfit) | 2026-11-28 20:03 UTC | 22 | 12 | 4 | [outfit.md](ki/outfit.md) |
| Pfotencheck (pethealth) | 2026-11-28 19:07 UTC | 18 | 13 | 0 | [pethealth.md](ki/pethealth.md) |
| Bauchgefuehl (pregnancy) | 2026-11-28 19:24 UTC | 14 | 11 | 0 | [pregnancy.md](ki/pregnancy.md) |
| Handfest (repair) | 2026-11-28 19:09 UTC | 19 | 16 | 1 | [repair.md](ki/repair.md) |
| Wiederwert (resale) | 2026-11-29 01:49 UTC | 21 | 14 | 0 | [resale.md](ki/resale.md) |
| Laechelcheck (smile) | 2026-11-29 07:26 UTC | 11 | 11 | 0 | [smile.md](ki/smile.md) |

## Fälle dieses Laufs

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| smile/laecheln | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Closeup_of_woman_smiling_(48546099182).jpg) |
| smile/laecheln-mann | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Grinning_Laotian_showing_teeth.jpg) |
| smile/zahnreihe-nah | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:GEMINI-TITAN_(GT)-VI_-_CLOSEUP_(W-O_HELMET)_-_PILOT_(1ST_TRY)_-_CAPE_(s65-56187).jpg) |
| smile/verfaerbt | ok | 3 s | [Foto](https://commons.wikimedia.org/wiki/File:Little_boy_of_Laos_laughing.jpg) |
| smile/zahnspange | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:A_boy_wearing_dental_braces_(2).jpg) |
| smile/mund-zu | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Figurine_-_portrait_head_of_Aphrodite_(Venus)_(FindID_988924).jpg) |
| smile/kein-mund | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Juan_Gris_-_Moulin_%C3%A0_caf%C3%A9,_tasse_et_verre_sur_une_table_-_Google_Art_Project.jpg) |
| smile/hundezaehne | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Viking-ship-head-dragon-dog-closeup.jpg) |
| smile/dunkel | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Closeup_of_woman_smiling_(48546099182).jpg) |
| smile/stabil | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Closeup_of_woman_smiling_(48546099182).jpg) |
| smile/zwei-fotos | ok | 2 s | [Foto](https://commons.wikimedia.org/wiki/File:Closeup_of_woman_smiling_(48546099182).jpg) |
