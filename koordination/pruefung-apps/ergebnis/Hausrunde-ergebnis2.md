# Hausrunde (Lapio) – Ergebnis Lauf 2
Zweig `claude/laufen-leitbild`, Commit 6ab9af6b7ea0ed12e2cb6a1480be6a9cb2055c6b · Bau und Tests: Lauf 51085226205 **grün** (45 Tests) (Vorrunde 50995127622 grün) · Bilder: Lauf 51085416997 (alle Bilder) auf `claude/pruef-hausrunde` (Vorrunde 50992677710) · Kern unverändert

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| N1 erfundene Kilometer | umgesetzt | `GeoPoint.gap`, `step(to:)`, Recorder `startsNewPiece`: nach Pause oder Fortsetzen beginnt ein neues Stück, die Lücke zählt nicht; RecorderTests | Feldtest mit echtem Abbruch |
| N2 Freigabe entzogen | umgesetzt | Recorder `accessChanged` pausiert und sichert, eigener Satz; Test | am Gerät prüfen |
| N3 Auto-Pause ohne Tempo | umgesetzt | Tempo aus Weg und Zeit der letzten 6 s; Test | – |
| N4 kürzere Runde als Bestzeit | umgesetzt | `Library.best` lässt höchstens 2 % kürzer zu; LibraryTests | – |
| D1 schwebender Knopf | umgesetzt | Bilder 8-verlauf, 9-ich | – |
| D2 Runde ist die Auswertung | umgesetzt | Bild 6-auswertung: grün/rot auf der Runde, Kilometer eingeklappt | – |
| D3 Bezahlseite | umgesetzt | eigene Seite Views/PlusView.swift; Bilder 10, 19, 23, 25 | keine Erinnerung per Mitteilung zugesagt (gibt es in der App nicht) |
| D4 Runden als Zeilen | umgesetzt | Bild 7-runden | Beispiel zeigt drei Runden, Platz ist für sechs |
| D5 Aufzeichnen | umgesetzt | Bilder 5, 12, 22; 4,52 nur einmal | – |
| D6 Woche, Wochentage | umgesetzt | Bilder 4-heute, 8-verlauf | zweite Runde sichtbar, dritte beginnt an der Leiste |

Zusätzlich aus der eigenen Bildprüfung: größte Schrift (Bilder 15–19) ohne Umbruch mitten im Wort; das Aufzeichnen bleibt auf einem Bildschirm und wächst deshalb nur bis zur letzten normalen Stufe; im Fragebogen steht jetzt „Aufzeichnen ist gratis“ statt „Auswertungen gehören zu Premium“ (war falsch).
Offen beim Inhaber: P2 Apple Health in TestFlight, P8 Feldtest.
