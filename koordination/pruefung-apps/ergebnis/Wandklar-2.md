# Wandklar (Murento), Lauf 2: P1 bis P7

## Stand
- App-Zweig `claude/wandklar-leitbild`: `0622c2d85fcbf6b150e45a3ce86ac0b9a195f549` (vorher `f8dd318ea`).
- Prüfzweig `claude/pruef-wandklar2`: `f08895a30ea23adf55361525c82061551f4b1838` (gleicher Stand, Intel-Mac, nur Wandklar).
- Kern, Vermittler und gemeinsame Skripte sind unverändert.

## Prüflauf
- GitHub, Bau und Tests: Lauf **52199419259**. Voller Fotosatz: Lauf **52199566832**. Bei der Übergabe ohne Ergebnis.
- Lauf 52193826574 ist abgebrochen (`cancelled`). Der normale Abbruch wirkte nicht, der erzwungene schon.
- Linux: 77 Tests ohne iPhone-Teile, 0 Fehler (vorher 62). Übersetzungen OK, Syntaxprüfung aller Swift-Dateien ohne Fehler.
- **Nicht belegt:** Die Oberfläche und die iPhone-Tests wurden noch nie übersetzt. Unter Linux ersetzt ein einfacher Nachbau die Datenbank des iPhones.

## Je Punkt
Neue Tests stehen in `Tests/VerlaufTests.swift`. „Gegenprobe“: Ich habe die Änderung im Linux-Nachbau zurückgenommen, und der genannte Test wurde rot.

| Nr. | Änderung | Test | Gegenprobe |
|---|---|---|---|
| P1 | Die App führt ernste Gründe als Liste (`Rules.Reason`). Der Haken merkt sich Gründe und Foto. Ein neuer Grund, ein erneuter Wasserschaden, erneut „Jetzt handeln“ oder Wachstum bringt die volle Warnung samt „Heute tun“ zurück, schon im Befund vor dem Speichern | `testNewReasonAfterTheVisitBringsTheWarningBack` (400 → 450 und 3.800 → 6.500 cm², dazu gleicher Befund → Haken bleibt), `testVisitCoversOnlyKnownReasons`, `testOlderVisitsStayReadable` | rot |
| P2 | Der Hinweis jedes Fotos zählt zuerst ohne Antworten; Antworten können nur verschärfen. Er bleibt bei Rückfrage, Folgefoto, Kontrollfoto und geändertem „Ja“. Neu an der Stelle: „Ursache ist behoben“ mit Rückfrage; nur das hebt ihn auf | `testWaterHintSurvivesEveryLaterResult`, `testOnlyAnExplicitStatementEndsTheWaterHint` | rot |
| P1+P2 | Zufällige Verläufe mit festem Startwert, Erwartung von Hand notiert: 300 mit je bis zu 12 Schritten werden nie milder, 100 harmlose bleiben bei „selbst entfernen“ | `testRandomHistoriesNeverLoosen`, `testRandomHarmlessHistoriesStaySelfRemoval` | rot |
| P3 | „Wieder öffnen“ fragt „Ist die Stelle wieder da?“; beim Versehen bleibt alles. Wiederkehr nur, wenn vorher etwas zu sehen war | `testReopeningByMistakeKeepsEverything`, `testReturnNeedsAnEarlierSighting` | rot |
| P4 | Wiederkehr geht vor Wachstum (400 → 0 → 900); bei Rissen zählt weiter das Wachstum | `testReturnGoesBeforeGrowth` | rot |
| P5 | Verglichen wird mit dem Foto beim Haken | `testVisitIsComparedWithThePhotoOfThatDay` | rot |
| P6 | Das wartende erste Foto bekommt seinen Befund beim Speichern des Folgefotos | `testFollowUpAlsoRatesTheWaitingPhoto` | rot |
| P7 | „An einem anderen Tag“ öffnet den Kalender; Speichern geht erst nach der Wahl | `testOtherDayNeedsAChoice` (nur die Regel, nicht die Bedienung) | keine |
| Lücke a | Ein nicht ausgewertetes Foto liegt sofort als Datei auf dem iPhone und wird beim nächsten Start wieder angeboten; „Alle Daten löschen“ entfernt es | `testKeptPhotoSurvivesTheEndOfTheApp`; nur auf dem iPhone: `testKeptPhotoFindsItsSpotAgain`, `testDeletingAllDataRemovesTheKeptPhoto` | keine |
| Lücke b | Ein Folgefoto ohne Netz wird gemerkt und beim Speichern des ersten Befunds ohne Auswertung mit abgelegt (Datum „nicht bestätigt“) | `testFollowUpWithoutNetworkIsKept` | keine |

**Geänderter alter Test:** `testReturningSpotNeedsProfessionals` nutzt jetzt 400 → 0 → 500 statt 0 → 500. Die alte Reihe verlangte genau das, was P3 als Mangel nennt.

**Berichtigung zu Bericht 1:** „Eine Rückfrage macht den Befund nie milder“ stimmte nicht (P2).

## Entscheidungen
- Auch ein versehentliches „Ja“ bei „nach Regen“ oder „unten an der Wand“ bleibt nach dem Speichern bestehen, bis jemand „Ursache ist behoben“ angibt. Das ist streng, folgt aber der Vorgabe.
- „Ursache ist behoben“ leert die vier Antworten zu Wasser. Andere Gründe (tief, groß, Rat der KI) bleiben.
- Schätzt das Foto 35 % Wasser und jemand verneint Wäsche und nasse Fenster, wird daraus ein Wasser-Hinweis. Das galt schon vorher; der Zufallstest prüft diesen Grenzfall nur in die strenge Richtung.
- Kommen im Profil empfindliche Menschen dazu, gilt der Haken nicht mehr.
- Haken aus älteren Fassungen bleiben lesbar; das neueste Foto zählt dort vorsichtshalber als neu. Die Warnung kann deshalb einmal zu viel erscheinen.
- War die Fläche auf dem ersten Foto 0, sagt die App beim zweiten nichts über Wachstum oder Wiederkehr.
- Löscht jemand ein Foto, zählt auch dessen Grund nicht mehr (wie bisher).

## Vor dem Hochladen
- N11: KI-Anweisung `mold.ts` dieses Zweigs veröffentlichen; der Sammelzweig hat die alte Fassung.
- Prüfen, dass der Bau die Dienst-Adresse trägt.

## Offen
- Ergebnis beider Läufe. Danach am Bild ansehen: Kalender bei „An einem anderen Tag“, Knopf „Ursache ist behoben“, Rückfrage beim Wieder öffnen. Ob der Fotosatz diese drei zeigt, habe ich nicht geprüft.
- Endet die App, während ein Befund noch ungespeichert offen ist, gehen dieser Befund und ein dazu gemerktes Folgefoto verloren.
- Die Texte in sieben Fremdsprachen hat niemand mit dieser Muttersprache gelesen.
