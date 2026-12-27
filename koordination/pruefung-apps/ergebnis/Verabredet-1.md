# Verabredet (PlanDuo), Lauf 1: Ergebnis des Bauers

## Stand
- App-Zweig `claude/partnersuche-leitbild`: `ee1e0619a`. Prüfzweig `claude/pruef-verabredet1`: `900c2752b` (gleicher App-Stand, nur Prüf-Einstellungen anders).
- Kern, Proxy und gemeinsame Skripte sind unverändert.

## Prüflauf
- Mac des Inhabers, `900c2752b`: gebaut, alle Tests grün. Das hat die Koordination gemeldet; der Bauer hat dieses Protokoll nicht selbst gesehen.
- GitHub-Testlauf 52180526310: nie gestartet, die Koordination bricht ihn ab. Der volle GitHub-Testlauf steht aus.
- Vorab unter Linux: Regeln und Speicherung mit 24 der neuen Tests. 23 grün; der Test zur iCloud-Sicherung (N10) kann nur auf Apple-Geräten gelingen.
- Gegenprobe unter Linux: neun Änderungen einzeln zurückgenommen (N2, N3, N5, N6, N12), jedes Mal scheiterte ein passender Test. Für N1, N7 bis N10 und N13 gab es keine solche Gegenprobe.
- `scripts/check_strings.py`: Übersetzungen OK, 8 Sprachen.
- Fotosatz: Lauf 52183833702 angefordert am 27.12., 22:50 UTC. **Noch keine Fotos eingesammelt oder angesehen.**

## Je Punkt (neue Tests in `Apps/Verabredet/Tests/FunktionTests.swift`)
| Punkt | Änderung | Test |
|---|---|---|
| N1 | Datenschutz-Datei nennt auch Datei-Zeitstempel (C617.1) | `testPrivacyFileNamesBothReasons` |
| N2 | Zeitzone je Stadt für Anzeige, Auswahl, Woche, Teilen und Erinnerung. Geht die Uhr des iPhones anders, steht „Ortszeit in Wien“ dabei | `CityTimeTests` (5): Wien/London, beide Tage der Zeitumstellung, Reise, Erinnerung |
| N3 | Rückfrage bei möglichem Nachnamen. Straße mit Hausnummer, Postleitzahl mit Stadt und kürzere Rufnummern werden vor dem Zeigen angehalten. Der Satz „nie ein Nachname“ ist weg | `VisibleFieldTests` (5) |
| N4 | Versprechen auf drei Tipps geändert (Soll, Store-Texte, Vorstellung), Bedienung gleich | kein Test, nur Text |
| N5 | Alter Tag für Tag; 29. Februar zählt ab 1. März. Reicht das Geburtsjahr nicht sicher, fragt die App vor dem Hauptbereich nach dem genauen Datum; unter 18 bleibt sie zu. Zusage, Gespräch, Foto-Prüfung und Foto-Rat prüfen ebenfalls | `ExactAgeTests` (6): heute, morgen, 29. Februar, 17, ohne Datum |
| N6 | eigener Stand „zurückgezogen“ statt „vergeben“ | `testAWithdrawnRequestDoesNotSayTaken` |
| N7 | „Nicht verglichen: Foto 4, 5“ bei „Ich“, im Ergebnis und in der Vorschau | `testPhotosBeyondTheThirdAreNamedAsNotCompared` |
| N8 | eigene Fehlerseite: dieselben Bilder noch einmal oder eigenes neues Selfie | `testAfterAFailureTheOwnCheckStartsAgain` (prüft die Regel, nicht die Bedienung) |
| N9 | Beispiel vor dem Tipp angekündigt, nur gezeichnete Musterfotos, Beispieltext passt zu ihnen | `testExampleUsesSamplePhotosOnly` |
| N10 | Daten, Fotos und gemerkte Ergebnisse von der iCloud-Sicherung ausgenommen, im Datenblatt genannt | `testLocalDataStaysOutOfTheBackup` |
| N11 | Hilfe, Datenschutz, Vorstellung und Store-Texte angeglichen; FR und PT siezen | kein Test, Durchsicht |
| N12 | Hinweis mit „Noch einmal“, wenn Speichern scheitert | `testFailedSavingIsNoticedAndCanBeRepeated` |
| N13 | Hinweis auf ein zugesagtes Treffen zur gleichen Zeit, vor Anfrage und Zusage | `testTwoMeetingsAtTheSameTimeAreAnnounced` |

## Entscheidungen
- N3: Bei Nachnamen fragt die App nur nach, weil sie ihn nicht sicher erkennen kann. Adressen und Nummern hält sie an, erkennt aber nicht jede.
- N5: neue Seite für das genaue Geburtsdatum, nur für Personen, die in diesem Jahr 18 werden. Wer ein falsches Datum bestätigt, kommt nur durch Löschen und neues Laden der App weiter.
- N10: Antworten vom Start (auch das Geburtsjahr) und Einstellungen können weiter in der eigenen Sicherung stehen. Das steht so in den Texten.
- N13: Beim Vorschlagen eines eigenen Plans warnt die App nicht, erst vor der Zusage.

## Offen
- Fotosatz abwarten, einsammeln, alle Bilder ansehen. Neu ist `01c-geburtsdatum`.
- Voller GitHub-Testlauf nach der Funktions-Prüfung.
- „Abbrechen“ während der Auswertung öffnet weiter die Kamera des Kerns. Das Ergebnis wird verworfen, und die App bietet „Noch einmal prüfen“ an. Ganz lösen lässt es sich nur im Kern.
- Übersetzungen sind nicht von Muttersprachlern geprüft.
- Name, Anschrift und E-Mail des Anbieters (Inhaber).
- Ohne Server bleiben alle anderen Personen Beispiele; Meldungen liest niemand.
