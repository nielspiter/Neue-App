# Menüwahl, Lauf 3 (28.12.2026)

Auftrag: M1-Rest und fünf kleine Punkte aus `nachpruefung/Menuewahl.md`, „28.12., Funktion nach Lauf 2“.

| Was | Nummer |
| --- | --- |
| Kern-Commit, einzeln übernehmbar | `81a980115b06997a08e2d420551425e0b22a251e` |
| App-Stand `claude/menuewahl-leitbild` | `8047a55994694196b1fb4fb01a6595400e02b030` |
| Prüfzweig `claude/pruef-menuewahl3` | `d36fd0150ce3478e0fa0ded4b6edb62d16fad373` |
| Prüflauf mit Kern-Tests | 52219898822 |
| Voller Fotosatz | 52219760127 (startet von `48778a6fa`; der Unterschied zu `d36fd0150` ist nur eine Zeile in ci.yml) |

## Stand der Prüfung
- Linux-Nachbau (ohne Ansichten): 84 Tests, 0 Fehler; 23 Tests, die iOS brauchen, laufen dort nicht mit, `DatenblattTests` auch nicht.
- Gegenprobe: sechs Stellen absichtlich kaputt gemacht, die fünf neuen Tests in `NotizTests` schlagen an.
- Übersetzungen: `check_strings.py` ohne Fehler. Swift-Dateien nur auf Schreibfehler geprüft (parse).
- **Noch nie auf einem Mac übersetzt:** Kern-Änderung, Kern-Tests und alle Ansichten der App. Das zeigen erst die beiden Läufe; bei der Übergabe warteten sie noch.
- Dienst (`proxy/`) nicht geändert.

## 1. Kern-Commit
- `ScanResult.userDescription: String?`, ab Werk `nil`. Gefüllt an der einen Stelle, an der jedes Ergebnis entsteht: erstes Foto, Wiederholung, Mediathek, Neuauswertung, Rückfrage, Zwischenspeicher. Dazu trägt `PendingScan` die Notiz, wenn die Auswertung im Hintergrund fertig wird.
- Der Kern speichert und protokolliert das Feld nicht. Leerraum am Rand fällt weg, gekürzt wird nie.
- Kern-Test `ScanNoteTests` (4 Tests): alte Aufrufe gültig, lange Notiz ungekürzt, Hintergrund + Neuauswertung + Rückfrage, vorgegebenes Foto ohne Notiz. Wiederholung nach Fehler und Zwischenspeicher haben keinen eigenen Test, sie laufen durch dieselbe Stelle.
- Probe-Einmischung in den Sammelzweig `hebc7k` ohne Konflikt (nur gerechnet, nicht gebaut). Stilfaden kann ihn einzeln übernehmen.

## 2. Notiz auf dem iPhone
- Die Notiz kommt direkt aus der Kamera, in voller Länge. Was der Dienst meldet, kommt nur dazu und nimmt nichts weg.
- Test: Antwort ohne `user_note` und ohne `note_check`, Notiz mit Nussallergie, kurz und mit über 350 Zeichen (Allergie am Ende): Warnung, Nachfrage auf der Karte, Pesto fliegt heraus. Auch wenn der Dienst nur den Anfang sah und „harmlos“ meldet.
- Fassung 3 des Rezepts ist damit **keine Bedingung mehr für die Sicherheit**. Ohne sie fragt die App öfter unnötig, etwa bei „Heute Lust auf Fisch“.
- Im Verlauf bleibt jetzt weniger: was die Notiz ergeben hat; der Wortlaut nur, wenn er auf der Bestellkarte steht. Datenschutz-Seite (8 Sprachen) und Datenblatt angepasst.

## 3. 300 Zeichen
Das Eingabefeld gehört dem Kern, deshalb sagt die App es: „Deine Notiz ist lang: Der KI-Dienst liest nur die ersten 300 Zeichen, den Rest prüft nur das iPhone.“ „Harmlos“ vom Dienst zählt dann nicht.

## 4. Die kleinen
- **„Reagiert auf“** (dazu Ausschlag, Atemnot) ist in acht Sprachen ein Allergiewort.
- **Vegane Bowl:** Nennt die Karte das Gericht selbst vegan oder vegetarisch, steht „laut Karte vegan“ statt „erst fragen“. Nicht bei „auf Wunsch vegan“ oder „nicht vegan“, nie bei Allergien.
- **Warnungen:** Ernährung und Schwein haben eine Warnung statt drei, der Rest ist ruhiger Hinweistext. Allergie, Schwangerschaft und Notiz stehen weiter oben und am Knopf, also zweimal. Das verlangt das Leitbild.
- **Bestellkarte:** 25 häufige Zutaten (`Sources/Zutaten.swift`: Kiwi, Knoblauch, Erdbeere …) stehen in der Sprache des Lokals und werden auch am Gerät gesucht. Anderes bleibt im Wortlaut, die App sagt dem Gast, was nicht übersetzt ist. Unverstandene Notiz: „Notiz des Gastes im Wortlaut: …“ in der Sprache des Lokals.
- **Erbsensuppe** und Verwandte (Erwtensoep, Snert, Grochówka, Linseneintopf) fliegen bei „Kein Schwein“ heraus, „Vegetarische Erbsensuppe“ bleibt.

## Selbst entschieden
- Zwei Beispiele im Test „nicht sicher verstanden“ (Kiwi, Knoblauch) gegen Quitte und Rhabarber getauscht: Die App erkennt Kiwi und Knoblauch jetzt beim Namen, dafür gibt es einen eigenen, strengeren Test.
- „Ohne Zwiebeln“ gilt nicht als Allergie, sondern steht im Wortlaut auf der Karte.
- Foto-Notiz „Histamin“ durch „Reizdarm“ ersetzt (Histamin kennt die App jetzt), neues Foto `14f` mit Kiwiallergie.

## Offen
- Übersetzungen der Zutaten und neuen Sätze hat niemand mit Muttersprache gelesen.
- Der Kern hebt Antworten des Dienstes bis zu 14 Tage im Zwischenspeicher des iPhones auf. Mit Fassung 3 steht darin auch die zurückgeschickte Notiz (höchstens 300 Zeichen). Die Datenschutz-Seite spricht bei der Notiz nur vom Besuch. Bitte entscheiden, ob der Kern das ausnimmt oder die Seite es nennt.
- Ob ein Versuch als Auswertung zählt, entscheidet der Kern ohne die Notiz. Sortiert nur die Notiz alles aus und hat der Dienst die alte Fassung, zählt der Versuch trotzdem.
- K8: Rezept Fassung 3 in den Sammelzweig und veröffentlichen. Güte von `note_check` weiter ungemessen.
- Wirkung der Warnungen bitte an den Fotos 14*, 15* und g14* ansehen.

## Läufe
52218175432 und 52218175685 abgebrochen, der App-Bau hatte nicht begonnen, also keine Baufehler daraus. 52219747681 ist ein Fehlstart (Schreibfehler von mir in der ci.yml des Prüfzweigs), ersetzt durch 52219898822. Prüf-Arbeitsbaum entfernt.
