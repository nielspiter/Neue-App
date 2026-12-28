# Handfest (Metriva): Nachbesserung 1 (N1–N6, K1–K10) nach der Nachprüfung vom 28.12.

**Stand:** Zweig `claude/handfest-erechnung`, Commit `e11a6f4a629cfa2fc70207214c1d6dae847173c9` (Nachtrag 3; davor `399f0523793580c7e9c5c4497ecb1d678e1b04dd` mit M1, R1, R2; Skonto-Zahlung `136255d8d87156599dd859017fc05d01a393c2e5`, N1–K10 `65e8e623765bc71e8395538e1cdea414f7a933cd`).
**Prüfzweig:** `claude/pruef-handfest4`, Commit `b8b5674eca58eab2292f05d68d414b07fe0c1f90`, gebaut aus genau diesem Stand.
**Läufe:** Bau und Tests [52259766834](https://github.com/nielspiter/Neue-App/actions/runs/52259766834), am 28.12. gestartet, Ergebnis nicht abgewartet und damit **offen**. Der Fotosatz [52215146472](https://github.com/nielspiter/Neue-App/actions/runs/52215146472) wartet noch und zeigt den Stand davor (`399f05237`, `claude/pruef-handfest3`).
Die Läufe 52212204951 und 52212204100 (`claude/pruef-handfest2`) wurden abgebrochen: In beiden wartete der App-Bau noch auf einen Mac, es gab also keine Bau- oder Testfehler zum Mitnehmen.

## Nachtrag 3: roter Prüflauf 52215147244, R3, R4
- **Der Lauf:** Die App baut auf dem Mac. 248 Tests, 41 rote Stellen, **alle 41 aus einem Test:** `testExcerptShowsTheAmountsOfTheDocument` (nur die Steuerzeilen).
- **Ursache:** Der Auszug lässt keine Zeile weg und rechnet richtig: Dieselbe Prüfung verglich auch Endsumme und Positionen, ohne Fehler. Anders ist die Schreibweise. Die App schrieb Beträge nach Sprache **und Land** des iPhones, die Rechnung nur nach der Sprache. iOS nimmt für „Deutsch, Region USA“ die Trennzeichen der USA: „838.25 €“ in der App, „838,25 €“ auf der Rechnung. Das steht so im veröffentlichten iOS-Quelltext (ICU); dass der Prüf-Mac auf USA steht, ist geschlossen, das Protokoll zeigt den falschen Text nicht. Linux hatte dafür einen Ersatz, darum fiel es dort nicht auf.
- **Behoben in der App, Test unverändert:** Alle Beträge der App benutzen jetzt dieselbe Schreibweise wie das Blatt. PDF und XRechnung waren nicht betroffen. Neuer Test `testAmountsInTheAppReadLikeTheSheet` (alle Sprachen), läuft nur auf dem Mac.
- **Sichtbar** ist das bei fremdem Land (auch Österreich und Schweiz) und zum Teil in anderen Sprachen: Englisch „838.25 €“ wie auf dem Blatt statt „€838.25“. Mit Deutsch und Deutschland, wie auf allen Fotos, bleibt es gleich; der Fotolauf läuft darum weiter.

| Punkt | Änderung | Test |
|---|---|---|
| R3 | Nach „A-12-25“, „A-12-26“ folgt „A-12-27“, nach „2612-26“ „2612-27“, auch über den Jahreswechsel. „24/26“ läuft weiter wie bisher | `testCounterReachingTheYearNumberStaysTheCounter` |
| R4 | Steht Skonto nur in der Notiz, öffnen „Als bezahlt markieren“ und „Zahlung erfassen“ das Zahlungsblatt; mit einem Tipp wird nichts gebucht | `testSkontoInTheNoteIsNotBookedAtOnce` |

- **Entscheidung R3:** Als Zähler gilt die Stelle nur, wenn alles andere in der Nummer gleich blieb. Die Regel „früher kein Jahr, also jetzt keins“ allein hätte nach „40/26“ (geschrieben am 2. Januar 2027) die „1/27“ falsch gelesen. Rest: Wechselt der vordere Teil genau beim Erreichen der Jahreszahl („2611-25“, dann „2612-26“), gilt die 26 weiter als Jahr.
- **Entscheidung R4:** Das Blatt schlägt weiter den vollen Betrag vor; „Als Skonto anerkennen“ gibt es nur bei vereinbartem Feld, weil die App Prozent und Frist aus der Notiz nicht kennt. Ein abgezogener Betrag bleibt dann als Rest offen.
- **Geprüft unter Linux:** 136 Tests, 0 Fehler; Gegenprobe: 4 Verfälschungen zu R3 und R4, jedes Mal scheitert der zugehörige Test. `check_strings.py` in Ordnung. Ansichten und die neue Schreibweise der Beträge sind nur gelesen und auf Schreibfehler geprüft; das zeigt erst der Mac-Lauf. Die Zufallsrechnungen wurden nicht wiederholt, am Rechnen hat sich nichts geändert.

## Nachtrag 2: M1, R1, R2 aus der Nachprüfung
| Punkt | Änderung | Test |
|---|---|---|
| M1 | War Skonto vereinbart, fragen „Als bezahlt markieren“ und „Zahlung erfassen“ immer, auch nach der Frist: voller Betrag, mit Skonto oder anderer Betrag, dazu der Zahltag. Nichts ist vorausgewählt. Vorschlag für den Zahltag mit Skonto: heute, nach der Frist ihr letzter Tag. Auch ein stehen gebliebener Rest wird nicht mehr still als Geld gebucht. Der Zahltag jeder Zahlung ist unter „Zahlungen“ änderbar | `testAfterTheTermTheAppStillAsks`, `testARemainingRestIsAskedToo`, `testThePaymentDateCanBeChangedLater` |
| R1 | Kommen beide Zahlen als Jahr in Frage, entscheiden die früheren Nummern: nach „25/26“, „26/26“ folgt „27/26“. Hilft das nicht, fragt die App einmal („Weiter mit 27/26“ oder „26/27“) und merkt sich die Antwort. Keine doppelte Nummer: 8 Anfangsnummern, beide Antworten, je 60 Rechnungen über den Jahreswechsel | `testNumberBeforeTheYear…`, `testStoreCountsNumberSlashYear…`, `testAmbiguousNumberIsAskedOnce…` |
| R2 | Übersicht: „nach Zahltag“ bei Eingang und Skonto. CSV: Spalte „Rechnungsdatum“ und ein Satz, warum die Summen abweichen können. Acht Sprachen | `testOverviewAndCSVSayWhichDateCounts` (prüft Deutsch) |

- **Berichtigter Test:** `testAfterTheTermMarkPaidTakesTheFullAmount` hielt das alte Verhalten fest (nach der Frist immer voller Betrag). Er heißt jetzt `testAfterTheTermTheAppStillAsks` und verlangt die Rückfrage.
- **Geprüft unter Linux:** 134 Tests, 0 Fehler. 20 000 Zufallsrechnungen samt den neuen Auswahlen in Python nachgespielt: 0 Abweichungen. 5 081 Belege: 0 Abweichungen bei den Beträgen; nach den amtlichen Regeln 0 ungültig. Gegenprobe: 6 Änderungen zu M1 und R1 einzeln verfälscht, jedes Mal scheitert ein Test; für R2 nicht gemacht.
- **Nicht geprüft:** Das Zahlungsblatt, die Nummernfrage und die Datumsfelder sind nur gelesen und auf Schreibweise geprüft. Neu im Fotosatz: `27-skonto-frage` und `28-uebersicht`; die Nummernfrage hat kein Foto.
- **Rest zu R1:** behoben, siehe R3 in Nachtrag 3.

## Nachtrag 1: Skonto beim Zahlungseingang (Stand `136255d8d`, Knöpfe seit Nachtrag 2 geändert)
- **In der Frist:** „Als bezahlt markieren“ und „Zahlung erfassen“ bieten den Betrag mit Abzug an. Kommt genau dieser Betrag, gilt die Rechnung als „bezahlt mit Skonto“; nichts bleibt offen oder wird überfällig.
- **Zu spät oder anderer Betrag:** Das Zahlungsblatt fragt „Als Skonto anerkennen“ oder „Rest bleibt offen“. Ein offener Rest lässt sich unter „Zahlungen“ später noch anerkennen.
- **Getrennt ausgewiesen:** Übersicht (Skonto des Jahres, Netto und Steuer je Satz) und drei neue Spalten am Ende der CSV. „Eingegangen“ zählt nur echtes Geld. PDF und XRechnung der gestellten Rechnung bleiben unverändert.
- **Schlussrechnung:** Skonto rechnet vom Rest. Ein mit Skonto bezahlter Abschlag gilt als bezahlt und wird mit dem gestellten Betrag abgezogen. **Storno:** kein Skonto in Übersicht und CSV. **Teilzahlungen** zählen mit, wenn alle in der Frist kamen. **Rückgängig oder gelöschte Zahlung:** Der Abzug verfällt.
- **Tests:** 10 neue in `SkontoZahlungTests`, darunter 400 Zufallsfälle, unter Linux ohne Fehler. Gegenprobe: 11 Änderungen einzeln verfälscht, bei 10 scheitert mindestens ein Test, bei der elften (Aufteilung nach Netto statt Brutto) bricht der Testlauf mit einem Programmfehler ab.
- **Zufallsvergleich:** 20 000 Rechnungen mit bis zu drei Zahlungen, in Python unabhängig nachgespielt: 9 578 mit Skonto, 0 Abweichungen bei bezahlt + Skonto + offen = Rechnungsbetrag, je Steuersatz und in der CSV.
- **Danach erneut geprüft:** 128 Tests unter Linux, 0 Fehler (118 bisherige und die 10 neuen); 5 110 Zufallsbelege, 0 Abweichungen, 0 ungültig nach den amtlichen Regeln; Bauer-Skript wieder 23 Beispiele und 17 Grenzfälle gültig, 13 gesperrt. Die Knöpfe und Rückfragen selbst sind nur gelesen und auf Schreibweise geprüft; dafür gibt es keinen eigenen Test.

## Was für N1–K10 geprüft ist und was nicht
- **Cent-Vergleich (Linux, App-Code):** 15 702 Zufallsbelege aus 4 640 Aufträgen (Skonto, 0 %, § 13b, § 19, gemischte Sätze, Rabatt, Abschlag, Schlussrechnung, Storno, Zeitraum, neu gesetztes Datum), in Python nachgerechnet: 0 Abweichungen zwischen Nachrechnung, App-Summe, Summenblock und XML. Auch Skonto-Abzug und Restbetrag sind im PDF-Satz und in der XML gleich.
- **Grenze:** „PDF“ heißt hier Summenblock und Zusatzsätze, aus denen das PDF entsteht. Das fertige PDF gibt es nur auf dem Mac; dafür sind Tests geschrieben, aber noch nicht gelaufen.
- **Amtliche Regeln:** 463 dieser Belege nach Schema, EN 16931 und XRechnung geprüft (beiliegendes KoSIT-Regelwerk): 0 ungültig. Das Bauer-Skript: 23 Beispiele und 17 Grenzfälle gültig, 13 Grenzfälle gesperrt, alle Gegenproben zu Recht abgelehnt. Bei Belegen ohne Leistungsdatum erscheint nur der Hinweis BR-DE-TMP-32 (Stufe „information“).
- **Tests unter Linux gelaufen:** 118, 0 Fehler: 22 neue (`NachpruefungTests`), 65 aus vier vorhandenen Testdateien, 31 aus `BillingStoreTests` und `FeinschliffTests` (dort 10 Tests weggelassen, die iOS brauchen). `NachpruefungBlattTests` (10 neue Tests) braucht iOS und ist noch nirgends gelaufen; nur die Textteilung daraus wurde einzeln ausgeführt.
- **Gegenprobe:** für N3, N4, N5, N6, K1, K2, K4, K9, K10 die Änderung je einmal zurückgenommen: der zugehörige Test scheitert jedes Mal. Für N1, N2, K3, K5–K8 ist das nicht nachgewiesen.
- **Ansichten:** ohne SwiftUI auf Linux nur auf Schreibweise geprüft und gelesen, auch die der letzten vier Commits; dort kein Übersetzungsfehler gefunden. Die Rechen- und Listenteile dieser Commits sind auf Linux übersetzt.
- `check_strings.py`: Übersetzungen OK (8 Sprachen). Kern, Proxy und gemeinsame Skripte unverändert.

## Punkte
| Punkt | Änderung | Test |
|---|---|---|
| N1 | Beispiel-Ergebnis nur noch in der Entwicklerfassung für Bildschirmfotos. Sonst meldet der Kern „nicht eingerichtet“, es gibt kein Ergebnis. „Übernehmen“ schreibt ein Beispiel nie in eine Rechnung | `testOwnPhotoNeverGetsTheSampleResult` |
| N2 | `C617.1` ergänzt; Geräte-Kennung war schon da | `testPrivacyManifestNamesFileDates` |
| N3 | Feld Skonto (Prozent, Tage) bei den Angaben; Satz im PDF, `#SKONTO#TAGE=…#PROZENT=…#` in der XRechnung. Ohne Skonto wie bisher. Nur in der Notiz: Hinweis vor dem Senden, und die XML sagt nicht mehr „ohne Abzug“ | `testSkonto…` (4), `testWithoutSkonto…`, `testCopyKeeps…`, `testPDFNamesSkonto` |
| N4 | Jeder Satz in Spalte und Summe, auch „0 %“ mit Satz zu § 12 Abs. 3 UStG, „§ 13b“, „§ 19“ | `testEveryTaxRateIsInTheSums`, `testPDFShowsZeroRate…` |
| N5 | Neuer Abschlag ohne Tag im Angebot: „noch nicht erbracht“ in PDF und XML, umschaltbar auf ein Datum | `testPartialBeforeTheWork…`, `testPDFSaysThatTheWork…` |
| N6 | Rückfrage vor dem Senden: „Auf heute setzen“ oder „Datum behalten“; die Frist rückt gleich lang mit | `testOldDraft…`, `testOldOffer…` |
| K1 | Angebot mit gesendetem Abschlag nicht löschbar, der Grund wird genannt | `testOfferWithASentPartialStays` |
| K2 | CSV ohne Entwürfe | `testCSVHoldsNoDrafts` |
| K3 | Storno-XML ohne „Zahlbar“, Fälligkeit und IBAN | `testStornoFileAsksForNoPayment` |
| K4 | Prüfliste kennt alle je vergebenen Nummern, auch aus einer beschädigten Datei | `testNumbersFromADamagedFile…`, `testOwnTakenNumber…` |
| K5 | Löschtext nennt die letzte Nummer; „Alle Rechnungen sichern“ als ZIP | `testArchiveHolds…`, `testDeletingNames…` |
| K6 | Eigenes Format läuft weiter („2026/17“ → „2026/18“, im neuen Jahr „2027/1“) | `testOwnNumberFormat…`, `testStoreContinues…` |
| K7 | Zeitraum „von/bis“ in PDF und XML | `testServicePeriod…`, `testPDFNamesTheServicePeriod` |
| K8 | Lange Positionen und Notizen laufen über Seiten | `testVeryLongTexts…`, `testSplitKeeps…` |
| K9 | Angebot braucht Betrieb und eine Position | `testEmptyOfferIsNotReadyToSend` |
| K10 | Briefkopf des Angebots wechselt mit der Steuer | `testSentOfferChangesItsLetterhead…` |

In vorhandenen Tests geändert: zwei CSV-Tests kennzeichnen ihre Rechnungen jetzt als gesendet (Folge von K2); die Zahl der Beispiele stieg von 17 auf 23, die der Grenzfälle von 22 auf 30. Nichts entfernt oder abgeschwächt.

## Entscheidungen
- Skonto rechnet vom noch offenen Betrag, bei der Schlussrechnung also vom Rest. Storno übernimmt es nicht, eine Kopie schon. Gesperrt wird nur Skonto, das länger läuft als das Zahlungsziel oder leer ist.
- Die Datumsfrage kommt auch bei Angeboten und beim Teilen. „Schon verschickt“ nennt das alte Datum nur. Rechnungsnummer und Leistungsdatum bleiben.

- Gefragt wird nur bei vereinbartem Skonto und einem Rest bis zu einem Zehntel des Rechnungsbetrags (oder bis zum vereinbarten Abzug, wenn der höher ist). Fehlt mehr, ist es eine Teilzahlung und der Rest bleibt ohne Frage offen.
- Die Jahressumme zählt Skonto nach dem Zahltag, die CSV steht in der Zeile der Rechnung (Jahr des Rechnungsdatums).

## Offen
- **Steuerberater:** Wortlaut „noch nicht erbracht“, Skonto-Satz und 0-%-Satz zeigen, dazu die neuen CSV-Spalten und den Abzug eines mit Skonto bezahlten Abschlags in der Schlussrechnung.
- Abschlags-Entwürfe von vor diesem Stand behalten ihr automatisches Datum. Eine alte gesendete Rechnung ohne abgelegte Datei wird mit den neuen Zeilen neu erzeugt.
- Für das Skonto-Feld, Zeitraum und Datumsfrage gibt es noch keine eigenen Bildschirmfotos.
- Beim Inhaber: ZUGFeRD (P7), echtes KI-Foto (P8), Name und E-Mail auf der Datenschutzseite.
