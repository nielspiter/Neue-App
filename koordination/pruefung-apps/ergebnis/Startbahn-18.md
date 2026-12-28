# Startbahn (Avinota) – Bau Runde 18, 28.12.
Zweig `claude/flugtracker-leitbild`: Programmstand `095fd29aa509c7b1b1b5b3f23759992db8bbc6ee` (vorher `6f7595e9c`). Kern, Aussehen, Texte und Beispieldaten unverändert. Pfade ab `Apps/Startbahn/`.
**Prüflauf gestartet, Ergebnis steht aus.** Alles hier ist unter Linux mit den echten Regeldateien gerechnet. Übersetzung für das iPhone ist damit nicht belegt, ebenso die eine geänderte Zeile in `Sources/Views/AddFlightView.swift`.

**Ursache:** Die Regel, wo eine neue Reise beginnt, sah nur nach vorn. Bei „Rechte“ konnte darum der Flug von gestern als Ersatz für heute gelten.

**Änderung:** `Plan.startsAnew` gilt jetzt in beide Richtungen und steckt in der Ersatzsuche selbst (`Plan.replacement`, `Plan.isReplacement`, `Plan.detour`), in der zweiten Schleife von `Instead` und in den Rückfragen (`undecided`, `isRebuilt`). `Journey.returned` hatte für „davor“ eine eigene Zeile, die ist weg. `REISEREGEL.md` ist angepasst.

| Punkt | Änderung | Test (`Tests/Runde18Tests.swift`) |
|---|---|---|
| **Y1** Flug von gestern (Geld) | War man dazwischen wieder am Abflugort, ist er nie der Ersatz. Ohne eingetragenen Rückweg gilt ein Flug bis 18 Stunden vorher als Ersatz, davor kommt die Frage. Betrag 0, Ankunft „unbekannt“ (das Blatt müsste sich also öffnen, nicht bedient), mit Ankunft fünf Stunden später 250, 400, 600 € | `testYesterdayIsNeverTheReplacement`, `testTodayIsNoReplacementForYesterday`, `testYesterdayStaysOutWithDetourAndOnLongRoutes`, `testEveningBeforeStillCounts`, `testConnectionTakesNothingFromYesterdayOrTomorrow`, `testCommuterForTwoWeeks` |
| Zweite Schleife | Kein Flug von morgen nach einem Rückflug vom Ziel | `testLateReplacementTakesNoConnectionFromTomorrow` |
| Y2 | Knapper Umstieg verknüpft nur am selben Tag oder in der Nacht danach (unter 6 Stunden); nach jedem Eintragen wird neu geprüft (`Plan.add`) | `testTomorrowEnteredAfterTheDelay`, `testOnlyTomorrowsConnection` |
| Y3 | Folgt aus derselben Regel, auf den Ersatz des Zubringers angewandt | `testDirectFlightHomeEndsTheTrip` |
| Y4 | Ausgefallene und verpasste Flüge sind keine Rückkehr: Hinflug wieder 250 € ohne Frage | `testWholeDayTripMovedToTomorrow`, `testWholeDayTripCancelledAfterTheSameYesterday` |
| Y5 | Ein Flughafen neben dem ersten Ziel (bis 100 km) ist kein späteres Ziel. „Weiter weg“ wie vorgeschlagen hätte Wien–Berlin statt Wien–Frankfurt–Berlin gesperrt | `testNeighbourAirportIsNoLaterDestination`, `testDirectToALaterDestinationStillCounts` |

14 neue Tests, am alten Stand 12 rot; die zwei übrigen schützen Bestehendes. Gegenprobe: 11 Änderungen einzeln zurückgenommen, jedes Mal wird ein Test rot. Alle Tests, die unter Linux laufen, sind grün außer `testPrivacyManifestIsComplete` (braucht das App-Paket, wie bisher). `ReisemodellTests` trägt Flüge jetzt über `Plan.add` ein, wie die App; keine Prüfung geändert.

## Vergleich mit Lauf 17
| | Lauf 17 | Lauf 18 |
|---|---|---|
| Geldprobe des Prüfers (Kopie), 13.529 Reisen: Betrag mit Flug aus fremder Reise | 15 | **0** |
| davon zu hoch / zu niedrig | 6 / 4 | 0 / 0 |
| zu hoch, ohne fremden Flug (Vergleich, siehe Prüfbericht) | 248 | 248 |
| Betrag fehlt still | 133 | 135 |
| Zufallsreisen, 77.389: zu hoch | 2 | 2 (dieselben) |
| Vergleichsmodell, 16.205 Reisen | – | gleich, bei „Erinnerung fremd“ und „Plätze (Zug)“ je eine weniger |
| Gewöhnliche Reisen, 1.554 | – | gleich |
| Repo-Modell, drei Startzahlen zu 3.000 Versuchen | – | keine Abweichung |

- **Die zwei zusätzlichen „fehlt still“ (Nr. 7500, 18768):** Der Ersatz des Hinflugs gehört jetzt richtig zum Fall des Hinflugs, dessen Betrag steht (250 und 400 €). Beim Rückflug, den man nur wegen des Hinflugs verpasste, steht jetzt „kein Anspruch“ statt „prüfen lassen“. Bitte beim Nachprüfen ansehen.
- **5.345 gestörte Reisen vor den Antworten:** 13 anders. Ein Betrag wird dort zur Frage (Nr. 3448): Der Ersatz gehört jetzt zum ausgefallenen Flug statt zum Flug des Vortags.
- **Neu genannter Betrag:** getrennt gebucht, Ausfall, Ersatz am selben Tag eingetragen und 2:24 Stunden später da, morgen dieselbe Reise: 250 € statt der Frage, weil morgen nicht mehr mitzählt.
- **Aufwand:** „Rechte“ liest höchstens 6 % mehr Angaben, Start und Logbuch gleich viele.

## Offen
- Y4, Rückflug: Sind beide Flüge auf morgen verschoben, fragt die App beim **Rückflug** weiter nach der Ankunft. Der Hinflug von morgen steht dazwischen und sieht aus wie eine neue Reise; ohne Frage wäre es geraten.
- Der Start nimmt einen früheren Flug nur an, wenn er höchstens zwölf Stunden vor dem ausgefallenen landete, „Rechte“ bis 18 Stunden vor dessen Abflug. Unverändert seit Lauf 16, ohne Einfluss auf Geld.
- Bedienung am iPhone, Rechte-Texte juristisch: wie bisher.

## Läufe
- **Prüflauf (Bau, Tests): 52202255281** auf `claude/pruef-startbahn18` (`d232c899d981ef1810f2e14534ac06e110e53edd`, App-Ordner gleich `095fd29aa`). Läuft, noch kein Ergebnis.
- Prüflauf 52194586572 (Lauf 17): abgebrochen, der App-Bau hatte noch nicht begonnen.
- Fotolauf 52194585496 (Lauf 17): nicht angefasst, die Oberfläche ist gleich.
