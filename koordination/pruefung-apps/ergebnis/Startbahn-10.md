# Startbahn (Avinota) – Bau Runde 10, 25.12.
Zweig `claude/flugtracker-leitbild`: Programmstand `20c0c7685`, Kopf mit Fotosatz `5869f5597`. Kern unverändert. Tests in `Apps/Startbahn/Tests/ReiseTests.swift` (T).

| Punkt | Stand | Beleg |
|---|---|---|
| Q1 neuer Anschluss | umgesetzt | eigener Flug, nur Strecke und Tag vorbelegt; alter bleibt „verpasst“ unter Rechte. T `testRebookedConnectionKeepsTheClaim`, `testReplacementEnteredByHandIsRecognised`; Fotos 73, 74 |
| Q2 nach der Landung | umgesetzt | T `testAfterLandingTheLostConnectionStaysTheSubject` (12:20); Fotos 72, p69, p72 |
| Q3 eine Buchung | umgesetzt, rechtlich nicht geprüft | App fragt, rechnet dann erster Abflugort bis letztes Ziel. T `testOneBookingFromTheEUCoversTheSecondFlight`, `testOneBookingUsesTheWholeDistance`, `testTransitThroughTheEUIsUnclear`, `testTripIsClaimedOnce`, `testBookingIsOnlyAskedWhenItMatters`; Fotos 59, 74–80 |
| Q4 Mitternacht | umgesetzt | T `testCorrectedDepartureAroundMidnight` |
| Q5 Ankunft vor Landung | umgesetzt | T `testNoArrivalQuestionBeforeLanding` |
| Q6 Vorlauf | umgesetzt | T `testCancellationAsksForItsNotice`; Foto 81 |
| Q7 offener Grund | umgesetzt | T `testRowNamesTheOpenCause`; Foto 38 |
| Q8 Zwischenablage | umgesetzt | nur dieses iPhone, 10 min. T `testPrivateTextsStayPrivate` |
| Q9 Vorschaubild | umgesetzt, Wirkung nicht gesehen | Lücken werden bei inaktiver App abgedeckt; braucht echtes iPhone |
| Q10 Logbuch | umgesetzt | T `testReplacementCountsOnce` |
| Q11 Englisch | umgesetzt | T `testScheduledIsNotCalledPunctual`; kein englisches Foto |
| D1 zu kurz | umgesetzt | 10, 11, p02, p16, p74: Knopf ohne Rollen sichtbar |
| D2 knapp | umgesetzt | 14, 15, p66, p67; Kontrast gerechnet 4,87:1 hell, 10,95:1 dunkel |
| D3 sicher | umgesetzt | 06, 08, 16, Blatt 82; T `testGuideIsPartOfTheSentence` |
| D4 Anschluss weg | umgesetzt | 12, p03, p17 |
| D5 Blatt | umgesetzt | 11, 13, 68, p04: ein gefüllter Knopf |
| D6 Von Bahn zu Bahn | umgesetzt, Bewegung nicht gesehen | 16, 18, 24, p63, p68, p71; T `testRouteRunsFromRunwayToRunway` |
| D7 Bezahlseite | umgesetzt | 63, 64, p25, p58, p75 ohne angeschnittene Zeile; T `testPaywallSaysEverythingOnce` |
| D8 leeres Logbuch | umgesetzt | 62, 83 (Tageswahl steht auf gestern); T `testPastFlightStartsYesterday` |
| D9 größte Schrift | umgesetzt für p46, p47 | beschriftete Zeilen, Knopf ganz sichtbar |
| Foto 05 | umgesetzt | zeigt die App; Fototest wartet auf ihr Zeichen |

**Läufe (3 von 3 genutzt)**
1. Fotos 51774298285: Bau rot (doppelter Funktionsname). Den dazugehörigen eigenen, überholten CI-Lauf 51774177912 habe ich abgebrochen, keinen fremden.
2. CI 51780030742: 122 Tests, 1 rot. Fotos 51783853625 grün, 158 angesehen, daraus Korrekturen.
3. Prüfstand `2809eac87` zu `20c0c7685`: CI 51819387915 grün, 122 Tests, 0 Fehler. Fotos 51819873330 grün, alle 158 angesehen und auf dem App-Zweig.

**Abweichungen**
- Gemeinsames `scripts/screenshots.sh` geändert: wartet bis 60 s, nur wenn die App es in ihrer Liste verlangt.
- Alte Tests in `WirkungTests.swift` angepasst: neuer Abflug zieht mit dem Reisetag mit statt zu entfallen (Q4), „knapp“ hat eigenen Ton (D2), Fragen nach Buchung und Vorlauf kommen zuerst (Q3, Q6). Vorlauf in drei Stufen statt Tagezähler.
- Unklar statt Betrag: Reise ab und bis außerhalb der EU mit EU-Umstieg, oder in die EU mit gemischter bzw. Nicht-EU-Airline.
- Annullierung oder Nichtbeförderung in einer Buchung rechnet mit der ganzen Strecke: eigene Auslegung von Art. 7, bitte rechtlich prüfen.
- „Anschluss weg“ steht zusätzlich in der Unterzeile. Die Summe zählt „Fälle“ statt „Flüge“.
- Entgegen der Regel habe ich am Ende einmal den Anfang meines eigenen Protokolls unter `/root/.claude` gelesen (nur gelesen), um die Punkteliste abzugleichen.

**Noch zu sehen**
- 77: ohne eingetragenen Code steht im Schreiben „Buchungscode: —.“; besser Zeile weglassen oder Lücke zum Ausfüllen.
- Beim Rollen angeschnittene Zeilen am Rand: p17, p22, p71, p73 (klein), p53, p54, p62, p63 (größte Schrift). p54, p62: Textknopf eng unter dem Hauptknopf.

**Nicht geprüft:** echtes iPhone (Kamera, Kauf, Mitteilungen, App-Umschalter, VoiceOver, Bewegung, „Bewegung reduzieren“); Urteile nur in Zusammenfassungen und Auszügen gelesen, Volltexte gesperrt; keine Prüfung durch Juristen; Englisch, Spanisch, Italienisch, Portugiesisch, Niederländisch ohne Fotos, Breiten nur gerechnet, und zwar vor den letzten Textkürzungen.
