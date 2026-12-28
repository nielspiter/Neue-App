# Zeilenweise (ManuLinea) – Bau nach der Nachprüfung vom 28.12., Runde 2

**Stand:** Zweig `claude/uebersetzer-leitbild`, Commit `5451030c8ad82d4776de2c9816c5aa53e7e784b5` (davor eigener zweiter Kern-Commit `fd3e1f7346e132649684c9e657257d6924c4d79a`). Ausgangsstand war 5aff1c7a9.
**Prüfzweig:** `claude/pruef-zeilenweise2`, Commit `a76af6712d9df0b750dfe933653c86dd0c43be80`.
**Läufe auf GitHub:** Kern-Tests, Bau und App-Tests 52210943241; voller Fotosatz 52210946021. Beide sind gestartet, ihr Ergebnis steht noch aus. Die Läufe 52209031230 und 52208861067 sind abgebrochen; ihr App-Bau hatte noch nicht begonnen.

## Was hier schon lief und was nicht
- Unter Linux übersetzt und ausgeführt: die reine Logik mit `DoubtTests` (20, ohne PDF- und Foto-Teil) und `CorrectionTests` (19), ohne Fehler. `check_strings.py` ohne Fehler.
- Oberfläche, Kamera, Entwurf, PDF, Fotostreifen und alle Kern-Tests sind noch nie übersetzt oder gelaufen, auch die aus Runde 1 nicht. Der erste Bau kann rot werden.
- Dass die neuen Tests am alten Stand scheitern, ist nicht nachgefahren.

## Je Punkt
| Punkt | Änderung | Test |
|---|---|---|
| N1 | `Columns.swift`: Die genannten Ränder zeigen nur noch, ob auf gleicher Höhe eine Nachbarspalte steht. Getrennt wird in der Lücke. Ohne Nachbarn bleibt die ganze Breite. Ohne deutliche Lücke wird nichts abgeschnitten; markiert wird dann nur, was auch ohne Lage sicher passt | `testInaccurateEdgesNeverCutOffTheLine` (beide Ränder je bis 10 % daneben, 121 Fälle), `testLineWithoutANeighbour…`, `testNeighbourColumns…`, `testColumnsAreOnlySplit…`, `testStripOfAColumn…` |
| N2 | Kern: Auf dem iPhone bleibt die Frontkamera beim üblichen Winkel, gedreht wird nur bei der Rückkamera. iPad wie vorher | `testFrontCameraOfThePhoneIsNeverTurned` |
| Knopf „Foto drehen“ | Kern: `offersRotation`, Voreinstellung aus. In ManuLinea an: Das letzte Foto steht größer da und lässt sich vor dem Senden in Vierteln drehen. Auch die vierte Seite wartet jetzt auf „Auswerten“ | `testRotationIsOffUnless…`, `testQuarterTurnMovesThePicture`, `testRotateButtonIsSwitchedOn` |
| R1 | Von Hand geänderter Name gilt als entschieden | `testNameChangedByHand…` |
| R2 | Startseite und Mappen-Vorschau tragen „[?]“, mit Hinweis darunter, wenn sich die Stelle nicht eindeutig zeigen lässt | `testPreviewCarriesTheSigns` |
| R3 | Kann das iPhone den Entwurf nicht sichern, sagt die App es sofort. Fehlt beim Weiterlesen ein Foto, steht das im Hinweis | `testFailedDraftIsReported` |
| R4 | Seite löschen nimmt Lesung, nachträgliche Übersetzungen, Ausschnitte und Ausfuhren mit | `testDeletingAPageTakesEverythingWithIt` |

## Entscheidungen
- Zwischengespeicherte Übersetzungen nennen ihre Seite nicht. Beim Löschen einer Seite gehen deshalb alle; die Übersetzungen selbst stehen in der Mappe. Heute ist die Funktion aus.
- Reicht die Schrift mehr als 12 % weiter als genannt, gilt die Lage als unbekannt.
- Bei der Entfernungs-Messung bleibt das Hochformat wie in Runde 1.

## Offen
- **Am Gerät prüfen:** Rückkamera hochkant und quer in beide Richtungen; flach über dem Tisch, auch direkt nach Querhalten; Selfie hochkant auf iPhone 16 und 17 in einer Selfie-App; Knopf „Foto drehen“, auch in größter Schrift. Der Fotosatz zeigt den Knopf voraussichtlich nicht, weil er erst nach einer Aufnahme erscheint.
- **Flach über dem Tisch** kann das iPhone weiter die letzte erkannte Lage nehmen. In ManuLinea hilft der Knopf, andere Apps haben ihn nicht eingeschaltet.
- **Vor dem Hochladen:** Rezept `zeilenweise` Fassung 3 auf `claude/project-thread-hebc7k` bringen und veröffentlichen, `zeilenweise_uebersetzen` nicht. Das Rezept hat sich in dieser Runde nicht geändert. Wie genau die KI Ränder liefert, ist nicht mit echten Seiten geprüft.
