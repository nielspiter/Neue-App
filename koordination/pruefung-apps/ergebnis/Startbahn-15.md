# Startbahn (Avinota) – Bau Runde 15, 27.12.
Zweig `claude/flugtracker-leitbild`: Programmstand `58648305b`, Fotosatz `bd1b4786b`. Vorher `425a86c38`. Kern unverändert, Aussehen nicht umgebaut, Beispieldaten und Eingabe von Hand unverändert benannt. Pfade ab `Apps/Startbahn/Sources/`.

**Ursache:** Start, Gratis-Plätze, Erinnerungen und Logbuch hatten je eine eigene Antwort auf die Frage „In welchen Flügen sitzt der Nutzer?“, der Start sogar nur aus den noch kommenden Flügen. Jetzt beantwortet das eine Regel in `Reise.swift`: `Plan.onward` (womit es statt eines ausgefallenen Flugs weiterging, auch schon Gelandetes) und `Plan.taken` (alle Flüge ohne die, an deren Stelle ein anderer steht). Die Rechte behalten ihre eigene, vorsichtigere Regel (`Instead`), dort geht es um Geld.

## Punkte
Tests in `Tests/Runde15Tests.swift` (11). Gegenprobe: jede Änderung einzeln zurückgenommen, der genannte Test wird rot (unter Linux mit den echten Regeldateien).
| Punkt | Änderung | Test |
|---|---|---|
| V1 Umweg | `StartPage.of` fragt `Plan.isArranged` mit allen Flügen; der erste Ausfall **ohne** Ersatz zählt, nicht nur der erste überhaupt | `testDetourLeadsTheWholeDay` (0:00 bis zur Landung, jede Minute, beide Arten, beide Reihenfolgen, mit und ohne Ankunft), `testDetourOverNight`, `testCancelledDetourIsShownAgain` |
| V2 Logbuch | `Plan.leads`: Zubringer nur ohne Aufenthalt und unter `Trips.stay` (4 h), außer der Nutzer sagt „nur umgestiegen“ | `testLogbookKeepsTheNextTrip` |
| V3 Direktflug | LH 400 fällt über `Plan.taken` aus Start, Plätzen, Erinnerungen und „Anschluss gefährdet“ | `testDirectReplacementCoversTheConnection` |
| V3 verwandt, dazu gefunden | Ersatz kommt nach dem Anschluss an, neuer Anschluss eingetragen: Der alte blieb auf dem Start. Auch über mehrere Umstiege | `testLateReplacementAndNewConnection`, `testChainOfNewConnections` |
| V4 | `StartPage.grounded` bis zur späteren von geplanter und erwarteter Ankunft | `testDelayedFlightStaysUntilItsExpectedArrival` |
| V5 | `ClockChoice.set` leitet den Merker aus dem eingetragenen Abflug ab: beim Öffnen, nach „+30 min“ und nach „Strecke und Zeiten“ dieselbe Regel | `testClockRemembersMidnightAfterReopening` |
| V6 | gelandeter Ersatz zählt am selben Tag; nicht, wenn man danach wieder am Abflugort war (Pendler) | `testLandedEarlierReplacementCounts`, `testEarlierTripIsNoReplacement` |

**Ein alter Test umgestellt:** `testLogbookWithoutReplacementIsEmpty` (Runde 14) verlangte, dass ein dritter Flug nach **sieben** Stunden Pause ohne Antwort nicht zählt. Genau das verwirft V2. Die Kette wird jetzt mit zwei Stunden Umstieg geprüft, die lange Pause im neuen Test.

## Zufallsreisen
**Neu: Start, Plätze und Erinnerungen über den ganzen Reisetag,** alle 11 Minuten, dazu das Logbuch. 2.929 Reisen mit einem Ausfall (gleiche Strecke, Umweg, direkt ans Ziel, kein Ersatz; neue Anschlüsse, Folgereise, alte Flüge auf derselben Strecke), verglichen mit den Flügen, in denen man laut Vorgabe saß. Zahl der Reisen mit Fehler:
| | `425a86c38` | `58648305b` |
|---|---|---|
| Start zeigt falschen Flug | 1.067 | 1 |
| Start springt zum Ausfall zurück | 104 | 0 |
| Plätze falsch / Erinnerung falsch | 904 / 904 | 1 / 1 |
| Logbuch falsch | 378 | 1 |

Zweite Startzahl, 2.961 Reisen: je 1. Die eine Reise ist angesehen: ein Hinflug vom Vortag auf derselben Strecke, ohne dass ein Rückflug eingetragen ist.

**Rechnung des Prüfers,** 77.389 Reisen, gleiche Startzahlen: Beträge und Fragen unverändert (zu hoch 1 / 0, verspätet 1, wie vorher). Logbuch falsch 63 → 13; „ohne Ersatz“ dabei 2 → 5, weil nach langer Pause ohne Antwort jetzt gezählt wird (V2).

## Läufe
- Bau und Tests: Lauf 52131516328 (Zweig `claude/pruef-startbahn15`, Programmstand `58648305b` plus Lauf-Dateien), grün, **193 Tests, 0 Fehler**.
- Fotos: Lauf 52131698942, grün, 30 Bilder, alle angesehen; nichts abgeschnitten oder überlagert (dabei größte Schrift, kleines Gerät, Polnisch, dunkel). Neu: `103-umweg-zweiter-flug` zeigt um 14:00 Uhr nach der ersten Landung BA 117, nicht „Nicht mitgenommen“.
- Fotosatz im App-Zweig: 202 Bilder, 30 aus diesem Lauf, die übrigen 172 aus Runde 13 (nicht neu aufgenommen).
- Der Fotolauf aus Runde 14 (52117734058) lief schon am Mac und brach ab: GitHub verlor die Verbindung zum Rechner. Er lieferte keine Bilder; die fünf neuen Motive aus Runde 14 (100, 101, 102, p98, p99) sind im jetzigen Lauf enthalten.

## Offen
- **Zug zum Anschluss** (München–Frankfurt aus, mit der Bahn hin, LH 400 unter vier Stunden später geflogen): zählt weiter erst mit eingetragener Ankunft. Nach Ort und Zeit sieht es genauso aus wie „ohne Ersatz nie weitergeflogen“ aus U2. Ein Hinweis im Logbuch wäre eine neue Anzeige, darum nicht gebaut.
- Fällt auch der zweite Teil eines Umwegs aus, nennt der Start den ursprünglichen Flug, nicht den zweiten Teil.
- Ein vom Ersatz abgedeckter Anschluss steht nicht mehr auf dem Start, bei getrennter Buchung bis zu seiner geplanten Ankunft auch nicht unter „Rechte“. Löscht man den Ersatzflug, ist er wieder da.
- V5: Dass das Blatt die Regel beim Öffnen anwendet, steht nur im Quelltext; getestet ist die Regel.
- **Nicht geprüft:** echtes iPhone, Bedienung, VoiceOver, Kauf, Mitteilungen; Rechte-Texte nicht juristisch.
