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

# Lauf 3, nachgeprüft 23.12.2026: Funktion nicht bestanden (H1 Rundenlänge), Noten 8/8/8/8/7, noch nicht fertig

## Funktion
# Hausrunde (Lapio) – Funktionsprüfung Runde 3, 23.12.
**Urteil: nicht bestanden.** Die Beispiele aus Runde 2 stimmen, aber die neue Rundenlänge macht in anderen Fällen eine falsche Zeit zur Bestzeit (H1). Kleine Änderung.

**Stand:** 05dbbe990. Mac-Lauf 51233959956 selbst nachgesehen: grün, 50 Tests, 0 Fehler, App-Quelltext wie e3db807ac. Der letzte Commit ist nicht gebaut. Pfade ab `Apps/Hausrunde/Sources/`. Kein Gerät.

| Punkt aus Runde 2 | Ergebnis | Beleg |
|---|---|---|
| M1 Abkürzung ohne grünen Abstand | teilweise | Zahl weg in Auswertung, Teilen-Bild, „Runden“, „Heute“ (`Library.swift:23`, `SummaryView.swift:117`, `RoutesView.swift:101`). Reste: H2, H3 |
| M2 Echte Bestzeit zählt | behoben, mit Nebenwirkung | 5150 m, dann 5000 m: Maß 5038 m, 1480 s ist Bestzeit (nachgerechnet). Nebenwirkung: H1 |
| P2 Apple Health, P8 Feldtest | offen | Inhaber |

**Letzter Teilkilometer, in Python nachgerechnet:** stimmt. 4,5 km (310 s/km) gegen 5 km (300 s/km): letzte 500 m 155 s gegen 150 s; früher wäre gegen 300 s gerechnet worden. Bestzeit-Spur 4960 m: 300 s. Spur zu kurz (unter der Hälfte des Abschnitts): kein Vergleich.

## Offene Punkte
**H1 Mittel: Bestzeit kippt durch Umwege oder wiederholte Abkürzungen (neu durch M2)** · `Library.length`, `Library.swift:8-11`: Mittel aus allen Einheiten, auch aus Umwegen und Abkürzungen (die Erkennung lässt ±10 % zu).
- 5,0 km in 25:00 und 24:40, dann 5,4 km in 27:00: Maß 5133 m, Grenze 5031 m. Beide 5,0-km-Läufe gelten als „kürzer“, Bestzeit springt von 24:40 auf **27:00**.
- 5,0 km in 25:00 und 24:40, dann dreimal 4,8 km in 24:00 (4 % kürzer): Grenze 4782 m, die Abkürzung wird Bestzeit.
- In Runde 2 waren beide Fälle richtig (gemessen an `route.length`).
- Lösung: nur Einheiten mitteln, die höchstens 3,5 % von `route.length` abweichen; gibt es keine, `route.length` nehmen. Nachgerechnet: beide Fälle ergeben 24:40, der Fall aus M2 weiter 1480 s.
- `testAbkuerzungHatKeinenAbstand` muss dann im Teil `turned` kein Ziel erwarten: Übrig bleibt dort nur die Abkürzung.
- Grenze: War schon die Einheit, aus der die Runde entstand, ein Umweg, hilft das nicht.
- Abnahme: Tests mit beiden Reihen oben.

**H2 Niedrig: „Bestzeit 23:15“ aus einer Abkürzung** · `SummaryView.swift:132`. Öffnet man die einzige ganze Runde (5,0 km, 25:00) und die andere Einheit ist die Abkürzung (4,5 km, 23:15), steht dort „Bestzeit 23:15“, in „Runden“ aber 25:00. · Lösung: Zeile nur zeigen, wenn `target.best` selbst eine ganze Runde ist. Mit der Lösung zu H1 entfällt der Fall meist.

**H3 Niedrig: VoiceOver kennt „kürzer“ nicht** · `TodayView.swift:186-188`, `RoutesView.swift:96-97` lesen „Bestzeit 25:00, zuletzt 23:15“; zu sehen ist „kürzer“. · Lösung: denselben Text wie im Bild einsetzen (`last` bzw. `T("today.short")`).

**H4 Niedrig: Lupe nennt den Rest „km 5“** · `SummaryView.swift:186`; die Tafel sagt richtig „0,5“. · Lösung: Beschriftung der Tafel übernehmen, auch in `splitText`.

## Tests
Prüfen die echten Regeln (`Library`, `RouteBook`, `RouteLens`), keine Nachbauten. Lücke: keine Reihe mit Umweg oder mehreren Abkürzungen, deshalb blieb H1 unbemerkt.

## Nie übersetzter Commit 05dbbe990 (3 Dateien)
Kein Fehler gefunden: `AnyLayout`-Auswahl, `S.text(13, weight: .bold)`, Klammern, Zugriffe in Ordnung; keine neuen Texte. Gewissheit gibt nur ein Bau. „Woch-e“ und das mittige Schloss (Fotos 26, 27) sind im Quelltext behoben, aber nicht fotografiert.

**Texte:** 247 Schlüssel, in 8 Sprachen gleich vollständig, Platzhalter gleich, keiner fehlt. Fragebogen: Antworten, Weiter/Zurück und Speichern erhalten.
**Nur am Gerät:** Standort entzogen, Sperrbildschirm, echte GPS-Streuung, VoiceOver, Bewegung.
**Inhaber:** P2 Apple Health in TestFlight, P8 Feldtest; Ja zum Einreichen.

## Design (blind)
# Hausrunde (Lapio): Design-Blindprüfung
Maße in pt bei 402 pt Bildschirmbreite, aus den Bildern abgelesen; Farben „ist“ sind geschätzt.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 8 | 8 | 8 | 8 | 7 |

**Eindruck:** Der eigene Streckenumriss trägt die App. Heute und Aufzeichnen versteht man sofort. Zur 9 fehlen ein ruhigerer Auswertungs-Bildschirm, lesbares Grün und saubere größte Schrift.
**Muss bleiben:** Streckenumriss mit grünem Punkt (1, 4, 14) · Lupe „Du / Bestzeit“ (5, 12) · riesiger Abstand als einzige Hauptzahl (5) · Strecke nach Kilometern gefärbt (6) · geometrische Schrift mit dünnen Ziffern · genau ein schwarzer Hauptknopf · ruhige Zeilen in 7 · Dunkel ist gleichwertig (11, 12, 24, 25) · gestrichelte, offene Runde am ersten Tag (14).
## Aufgaben nach Wirkung
**Hausrunde-D1: Markenzeichen „Jahresringe“** (Hausrunde-4-heute, 11, 15, 20) Stört: Nach 6 Läufen sieht die Seerunde genauso aus wie nach 2. Der Umriss ist Logo, erzählt aber nichts.
- Lösung: Jeder Lauf der Runde legt innen einen feinen Ring an, wie bei einem Baum. Außenlinie 3 pt #101217 bleibt; innen je früherem Lauf 1 pt #C5CBD3, Abstand 5 pt, höchstens 5 Ringe; der Bestzeit-Lauf ist 2 pt #B8E000. Umriss von etwa 125 auf 200 pt Breite, Karte dafür ohne Rand und Fläche direkt auf Weiß. Zeile darunter: „6-mal gelaufen · Bestzeit 39:43“. Neuer Ring zeichnet sich nach „Speichern“ in 0,8 s; bei „Bewegung reduzieren“ sofort da. Dunkel: Ringe #3A4049. Kleine Zeilensymbole bleiben ohne Ringe.
- Abnahme: Auf 4 sieht man 5 Innenringe, genau einen grün, keinen Kartenkasten; 14 zeigt weiter nur die gestrichelte Linie.
**Hausrunde-D2: Auswertung beruhigen** (Hausrunde-6-auswertung, 21, 24) Stört: Zeit, vier Werte, Karte, Lupe, Legende, Liste, Höhenprofil, Zählsatz und zwei Knöpfe; „Als Bild teilen“ ist unten abgeschnitten.
- Lösung: „Speichern“ (56 pt) fest unten, darüber 16 pt Weiß. Teilen als 44-pt-Symbol oben rechts neben dem Datum. Höhenprofil hinter „Alle Kilometer“. „Zählt für Seerunde“ entfällt, der Name steht oben. Legende bleibt. Frei werdende Höhe geht in die Karte.
- Abnahme: Kein angeschnittenes Element, genau ein Knopf, Karte mindestens 300 pt breit und frei stehend.
**Hausrunde-D3: Größte Schrift reparieren** (Hausrunde-26, 27, 16, 15, 19) Stört: „Woch/e“ bricht mitten im Wort (26); Wochengitter bleibt winzig (26); „km/mi“ und Schloss winzig neben Riesentext (27); Tempo verschwindet ganz (16); der Hinweis verdrängt das Wochenziel (27).
- Lösung: Ab Bedienungshilfe-Größe Umschalter als drei Zeilen zu 56 pt mit Haken. Gitter wird Liste „KW 52 · 12,4 km“ mit 10-pt-Balken. „km/mi“ unter das Etikett, volle Breite, 24 pt. Aufzeichnen: Werte untereinander, Tempo inklusive, Karte dafür 180 pt hoch. Hinweis gekürzt: „Alles bleibt auf diesem iPhone.“
- Abnahme: Kein Wort getrennt, Tempo auf 16 sichtbar, kein Bedientext unter 20 pt.
**Hausrunde-D4: „Schneller“ auf Weiß sichtbar machen** (Hausrunde-6, 21) Stört: Limette auf Weiß (rund 1,5:1) ist gegen Rot und Schwarz zu schwach; die gute Nachricht verschwindet. Gut/schlecht hängt nur an der Farbe.
- Lösung: Nur im Hellen schnelle Abschnitte 7 pt #B8E000 mit 1 pt Kontur #5E7300; langsam 5 pt #C8372D; gleich 3 pt #101217. Kilometerziffern 11 auf 13 pt, #4B5260.
- Abnahme: Auf einem Graustufen-Abzug sind alle drei Arten an der Strichstärke erkennbar.
**Hausrunde-D5: Zahlen und Heute-Ende** (Hausrunde-4, 6, 7) Stört: 40:19 minus 39:43 sind 36 s, 6 und 7 zeigen aber +35 s; bei einer Zeit-App kostet das Vertrauen. Auf 4 endet die Rundenliste angeschnitten und wiederholt die Seerunde von oben; „39:43 40:19“ erklärt nur ein winziges Etikett.
- Lösung: Abstand immer aus den angezeigten Sekunden rechnen. Unter der Woche nur die anderen Runden, höchstens zwei, ohne Karte, 60 pt je Zeile: links Name, rechts Bestzeit 20 pt, darunter „zuletzt +42 s“ wie auf 7.
- Abnahme: Überall +36 s; Seerunde steht auf 4 nur einmal; jede sichtbare Zeile ist vollständig.
**Hausrunde-D6: Kleintext und Bezahlseite** (Hausrunde-8, 9, 10) Stört: Etiketten um 10–11 pt (8); auf 10 schwebt der Nutzen als graue Punktkette, die Lupe verdeckt die Strecke; auf 9 ist der Hinweis ein grauer Block vor dem Ziel.
- Lösung: Nichts unter 12 pt. Auf 10 drei schwarze Zeilen 16 pt: „Live-Abstand zur Bestzeit“, „Vergleich je Kilometer“, „Monats- und Jahresbilanz“; Umriss 240 pt breit, damit die Lupe innen Platz hat. Auf 9 Hinweis ohne Fläche ans Seitenende.
- Abnahme: Lupe berührt auf 10 nur mit ihrem Zeiger die Linie; 9 beginnt mit dem Wochenziel.
