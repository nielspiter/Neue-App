# Startbahn (Avinota) – Bau Runde 16, 27.12.
Zweig `claude/flugtracker-leitbild`: Programmstand `3d287cbf9`, Fotosatz noch nicht eingesammelt. Vorher `bd1b4786b` (Programm `58648305b`). Kern unverändert, Aussehen nicht umgebaut, Beispieldaten und Eingabe von Hand unverändert benannt. Pfade ab `Apps/Startbahn/`.

**Ursache:** Seit Runde 15 gab es zwar eine gemeinsame Regel, sie kannte aber nur einzelne Fälle: Ersatz auf derselben Strecke oder über Umsteigeorte, jeweils von einem Flug aus gesehen. Wo etwas anderes geschah (andere Reise auf derselben Strecke, Zug dazwischen, zweiter Teil fällt aus, Ersatz zu spät), griff kein Fall oder der falsche.

**Vorgehen, in dieser Reihenfolge:** 1. Regel aufgeschrieben (`REISEREGEL.md`: acht Regeln, Tabelle Zustand × Start, Plätze, Erinnerungen, Logbuch, Rechte). 2. Vergleichsmodell als Test (`Tests/ReisemodellTests.swift`); der alte Stand scheitert daran. 3. Erst dann die Regel in `Sources/Reise.swift` neu gefasst.

**Die Regel jetzt (`Journey`):** Alle Flüge werden einmal in der Reihenfolge ihres Plans durchgegangen. Für jeden steht dann fest, womit man an seinem Abflugort ankam und was ihn ersetzt. Die Antwort ist Ja, Nein oder **Offen**. Offen heißt: Die Angaben reichen nicht (zum Beispiel Zug zum Anschluss); dann fragt die App. Start, Plätze, Erinnerungen und Logbuch lesen nur diese Antwort. Die Rechte behalten ihre strengere Regel, dort geht es um Geld.

## Punkte
Tests in `Tests/Runde16Tests.swift` (10). Am alten Stand werden alle neun Tests zu W1–W8 rot, der zehnte (gewöhnliche Reisen) bleibt wie erwartet grün; dafür wurden die Zeilen weggelassen, die neue Funktionen aufrufen. Gegenprobe: zwölf Änderungen einzeln zurückgenommen, jedes Mal wird mindestens ein Test rot (Linux, echte Regeldateien).
| Punkt | Änderung | Test |
|---|---|---|
| W1 Wiederholung | Was nach planmäßiger Rückkehr zum Abflugort kommt, ist eine andere Reise und nie Ersatz. „Ersatzflug: Nein“ gilt immer | `testNextTripOnTheSameRouteIsNoReplacement` (1–4 Tage, 30–70 min Umstieg), `testTomorrowsTripIsNoReplacement` |
| W2 Uhrzeit | Zurück auf den geplanten Tag nur, wenn das höchstens **eine Stunde** vor dem Plan liegt (Vorschlag im Befund: drei; ab einer Stunde gilt ein Flug aber als vorverlegt) | `testClockKeepsTomorrow` |
| W3 Ersatz zu spät | „Gelandet, Anschluss weg“ auch nach einem Ersatz, keine Erinnerung für den Anschluss, nie „gelandet LH 400“ | `testLateReplacementStrands` (auch weiter über London) |
| W4 anderer Flughafen | Ein Flug ab oder zu einem nahen Flughafen, der näher ans Ziel führt, ist das Thema; der ausgefallene steht darunter. Für Geld wird nichts angenommen | `testReplacementFromAnotherAirport` |
| W5 zweiter Teil aus | Bis zur ersten Landung der erste Teil, danach der ausgefallene zweite | `testSecondPartOfTheDetourFails` |
| W6 Kette | Hinter einer gerissenen Kette zählt nichts; die Antwort „Mitgeflogen: Ja“ gilt auch für die Flüge danach | `testLogbookStopsWhereTheChainBroke` |
| W7 getrennt gebucht | Test ergänzt, wie verlangt mit `bookedTogether = false` | `testSeparateBookingIsCoveredToo` |
| W8 Vorabend | Ersatz bis zwölf Stunden vor dem Plan zählt, auch über Mitternacht | `testReplacementOnTheEveningBefore` |
| W9 Zug zum Anschluss | Die Flugseite fragt „Sind Sie mit LH 400 geflogen?“ (vorhandene Zeile aus „Rechte“, keine neuen Texte). Im Logbuch steht der Flug mit „Mitflug angeben“ statt Kilometern und zählt erst nach der Antwort | Regel: `testLogbookStopsWhereTheChainBroke`; Anzeige: Fotos 107, 108 |

## Vergleichsmodell
Zufallsreisen auf neun Strecken, bei denen feststeht, was der Reisende tut: Ersatz auf derselben Strecke, Umweg, Umweg mit Bus, Zug vorher, direkt ans Ziel, direkt zum anderen Flughafen, zweiter Teil aus, zweiter Teil ersetzt, kein Ersatz, verspätet; dazu Rückreise, Aufenthalt, Wiederholung nach 1–4 Tagen, alte Flüge, verpasste Anschlüsse. Geprüft kurz vor, bei und nach jedem Ereignis und dazwischen.
| Abweichungen in 896 Reisen (Startzahl 16) | `58648305b` | `3d287cbf9` |
|---|---|---|
| Start falsch / nennt fremden Flug | 290 / 45 | 0 / 0 |
| Plätze falsch | 96 | 0 |
| Erinnerung an fremden Flug / fehlt | 142 / 5 | 0 / 0 |
| Logbuch zu viel / fehlt | 183 / 5 | 0 / 0 |

- **Als Test im Prüflauf:** die ersten 172 dieser Reisen (300 Versuche), weil der Simulator dafür viel länger braucht. Auch damit wird der alte Stand rot (59-mal Start falsch, 43-mal Logbuch zu viel, 26-mal fremde Erinnerung, 19-mal Plätze).
- **Mehr Reisen:** vier weitere Startzahlen am Endstand, 25.963 Reisen, 0 Abweichungen.
- **Zusatzprobe, nicht im Repo:** Auch der nächste Flug fällt aus, rund 4.500 Reisen mit zwei oder drei Ausfällen: 0 Abweichungen.
- **Gewöhnliche Reisen** (kein Ausfall, höchstens 25 min Verspätung): 1.554 Reisen, Start, Plätze, Zahl der Erinnerungen und Logbuch Zeichen für Zeichen wie am alten Stand.
- **Rechnung des Prüfers,** 77.389 Reisen: Beträge und Fragen unverändert.

**Ehrlich dazu: Auch das Modell wurde beim Abgleich berichtigt,** weil es mehr zu wissen verlangte, als eingetragen ist. Vier Lockerungen, jede im Test begründet; ein Nachprüfer sollte sie ansehen:
1. Liegt der Rückflug mehr als einen Tag nach dem letzten Hinflug, darf er im Logbuch zählen.
2. Nach vier Stunden Pause darf ein Weiterflug zählen, wenn der Ort unter 800 km entfernt ist.
3. Ein Umweg, der erst nach der eingetragenen Rückkehr beginnt, wird nicht geprüft (sieht aus wie eine neue Reise).
4. Ist gerade ein Flug in der Luft, in dem man sitzen könnte, sind zwei Antworten auf dem Start erlaubt.

Eine offene Strecke gilt im Modell außerdem nie als „Aufenthalt“, denn mit dieser Antwort sagt der Nutzer selbst, dass er dort war.

## Dabei gefunden: Die Regel war zuerst zu langsam
Der erste Lauf (52149561187) hing im Zufallstest über eine Stunde, unter Linux brauchte derselbe Test eine halbe Minute. Grund: Jede Angabe eines gespeicherten Flugs nachzuschlagen ist auf Apple-Geräten teuer, und die neue Regel fragte sehr oft. Ich habe ihn abgebrochen. Jetzt schreibt `Journey` jeden Flug einmal ab (`Leg`) und rechnet damit. Gezählte Zugriffe bei 40 Flügen: Start 2.001 → 1.799, Logbuch 28.272 → 1.560 (alter Stand → jetzt).

## Läufe
- Lauf 52149561187: abgebrochen, der Zufallstest hing (siehe oben).
- Lauf 52163255593 (Wegwerf-Zweig, Programmstand `3d287cbf9`): grün, 204 Tests, 0 Fehler.
- Fotolauf 52169958691 (derselbe Stand): läuft noch, Bilder nicht eingesammelt; Runde 17 hat einen eigenen Fotolauf (52194585496)

## Offen
- **Nahe Flughäfen sind eine Schätzung** nach Entfernung (Bahn oder Bus bis 800 km, Flughäfen einer Stadt bis 100 km). Sie wirkt nur auf Start, Plätze, Erinnerungen und Logbuch, nie auf Beträge.
- Ein Flug mit Frage zählt im Logbuch erst nach der Antwort; ohne Antwort bleibt die Zeile stehen.
- W2: Dass das Blatt die Regel anwendet, steht nur im Quelltext; getestet ist die Regel.
- **„Rechte“ rechnet weiter mit vielen Zugriffen** (`Trips`, 40 Flüge: rund 35.000, unverändert seit früheren Runden). Bei sehr vollem Logbuch könnte das Blättern haken; auf einem iPhone nicht gemessen.
- **Nicht geprüft:** echtes iPhone, Bedienung, VoiceOver, Kauf, Mitteilungen; Rechte-Texte nicht juristisch.
