# Autolupe (Rondaro), Bau-Lauf 3 · 28.12.2026

**Stand:** Zweig `claude/fahrzeugcheck-leitbild`, Commit `84530d2ee7379adb101d4643af079cc43508aebf` (vorher `8d53eef0fd05c60bfce85d1510d5c74ca1ae9381`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-autolupe3`, Commit `b691515ea230cf2e161e6d86d590c67a93330407`, App-Stand wie oben, macos-26-intel, nur Autolupe.
  - **Bau und Tests: Lauf 52212038424**, angelaufen, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52212037098**, angelaufen. Fotos noch nicht da und nicht angesehen.
- 52210724002 und 52210722935 abgebrochen, der App-Bau hatte bei beiden nicht begonnen. **Die Oberfläche aus Lauf 1 bis 3 ist damit noch nirgends übersetzt**, nur auf Schreibfehler geprüft.
- **Linux (nur Logik und Texte):** 114 Tests, 0 Fehler (75 alte, 39 aus den Prüfläufen, davon 6 neu). Tests mit Oberfläche oder Kern liefen dort nicht.
- **Proxy:** 109 von 109 Tests auf einer Kopie, davon 17 zu Autolupe (2 neu). Kein echter KI-Aufruf mit Fassung 6.
- `check_strings.py`: Übersetzungen OK. `store/pruefen.py`: in Ordnung.
- **Gegenprobe:** 10 Änderungen einzeln zurückgebaut (M1, M2 dreimal, M3, M4, M5, Farbe zweimal, „ABS und Bremse“): jedes Mal scheitert mindestens ein Test.

## Je Punkt
| Nr. | Änderung | Test (`Tests/PruefungTests.swift`) |
|---|---|---|
| M1 | Die Frage kommt nur bei Stufe Handbremse oder Stopp und nur, wenn der Name die Handbremse oder die allgemeine Bremsleuchte meint. Nie bei Belag, Bremslicht, Service oder reiner Bremsflüssigkeit. Bremslicht-Namen in ES, IT, PT, PL ergänzt; sie waren noch Stopp mit Frage. | `testEveryLampNameFromLevelToLastAnswer` |
| M2 | Eine rote Leuchte wird nur durch dieselbe Warnung mit mindestens gleicher Stufe ersetzt, nie durch eine, die sich mit der Handbremse erklären lässt. Gilt auch für Funde der KI („Bremsleitung undicht“, dann „Ölverlust“). „Ja, leuchtet weiter“ bleibt, wenn aus „Handbremse“ „Parkbremse“ wird. | `testStopIsNeverReplacedByASimilarLamp` (8 Paare), `testStopFromAFindingIsNeverReplaced` |
| M3 | Ölstand und Ölwechsel gelten nur ohne Bremswort. „Bremsöl“ und Stand der Bremsflüssigkeit in acht Sprachen geprüft: Stopp ohne Frage. Dabei gefunden und behoben: „Oliepeil“ (NL, Motorölstand) war Stopp, „Entretien huile“ ebenso. | `testEveryLampNameFromLevelToLastAnswer` |
| M4 | „Erst nachfragen, dann verhandeln“ erst ab 9 fertigen Stationen. | `testNegotiatingNeedsEnoughStations` (1 bis 12 Stationen) |
| M5 | „Bremse (Handbremse oder Bremsflüssigkeit)“: Stopp mit Frage und den Antworten „Nein, geht beim Lösen aus“ / „Ja, leuchtet weiter“, acht Sprachen. | `testEveryLampNameFromLevelToLastAnswer` |
| Farbe | Rezept Fassung 6: je Leuchte Name und Farbe (rot, gelb, unklar), nur wie gesehen, nicht aus der Bedeutung geschlossen. Die App bekommt die Farben als eigene Liste, ältere Apps weiter nur die Namen. | `testColorRaisesButNeverLowersADanger`, `testColorComesFromTheAnswerAndSurvives`, zwei Proxy-Tests |

**Listentest:** beide Listen des Prüfers (131 und 50 Namen) und eigene Namen, zusammen in acht Sprachen. Geprüft wird je Name: Stufe, Urteil, Frage, Knopf, Ergebnis nach „geht aus / geklärt“, nach „leuchtet doch weiter“ und nach „Ja, leuchtet weiter“.

Nebenbei behoben: Stand „ABS“ in der Liste und „ABS und Bremse“ als Fund, fehlte der Stopp.

## Geänderter Test (aus Lauf 2)
- `testDangerOnOneAxleSurvivesThePhotoOfTheOther` erwartet mit nur einer fertigen Station wieder „Noch zu wenig gesehen“ (Folge von M4). Die Reifenwarnung selbst wird weiter geprüft.

## Entscheidungen
- **Farbe:** Rot hebt an, Gelb macht nie eine Gefahr kleiner. Rot allein ist kein Stopp bei Airbag, Gurt, Tür, Schlüssel, Birne und Service, weil diese Leuchten oft rot sind. Steht „rot“ im Namen selbst, gilt weiter Stopp.
- Eine einmal rot gesehene Leuchte bleibt rot, bis der Nutzer antwortet.
- Nennt ein Name noch eine zweite rote Leuchte („Handbremse, Öldruck“), fragt die App nicht nach der Handbremse; der Stopp bleibt.
- „Bremse (Handbremse gelöst)“ bleibt Stopp, die Frage steht trotzdem da.

## Offen
- Ergebnis von Bau, Tests und Fotosatz.
- **Vor dem Hochladen Pflicht (R8):** Fassung 6 auf den Sammelzweig bringen, veröffentlichen und mit `ki-dienst-pruefen.yml` prüfen; dort liegt Fassung 1. Ohne Fassung 6 läuft die App, dann ohne Farbe.
- Wie zuverlässig die KI die Farbe erkennt, ist nicht gemessen; dafür braucht es echte Tacho-Fotos.
- K7 (Textsuche ohne Stichwörter) liegt im Kern. Texte in acht Sprachen nicht gegengelesen, Sicherheitshinweise fachlich nicht geprüft.
