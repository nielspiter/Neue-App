# GainPlate (Kalorama), Runde 4, 28.12.2026

App-Zweig `claude/gp-0356-auswahl`: `715d252bc1b78edee18fdd39e3e8811f05462bef`
(Runde 4 in `df8562dd2937d5337343d7c7a34b726439ada3c3`, dazu eine Reihenfolge-Korrektur im letzten Commit; Kern-Commit `e8c1ea99c4e97a8af685a97ae8988ecca7f2ddf9` übernommen)
Prüfzweig `claude/pruef-gainplate4`: `2c23e74031114c5ea99427d24c7b8133fe953d7b`
Läufe: CI 52220498061, Bildschirmfotos (voller Satz, 5 Teile) 52220496639. Beide liefen bei der Übergabe noch, Ergebnis offen.

| Punkt | Was jetzt gilt |
| --- | --- |
| B1 | Vergleiche in `Plan.swift` getrennt. 77 seit Runde 3 geänderte Swift-Dateien nach dem Muster abgesucht: kein weiterer Treffer. |
| N5 | Bei „trifft zu“ senkt der Wochen-Abgleich bei keinem Ziel. Hinweis auf Plan und drei Ziel-Seiten, mit Satz zu Insulin und Mahlzeiten; dort ist die Angabe änderbar. |
| K12 | Unter der Tagessumme (Heute, Tagesblatt, Tagebuch) steht z. B. „Eiweiß: 2 Einträge ohne Angabe“. |
| K13 | **Nur zur Hälfte wie gewünscht:** Die App fragt vor dem Eintragen immer „Wann hast du das gegessen?“. Die Aufnahmezeit kann sie nicht nutzen, siehe unten. |
| K14 | Fünf Gerichte und der Erdnuss-Reis ohne feste Mengen in den Kochschritten, acht Sprachen. |
| K15 | Fehlen mehr als 10 % Eiweiß, steht der Abstand beim Tag. Entscheidung: nennen statt leichte Gerichte zumischen (diese gehören zum Abnehmen, das aus bleibt). |
| K16 | Offene Kalorien und offenes Eiweiß werden nicht mehr gesendet, keine Funktion geht verloren. PrivacyInfo, STORE.md, Block 2, Datenblatt und Datenschutzseite nennen dieselben vier Arten (Fotos, andere Nutzerinhalte, Suchverlauf, Geräte-ID), mit Test. |

## Geprüft und nicht geprüft
- Unter Linux wirklich übersetzt: Plan, WeeklyCheck, Z2TargetRange, WeekPlan, MissingMacros, GoalModes, Program und ihre Rechen-Nachbarn; fehlende Apple-Teile durch kleine Platzhalter ersetzt.
- Dort ausgeführt: 1.020 Verläufe (fünf Ziele, drei Personen, zwei Zielhöhen, −0,6 bis +1,0 kg je Woche, Sollbereich an/aus). Mit der Angabe nie gesenkt; ohne sie 651-mal. Wochenplan bei 1.740 kcal: 61 bis 96 g Eiweiß bei 108 g Ziel, der Abstand wird jedes Mal genannt.
- `check_strings.py`: Übersetzungen OK. `dish_values.py`: 109 Gerichte, 0 Abweichung.
- Nicht übersetzt, nur auf Schreibfehler geprüft: alle Ansichten und alle Tests. Kein Test ist bisher gelaufen. Das zeigt erst der CI-Lauf.

## Offen
- **Kern-Bedarf K13:** `CaptureView` verkleinert Mediathek-Fotos und verwirft dabei die Aufnahmezeit. Nötig: Datum aus den Bilddaten lesen (EXIF `DateTimeOriginal`) und mit `ScanResult` und `PendingScan` übergeben. Dann kann die App den Zeitpunkt vorschlagen statt zu fragen.
- Die App erkennt Mediathek-Fotos an der Größe (höchstens 2.048 Pixel lange Seite). Liefert eine Kamera kleinere Fotos, fragt sie einmal zu viel. Am echten iPhone nicht erprobt. Bei Bildschirmfotos und Bedien-Tests ist die Frage aus, sie ist dort also nicht zu sehen.
- Vier leichte Gerichte (nur Rezeptliste) nennen weiter feste Wassermengen.
- Proxy unverändert, kein Rezept neu zu veröffentlichen. Die geänderte Datenschutzseite muss veröffentlicht werden.

## Nachtrag nach CI 52220498061 (baut, 4 von 2.911 Tests rot)
Nur lokal eingetragen, noch nicht gepusht und noch nicht gelaufen.
- Zeitgrenzen: überwiegend der Intel-Rechner. Auch unveränderte Berechnungen brauchten dort 3- bis 8-mal so lang wie in vier Läufen vom 16. bis 22.12. auf Apple-Chips; die drei roten Werte 7- bis 8-mal. K12 las für die Wochenleiste aber unnötig Nährwerte, geschätzt ein Achtel mehr Arbeit; das ist entfernt.
- Die Grenzen 50/100 ms bleiben und wachsen nur mit einer Vergleichsarbeit auf demselben Gerät (Bezug 18 ms).
- Datenkarten-Test: Der Text stimmte, der Test verlangte noch „Tageswerte“. Er prüft jetzt die vier genannten Angaben und dass Tageswerte weder gesendet noch genannt werden.
