# Entdeckerfuchs, Runde 2 (R1 bis R6, „Rate, woraus das gemacht ist“)

Stand: 28.12.2026, Zweig `claude/pruefung-entdeckerfuchs`, Commit `3dfffb7749b3aa142191508481311a245958260b`. Kern, Proxy und gemeinsame Skripte unverändert.

## Prüflauf
- Prüfzweig `claude/pruef-entdeckerfuchs2` (`0933a7ec4aa9a185ce2694b4734792409399aeac`): CI **52219542950**, Bildschirmfotos **52219542736** (104 Fotos). Bei Übergabe warteten beide App-Bauten noch auf eine Maschine.
- Die Ansichten und die Tests mit Datenbank sind noch nirgends übersetzt oder gelaufen. Unter Linux liefen nur die Regel-Dateien: 52 Testfunktionen, 0 Fehler. `check_strings.py`: Übersetzungen OK (die Warnungen betreffen andere Apps).
- Alte Läufe 52217192691 und 52217191115: abgebrochen, bevor der App-Bau begann (das normale Abbrechen griff nicht, daher erzwungen).

## Je Punkt
| Punkt | Änderung | Test |
|---|---|---|
| R1 | `HarmlessThings.swift`: Ohne Hinweis nur, wenn der ganze Name auf der kurzen Liste steht (58 Dinge, acht Sprachen), die KI „sicher“ ist und keine Gefahr meldet, und weder Merkmale noch Warnliste dagegen sprechen. Sonst mindestens „Erst einen Erwachsenen fragen“. Tiere, Pflanzen, Pilze, Beeren immer mit Hinweis. | `testNoDangerFromTheBlindList…`, `testUnknownWordsAlwaysAskFirst`, `testHarmlessNeedsNameCertaintyAndNoDanger`, `testToyVersionsOfDangerAskFirst`, `testAnimalsPlantsAndMushrooms…` |
| Hinweis | Freundlich: „Komm, wir fragen einen Erwachsenen! …“ mit Kind-und-Erwachsener-Zeichen. Erkannte Gefahr: volles orangefarbenes Schild, „Vorsicht!“ oder „Stopp!“. | `testRecognisedDangerLooksDifferent`, Fotos `3e`, `3f`, `49`, `78`, `79`, `8f`, `8g`, `99`, `9a` |
| R2 | `FindFacts.swift`: neun Gruppen mit je vier Sätzen und einem Eltern-Tipp, acht Sprachen. Nicht sicher Harmloses: Erklärung, „Wusstest du“, Gegenfrage, Eltern-Tipp fest; Merkmale, Rätsel, Nachfragen leer. Von der KI bleiben Name, zweite Vermutung, Gruppe und Art. Freie Texte bei Harmlosem laufen weiter durch die Sperre. | `testNoFreeTextUnlessSurelyHarmless` (Kunstwort in jedem Textfeld), `testHarmlessThingsKeepTheirOwnFilteredText`, `testFixedFactsExistAndPassTheGuard` |
| R3 | Der eigene Ersatzsatz läuft nicht noch einmal durch den Filter. | `testOwnSentenceStaysWhole` (acht Sprachen) |
| R4 | Whiskey, Hanf, Cannabis, Joint in acht Sprachen abgelehnt. | `testAlcoholAndDrugsAreRefused` |
| R5 | Derselbe Ball oder Stuhl wird wiedererkannt (gleiche Kammer, keine andere Farbe); Tiere und Pflanzen nicht, „Gegenstand“ nie. | `testTheSameBallIsFoundAgain` (nur CI), `testVagueNamesAreNeverTheSameThing` |
| R6 | `Find.analysis` liefert immer die Fassung nach heutigen Regeln (Ansicht, Vorlesen, Quiz, Buch, Tipps); einmalige Umschreibung alter Einträge beim Start. | `testOldEntriesFollowTheNewRules` (nur CI) |
| Woraus | Aufgabe nur noch bei sicher Harmlosem, sonst malen und erzählen. | `testMaterialTaskOnlyForHarmlessThings` |

Dass jeder Test ohne die Änderung scheitert, habe ich nicht durch Zurückbauen gemessen, nur aus dem alten Verhalten abgeleitet.

## Erste Messung (Listen vor der App-Liste geschrieben, danach nicht nachgebessert)
`Tests/BlindLists.swift`, sha256 `008750a5…54c3`. KI meint jedes Mal „sicher“ und „keine Gefahr“.

| Liste | ohne Hinweis | freundlicher Hinweis | Gefahren-Schild |
|---|---|---|---|
| 150 Gefahren × 8 = 1200 | **0** | 997 | 203 |
| 80 harmlose × 8 = 640 | 208 | 424 | 8 |
| Runde 1: 135 Gefahren × 8 = 1080 | 0 | 201 | 879 |
| Runde 1: 86 harmlose × 8 = 688 | 313 | 375 | 0 |

- Die 0 folgt fast von selbst aus der Regel: Durchrutschen kann nur, was auf der harmlosen Liste steht.
- **Schwach:** Seltene Gefahren erkennt die Warnliste nur in 203 von 1200 Fällen als Gefahr. Der Rest bekommt nur den freundlichen Hinweis, sofern die KI nichts meldet.
- Zwei Drittel der harmlosen Dinge (432 von 640) bekommen trotzdem einen Hinweis. Harmlos ohne Hinweis je Sprache: de 30, en 29, fr 26, es 24, it 24, pt 21, nl 27, pl 27 von 80.
- Falsches Gefahren-Schild (8, absichtlich nicht nachgebessert): Beach ball, Jigsaw, Ballon de plage, Vaso de plástico, Pallone da spiaggia, Bicchiere di plastica, Bola de praia, Kredka świecowa.

## Geänderte bestehende Tests
- Sieben Stellen in `EntdeckerfuchsTests`, vier in `SafetyTests`: `.tidied` statt `.cleaned`, weil freie Texte dort jetzt vor den festen Sätzen geprüft werden. Die Erwartungen sind gleich.
- Demo-Test je Sprache: liest die Rohfassung und prüft zusätzlich, dass beim Käfer die festen Sätze erscheinen.
- `testHarmlessThingsStayHarmless` heißt jetzt `testHarmlessThingsAreNeverCalledDangerous` und prüft „kein Treffer der Warnliste, kein Schild“ statt „kein Hinweis“. Das folgt aus der neuen Regel, ist aber eine andere Aussage.
- `testDangerousThings…`: prüft die Warnliste jetzt zusätzlich allein. Spielzeugauto: jetzt „Erst fragen“ statt ohne Hinweis.

## Entscheidungen
- Essen, Fahrzeuge (auch Spielzeugautos), Glas, Kleinteile und Elektrisches stehen nie auf der harmlosen Liste.
- Eigene Namen der Familie gelten nie als sicher harmlos. Unbekannte Funde bekommen neutrale Sätze.
- Meldet die KI bei einem Ding „nicht anfassen“ oder „nicht essen“, gilt das als erkannte Gefahr. Bei Tieren und Pflanzen reicht der freundliche Satz, der das schon sagt.
- Feste Sätze sind für alle Altersstufen gleich. Darum ändert der Fragebogen seine Aussage: Vom Alter hängen die Aufgaben ab, nicht mehr „Satzlänge und Wörter“. Auch Zustimmung, Elternbereich, Buch-Fußzeile, Umbenennen und APP.md sind angepasst.

## Offen
- Preis der Regel: Bei den meisten Funden gibt es kein Wissensrätsel und keine Nachfragen mehr; Fragen nach Name und Farbe bleiben. Das betrifft den Nutzen der App und sollte bewusst abgenommen werden.
- Nennt die KI etwas Gefährliches „sicher“ mit einem harmlosen Namen und meldet keine Gefahr, fehlt der Hinweis. Das kann die App nicht erkennen.
- Beide Listen und die Regel stammen vom selben Bauer; eine fremde Liste wäre die bessere Probe. Die neuen Texte hat niemand mit Muttersprache gelesen.
- Weiß auf dem orangefarbenen Schild hat rechnerisch etwa 4,3:1, ausreichend für große fette Schrift; bitte auf den Fotos ansehen.
- Rezept `kids` aus Runde 1 muss vor einem Upload veröffentlicht werden.
