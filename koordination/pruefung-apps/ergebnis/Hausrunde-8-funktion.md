# Hausrunde (Lapio) – Ergebnis Runde 8, Funktion
- Zweig `claude/laufen-leitbild`, Programmstand `95201c1b1`; danach nur Text in `APP.md`: `2cebbb21b`. Kern unverändert.
- Testlauf 51732227975 grün im ersten Anlauf (Prüfstand `dfdbb6cc9`, macos-26-intel): 112 Tests, 0 Fehler.
- **Keine eigenen Fotos dieses Stands, kommen mit dem Umbau** (Foto-Lauf 51732500809 vom Auftraggeber abgebrochen). Die neuen Zeilen und der Speicher-Hinweis sind also noch nicht im Bild gesehen.

| Punkt | Stand | Lösung |
|---|---|---|
| U1 Pausen | behoben | Weg über die Lücken in Laufrichtung mit Vorzeichen, auch um Ecken, 5 m je Pause abgezogen; ab 35 m zusammen oder 30 m in einer Pause „kürzer“. Lücken der Referenz zählen nicht doppelt. `currentRule` 4, alte Läufe werden neu gemessen |
| U2 Speichern | behoben | `Library.save` meldet Fehler und sieht mit frischem Blick im Speicher nach; erst dann geht die Sicherung weg. Sonst Hinweis und „Noch einmal speichern“, ohne zweite Einheit |
| U3 Grund | behoben | eigener Satz für kürzer, mit Umweg, andere Strecke |
| U4 Richtung | behoben | 39 Orte entlang der Referenz verglichen. Vertauschte Acht: nicht eindeutig, keine Farben, Gesamtzeit zählt. Langer gemeinsamer Hin- und Rückweg wird unterwegs erkannt |
| U5 Streckenstücke | behoben | bei Überschneidung gilt das längere, vom kürzeren bleibt nur, was allein liegt. Übernommene Läufe werden einmal neu gelesen |
| U6 Löschen | behoben | über Wartezeiten gehen nur Kennungen und eine Abschrift, danach wird die Einheit frisch gesucht. Die Auswertung greift nach dem Löschen nicht mehr auf sie zu; „Alle löschen“ löscht einzeln |
| U7 Live-Abstand | behoben | gegen eine nur angegebene Bestzeit nach Ort verglichen; war sie dort nicht, kein Abstand. „Heute“ und Runde: „Die Bestzeit gilt nach deiner Angabe.“ |
| U8 Unbekannte Pause | behoben | Zeile „Einschließlich 2 min Pause. Apple Health nennt nicht, wo sie war.“ |
| R9 | Zahl berichtigt, Hinweis | 40 m vor der Wende, 4 m Streuung: 56 % (3 km) und 87 % (5 km) zählen als ganz |

**U1 nachgerechnet** (`bau/hr8/lauf2.py`, je 100 Läufe, Pausen an zufälligen Stellen; Spanne über Ring 5 km, hin und zurück, Acht, Stadtrunde mit vielen Ecken).
Als ganze Runde gewertet in %. „ohne Hinweis“ = ganz und ohne Satz neben der Zeit.

| Fall | 4 m: vorher | jetzt | ohne Hinweis | 8 m: vorher | jetzt | ohne Hinweis |
|---|---|---|---|---|---|---|
| ehrlich, 3 Pausen | 100 | 100 | 100 | 90–95 | 97–99 | 95–96 |
| ehrlich, 5 Pausen | 100 | 100 | 99–100 | 78–89 | 95–98 | 92–95 |
| ehrlich, 8 Pausen | 100 | 100 | 100 | 73–75 | 91–98 | 89–94 |
| 4 × 18 m gegangen | 85–97 | 6–8 | 0–1 | 28–38 | 17–26 | 5–7 |
| 6 × 18 m | 83–91 | 0–2 | 0 | 17–37 | 5–10 | 1–2 |
| 4 × 24 m | 41–60 | 0 | 0 | 9–20 | 2–8 | 0–2 |
| 8 × 12 m | 99–100 | 11–15 | 1–2 | 40–47 | 22–27 | 11–14 |
| 2 × 18 m | 95–97 | 83–88 | 7–11 | 59–71 | 61–67 | 26–32 |
| 3 × 12 m | 99–100 | 91–94 | 31–33 | 74–82 | 74–78 | 41–50 |

- Ehrliche Runden bleiben überall mindestens so oft ganz wie vorher. Der Vorschlag aus dem Prüfbericht (45 m ohne Abzug) kostete dort bei fünf Pausen und 8 m 5 Punkte, deshalb die Fassung mit 5 m Abzug.
- Hinweis: „Laut GPS fehlen rund 40 m Weg aus Pausen. Zählt trotzdem als ganze Runde.“ Bei der Wende: „Laut GPS rund 40 m vor der Wende umgedreht. …“ (ab 20 m).
- Hinweis zur Wende: 40 m zu früh bleibt bei 4 m Streuung in höchstens 1 % ohne Satz; falscher Alarm 0 % bei 4 m, bis 4 % bei 8 m. Statt „80 m kürzer gemessen“, weil dieser Vergleich an der Wende misst und nicht an der schwankenden Gesamtlänge.

**Dazu behoben:** Ein neuer Start hätte eine noch nicht gespeicherte Einheit überschrieben (etwa nach „Fortsetzen“ ohne Standort-Freigabe); jetzt wird zuerst gefragt. Übernahme aus Health merkt sich ihren Stand erst nach erfolgreichem Speichern.

**Grenzen**
- Sehr kleine Stücke (3 × 12 m, rund 11 s) bleiben bei 4 m Streuung in rund einem Drittel der Fälle ohne Hinweis, bei 8 m in etwa der Hälfte.
- Bei 8 m Streuung bekommen bis 5 % der ehrlichen Runden mit Pausen einen unnötigen Hinweis (mit 3 m Weg je Pause bis 10 %); sie zählen trotzdem.
- Bei vollem Speicher kann auch die Sicherung selbst nicht mehr geschrieben werden; dann bleibt der letzte Zwischenstand.

**Tests:** 96 → 112, 16 neu in `Runde8Tests.swift` (jeder Punkt, dazu R9). In älteren Dateien nur der Aufruf `try` ergänzt, keine Erwartung geändert. `check_strings.py` sauber, acht neue Texte in 8 Sprachen (nicht von Muttersprachlern gelesen).

**Nicht geprüft:** echtes iPhone, GPS, Apple Watch, Apple Health; wirklich voller Speicher (im Test nachgestellt); Löschen genau während Health arbeitet (nur die Schritte einzeln getestet).
