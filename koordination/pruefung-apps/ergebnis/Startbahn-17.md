# Startbahn (Avinota) – Bau Runde 17, 27.12.
Zweig `claude/flugtracker-leitbild`: Programmstand `6f7595e9c52c580997b424263a65b567208dc925` (vorher `3d287cbf9`). Kern unverändert, Aussehen nicht umgebaut, keine neuen Texte, Beispieldaten und Eingabe von Hand unverändert benannt. Pfade ab `Apps/Startbahn/`.
**Prüflauf gestartet, Ergebnis steht aus** (siehe Läufe): Alles hier ist unter Linux mit den echten Regeldateien gerechnet. Übersetzt für iPhone und die Flugseite (X6, Zeile) sind damit nicht belegt.

**Ursache:** Wann eine Reise endet und die nächste beginnt, stand an fünf Stellen verschieden oder gar nicht. Führen Hin- und Rückweg innerhalb eines Tages über denselben Ort, oder steht morgen dieselbe Reise da, nahm jede Stelle etwas anderes an.

**Die eine Regel** (`REISEREGEL.md`, „Wo eine neue Reise beginnt“): *Eine neue Reise beginnt mit dem ersten Flug ab einem Ort, von dem man schon weitergeflogen war und an den man nach Plan zurückkam.* Im Programm zwei kurze Fragen, `Plan.feeds` (führt dieser Flug noch zu jenem?) und `Plan.startsAnew` (beginnt hier eine neue Reise?). Darauf umgestellt: Anschluss weg, Umstieg zu kurz, automatische Verknüpfung, „Mitgeflogen: Nein/Ja“, „Anschluss gefährdet“, die Ersatzsuche und bei „Rechte“ die Suche nach Ersatz. Neu dazu Regel 9 (Weg vom Nachbarflughafen), 10 (Widerspruch heißt Frage), 11 (ein Flug, in dem man sicher sitzt, geht vor).

## Punkte
`Tests/Runde17Tests.swift`, 21 Tests. Am alten Stand sind 19 davon rot, jeder Punkt X1–X6 mindestens einmal; grün bleiben dort wie erwartet die zwei Tests, die Bestehendes schützen (gewöhnliche Reisen, Ersatz am selben Tag). Gegenprobe: 18 Änderungen einzeln zurückgenommen, jedes Mal wird mindestens ein passender Test rot.
| Punkt | Änderung | Test |
|---|---|---|
| **X2** Flug von morgen (Geld) | Kein Flug einer anderen Reise wird verknüpft, weder von selbst noch nach „Mitgeflogen: Nein“; ein knapper Umstieg beweist nur am selben Kalendertag etwas | `testDelayNeverLinksToTomorrow` (30, 45, 120 min; neuer Abflug und Ankunft), `testNotFlownNeverLinksToTomorrow`, `testFlownTomorrowIsNoReplacementForToday`, `testShortConnectionNeverLinksToTheNextDay`, `testReplacementOnTheSameDayStillCounts` |
| **X2, zusätzlich gefunden** | „Annulliert, Ersatzflug: Ja“ ohne eingetragenen Flug und morgen dieselbe Reise: „Rechte“ nannte 250 € mit den Flügen von morgen. Jetzt eine Frage | `testRerouteYesTakesNothingFromTomorrow`, `testLateReplacementAndDetourTakeNothingFromTomorrow` |
| X1 Rückflug im Ersatzweg | Jeder Teil des Ersatzwegs darf nur Zubringer haben, die selbst dazugehören | `testReturnFlightIsNoPartOfTheDetour`, `…NextDay` (Gatwick) |
| X3 Rückweg verpasst | Der Flug vom Morgen führt nicht zum Rückflug am Abend | `testMissedConnectionOnTheWayBack`, `testShortConnectionOnTheWayBack` |
| X4 Newark statt JFK | Zubringer, die selbst Ersatz sind, sperren den neuen Flug nicht mehr | `testNewConnectionToTheNeighbourAirport` |
| X5 Köln zu spät | Landung anderswo: sicher weg, wenn es auch mit 200 km/h und 20 min nicht reicht; bis 100 km/h und 30 min offen, dann Frage | `testLateReplacementAtTheNeighbourAirport`, `testPerhapsReachedByTrainIsAsked` |
| X6 „gefährdet“ im Flug | „Mitgeflogen: Ja“ nimmt den Hinweis weg; die Zeile dazu steht ab dem Abflug | `testFlownIsNoLongerAtRisk`; Zeile nur im Quelltext geprüft |

Die schwache erste Prüfung in `testNextTripOnTheSameRouteIsNoReplacement` vergleicht jetzt mit einem festen Wert (strenger, nicht schwächer).

## Vergleichsmodell des Prüfers
Kopie seines Programms, dieselben 16 Strecken. Betroffene Reisen:
| | Startzahl 7, 5.368 Reisen: alt → neu | Startzahlen 7 und 11, 16.205 Reisen: alt → neu |
|---|---|---|
| Start falsch, während man fliegt | 73 → **2** | 207 → **10** |
| Start falsch am Boden | 108 → 15 | 313 → 42 |
| Erinnerung an fremden Flug / fehlt | 168 / 9 → 65 / 0 | 475 / 19 → 171 / 2 |
| Logbuch zu viel / fehlt | 106 / 9 → **4 / 0** | 306 / 19 → **18 / 2** |
| Logbuch fragt, obwohl man flog (ohne / mit Zug) | 2 / 8 → 2 / 29 | 6 / 30 → 9 / 98 |
| Plätze falsch, ohne / mit Zug | 154 / 147 → 14 / 135 | 462 / 416 → 40 / 372 |

Der Prüfbericht nennt für seine 5.375 Reisen 68 und 103, meine Kopie zählt am selben Stand 73 und 106. Ich habe die Reisen meiner Kopie einzeln verglichen, nicht seine Liste. **Neu falsch ist bei Start und Logbuch in den 5.368 Reisen keine.**

**Einordnung der 73 falschen Starts im Flug:** 71 behoben. Es bleiben Nr. 1719 und 6197.
**Einordnung der 106 falschen Logbuch-Einträge:** 102 behoben, davon wird bei 22 jetzt gefragt statt behauptet. Es bleiben:
| Nr. | Was geschah | Einordnung |
|---|---|---|
| 1093 | London–JFK aus, Ersatz nach Newark, 68 min später ab JFK, verpasst, nie eingetragen | Für die App nicht zu wissen, die Zeit konnte reichen. Harmlos, änderbar |
| 1719 | dieselbe Reise zweimal an aufeinanderfolgenden Tagen, 10 Ersatzflüge, zwei Umwege | nicht behoben; kein alltäglicher Ablauf |
| 3389 | Umweg, Anschluss und Rückflug verpasst, danach drei Nachbarflughäfen | nicht behoben; kein alltäglicher Ablauf |
| 6197 | Wien–Bangkok–Phuket: vier Flüge nacheinander verpasst, ein Teil mit der Bahn | nicht behoben; kein alltäglicher Ablauf |

**Die 15 falschen Starts am Boden:** Dreimal Wien–Graz aus, Ersatz nach Klagenfurt (Nr. 2, 1623, 4013; ähnlich 5099): Die Strecke ist so kurz, dass Klagenfurt nicht als „in der Nähe“ gilt; der Start zeigt den ausgefallenen Flug, bis man abfliegt. Das ist ein echter kleiner Rest. Die übrigen haben mindestens zwei Störungen oder einen verpassten Flug, dessen Ersatz erst am nächsten Tag folgt; die App nennt dort noch den alten Flug, bis er weg ist.

## Unverändert, belegt
- **Gewöhnliche Reisen:** 5.414 Reisen ohne Störung im Prüfermodell und 1.554 in meiner Probe: Start, Plätze, Erinnerungen, Liste, Logbuch Zeichen für Zeichen gleich. Nur mit Verspätungen: 29 von 3.348 Reisen anders, alle mit verpasstem Anschluss.
- **Rechte, Beträge:** 5.345 gestörte Reisen: **kein Betrag** geändert. In 14 Reisen ändert sich die Frage oder die Zuordnung, weil der neue Anschluss jetzt erkannt wird. 77.389 Reisen der früheren Rechnung: zu hohe Beträge unverändert (1 und 1, beide alt).
- **Beträge ändern sich nur im Fall X2** (Pendlerprobe, 60 Abläufe): 250 € wird dort zur Frage.
- **Modell im Repo** (`ReisemodellTests`): vier andere Startzahlen, 11.867 Reisen, 0 Abweichungen. Es ist nicht erweitert; Nachbarflughafen mit Rückreise am selben Tag deckt nur das Prüfermodell und `Runde17Tests` ab.
- **Alle übrigen Tests der Runden 13–16** unter Linux grün, außer `testPrivacyManifestIsComplete` (braucht das App-Paket, scheitert dort immer). `check_strings.py` in Ordnung.
- **Tempo:** Zugriffe auf gespeicherte Flüge bei Start und Logbuch gleich, bei „Rechte“ höchstens 2 % mehr.

## Läufe
Prüfzweig `claude/pruef-startbahn17`, `4e6f45eb7` = `6f7595e9c` plus vier Lauf-Dateien (`.github`, `scripts`); App-Ordner und Kern gleich.
- **CI 52194586572** (Bau und Tests): gestartet 28.12., Ergebnis steht aus.
- **Fotolauf 52194585496** (voller Satz, ein Mac): gestartet 28.12., Ergebnis steht aus.
- Fotolauf 52169958691 (alter Stand `3d287cbf9`): nicht abgebrochen, er fotografiert seit 23:30 UTC; Bilder noch nicht eingesammelt oder angesehen.

## Offen
- Ergebnis der beiden Läufe; danach Fotos auf den App-Zweig einsammeln und alle ansehen (besonders 104–108).
- Klagenfurt statt Graz und ähnlich kurze Strecken (siehe oben).
- Die App fragt nach einer Bahnfahrt häufiger als vorher (98 statt 30 von 16.205 Modellreisen, obwohl man flog). Das ist gewollt: lieber fragen als behaupten.
- Nahe Flughäfen und Fahrzeiten sind Schätzungen; sie wirken nie auf Beträge.
- **Nicht geprüft:** echtes iPhone, Bedienung, VoiceOver, Kauf, Mitteilungen; Rechte-Texte nicht juristisch.
