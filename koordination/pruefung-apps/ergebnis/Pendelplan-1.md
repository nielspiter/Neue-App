# Pendelplan (Alternio), Lauf 1 der Mängelbehebung – 28.12.2026

**Stand:** App-Zweig `claude/eltern-leitbild`, `cbd6072af877ff9a83198474f345fbdb2600998a`
(davor Kern-Änderung N5: `2937236bb8a0cabc16895ff62481c88ee0a48842`, Ausgang 1131d7494).
**Prüfzweig:** `claude/pruef-pendelplan1`, `366d47b8a8455c6151dd15ffc898e584b3cb5964` (nur Rechner-Art, Zeitgrenze, App-Liste anders).
**Prüflauf (Bau, Tests):** CI Nr. 4306, https://github.com/nielspiter/Neue-App/actions/runs/52196635386
**Voller Fotosatz:** Nr. 1120, https://github.com/nielspiter/Neue-App/actions/runs/52196659640
Beide waren bei Übergabe gestartet, Ergebnis nicht abgewartet.

**Was hier schon lief (Linux):** die 13 Rechen-Tests aus `NachpruefungRechnungTests` ohne Fehler, Schreibprüfung (Syntax) aller Swift-Dateien,
`check_strings.py`, `schulferien.py --check`. **Noch nie übersetzt oder gelaufen:** alle geänderten Ansichten und die 10 Tests aus
`NachpruefungTests` sowie der Kern-Test; das zeigt erst der Prüflauf. Die Tests wurden nicht eigens gegen den alten Stand laufen gelassen
(die meisten übersetzen dort gar nicht, weil sie neue Teile benutzen).

## Mängel
| Punkt | Änderung | Test |
|---|---|---|
| N1 | `PrivacyInfo.xcprivacy`: Dateizeit mit Grund C617.1 | `testPrivacyManifestNamesBothReasons` |
| N2 | Beispielbrief nur noch im Testbau mit `-shotScan YES`. Ohne Dienst meldet die App in 8 Sprachen, dass keine Auswertung möglich ist und nichts verschickt wurde; der Kern zählt den Versuch nicht. Übertragungs-Satz nur nach echter Übertragung | `testWithoutServiceThereIsNoSampleResult`, `testTransferNoteOnlyAfterTransfer` |
| N3 | Neuer Plan gilt ab wählbarem Tag, vorbelegt nächster Wechsel (heute zählt mit). Früherer Beginn: Zahl der Nächte und Bestätigung. Gleicher Rhythmus läuft ohne Verschiebung weiter (abschaltbar) | `testNewRhythmStartsAtTheNextChangeover`, `testPresetBeginning`, `testSameRhythmKeepsItsOrder`, `testEarlierBeginningCountsChangedNights`, `testEarlierPlanAsksFirst` |
| N4 | Notizen (auch „pünktlich/verspätet“) im Bericht standardmäßig aus, zwei Schalter, jedes Mal neu. Große Vorschau zeigt alle Seiten Wort für Wort. Kalenderdatei ohne Notizen | `testNotesOnlyLeaveWhenChosen`, `testCalendarFileUsesThePlaceOfTheDay` |
| N5 | Kern: Ordner der gespeicherten Ergebnisse nicht in der Geräte-Sicherung (eigener Commit) | `ResultCacheBackupTests` |

## Kleine Punkte
| Punkt | Änderung | Test |
|---|---|---|
| K1 | `Expense.parts` ist die einzige Stelle für Anteile, ganze Cent | `testPartsAndBalanceAgreeToTheCent`, `testAmountsAreWholeCents` |
| K2 | Beleg ohne Datum: Tag muss gewählt werden, sonst kein Sichern | `testReceiptAsksForMissingDayAndForeignAmount` |
| K3 | Fremde Währung: Betrag leer, Warnung auch im Bogen | derselbe |
| K4 | Ferienteilung, Bundesland, eigene Ferien gelten ab heute. Beispiel der Nachprüfung (NRW, 7/7, Jan–Aug 2027): ab 1.7. eingeschaltet 123:120, vorher rückwirkend 117:126 | `testHolidaySplitStartsToday` |
| K5 | Es zählen nur Nächte, die wirklich wechseln, genauso viele kommen zurück; Bogen nennt die Zahl | `testNewYearSwapGivesBackThreeNights`, `testEverySwapIsBalanced` (ganzes Jahr) |
| K6 | Hinweis bei der Kalenderdatei (Plan und Bericht) | `testHintsAreClearInEveryLanguage` |
| K7 | Bericht sagt, dass „offen“ nur den Zeitraum zählt | `testReportSaysThatTheBalanceCoversThePeriod` |
| K8 | Termine über mehrere Tage; letzter Tag aus dem Titel gelesen und änderbar | `testLastDayIsReadFromTheTitle`, `testEventCoversAllItsDays` |
| K9 | Handywechsel ohne eigene Datei = alles weg: Profil (8 Sprachen), Hilfeseite (DE, EN) | `testHintsAreClearInEveryLanguage` (nur App-Text) |
| K10 | Store-Texte in 8 Sprachen: Häuserreihe, Nest als Zusatz; Längen eingehalten | `testStoreTextsMatchTheApp` |
| Alte Daten | neue Felder sind freiwillig, alte Dateien rechnen gleich | `testOlderDataReadsWithoutLoss` |

## Schulferien
Alle 13 offenen Länder für Januar 2027 bis Sommer 2028 verglichen: (a) Tabelle `openpotato/openholidaysapi.data` Zeile für Zeile, (b) Suchauszüge der
KMK-Tabellen 2026/27 und 2027/28. Bremen zusätzlich mit der Ferienverordnung, Hamburg (Frühjahr, Mai 2027) mit hamburg.de.
Alle Ferienzeiten stimmten. Ergänzt wurden nur einzelne freie Tage: BW 25.3.2027 und 13.4.2028, BE 7.5.2027 und 26.5.2028, SN 7.5.2027,
MV 18.2.2028 (`testSingleDaysFromTheSecondCheck`). Sie sind zu kurz für die Teilung und ändern keine Nacht.
Grenze: kmk.org und die Länderseiten waren gesperrt, das amtliche Original hat niemand geöffnet.

## Entscheidungen
- Auf der Fehlerseite ohne Dienst kein neuer Weg zur Handeingabe; der Text verweist darauf.
- Schon zugestimmte alte Tausche werden nicht nachgerechnet, sie bleiben wie vereinbart.
- Gleicher Rhythmus: Reihenfolge läuft voreingestellt weiter, weil sonst eine neue Uhrzeit die Wochen verschöbe.
- Englisch „2/5“ ist mehrdeutig: Es gilt der nähere Tag.
- Rezept des Vermittlungs-Dienstes nicht geändert; der letzte Tag steht dort schon im Titel.
- Ort in der Kalenderdatei je Tag nach dem dann gültigen Plan.

## Offen
- N5: Dateischutz und Löschen abgelaufener Ergebnisse im Kern nicht gemacht (nicht beauftragt). Die Kern-Änderung wirkt auf alle Apps.
- Spätere Korrekturen in der mitgelieferten Ferien-Datei können bei eingeschalteter Teilung auch vergangene Nächte ändern.
- Übersetzungen FR/ES/IT/PT/NL/PL nicht von Muttersprachlern gelesen.

## Vor dem Hochladen
- **Adresse des Vermittlungs-Dienstes setzen.** Ohne sie ist die Foto-Auswertung, Teil von Plus, nicht nutzbar.
- Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite sind noch Platzhalter (Inhaber).
- Ferien am amtlichen Original (KMK oder Land) gegenlesen, soweit gewünscht, je Land:
  - BW: Gründonnerstag 13.4.2028 im KMK-Auszug undeutlich zugeordnet; Rest durch beide Quellen gedeckt.
  - BB, HB, HE, NI, RP, SL, SN, ST, TH: beide Quellen stimmen überein, Original nicht geöffnet.
  - HH: Weihnachten 2026 (21.12.–1.1.), 29.1.2027 und Sommer 2027 nur durch Quelle (a) eindeutig, KMK-Auszug verschoben.
  - MV: für allgemeinbildende Schulen gedeckt; berufliche Schulen haben andere Zeiten, die App nennt nur die allgemeinen.
  - SH: Inseln und Halligen haben eigene Sommer- und Herbstzeiten, die App kennt nur das Festland.
