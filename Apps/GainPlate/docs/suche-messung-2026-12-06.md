# Suche-Prüfsatz: Neumessung nach GP-0002/GP-0008 (DA-0026)

- Stand: 6.12.2026, Messung in der CI (Job „App bauen (GainPlate)“) auf Basis von `claude/project-thread-rszyxa`
  (Commit `61b87c03`). Prüfsatz: `docs/suche-pruefsatz.json`, 250 Begriffe. Test: `Tests/SearchCheckSetTests.swift` (D183, PR 39).
- Gezählt wird wie bei D183: Ist der erste Treffer ein als richtig zugeordnetes Grundlebensmittel (Platz 1), bzw. eines unter den ersten drei.
  Die Zuordnung ist streng von Hand gemacht (`accepted` im Test); ein anderes, auch brauchbares Lebensmittel zählt als Fehltreffer.

## Was gemessen wurde (und was nicht)

| Suche | Wo sie benutzt wird | Stand rszyxa |
|---|---|---|
| `BasicFoods.search` über `BasicFoods.json` | Suche der neuen Oberfläche (`NewSearchSheet.basicHits`) und der alten | seit D183 unverändert |
| `GermanFoodSearch.rank` (GP-0002/GP-0008 ändern nur diese) | noch nirgends in der Oberfläche, es gibt keine BLS-Daten (D20) | geändert |

Wichtig: GP-0002 und GP-0008 betreffen nur `GermanFoodSearch` (BLS-Suche, ohne Daten). Die Suche, die die App heute zeigt
(`BasicFoods.search`), haben sie nicht angefasst. Darum ist die Zahl dort **unverändert**. Als Ersatz-Messung für die Wirkung von
GP-0002 läuft derselbe Prüfsatz zusätzlich durch `GermanFoodSearch.rank`, mit den deutschen Namen aus `BasicFoods.json` als Datensatz
(nur Namen, keine Suchwörter; deshalb schlechter als die echte Suche und nur als Vergleich ohne/mit Liste zu lesen).
Dafür wurde im Test eine Ausgabe ergänzt (`testHitRateGermanFoodSearchMeasurement`, nur Ausgabe, keine Mindestquote).

## Zahlen

| Messung | Platz 1 | Top 3 |
|---|---|---|
| D183 (vorher), `BasicFoods.search` | 115 von 250 = 46,0 % | 126 = 50,4 % |
| Jetzt, `BasicFoods.search` (rszyxa) | 115 von 250 = 46,0 % | 126 = 50,4 % |
| `GermanFoodSearch.rank` ohne Grundlebensmittel-Liste (Namen aus BasicFoods) | 97 = 38,8 % | 111 = 44,4 % |
| `GermanFoodSearch.rank` mit Liste (GP-0002) | 110 = 44,0 % | 113 = 45,2 % |
| Mit PR 114 (GP-0044), `NewSearchLogic.basicSearch` (nur Messzweig, nicht in rszyxa) | 123 von 250 = 49,2 % | 130 = 52,0 % |

Nur Fälle, deren Lebensmittel in der Liste steht (192 von 250): 115 = 59,9 % (rszyxa).

GP-0002 bringt in `GermanFoodSearch` also +13 Treffer auf Platz 1 (97 → 110), vor allem bei Grundlebensmitteln (grund 20 → 25),
Mehrzahl (15 → 20) und Kleinschreibung (18 → 20).

### PR 114 (GP-0044)

PR 114 bindet die Liste in die Suche der neuen Oberfläche ein (`NewSearchLogic.basicSearch` ruft `BasicFoods.search(…, grundlebensmittel:)`).
Es **ändert nur die Reihenfolge und bringt keine neuen Treffer**. Gemessen an einem Messzweig (`claude/zugang2-da-0026-mit114` = PR 114 + dieser Test,
nicht für den Merge): 115 → 123 auf Platz 1 (+8), Top 3 126 → 130. Nach Gruppe (rszyxa → mit PR 114): grund 22 → 23, klein 18 → 20,
mehrzahl 16 → 19, regional 17 → 18, umlaut 4 → 5, gericht/getraenk/tippfehler/zusammengesetzt unverändert (6, 15, 2, 15).
Gute Wirkung: „Butter“, „Brot“ und „Mehl“ liegen nicht mehr bei Butterkeksen/Brötchen/Paniermehl. Neue Fehltreffer durch die
strenge Zuordnung: „Käse“ → Brie, „Lachs“ → Räucherlachs, „Mehl“ → Vollkornmehl (vorher Paniermehl); das sind brauchbare, aber nicht zugeordnete Treffer.
Hinweis: Bei Einbindung von PR 114 muss die Untergrenze im Test nicht angehoben werden, kann aber (0,40 → z. B. 0,45).

## Größte verbleibende Lücken (rszyxa, `BasicFoods.search`, 77 Fehltreffer bei Lebensmitteln, die in der Liste stehen)

Groben Anzahlen nach Art (ein Fall zählt einmal, Einteilung von Hand):

| Art | Fälle | Beispiele (Begriff → erster Treffer) |
|---|---|---|
| Tippfehler | ca. 21 | Bananne, Kartofel, Spagetti, Brokoli, Zuchini, Mozarella, Tunfisch, Ketschup, Avokado, Kuskus, Erbeeren, Schokolde → nichts; Kaffe → Kaffeesahne |
| Umlaut-Umschreibung ae/oe/ue (und Umlaut weggelassen) | ca. 19 | Kaese, KAESE, Broetchen, Muesli, Gruenkohl, Moehre, Aepfel, Kuerbis, Spaetzle, Erdnuesse, Ruehrei → nichts; Kase → Käsekuchen (Gruppe umlaut: 4 von 28) |
| Mehrzahl | ca. 11 | Tomaten → Tomaten, gekocht; Eier → Eiernudeln; Birnen, Paprikas, Würste → nichts; Trauben → Traubensaft; Olive → Olivenöl; Möhren → Karottensaft |
| Wortanfang vor dem gemeinten Lebensmittel | ca. 11 | Brot → Brötchen; Butter → Butterkekse; Käse → Käsekuchen; Mehl → Paniermehl; Nuss → Nuss-Nougat-Creme; Semmel/Rahm/mais/schwein (Abhilfe zum Teil durch PR 114) |
| Mehrere Wörter, Wortreihenfolge, Zerlegung | ca. 9 | Hähnchenbrustfilet, Rinderhackfleisch, Schwarztee, Grüner Tee, Milch 1,5 %, gekochter Reis, Lachsfilet, Tomatensauce → nichts |
| Regional/Marke | ca. 5 | Rundstück, Grumbeere, Ribisel, Gehacktes, nutella → nichts |

Dazu kommen 58 Fälle, deren Lebensmittel es in `BasicFoods.json` nicht gibt (Gulasch, Quark, Schnitzel …); sie sind Sache der Datenbank (BLS, D20), nicht der Suchlogik.
Die Gruppenwerte (Platz 1, rszyxa): gericht 6/28, getraenk 15/28, grund 22/28, klein 18/27, mehrzahl 16/28, regional 17/28, tippfehler 2/28, umlaut 4/28, zusammengesetzt 15/27.

Bemerkenswert: `GermanFoodSearch` (BLS-Suche) setzt ä = ae gleich und findet „Kaese“/„Kase“; `BasicFoods.search` tut das nicht. Das ist die schnellste Lücke.

## Vorschläge (nichts davon umgesetzt, keine Suchlogik geändert)

1. **ae/oe/ue/ss in `BasicFoods.search` gleichsetzen** (wie in `GermanFoodSearch.keys`): würde den Großteil der ca. 19 Umlaut-Fälle lösen (+ ca. 15 Treffer).
2. **PR 114 (GP-0044) einbinden**: bereits +8 auf Platz 1, ohne neue Treffer.
3. **Mehrzahl**: einfache Endungsregel (en/n/e/s abschneiden, Treffer nur, wenn sonst nichts gefunden wird) für Tomaten, Birnen, Paprikas, Würste; auf Platz 1 „roh“ vor „gekocht“ ziehen.
4. **Tippfehler**: eine kleine Liste häufiger Schreibweisen (Spagetti, Brokoli, Tunfisch, Ketschup, Kuskus …) als Suchwörter in `BasicFoods.json`/Grundlebensmittel-Liste; erst danach eine Fehlertoleranz (Abstand 1) für Begriffe ab 5 Buchstaben, nur wenn nichts gefunden wird.
5. **Mehrere Wörter** (Schwarztee ↔ Tee, Hähnchenbrustfilet → Hähnchenbrust): Wortzerlegung bzw. Synonyme für die zehn häufigsten Zusammensetzungen.
6. Die Zuordnung `accepted` im Test um brauchbare Alternativen ergänzen (Räucherlachs, Vollkornmehl), damit die Zahl nicht streng nach unten verzerrt wird.
7. Test-Untergrenze nach Einbau von PR 114 und Umlaut-Regel anheben (heute 0,40).

## Anmerkungen zur CI

Der erste Lauf auf diesem Zweig schlug mit zwei Fehlern in `StoreFlowTests` (Bezahlseite, StoreKit-Oberflächentest) fehl, der zweite Lauf desselben Standes
war grün (1267 Tests, 0 Fehler, 1 übersprungen); die Fehler hatten mit der Suche nichts zu tun.
