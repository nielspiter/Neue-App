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


---
# Runde 4 (23.12.)

# Hausrunde (Lapio) – Funktionsprüfung Runde 4, 23.12.
**Urteil: nicht bestanden.** H3 und H4 sind behoben, H1 und H2 nur teilweise. Eine Abkürzung kann weiter zur Bestzeit werden; der häufigste Fall (P1) ist gegenüber Runde 3 sogar neu.

**Stand:** d9039f8e2, verglichen mit 05dbbe990. Lauf 51305969059 (55 Tests, 0 Fehler) steht so nur in den Angaben der Erbauer; ich habe ihn **nicht selbst nachgesehen**, weder das Ergebnis noch den Stand. Der Kern ist in dieser Runde unverändert. Geprüft an Quelltext, Tests und einer Auswahl der Fotos, Reihen von Hand gerechnet. Pfade ab `Apps/Hausrunde/Sources/`.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| H1 Umwege, Abkürzungen | teilweise | Die zwei Reihen aus Runde 3 ergeben jetzt 24:40 (`Track/RouteMath.swift:93-113`). Rest: P1, P2 |
| H2 „Bestzeit“ aus Abkürzung | teilweise | Richtig, wenn die Länge stimmt (`Library.swift:17-22`). In der echten Reihenfolge weiter falsch: P1 |
| H3 VoiceOver „kürzer“ | behoben | `Library.swift:39-43`, benutzt in `TodayView.swift:172`, `RoutesView.swift:96` |
| H4 Lupe „km 5“ | behoben | `SummaryView.swift:225-240` |

## Mittel
**P1 Abkürzung beim zweiten Lauf wird Bestzeit (neu)** · `Library.swift:90-91`, `RouteMath.swift:97`. Eine Hausrunde entsteht erst beim zweiten Lauf und merkt sich **dessen** Länge als Anhaltspunkt. War dieser abgekürzt, gilt die Abkürzung als ganze Runde.
- 5,0 km in 25:00, dann 4,5 km in 23:15: Länge 4500 m, „Bestzeit 23:15“. Das ist genau der Fall H2. Runde 3 rechnete 4750 m und zeigte richtig 25:00.
- 5,0 / 4,8 / 5,0 km (25:00, 24:00, 24:40): Länge bleibt 4800 m, Bestzeit **24:00** statt 24:40. Runde 3 war richtig.
- Kommt noch eine zweite Abkürzung dazu, bevor drei ganze Runden da sind, braucht es danach fünf ganze in Folge. Wer abwechselt, behält die falsche Bestzeit dauerhaft. Dasselbe passiert, wenn beim zweiten Lauf in einer Pause ein Stück Weg fehlt.
- Die Tests übersehen es: Sie setzen als Anhaltspunkt 5000 m, obwohl der zweite Lauf die Abkürzung ist. So legt die App keine Runde an.

**P2 Fünfmal gleich abgekürzt: Abkürzung wird Bestzeit** · `RouteMath.swift:106-109`. 5,0 km in 25:00 und 24:40, dann fünfmal 4,8 km in 24:00: Länge 4800 m, Bestzeit 24:00. Die Erbauer nennen das als Grenze; verlangt ist „nie“. Fünf gleiche Umwege (5,3 km) löschen umgekehrt die echte Bestzeit. Der Test prüft bei den Abkürzungen nur die Länge und zeigt die falsche Bestzeit deshalb nicht.

**Lösung für P1 und P2** (von Hand an den Testreihen geprüft): 1. Anfangslänge ist die **längere** der ersten beiden Einheiten, nicht `measured`. 2. Eine andere Länge übernimmt nur, solange die bisherige auf einer einzigen Einheit steht (drei gleiche andere); ab zwei passenden nie mehr. Wer die Strecke wirklich ändert, nutzt „Hausrunde auflösen“.
- Ergibt 25:00, 24:40, 24:40; die Reihen aus Runde 3 und M2 bleiben richtig.
- Tests: die drei Reihen oben über den echten Weg `Library.assign` anlegen. `testUmwegeUndAbkuerzungen…` Zeilen 91–94 auf „bleibt bei 5000 m“ umstellen, Zeile 97 auf 1620.
- Grenze: Bei nur zwei verschiedenen Läufen ist nicht zu erkennen, welcher der Umweg war; die längere Strecke gibt nie eine zu schnelle Bestzeit. Eine ganze Runde und danach drei Abkürzungen bleiben ununterscheidbar.

**P3 Gratis-Test ohne jede Erinnerung** · Kern-Commit e5e4f9f78 fehlt. Er allein hilft nicht: Lapios eigene Bezahlseite plant nach dem Kauf keine Mitteilung (`PlusView.swift:197-212`), und die Kern-Funktion ist von der App aus nicht erreichbar (`Reminders.scheduleTrialReminder` ist nicht `public`). Der eigene Text `core.trial.notification` sagt in allen 8 Sprachen noch „endet morgen“. Versprochen wird auf der Bezahlseite keine Erinnerung. · Lösung: Commit übernehmen, Funktion im Kern öffentlich machen, nach `.active` mit Gratis-Tagen aufrufen, Text in 8 Sprachen wie im Kern (bald, spätestens 24 Stunden vorher kündigen, wo).

## Niedrig
- **P4 Gegenrichtung (nicht neu):** Eine Runde andersherum gilt als dieselbe (`RouteMath.swift:147-157` prüft keine Richtung). Länge und Gesamtzeit stimmen, aber die Abstände je Kilometer vergleichen verschiedene Wegstücke. · Lösung: Lage bei einem Viertel der Strecke vergleichen; bei Gegenrichtung nur den Gesamtabstand zeigen.
- **P5 Mitternacht (nicht neu):** Bleibt „Heute“ von Sonntag auf Montag offen, steht dort weiter die alte Woche, bis man die App neu öffnet (`TodayView.swift:103-106`). · Lösung: auf `NSCalendarDayChanged` neu zeichnen.

## Nachgerechnet, ohne Befund
Halbe Runde: über 10 % kürzer, wird nicht zugeordnet. Pause: Zeit und Weg zählen nicht; fehlt mehr als 2 % Weg, heißt der Lauf „kürzer“. GPS-Streuung 1 % und 1,5 %: überschlägig 5 % und 13 % ganze Runden als „kürzer“, das passt zu den Angaben (4 %, 12 %). Rangfolge zählt Läufe, nicht Längen. Alte Daten laden: kein Feld geändert. Verwerfen fragt nach, Teilen und GPX sind erhalten, „Bewegung reduzieren“ beachtet. Texte: 243 Schlüssel in jeder der 8 Sprachen, kein entfernter wird noch benutzt.

## Tests
50 → 55, keiner verschwunden, 5 neu, echte Regeln. Zwei geändert: `testAbkuerzungHatKeinenAbstand` (wie verlangt, aber mit unechtem Anhaltspunkt, siehe P1), `testAbschnitteFuerDieFarben` (neue Strichstärken, berechtigt).

**Nur am Gerät:** echte GPS-Streuung, VoiceOver, neuer Ring nach dem Speichern, Standort entzogen.
**Inhaber:** Apple Health in TestFlight, Feldtest, Ja zum Einreichen.


# Hausrunde (Lapio) – Design-Blindprüfung
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 8 · Handwerk 8

**Muss bleiben:** die eigene Runde als Zeichnung statt Landkarte (4-heute, 6-auswertung); die Lupe „Du / Bestzeit“ mit der riesigen Sekundenzahl (5-aufzeichnen); Limettengrün #B8E600 nur für Bestzeit/schneller; die geometrische Schrift mit dünnen Zahlen; die Bezahlseite, die das Produkt selbst zeigt (10); die gestrichelte offene Runde am ersten Tag (14).

**9 erreichbar?** Ja, mit gezielten Verbesserungen; die Grundidee (Runde als Zeichen, Abstand zu sich selbst) trägt und braucht keinen Ersatz.

## Aufgaben nach Wirkung
**Hausrunde-D1 – Markenzeichen: Ringe lesbar machen** (4-heute, 11-heute-dunkel, 20-heute-en)
Stört: Um die Seerunde liegen feine Ringe und einer in Grün, nirgends steht, was sie bedeuten. Das schönste Element wirkt dadurch wie Schmuck.
Lösung: Genau ein Ring je Lauf (höchstens 12, danach die letzten 12), ältester innen; Abstand der Ringe 4 pt, Linie 1 pt #C3CBD3, Bestzeit-Ring 2,5 pt #B8E600. Am grünen Ring außen rechts oben kurzer Strich 12 pt und „39:43“ in 15 pt halbfett #101318. Zeile unter dem Namen neu: „6 Läufe, 6 Ringe. Grün ist deine Bestzeit.“ (15 pt, #5F6873); „Bestzeit 39:43 · schon 6-mal“ entfällt. Nach „Speichern“ wächst der neue Ring in 0,8 s einmal um die Runde.
Abnahme: Bei 6 Läufen sind 6 Ringe zählbar, der grüne trägt seine Zeit, der Satz erklärt beides.

**Hausrunde-D2 – Farben der Auswertung ehrlich abstufen** (6-auswertung, 6b-alle-kilometer, 21, 24)
Stört: Kilometer 3 (−2 s) und 4 (+2 s) sind so kräftig grün/rot wie Kilometer 6 (+24 s), +1 s dagegen ist „gleich“. Die Runde schreit rot, das Problem liegt aber nur bei Kilometer 5 und 6.
Lösung: Bis ±3 s „gleich“ (#101318, 3 pt). Darüber Strichstärke nach Abstand: 4–9 s 4 pt, ab 10 s 7 pt. Rot #C9342B, Grün #B8E600 mit dunkler Kante wie bisher. In der Tabelle 6b dieselbe Farbe nur für Abstände ab 4 s (Rot als Schrift; Grün als 8-pt-Punkt vor der Zahl, weil grüne Schrift auf Hell nicht lesbar ist).
Abnahme: Auf 6-auswertung sind Kilometer 5 und 6 auf den ersten Blick die dicksten roten Stücke, 3 und 4 sind schwarz.

**Hausrunde-D3 – Auswertung: Satz statt Leerraum** (6-auswertung, 6c-gespeichert)
Stört: Die Lupe wählt Kilometer 6, sagt aber nicht warum; unter „Alle Kilometer“ bleiben etwa 80 pt leer.
Lösung: Direkt unter der Zahlenzeile ein Satz, 17 pt mittel, #101318: „Zwei Drittel davon verlierst du auf Kilometer 6.“ (nur aus Messwerten gerechnet; bei neuer Bestzeit „Am meisten gewonnen: Kilometer 2.“). Runde 8 % größer.
Abnahme: Satz steht über der Runde und nennt denselben Kilometer wie die Lupe; Lücke über „Speichern“ höchstens 48 pt.

**Hausrunde-D4 – Größte Schrift: das Zeichen nicht verlieren** (17-auswertung, 18-runden, 19-bezahlseite)
Stört: In 17 fehlt im ersten Blick die Runde, und nichts zeigt, dass es weitergeht; in 18 brauchen Untertitel und Filter die halbe Höhe, die Zeit der ersten Runde ist angeschnitten; in 19 stößt „Vergleich“ fast an den Knopf.
Lösung: 17: „Seerunde · Mo. 21. Dez.“ auf höchstens 28 pt begrenzen, „+36 s“ auf 40 pt, Runde (Höhe 180 pt) direkt nach „+36 s“, Rest darunter. 18: Untertitel entfällt ab dieser Größe, Filter als eine Zeile „Alle ⌄“ mit Menü. 19: unter dem rollenden Teil 24 pt Abstand und weiße 16-pt-Ausblendung vor dem Knopf.
Abnahme: 17 zeigt die Runde ganz ohne Rollen; 18 zeigt „39:43“ ganz; 19 ohne Text näher als 16 pt am Knopf.

**Hausrunde-D5 – Verlauf: Wochenbild ruhiger, Zahl mit Einheit** (8-verlauf)
Stört: Schwarze Klötzchen sind das schwerste Element der App, rechts stehen nackte Zahlen ohne „km“.
Lösung: Kasten (Fläche, Rand, Schatten) entfällt, Raster direkt auf Weiß; Balken 10 pt breit, alte Wochen #AEB7C0, laufende Woche #101318; „km“ als Spaltenkopf rechts (13 pt, #5F6873) auf Höhe der Wochentage.
Abnahme: Nur KW 52 ist schwarz, über „12,4“ steht „km“, kein Kasten um das Raster.


# Hausrunde (Lapio) – Funktionsprüfung Runde 5, 24.12.
**Urteil: nicht bestanden.** Die fünf alten Punkte sind behoben, die feste Referenzstrecke ist der richtige Weg. Offen ist ein mittlerer Punkt: Kleinere Abkürzungen und fehlende Stücke nach einer Pause gelten weiter als ganze Runde und werden Bestzeit.

**Stand:** beeb03e4c gegen d9039f8e2. Lauf 51515629226 selbst nachgesehen: grün, 68 Tests, 0 Fehler. Der App-Ordner des Prüfstands 7a58fa460 unterscheidet sich nur in `screenshots.txt`, der Kern ist gleich. Pfade ab `Apps/Hausrunde/Sources/`.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| P1 Abkürzung beim zweiten Lauf | behoben | `Library.swift:105-116`: Die längere Einheit ist Referenz. Rest: R1 |
| P2 Fünfmal gleich abgekürzt | behoben | Die Referenz ändert sich nie von selbst; es wird gefragt (`Library.swift:134-140`) |
| P3 Erinnerung vor Testende | behoben (Quelltext) | `TrialReminder.swift:16-54`, `PlusView.swift:218-223`: zwei Tage vorher; entfällt nach Kündigung beim nächsten Öffnen |
| P4 Gegenrichtung | behoben | `RouteMath.swift:147-150`, `SummaryView.swift:116-118` |
| P5 Mitternacht | behoben | `Views/NewDay.swift:20-31` |

## Mittel
**R1 Fehlender Weg zählt als ganze Runde** · `Track/RouteFit.swift:32,41-47`. Die Regel sieht nur Stücke ab 75 m, die über 40 m daneben liegen, und nimmt bis 6 % weniger Länge hin. Vorher galten schon 2 % weniger als „kürzer“. Nachgebaut in Python mit wanderndem GPS-Fehler (4 m), Tempo 5:00/km:
- **Pause gedrückt, 100 m weitergegangen, „Weiter“:** 5 km und 3 km in 100 % der Fälle ganze Runde, 30 s zu schnell. Bei 120 m noch in 73 bis 80 %. Die App kennt die Lücke (`gap`), nutzt sie hier aber nicht. Bei 3 km fehlen 3,5 %; die alte Regel meldete das als „kürzer“.
- **Drei Ecken einer 5-km-Runde abgeschnitten** (123 m, 2,5 %): in 92 % ganze Runde, 37 s zu schnell.
- **Hin und zurück, 40 m vor der Wende umgedreht** (ohne GPS-Fehler gerechnet): 1,5 und 3 km gelten als ganz, 24 s zu schnell.
- Lösung in `RouteFit.of`, vor `return .whole`: 1. Summe der Luftlinien über alle Punkte mit `gap` größer 30 m: `.shorter`. 2. `share < 0.98` und mindestens **ein** Referenzpunkt über 40 m daneben: `.shorter`.
- Wirkung nachgerechnet: Pausen 0 %, drei Ecken 4 %, Wende erkannt. Ehrliche Runden bleiben ganz (GPS-Fehler 4 m: 400 von 400 wie bisher; 8 m: 398 von 400 wie bisher; 12 m: 212 statt 245).
- Tests: Pause mit 100 m, Hin und zurück mit 40 m, drei Ecken, über `Library.save`. Fall 15 prüft nur 300 m. Bereits gespeicherte `fitRaw` neu messen (`rule` auf 2).

## Niedrig
- **R2 Viele Bahnrunden:** 16 statt 17 oder 19 statt 20 Runden zu 400 m gelten als ganz, 2:00 zu schnell; bei 10 Runden wird es erkannt. · Lösung: zählen, wie oft der Lauf am Start der Referenz vorbeikommt, sonst als Grenze in `APP.md` nennen.
- **R3 Frage bleibt hängen:** Löscht man gefragte Läufe, bis nur einer übrig ist, verschwindet die Karte, `offer` bleibt stehen. Diese Runde fragt nie wieder und verdeckt Fragen anderer Runden (`TodayView.swift`, `offer`; `Library.swift:135`). · Lösung: `offer` beim Löschen auf nil, wenn weniger als zwei übrig sind.
- **R4 Alter Name nach dem Umzug:** „Runde 1 · 4,5 km“ heißt weiter so, obwohl darunter jetzt 5,0 km steht (`Library.swift:169-178`). · Lösung: unveränderte Standardnamen mitziehen.
- **R5 „Alle Einheiten löschen“ nennt nicht alles** (nicht neu): In Apple Health geschriebene Trainings bleiben, ebenso die Merkliste `hr.health.ignored` und die Teilen-Dateien im Zwischenordner (GPX mit Startort, `Library.swift:263-271`). · Lösung: Dateien mitlöschen; Satz „In Apple Health bleiben sie, dort löschst du sie selbst.“
- **R6 STORE.md Zeile 40 und 67:** „3,99 €/Monat oder 24,99 €/Jahr, 7 Tage gratis“ klingt nach Test für beide Abos. · Lösung: „7 Tage gratis beim Jahresabo“.

## Nachgerechnet, ohne Befund
8er-Runde (Schleifen vertauscht: ganz; nur eine Schleife: gehört nicht dazu), Start bis 140 m weiter auf dem Rundweg: gilt, ab 200 m eigene Runde. Doppelt gelaufen: eigene Runde. 420-m-Runde mit Diagonale: gehört nicht dazu. 130 m vor dem Ende Schluss: „kürzer“, 74 m: noch ganz (22 s). Bei sehr schlechtem GPS (12 m) gelten rund 40 % der ehrlichen Runden nicht, bei 8 m unter 1 %.
Ja, Nein und Liegenlassen: Die alte Bestzeit bleibt immer; die Frage steht, bis man antwortet. Umzug alter Daten: nur neue, freiwillige Felder, wiederholbar, nichts gelöscht. Aufzeichnen im Hintergrund, Standort abgelehnt, abgebrochene Aufzeichnung: Code unverändert, Tests vorhanden. Preise mit Betrag, Tag der Abbuchung, Weg zum Kündigen; der Kauftext nimmt Gratis-Tage je Abo von Apple. PrivacyInfo nennt Einstellungen und Datei-Zeitstempel (C617.1); Standort und Health verlassen das Gerät nicht. Neue Texte in 8 Sprachen vorhanden.

## Tests
55 → 68: 14 neu, 1 verschwunden. `testUmwegeUndAbkuerzungenVerfaelschenNichts` ist berechtigt ersetzt (die geprüfte Rechnung gibt es nicht mehr), die Falltabelle geht durch den echten Speicherweg. `testKuerzereRundeIstKeineBestzeit` ist strenger geworden. Farben ab 3 statt 2 s und 12 statt 6 Ringe folgen neuen Vorgaben. Lücke: R1.
Kern: gleicher Stand (844cfbdb) in Lauf 51381189771. Der Kern-Auftrag wurde dort übersprungen, die Kern-Tests liefen aber als Schritt im Paketlotse-Auftrag: 106 Tests, 0 Fehler, mit `testTrialReminderLeavesTimeToCancel`.

**Nur am Gerät:** echte GPS-Streuung, Mitteilung und Testabo, Akku, VoiceOver, Umlauf des neuen Rings. **Inhaber:** Feldtest mit Abkürzung und Pause, Testabo in TestFlight, Apple Health, Ja zum Einreichen.

## Design Runde 5
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 9 · Handwerk 7

**Muss bleiben:** die Strecke als Zeichnung mit einem Ring je Lauf (4-heute, 11-heute-dunkel); die Lupe „Du / Bestzeit“ beim Laufen (k5); die Auswertung mit EINEM Satz und dickerer Linie, wo Zeit verloren ging (6, 24); dünne große Ziffern, Schwarz-Weiß plus Limette; Zeilen statt Karten (k7, 8); die ehrliche Bezahlseite mit Abbuchungsdatum (10).
**Stört nicht, nichts tun:** Begrüßung (1), Verlauf (8), Runden (k7), Kilometer-Tabelle (k6b), Dunkelmodus (11, 24), Aufzeichnen auch mit größter Schrift (k5, k16).

## Aufgaben nach Wirkung
**Hausrunde-D1 – Lupe verdeckt Schließen-Kreuz** (k23-bezahlseite-pl; Vorstufe k10, 10)
Stört: Die Lupe sitzt links über dem Kreuz; das Kreuz wirkt durchgestrichen und ragt in den Kreis. Auf k10 und 10 verdeckt die Lupe einen großen Teil der Strecke. Die Lage wechselt je Sprache.
Lösung: Auf der Bezahlseite feste Lage in allen Sprachen, nicht aus der Textbreite berechnen. Kreuz in eigener 44 × 44 pt Fläche oben links, Bild frühestens 8 pt daneben. Lupe 88 pt statt rund 116 pt Durchmesser, Mitte = Mitte der Strecke, Beschriftung 12 pt; passt ein Wort nicht, steht es außerhalb des Kreises.
Abnahme: k23, k10 und 10 zeigen dieselbe Anordnung; Kreuz frei auf Weiß; rundum ist die Streckenlinie sichtbar.

**Hausrunde-D2 – Startknopf fällt bei größter Schrift weg** (k15-heute-groesste-schrift)
Stört: „Lauf starten“ ist halb hinter der Menüleiste abgeschnitten; der graue Satz „6 Läufe, 6 Ringe …“ braucht drei Zeilen und verdrängt den einzigen wichtigen Knopf.
Lösung: Ab den Bedienungshilfe-Schriftgrößen „Lauf starten“ (56 pt hoch, #101318) fest 12 pt über der Menüleiste; Ringbild höchstens 150 pt hoch; der graue Satz wandert unter Rad/Gehen.
Abnahme: k15 und 15 zeigen Titel, Ringe, Rundenname und den ganzen Startknopf ohne Scrollen.

**Hausrunde-D3 – Kaufseite klein: Nutzen angeschnitten** (k10-bezahlseite, k23-bezahlseite-pl)
Stört: Vom Nutzen ist nur eine Zeile lesbar, die nächste verschwindet im Weiß; „Ohne Abo zeichnest du weiter alles auf“ fehlt im sichtbaren Bereich.
Lösung: Bei Höhe unter 700 pt Bild auf 96 pt Höhe, Titel 26 pt mit Zeilenabstand 30 pt (heute rund 43 pt), Preiszeilen je 52 pt. Nutzen in EINER Zeile direkt unter dem Titel, 15 pt #101318, höchstens zwei Umbrüche: „Live-Abstand, Abschnittsvergleich, Bilanz“. Darunter der Gratis-Satz 13 pt #5F6673.
Abnahme: k10 und k23 zeigen Bild, Titel, Nutzen, beide Preise, Gratis-Satz und Knopf vollständig, keine halb ausgeblendete Zeile.

**Hausrunde-D4 – Größte Schrift: zwei verschiedene Kaufseiten, Kosten nicht am Knopf** (19-bezahlseite-groesste-schrift, k19, bezahlseite-groesste-schrift)
Stört: Eines der Bilder zeigt eine fremde Standardseite (andere Schrift, Läufer im schwarzen Kästchen, „kostenlos“ statt „gratis“). Auf der eigenen Seite (19, k19) fehlt beim Knopf jeder Hinweis auf die Abbuchung.
Lösung: Nur die eigene Seite in allen Schriftgrößen verwenden, Standardseite entfernen. Unter die Knopfbeschriftung als zweite Zeile im Knopf „danach 24,99 € im Jahr“ (mindestens 17 pt, Weiß), folgt der Auswahl.
Abnahme: Alle drei Bilder haben dieselbe Schrift und denselben Aufbau; Preis nach der Probe steht im Knopf.

**Hausrunde-D5 – Markenzeichen: die Ringe erzählen den letzten Lauf** (4-heute, k4-heute, 11-heute-dunkel)
Stört: Die Ringe sind das Beste an der App, aber alle grauen sind gleich und sagen nur die Anzahl. Der letzte Lauf fehlt, obwohl er bei Arbeitsweg und Kirchberg-Schleife steht („zuletzt +18 s“). Der Bestzeit-Ring in Limette ist auf Weiß schwach.
Lösung: Äußerster Ring = letzter Lauf, 2,5 pt, in den Farben der Auswertung: Limette #B8E600 wo schneller, #C9342D wo langsamer, sonst #101318. Kleine Beschriftung unten rechts am Ring „zuletzt +36 s“, 13 pt, Linie wie bei 39:43. Bestzeit-Ring behält Limette mit 0,5 pt Kontur #5E7A00 (wie in 6-auswertung). Übrige Ringe 1 pt #C9D0D8. Nach „Speichern“ zeichnet sich der neue Ring in 0,8 s ab dem Startpunkt um die Runde; bei „Bewegung reduzieren“ sofort da.
Abnahme: Auf 4-heute sieht man ohne Lesen, wo der letzte Lauf langsamer war; genau ein Ring trägt Rot; 39:43 und „zuletzt“ überlappen nichts.

**Hausrunde-D6 – Auswertung bei größter Schrift: Legende vor dem Ergebnis** (17-auswertung-groesste-schrift, k17)
Lösung: Reihenfolge Zeit, Abstand, Satz „Zwei Drittel davon …“, Strecke, Kennzahlen untereinander, Legende zuletzt. Abnahme: Der Satz ist auf 17 ohne Scrollen lesbar, die Legende nicht mehr davor.


# Hausrunde (Lapio) – Funktionsprüfung Runde 6, 24.12.
**Urteil: nicht bestanden.** Für Läufe, die das iPhone aufzeichnet, ist die neue Regel gut. Offen sind zwei mittlere Punkte: Läufe der Apple Watch mit Pause umgehen die Regel (nicht neu, bisher übersehen), und der neue farbige Ring malt andersherum gelaufene Runden an die falsche Stelle.

**Stand:** 69cf463c6 gegen beeb03e4c. Lauf 51597002864 selbst nachgesehen: grün, 81 Tests, 0 Fehler. App-Ordner des Prüfstands cd700ab9d gleich bis auf `screenshots.txt`, Kern unverändert. Pfade ab `Apps/Hausrunde/Sources/`.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| R1 Fehlender Weg | iPhone: behoben, Rest R9; Apple Watch: offen, R7 | `Track/RouteFit.swift:52-53` |
| R2 Bahnrunden | behoben | `RouteFit.swift:67-81`; 11/12 und 24/25 bei 0 und 4 m immer erkannt |
| R3 Frage bleibt hängen | behoben | `Library.swift:224-234`, `TodayView.swift:149` |
| R4 Alter Name | behoben | `Library.swift:204-218` |
| R5 Alles löschen | behoben | `Library.swift:270-328`, `me.delete.keeps`, Test über alle Schlüssel |
| R6 STORE.md | behoben | Zeilen 40 und 67 |

## Mittel
**R7 Apple-Watch-Läufe mit Pause** · `HealthLink.swift:66-75,166`. Die Dauer kommt ohne Pausen aus Health, die Punkte tragen aber die Uhrzeit mit Pausen und nie das Zeichen für eine Lücke (`gap`).
- **Falsche Bestzeit:** Pause gedrückt, 100 bis 250 m weitergegangen, „Weiter“: gilt bei 0 und 4 m Streuung in 100 % der Fälle als ganze Runde, 30 bis 75 s zu schnell.
- **Falsche Zahlen auch im Stehen:** 2 Minuten Pause bei km 2,5, sonst 10 s je km schneller: gesamt −50 s, aber „Kilometer 3: +1:50“ und roter Ring. Ist dieser Lauf die Bestzeit, liegt der Live-Abstand nach der Stelle 2 Minuten daneben.
- STORE.md wirbt mit der Übernahme von der Apple Watch.
- **Lösung:** Pausen aus `workout.workoutEvents` lesen (pause/resume, motionPaused/motionResumed). In `points(from:start:)` Punkte in der Pause weglassen, Pausenzeit abziehen, am ersten Punkt danach `gap = true`. Schon übernommene Läufe mit `source == .health` einmal neu aus Health lesen. Tests: 100 m in der Pause ist „kürzer“; Pause im Stehen: Summe der Abschnitte gleich Dauer.

**R8 Farben am Ring gespiegelt** · `Views/Graphics.swift:118-130`. Geprüft wird nur, ob der letzte Lauf und die Bestzeit dieselbe Richtung haben, nicht die Referenz, auf die gemalt wird. Ist die Referenz links herum entstanden und laufen Bestzeit und letzter Lauf rechts herum, steht Rot von Kilometer 1 am Ort von Kilometer 5. „zuletzt +36 s“, der Vorlesetext und die Auswertung stimmen, das Bild auf „Heute“ widerspricht ihnen. Trifft Plus-Nutzer, die ihre Runde in beiden Richtungen laufen.
- **Lösung:** `RouteMatcher.isReversed(mine, shape)` prüfen und dann die Abschnitte vom Ende der Referenz zählen (`shape` umdrehen, `splitIndex` rechnen, Ergebnis umdrehen). Test: Referenz A, zwei Läufe B, Verlust auf km 1: Rot liegt am Ende der Referenz.

## Niedrig
- **R9 40 m vor der Wende umgedreht:** zählt bei 4 m Streuung in 69 % als ganz, 24 s zu schnell (Erbauer: 47 %); ab 60 m nur noch 2 %. Eine Ecke von 90 m (52 m kürzer) zählt in 35 % als ganz. In `APP.md` für die Wende genannt. · Lösung: Bei mehr als 1 % weniger Länge genügt ein Referenzpunkt über 30 m; vorher gegen ehrliche Runden rechnen.
- **R10 Ehrliche Runde fällt heraus, und niemand kann es ändern:** Sie heißt dann „kürzere Runde“, „mit Umweg“ oder „andere Strecke“ und wird nie Bestzeit. Es gibt nur Löschen. Gratis steht das Wort in der Runde, nicht in der Auswertung (`SummaryView.swift:198-206`).
  Wie oft: bei 4 m praktisch nie, bei 8 m 0 bis 5 %, bei 12 m 7 bis 57 %. 12 m gibt es vor allem zwischen hohen Häusern. **Neu dazu:** mehrere lange Pausen im Stehen. Drei zu je 60 s: bei 6 m 7 %, bei 8 m 42 % (der Erbauer nennt 1 %; er rechnet die Drift im Stehen offenbar kleiner). Sehr kurze Runde (600 m): bei 4 m 5 %, bei 8 m rund 25 %.
  Lösung: In der Einheit „Das war die ganze Runde“ anbieten, eigene Angabe geht vor Messung und bleibt beim Neumessen. Eine Pause erst ab 30 m Abstand zählen, dann ganz.
- **R11 Einzelne Einheit löschen** lässt ihre schon erzeugte GPX- und Bilddatei im Zwischenordner (`Library.swift:224-230`, GPX mit Startort). „Alle löschen“ räumt sie weg. · Lösung: beide Dateien mitlöschen.

## Nachgerechnet (eigener Nachbau, glatt wandernder GPS-Fehler, je 120 bis 200 Läufe)
- **Ehrlich, bei 0 und 4 m ganz:** 5-km-Ring, 3-km-Ring, Acht, Acht mit vertauschten Schleifen, Hin und zurück mit Stich, Stadtblock, Bahn 12 Runden, andersherum, Start 90 m weiter; je 100 %. 600 m: 95 % bei 4 m.
- **Falsch:** Pause mit 35 m Weg bei 4 m noch 5 % ganz, ab 50 m 0 %. Vier Ampeln zu je 18 m: 0 %. Nur eine Schleife der Acht und doppelt gelaufen: gehören nicht zur Runde.
- **Neumessen** (`Library.swift:170-200`): Es ändern sich nur Bewertung, Standardname und Frage. Nichts wird gelöscht oder umgeteilt. Bei Abbruch beginnt es beim nächsten Start von vorn, weil die Fassung zuletzt gesetzt wird.
- **Farben im Beispiel:** Bild 4 und Bild 6 stimmen Kilometer für Kilometer überein.
- **Kauf:** Test nur beim Jahresabo, Tage kommen je Abo von Apple. Betrag, Tag der Abbuchung, Erinnerung zwei Tage vorher und Kündigungsweg stehen da (k10, k19). C617.1 passt: Der Kern liest Dateidaten nur im eigenen Bereich (`AI/ResultCache.swift:40,62-65`). Nichts verlässt das Gerät ohne Zutun.
- **Anzeige:** 278 Texte in 8 Sprachen, kein Knopf verloren, Kreuz 44 pt, Startknopf bei größter Schrift sichtbar (k15), Ring ohne Bewegung bei „Bewegung reduzieren“. Mitternacht unverändert.

## Tests
68 → 81: 13 neu, kein älterer verschwunden, geändert oder abgeschwächt. `testZuletztAmRing` ist neu und wurde innerhalb der Runde angepasst; die Ausnahme für den geraden Weg ist begründet. Echte Regeln über den Speicherweg. Lücken: R7 (kein Test mit Pause aus Health), R8 (nur „andersherum als die Bestzeit“).

**Nur am Gerät:** echte GPS-Streuung und Drift im Stehen, Pausen aus Apple Health, Mitteilung und Testabo, VoiceOver.
**Inhaber:** Feldtest mit Pause und beiden Richtungen, ein Apple-Watch-Lauf mit Pause, Testabo in TestFlight, Ja zum Einreichen.

## Design Runde 6
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 9 · Handwerk 8

**Warum Handwerk 8:** Auf dem kleinen iPhone verschwinden wichtige Inhalte ohne jeden Hinweis: die dritte Aussage der Begrüßung (k1-begruessung), beide Antworten auf „Ist das deine neue Runde?“ (k29-neue-runde), die Farberklärung der Auswertung (k6-auswertung). Großes iPhone und dunkle Fassung sind sauber.

**Muss bleiben:** Ringe um die eigene Strecke, je Lauf einer (4-heute) · Lupe mit „Du“ und „Bestzeit“ (5-aufzeichnen) · eine riesige Zahl mit ganzem Satz „hinter deiner Bestzeit“ · „Zwei Drittel davon verlierst du auf Kilometer 6.“ (6-auswertung) · Weiß, Schwarz, ein Grün · Wochenraster (8-verlauf) · ehrliche Bezahlseite mit Abbuchungsdatum (10-bezahlseite) · dunkle Fassung.

## Aufgaben nach Wirkung (Maße in pt)
**Hausrunde-D1 · Markenzeichen: der neue Ring** (6c-gespeichert)
- Stört: Nach „Speichern“ sieht alles gleich aus, nur Knopf weg und X da. Der schönste Gedanke der App, jeder Lauf wird ein Ring, fehlt genau im Moment der Belohnung.
- Lösung: Nach dem Tipp wird aus der Streckenzeichnung in 0,8 s der Ringkörper von „Heute“: innen die Strecke, die alten Ringe 1 pt in #C9D0D8, die Bestzeit 3 pt in #B6E600. Der neue Lauf legt sich als äußerster Ring (4 pt, Farben je Kilometer) vom Startpunkt aus einmal rundherum, am Ende ein leichtes Tippen. Lupe und Kilometerzahlen blenden aus. Darunter 22 pt halbfett „Ring 6 auf der Seerunde“. Bei neuer Bestzeit läuft der Ring ganz grün: „Neue Bestzeit“. Bei reduzierter Bewegung sofort das Endbild. Tipp auf die Zeichnung zeigt wieder die Kilometer.
- Abnahme: 6c zeigt sechs Ringe, den äußersten farbig, und die Zeile „Ring 6 auf der Seerunde“; klar anders als 6-auswertung.

**Hausrunde-D2 · Frage ohne sichtbare Antworten** (k29-neue-runde)
- Stört: Die Karte endet hinter der Menüleiste mitten im Satz, beide Antwortknöpfe sind unsichtbar.
- Lösung: Nur bei offener Frage auf kleinen Geräten: Abstand „Heute“ zur Zeichnung 16, Zeichnung 120 hoch (heute etwa 173). Kartentext kürzen auf „3-mal 6,9 km statt 7,4 km. Die alte Bestzeit bleibt.“ Kartenrand innen 14, Knöpfe 44 hoch.
- Abnahme: „Ja, eigene Runde“ und „Nein, Ausnahme“ stehen auf k29 ohne Wischen ganz über der Menüleiste.

**Hausrunde-D3 · Dritte Aussage der Begrüßung fehlt** (k1-begruessung)
- Stört: „Kein Konto. Deine Einheiten liegen auf deinem iPhone.“ ist hinter „Weiter“ verschwunden; „keine Ranglisten.“ klebt etwa 10 über dem Knopf. Niemand ahnt, dass noch etwas kommt.
- Lösung: Auf kleinen Geräten Zeichnung 110 hoch (heute etwa 178), Abstand darunter 24, Trennabstände je 10. Nichts kürzen.
- Abnahme: Alle drei Aussagen vollständig, mindestens 16 Luft über dem Knopf.

**Hausrunde-D4 · Farben ohne Erklärung** (k6-auswertung, k21, k24)
- Stört: „schneller / langsamer / gleich“ und „Alle Kilometer“ liegen unsichtbar unter „Speichern“; die Zeichnung füllt den Platz so genau, dass die Seite fertig aussieht.
- Lösung: Auf kleinen Geräten Zeichnung 180 hoch (heute etwa 237), Lupe 92 Durchmesser, Abstand Satz zur Zeichnung 20. Farberklärung direkt darunter, dann „Alle Kilometer“ mit 44 Höhe.
- Abnahme: Farberklärung und „Alle Kilometer“ stehen auf k6 vollständig über „Speichern“.

**Hausrunde-D5 · Größte Schrift: Nebenwege vor der Aussage** (15-heute-groesste-schrift, k15)
- Stört: Zwei bildschirmbreite Flächen „Rad“ und „Gehen“ stehen vor „zuletzt +36 s“; auf k15 fehlt die Angabe ganz, der bunte Außenring bleibt unerklärt.
- Lösung: Unter „Seerunde“ sofort „zuletzt +36 s“ in #5F6673. „Rad“ und „Gehen“ nebeneinander, je halbe Breite, 56 hoch, ohne Symbol, Schrift höchstens 28. „Lauf starten“ bleibt unten fest.
- Abnahme: k15 zeigt Name, „zuletzt +36 s“, eine Reihe mit zwei Knöpfen und „Lauf starten“ ohne Überdeckung.
