# Rasenrat, Runde 2: N1 bis N8 (28.12.2026)

**Stand:** Zweig `claude/rasenrat-leitbild`, `c607bfee4ac071ec10fd1ce5dc38fc2ccfabe46a`. Darin übernommen: 41a6a9c07 (Textprüfung) und c9bbd5ca4 (Niederländisch und Polnisch im Vermittler).
**Prüfzweig:** `claude/pruef-rasenrat2`, `45c18a423245f57959462563ec84e4f30a0fbe9f`. Prüflauf 52219786650, voller Fotosatz 52219785735. Beide laufen, Ergebnis nicht abgewartet.
**Alte Läufe:** 52215308260 und 52215317885 abgebrochen (der App-Bau stand noch in der Warteschlange).

## Geändert, mit Test (`Tests/SicherheitTests.swift`)
| Punkt | Änderung | Test |
|---|---|---|
| N1 | `StepNotes` und `LawnBook.notes`: eine Regel für Ergebnis, Anleitung, Startseite, Monatsliste, Mitteilung und geteilten Plan. Beim Ausstechen immer „Handschuhe tragen, Kinder und Tiere fernhalten“, mit Namen, wenn die Pflanze giftig, vielleicht giftig oder nicht sicher bestimmt ist. Im Ergebnis auch ohne Rat zum Ausstechen. | `testEveryPoisonousPlantWarnsAtEveryPlace` (alle Gattungen und Namen der Liste), `testUnsureOrUnknownPlantWarnsToo` |
| N5 | `PlantWords`: Kein als solcher erkannter Satz der KI zu Gift, Essbarkeit, Kindern oder Tieren wird gezeigt. Entwarnungen fallen weg, Warnungen heben `toxic` an, im Zweifel gilt Warnung. Namen werden mitgeprüft. Rezept `lawn`: Gift nur noch im Feld `toxic`. | rund 100 Sätze in acht Sprachen mit Verneinungen, Namen, Rasen-Sätze (Hundeurin) und Beispiele bleiben; Test im Vermittler |
| N2 | Alles aus zwölf Monaten zählt (Haken, Tagebuch, Antwort „frisch gedüngt“), je Düngung mindestens 5 g N. Die Menge einer abgehakten Gabe wird gespeichert und nicht mehr rückwirkend gekürzt. | Schatten mit zwei Einträgen: keine Gabe im Herbst; Jahreswechsel; 10.000 Zufallsfälle mit wirklich Gegebenem |
| N3 | „Mit 28 % gerechnet“ und der Satz zu Kindern und Tieren an jeder Menge (Start, Monatsliste, „Ich“, Ergebnis, geteilter Plan). In der Mitteilung ohne Menge nur der Satz zu Kindern und Tieren. | `testFeedAmountsNameAssumptionAndPetsEverywhere` |
| N4 | „Steht auf der Packung mehr, erst den Gehalt einstellen.“ an jeder Menge mit angenommenem Gehalt. | derselbe |
| N6 | Pilze immer mit festem Titel, Artnamen fallen weg. Rasenkrankheiten lösen den Hinweis zu Pilzen nicht mehr aus. | `testMushroomsHaveNoNameAndDiseaseNoMushroomWarning` |
| N7 | Liste neu: je Gattung Namen in acht Sprachen, dazu Mohn und Giftefeu; Bindestriche wie Leerzeichen. | `testPlantNamesWithAndWithoutHyphens`, `testCommonLawnPlantsAreNotCalledPoisonous` |
| N8 | Italienisch „Non mangiarla mai …“. | `testNeverEatSaysNever` |

Neue Bilder: `gift-…` (12) und `duenger-…` (2).

## Was geprüft ist
- Auf Linux: 74 Tests der Rechen- und Textlogik ohne Fehler; 200.000 Zufallsfälle ohne Verstoß (vor den letzten kleinen Änderungen an der Satzerkennung). Vermittler: 7 von 7 Tests (Rasen und Sprachen). Textprüfung OK.
- **Nicht geprüft:** Die Ansichten sind noch nie übersetzt worden, das macht erst der Prüflauf. Der N1-Test liest den gemeinsamen Text; ob er auf den Seiten steht, zeigen nur die Bilder. Tests, die alle Sprachdateien brauchen (auch N8), laufen ebenfalls erst dort.

## Entscheidungen
- Jede Düngung zählt mindestens 5 g N. Im Schatten (Grenze 10 g) fällt die dritte Gabe deshalb nach zwei gemachten weg. Vorsichtige eigene Festlegung ohne Quelle.
- Ein versäumtes Düngefenster bekommt nur, was die anderen Gaben übrig lassen. Bei erreichter Grenze erinnert die App nicht ans Düngen.
- 28 % bleibt die Annahme, mit dem Hinweis aus N4.
- Der Satz zu den Handschuhen steht auch bei harmlos wirkenden Pflanzen.

## Offen
- Die Satzerkennung arbeitet mit Wortlisten; ungewöhnliche Formulierungen können durchrutschen. In einer eigenen Probe blieben alle Warnungen erhalten; vier Entwarnungen (von 31) wurden als Warnung gelesen oder nur im Pflanzentext erkannt.
- Rezept `lawn` und die Sprachen im Vermittler vor dem Hochladen veröffentlichen.
- Quellen der Düngermengen selbst lesen, besonders 10 g je Gabe organisch.
- Neue Namen und Texte in FR, ES, IT, PT, NL, PL von Muttersprachlern gegenlesen lassen.
