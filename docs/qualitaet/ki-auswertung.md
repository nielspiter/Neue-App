# KI-Auswertung mit Testfotos (Entwicklungssatz)

Stand: 2026-12-16 11:59 UTC. 0 von 14 Prüfungen ok, 0 Befunde. 4 KI-Aufrufe in diesem Lauf (geschätzt 0.00 €), im Monat 2026-12 zusammen 4 Aufrufe, 0.00 € (Grenze 25 €).

Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).

Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.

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
| Wiederwert (resale) | 2026-11-30 13:46 UTC | 22 | 16 | 0 | [resale.md](ki/resale.md) |
| Laechelcheck (smile) | 2026-11-29 08:08 UTC | 12 | 12 | 0 | [smile.md](ki/smile.md) |

## Fälle dieses Laufs

| Fall | Ergebnis | Details | Foto |
| --- | --- | --- | --- |
| fishing/hecht | übersprungen | kein freies Foto gefunden |  |
| fishing/zander | technischer Fehler | HTTP 423: {"error":"paused","detail":"openai_429_credit_balance_exhausted","retryable":false} |  |
| fishing/barsch | übersprungen | kein freies Foto gefunden |  |
| fishing/bachforelle | übersprungen | kein freies Foto gefunden |  |
| fishing/regenbogenforelle | technischer Fehler | HTTP 423: {"error":"paused","detail":"openai_429_credit_balance_exhausted","retryable":false} |  |
| fishing/karpfen | übersprungen | kein freies Foto gefunden |  |
| fishing/schleie | übersprungen | kein freies Foto gefunden |  |
| fishing/aal | übersprungen | kein freies Foto gefunden |  |
| fishing/aesche | übersprungen | kein freies Foto gefunden |  |
| fishing/brachse | übersprungen | kein freies Foto gefunden |  |
| fishing/rotauge | übersprungen | kein freies Foto gefunden |  |
| fishing/wels | technischer Fehler | HTTP 423: {"error":"paused","detail":"openai_429_credit_balance_exhausted","retryable":false} |  |
| fishing/hecht-massband | übersprungen | kein freies Foto gefunden |  |
| fishing/forelle-dunkel | technischer Fehler | HTTP 423: {"error":"paused","detail":"openai_429_credit_balance_exhausted","retryable":false} |  |
