# Briefklar, Lauf 5 (28.12.2026)

**Stand:** App-Zweig `claude/pruefung-briefklar`, Commit `e12bf13f66a6910e683a83205c229ff332275b72`.
**Prüfzweig:** `claude/pruef-briefklar5`, Commit `cf2c0870409f2483dc98c615b3334493764b8eef` (App-Stand `4d56dcf00ac7bdc8b6ee6dee718d8274fd88e650`; danach änderte sich im App-Zweig nur ein Kommentar in `Tests/Amtsliste.swift`).
**Läufe:** Prüflauf mit Kern-Tests **52285628430**, voller Fotosatz **52285640543**. Beide gestartet, nicht abgewartet.
Prüflauf 52269515446 (Lauf 4) steht unverändert in der Schlange. Fotolauf 52269514521 hatte nicht begonnen und ist abgebrochen.

**Achtung zu 52269515446:** Er wird voraussichtlich an `MarkerTests.testEstimatedDeadlineSaysSo` scheitern. Der Test erwartete noch „geschätzt“ trotz Briefdatum (Regel vor N13). Das habe ich in Lauf 4 übersehen, weil diese Datei unter Linux nicht mitlief. Jetzt angepasst.

**Nicht auf dem Mac gebaut.** Unter Linux: 74 Nachprüf-Tests 0 Fehler, 55 ältere Tests 1 Fehler (`testChosenLanguageDrivesTextDateAndExplanation`, liegt am Linux-Ersatz für Sprachnamen), 20.000 Fristen ohne Abweichung, Proxy 174 von 174, Textprüfung in 8 Sprachen ohne Fehler. Die Ansichten sind nur auf Satzbau geprüft, nicht auf Typen; kein Bild ist angesehen.

## Je Punkt

Sieben gezielte Rückänderungen (eine bis zwei je Punkt) lassen jeweils mindestens einen der genannten Tests scheitern.

| Punkt | Änderung | Test |
|---|---|---|
| N15 | Eine Reihenfolge für Start, Liste, Brief, Hauptknopf und Mitteilung: nächste kommende Frist (Tag selbst eingeschlossen), dann verstrichene Pflicht, dann Zahlung ohne Tag, dann verstrichenes Rechtsmittel. Beim Öffnen rückt die aktuelle Frist nach vorn; Bestätigung, eigenes Datum und Fundstelle bleiben. Verstrichenes steht mit seinem Stand unter „Weitere Fristen“. | `testPastObjectionNeverHidesTheOpenPayment`, `testUpcomingDeadlinesAlwaysLead`, `testArrangingKeepsConfirmedAndOwnDates`, `testPaymentWithoutDayBeatsPastObjection` |
| N16 | Link oder QR-Code vom Amt: überall „Seite selbst öffnen, nicht über den Code“, auch in Schritten, Kalender, Mitteilung und Vorlesen. Ruhig bleiben nur Formular, Fragebogen, Hochladen. Anmelden, Daten bestätigen, Ausweis, „läuft ab“, Erstattung, falsche Seite warnen. | `testEveryFraudIsFlagged`, `testRealOfficesAreNotSuspected`, `testNoHeadlineEverNamesTheLink`, `testFakePageAlwaysWarns` |
| K24 | „Ist das eine Kündigung?“ mit Grund je Land, groß, mit Ja/Nein (bei unklarer Art: Arbeit, Wohnung, Nein). In der Liste „Kündigung? Bitte prüfen“ bis zur Antwort. Jede Meldung der KI führt zur Frage, bei jedem Absender und Thema. Fest erkannte harmlose Briefe behalten nur einen Satz zum Antippen. | `testTerminationQuestionNamesTheReason`, `testReportedTerminationAlwaysAsks`, `testHarmlessLettersStayCalm` |
| K25 | Ohne Briefdatum fragt die App zuerst danach; damit gilt wieder das sichere Datum. Wer nur den Ankunftstag angibt, liest überall „nach deiner Angabe“, auch nach „Datum stimmt“, in Liste und Mitteilung. | `testOwnArrivalDayIsAlwaysNamedAsOwn`, `testOwnLetterDateSettlesDeadlinesFromTheLetter` |
| K26 | Vorladung oder genannte Karte zählt nur mit Daten, Geld oder Anruf allein als Verdacht. | `testSummonsAndCardNeedADemand` |
| K27 | Liegt im Kern, nicht geändert, siehe unten. | keiner |
| Lücke des Prüfers | Zweite Zeile „Nach deiner Angabe“ wird wieder mit Zufallstagen geprüft. | `testStatedLineNeverMovesTheSafeDate` |

N15 zusätzlich unter Linux: 600 Zufallsbriefe mit zwei bis vier Fristen an je fünf Tagen, 0 Fehler. Auf dem GitHub-Mac laufen 25 davon.
Gründe je Land: Arbeit DE drei Wochen, AT ein bis zwei Wochen, CH bis zum Ende der Kündigungsfrist; Wohnung AT vier Wochen, CH 30 Tage, DE „oft kurz“; Art unbekannt DE drei Wochen, AT und CH „wenige Wochen“.

## Messung Betrug, alt gegen neu

„Gewarnt“ heißt Warnung oder Alarm, nicht nur ruhiger Hinweis.

| Liste | alt gewarnt | neu gewarnt |
|---|---|---|
| 22 Betrugsfälle des Prüfers | 18 | 22 |
| 48 neue Betrugsfälle | 12 | 48 |
| 6 Betrugsfälle aus Lauf 4 des Prüfers | 1 | 6 |
| 60 echte Amtsbriefe (sollen still bleiben) | 5 | 0 |
| 38 echte Briefe des Prüfers | 3 | 2 |
| 8 echte Fälle aus Lauf 4 des Prüfers | 5 | 3 |

**Einordnung:** Die neuen Listen sind von mir, mit von Hand gesetzten KI-Zeichen, und nach den Regeln geschrieben. Sie sind kein unabhängiger Wert. Bei der ersten Messung waren alle 48 gewarnt und ein echter Brief zu Unrecht (Wohngeld, danach behoben). Für den letzten Fall des Prüfers (Inkasso, Gewinnspiel, Konto im Ausland) gibt es eine eigene, passend dazu gebaute Regel.

Weiter zu Unrecht gewarnt, alle keine Links vom Amt: Amt mit gemeldetem „Du sollst zurückrufen“, Firma mit Gratisnummer, Bank „Sperrung der Kreditkarte“ (nur noch Warnung), Inkasso „droht mit Pfändung“, Möbelhaus mit QR-Code.

**Fund 40, 6.000 Zufallsbriefe alt gegen neu:** 707 strenger, 163 milder. Die milderen Stellen gehen alle auf drei gewollte Gründe zurück: bloße Vorladung (K26), „Sperrung der Kreditkarte“ ohne Forderung (K26), Hochladen von Unterlagen zum Wohngeld. Zwei ungewollt mildere Stellen fand der Vergleich, beide behoben: „Das Formular fragt nach deiner Kreditkarte“ und Termin bei gemeldeter falscher Seite.

## Messung Kündigung

- 20 umschriebene Kündigungen des Prüfers: 2 erkannt, 9 mit Frage, 9 mit der neuen Frage ohne Anlass (vorher nur der kleine Satz). Keine ohne Frage.
- 78 Kündigungen aus den Listen von Lauf 4 (überwiegend eigene): 21 erkannt, 39 mit Frage, 18 mit der neuen Frage. Keine ohne Frage.
- **Preis:** Von 57 harmlosen Sätzen aus Arbeit und Miete bekommen 49 jetzt die große Frage und den Listenhinweis, bis man „Nein“ tippt. Die harmlosen Beispiele des Prüfers (Lohn, Urlaub, Mieterhöhung und so weiter) bleiben still. So ist der Auftrag; ob es im Alltag zu viel ist, zeigt erst die Nutzung.

## Geänderte alte Tests

- `testEveryJobOrHomeLetterHasAWayToSayTermination`: große Frage statt kleiner Satz (K24).
- `testDoubtNeverHidesWhatIsUrgent`, `testWithoutLetterDateNoDayIsNamed`: zuerst Briefdatum statt Ankunftstag (K25); der erste lässt auch die neue Überschrift zum Link zu (N16).
- `testNoQuoteMeansNoNumber`: fester Tag statt heute, weil seit N15 die Zahlung vor dem verstrichenen Einspruch steht.
- `testEstimatedDeadlineSaysSo`: veraltet seit N13, prüft jetzt „geschätzt“ nur ohne Briefdatum.

## Entscheidungen

- Zahlung, Termin und Rechtsmittel vom Amt behalten ihren Namen in der Überschrift, auch wenn ein Link im Brief steht; der Link wird auch dort nie als Aufgabe genannt. Der Rat „Seite selbst öffnen“ steht dann als Hinweis darunter. **Das weicht vom Wortlaut „bei jedem Link“ ab:** Sonst verschwände „412 € zahlen“ oder der Termin.
- Bezahlen per QR-Code (GiroCode, QR-Rechnung) zählt nicht als Link.
- Bei Verdacht heißt es „Warnzeichen: Seite selbst öffnen, nicht über den Code“.
- Ist ein Brief verdächtig, steht die Kündigungsfrage ohne Anlass nur klein, damit die Warnung vorn bleibt.
- „Du sollst zurückrufen“ genügt weiter allein; K26 nennt es nicht.

## Meldung an den Kern (K27)

`Redaction.looksLikeEntry` in `Packages/PhotoCore/Sources/PhotoCore/Capture/Redaction.swift` verdeckt unter einem leeren Feldwort auch „Frist 14.12.2026“. Vorschlag: Zeilen mit „Frist“, „bis“, „fällig“ oder „Datum:“ nicht als Eintrag zählen.

## Vor dem Hochladen

- Rezept `letter.ts` **Fassung 7** samt `types.ts` veröffentlichen. Es verlangt, Links immer beim Namen zu nennen und eine falsche Seite zu melden. Es liegt nur auf App- und Prüfzweig und ist mit echter KI nicht gemessen.
- Mit echter KI messen: 20 umschriebene Kündigungen und Amtsbriefe mit Link. Meldet die KI einen Link nicht und nennt ihn auch in keinem Satz, sieht ihn die App nicht.
- Rechtskundig lesen lassen: die Gründe `termination.reason.*`, `termination.open`, die bisherigen Kündigungshinweise und „Dann bist du rechtzeitig, egal wie der Brief kam“.
- Übersetzungen in sieben Sprachen sind von mir, nicht von Muttersprachlern gelesen.

## Offen

- Ergebnis der beiden Läufe. Neue Bilder ansehen: `32-amt-link*`, `33-einspruch-vorbei*`, `23-kuendigung-grund*`, dazu die Fassungen `31-*-gross` und `18-*-dunkel`.
- Ziel eines QR-Codes mit einer Adressliste prüfen: nur vermerkt, nicht gebaut.
- K14: Impressum und Support-Adresse vom Inhaber. `SOLL.md` nennt noch „geschätzt“ und die vier Tage.
