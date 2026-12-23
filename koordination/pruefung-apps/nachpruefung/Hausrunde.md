# Hausrunde (Lapio) – Nachprüfung
Lauf 2, 23.12.

**Stand:** `claude/laufen-leitbild` 6ab9af6b7. Mac-Lauf 51085226205 grün (45 Tests, 0 Fehler), Prüf-Commit b1e620ece; App-Quelltext gleich dem Zweig. Pfade ab `Apps/Hausrunde/`. Aufzeichnung in Python nachgebaut (`nachpruefung2/hr2.py`).

| ID | Ergebnis | Beleg |
|---|---|---|
| P3 / N1 Fortsetzen und Pause | bestanden | Recorder `startsNewPiece`, `GeoPoint.gap`; eigene Rechnung: 400 s + 1200 m Versatz + 300 s = 2234 m (Soll 2240). Länge, Abschnitte, Bestleistung, Anstieg, GPX rechnen nicht über die Lücke; Test würde ohne Kennzeichen rot |
| N2 Freigabe entzogen | bestanden (Gerät offen) | `accessChanged` pausiert und sichert, eigener Satz `loc.lost` in 8 Sprachen; Test |
| N3 Auto-Pause ohne Tempo | bestanden | eigene Rechnung: 117 s statt 120 s, mit 1 m GPS-Rauschen 118 s, mit 2 m 118 s |
| N4 kürzere Runde als Bestzeit | bestanden | `Library.best` überall benutzt, Test mit den zwei Läufen aus Lauf 1. Reste: M1, M2 |
| P2 Apple Health, P8 Feldtest | offen (Inhaber) | – |

**Zählung:** durchgefallene ID P3 jetzt bestanden · N1–N4: 4 bestanden · durchgefallen 0 · offen 2

## Neue Aufgaben
**Hausrunde-M1 Auswertung feiert die Abkürzung weiter grün** · `SummaryView.header` (und das Teilen-Bild, und „zuletzt“ in „Runden“) rechnet heutige Zeit minus Bestzeit ohne Blick auf die Länge. 4,5 km in 23:15 gegen 5,0 km in 25:00 → groß grün „−1:45“, obwohl es keine Bestzeit ist. · Änderung: bei mehr als 2 % kürzer auf die Rundenlänge umrechnen oder „kürzere Runde“ statt Abstand zeigen. · Abnahme: Test mit diesen zwei Läufen → kein negativer Abstand.

**Hausrunde-M2 Echte Bestzeiten können dauerhaft nicht zählen (neu durch N4)** · Maß ist die Länge der Einheit, aus der die Runde entstand (`HomeRoute.length`). War sie durch GPS 3 % zu lang (5150 m), gelten alle späteren 5000-m-Läufe als Abkürzung (97,1 %), und die erste Zeit bleibt für immer Bestzeit. Bei 1 bis 1,5 % GPS-Streuung trifft das etwa 8 bis 17 % der späteren Läufe (eigene Schätzung). · Änderung: gegen die mittlere Länge aller Einheiten der Runde messen. · Abnahme: Test: 5150 m in 1560 s, danach dreimal 5000 m, schnellste 1480 s → 1480 ist Bestzeit; die 4500-m-Runde weiter nicht.

**Urteil:** Funktion **bestanden**; M1 und M2 vor dem Einreichen nachziehen.


---
# Design neu benotet (blind), Lauf 2

# Hausrunde (Lapio) – Design-Blindprüfung
| Kriterium | Note | Beleg im Bild |
|---|---|---|
| leicht/modern | 9 | 4-heute: weißer Grund, eine Karte mit Rundenlinie, ein schwarzer Knopf „Lauf starten“ |
| menschlich statt KI | 9 | 5-aufzeichnen: Lupe auf der Strecke mit „Du“ und „Bestzeit“ – eine echte Idee, kein Baukasten |
| eigenständig | 9 | Rundenform zieht sich durch Start, Liste, Auswertung, Bezahlseite; keine andere App des Hauses hat das |
| Klarheit | 8 | 6-auswertung: Grün, Rot und Schwarz auf der Runde werden nirgends erklärt; „km 6“ steht ohne Bezug da |
| Handwerk | 8 | 18-runden-groesste-schrift: „Arbeitsweg“ beginnt etwa 20 pt weiter links als „Seerunde“ |

Dunkel, Englisch und Polnisch: sauber, nichts abgeschnitten.

## Aufgaben nach Wirkung
**Hausrunde-D1 (Markenzeichen) – 6-auswertung, 21-en, 24-dunkel.** Die Lupe aus der Aufzeichnung fehlt genau dort, wo der Lauf erklärt wird.
Lösung: dieselbe Lupe (116 pt, Linie 1,5 pt #111318) am schlechtesten Abschnitt andocken, innen „km 6“ 13 pt und „+24 s“ 20 pt #D6453D. Tippen oder Ziehen auf der Runde führt sie zum nächsten Kilometer. Die Zeile „km 6 6:13 +24 s“ darunter entfällt.
Abnahme: Lupe sitzt mit Strich an Abschnitt 6; darunter folgt direkt „Alle Kilometer“.

**Hausrunde-D2 – 6-auswertung.** Farben ohne Erklärung; Schwarz lässt sich nur raten.
Lösung: unter der Runde eine Zeile 13 pt #6B7280: grüner Strich „schneller“, roter Strich „langsamer“, schwarzer Strich „gleich“; Abstand 16 pt. Rot und Grün gleich dick (6 pt), heute ist Grün deutlich dicker.
Abnahme: drei Strichmuster mit Wort in einer Zeile, beide Farben gleich stark.

**Hausrunde-D3 – 18-runden-groesste-schrift.** Zeilen fluchten nicht; die Rundenform schwebt klein und mittig neben vier Textzeilen.
Lösung: ab der größten Schriftstufe Form 64 pt breit oben links, darunter Name, Zeit, Zusatz, alle bündig bei 16 pt.
Abnahme: „Seerunde“ und „Arbeitsweg“ beginnen auf derselben Senkrechten.

**Hausrunde-D4 – 2-fragebogen-ziel.** Titel und Antworten in Systemschrift, weiße Schattenkästen auf Weiß; wirkt wie eine andere App.
Lösung: Hausschrift der App; Antworten als große Zahlen (10/20/30/50, 34 pt leicht) mit „km“ 15 pt in vier Zeilen mit Haarlinie #E5E7EB, Schatten weg.
Abnahme: gleiche Schrift wie auf „Heute“, keine Schatten.

**Hausrunde-D5 – 14-erster-tag.** Unter dem Hinweistext bleibt etwa ein Viertel der Seite leer; das Markenzeichen fehlt am wichtigsten Tag.
Lösung: in der Startkarte über „Lauf“ eine offene, gestrichelte Runde (120 pt hoch, 3 pt, #C9CED6) mit grünem Startpunkt #B8E600; Text „Lauf sie zweimal, dann wird sie deine Hausrunde“. Hinweiskasten unten entfällt.
Abnahme: gestrichelte Runde sichtbar, kein zweiter Kasten.

**Hausrunde-D6 – 16-aufzeichnen-groesste-schrift.** „Zeit“, „Tempo“, „2 s halten“ bleiben bei etwa 15 pt, obwohl die größte Schrift gewählt ist.
Lösung: Tempo-Feld weglassen, Zeit und Strecke zweispaltig mit 34-pt-Zahlen und 20-pt-Wörtern; Rundenbild auf 170 pt Höhe.
Abnahme: kleinster Text auf der Seite mindestens 20 pt.


---

