# Startbahn (Avinota): Ergebnis Runde 8

- Zweig `claude/flugtracker-leitbild` · Code-Stand `32f3eb2b2b3990561d157bf4f7160c371e2ceec4`, danach nur Fotos: `314143cc0063e78cdcfe2b7cd88b6844ff9226ae`
- Bau und Tests: Lauf 51622781364, grün, 83 Tests, 0 Fehler, Prüfstand `9c8ccb3cf84f27243b1557808041303280884d82` (App-Ordner und `Packages` gleich; anders nur Prüf-Einstellungen für den Mac-Lauf).
- Fotos: Lauf 51622947205, derselbe Prüfstand, voller Satz mit 53 Bildern unter `docs/screenshots/Startbahn-*.jpg`, alte Bilder der App ersetzt. Angesehen: alle in diesem Lauf veränderten Bilder und alle Fälle unter „Rechte“; die unveränderten in den Läufen davor.
- Davor: CI 51525067005 rot (ein Ausdruck war dem Übersetzer zu lang, behoben), 51534305141 und 51563196743 grün (je 83 Tests); Fotos 51525211187 (Mac ausgefallen, eigener Lauf, abgebrochen), 51534633830 und 51563368684 grün (daran Mängel gefunden).

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O12 Ausführende Airline | umgesetzt | Bei Flügen in die EU von außerhalb fragt die App „Wer hat den Flug durchgeführt?“. Ohne Antwort weder Zusage noch „gilt nicht“, auch nicht in Liste, Summe und VoiceOver-Text; `testTheOperatingAirlineDecides`, `testOldFlightsStayReadable`; Fotos 4f, 9-, 12-wer-flog | – |
| O13 Vorverlegung | umgesetzt, Quelle offen | Mehr als 1 Stunde früher: „zählt wie eine Annullierung“, ohne Betrag; `testMovedForwardIsNotCalledPunctual`; Foto 4g | Urteil EuGH C-146/20 nur in Zusammenfassungen gelesen, Volltext von hier gesperrt. Vor dem Einreichen nachlesen |
| O14 Geschätzte Ankunft | umgesetzt | Steht als offene Frage da und zählt nicht zur Summe; `testEstimatedArrivalStaysAnOpenQuestion`; Foto 4e | – |
| O15 Umstieg bei großer Verspätung | umgesetzt | Bleibt stehen: „15 min zu kurz für 65 min Mindestumstieg“ oder „nicht mehr zu schaffen“; `testMissedConnectionStaysAndCountsTheMissingMinutes`; Fotos 2-verspaetet, 2-umstieg-geplatzt | – |
| O16 Blatt „Ändern“ | umgesetzt | Ankunft wird auch beim Wegwischen gesichert, Losfahren und Boarding rücken mit; `testArrivalFromTheSheet`, `testDayMovesWithTheNewDeparture` | Wischen nicht von Hand geprüft |
| O17 PrivacyInfo | umgesetzt | Datei-Zeitstempel eingetragen; `testPrivacyManifestIsComplete` | – |
| O18 Alles löschen | umgesetzt | `testDeleteAllLeavesNoKeyBehind` | – |
| D1 Bahn im Ernstfall | umgesetzt | Fehlender Rest gestrichelt und maßstäblich, dazu in Worten; `testShortRunwayIsToScale`; Fotos 2-, 9-, 10-, 12-verspaetet | – |
| D2 Blatt „Ändern“ im Stil der App | umgesetzt | Fotos 2d, 2e, 9-, 10-, 12-aendern, 3c | Uhrzeit-Auswahl selbst ist die von iOS |
| D3 Rechte-Seite | umgesetzt | Strecke klein, Ergebnis oder Frage allein groß, Entfernung ohne EU-Bezug entfällt; `testOnlyWhatMattersAndNoLooseDots`; Fotos 4b bis 4g | – |
| D4 Detail bei größter Schrift | umgesetzt | Halte als Zeilen unter der Bahn, kein loser Punkt; Foto 9-detail | – |

Beim Fotovergleich zusätzlich behoben: Zeilen unter „Ich“ bei größter Schrift; „1 / Stunde“ getrennt; Pfeil unter statt neben dem Text; Fotos ohne das Blatt (3c, 10-aendern) und ohne den Fall (12-wer-flog), sie warten jetzt darauf.

## Tests
72 → 83, neu 11, keiner gelöscht. Angepasst: `testUnknownAirlineAsksForItsSeat`, `testKnownAirlineBeatsOldAnswer`, der Test zur Zusage von Geld und die Eingabe-Hilfe nennen jetzt, wer geflogen ist (O12); `testNewDepartureCountsEverywhere` erwartet, dass Boarding mitrückt (O16).

## Auffällig
Leere Bilder beim ersten Start, nach frischem Start gefüllt: 12-fluege-klein und 2b-detail im gültigen Lauf, vorher auch 2-fluege, 2-umstieg-geplatzt. Die App lief weiter und wartete, kein Absturz; Ursache ungeklärt, auf einem echten iPhone nicht geprüft.

## Nicht geprüft
Echtes iPhone; VoiceOver gehört; Wischen und Uhrzeit-Auswahl von Hand; Kauf und Abo; zugestellte Mitteilungen; Übersetzungen durch Muttersprachler. Kern-Tests im Lauf übersprungen (Kern unverändert). Läufe auf Intel-Macs.

## Braucht den Inhaber
Kontaktangaben, Rechtsprüfung der Fluggastrechte-Texte (vor allem O13), Abo in App Store Connect, Freigabe.
