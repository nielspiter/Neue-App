# TensiNote (Pulsbuch): Meisterentwurf, Endfassung nach drei Prüfungen
**Diese Regeln gehen allem darunter vor (Runde 2 liegt in `runde2/`):**
- Ziel = zwei Obergrenzen: „unter 135“, „unter 85“, das Wort steht unter seiner Linie. Die Linie bleibt auf dem Strich hell sichtbar.
- Mittel: ganze Zahlen, geprüft wird genau. Rundet ein Mittel unter dem Ziel auf das Ziel, steht Ziel − 1. Die Beispieldaten sind so gewählt, dass jedes Tagesmittel glatt ist (Verlauf 134/84 und 130/82 lassen sich nachrechnen).
- Hell/Dunkel = Tageszeit, Himbeere = nicht im Ziel: morgens #A81B4C (dunkel: #F58AAA), abends #DB6C95 (#C2406F).
- Gepunktet heißt nur noch Ziel. Noch offen = Umriss, ausgelassen = kurzer Strich.
- 02: Zahlen untereinander, Urteil und eine Zeile darunter, „Nächste Messung heute, 19:30“ über dem Knopf. 03: „Speichern und 2. Messung“. 04: Ergebnis in der Ringmitte, Pfeil in Strichrichtung. 05: Ziel-Linien in jeder Zeile. 06: Zahlen und Urteile auf gleicher Höhe.

## Runde 2 „Der Strich bekommt eine Skala“
Bilder `bilder/01…08`, `tafel.png`; Zustände `quelle/z1…z4` (nicht im Ziel, dunkel). Neu rechnen: `node quelle/shot.js`, prüfen: `node quelle/pruefen.js`. Alle Zahlen aus `quelle/daten.js`. Runde 1 liegt in `runde1/`.

## Vier Regeln
1. **Eine Zahl ist das Mittel einer Tageszeit.** Heute, Woche, Verlauf und Messwoche zeigen denselben Wert (heute Morgen 133/84, „Mittel aus 2 Messungen“; bei einer Messung ist es diese, „1 von 2 Messungen“). Einzelwerte nur beim Eintragen, im Tagesblatt und im PDF.
2. **Gezeigt werden ganze Zahlen, verglichen wird genau wie bisher.** 134,5 bei „unter 135“ steht als 134, nie als 135. Die Rechnung selbst (`TargetRange.check`) bleibt unverändert.
3. **Himbeere mit Pfeil = nicht im Ziel**, immer beide Zahlen und der ganze Strich, auf jeder Seite mit diesem Zeichen in der Legende oder als Wort daneben.
4. **Gepunktete waagerechte Linie = Ziel**, gepunkteter Umriss = keine Messung oder noch offen (auch am Sonntag).

## Satz und große Stelle je Seite
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 | Aus den zwei Zahlen auf Ihrem Gerät wird ein Strich. | Gerät, flach gezeichnet, SYS/DIA wird Oben/Unten |
| 02 | 133 zu 84, im Ziel. | Zahlen und Strich mit Skala |
| 03 | Drei Zahlen abtippen, speichern. | die drei Zahlen, gleich beschriftet |
| 04 | Die Woche ist rund. | Kranz aus 14 Strichen, innen 28 |
| 05 | So war jeder Tag. | die zwei Mittel |
| 06 | Vorher und jetzt nebeneinander. | zwei Striche mit Ziel |
| 07, 08 | wie 02, Fließtext 53 pt, rollt | wie 02 |

## Maße (pt)
- **Strich mit Skala (02, 03, 07):** Feld reicht vom höheren aus Wert und Ziel bis zum tieferen aus Wert und Ziel. Zahlen stehen fest oben und unten im Feld. Strich 24 breit bei x = 246 im Inhalt, Ziel-Linie 11 links bis 13 rechts darüber hinaus, „Ziel 135“ 15 Medium rechtsbündig. Teilstriche alle 10 mmHg (7 lang, alle 20: 12 lang mit Zahl); entfallen, wenn näher als 14 an einem Ziel. Ohne Ziel: Feld = Strich, nur Teilstriche.
- **02:** Feld 288, Zahlen Light 124, Urteil 26/32, Angaben 15/20. Woche 104 hoch, Strich 10, Abstand 6.
- **03:** Oben/Unten 104, Puls 60, Zeilenabstand 30. Aktives Feld: Name und Linie 2,5 in Violett. Tasten 56.
- **04:** Kranz 393 breit, randlos; Radius 74 bis 158, Strich 20, ±11° um die Tagesmitte. Mittel 51.
- **05:** Spalten 76 | 142 | 135, Zeile 61, Strich 8, 0,8 pt je mmHg.
- **06:** Bild 176, Striche 24, Zahlen 64, gemeinsame Skala. Preiszeile 56.
- **07/08:** Text 53/62, Zahlen 150, „Ziel 135“ 34, Knopf 84 mit „Eintragen“ (für VoiceOver weiter „Wert eintragen“). Untere Leiste wächst nicht.

Farben wie Runde 1; `goal` jetzt #7E8898 / #8A93A3, neu `tick` #C3CAD5 / #4A505E.

## Bewegung
- 01: Linien laufen vom Gerät zum Strich, er wächst 0,6 s. 02: Strich wächst auf seiner Skala, dann erscheint das Urteil.
- **04, der Höhepunkt:** 14 Striche wachsen im Uhrzeigersinn von innen nach außen, 0,09 s versetzt, die Zahl zählt in Zweierschritten bis 28 mit, am Ende einmal `Haptics.success`. Danach blendet das Wochenmittel ein.
- 06: erst links, dann rechts. „Bewegung reduzieren“: nur einblenden.

## Was Premium verkauft, am Code belegt
| Aussage | Fundstelle |
|---|---|
| Vergleich mit dem Zeitraum davor nur mit Premium | `ReportView.swift:232–248`, Rechnung `Insights.comparison` |
| Diagramm 90 Tage und Alles nur mit Premium, im Bericht | `Insights.swift:101`, `ReportView.swift:20, 30, 253` |
| Mehrere Personen | `MeView.swift:346` |
| Verlaufsliste gratis über alle Zeiträume | `HistoryView.swift`: fragt nirgends nach `hasAccess`, darum dort kein Schloss |
| PDF enthält gratis alle Werte | Text `report.locked`, `Insights.swift:100` |
| 7 Tage, 39,99, 6,99 | `Recipe.swift`, Bedingungen `Offer.swift` `terms()` |
| Erinnerung an Tag 5 | `Reminders.trialReminderDay` = 7 − 2 |
| Zwei Messungen je Tageszeit, 28 je Woche | `Insights.readingsPerSitting`, `weekGoal` |

**Bedingung:** `ComparisonSheet` zeigt heute nur Zahlen. Es muss dasselbe Bild wie 06 bekommen (gleiches Bauteil, je Tageszeit), sonst wirbt die Seite mit einem Bild, das es nicht gibt.

## Änderungen im Code
| Datei | Änderung |
|---|---|
| `Insights.swift` `Average.shown` | liegt das Mittel unter dem Ziel und rundet auf das Ziel, dann Ziel − 1 statt einer Nachkommastelle; Tests dazu anpassen |
| `Pressure.swift` `MeasureColumn` | Zahlen links, Strich mit Skala rechts; Kappen, `tip`, `clearance`, `footPlan` entfallen |
| `Pressure.swift` `WeekStrokes` | zwei Plätze je Tag, Mittel; Pfeil über jedem Strich, der nicht im Ziel ist; Lücken immer als Umriss |
| `Pressure.swift` `WelcomeHero` | Gerät aus `geraet()`, flach, nur Farben der App |
| `TodayView.swift` | zeigt das Mittel der neuesten Tageszeit. **Der Hinweis bei sehr hohem Wert prüft weiter die einzelne letzte Messung.** Kopf 22, Feld neu rechnen |
| `EntryView.swift` | Puls als dritte Zeile, Untertitel „Abends, 1. von 2“, Skala; ist der Wert noch leer, nur Skala und Ziel |
| `WeekDoneView.swift` | Kranz als `Canvas`; fehlt eine Messung, steht die wahre Zahl innen und der Satz „Nur eine fehlt: …“ bleibt; größte Schrift: Kranz ohne Tagesnamen, Text darunter |
| `HistoryView.swift` | wie Runde 1, dazu Fußzeile „Jede Zahl ist das Mittel dieser Tageszeit.“ |
| `Offer.swift`, `ReportView.swift` | 06 und `ComparisonSheet` teilen sich ein Bauteil. Eigene Werte statt Beispiel, sobald beide Zeiträume Messungen haben; sind sie dann nicht besser, wird das genauso gezeigt |
| `ReportView.swift:294` | Mindesthöhe der roten Kappe entfällt, Maßstab stimmt; PDF nur Grautöne: schwarzer Strich mit Pfeil |
| `DemoData.swift` | Freitag −6 morgens 139/87 und 134/85; Dienstag −2 19:34 128/81 dazu (sonst 27 statt 28) |

Tagsüber und nachts gemessene Werte: auf Heute wie jede Tageszeit („Heute Mittag“, „Heute Nacht“), im Kranz nicht enthalten.

Neue Texte (8 Sprachen): Im Ziel · Nicht im Ziel · Ziel %d · Heute Morgen/Mittag/Abend/Nacht · Mittel aus %d Messungen · %@, %d. von %d · pro Minute · Je zwei Messungen ergeben einen Strich. · Mittel der Woche, mmHg · Jede Zahl ist das Mittel dieser Tageszeit. · Was hat sich in 90 Tagen geändert? · 90 Tage davor · Letzte 90 Tage · Beispiel, morgens im Mittel · Dazu das Diagramm über alle 90 Tage und mehrere Personen mit eigenem Ziel. · Gratis bleiben: Eintragen, alle Tage im Verlauf und das PDF für die Praxis. · Ihr Gerät misst. Sie tragen beide Zahlen ein, und TensiNote zeichnet sie als Strich.

„Im Ziel“ ersetzt „Unter Ihrem Ziel“ überall, auch in Bericht und PDF.
