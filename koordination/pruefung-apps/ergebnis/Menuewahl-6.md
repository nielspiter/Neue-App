# Menüwahl, Lauf 6 (28.12.2026)

App-Zweig `claude/menuewahl-leitbild`: `027d961c180ec89b7869359479aabccb6a39f256`. Prüfzweig `claude/pruef-menuewahl6`: `388c070b8c5221b2a6534e7d5eaf80b62fc9cdd7`.
Kern und Proxy nicht geändert. Auf dem Mac ist dieser Stand noch nicht gebaut.

## Was sich ändert
- **N-1:** Regel umgedreht (`Sources/Wunschwoerter.swift`). Als Wunsch ohne Nachfrage gilt eine Notiz nur, wenn jedes Wort als ganzes Wort in der festen Liste **einer** Sprache steht. Wortteile, Zusammensetzungen, Bildzeichen, Ziffern, Klammern, Fragezeichen, durchgestrichene Buchstaben und abgebrochene Sätze führen zu „erst fragen“. Bildzeichen fragen auch in Notizen ohne Lebensmittel („nur Vorspeisen 🙂“). „Notenvrij“ und „bezmleczne“ sortieren die Zutat jetzt auch aus.
- **N-2:** Nur echte Formen von „vegan“ und „vegetarisch“ zählen, nie ein Wortanfang. Hinter „vegan“ darf nur stehen, was die App als Lebensmittel oder Garart kennt („mit Reis“, nicht „a scelta“). Steht „vegan“ ganz hinten, muss davor sicher ein Gericht stehen. „Veganisierbar“, „sur commande“, „a scelta“ und Ähnliches sind Angebote. „vegan*“ mit Sternchen fragt.
- **N-3:** Die Bestellkarte nennt zuerst die vegane Fassung und fragt dann „Enthält diese Fassung …?“, auch bei Schwangerschaft und Notiz, in acht Sprachen und in derselben Reihenfolge beim Vorlesen.
- **N-4:** „Suitable for vegans“, „für Veganer geeignet“, „vegane Speisen“ zählen wieder, in acht Sprachen. „Für Vegetarier und Veganer“ gilt nur als vegetarisch.
- **N-5:** „Kein Problem mit Milch“, „Fischallergie habe ich nicht“, „queso que no pica“ sortieren nicht mehr aus, fragen aber weiter. Steht ein fremdes Wort daneben, gilt es wie bisher als Allergie.

## Gemessen
Liste 1 stand fest, bevor gebaut wurde. Jede weitere Liste wurde erst nach der Anpassung an die vorige geschrieben; genannt ist jeweils die **erste Messung**.
Danach habe ich die Funde behoben, deshalb stehen heute alle Listen auf 0. Das sagt über neue Wendungen wenig, die ersten Messungen mehr.

| Erste Messung | Vorher (Lauf 5), Liste 1 | Liste 1 | Liste 2 | Liste 3 | Liste 4 | Liste 5 |
|---|---|---|---|---|---|---|
| Heikle Notiz bleibt still | 47 von 78 | **0 von 78** | **0 von 41** | **2 von 22** | **1 von 24** | **0 von 24** |
| Name zu Unrecht „laut Karte vegan“ | 18 von 34 | **0 von 34** | **3 von 24** | **4 von 24** | **3 von 24** | **2 von 24** |
| Legende zu Unrecht „laut Karte vegan“ | 3 von 24 | **0 von 24** | **0 von 12** | – | – | – |

- **Das Ziel 0 ist bei der stillen Notiz in der letzten Liste erreicht, bei den Namen nicht:** Dort lag die letzte erste Messung noch bei 2 von 24 („Hamburguesa pan vegano“, „Pizza ciasto wegańskie“, nur der Teig ist vegan). Die Listen 3 bis 5 suchen gezielt nach Lücken und sind kein Alltagswert.
- Die drei stillen Notizen: „I'd love fish but...“, „Mi piace il latte di riso“, „Lust auf Käse und“.

Unnötige Nachfragen und Aussortieren:

| | Vorher, Liste 1 | Erste Messung | Jetzt |
|---|---|---|---|
| Reiner Wunsch fragt | 13 von 36 | **1 von 36** | 0 |
| Harmlose Notizen aus Lauf 4 fragen | 3 von 36 | 0 von 36 | 0 |
| „Geht gut“-Notiz sortiert aus | 20 von 25 | **0 von 25** | 0 |
| Ähnlich klingende Allergie sortiert nicht aus | 2 von 18 | **2 von 18** | 0 |
| Wirklich veganer Name fragt (Listen 1 und 2) | 1 von 17 | **0 von 17, 1 von 10** | 0 |
| Wirklich vegane Legende fragt (Listen 1 und 2) | 15 von 20 | **1 von 20, 4 von 7** | 1 und 1 |
| Angebot nicht als „vegan möglich“ erkannt (Listen 1 und 2) | 39 von 40 | **2 von 40, 19 von 23** | 2 und 1 |

Ein Angebot mit unbekanntem Wort wird also oft nicht als solches erkannt. Dann heißt es „erst fragen“, oder das Gericht fällt bei Milch oder Fleisch im Namen für Veganer weg.

## Geprüft
- Linux: 103 Tests, 0 Fehler, darin fünf Messläufe nur für mich, also 98 aus dem Repo. 23 Tests, die iOS brauchen, laufen nur auf dem Mac. Langsamster neuer Test rund 5 s.
- Elf Rückbauten der neuen Regeln: Jeder lässt einen Test scheitern. Zwei waren zuerst nicht abgedeckt, dafür kamen Prüfungen dazu.
- Schreibprüfung und Übersetzungen OK. Die Ansicht der Bestellkarte ist nicht übersetzt und nicht im Bild angesehen. Keine alte Prüfung entfernt oder abgeschwächt.

## Selbst entschieden
- Gemischte Sprachen in einem Wunsch fragen („Ich mag shrimp“).
- Zwei Lebensmittel direkt nebeneinander fragen („latte di riso“, „nut milk“), weil das oft ein Ersatz ist. Auch „chicken soup“ fragt dadurch.
- Bei veganer Fassung und Allergie ersetzt der feste, übersetzte Satz den der KI. Nennt der KI-Satz mehr, bleibt er und steht zuletzt. Spricht die App die Sprache des Lokals nicht, bleibt der KI-Satz ebenfalls, hinter der Bitte um die Fassung.

## Offen
- „Veganes Gulasch mit Semmelknödeln“ fällt weiter weg (war nicht beauftragt).
- Fragt noch unnötig: „rein pflanzlich / vegan“, „vegan / végétalien“, „Curry de pois chiches végan“ (neu), „Ich hätte gern Käse“.
- Teilangaben im Namen bleiben die schwächste Stelle, siehe Messung.

## Läufe
- Bau und Tests: 52270174371. Voller Fotosatz: 52270175752. Beide nicht abgewartet.
- 52263970737 und 52263969046 abgebrochen; ihr App-Bau stand noch in der Warteschlange.
- 52258647057 nicht angefasst.
