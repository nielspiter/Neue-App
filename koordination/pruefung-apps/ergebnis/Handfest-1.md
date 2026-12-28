# Handfest (Metriva): Nachbesserung 1 (N1–N6, K1–K10) nach der Nachprüfung vom 28.12.

**Stand:** Zweig `claude/handfest-erechnung`, Commit `399f0523793580c7e9c5c4497ecb1d678e1b04dd` (M1, R1, R2; davor Skonto-Zahlung `136255d8d87156599dd859017fc05d01a393c2e5`, N1–K10 `65e8e623765bc71e8395538e1cdea414f7a933cd`).
**Prüfzweig:** `claude/pruef-handfest3`, Commit `c60cc03ed510e08684b1c40994c4cf182d6d6419`, gebaut aus genau diesem Stand.
**Läufe:** Bau und Tests [52215147244](https://github.com/nielspiter/Neue-App/actions/runs/52215147244), voller Fotosatz [52215146472](https://github.com/nielspiter/Neue-App/actions/runs/52215146472). Beide am 28.12. gestartet, das Ergebnis wurde nicht abgewartet. **Ob die ganze App baut und die Tests durchlaufen, ist offen.**
Die Läufe 52212204951 und 52212204100 (`claude/pruef-handfest2`) wurden abgebrochen: In beiden wartete der App-Bau noch auf einen Mac, es gab also keine Bau- oder Testfehler zum Mitnehmen.

## Nachtrag 2: M1, R1, R2 aus der Nachprüfung
| Punkt | Änderung | Test |
|---|---|---|
| M1 | War Skonto vereinbart, fragen „Als bezahlt markieren“ und „Zahlung erfassen“ immer, auch nach der Frist: voller Betrag, mit Skonto oder anderer Betrag, dazu der Zahltag. Nichts ist vorausgewählt. Vorschlag für den Zahltag mit Skonto: heute, nach der Frist ihr letzter Tag. Auch ein stehen gebliebener Rest wird nicht mehr still als Geld gebucht. Der Zahltag jeder Zahlung ist unter „Zahlungen“ änderbar | `testAfterTheTermTheAppStillAsks`, `testARemainingRestIsAskedToo`, `testThePaymentDateCanBeChangedLater` |
| R1 | Kommen beide Zahlen als Jahr in Frage, entscheiden die früheren Nummern: nach „25/26“, „26/26“ folgt „27/26“. Hilft das nicht, fragt die App einmal („Weiter mit 27/26“ oder „26/27“) und merkt sich die Antwort. Keine doppelte Nummer: 8 Anfangsnummern, beide Antworten, je 60 Rechnungen über den Jahreswechsel | `testNumberBeforeTheYear…`, `testStoreCountsNumberSlashYear…`, `testAmbiguousNumberIsAskedOnce…` |
| R2 | Übersicht: „nach Zahltag“ bei Eingang und Skonto. CSV: Spalte „Rechnungsdatum“ und ein Satz, warum die Summen abweichen können. Acht Sprachen | `testOverviewAndCSVSayWhichDateCounts` (prüft Deutsch) |

- **Berichtigter Test:** `testAfterTheTermMarkPaidTakesTheFullAmount` hielt das alte Verhalten fest (nach der Frist immer voller Betrag). Er heißt jetzt `testAfterTheTermTheAppStillAsks` und verlangt die Rückfrage.
- **Geprüft unter Linux:** 134 Tests, 0 Fehler. 20 000 Zufallsrechnungen samt den neuen Auswahlen in Python nachgespielt: 0 Abweichungen. 5 081 Belege: 0 Abweichungen bei den Beträgen; Ergebnis nach den amtlichen Regeln: REGELN. Gegenprobe: 6 Änderungen zu M1 und R1 einzeln verfälscht, jedes Mal scheitert ein Test; für R2 nicht gemacht.
- **Nicht geprüft:** Das Zahlungsblatt, die Nummernfrage und die Datumsfelder sind nur gelesen und auf Schreibweise geprüft. Neu im Fotosatz: `27-skonto-frage` und `28-uebersicht`; die Nummernfrage hat kein Foto.
- **Rest zu R1:** Endet eine Nummer ohne Jahr zufällig auf die Jahreszahl (etwa „A-12-26“ als 26. Beleg), hält die App die 26 weiter für das Jahr und macht mit „A-13-26“ weiter. Die Nummer bleibt einmalig.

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
