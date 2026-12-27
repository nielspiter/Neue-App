# Startbahn (Avinota) – Bau Runde 14, 27.12.
Zweig `claude/flugtracker-leitbild`: Programmstand `425a86c38`, (kein eigener Fotosatz, siehe Lauf 15). Vorher `dad480e2e`. Kern unverändert, Aussehen nicht umgebaut, Beispieldaten und Eingabe von Hand unverändert benannt. Pfade ab `Apps/Startbahn/Sources/`.

**Ursache U1:** Zwei Fragen hingen an einer Angabe. `isCancelled` („ist der Flug annulliert?“) wurde auch dort gefragt, wo „sitze ich darin?“ gemeint ist. Dafür gibt es `isGrounded` (annulliert **oder** nicht mitgenommen); das gilt jetzt an allen diesen Stellen.

## Punkte
Alle Tests in `Tests/Runde14Tests.swift`. Gegenprobe: jede Änderung einzeln zurückgenommen, der genannte Test wird rot (unter Linux mit den echten Regeldateien).
| Punkt | Änderung | Test |
|---|---|---|
| U1 Start | `Models.isUpcoming`, `StartPage` (Thema, gelandet, Umsteigeort): OS 113 ist das Thema, OS 111 steht weiter unten in Rot mit Weg zu den Rechten. Ohne Ersatz eigene Seite „Nicht mitgenommen“ ohne gesperrte Bahn | `testDeniedFlightLeavesTheStart` |
| U1 Gratis-Platz | folgt aus `isUpcoming` | `testDeniedFlightFreesItsPlace` |
| U1 Umstieg | `Plan.risk`, `Plan.missed` | `testDeniedFeederPutsTheConnectionAtRisk` |
| U1 Erinnerungen | `ReminderPlanner.plans` | `testDeniedFlightIsNotRemindedOf` |
| U1 Texte, Tabelle | Hinweis und Schreiben „nicht mitgenommen“ statt „annulliert“, 3 Texte in 8 Sprachen; Tabelle zum Teilen sagt `denied` statt `scheduled` | `testNextStepsSayWhatHappened`, `testDeniedFlightInTheTable` |
| U1 dazu gefunden | Ersatz über einen anderen Ort löste den ausgefallenen Flug auf dem Start nicht ab, auch bei „Annulliert“ | `testReplacementByAnotherRouteLeadsTheStart` |
| U2 Logbuch | `Plan.flown`: zählt nur, wohin man auch kam; eingetragene Ankunft oder „geflogen“ gilt immer | `testLogbookSkipsTheLostConnection`, `testLogbookWithoutReplacementIsEmpty` |
| U3 knapper Umstieg | `Nearby.catches`: getrennt gebucht zählt der Plan des ausgefallenen Flugs | `testShortStopAfterTheReplacementIsAsked` |
| U4 | `Claim.checked` fragt vor „kein Anspruch“ nach dem Ersatz, wenn ein möglicher Ersatz mindestens 3 h zu spät war, die Verordnung gelten kann und der Grund nicht außergewöhnlich war | `testLateDetourAsksForTheReplacement` |
| U5 | Satz auch, wenn nur die ganze Reise unter die Verordnung fiele | `testUnknownReplacementOutsideTheEUIsMentioned` |
| U6 | Merker `ClockChoice`: Tag von der App gesetzt, Rückweg ab 12 h; selbst gewählter Tag bleibt | `testClockBackBeforeThePlan` |
| U7 | früheste mögliche Ankunft geht durch `replan`, `apply`, `arrival` | `testEarlyArrivalSurvivesASeatChange`, `testArrivalWithTheReplacementSurvivesACorrection` |

U4 ist mit München–Wien–Barcelona über Lissabon nachgestellt (aus den Zufallsreisen), nicht mit dem Beispiel Wien–Stockholm–Dubai über Madrid: Dort fragte die App in allen von mir gerechneten Fassungen schon.

## Wo `isCancelled` bleibt, und warum
| Stelle | Grund |
|---|---|
| `Models` 153, 157 | die Festlegung selbst |
| `Models.earliestArrival` | nach einer Annullierung kann der Ersatz früher fliegen; wer am Gate stehen blieb, kommt nicht vor dem Abflug an |
| `Faelle` 215 und `cancelledEarly` | die Frist von 14 Tagen gibt es nur bei Annullierung |
| `Bausteine` 902, 906 | „geplant“ statt „Abflug“: Der überbuchte Flug flog wirklich zu dieser Zeit |
| `FlightDetailView` 82, 100, `FlightsView` 284 | das Wort „annulliert“ und die gesperrte Bahn |
| `FlightData` 189 | das Wort `cancelled` in der Tabelle |

## Zufallsreisen des Prüfers, alt gegen neu
Seine Rechnung mit eigenem Übersetzungslauf, 77.389 Reisen, gleiche Startzahlen (Meldungen, eine Reise kann mehrere geben):
| | `dad480e2e` | neu |
|---|---|---|
| Logbuch falsch | 4.410 | 63 |
| zu hoher Betrag, annulliert / überbucht | 19 / 5 | 1 / 0 |
| zu hoher Betrag, verspätet | 1 | 1 |
| falsch verneint (eine Störung, annulliert) | 7 | 1 |
| Ende genau richtig | 76.086 | 76.099 |
- Kein Fall mit falschem Betrag, falscher Verneinung oder offenem Ende ist neu dazugekommen.
- Rest im Logbuch, angesehen: ein neuer Anschluss ist eingetragen, der alte wäre nach den Zeiten aber noch erreichbar gewesen; „Nicht geflogen“ lässt sich dort antworten. „Verneint“ und „zu niedrig“ bei zwei Störungen sind unverändert.

## Läufe
CI 52117372896 grün, 182 Tests; Fotolauf 52117734058 ohne Bilder abgebrochen

**Nicht geprüft:** echtes iPhone, Bedienung, VoiceOver, Kauf, Mitteilungen; dass ein geöffnetes Ändern-Blatt den Merker aus U6 behält, steht nur im Quelltext. Neue Texte ES, FR, IT, NL, PL, PT nicht von Muttersprachlern gelesen. Rechte-Texte nicht juristisch geprüft; ob in U4 Geld zusteht, ist offen, darum nur die Frage.
