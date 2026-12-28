# Menüwahl, Lauf 5 (28.12.2026)

App-Zweig `claude/menuewahl-leitbild`: `5684c0323e3f7aee384ba1af6322a51ff67d478d`. Prüfzweig `claude/pruef-menuewahl5`: `0303135f9a318702657b5b769cd6dce238dc5e63`.
Kein Kern geändert. Auf dem Mac ist dieser Stand noch nicht gebaut.

## Was sich ändert
- **L-2-Rest:** Eine Legende zählt nur, wenn sie allein „vegan“ oder „vegetarisch“ sagt. Im Namen zählt das Wort nur ganz vorn oder ganz hinten und nie mit Angebotswort (erhältlich, Variante, Version, make it, ask for, verkrijgbaar, wersja …) oder Aufpreis („+2“). „Hamburguesa vegana de lentejas“ zählt weiter.
- **K-3:** Bietet die Karte es vegan an, bleibt das Gericht in der Auswahl, auch wenn der KI-Dienst Milch oder „passt nicht“ meldet. Es heißt „laut Karte vegan möglich, bestell es so“, auch in „Alle Gerichte“. Die Bestellkarte bittet in der Sprache des Lokals um diese Fassung. Neue Texte in acht Sprachen.
- Für Allergien zählt das Angebot nie: „Käsespätzle vegan erhältlich“ fliegt bei Milchallergie weiter heraus. „Vegetarisch möglich“ reicht nicht für vegan.
- **K-2:** Erkannte Allergie in der Notiz sortiert aus, auch wenn der KI-Dienst nichts meldet („bringt mich um“, „Finger weg“, „Lebensgefahr“, „Durchfall“, „Notaufnahme“, „keine Luft“, „kribbeln“, „jeuk“, „comichão“ und Ähnliches in acht Sprachen).
- **K-1:** „Heute Lust auf Fisch“ fragt nicht mehr, wenn in der Notiz nur feste Wunschwörter, kleine Füllwörter und Lebensmittel stehen. Ein fremdes Wort, eine Verneinung oder eine Meldung des KI-Dienstes, und es wird gefragt.

## Gemessen
Liste 1 (vor dem Bau geschrieben) mit der alten Regel. Nach ihr wurden die Wortlisten gebaut, deshalb sagt ihr Ergebnis danach wenig.
Liste 2 wurde nach dem Bau geschrieben und erst dann gemessen; ihre erste Messung ist die ehrliche Zahl. Danach wurden Wörter ergänzt, auch diese Zahl ist also angepasst.

| | Alte Regel, Liste 1 | Neue Regel, Liste 2, **erste Messung** | Liste 2 jetzt |
|---|---|---|---|
| Name zu Unrecht „laut Karte vegan“ | 10 von 42 | **0 von 36** | 0 |
| Legende zu Unrecht „laut Karte vegan“ | 4 von 26 | **0 von 21** | 0 |
| Wirklich vegan, trotzdem gefragt (Namen / Legenden) | 1 von 18 / 0 von 11 | **0 von 10 / 1 von 8** | 0 / 0 |
| Angebot nicht als „vegan möglich“ erkannt (Namen / Legenden) | gab es nicht | **9 von 22 / 3 von 13** | 1 / 0 |
| Allergienotiz ohne Nachfrage | 0 von 32 | **0 von 26** | 0 |
| Allergienotiz fragt nur, sortiert nicht aus | 29 von 32 | **8 von 26** | 1 |
| Wunsch fragt unnötig | 23 von 23 | **2 von 19** | 2 |

Bei neuen Wendungen ist also weiter damit zu rechnen, dass ein Teil nur fragt oder ein veganes Angebot übersehen wird. Falsch beruhigt wurde in Liste 2 nie.

## Geprüft
- Linux: 96 Tests, 0 Fehler, darin zwei Messläufe nur für mich und nicht im Repo; also 94 aus dem Repo. 23 Tests, die iOS brauchen, laufen nur auf dem Mac. Langsamster neuer Test 1,2 s.
- Acht Rückbauten der neuen Regeln: Jeder lässt einen Test scheitern.
- Proxy 173 von 173, Typprüfung ohne Fehler, Übersetzungen OK. Die Ansichten sind nur auf Schreibweise geprüft, nicht übersetzt.

## Selbst entschieden
- Das eigene Rezept `proxy/src/recipes/menu.ts` sagt dem KI-Dienst jetzt, dass ein auf der Karte angebotenes veganes Gericht vorgeschlagen werden darf, nie bei Allergien. Wirkt erst, wenn der Proxy neu veröffentlicht ist; nicht mit dem echten Dienst ausprobiert.
- Anrede „bestell es so“ (du), wie in der ganzen App.
- Hat jemand zusätzlich „Mag ich nicht“-Einträge, bleibt ein vom KI-Dienst als „passt nicht“ gemeldetes Gericht draußen: Der Dienst sagt nicht, woran es lag.

## Offen
- Fragt noch unnötig oder fällt weg: „Mac and cheese vegan on request“, „Caesar salad, vegan if you like“, „Crema de calabaza vegana“, „Ich hätte gern Käse“, „Envie de fruits de mer“. „Ich liebe Nüsse, sie mich leider nicht“ fragt, sortiert aber nicht aus.
- Kern (nur gemeldet): Zwischenspeicher auch beim Zurückkehren aus dem Hintergrund aufräumen, wie in der Nachprüfung erwähnt.

## Läufe
- Bau und Tests: 52263970737. Voller Fotosatz: 52263969046. Beide laufen noch.
- Fotolauf 52258662898 (Lauf 4) abgebrochen; sein App-Bau stand noch in der Warteschlange.
- 52258647057 (Kern-Tests für alle Apps) nicht angefasst.
