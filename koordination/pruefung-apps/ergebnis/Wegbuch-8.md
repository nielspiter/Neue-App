# Wegbuch (Kilovia), Lauf 8: N6, N7, k19 (28.12.2026)

**Stand:** `claude/fahrtenbuch-leitbild`, Commit `830f5c8635ff127dedc4407519bb27ad18d6633f`.
**Prüflauf:** `claude/pruef-wegbuch8`, Commit `0729bf6511d8882b36a97cc5f5e8ad80acc33280`. CI 52277051888, Fotosatz 52277051247, beide gestartet, Ergebnis offen.
**Ältere Läufe:** 52219771111 ist abgebrochen; vorher nachgesehen, sein App-Bau wartete noch. 52219770799 läuft weiter.
**Lokal (Linux):** 183 Tests in Berlin, New York und Indien. Rot ist nur `testPdfContainsData` (Ersatz ohne PDF). In New York und Indien war dazu ein neuer Test rot, weil sein Vergleichsdatum in Berliner Zeit stand; berichtigt und nur dieser Test in allen drei Zonen wiederholt. 16 weitere Tests laufen nur auf dem Mac.
**Nicht übersetzt:** Die geänderten Ansichten sind nur auf Schreibfehler geprüft (`-parse`).

## Änderungen
| Punkt | Änderung | Test |
|---|---|---|
| N6 | Weicht der Tacho einer Fahrt deutlich von der Messung ab, heißt es „Alle Fahrten eingeordnet“ und „1 Unterschied zum Tacho prüfen“, nie „lückenlos“, auch in späteren Monaten. „Fahrt prüfen“ mit beiden Kilometerzahlen öffnet die Fahrt. Der Bericht öffnet eine einzelne Fahrt ebenfalls direkt | `testDeviatingTripKeepsTheBookFromBeingWhole` (40, 8 und 0 km vergessen, dazu der Folgemonat) |
| N7, Wortlaut | Kann es ein Messfehler sein, steht „Der Tacho zeigt 10 km mehr. Eine vergessene Fahrt oder nur eine Messabweichung.“ statt „Hier fehlen 10 km“. Der Knopf „Klären“ führt zur Seite mit allen Möglichkeiten | `testDoubtfulGapCanBeCheckedAndIsNotCalledMissing` (330 km mit 8, 10, 15 km mehr) |
| N7, Grenze | Bestätigen bis etwa 1 km plus 3 %, höchstens 10 km. Aus der Lücke wird ein geprüfter Unterschied, die gefahrenen Kilometer bleiben gleich. Rückgängig stellt die Lücke wieder her | derselbe, `testOnlySmallDifferencesCanBeChecked` |
| N7, Wege | „Vergessene Fahrt nachtragen“ und „Stand berichtigen“ stehen daneben, dazu „Tragen Sie nur Fahrten nach, die es wirklich gab.“ | nur gelesen |
| k19, Summe | „3 Messabweichungen geprüft, zusammen +12 km“ im Bericht (Monat und Jahr), im Eingang, im Kopf des PDF und als Zeile ohne Zahl in der Tabelle | `testManyCheckedDifferencesAreAddedUp` (PDF nur am Text) |
| k19, Grenze | Ist die Summe im Monat oder Jahr zu groß, bleibt „Summe der Unterschiede prüfen“ stehen, auch in PDF-Kopf und Tabelle, und „Alles im Buch“ erscheint nicht | derselbe: 360-mal 2 km Prüfpunkt, zwölfmal 10 km bei je 1.000 km keiner |
| Prüfliste | „Alles im Buch“ nur, wenn sie in jedem Monat und jedem Jahr leer ist, samt Kennzeichen | `testWholeBookMeansEveryCheckListIsEmpty`, `testMissingPlateIsNamed` |

## Zufallsfolgen
129 Bücher mit je 45 Schritten: Fahrten, vergessene Fahrten, Vertipper, Ändern, Löschen, Bestätigen, Standort misst 0 bis 3 % zu wenig. Verglichen wurden Eingang, alle Monate, alle Jahre, PDF-Kopf und Tabelle; ein Widget hat die App nicht.
- 831-mal „Alles im Buch“, davon 597-mal mit Bestätigung. **Nie** nannte eine Prüfliste dann noch etwas.
- Die ersten 76 Bücher enthielten keinen Fall mit zu großer Summe. Danach kamen Bücher mit täglich 1 km Fehlbetrag dazu; in den letzten 50 Büchern trat der Fall 32-mal auf.
- Fest im Test laufen 3 Bücher (47 Sekunden unter Linux), größere Läufe über `WEG_BOOKS`.
- Die großen Läufe liefen vor der letzten kleinen Änderung (vorsichtiger Wortlaut für einen früheren Monat); danach lief nur der feste Teil.

**Gegenprobe:** sieben Stellen einzeln zurückgenommen, zu jeder wird ein Test rot. „N6 im ganzen Buch“ blieb zuerst grün; dafür kam der Fall im Folgemonat dazu.

## Alte Tests
Erwartungen unverändert. Zwei Tests und die Hilfsfunktion der Zustandstabelle bekommen ein Kennzeichen, weil ohne dieses die Prüfliste nicht leer ist.

## Entscheidungen
- **Grenze für die Summe: 1 km plus 3 %, nicht 2 %.** Einzeln sind 3 % erlaubt; mit 2 % im Jahr bekäme jeder, dessen Standort dauerhaft 2,5 % zu wenig misst, trotz erlaubter Bestätigungen einen Prüfpunkt. **Folge:** Wöchentlich 5 km (255 von rund 12.600 km im Jahr) bleiben ohne Prüfpunkt, die Summe steht aber da. Unbestätigte Unterschiede behalten 2 %.
- **Kennzeichen:** Wer keines eingetragen hat, sieht nie „Alles im Buch“, sondern „Kennzeichen eintragen“. Das folgt wörtlich aus „nur bei leerer Prüfliste“.
- **„Fahrt nachtragen“ fehlt, wenn der Tacho weniger zeigt als die Fahrten.** Dort wäre es eine Aufforderung, eine Fahrt zu erfinden.
- Unterschiede zwischen 2 und 3 % über 10 km lassen sich nicht bestätigen, die Seite zeigt aber auch dafür beide Wege.

## Offen
- Ergebnis beider Läufe, Fotos einsammeln und ansehen, besonders 33 bis 43. Neu: 40 abweichende Fahrt, 41 Messfehler möglich, 42 Klären, 43 Summe im Bericht.
- **Eine Fahrt mit richtigem Tacho, aber schlechter Messung** (Tunnel, Standort aus) lässt sich nicht als geprüft bestätigen. Sie hält „Alles im Buch“ dauerhaft zurück, wie ein Widerspruch.
- **Misst der Standort zu viel** und sind die Stände schon gerechnet, meldet die App weiter „Tachostand passt nicht“ (330 gerechnet, Tacho 320). Bestätigen geht dort nicht. Das war vorher ebenso.
- Sehr viele Bestätigungen kosten Rechenzeit: 360 im Jahr brauchten für den Eingang 1,2 Sekunden, ohne Optimierung unter Linux. Auf dem iPhone nicht gemessen.
- k18 (E-Mail-Adresse auf der Hilfeseite) ist Sache des Inhabers.
