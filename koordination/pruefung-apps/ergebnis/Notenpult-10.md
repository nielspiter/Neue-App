# Notenpult (NotaVolta) – Ergebnis Runde 10 (ZWISCHENSTAND: Prüflauf und Fotos noch offen)
Zweig `claude/instrument-leitbild`, Kopf **33fefb761**, Programmstand **1eb9b2a2a** (danach nur ein Test geändert). Kern nicht geändert. Übersetzungen vollständig (`check_strings.py` auf 1eb9b2a2a).
**Läufe:**
| Lauf | Stand | Ergebnis |
|---|---|---|
| CI 52176808526 | b6e57f47f | rot: Übersetzungsfehler in `PracticeView.swift:197`, behoben in c005edc6f |
| Mac (Koordinator) | c005edc6f | baut, ein Test rot: `testLongNumbersLeaveTheClefWhole` |
| CI 52183503028 | 69be233d6 | rot: 219 Tests, 1 Fehler: `testNumbersBesideTheClefAreFoundWhole`. Der Mac-Fehler ist weg |
| CI 52200245729 | 6d3a17476 | grün: Auftrag „App bauen (Notenpult)“ mit Tests erfolgreich (28.12., Ende abgewartet) |
| Fotos 52183665518 | 69be233d6 (gleicher Programmstand) | grün, Bilder in d45556d6a auf `claude/pruef-notenpult10` |

**AUFLAGE (unverändert):** KI-Dienst mit dem Feld `bar_flow` vor oder mit der App veröffentlichen, vorher etwa 20 echte Blätter.

## Die zwei roten Tests
- **`testLongNumbersLeaveTheClefWhole` (Programmfehler, behoben in 1eb9b2a2a):** Beim Verbreitern der Suche zählte anderer Druck neben der Zahl mit, etwa eine tiefe Note der Zeile darüber oder die Schlüsselspitze; die Zahl wurde abgeschnitten oder nicht gefunden. Jetzt wächst die Suche nur vom gefundenen Druck aus, und was mit der Notenzeile zusammenhängt, zählt nicht zur Zahl. Der linke Rand (E3) war nicht beteiligt. Die Ursache stammt aus einem Nachbau in Python, nicht aus dem Gerät; der Test ist in CI 52183503028 grün.
- **`testNumbersBesideTheClefAreFoundWhole` (Fehler im Prüfblatt, behoben in 33fefb761):** Keine Texterkennung und kein Unterschied der Rechner, sondern reine Bildpunkt-Rechnung. Das gezeichnete Blatt hatte am Zeilenanfang einen senkrechten Strich; den behandelt die App absichtlich wie eine Klammer (124 dunkle Punkte vor den Linien, erlaubt unter 15) und lässt die Zahl stehen. Der Test war neu in 1eb9b2a2a und lief vorher nirgends. Alle bisherigen Prüfungen bleiben, der Fall mit Strich wird zusätzlich geprüft: Zahl und Strich bleiben ganz im Bild.
- **Bekannte Grenze:** Bei Blättern mit Strich am Zeilenanfang rückt die Taktzahl nicht über die Zeile, die Reihen rücken stattdessen ein. Es geht nichts verloren.

## Gebaut
| Punkt | Umsetzung | Beleg |
|---|---|---|
| N1–N4 | Taktzahlen ab 100, verschachtelte Abschnitte, ehrliche Hinweise (a14ea85df, N1 ergänzt in 1eb9b2a2a) | Tests in `NotenlesenTests`, `RundeZehnTests` |
| E1 | Neues Metronom-Zeichen, an und aus klar verschieden | Bilder offen |
| E2 | Spielzeit ohne Metronom, Reihen verteilen sich, gleiche Höhe mit und ohne Metronom | Bilder offen |
| E3 | Quer: Abstand zur Kamera-Insel | Bilder offen |
| E4 | Große Schrift: Treppe im Urteil entfällt, mehr Luft in der Stückeliste | Bilder offen |
| E5 | „Spiel bis Takt …“, „Mehr Zeilen“, „Takte markieren“ als Knopf | Bilder offen |
| E6 | Bezahlseite ruhiger; Abbuchungstext wörtlich unverändert | Bilder offen; Fahrplan-Ausschnitt nicht gebaut |

## Offen
1. Erledigt: CI 52200245729 ist grün.
2. Fotosatz (173 Bilder geplant) einsammeln und alle ansehen, besonders 63, 23d, 23b, 27c, 31b, 31d, 31g–31j, 25d, 28, p22b, p25, p29, p45. Altes Bild `Notenpult-23c-ueben-metronom-aus.jpg` löschen.
3. Nur am iPhone prüfbar: Ton, Mikrofon, Bluetooth, VoiceOver, echte Notenfotos.

**Nachtrag 28.12.:** Weiter in `Notenpult-11.md`.
