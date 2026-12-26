# Startbahn (Avinota) – Bau Runde 11, 26.12.
Zweig `claude/flugtracker-leitbild`: Programmstand `f890b1ec7`, Kopf mit Fotosatz `ede6a80fe`. Kern unverändert.

## Regeln (Schritt 1; im Code nur in `Sources/Faelle.swift`)
1. **Ersatz.** Womit man statt eines annullierten oder verpassten Flugs weiterkam, gehört zu diesem. Bei Annullierung gilt das, wenn der Nutzer es sagt, die eingetragene Ankunft passt oder beide in dieselbe Reise passen. „Kein Ersatz“ trennt.
2. **Plan.** Es zählt, was zuletzt geplant war. Ein mindestens 14 Tage vorher annullierter Flug fällt aus der Reise, der Ersatz rückt nach.
3. **Folge.** Jeder Flug hat höchstens einen Vorgänger und einen Nachfolger: gleicher Flughafen, unter 24 Stunden. Jeder Flug steht in genau einem Fall, egal welchen man öffnet.
4. **Hin und zurück.** Ein Aufenthalt trennt immer, auch in einer Buchung (EuGH C-173/07). Kommt die Folge an einen Ort zurück, lag er irgendwo dazwischen. Gibt es nur eine Stelle, trennt die App dort; sonst fragt sie „In Hamburg nur umgestiegen?“. Dieselbe Frage kommt ab 4 Stunden Umstieg.
5. **EINE Reise** ist, was ohne Aufenthalt zusammenhängt und in einer Buchung steht. Sonst zählt jeder Flug für sich.
6. **Welcher Flug zählt.** Verspätung: Ankunft am letzten Ziel gegen Plan. Jede Störung wird für sich gerechnet; die mit dem höchsten Betrag zählt, einmal. Der Ersatzflug hat seinen eigenen Plan (C-832/18).
7. **Gefragt** wird nur, wenn etwas schiefging und eine Antwort zu Geld führen kann. Reihenfolge: Flughafen, Aufenthalt, Buchung, Ankunft, wer flog, Vorlauf, Ersatz. Bis dahin weder Betrag noch „kein Anspruch“.
8. **Unklar** nur bei Start und Ziel außerhalb mit Umstieg in der EU, oder auf dem Weg in die EU mit einer Airline von außerhalb. Beginn oder Ende in Großbritannien ohne EU-Ende: Hinweis auf UK 261.
9. **Berichtigung.** Uhrzeit am selben Tag oder unter 12 Stunden: Die Ankunft bleibt. Anderer Reisetag: Sie rückt um ganze Tage mit. Passt sie danach nicht mehr zum Plan (vor dem Abflug, über 3 Stunden zu früh, Flugzeit 12 Stunden anders, oder erst eine Berichtigung ab 3 Stunden macht daraus einen Fall), fragt die App neu.
10. **Gefordert** steht an jedem Flug des Falls. Ist nur ein Teil gefordert, sagt der Fall das und zählt nicht mehr zur Summe. Der Vermerk übersteht jede andere Antwort.

## Tabelle (Schritt 3)
- Eigener Nachbau in Python: `bau/sb11/regeln.py`, Reisen und Wahrheit `faelle.py`, Ausgabe `tabelle.py`. In der App: `Tests/FallTabelle.swift`, geprüft in `Tests/FaelleTests.swift` (T).
- **538 Reisen.** Was zusteht, rechnet eine getrennte Funktion aus der wirklichen Reise, ohne die Regeln der App. Der Test beantwortet die Fragen wahrheitsgemäß und prüft nach jeder Antwort: jeder Flug in genau einem Fall, nie mehr als zusteht, nie verneint, was möglich ist, am Ende der genaue Betrag; nach dem Fordern bei keiner anderen Antwort ein zweites Mal. Höchstens 4 Fragen.
- **1.152 Berichtigungen** (Abflug, Ankunft oder beide, 1 bis 48 h, um Mitternacht): Wer pünktlich war, bekommt dadurch nie Geld.
- Dazu 20.000 zufällige Flugfolgen, nur im Nachbau: Reihenfolge egal, kein Flug doppelt, Fragen enden.

## Punkte
| Punkt | Stand | Beleg |
|---|---|---|
| R1 Hin/Rück | umgesetzt | T `testReturnTripKeepsTheMorningCase`, `testOutboundWithConnectionIsOneCase`, `testCancelledMiddleLegCountsOnce`; Fotos 84, p76, p79 |
| R2 „Gefordert“ | umgesetzt | T `testOldClaimSurvivesTheTrip`, `testClaimedTripStaysClaimedWhenSplit`; Fotos 85, 86, p78 |
| R3 früh annulliert | umgesetzt | T `testEarlyCancelledFeederDoesNotEraseTheTrip`, `testReplacementBelongsToTheCancelledFlight` |
| R4 Berichtigung | umgesetzt | T `testTwelveHourCorrectionDoesNotMoveTheArrival`, `testCorrectionsNeverInventADelay` |
| R5 unklar | umgesetzt | T `testAreaIsOnlyUnclearWhereItIs`; fragt je Abflug außerhalb, wer flog. Kein Foto |
| R6 zu kurzer Umstieg | umgesetzt | T `testShortConnectionIsAskedAfterLanding`; Fotos 87, 88 |
| R7 später eingetragene Verspätung | umgesetzt | T `testLaterDelayLinksTheNewFlight` (Regel); Verknüpfen beim Schließen von „Ändern“ nicht bedient |
| R8 Schreiben, Tabelle | umgesetzt | T `testLetterWithoutCodeAndTableOfMissedFlights`, 8 Sprachen; Foto 77 |
| Gate, größte Schrift | umgesetzt | erste Zeile unter der Bahn: p45, p46, p47, p77; T `testGateIsTheFirstLineUnderTheRunway` |
| „Als gefordert markieren“ | umgesetzt | bei größter Schrift 12 pt darüber und darunter: p54, p62 |

**Läufe:** 1. CI 51859201920 grün (137 Tests, 0 Fehler), Fotos 51859331835 grün, alle 167 angesehen. 2. CI 51895543400 grün (137 Tests, 0 Fehler), Fotos 51895770594 grün, 4 Bilder. Davor CI 51859123402: eigener Lauf, nach Minuten für eine Korrektur abgebrochen.
Fotosatz: 163 Bilder vom Stand `6b244797f`, 4 (14, 85, 86, p78) von `f890b1ec7`. Dazwischen liegt nur der feste Umbruch im Datum dieses Titels. Bild 14 war beim ersten Mal vom Simulator gestört.

**Bewusst so entschieden**
- Alter Test geändert: `testCancelledLegCountsForTheWholeTrip` erwartete für LH 400 „kein Anspruch“, wenn der Zubringer 20 Tage vorher annulliert wurde. Das war R3; jetzt fragt die App nach der Ankunft. Dazu `testTripIsClaimedOnce`: nur der Aufruf zum Vermerken heißt jetzt anders.
- Passt eine eingetragene Ankunft nach einer Berichtigung nicht mehr, wird sie gelöscht und neu gefragt. Ein eigener Hinweis darauf fehlt.
- Ist man an den Ausgangsort zurück und bleibt dort ab 4 h, trennt die App ohne Frage.
- Ersatzflug selbst 3 h zu spät: Möglich wäre eine zweite Zahlung (C-832/18). Die App rechnet nur eine und sagt das nicht.
- Ab 4 h Umstieg kann eine Frage mehr kommen; die Grenze ist eine Annahme.

**Noch zu sehen:** p47: Der Hauptknopf passt gerade noch ganz über die Leiste; in Sprachen mit längerem Satz kann er angeschnitten sein. p78: „Schreiben ansehen“ und „Doch nicht gefordert“ stehen eng.

**Nicht geprüft:** echtes iPhone (Bedienung, VoiceOver, Kauf, Mitteilungen), neue Texte in EN, FR, ES, IT, PT, NL, PL ohne Foto, Breiten nicht gerechnet. Rechtliche Auslegung nicht von Juristen geprüft; C-832/18 aus dem Gedächtnis, nicht nachgelesen.
