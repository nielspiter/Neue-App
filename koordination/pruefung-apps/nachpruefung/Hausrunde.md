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


# Hausrunde (Lapio) – Funktionsprüfung Runde 7, 25.12.
**Urteil: nicht bestanden, ein mittlerer Punkt (U1).** R7, R8, R10 und R11 sind behoben. Die neue Pausenregel für R10 hat aber einen Schutz geöffnet, der in Runde 6 noch hielt: Wer in mehreren Pausen je ein kurzes Stück weitergeht, bekommt wieder eine falsche Bestzeit. Die Regel entstand aus unserem eigenen Vorschlag zu R10; der war zu grob.

**Stand:** 559c22536 gegen 69cf463c6. Pfade ab `Apps/Hausrunde/Sources/`. Gerechnet mit eigenem Nachbau (`arbeit/hr11.py`, `hr11b.py`, je 60 Läufe). Nichts am Gerät gesehen.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| R7 Pausen aus Health | behoben | `HealthLink.swift:67-171`; gedrückt, automatisch, mehrere, überlappend, am Anfang, bis zum Ende offen: im Quelltext richtig |
| R8 Farben gespiegelt | behoben, Rest U4 | `RouteBook.swift:157-164`; Umkehrung nachgerechnet, Test über 8 Kombinationen |
| R9 40 m vor der Wende | als Grenze vertretbar, klein | siehe unten |
| R10 Eigene Angabe | behoben, löst U1 aus | `Library.swift:8-10,135-140`; bleibt beim Neumessen und Neulesen, rücknehmbar |
| R11 Dateien | behoben | `Library.swift:269-277,356-361` |

**R9 nachgerechnet:** Die Begründung stimmt. Mit „99 % / 30 m“ bleiben bei 8 m Streuung auf dem 5-km-Ring nur 83 statt 98 % der ehrlichen Runden ganz (bei 4 m kostet sie nichts).
Die Grenze ist aber größer als genannt: hin und zurück 3 km bei 4 m Streuung 55 % als ganz (Erbauer 28 %), bei 5 km sogar 85 %, je 24 s zu schnell. `APP.md` („in gut der Hälfte erkannt“) stimmt für 5 km nicht. Der Nutzer bekommt keinen Hinweis. Bleibt klein: höchstens etwa 60 m, nur beim bewusst früheren Umdrehen.
Lösung: Zahl in `APP.md` berichtigen; bei mehr als 1 % weniger Länge neben der Zeit „80 m kürzer gemessen“ zeigen.

## Mittel
**U1 Kurze Wege in mehreren Pausen zählen nicht mehr** · `Track/RouteFit.swift:38,59-66`. Jede Pause unter 30 m gilt als null, egal wie viele es sind.
- **Ablauf:** 5-km-Stadtrunde, an jeder Ampel „Pause“, über die Straße gehen, drüben „Weiter“. Das Stück fehlt in Zeit und Strecke, der Lauf gilt als ganze Runde und wird Bestzeit, ohne Hinweis. Gilt für iPhone und Apple Watch.

| Als ganze Runde gewertet | Runde 6, 0 / 4 m Streuung | jetzt, 0 / 4 m | Vorteil |
|---|---|---|---|
| 4 Pausen zu 18 m | 0 / 8 % | 100 / 86 % | rund 22 s |
| 6 Pausen zu 18 m | 0 / 0 % | 100 / 93 % | 32 s |
| 4 Pausen zu 24 m | 0 / 0 % | 100 / 46 % | 29 s |

- **Warum mittel:** falsche Bestzeit ohne Hinweis, und ein schon bestätigter Schutz ist weg. Die Schwere ist ein Grenzfall: Wer in der Pause steht, ist nicht betroffen.
- **Lösung (nachgerechnet):** Die 30-m-Regel je Pause bleibt. Dazu den Weg über alle Lücken **in Laufrichtung mit Vorzeichen** zusammenzählen (Richtung aus den rund 30 m davor). Ab 45 m ist es „kürzer“. GPS-Sprünge im Stehen heben sich dabei auf. Ergebnis: alle drei Fälle 0 % bei 0 und 4 m. Ehrlich mit drei Pausen bei 8 m unverändert 86 %, mit fünf 78 statt 83 %. Die Lücken der Referenz wie bisher abziehen, `HomeRoute.currentRule` auf 4.
- **Abnahme:** Test 4 × 18 m und 6 × 18 m gehend = „kürzer“; `testVielePausenImStehenBleibenGanz` bleibt grün.

## Klein
- **U2 Speichern scheitert unbemerkt** · `Library.swift:76`, `SummaryView.swift:578-580`. Der Fehler wird verschluckt, dann die Sicherung gelöscht und der neue Ring gefeiert. Ist der Speicher voll und wird die App danach beendet, ist die Einheit weg. War vorher genauso, deshalb nicht neu. Lösung: `save` meldet den Fehler, `RunDraft.clear()` nur bei Erfolg, sonst Hinweis und „Noch einmal“ (auch `RootView.swift:58`).
- **U3 Falscher Grund** · `SummaryView.swift:247-251`. Auch bei „mit Umweg“ und „andere Strecke“ steht „weil es nicht die ganze Runde war“. Wer die ganze Runde und mehr lief, liest etwas Falsches. Lösung: je Wertung ein eigener Satz, etwa „weil ein Umweg dabei war“.
- **U4 Richtung bei besonderen Formen** · `RouteMath.swift:154-166`. Acht mit vertauschten Schleifen gilt als „andersherum“: Farben am Ring liegen dann falsch, wenn Bestzeit und letzter Lauf beide getauscht sind. Ist der gemeinsame Hin- und Rückweg länger als ein Viertel der Runde, erkennt `startsReversed` die Gegenrichtung nie. Lösung: Umkehrung an der Reihenfolge entlang der Referenz prüfen; nicht eindeutig heißt keine Farben.
- **U5 Mehrere Streckenstücke, die sich zeitlich überlappen** · `HealthLink.swift:85,308-322`. Die Punkte werden ineinander sortiert; bei nur 3 m Unterschied wird aus 5,1 km Spur 13 km, die Einheit gehört zu keiner Runde mehr. Früher wurde nur ein Stück gelesen. Lösung: Ein Stück, das sich mit einem schon gelesenen überschneidet, weglassen (das längere behalten).
- **U6 Löschen während Health noch arbeitet** · `HealthLink.swift:205,211,290`. Nach „Speichern“ bleibt das Blatt jetzt offen, der Papierkorb ist sofort erreichbar. Danach wird auf die gelöschte Einheit zugegriffen (Absturz möglich, nicht belegt). Lösung: Punkte vor dem ersten Warten merken, nach jedem Warten `modelContext != nil` zuerst prüfen.
- **U7 Live-Abstand gegen eine Bestzeit nach eigener Angabe** · `Recorder.swift:110-113`. Die Auswertung blendet Kilometer aus, die woanders liegen, der Live-Abstand nicht: Fehlen der angegebenen Runde 150 m, zeigt er danach rund 45 s daneben und verschwindet vor dem Ziel. Auf „Heute“ fehlt bei dieser Bestzeit der Zusatz „nach deiner Angabe“. Lösung: Ist die Bestzeit nur angegeben, live nach Ort statt Metern vergleichen oder den Abstand nach der Lücke weglassen; Zusatz zeigen.
- **U8 Unbekannte Pause** · `HealthLink.swift:112-113`. Nennt eine fremde App nur eine kürzere Dauer, zeigt Lapio eine längere Zeit ohne Erklärung. Nie eine falsche Bestzeit. Lösung: Zeile „einschließlich 2 min Pause ohne Angabe, wo“.

## Geprüft und in Ordnung
- **Neulesen:** Es wird nur ersetzt, wenn Health mindestens so viele Punkte liefert; eigene Angabe, Notiz, Runde und Kennung bleiben. Bestzeit und Frage werden neu bestimmt. Fehlt das Training, bleibt alles. Gelesen wird nur bei eingeschaltetem Health; bis dahin bleibt eine alte falsche Bestzeit stehen.
- **Sicherung nach dem Speichern:** Reihenfolge stimmt, kein Taktgeber schreibt sie danach neu. Doppeltes Angebot ist weg.
- **Ring:** Neuer Lauf liegt außen, Nummer und „Neue Bestzeit“ stimmen (Bild 6c), auch direkt nach dem Speichern; die erste ganze Runde wird nicht als neue Bestzeit gefeiert.
- **Funktionen:** Keine verloren außer dem Schutz in U1. Teilen, Löschen, GPX, Kilometer, Gratis-Umfang und Runden-Frage unverändert erreichbar.

## Tests
81 → 96: 15 neu, alle in `Runde7Tests.swift`; keine ältere Testdatei geändert, nichts abgeschwächt. Lücken: U1 (nur Sprünge im Stehen geprüft), überlappende Pausen und Streckenstücke, gescheitertes Speichern.
Lauf 51698391125 selbst gelesen: grün (2. Anlauf), 96 Tests, 0 Fehler. `Packages` gleich, App-Ordner bis auf `screenshots.txt` gleich dem Programmstand. Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK.

**Nur am Gerät:** Apple-Watch-Lauf mit gedrückter und automatischer Pause, Reihenfolge der Streckenstücke, echte GPS-Sprünge im Stehen.

## Design Runde 7 (Mittel 9/9/9/8/8)

### Prüfer 1
30 Bildschirme/Vergleichsblätter in voller Größe geöffnet (hell, dunkel, größte Schrift, Polnisch, kleines iPhone).

| Leicht/modern | Menschlich | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht 9:** Weißer Grund, dünne Ziffern, ein schwarzer Hauptknopf, kaum Kästen.
- **Menschlich 9:** Die eigene Strecke ist Bild und Auskunft zugleich; kurze Sätze wie „Zwei Drittel davon verlierst du auf Kilometer 6.“
- **Eigenständig 9:** Jahresringe der Strecke und Lupe „Du/Bestzeit“ hat keine andere App im Haus.
- **Klarheit 8:** Die Ringe auf `4-heute` brauchen zwei graue Zeilen Farberklärung. Auf `6d-neue-bestzeit` steht unter der neuen Bestzeit 39:43 „Bestzeit 40:19“: Das widerspricht sich.
- **Handwerk 8:** Der Ring auf `6c-gespeichert`, `6d-neue-bestzeit` und `24b-gespeichert-dunkel` läuft bis rund 7 pt an den Bildschirmrand, alles andere steht auf 16 pt. Auf `5-aufzeichnen` hängen „/km“ und „/ 7,4 km“ in einer dritten Zeile, unter „Zeit“ bleibt ein Loch.

#### Aufgaben nach Wirkung

**Hausrunde-D1 · `6d-neue-bestzeit` · Widerspruch bei der Bestzeit**
Stört: Zwei verschiedene Bestzeiten auf einem Bild, im wichtigsten Moment der App.
Lösung: Nur bei neuer Bestzeit „Bestzeit 40:19“ durch „vorher 40:19“ ersetzen (gleiche Schrift und Farbe). „Neue Bestzeit“ aus der Zeile unter dem Ring direkt über den Satz „Am meisten gewonnen“ setzen, 22 pt halbfett, #111318. Unter dem Ring bleibt nur „Ring 6 auf der Seerunde“.
Abnahme: Das Wort „Bestzeit“ steht genau einmal auf dem Bild, oberhalb des Rings; 40:19 heißt „vorher“.

**Hausrunde-D2 · `4-heute`, `11-heute-dunkel` · Ringe ohne Gebrauchsanleitung**
Stört: Zwei graue Zeilen erklären Farben, die das Bild selbst sagen könnte.
Lösung: Obere Marke zweizeilig: „Bestzeit“ 12 pt #5F6673, darunter „39:43“ 15 pt halbfett. Untere Marke: „zuletzt“ 12 pt, darunter „+36 s“ 15 pt halbfett #C8372D (dunkel #FF6B6B). Text unter „Seerunde“ auf eine Zeile kürzen: „7,4 km · 6 Läufe, 6 Ringe“. Der Farbsatz entfällt; schneller/langsamer bleibt in der Legende der Auswertung. VoiceOver liest den Farbsatz weiter vor.
Abnahme: Höchstens eine graue Zeile zwischen Name und Startknopf; „Bestzeit“ und „zuletzt“ stehen am Ring.

**Hausrunde-D3 · `7-runden` · Markenzeichen: Ringe wachsen in der Liste**
Stört: Das Beste der App fehlt in der Rundenliste; dort stehen nur schwarze Umrisse, sechs Läufe sehen aus wie drei.
Lösung: Im Vorschaubild je Lauf einen Ring zeichnen. Bild 88 × 72 pt statt rund 66 × 48 pt. Innerste Linie 2 pt #111318, weitere Ringe 0,75 pt #AEB6C0 im Abstand 2,5 pt nach außen, der Bestzeitring 2 pt #B8E600. Ab 7 Läufen nur die letzten 6 Ringe, die Bestzeit immer dabei; die Zahl steht daneben („12×“). Offene Strecken (Arbeitsweg) als parallele Linien. Startpunkt 5 pt schwarz. Nach einem neuen Lauf zeichnet sich der äußerste Ring beim Öffnen einmal in 0,8 s (bei „Bewegung reduzieren“ sofort da).
Abnahme: Seerunde zeigt 6, Arbeitsweg 5, Kirchberg-Schleife 3 Linien, je eine grün; ohne Text erkennt man die meistgelaufene Runde.

**Hausrunde-D4 · `6c-gespeichert`, `6d-neue-bestzeit`, `24b-gespeichert-dunkel` · Ring sprengt den Rand**
Stört: Der Ring klebt fast an beiden Bildschirmkanten und direkt unter dem Satz.
Lösung: Äußerste Linie samt Strichstärke mindestens 24 pt vom linken und rechten Rand, mindestens 24 pt Luft nach oben zum Satz und nach unten zum Titel; Seitenverhältnis behalten, Ring mittig.
Abnahme: Links und rechts ist mehr Weiß als neben dem Knopf „Fertig“.

**Hausrunde-D5 · `5-aufzeichnen`, `12-aufzeichnen-dunkel`, `22-aufzeichnen-pl` · Messwerte ohne Loch**
Stört: Einheiten in einer dritten Zeile, Feld „Zeit“ wirkt unfertig; der Pfeil oben links sitzt eingerückt neben der 16-pt-Kante.
Lösung: Einheit in die Beschriftung: „Zeit“, „Tempo /km“, „von 7,4 km“ (13 pt #5F6673), darunter die Werte 28 pt halbfett. Dritte Zeile, Kasten und Schatten entfallen, nur zwei Trennlinien 1 × 40 pt #E3E7EC bleiben. Pfeil sichtbar bei 16 pt beginnen lassen, Tippfläche 44 × 44 pt.
Abnahme: Drei gleich hohe Spalten mit je zwei Zeilen, kein graues Feld; Pfeil fluchtet mit dem Pause-Knopf.

**Hausrunde-D6 · `9-ich` · Einstellungen so luftig wie der Rest**
Stört: Drei graue Kästen untereinander; einziger Bildschirm im üblichen Karten-Muster, mit zwei Einzügen (31 und 35 pt).
Lösung: Kästen und Schatten entfernen, Inhalt auf 16 pt, Trennlinien 1 pt #E8EBEF wie auf `7-runden`, zwischen den Gruppen 32 pt. „30 km“ bleibt groß, Plus/Minus als 44-pt-Kreise in #EEF1F4.
Abnahme: Weißer Grund ohne Kästen; alle Texte beginnen auf einer Linie mit „Ich“.

### Prüfer 2
Gesehen: Blatt, 36 Einzelbilder (davon 29 von 35 Bildern der großen Reihe, 7 vom kleinen Gerät), start-1/start-2.

| Merkmal | Note | Begründung |
|---|---|---|
| leicht/modern | 9 | Weißer Grund, feine Linien, ein schwarzer Hauptknopf, große dünne Ziffern. |
| menschlich statt KI | 9 | Die Zeichnung trägt die App; keine Kästchen-Symbole, kurze konkrete Sätze. |
| eigenständig | 9 | Jahresringe aus der eigenen Strecke hat keine andere App des Hauses. |
| Klarheit | 8 | 6d-neue-bestzeit: Neben der neuen Bestzeit 39:43 steht „Bestzeit 40:19“ – das ist die alte. Zwei Bestzeiten auf einem Bild. |
| Handwerk | 8 | 4-heute, 6c, 6d: Ringe haben links und unten rechts Knicke und laufen in 6c/6d über den Seitenrand der übrigen Inhalte. |

#### Aufgaben nach Wirkung
**Hausrunde-D1 · 6d-neue-bestzeit** – „Bestzeit 40:19“ widerspricht der Überschrift „Neue Bestzeit“ mit 39:43.
Lösung: Nur wenn der Lauf selbst die neue Bestzeit ist, „vorher 40:19“ schreiben (gleiche Stelle, 15 pt, #626977). Sonst bleibt „Bestzeit 39:43“ wie in 6c.
Abnahme: Auf 6d steht „vorher 40:19“, das Wort „Bestzeit“ kommt nur noch in „Neue Bestzeit“ vor.

**Hausrunde-D2 · 4-heute, 11, 29-neue-runde, 6c-gespeichert, 6d, k4** – Die äußeren Ringe knicken in den Einbuchtungen (links Mitte, unten rechts) spitz ein; das wirkt wie ein Zeichenfehler am wichtigsten Bild.
Lösung: Jeden versetzten Ring nach dem Versetzen glätten: Punkte gleichmäßig verteilen, dann weiche Kurve, kleinster Krümmungsradius 12 pt. Abstand zum Nachbarring darf dort auf 60 % sinken, Ringe berühren sich nie. Linienstärken und Farben bleiben.
Abnahme: In voller Größe hat kein Ring eine Ecke; die Einbuchtung links ist eine runde Welle wie beim schwarzen inneren Ring.

**Hausrunde-D3 · 7-runden (Markenzeichen)** – Auf Heute wächst die Runde mit jedem Lauf, in der Liste „Hausrunden“ sind es nur nackte Umrisse; genau dort, wo man seine Sammlung ansieht, fehlt das Besondere.
Lösung: Links je Zeile eine Ringzeichnung, 88 × 80 pt statt etwa 66 × 50 pt, ein Ring je Lauf (Seerunde 6, Kirchberg-Schleife 3). Innerer Umriss 2 pt #0F1218, Ringe 0,75 pt #B9C3CE im Abstand 2,5 pt, Bestzeit-Ring 2 pt #B8E600. Höchstens 8 Ringe zeichnen, darüber bleibt die Zahl „14×“ maßgeblich. Offene Strecke (Arbeitsweg): gleich viele parallele Linien. Kein Rot in der Liste. Zeilenhöhe 112 pt, Text rückt auf x = 120 pt, Zeit rechts unverändert; „Kirchberg-Schleife“ darf zweizeilig werden.
Abnahme: Man sieht ohne zu lesen, welche Runde am häufigsten gelaufen wurde; jede Zeile hat genau einen grünen Ring.

**Hausrunde-D4 · 6c-gespeichert, 6d-neue-bestzeit** – Ringbild reicht bis etwa 7 pt an den Bildschirmrand, alles andere hält 16 pt; oben klebt es fast an der Satzzeile.
Lösung: Äußersten Ring einschließlich Strichstärke in die Inhaltsbreite einpassen (links und rechts 16 pt), Abstand zur Satzzeile darüber 28 pt, zur Überschrift darunter 24 pt.
Abnahme: Ringe enden links und rechts bündig mit dem Knopf „Fertig“.

**Hausrunde-D5 · 4-heute, 11-heute-dunkel** – Zwei graue Zeilen erklären die Farben jeden Tag aufs Neue; ohne sie bleibt das Bild ein Rätsel, mit ihnen liest man vor dem Start eine Gebrauchsanweisung.
Lösung: Beschriftung ans Bild: „Bestzeit 39:43“ (15 pt, halbfett) statt nur „39:43“, „zuletzt +36 s“ bleibt, der Zuschlag in #C9352B, bei schneller in #3B7A00 (dunkel: #FF6B6B / #C8F02D). Unter „Seerunde“ nur noch „7,4 km · 6 Läufe“, 16 pt #626977. Der lange Erklärsatz erscheint nur bis zum dritten Lauf auf einer Runde.
Abnahme: Unter „Seerunde“ steht eine Zeile, der Startknopf rückt rund 23 pt höher, die Bestzeit ist am Bild benannt und nicht abgeschnitten.

**Hausrunde-D6 · 9-ich, 27-ich-groesste-schrift** – „Wie das iPhone“ steht in einer anderen Schrift als der Rest; drei graue Karten untereinander wirken schwerer als alle anderen Bildschirme.
Lösung: Auswahltext in der App-Schrift, 17 pt, #626977. Kartenflächen und Schatten entfallen: Zeilen auf Weiß mit Trennlinien 1 pt #E8EAED, Seitenrand 16 pt, 32 pt Abstand zwischen den Gruppen. Plus/Minus als Kreise 44 pt, Fläche #E9EBEE.
Abnahme: Eine einzige Schrift auf der Seite, keine graue Karte mehr, Aufbau wie in 7-runden.

### Prüfer 3
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

Grundlage: Blatt und über 30 Einzelbilder in voller Größe (hell, dunkel, größte Schrift, Polnisch, kleines iPhone), Vergleich mit start-1/start-2.
- **Leicht/modern 9:** weißer Grund, feine Linien, ein schwarzer Hauptknopf, Grün nur mit Bedeutung.
- **Menschlich 9:** Sätze wie „Zwei Drittel davon verlierst du auf Kilometer 6“ und die Lupe an der Strecke wirken gedacht, nicht erzeugt.
- **Eigenständig 9:** Jahresringe aus der eigenen Strecke hat keine andere App des Hauses.
- **Klarheit 8:** `4-heute` braucht zwei graue Zeilen, um die Ringe zu erklären; `6e-kuerzere-runde` widerspricht sich (siehe D2).
- **Handwerk 8:** Grün läuft in den Ringen zusammen (`4-heute`, `6c-gespeichert`); fremde Schrift bei „Wie das iPhone“ (`9-ich`).

#### Aufgaben nach Wirkung

**Hausrunde-D1 · `4-heute`, `6c-gespeichert`, `11-heute-dunkel` – Bestzeit und letzter Lauf verschmelzen**
Stört: Wo der letzte Lauf schneller war, liegt Grün direkt auf dem grünen Bestzeit-Ring. Oben und unten rechts entsteht ein dickes grünes Band; man sieht nicht, welcher Ring welcher ist.
Lösung: Letzter Lauf 6 pt Abstand (Linienmitte zu Linienmitte) außerhalb aller anderen Ringe, 4 pt stark. Bestzeit-Ring 2 pt, #B8E600 (dunkel #C8F52A), durchgehend. Auf `4-heute` die zwei grauen Zeilen kürzen auf „6 Läufe, 6 Ringe.“; Beschriftung am Ring „Bestzeit 39:43“ statt „39:43“.
Abnahme: Rundum bleibt ein weißer Spalt von mindestens 2 pt zwischen beiden Ringen; unter „Seerunde“ steht nur noch eine Zeile.

**Hausrunde-D2 · `6e-kuerzere-runde`, `k6e` – widersprüchliche Aussage**
Stört: „… weil es nicht die ganze Runde war“, direkt darunter unterstrichen „Das war die ganze Runde“. Das liest sich wie eine zweite Feststellung, nicht wie eine Korrektur. Daneben steht „Bestzeit 39:43“ zu einer kürzeren Zeit.
Lösung: Ein Satz: „0,5 km kürzer als sonst, zählt nicht als Bestzeit.“ (15 pt, #5F6673). Darunter grauer Knopf „Doch als ganze Runde werten“ (44 pt hoch, Fläche #E9EBEE, Schrift 16 pt #101218, nicht unterstrichen). „Bestzeit 39:43“ entfällt hier.
Abnahme: Kein unterstrichener Text; der Knopf beginnt mit „Doch“; nur eine Zeit auf dem Bild.

**Hausrunde-D3 · `7-runden` – Markenzeichen: jede Runde wächst sichtbar (außergewöhnlich)**
Stört: Das stärkste Bild der App fehlt in der Rundenliste. Sechsmal und dreimal gelaufen sehen gleich aus, nur dünne Umrisse; darunter ein Drittel leere Fläche.
Lösung: Links statt des Umrisses das Ringbild der Strecke, 96 × 80 pt: Kern 2 pt #101218, je Lauf ein Ring 0,75 pt #AEB6C1 mit 2,5 pt Abstand, Bestzeit 2 pt #B8E600; ab 10 Läufen die ältesten zusammenfassen. Offene Strecken bekommen parallele Linien. Zeilenhöhe 120 pt. Beim Speichern (`6c`) zeichnet sich der neue Ring in 0,9 s vom Startpunkt aus und schließt mit einem kurzen Vibrieren; bei „Bewegung reduzieren“ sofort fertig.
Abnahme: Seerunde zeigt sechs, Kirchberg-Schleife drei Ringe, ohne Text unterscheidbar; je ein grüner Ring.

**Hausrunde-D4 · `5-aufzeichnen`, `12`, `22` – Hauptzahl im Laufen zu dünn**
Stört: „10 s“ ist sehr groß, aber haarfein, mit breiter Lücke vor dem „s“. Mit wippendem Arm und in der Sonne schwer zu lesen; Zeit und Tempo darunter sind kräftiger als die Hauptzahl.
Lösung: Ziffern 104 pt, mittlere Strichstärke (500); „s“ 40 pt auf gleicher Grundlinie, 6 pt Abstand; Farbe hell #C8352B, dunkel #FF6B6B.
Abnahme: Striche der „10“ mindestens so kräftig wie die von „24:00“; Zahl und „s“ wirken als ein Wort.

**Hausrunde-D5 · `9-ich`, `27-ich-groesste-schrift` – fremde Schrift und versetzte Kanten**
Stört: „Wie das iPhone“ steht in der Systemschrift, alles andere in der Hausschrift. Texte beginnen im ersten und dritten Kasten bei 35 pt, im mittleren bei 31 pt; in großer Schrift ist die Auswahl zusätzlich eingerückt.
Lösung: Auswahl in der Hausschrift, 17 pt, #101218; Innenabstand aller Kästen 18 pt links und rechts; Auswahl in großer Schrift linksbündig unter „Sprache“.
Abnahme: Eine Schrift auf der ganzen Seite; „Wochenziel“, „Einheiten“ und „Plus“ stehen auf derselben Senkrechten.


# Hausrunde – Funktionsprüfung Runde 8, 26.12.
**Urteil: nicht bestanden, zwei mittlere Punkte (V1, V2).** U1 ist behoben, keine Funktion ist verloren, eine Einheit geht nicht mehr still verloren. V1 ist mit der neuen Kilometer-Rechnung entstanden. V2 ist seit Runde 5 bekannt und dort nicht beanstandet worden; ich werte es neu, weil es jetzt der größte Weg zu einer falschen Bestzeit ohne Hinweis ist.
**Stand:** 93cc5c7a9 gegen 559c22536. Pfade ab `Apps/Hausrunde/Sources/`. Gerechnet mit eigenem Nachbau (`arbeit/Hausrunde/regel13g.py`, `km13.py`; je 40 Läufe, glatt wandernder GPS-Fehler). Nichts am Gerät gesehen.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| U1 Pausen | behoben | `Track/RouteFit.swift:64-65,158-203`. 4 × 18, 6 × 18, 4 × 24 m bei 4 m Streuung: 0 % ohne Hinweis; bei 8 m 0–10 %. Ehrlich mit 5 Pausen: ganz zu 99–100 % (4 m), 87–95 % (8 m) |
| U2 Speichern | behoben | `Library.swift:80-104`, `SummaryView.swift:662-676`; Sicherung geht erst nach frischem Nachsehen weg |
| U3 Grund | teilweise, Rest V3 | `RouteFit.swift:35-43` |
| U4, U5, U6, U7, U8 | behoben | `RouteMath.swift:152-175`, `HealthLink.swift:189-223,336-341,357-368`, `Recorder.swift:112-130`, `SummaryView.swift:301` |
| R9 Wende | behoben | Hinweis ab 20 m, Zahl in `APP.md` berichtigt |

## Mittel
**V1 Wartezeit auf das GPS landet im letzten Kilometer (neu)** · `Track/RouteBook.swift:138-143,149,157-159`. Die Uhr läuft ab „Start“, der erste Ort kommt oft erst Sekunden später (`Recorder.swift:352`), bei der Apple Watch ebenso. Die Abschnitte zählen ab dem ersten Ort, die letzte Zeile wird aber auf die Gesamtzeit gezogen. So steckt die Zeit vom Anfang im Ziel.
- **Ablauf:** 5,4-km-Runde, erster Ort nach 12 s, Bestzeit ohne Verzug, sonst gleich gelaufen. Tafel: −2, −2, −3, −2, −2, **+11 s** auf den letzten 0,4 km. Dazu roter Ring und Lupe am Ziel, je nach Lauf „Am meisten verloren: letzte 0,4 km“. Umgekehrt (Bestzeit mit Verzug): „−11 s“, angeblich im Ziel gewonnen. Ab rund 5 s Unterschied wird falsch gefärbt.
- **Warum mittel:** falsche Aussage ohne Hinweis im normalen Gebrauch. Vorher fehlten diese Sekunden in der Tafel, standen aber nirgends falsch. Gesamtzeit und Bestzeit stimmen. Wie oft das GPS so lange braucht, zeigt nur das Gerät.
- **Lösung (nachgerechnet):** Mit `totals` ab 0 zählen: `sum` mit `today[0].time` beginnen, `start` = 0, für Abschnitt 1 `begin` = 0. Ergebnis im Beispiel: +10 s auf Kilometer 1, −1 s im Ziel, Summe bleibt genau.
- **Abnahme:** Test mit erstem Punkt bei 12 s, je einmal heute und Bestzeit. `testSummeDerZeilenIstDieZahlOben` beginnt immer bei 0 und sieht den Fehler nicht.

**V2 Später gestartet oder früher beendet: Bestzeit ohne Hinweis** · `RouteFit.swift:63,90-97,129-135`. Start und Ziel dürfen 75 m anders liegen. Pausen und Wende bekommen seit dieser Runde einen Satz, Start und Ziel nicht.

| Zählt als ganz, ohne Hinweis | 4 m, Rundweg/hin und zurück | 4 m, A nach B | 8 m, Rundweg/hin und zurück | Vorteil |
|---|---|---|---|---|
| 60 m vor dem Ziel beendet | 97–100 % | 85 % | 92–97 % | 18 s |
| 60 m nach dem Start gedrückt | 100 % | 82 % | 92–95 % | 18 s |
| 30 m später und 30 m früher | 97–100 % | 92 % | 90–92 % | 18 s |
| 69 m vor dem Ziel | 87–97 % | 47 % | 77–82 % | 21 s |

- **Ablauf:** Seerunde wie immer, aber an der Ecke vor dem Haus beendet: „Neue Bestzeit“, kein Satz. Auch `APP.md` nennt die Grenze nicht.
- **Warum mittel:** so viel Vorteil wie bei U1 und im Alltag häufiger als zu frühes Umdrehen. Grenzfall: Die gemessene Zeit selbst stimmt, es fehlt rund 1 % Weg.
- **Lösung (nachgerechnet):** Weiter als ganz werten, aber dritter Fall in `RouteShortfall`: fehlende Meter am Start plus am Ziel, jeweils entlang der ersten und letzten rund 40 m der Referenz mit Vorzeichen (bei Gegenrichtung Referenz umdrehen). Ab 30 m: „Laut GPS fehlen rund 60 m an Start und Ziel. Zählt trotzdem als ganze Runde.“ Treffer bei 60 m: 98–100 %. Falscher Hinweis: 0 % bei 4 m, 3–13 % bei 8 m. Wer woanders auf dem Ring startet und dort aufhört, ist nicht betroffen.

## Klein
- **V3 Falscher Grund, Rest von U3** · `RouteFit.swift:36-41`. Fehlen unter 0,1 km (in Meilen unter 153 m), steht „Andere Strecke als sonst“. Vier Ampeln zu 18 m auf der gewohnten Runde lesen das, in der Runde heißt derselbe Lauf „kürzere Runde“. Der Test hält das falsche Wort fest (`testJedeWertungNenntIhrenGrund`). Lösung: `.shorter` ohne Zahl: „Etwas kürzer als sonst, zählt nicht als Bestzeit.“, `.longer` entsprechend; „Andere Strecke“ nur bei `.other`.
- **V4 Kilometer ergeben nicht immer die Gesamtzeit** · `SummaryView.swift:173-175`. Bei „andersherum“, eigener Angabe, kürzerer Runde und vertauschter Acht fehlt `totals`: Die Zeilen ergeben die Zeit vom ersten bis zum letzten Ort, oben steht die volle Zeit; es fehlen die Sekunden vor dem ersten und nach dem letzten Ort. Lösung: eigene Gesamtzeit immer übergeben, nur die der Bestzeit weglassen (zusammen mit V1).
- **V5 Ringe können fehlen** · `Views/Rings.swift:75-89`. Wechselt man den Reiter, während gerechnet wird, bricht die Aufgabe ab, das Bild liegt danach nur im Speicher. Beim Zurückkommen endet Zeile 81 ohne `made` zu setzen: Es bleibt die Strecke ohne Ringe, bis sich etwas anderes ändert. Aus dem Quelltext, nicht am Gerät belegt. Lösung: liegt das Bild vor, `made = bild` setzen, dann zurück.
- **V6 „Runden“ rechnet je Zeile die ganze Liste neu** · `Views/RoutesView.swift:13-16,66-69,87`. Jede Zeile fragt `timeSize`, das alle Runden sortiert und dafür alle Einheiten zählt. 20 Runden und 1.000 Einheiten sind grob 3 Millionen Zugriffe je Aufbau im Hauptfaden (geschätzt); bei wenigen Runden unmerklich. Neu in dieser Runde. Lösung: Liste, Läufe je Runde und Schriftgröße einmal in `body` rechnen und übergeben.

## Geprüft und in Ordnung
- **Verlust einer Einheit:** volle Ablage, App beendet, zweimal speichern, verwerfen nach Fehler, neuer Start mit offener Sicherung, Fortsetzen ohne Freigabe: Die Einheit bleibt oder es wird gefragt; keine doppelte. Grenze wie genannt: Bei vollem Speicher bleibt nur der letzte Zwischenstand.
- **Kilometer:** Mit Punkten ab Sekunde 0 ergeben beide Spalten genau die Gesamtzeiten, auch bei verschieden langer Messung und in Meilen (Bild 6b nachgezählt: 40:19 und 39:43).
- **Ringe:** höchstens 9 Linien und 300 Punkte, egal ob 9 oder 1.000 Läufe; im Hintergrund, bis 80 Bilder gemerkt. Test mit 60 Läufen auf 60 km unter 3 s im Testbau; der genaue Wert steht nicht im gekürzten Protokoll. Lage, genau ein grüner Ring und Farben im Quelltext und auf den Bildern richtig.
- **Anzeigen und Bewegung:** Ring und Wörter erscheinen auch, wenn die Bewegung abgebrochen oder „Bewegung reduzieren“ an ist.
- **Funktionen:** eigene Liste aller Knöpfe des alten Stands, jeder ist im neuen verdrahtet. Umbenennen jetzt über den Stift, „Fertig“ auch bei alten Einheiten. Entfallen ist nur das Vorlesen der Farben je km auf „Heute“; es steht in der gespeicherten Einheit.
- **Alte Daten:** nur ein neues, freiwilliges Feld (`unknownPause`); Läufe werden neu gemessen (`currentRule` 4), nichts gelöscht.

## Tests
96 → 112 → 125. Drei Tests entfernt (`testRingeJeLauf`, `testZeitAmGruenenRing`, `testZuletztAmRing`): Die geprüften Bausteine gibt es nicht mehr, Ersatz in `Runde9Tests`. Keine Erwartung zur Rundenregel abgeschwächt. Lücken: V1, V2, V5; V3 ist falsch festgeschrieben.
Lauf 51844469559 selbst gelesen: grün im ersten Anlauf, 125 Tests, 0 Fehler (Prüfstand 4a317239e). `Packages` gleich, App-Ordner bis auf `screenshots.txt` gleich dem Programmstand. Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK.
**Nur am Gerät:** Zeit bis zum ersten GPS-Ort, Apple Watch mit Pausen, voller Speicher, Reiterwechsel während der Ringe-Rechnung.

## Design Runde 8 (Mittel 9/9/9/9/8)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

Begründung: Jahresringe um die eigene Laufstrecke sind eine echte Idee, die Vergleich, Fleiß und Bestzeit ohne Diagramm zeigt. Die Lupe unterwegs beantwortet die einzige Frage, die zählt. Dunkel, kleines und schmales iPhone sind sauber.
Handwerk 8: Bei größter Schrift stehen „Rad“ und „Gehen“ mitten in den Angaben zur Seerunde, die Strecke „7,4 km · 6 Läufe“ rutscht darunter (15-heute-groesste-schrift). Und die Kilometerzahlen der Auswertung passen nicht erkennbar zum Satz „Kilometer 6“ (6-auswertung).

#### Aufgaben nach Wirkung

**Hausrunde-D1 · 6-auswertung, 17-auswertung-groesste-schrift: welcher Abschnitt ist Kilometer 6?**
Stört: Zahlen stehen an den Grenzen, der rote Bogen reicht von 4 bis 6, der Zeiger liegt zwischen 5 und 6. Den Satz kann man am Bild nicht prüfen.
Lösung: Zahl jeweils in die Mitte ihres Abschnitts, 12 pt außerhalb der Linie, 15 pt; an den Grenzen nur ein Querstrich (8 × 1,5 pt, #111318). Nur Kilometer 6 bleibt 8 pt dick in #C8352B, andere langsame Abschnitte 4 pt. Die 6 halbfett in Rot.
Abnahme: Ohne Legende zeigt das Bild sofort genau einen dicken Abschnitt mit der Zahl 6.

**Hausrunde-D2 · 15-heute-groesste-schrift, k15, s15: falsche Reihenfolge**
Stört: Name, zuletzt, Sportart-Tasten, Strecke: zusammengehörige Angaben sind zerrissen.
Lösung: Unter „Seerunde“ direkt „7,4 km · 6 Läufe“, dann „+36 s“ in #C8352B mit „zuletzt“. „Rad“ und „Gehen“ nach unten direkt über „Lauf starten“, in denselben festen Bereich. Titel „Heute“ bei größter Schrift auf 34 pt begrenzen.
Abnahme: Keine Taste steht zwischen zwei Textzeilen der Runde.

**Hausrunde-D3 · 6c-gespeichert, 6d-neue-bestzeit: der neue Ring wird gezogen**
Außergewöhnlich: Der Ring ist das Markenzeichen, erscheint beim Speichern bisher aber einfach fertig.
Lösung: Nach „Speichern“ läuft der schwarze Punkt in 1,6 s einmal um die Runde und zieht den neuen äußeren Ring hinter sich her, im echten Tempoverlauf des Laufs (langsame Kilometer langsamer), mit leichtem Tippen je Kilometer. Bei Bestzeit färbt sich der Ring beim Schließen #B5E300, der alte grüne wird grau #B8C2CC. Dasselbe Bild ohne Zahlen als Teilen-Bild. „Bewegung reduzieren“: nur Endbild.
Abnahme: Drei Standbilder: Ring zur Hälfte gezogen, geschlossen, grün; der alte Bestzeitring ist danach grau.

**Hausrunde-D4 · 5-aufzeichnen, k5-aufzeichnen, 12-aufzeichnen-dunkel: Nebenwerte im Lauf zu klein**
Stört: „Zeit“, „min/km“, „von 7,4 km“ sind etwa 15 pt grau; mit wackelndem Arm nicht lesbar. Oben bleiben rund 90 pt leer.
Lösung: Werte 34 pt halbfett, Beschriftung 17 pt in #3A414B (dunkel #C9D0D8). Runde 40 pt höher setzen, Lupe von 132 auf 150 pt. Trennstriche entfallen, dafür 3 gleiche Spalten. Auf dem kleinen iPhone Werte 30 pt.
Abnahme: Zwischen Kopfzeile und Runde höchstens 50 pt; Beschriftungen so hoch wie „hinter deiner Bestzeit“ minus 4 pt.

**Hausrunde-D5 · 2-fragebogen-ziel: Preis stört die Frage, untere Hälfte leer**
Stört: Der Abo-Satz steht unter der Wochenziel-Frage und gehört nicht zur Antwort.
Lösung: Preis-Satz auf 3-plan unter „mit Plus“ verschieben. Vier Zeilen zu je 104 pt, Zahl 48 pt, rechts statt Pfeil ein Ring-Bild von 56 pt mit 1, 2, 3 und 5 Ringen.
Abnahme: Kein Preis auf diesem Bild, die Auswahl reicht bis 80 pt vor den unteren Rand.

### Prüfer 2
Gesehen: Blatt + 18 Einzelbilder (hell, dunkel, kleines iPhone, schmal, größte Schrift).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Handwerk 8: In 6-auswertung ist Kilometer 5 genauso dick rot wie Kilometer 6, obwohl der Text nur Kilometer 6 beschuldigt; in 15-heute-groesste-schrift steht „7,4 km · 6 Läufe“ verirrt unter Rad/Gehen.
- Stark: Die Runde selbst ist Marke, Zeitanzeige und Verlauf; die Lupe mit zwei Punkten versteht man sofort; dunkel gleichwertig.

#### Aufgaben nach Wirkung

**Hausrunde-D1 – 6-auswertung, s6-auswertung, 24-auswertung-dunkel**
Stört: Zwei Kilometer gleich dick rot, die eigentliche Schwachstelle verschwimmt.
Lösung: Strichstärke nach Zeitverlust: gleich 2,5 pt, kleiner Verlust 4 pt, größter Verlust 10 pt, alles Rot #C8372D. Der Punkt der Blase sitzt genau in der Mitte des dicksten Abschnitts. Kilometerstriche: 6-pt-Querstrich an jeder Grenze statt loser Zahl.
Abnahme: Nur Kilometer 6 ist deutlich dicker, beginnt am Strich 5 und endet am Strich 6.

**Hausrunde-D2 (Markenzeichen) – 6d-neue-bestzeit, 6c-gespeichert**
Stört: Der neue Ring ist fertig da; der stärkste Gedanke der App wird nicht als Moment gezeigt.
Lösung: Beim Speichern läuft der schwarze Punkt in 1,2 s einmal um die Runde und zieht den neuen Ring hinter sich her (4 pt, #B5E300 bei Bestzeit, sonst Schwarz #101218); die alten Ringe rücken 3 pt nach innen. Erst danach erscheinen Zeit und „Neue Bestzeit“. Bei „Bewegung reduzieren“ steht sofort das Endbild. Darunter statt „Ring 5 auf der Seerunde“: „Dein 5. Ring“ in 22 pt.
Abnahme: Ein Zwischenbild zeigt den halb gezogenen Ring mit Punkt an der Spitze; das Endbild zeigt „Dein 5. Ring“.

**Hausrunde-D3 – 5-aufzeichnen, 5b, 12-aufzeichnen-dunkel**
Stört: „Zeit“, „min/km“, „von 7,4 km“ sind im Laufen mit 13 pt kaum lesbar, darüber liegen 90 pt leere Fläche.
Lösung: Werte 34 pt statt 27 pt, Beschriftung 15 pt #3F4654 (dunkel #C3C8D2); Block 24 pt höher, Knöpfe 76 pt hoch.
Abnahme: Die drei Werte füllen die Breite; kein Loch über 60 pt zwischen „hinter deiner Bestzeit“ und den Werten.

**Hausrunde-D4 – 15-heute-groesste-schrift**
Stört: Reihenfolge zerrissen: Name, zuletzt, Rad/Gehen, dann erst Länge und Läufe.
Lösung: Reihenfolge Seerunde, „7,4 km · 6 Läufe“, „zuletzt +36 s“ (Rot #C8372D wie sonst), Lauf starten, Rad/Gehen.
Abnahme: Beide Angaben stehen direkt unter dem Namen, der schwarze Knopf vor Rad/Gehen.

**Hausrunde-D5 – 4-heute, 11-heute-dunkel**
Stört: „Bestzeit“ schwebt verloren rechts über der Liste; die weiteren Runden haben kein Bild, obwohl die Form ihr Erkennungszeichen ist.
Lösung: Überschrift „Weitere Runden“ 17 pt links in dieselbe Zeile wie „Bestzeit“. Vor jeden Namen die Form der Runde 32 × 32 pt, Strich 2 pt #101218, ohne Ringe.
Abnahme: Arbeitsweg zeigt seinen Strich, Kirchberg-Schleife ihre Schleife; keine einzelne Beschriftung ohne Partner.

**Hausrunde-D6 – 7c-runden-lange-namen**
Stört: Bei 60 Läufen werden die Ringe zu grauem Brei, die Runde schrumpft; der Name bricht mit „und z…“ ab.
Lösung: In Listenbildern höchstens 5 Ringe (Bestzeit immer dabei), Rundenform immer gleich groß. Name bis 3 Zeilen, Zeit auf 26 pt.
Abnahme: Keine graue Fläche im kleinen Bild; der lange Name ist ganz lesbar.

### Prüfer 3
Leicht/modern 9 · Menschlich 9 · Eigenständig 9 · Klarheit 9 · Handwerk 8

Gesehen: Blatt plus 18 Einzelbilder (Begrüßung, Ziel, Heute, Aufzeichnen, Auswertung, Bestzeit, Runden, Verlauf, Ich, Bezahlseite, dunkel, klein "k", schmal "s", größte Schrift).

Begründung unter 9
- Handwerk 8: Beim Laufen sind Tempo, Zeit und Strecke nur rund 28 pt groß mit 14 pt grauen Beschriftungen, obwohl darüber und darunter je rund 90 pt leer stehen; im Laufschritt kaum lesbar (5-aufzeichnen, 12-aufzeichnen-dunkel). Bei größter Schrift verdeckt die Lupe die halbe Runde (s16-aufzeichnen-groesste-schrift).

Stark, bitte nicht anfassen: die Jahresringe um die eigene Runde, die Lupe "Du gegen Bestzeit", die Kilometer-Auswertung auf der Strecke.

#### Aufgaben nach Wirkung
**Hausrunde-D1 · 5-aufzeichnen, 5b, 5e, 12-aufzeichnen-dunkel** – Laufwerte zu klein für unterwegs.
Lösung: Drei Werte auf 40 pt Medium, Beschriftung 17 pt #4A505C; Runde um 40 pt nach oben schieben. Abstand zwischen "hinter deiner Bestzeit" und den Werten höchstens 48 pt.
Abnahme: Werte sind mindestens halb so hoch wie die "10"; keine Lücke über 60 pt.

**Hausrunde-D2 · s16-aufzeichnen-groesste-schrift** – Die Lupe liegt über Start- und Zielseite der Strecke.
Lösung: Bei großer Schrift Beschriftungen "Du" und "Bestzeit" aus der Lupe nehmen und als Zeile darunter setzen; Lupe höchstens 40 % der Rundenbreite, immer innerhalb der Runde.
Abnahme: Umriss der Runde ist rundum sichtbar, die Lupe berührt ihn nicht.

**Hausrunde-D3 · 6c-gespeichert, 6d-neue-bestzeit (Markenzeichen)** – Das Schönste der App, der neue Ring, ist beim Speichern einfach schon da.
Lösung: Nach "Speichern" zeichnet sich der neue Ring in 1,2 s vom Startpunkt einmal um die Runde, in den Farben der Abschnitte; am Ziel ein Tastimpuls. Bei Bestzeit färbt er sich #B5E61D und der alte grüne Ring wird grau. "Bewegung reduzieren": Ring blendet ein.
Abnahme: Zwischenbild zeigt einen halb gezeichneten Ring; Endbild wie heute.

**Hausrunde-D4 · 30-heute-60-laeufe** – Aus 50 älteren Läufen wird ein dickes graues Band; es sieht nach Fehler aus.
Lösung: Statt Vollfläche je zehn Läufe ein Ring, 1 pt #B9C2CC, 3 pt Abstand; die letzten sechs einzeln wie bisher.
Abnahme: Nur Linien, keine gefüllte Fläche; 60 Läufe bleiben als dichter Stamm erkennbar.

**Hausrunde-D5 · 4-heute, 7-runden** – Bei den weiteren Runden auf "Heute" fehlt die Form; zwei Textzeilen mit 13 pt "zuletzt" wirken wie eine Tabelle.
Lösung: Links die kleine Ringform aus 7-runden, 44 pt breit; "zuletzt +18 s" 15 pt; Kopfwort "Bestzeit" streichen und in die Zeile nehmen ("Bestzeit 27:24").
Abnahme: Beide Zeilen zeigen ihre Runde, kein schwebendes Kopfwort rechts.

**Hausrunde-D6 · 2-fragebogen-ziel** – Untere Hälfte leer, vier gleiche Zeilen, das Kleingedruckte zum Preis steht mitten im Bild.
Lösung: Zeilenhöhe 78 auf 104 pt, Zahl 56 pt; rechts je Ziel die Zahl der Runden ("etwa 3 Läufe") 15 pt #5B626E statt Pfeil. Preishinweis an den unteren Rand.
Abnahme: Auswahl reicht bis ins untere Drittel; Hinweis sitzt 24 pt über dem unteren Rand.


# Hausrunde – Funktionsprüfung Runde 9, 26.12. (zweite)
**Urteil: nicht bestanden, ein mittlerer Punkt (W1).** V2 bis V6 sind behoben, keine Funktion ist verloren. V1 ist nur für den Fall behoben, dass man beim Warten auf das GPS steht. Wer beim Tippen losläuft, liest weiter einen Verlust, den es nicht gab, jetzt auf Kilometer 1 statt im Ziel. Der Bauer hat dabei genau die Lösung der letzten Prüfung gebaut; der Fehler lag in unserem Vorschlag.
**Stand:** bea9cf02e gegen 93cc5c7a9. Programmstand 796ca082b, danach nur Fotos. Pfade ab `Apps/Hausrunde/Sources/`. Gerechnet mit eigenem Nachbau (`arbeit/Hausrunde/km14.py`, `ort14.py`). Nichts am Gerät gesehen.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| V1 Wartezeit GPS | teilweise, Rest W1 | `Track/RouteBook.swift:140,152,160`. Im Stehen gewartet (12 s): +12 auf km 1, sonst 0, richtig |
| V2 Start und Ziel | behoben, Reste W2, W3 | `Track/RouteFit.swift:144,150-171`. 60 m Fehlen: Satz bei 4 m Streuung in 100 %, bei 8 m in 94–100 %; ehrliche Läufe 0 % und 0–5 % (je 40 Läufe) |
| V3 Falscher Grund | behoben | `RouteFit.swift:39-41`; Wortlaut stimmt auch bei länger gemessenem Lauf |
| V4 Summe der Kilometer | behoben | `Views/SummaryView.swift:177`; „andersherum“, eigene Angabe, kürzere Runde und abgebrochener Lauf ergeben die Zeit oben |
| V5 Ringe fehlen | behoben | `Views/Rings.swift:63-70`; ein fertiges Bild wird immer gezeigt |
| V6 „Runden“ | behoben | `Views/RoutesView.swift:23-30`, einmal je Aufbau |

## Mittel
**W1 Beim Tippen losgelaufen, GPS kommt später: Kilometer 1 „verliert“ Zeit, die niemand verloren hat (Rest von V1)** · `RouteBook.swift:140,155-163`, `Views/SummaryView.swift:177`, `Views/Graphics.swift:101`. Die Uhr läuft ab „Start“, der erste Kilometer beginnt aber erst am ersten Ort. Bei 12 s Verzug liegt der schon 40 m weiter: „Kilometer 1“ sind dann 1.040 m und wird mit 1.000 m der Bestzeit verglichen.
- **Ablauf:** 5,4-km-Runde, heute erster Ort nach 12 s, Bestzeit sofort, genau gleich gelaufen, Abstand 0. Tafel: **+11**, −3, −2, −2, −3, −1. Dazu km 1 dick und rot, Lupe und „Am meisten verloren: Kilometer 1.“ Umgekehrt: −10, „Am meisten gewonnen: Kilometer 1.“ Richtig wäre überall 0.
- **Wie oft** (gleich gelaufen, 4 m Streuung, 50 Läufe je Form): Der Satz nennt km 1 bei 0 s Unterschied in 6 %, bei 3 s in 34–46 %, bei 5 s in 52–58 %, bei 8 s in 88–90 %, bei 12 s in 100 %. Es zählt der Unterschied zwischen beiden Läufen; brauchen beide gleich lang, stimmt alles. Wie lange iPhones wirklich brauchen, zeigt nur das Gerät.
- **Warum mittel:** dieselbe falsche Aussage ohne Hinweis und dieselbe Schwelle wie V1, nur an anderer Stelle. Gesamtzeit und Bestzeit stimmen.
- **Der Test hält es falsch fest:** `testWartezeitStehtImErstenKilometer` lässt in `track(ring, late: 12)` die gelaufenen Meter weg und verlangt +10 auf km 1. Derselbe Aufbau heißt in `testFehlendeMeterAnStartUndZiel` „gelaufen wurde alles“.
- **Unterwegs ebenso (alt, nicht neu):** `Track/Recorder.swift:115,127` zeigt im selben Fall den ganzen Lauf über „13 s hinter deiner Bestzeit“, im Ziel sind es 0.
- **Lösung (nachgerechnet):** Bestzeit am selben Ort beginnen lassen. `d` = Meter, die der erste Ort von heute auf den ersten 40 m der Bestzeit weiter vorn liegt (mit Vorzeichen, reine Projektion wie die letzte Zeile von `missing`). In `compareSplits`: `from = i·meters·scale + d`, `scale = (far − d)/length`, Zeile 1 weiter ab Uhrzeit 0. Ergebnis ohne Streuung: überall 0; im Stehen gewartet bleibt +12 auf km 1. Mit Streuung nennt der Satz km 1 bei 12 s noch in 0–8 % (4 m) und 8–18 % (8 m) statt in 100 % und 78–90 %. Unterwegs dasselbe `d` zu `distance` zählen.
- **Abnahme:** Test mit losgelaufen (überall gleich) und mit im Stehen gewartet (+12 auf km 1), je heute und Bestzeit.

## Klein
- **W2 Der Satz zu fehlenden Metern steht nur am Lauf selbst** · `SummaryView.swift:303`; nicht in `TodayView.swift`, `RoutesView.swift`, `HistoryView.swift` und nicht beim Vergleich mit einer solchen Bestzeit. Ablauf: Bestzeit 60 m zu früh beendet; der nächste ehrliche Lauf im selben Tempo liest „+18 s“, Kilometer +3, +4, +3, +3, +4, +1 und „Am meisten verloren: Kilometer 2“. Auch lässt sich ein solcher Lauf nicht als Bestzeit abwählen, nur löschen. **Reicht der Hinweis?** Am Tag selbst ja: Er steht direkt unter „Neue Bestzeit“, nennt Meter und Wertung. Danach nein, aber klein: rund 1 % der Zeit, bei Pausen und Wende seit Runde 8 genauso. Lösung: Hat die Bestzeit ein `RouteShortfall`, in Auswertung und „Heute“ ein Satz wie bei `today.rings.own` („Der Bestzeit fehlen laut GPS rund 60 m.“) und am Lauf „Nicht als Bestzeit werten“.
- **W3 Satz fehlt bei A nach B, wenn die Referenz spätes GPS hatte** · `RouteFit.swift:157-160`. Der Weg vor ihrem ersten Ort wird dem heutigen Lauf gutgeschrieben: Referenz 12 s spät, heute sofort Empfang und 60 m vor dem Ziel aufgehört ergibt 18 m, also kein Satz, bei 18 s Vorteil. Rundwege und hin und zurück sind richtig (42–60 m). Lösung: negatives `start` höchstens um den Weg der Referenz vor ihrem ersten Ort kürzen, dafür deren erste Zeit mitgeben.

## Besonders geprüft
- **Zurückgenommene Zeile (796ca082b):** `HistoryView.swift:30`, nur das feste Leerzeichen zwischen Monat und Jahr ist weg. Die Datei ist Zeichen für Zeichen gleich der in Lauf 2 (b5b33af85), die gebaut und getestet wurde. Kein Test berührt sie. Kein neuer Lauf nötig.
- **Zwei Abweichungen bei V2:** beide richtig. Versetzter Start auf dem Ring, auch an der Ecke: kein falscher Satz. Spätes GPS: Die Zeit zählt mit, also kein Vorteil. Wer 60 m weiter vorn steht und dort wartet, hat höchstens rund 9 s Vorteil ohne Satz.
- **Gegenrichtung:** 60 m richtig erkannt, Tafel ohne Bestzeitspalte, Summe stimmt. **Pausen:** Weg und Satz unverändert; fehlt an mehreren Stellen etwas, steht die größte da. **Abgebrochen:** nie Bestzeit, Farben nur auf gemeinsamen Kilometern.
- **Kurze Runden:** Bei 550 und 650 m gelten schon 40 m Fehlen als kürzere Runde. Bei 1 km zählen 60 m Fehlen als ganz, mit Satz (18 s sind dort 6 %).
- **Knöpfe:** eigene Liste beider Stände: alle vorhanden und verdrahtet. Größte Schrift: „Rad“ und „Gehen“ jetzt fest unter „Lauf starten“ (Bild s15).
- **Alte Daten:** Speicherform und Regelnummer unverändert. **Bewegung:** Bricht der wachsende Ring ab, steht er ganz da; „Bewegung reduzieren“ zeigt ihn sofort.

## Tests
125 → 139, 14 neu, keiner entfernt. Geänderte Erwartungen betreffen Strichstärken, feine Linien und den richtigen V3-Wortlaut, keine Regel abgeschwächt. Lücke und falsch festgeschrieben: W1.
Lauf 51878811119 selbst gelesen: grün im ersten Anlauf, 139 Tests, 0 Fehler (Prüfstand c5ef15172). `Packages` gleich, App-Ordner gleich bis auf die eine Zeile und `screenshots.txt`. Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK.

## Design Runde 9 (Mittel 9/9/9/9/8)

### Prüfer 1
Gesehen: Blatt plus 42 Einzelbilder (hell, dunkel, kleines iPhone k/s, größte Schrift, ES). Bildnamen ohne Vorsatz „Hausrunde-“.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht/modern 9: weißer Grund, Linien statt Karten, ein schwarzer Hauptknopf, Farbe nur mit Bedeutung.
- Menschlich 9: Zeichnung, Lupe und Sätze wie „Zwei Drittel davon verlierst du auf Kilometer 6“ wirken durchdacht, keine Vorlage.
- Eigenständig 9: Die Jahresringe um die eigene Strecke hat keine andere App des Hauses; sie tragen Start, Ergebnis und Liste.
- Klarheit 9: „Lauf starten“ und „10 s hinter deiner Bestzeit“ sind sofort verstanden.
- Handwerk 8, Mangel: In `9b-ich-unten` läuft der Listentext durch Uhrzeit und Kamera-Insel („5 km 26:20 · 10 km 5…“ hinter „9:41“), beides unlesbar.

#### Aufgaben nach Wirkung

**Hausrunde-D1 · `9b-ich-unten` · Text unter der Statusleiste**
Stört: Beim Scrollen kollidiert Inhalt mit der Uhrzeit.
Lösung: Oberen Sicherheitsbereich deckend füllen, hell #FFFFFF, dunkel derselbe Ton wie der Seitengrund, Höhe = Sicherheitsbereich, ohne Linie, Schatten und Verlauf. Gilt für Heute, Runden, Verlauf, Ich.
Abnahme: Im gescrollten Bild steht hinter Uhr, Insel und Akku nur Grundfarbe; Text endet sauber darunter.

**Hausrunde-D2 · `5d-aufzeichnen-ohne-plus` · Markenzeichen fehlt im Gratis-Lauf (macht die App außergewöhnlich)**
Stört: „Hausrunde erkannt“, aber keine Runde zu sehen; oben und in der Mitte rund 200 pt Leere. Wer nicht zahlt, erlebt das Eigene der App unterwegs nie.
Lösung: Den neuen Ring live wachsen lassen. Zeichnung an derselben Stelle wie in `5-aufzeichnen` (volle Breite minus 2 × 16 pt, etwa 240 pt hoch): Strecke als 4-pt-Linie #DDE3EA, gelaufener Teil 4 pt #111319, Punkt „Du“ 16 pt. Keine Bestzeit, keine Lupe (bleibt Plus). Darunter 24:03 in bisheriger Größe, dann der Hinweis einzeilig „Abstand zur Bestzeit mit Plus“ mit Pfeil, 44 pt hoch. Auf kleinen Geräten Zeichnung auf 170 pt kürzen.
Abnahme: Bild ohne Plus zeigt die Seerunde zu gut 60 % schwarz; keine leere Fläche über 60 pt; Hinweis in einer Zeile.

**Hausrunde-D3 · `6h-offene-strecke` · Zwei Zeichensprachen für dasselbe**
Stört: Bei der Seerunde liegen schneller/langsamer außen auf dem neuen Ring, beim Arbeitsweg innen auf der Strecke. Dazu fünf Legenden-Einträge in zwei Zeilen.
Lösung: Abschnittsfarben auch hier auf den äußersten Ring legen, auf der Seite in Fahrtrichtung links; Rückseite und Kappen des Rings 2 pt #111319. Mittellinie einfarbig 4 pt #111319. „dieses Mal“ entfällt.
Abnahme: Innen nur eine schwarze Linie, Farbe nur außen, Legende mit vier Einträgen in einer Zeile wie in `6c-gespeichert`.

**Hausrunde-D4 · `8b-verlauf-monat` · Halbe Seite leer**
Stört: Zwei Balken, darunter etwa 400 pt nichts; der Monat sagt weniger als die Woche.
Lösung: Unter die Monate mit 32 pt Abstand die Zeile „Dezember auf deinen Hausrunden“ (17 pt halbfett), darunter je Runde eine 72-pt-Zeile: Ringzeichnung 56 pt nur mit den Ringen dieses Monats, Name 17 pt, rechts Anzahl „4×“ 20 pt. Trennlinien wie in Runden, keine Karten. Tipp auf einen Monat wechselt die Liste.
Abnahme: Alle Runden des Monats mit Ringzeichnung sichtbar; Restfläche über der Menüleiste unter 160 pt.

**Hausrunde-D5 · `4-heute`, `11-heute-dunkel`, `30-heute-60-laeufe` · Weitere Runden ohne Ringe**
Stört: Dieselben Strecken tragen in `7-runden` Ringe, auf Heute nur eine nackte Linie; der Arbeitsweg sieht wie ein Kratzer aus.
Lösung: Dieselbe Ringzeichnung wie in Runden, 52 × 48 pt, Strecke 2 pt, grüner Ring 2 pt #B8E600, höchstens drei graue Ringe 0,75 pt #A9B3BD. Zeilenhöhe bleibt.
Abnahme: Arbeitsweg und Kirchberg-Schleife zeigen auf Heute und Runden dasselbe Zeichen mit grünem Ring, hell und dunkel.

### Prüfer 2
Gesehen: 45 Einzelbilder (kleines iPhone hell/dunkel/größte Schrift, großes iPhone, PL/ES/NL), das Blatt, Vergleichsblätter start-1/-2.

| Leicht/modern | Menschlich statt KI | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht 9: weißer Grund, keine Kästen, ein Hauptknopf, Farbe nur mit Bedeutung.
- Menschlich 9: eigene Schrift, knappe Sätze („Zwei Drittel davon verlierst du auf Kilometer 6“), keine Symbol-Kreise.
- Eigenständig 9: Die Ringe um die eigene Strecke und die Lupe im Lauf hat keine andere App des Hauses.
- Klarheit 9: Heute und Aufzeichnen sind in 2 Sekunden verstanden, auch dunkel und in größter Schrift.
- Handwerk 8: Der wichtigste Satz bricht bei einem Speicherfehler mitten im Satz ab (k17c-nicht-gespeichert-groesste-schrift). Bei offener Strecke sind die Abschnitte kaum lesbar (k6h-offene-strecke). Ein Name trennt als „Rheinuferpromena-de“ (k7c-runden-lange-namen).

#### Aufgaben nach Wirkung
**Hausrunde-D1 · k17c-nicht-gespeichert-groesste-schrift**
- Stört: „Zwei Drittel davon verlierst du auf“ – „Kilometer 6.“ fehlt, der Fehlertext steht direkt darunter; beide lesen sich wie ein Text.
- Lösung: Fehlertext in größter Schrift aus dem festen Fußbereich nehmen und als ersten Block unter die Symbolzeile in den Rollbereich setzen: „Noch nicht gespeichert.“ 22 pt halbfett #C9362E (dunkel #FF6B6B), Rest 20 pt #111318 (dunkel #F2F4F7), 20 pt Abstand, dann Datum und Zeit. Unten bleibt nur der Knopf, darüber die vorhandene weiche Ausblendung. **Abnahme:** Der Fehler steht ganz oben und vollständig; kein Satz endet ohne Ausblendung mittendrin.
**Hausrunde-D2 · k6h-offene-strecke**
- Stört: Bunte Schnipsel in der Mitte der Ringe, der Startpunkt verdeckt fast den genannten Kilometer 1, keine Kilometerzahl, fünf Legenden-Einträge in zwei Zeilen.
- Lösung: Wie bei der geschlossenen Runde die Abschnittsfarben auf den äußersten Ring legen, auf eine Längsseite; die andere Seite bleibt 1,5 pt #111318. Mittellinie ruhig 3 pt #111318. Verlustreichster Kilometer 7 pt #C9362E mit „km 1“ 15 pt halbfett außen daneben. „dieses Mal“ entfällt, Legende einzeilig mit vier Einträgen. **Abnahme:** „Kilometer 1“ aus dem Satz ist im Bild sofort zu finden; Legende einzeilig.
**Hausrunde-D3 (Markenzeichen) · 6d-neue-bestzeit, 24c-neue-bestzeit-dunkel**
- Stört: Der größte Moment der App sieht fast aus wie jeder andere Lauf; man sieht nicht, welchen Ring man geschlagen hat.
- Lösung: „Der grüne Ring wandert nach außen“. Neuer Ring 7 pt #B8E600, der geschlagene 2,5 pt gestrichelt im selben Grün mit 50 % Deckkraft. Zwei Hinweislinien wie auf Heute: außen „jetzt 39:43“ (17 pt halbfett), innen „vorher 40:40“ (15 pt #5F6673). „vorher 40:40“ oben und „Ring 5 auf der Seerunde“ unten entfallen. „Neue Bestzeit“ 28 pt. Beim Öffnen löst sich das Grün einmal vom alten Ring und zieht in 1,2 s um die Strecke; bei reduzierter Bewegung sofort das Endbild. **Abnahme:** Das Standbild zeigt alten und neuen Bestzeit-Ring mit beiden Zeiten; ohne Überschrift als Rekord erkennbar.
**Hausrunde-D4 · 5d-aufzeichnen-ohne-plus, k5d-aufzeichnen-ohne-plus**
- Stört: Ohne Plus fehlt die Strecke ganz; über und unter der Zeit stehen große leere Flächen, das Eigene der App ist weg.
- Lösung: Streckenlinie wie in 5-aufzeichnen zeigen (gelaufen 5 pt #111318, Rest #D9DEE3, eigener Punkt 12 pt), ohne grünen Punkt und ohne Lupe. Darunter die Zeit 72 pt, dann der Plus-Hinweis einzeilig: „Abstand zur Bestzeit mit Plus“, 15 pt, 44 pt hoch. **Abnahme:** Strecke und eigener Punkt sichtbar, Hinweis einzeilig, keine Leerfläche über 80 pt.
**Hausrunde-D5 · k7c-runden-lange-namen**
- Stört: „Rheinuferpromena-/de“ – zwei Buchstaben allein in der zweiten Zeile.
- Lösung: Ringbild in der Zeile auf kleinem iPhone von etwa 86 auf 72 pt, Abstand zum Namen 12 pt; der Name darf bis 90 % schrumpfen, bevor er trennt. **Abnahme:** „Rheinuferpromenade“ steht in einer Zeile; „Große Seerunde über den Kirchberg und zurück“ bleibt vollständig.
**Hausrunde-D6 · 3-plan**
- Stört: Vier Textabsätze mit grauen Untertiteln, darunter fast ein Drittel leer; die Strecke, das Bild der App, kommt nicht vor.
- Lösung: Drei Zeilen mit je 72 pt großer Strecke links statt Ziffer: gestrichelt „Einmal laufen“, ein Ring „Zweimal gleich = Hausrunde“, schwarzer und grüner Punkt „Gegen deine Bestzeit, mit Plus“. Titel 20 pt halbfett, höchstens eine Zeile Grau 15 pt. Hinweis zum Standort (nur während einer Aufzeichnung) und „Kein Konto nötig“ 13 pt über dem Knopf. **Abnahme:** Das Prinzip ist ohne die grauen Zeilen verständlich; der Inhalt reicht bis etwa 80 pt über den Knopf.

### Prüfer 3
Gesehen: 57 Einzelbilder (normal, dunkel, kleines iPhone k und s, größte Schrift, fr/es/pl), dann Blatt, start-1 und start-2.

| Merkmal | Note | Begründung |
|---|---|---|
| leicht/modern | 9 | Weißer Grund, feine Linien statt Karten, ein Hauptknopf je Bildschirm |
| menschlich statt KI | 9 | Eigene Zeichnung der Strecke, Sätze wie „Zwei Drittel davon verlierst du auf Kilometer 6.“ |
| eigenständig | 9 | Ringe um die eigene Runde; keine andere App auf start-1/start-2 sieht so aus |
| Klarheit | 9 | „Lauf starten“ und „10 s hinter deiner Bestzeit“ sofort verstanden |
| Handwerk | 8 | Hausrunde-9b-ich-unten: gescrollter Text („5 km 26:20 · 10 km 5…“) liegt lesbar unter Uhrzeit und Insel |

#### Mangel (hält die Note unter 9)
**Hausrunde-D1 · Hausrunde-9b-ich-unten, auch Hausrunde-s9b-ich-unten**
- Stört: Inhalt läuft ungeschützt unter die Statusleiste. In 9b überdeckt „9:41“ die Zeile der Bestleistungen, in s9b klebt „Plus“ direkt unter der Uhr.
- Lösung: Deckende Fläche von der Oberkante bis zum Ende des oberen sicheren Bereichs, volle Breite, hell #FFFFFF, dunkel in der Grundfarbe des Bildschirms. Kein Verlauf, kein Schatten. Sobald gescrollt ist, darunter 0,5-pt-Linie wie über der Menüleiste. Als gemeinsamer Baustein für Heute, Runden, einzelne Runde, Verlauf, Ich.
- Abnahme: 9b, k9b, s9b und ein gescrolltes dunkles Bild zeigen hinter Uhr, Insel und Akku keinen Text und keine Linie.

#### Verbesserungen (kein Notenabzug)
**Hausrunde-D2 · Hausrunde-5d-aufzeichnen-ohne-plus**
- Stört: Ohne Plus fehlt die Strecke ganz; über und unter der Zeit bleiben je rund 170 pt leer, das Markenbild verschwindet.
- Lösung: Dieselbe Streckenzeichnung wie in 5 an derselben Stelle: gelaufen #111318, Rest #D9DFE4, Punkt „Du“; ohne Lupe und ohne grünen Punkt. Zeit „24:03“ rückt auf die Höhe der „10 s“ in 5, das Plus-Feld direkt unter „Zeit“.
- Abnahme: 5d zeigt Strecke und eigenen Punkt, aber keinen Abstand; keine Lücke über 90 pt.

**Hausrunde-D3 · Hausrunde-6h-offene-strecke, Hausrunde-s6h**
- Stört: Bei der Seerunde (6c) trägt der äußere Ring die Farben, beim Arbeitsweg die Mittellinie. Dadurch braucht die Legende einen fünften Eintrag und bricht in zwei Zeilen um.
- Lösung: Äußere Linie in #111318, 3 pt wie in 6c. Eintrag „dieses Mal“ streichen; Farben bleiben auf der Mittellinie, weil Hin- und Rückseite sonst doppelt zählen. Legende einzeilig: Bestzeit, schneller, langsamer, gleich.
- Abnahme: 6h und s6h haben eine einzeilige Legende mit vier Einträgen und einen kräftigen äußeren Ring.

**Hausrunde-D4 · Hausrunde-7-runden, Hausrunde-7d-runden-dunkel**
- Stört: Der letzte Lauf ist in der Liste ein blasser Haarstrich, auf Heute (4) ein kräftiger schwarzer Ring. Dieselbe Runde sieht verschieden aus.
- Lösung: Äußersten Ring in der Liste 1,5 pt, hell #111318, dunkel #F4F6F8, mit 2 pt Abstand zum grünen Ring.
- Abnahme: Seerunde in 7 zeigt von innen nach außen Strecke, graue Ringe, Grün, Schwarz, wie in 4.

**Hausrunde-D5 · Hausrunde-7b-eine-runde (Markenzeichen: jeder Ring ist ein Lauf)**
- Stört: Die Ringe sind das Beste an der App, aber in der Einzelansicht lässt sich nicht erkennen, welcher Ring welcher Lauf ist.
- Lösung: Tipp auf eine Zeile oder Ziehen über die Ringe wählt einen Lauf. Sein Ring wird 3 pt #111318, die übrigen treten auf #D9DFE4 zurück, die Bestzeit bleibt grün. Die untere Beschriftung wechselt von „zuletzt +36 s“ auf Datum und Abstand, z. B. „3. Dez. +1:20“, ihre Linie endet am gewählten Ring. Zeile halbfett; beim Ringwechsel leichter Tastimpuls. Ohne Auswahl bleibt alles wie jetzt.
- Abnahme: Neues Bild mit gewähltem 3. Dezember: genau ein hervorgehobener dritter Ring, Beschriftung „3. Dez. +1:20“, passende Zeile halbfett.


# Hausrunde – Funktionsprüfung Runde 10, 26.12. (dritte)
**Urteil: nicht bestanden, zwei mittlere Punkte (X1, X2), beide in dieser Runde neu entstanden.** W1 ist im Ziel behoben, W2 und W3 sind behoben, keine Funktion ist verloren.
**Stand:** 2f85816a2 gegen 796ca082b, Kopf 226c16124 nur Fotos. Pfade ab `Apps/Hausrunde/Sources/`. Gerechnet mit dem echten Swift unter Linux: RouteMath, RouteBook, RouteFit, RingMath ganz, dazu `gap`, `headStart`, `bestDistance` aus dem Recorder wörtlich (`arbeit/Hausrunde/`: bau.py mit ziel, unterwegs, loesung, ring, offen, luecke). GPS-Streuung nachgestellt, nichts am Gerät gesehen.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| W1 Kilometer 1 im Ziel | behoben, bekannter Rest bei versetztem Start | `Track/RouteBook.swift:135-201`, Zahlen unten |
| W1 unterwegs | **neuer Fehler, X1** | `Track/Recorder.swift:112-131` |
| W2 Bestzeit mit fehlendem Stück | behoben, Rest X4 | `Library.swift:8-27,187-203`, `Views/SummaryView.swift:185,327-333`, `Views/TodayView.swift:361` |
| W3 Referenz mit spätem GPS | behoben | `Track/RouteFit.swift:150-174`; echter Code und Testfälle für drei Formen gelesen |

## Mittel
**X1 Kurz vor dem Ziel springt „vor/hinter deiner Bestzeit“ um 5 bis 16 s** · `RouteBook.swift:195-199`, aufgerufen aus `Recorder.swift:119`. `headStart` vergleicht auch die Ziele beider Läufe. Unterwegs ist das „Ziel“ von heute aber nur der aktuelle Ort. Auf den ersten und letzten rund 115 m eines Rundwegs (hin und zurück ebenso, dort vor allem am Ende) hält die Regel den Lauf für woanders gestartet.
- **Ablauf:** 5,2-km-Rundweg, heute 12 s im Stehen auf GPS gewartet, sonst gleich schnell. Die Anzeige steht richtig auf „12 s hinter“, springt 115 m vor dem Ziel auf „3 s **vor** deiner Bestzeit“, bleibt rund 23 s so und endet im Ziel bei +12.
- **Gleich gelaufen, richtig wäre 0** (GPS heute/Bestzeit, größter Fehler am Ende): 5/5 s: 7 s; 8/8 s: 10 s; 12/12 s: 16 s; 0/5 s: 5 s; 0/12 s: 13 s; Dauer 14 bis 35 s. Am Anfang bis 13 s für 13 bis 23 s.
- **Neu:** Im alten Stand war die Anzeige bei gleichem Verzug (5/5, 8/8, 12/12) und beim Warten (12/0) die ganze Zeit richtig.
- **Dazu versetzter Start:** Beide 5 s spät und 30 m weiter gestartet: den ganzen Lauf 7 s „vor“, 12/12 bei 60 m 16 s, im Ziel 0. Alt: 0. Das Ziel sagt in solchen Fällen meist „Ohne Vergleich“, unterwegs wird `isSure` nicht gelesen.
- **Warum mittel:** falsche große Zahl ohne Hinweis, auf dem Schlussstück sogar mit falschem Vorzeichen, schon bei 5 s Verzug. Auch auf dem Sperrbildschirm (`LiveRun.swift:44`).
- **Lösung (nachgerechnet):** Unterwegs den Zielvergleich weglassen und den Suchweg nicht durch ein Drittel des heutigen Wegs begrenzen (`length / 3` nur im Ziel). Ergebnis bei gleichem Start: überall 0, am Anfang, in der Mitte und am Ende. Passt der Versatz nicht zum Weg vor dem ersten Ort (`isSure` falsch), unterwegs nur nach Strecke vergleichen wie bisher.
- **Abnahme:** Test über `Recorder.gap` an jedem Punkt vom Start bis ins Ziel, nicht nur bei 3 km (`testUnterwegsZaehltDerSelbeOrt` prüft eine Stelle und nicht den Recorder).

**X2 Offene Strecke im Linksbogen: Ring ohne Farben, genannter Kilometer an der falschen Stelle** · `Views/RingMath.swift:182-200,233`. Farben liegen nur auf der Ringseite links der Laufrichtung. Biegt der Weg links herum fast zum Start zurück (Ziel mehr als 150 m entfernt, sonst gilt er als Rundweg), liegt links innen, und innen gibt es keinen Ring.
- **Ablauf:** Rechteck 1.500 × 1.200 m links herum, Ziel 300 m vor der Haustür. Ring mit Wertung: 0 %. Der Satz sagt „Am meisten verloren: Kilometer 3“, dick markiert ist ein kurzes Stück bei Kilometer 1, 276 pt daneben. So bei 5 von 6 Kilometern. „schneller“ und „langsamer“ stehen in der Farberklärung, sind aber nicht im Bild.
- **Wie oft:** bei dieser Form für jedes Ziel von 160 bis 800 m neben dem Start (320 pt: bis 1.200 m), bei 3.000 × 1.500 m durchgehend bis 1.200 m, auch bei einem U mit 400 m zwischen den Schenkeln. Rechts herum richtig (82 bis 94 % des Rings gefärbt, 0 falsch). Gerade, L und Halbrunde richtig. In 1.195 Bildern wilder Zufallsformen 93-mal falsche Stelle.
- **Neu:** Vorher lagen die Farben auf der Strecke selbst, also immer richtig. Tafel, Satz und Kilometer-Zeichnung stimmen. Der Test nimmt nur eine Treppenform und zählt Stücke, prüft aber nicht, wo sie liegen.
- **Lösung:** Je Strecke die Seite nehmen, auf der mehr Kilometer Platz haben (der gespiegelte Fall zeigt: rechts passt alles). Hat danach ein Kilometer kein eigenes Stück, die Farben wie bisher auf die Strecke legen, nie an eine Ersatzstelle.
- **Abnahme:** Test mit Fast-Runde und U in beiden Richtungen: Mitte des Stücks liegt am genannten Kilometer.

## Klein
- **X3 „Das GPS kam zu spät“ schon bei 2 s** · `RouteBook.swift:193-194`. Liegt der erste Ort 25 m daneben (angenommen, klingt in 8 s ab), steht bei 2 s Verzug auf beiden Seiten in 25 % (4 m Streuung) und 36 % (8 m) der ganz normalen Läufe „Ohne Vergleich: Kilometer 1“. Der mögliche Fehler ist dort nur 2 bis 5 s. Lösung: erst ab etwa 5 s Verzug als unsicher werten, darunter nach Strecke vergleichen. Am Gerät klären, wie genau der erste Ort ist.
- **X4 Bild zum Teilen bleibt alt** · `SummaryView.swift:266,659`. Wird nur einmal erzeugt. Nach „Nicht als Bestzeit werten“ steht im geteilten Bild bis zum nächsten Öffnen noch der Abstand zur früheren Bestzeit. Lösung: neu erzeugen, wenn sich `ownWhole` ändert. (Beim Knopf „Doch als ganze Runde werten“ alt.)
- **X5 Rundweg mit tiefer Bucht: zwei dicke Stücke statt einem** (alt) · `RingMath.swift:192`. 72 von 1.636 Zufallsbildern, hin und zurück 67 von 2.336; beide Stücke liegen am richtigen Kilometer.

## Besonders geprüft
- **Kilometer 1 im Ziel, gleicher Start** (gestanden, gelaufen, gegangen; heute, Bestzeit, beide; 3 bis 12 s Verzug; 3 Formen, je 75 Läufe): Bei 4 m Streuung nennt der Satz km 1 falsch in 1 bis 11 % (ohne Verzug 7 %), bei 8 m in 9 bis 23 % (ohne Verzug 15 %). Bleibt also im Bereich der Streuung. „Ohne Vergleich“: 0 % (4 m), 0 bis 12 % (8 m).
- **Versetzter Start und spätes GPS, Rundweg, 4 m Streuung:** 15 m: Satz falsch in 18 bis 43 %, Fehler meist 4, höchstens 8 s. 30 m: 53 bis 70 % „Ohne Vergleich“, 10 bis 28 % falscher Satz, Mittel 4 bis 7, höchstens 12 s. Ab 45 m immer „Ohne Vergleich“. Der bekannte Rest beginnt also schon bei 15 m, verlangt aber beides zugleich, ab etwa 4 s Verzug. Gesamtzeit und Bestzeit stimmen. Bleibt klein.
- **Bestzeit mit fehlendem Stück:** Satz und Knopf richtig, zurück mit „Doch als ganze Runde werten“. Wirkt über `Library.fit` auf Heute, Runden, eine Runde, Auswertung und Vergleich unterwegs; keine falsche Frage nach neuer Runde. Bestleistungen (5 und 10 km) hängen zu Recht nicht daran.
- **Alte Daten:** Speicherform und Regelnummer unverändert; `ownWhole = false` schrieb der geprüfte Stand nie.
- **Seitenbaustein `hrPage`:** Abdeckung nur im Bereich der Uhr, nimmt keine Tipper an; Zurück-Knopf frei (7f). Knöpfe auf den gesehenen Bildern erreichbar. 9b und 9d zeigen das Seitenende von „Ich“ nicht ganz, das ist die Aufnahme, am Gerät einmal ansehen.
- **Knöpfe:** eigene Liste beider Stände, alle vorhanden; neu nur „Nicht als Bestzeit werten“. **Bewegung:** nichts Neues hängt am Einblenden; der Name „km 1“ erscheint erst am fertigen Ring. **Rechenzeit unterwegs:** 2 ms bei 7.500 Punkten.

## Tests
139 → 149, 10 neu, keiner entfernt. Geänderte Erwartungen (Wartezeit, offene Strecke, Listenringe) passen zur neuen Regel; Lücken siehe X1 und X2.
Lauf 51968411742 selbst gelesen: grün im ersten Anlauf, 149 Tests, 0 Fehler (Prüfstand afd4628bb). `Packages` und App-Ordner gleich dem Programmstand bis auf `screenshots.txt`; Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK.

## Design Runde 10 (Mittel 9/9/9/9/8)

### Prüfer 1
Gesehen: Blatt, beide Vergleichsblätter, 49 Einzelbilder (hell, dunkel, kleines iPhone k/s, größte Schrift, Polnisch).

| Kriterium | Note | Begründung |
|---|---|---|
| leicht/modern | 9 | Weiß, Linien statt Karten, ein schwarzer Hauptknopf, eine Akzentfarbe. |
| menschlich statt KI | 9 | Gezeichnete Runde, echte Sätze („Zwei Drittel davon verlierst du auf Kilometer 6“), keine Symbolkästchen. |
| eigenständig | 9 | Ringe je Lauf und Lupe mit Du/Bestzeit hat keine andere App des Hauses. |
| Klarheit | 9 | Heute und Aufzeichnen sind in 2 Sekunden verstanden. |
| Handwerk | 8 | `7f-eine-runde-unten-dunkel`: beim Blättern nur noch Datum und Zeit, kein Rundenname, kein Jahr als Halt. `s17b-gespeichert-groesste-schrift`: der neue Ring ist nicht zu sehen. `6c-gespeichert`: der genannte Kilometer 6 ist am Ring nicht beschriftet. |

#### Aufgaben nach Wirkung
**Hausrunde-D1 (Markenzeichen) · `7b-eine-runde`** – Die Ringe sind nur ein Bild, die Liste darunter hat keine Verbindung dazu.
Lösung: Tippen auf eine Zeile hebt genau den Ring dieses Laufs hervor: 4 pt, #0F1218 (dunkel #F2F4F7), übrige Ringe 1 pt mit 35 % Deckkraft, Bestzeit bleibt #B8E600. Die untere Beschriftung wechselt von „zuletzt +36 s“ auf „10. Dez. +57 s“, ihre Linie zeigt auf den gewählten Ring. Gewählte Zeile: Datum halbfett, 8-pt-Punkt #0F1218 links vom Wert. Umgekehrt wählt Fingerziehen quer über die Ringe die Läufe durch, mit leichtem Tick. Bei gebündelten Ringen (60 Läufe) wird der gewählte Lauf als eigener Ring an seiner Stelle gezeigt. Einzelheiten des Laufs öffnen per Tippen auf die Beschriftung.
Abnahme: Neues Bild mit gewähltem 10. Dezember: ein kräftiger Ring innen, Beschriftung „10. Dez. +57 s“, Zeile markiert.

**Hausrunde-D2 · `7f-eine-runde-unten-dunkel`** – Nach dem Blättern fehlt der Rundenname; Dutzende gleiche Zeilen ohne Gliederung.
Lösung: Sobald der große Titel weg ist, „Seerunde“ 17 pt halbfett mittig auf Höhe des Zurück-Knopfs, darunter 1-pt-Linie. Zeilen nach Jahr gliedern: „2026“ 17 pt halbfett links, rechts „48 Läufe“ 15 pt grau, 24 pt Abstand davor. Jahreszahl in den Zeilen weglassen („19. Feb.“).
Abnahme: Im geblätterten Bild stehen „Seerunde“ oben und die Zwischenzeile „2025“; keine Zeile wiederholt das Jahr.

**Hausrunde-D3 · `6c-gespeichert`, `24b-gespeichert-dunkel`, `6l-bestzeit-mit-luecke`** – Der Satz nennt Kilometer 6, am Ring steht nichts; bei `6h-offene-strecke` steht dagegen „km 1“. Hellgrüne Bestzeit und grüne Doppellinie „schneller“ liegen direkt aneinander.
Lösung: Am dicken roten Stück außen „km 6“ 15 pt halbfett #C8372D (dunkel #FF6B6B), 8 pt Abstand. Zwischen äußerstem Ring und Bestzeit-Ring mindestens 6 pt Luft.
Abnahme: „km 6“ steht am roten Stück; zwischen Grün und Hellgrün ist auf ganzer Länge ein weißer Streifen zu sehen.

**Hausrunde-D4 · `s17b-gespeichert-groesste-schrift`** – Text und Knopf füllen den Schirm, vom neuen Ring und davon, dass es weitergeht, sieht man nichts.
Lösung: Satz kürzen auf „Am meisten verloren: km 6“ und auf höchstens 28 pt begrenzen (2 Zeilen). „Seerunde · 24. Dez.“ in einer Zeile links neben die Symbole, höchstens 20 pt. Darunter den Ring mit mindestens 150 pt Höhe.
Abnahme: Zeit, Abstand, Satz und vollständiger Ring stehen ohne Blättern über „Fertig“.

**Hausrunde-D5 · `s4-heute`, `k4-heute`** – Auf kleinen iPhones endet Heute mit rund 75 pt Leere; dass darunter weitere Runden kommen, ist nicht erkennbar.
Lösung: Ringbild auf diesen Geräten 24 pt niedriger, Abstand vor „Weitere Runden“ wie auf dem großen iPhone (24 pt). Überschrift und erste Zeile müssen in die Leere rücken; die Zeile darf angeschnitten sein.
Abnahme: „Weitere Runden“ und mindestens die halbe Zeile „Arbeitsweg“ sind ohne Blättern sichtbar.

**Hausrunde-D6 · `8b-verlauf-monat`** – Zwei Balken, darunter der halbe Schirm leer; der einzige Bereich ohne eigenes Gesicht.
Lösung: Unter jedem Monat die gelaufenen Hausrunden als kleine Ringbilder (44 pt, 12 pt Abstand) mit Anzahl darunter („4×“, 13 pt grau); so viele Ringe wie Läufe in diesem Monat. Balken von 8 auf 4 pt. Monat ohne Hausrunde: keine Bilderzeile.
Abnahme: Unter Dezember stehen drei Ringbilder mit Anzahl, deren Summe 11 ergibt; unter November Summe 3.

### Prüfer 2
Gesehen: Blatt, beide Vergleichsblätter und gut 50 Einzelbilder (normal, klein „k“, schmal „s“, dunkel, größte Schrift, EU-Sprachen).
Nicht gewertet: Bei den „s“-Bildern ist die Statusleiste rechts abgeschnitten; das halte ich für einen Aufnahmefehler.

| Merkmal | Note | Begründung |
|---|---|---|
| leicht/modern | 9 | Weißer Grund, Haarlinien statt Karten, ein schwarzer Hauptknopf, Grün fast nur für die Bestzeit. |
| menschlich statt KI | 9 | Strecke als Zeichnung, Lupe mit zwei Punkten, klare Sätze („Zwei Drittel davon verlierst du auf Kilometer 6“). |
| eigenständig | 9 | Die Jahresringe um die eigene Strecke hat keine andere App auf den Vergleichsblättern; sie tragen vom Einstieg bis zur Auswertung. |
| Klarheit | 9 | „Lauf starten“ und „10 s hinter deiner Bestzeit“ versteht man sofort, auch dunkel und in größter Schrift. |
| Handwerk | 8 | Rundenname abgeschnitten (s7c); genannter Kilometer nach dem Speichern nicht markiert (k6l, 6k, k24b); 60 Läufe sehen aus wie rund ein Dutzend (k30). |

#### Aufgaben nach Wirkung

**Hausrunde-D1 – Ringe, die wirklich mitwachsen (Markenzeichen)** · k30-heute-60-laeufe, k7c-runden-lange-namen
- Stört: Der Einstieg verspricht „Jeder Lauf legt einen Ring“. Bei 60 Läufen sind nur rund ein Dutzend Linien da; ab dort wächst das Bild nicht mehr sichtbar.
- Lösung: Wie beim Baum bündeln. Je volle 10 Läufe ein Zehnerring, 1,5 pt, #6B7280 (dunkel #9CA3AF); die Läufe danach als Einzelringe, 0,75 pt, #B6BEC8 (dunkel #4B5563). Ab 100 Läufen je volle 100 ein Ring mit 2,5 pt. Bestzeit (grün, 3 pt) und letzter Lauf (schwarz, 3 pt) ersetzen ihre Linie an der richtigen Stelle. Bandbreite bleibt etwa 46 pt, Abstand mindestens 2,5 pt. In den kleinen Bildern der Rundenliste nur Zehnerringe, Bestzeit und letzten Lauf zeigen (unter 10 Läufen wie heute). Beim 10., 20., 30. … Lauf verschmelzen nach dem Speichern zehn feine Ringe zu einem; Zeile darunter: „Zehn Läufe, ein Ring“.
- Abnahme: Auf k30 lassen sich die Zehnerringe zählen; 6, 14 und 60 Läufe sind auf einen Blick verschieden.

**Hausrunde-D2 – Genannten Kilometer auch am Ring zeigen** · k6l, 6k-ohne-vergleich, k24b-gespeichert-dunkel, k32
- Stört: Der Satz nennt „Kilometer 6“, am Ring steht aber keine Zahl. Vor dem Speichern (6-auswertung) und auf dem Arbeitsweg (k6h) ist sie da.
- Lösung: An die Mitte des dicken roten Abschnitts außen „km 6“ setzen, 15 pt halbfett, #C8352D (dunkel #FF6B6B), 8 pt Abstand zur Linie. Reicht der Platz unten nicht, Ringbild um 20 pt verkleinern. Andere Kilometer bleiben ohne Zahl.
- Abnahme: Auf allen vier Bildern steht „km 6“ am dicken roten Stück, ohne Titel oder Linie zu berühren.

**Hausrunde-D3 – Rundennamen nie abschneiden** · s7c-runden-lange-namen
- Stört: „Große Seerunde über den Kirchber…“ endet mitten im Wort, „Rheinuferpro-menade“ wird getrennt.
- Lösung: Auf Breiten unter 375 pt das Ringbild von etwa 80 auf 60 pt verkleinern und den Abstand zum Text auf 10 pt setzen. Name bis zu vier Zeilen, 17 pt; passt ein einzelnes Wort nicht, Schrift bis 15 pt verkleinern statt trennen. Zeile wächst mit.
- Abnahme: Auf s7c stehen alle drei Namen vollständig, ohne „…“; „Rheinuferpromenade“ steht in einer Zeile.

**Hausrunde-D4 – Lange Laufliste lesbar machen** · 7f-eine-runde-unten-dunkel, 7b-eine-runde
- Stört: Weit unten stehen nur noch Datum und Zeit. Man sieht weder, welche Runde es ist, noch ob ein Lauf gut war.
- Lösung: Beim Scrollen neben dem Zurück-Knopf „Seerunde“ mittig zeigen (17 pt halbfett). Liste nach Monat gliedern („Februar 2026“, 15 pt halbfett, 24 pt Abstand davor), Zeilen nur noch „Do. 19.“. Links neben der Zeit den Abstand zur Bestzeit in 15 pt, #5F6672 (dunkel #9CA3AF), z. B. „+2:26“; nicht rot, damit die Liste ruhig bleibt.
- Abnahme: Auf 7f sind Rundenname, Monat und je Zeile der Abstand zu sehen.

**Hausrunde-D5 – Verlauf in größter Schrift kürzen** · s26-verlauf-groesste-schrift
- Stört: Untertitel (drei Zeilen) und Woche/Monat/Jahr als drei volle Zeilen füllen den Schirm; die Kilometer sind an der Menüleiste angeschnitten. „Runden“ löst das schon besser (s18: „Alle“ mit Pfeil).
- Lösung: Dieselbe Auswahl wie auf s18 nehmen: eine Zeile „Woche“ mit Pfeil nach unten, mindestens 44 pt hoch. Untertitel in größter Schrift auf „18 Einheiten“ kürzen.
- Abnahme: Auf s26 sind „KW 52“ und „31,9 km“ ohne Scrollen vollständig zu lesen.

### Prüfer 3
Gesehen: rund 70 Einzelbilder (Ablauf, dunkel, kleine iPhones k und s, größte Schrift, sechs Sprachen), danach das Blatt und start-1/start-2.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** Weißer Grund, feine Linien statt Karten, ein Hauptknopf. Dunkel gleichwertig (11, 12, 24b).
- **Menschlich 9:** Echte Sätze („Zwei Drittel davon verlierst du auf Kilometer 6“), keine Symbolkästchen, kein Verlauf.
- **Eigenständig 9:** Ringe um die eigene Runde und die Lupe mit zwei Punkten hat keine andere App des Hauses. Nicht 10: Der Monatsverlauf (8b) zeigt nur Standardbalken.
- **Klarheit 9:** Start, Abstand und Ergebnis sind in 2 Sekunden erfasst. Einzelne Sonderfälle siehe D1.
- **Handwerk 8:** Schwarz bedeutet laut Legende „gleich“, steht aber auch dort, wo gar nicht verglichen wurde (6k, 6h). Auf dem schmalen iPhone ist die Legende halb verblasst (s6g), ein Rundenname abgeschnitten (s7c), ein Knopfpaar ungleich hoch (s29).

#### Aufgaben nach Wirkung

**Hausrunde-D1 · 6k-ohne-vergleich, 6h-offene-strecke, 6j (dunkel), s6k, s6h**
Stört: In 6k steht „Ohne Vergleich: Kilometer 1“, der Ring zeichnet Kilometer 1 aber schwarz, also „gleich“. In 6h ist die ganze Rückseite des Rings schwarz, obwohl dort keine Messung liegt.
Lösung: Nicht verglichene Abschnitte im äußeren Ring als graue Punktlinie (2 pt, Abstand 5 pt, hell #8A929E, dunkel #7C8492). Bei offener Strecke die Rückseite samt Endbögen als durchgehende Linie 1 pt in #B4BCC6, dunkel #4A505A. In 6k fünfter Legendeneintrag „ohne Vergleich“; passt er nicht in die Zeile, Legende zweizeilig.
Abnahme: In 6k ist Kilometer 1 grau gepunktet und steht in der Legende; in 6h ist nur die gemessene Seite schwarz, rot oder grün.

**Hausrunde-D2 · 8b-verlauf-monat (Markenzeichen)**
Stört: Zwei schwarze Balken, darunter mehr als die halbe Seite leer. Der schönste Gedanke der App fehlt gerade in der Rückschau.
Lösung: Je Monat unter der Kilometerzahl statt des Balkens eine Reihe der gelaufenen Hausrunden in echter Form, je 88 pt breit, 16 pt Abstand, mit genau so vielen Ringen wie Läufen in diesem Monat. Grün #B8E600 nur, wenn die Bestzeit in diesem Monat fiel. Darunter Name und „4×“ in 13 pt #5F6672. Höchstens drei Formen, danach „+2“. Textzeile bleibt, Balken fällt weg.
Abnahme: Dezember und November sind an Form und Ringzahl zu unterscheiden, kein Balken mehr auf der Seite.

**Hausrunde-D3 · s6g-nicht-gespeichert**
Stört: Die Legende verschwindet halb im Weiß über der Fehlermeldung und wirkt wie ein Darstellungsfehler; die Meldung selbst ist schwarz und fällt kaum auf.
Lösung: Wie in s17c die Meldung nach oben, direkt unter die Symbolzeile: „Noch nicht gespeichert.“ 17 pt halbfett #C8352D, Rest 15 pt #111318. Unten bleibt nur der Knopf. In allen Schriftgrößen gleich.
Abnahme: Legende voll deckend und ganz lesbar, Meldung über der Zeit 40:19.

**Hausrunde-D4 · s7c-runden-lange-namen**
Stört: „Große Seerunde über den Kirchber…“ ist mitten im Wort abgeschnitten.
Lösung: Bei Bildschirmbreite unter 350 pt die Ringform von 82 auf 64 pt verkleinern und Namen über drei Zeilen auf 15 pt setzen; Zeile darf auf vier Zeilen wachsen.
Abnahme: Der volle Name ist ohne Auslassungspunkte zu lesen.

**Hausrunde-D5 · s29-neue-runde**
Stört: „Ja, eigene Runde“ bricht um und ist höher als „Nein, Ausnahme“; das Paar wirkt schief.
Lösung: Beide Knöpfe immer gleich hoch; passt eine Beschriftung nicht in eine Zeile, beide untereinander, je 44 pt hoch, volle Breite, 8 pt Abstand.
Abnahme: Beide Knöpfe gleich hoch und einzeilig.

# Lauf 11, 27.12., Funktion
**Urteil: bestanden, kleine Nacharbeit (Y1, Y2).** X1 bis X5 sind behoben, kein schwerer oder mittlerer Mangel, keine Funktion verloren.
**Stand:** d63ea7afb gegen 226c16124, Pfade ab `Apps/Hausrunde/Sources/`. Gerechnet mit dem echten Swift unter Linux (RouteMath, RouteBook, RouteFit, Rival, RingMath unverändert übernommen, Orte im Sekundentakt durch den 3-m- und den 60-m/s-Filter). GPS-Fehler sind nachgestellt, nichts am Gerät gesehen.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| X1 Abstand springt vor dem Ziel | bestanden | `Track/Rival.swift`, `Track/Recorder.swift:114-141`; Tests `testAbstandAnJedemPunktImAufzeichner`, `testSpaetesGPSUnterwegs`, `testVersetzterStartUnterwegs`. Nachgerechnet: gleich gelaufen überall 0, Rundweg um bis zu 150 m versetzt höchstens 0,6 s daneben. Rest bei schlechtem GPS: Y1, Y2 |
| X2 Ring ohne Farben, falsche Stelle | bestanden | `Views/RingMath.swift:180-280`; 12.128 eigene Zufallsbilder (Rundweg, Fast-Runde, offen, hin und zurück, beide Richtungen, zwei Größen): 0-mal falsche Stelle, 0-mal kein Stück |
| X3 „GPS kam zu spät“ schon bei 2 s | bestanden | `Track/RouteBook.swift:182,196`; `testWenigeSekundenSindKeinSpaetesGPS` |
| X4 Bild zum Teilen bleibt alt | bestanden (Test und Quelltext) | `Views/SummaryView.swift:267`, `Views/ShareCard.swift:42`; `testBildZumTeilenZiehtMit` prüft das Bild, nicht die Ansicht |
| X5 zwei dicke Stücke | bestanden | dieselben 12.128 Bilder: 0-mal zwei Stücke |

## Der rote Test (Lauf 52006930410)
**Der Test wurde berichtigt, die App nicht geändert, und das ist richtig so.** `Sources/Track` ist im roten Stand und in d63ea7afb gleich. Rot war nur eine von zwei Prüfungen: Von A nach B, 12 s zurück, sollte das Bestzeit-Ich bis ins Ziel 40 m voraus sein. Auf den letzten 40 m geht das nicht, dort steht es schon im Ziel (gemessen 30, 24, 18, 12, 6, 0 m). Der große Abstand in Sekunden war auch dort richtig. Der neue Sollwert ist „40 m, höchstens der Rest des Wegs“. Sonst wurde der Test strenger: erlaubte Abweichung 4 statt 6 m, und die Grenze bei 4.000 m ist weg, er prüft jetzt bis ins Ziel.

## Neue Mängel
**Y1 (klein) Ungenauer erster Ort auf dem Rundweg: fester Fehler für den ganzen Lauf** · `Track/Rival.swift:114-126`. Der Startort steht nach 50 m fest. Nur 10 m Abweichung sind erlaubt, und der erste Ort zählt voll.
- **Ablauf:** Gleich gelaufen, der erste Ort liegt 25 m weiter vorn, nach wenigen Sekunden stimmt das GPS. Angezeigt werden vom Start bis ins Ziel 6 s „hinter“, die Auswertung sagt 0. 25 m weiter hinten: 7 s „vor“. Kommt das GPS erst nach 7 s, steht den ganzen Lauf „Ohne Abstand“, obwohl die Auswertung vergleicht.
- **Wie oft** (angenommen: Fehler klingt in 4 s ab, beide Läufe betroffen, je 300 Läufe; GPS nach 1 bis 3 s): erster Ort auf 10 m genau: 0 bis 1 % ab 5 s falsch. 20 m: 10 bis 11 %. 30 m: 18 bis 20 %. „Ohne Abstand“ bei GPS nach 7 s: 3, 18 und 30 %.
- **Warum klein:** Die alte Rechnung nach Strecke lag in denselben Fällen mehr als doppelt so oft falsch. Hin und zurück und A nach B sind nicht betroffen.
- **Lösung:** Den Startort zusätzlich aus dem Weg nach den ersten 8 s zurückrechnen; passt eine der beiden Rechnungen zur Haustür, gilt die Haustür. Probe: bei 20 m Genauigkeit 7 statt 10 bis 11 %, „Ohne Abstand“ 8 statt 18 %. Besser, wenn der Aufzeichner die Genauigkeit jedes Orts mitgibt und Orte über 15 m den Startort nicht festlegen (nicht gerechnet).
- **Test:** Rundweg, erster Ort 25 m vor und hinter der Haustür, in 4 s abklingend, GPS nach 1, 3 und 7 s: an jedem Punkt höchstens 3 s, nie „Ohne Abstand“.

**Y2 (klein) Ein GPS-Ausreißer lässt die Zahl doch springen** · `Track/Rival.swift:100-107`. Jeder gemessene Meter schiebt voll nach vorn, auch der Weg zum Ausreißer und zurück. Zurückgezogen wird höchstens um ein Viertel je Schritt. Der Satz oben in der Datei („die Zahl springt nie“) stimmt so nicht.
- **Ablauf:** Gleich gelaufen, ein einziger Ort liegt 20 m neben dem Weg: bis 11 s „vor“, größter Sprung 6 s, 26 s lang mehr als 5 s falsch. 30 m: 17 s, Sprung 9 s, 52 s lang. 55 m für 4 s: 32 s, Sprung 16 s, 2 Minuten lang. Danach und im Ziel wieder richtig.
- **Warum klein:** Früher blieb derselbe Fehler bis ins Ziel. Wandert das GPS langsam (3 bis 5 m Streuung), liegt der größte Fehler im Mittel bei 4 bis 6 s. Wie oft solche Ausreißer am iPhone vorkommen, ist offen; bei der Probefahrt mitzählen. Kommen sie häufig vor, ist der Punkt mittel.
- **Lösung (nachgerechnet):** Je Schritt höchstens den Weg zählen, den die Bestzeit hier in doppeltem Tempo geschafft hätte. 20 und 30 m: 2 bis 5 s statt 10 bis 17 s; 55 m: 2 bis 9 s statt 32 s. Gleich, versetzt und doppelt so schnell gelaufen: unverändert.
- **Test:** Ein Ort 30 m quer, alle drei Formen: Sprung unter 4 s, größter Fehler unter 5 s. `testGPSFehlerSpringtUnterwegsNicht` kennt nur langsames Wandern.

## Besonders geprüft
- **Runde andersherum:** gleich gelaufen 0 von Anfang bis Ziel, auch A nach B und Stiel mit Schleife. **Ziel, offene Strecke:** letzte Zahl gleich Auswertung. **Laufbahn, Acht, enge Serpentinen:** richtig.
- **Pause:** 30 bis 150 m ohne Aufzeichnung weitergegangen: Zahl läuft in kleinen Schritten zum richtigen Wert. Bei 300 m findet sie die Stelle nicht mehr und zählt nur noch den Weg (0 statt −90 s). Wie früher; die Auswertung sagt dann „kürzere Runde“, darum kein Mangel.
- **Umweg** von 30 bis 70 m hin und zurück bei laufender Uhr: Abstand danach richtig.
- **Bestzeit nur bei ganzer Runde:** `Library.swift` und `RouteFit.swift` unverändert, `Library.best` verlangt weiter `.whole`. 90 m in einer Pause ausgelassen oder 96 m später gestartet: „kürzer“, keine Bestzeit.
- **Kein Verlust:** `RunDraft.swift`, `RootView.swift` und `Library.swift` unverändert. Sicherung alle 10 s oder 50 m (über 2.000 Punkte alle 30 s), nach dem Beenden bis „Speichern“ oder „Verwerfen“, beim Öffnen und vor jedem neuen Start wird nachgefragt. Beim Fortsetzen baut `Recorder.swift:175-181` den Vergleich aus den gesicherten Orten neu auf; dafür gibt es keinen eigenen Test. Echter Absturz und leerer Akku nur am Gerät prüfbar.
- **Neues in Runde 11 und 12** (Ring antippen, Jahre, Abstand je Zeile, Monatsringe, „ohne Vergleich“): im Quelltext bis zur Wirkung verfolgt, Tests in `Runde12Tests` und `Runde13Tests`, kein Fehler gefunden. Alle früheren Knöpfe vorhanden.

## Tests
149 → 171, 22 neu, keiner entfernt, keiner abgeschwächt. Zwei alte Tests rechnen jetzt mit `Rival` statt mit der entfernten Funktion, Sollwerte gleich; eine Gegenprobe in `Runde11Tests.swift:117` prüft nur noch die Testdaten.
Lauf 52125711435 selbst gelesen: Prüfstand 71fc9d5d7, 171 Tests, 0 Fehler, „TEST SUCCEEDED“. App-Ordner gleich d63ea7afb bis auf `screenshots.txt`; außerdem weichen Bau- und Fotoskripte ab, nicht die App. `Packages` seit 226c16124 unverändert, Kern-Tests übersprungen. `check_strings.py`: Übersetzungen OK.

## Wartet auf Fotos (Lauf 52129890971)
- `5f-aufzeichnen-ohne-abstand`: Satz „Ohne Abstand“, Zeit und Runde ganz zu sehen, auch auf dem kleinen iPhone.
- `7g-ein-ring-gewaehlt`: gewählter Ring, Beschriftung und Zeile gehören zum selben Lauf.
- Fehlerhinweis beim Speichern oben, „km 6“ am Ring, Legende mit „ohne Vergleich“, Monatsringe, Name der Runde beim Blättern.

## Nur am Gerät
- Senkrecht blättern, wenn der Finger auf den Ringen von „Eine Runde“ beginnt (`Rings.swift:418`, gleiche Bauart wie die Zeichnung in der Auswertung; kein Test deckt es ab).
- Genauigkeit des ersten Orts und Häufigkeit von Ausreißern (Y1, Y2), Sperrbildschirm, 30 Minuten gesperrt.

# 28.12., Funktion nach Lauf 12
**Urteil: bestanden.** Y1 und Y2 sind behoben, bei Y1 bleibt ein kleiner Rest. Kein schwerer oder mittlerer Mangel, keine Funktion verloren. Zwei neue kleine Punkte (Z1, Z2), beide selten.
**Stand:** 5bd2596e3 gegen d63ea7afb, Pfade ab `Apps/Hausrunde/Sources/`. `Packages`, Widget und `project.yml` sind unverändert. Gerechnet mit dem echten Swift unter Linux, alter und neuer Stand mit denselben Fällen wie im letzten Bericht. GPS-Fehler sind nachgestellt, nichts am Gerät gesehen.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Y1 ungenauer erster Ort | bestanden, kleiner Rest | `Track/Rival.swift:116-137`; Zahlen unten |
| Y2 Ausreißer | bestanden | `Track/Rival.swift:105-107`; Zahlen unten |
| „Bestzeit“ am Ring | bestanden | `Views/RingMath.swift:385-401`, `Views/Rings.swift:278`; 7.620 eigene Zufallsbilder (vier Formen, drei Größen, 2, 6 und 30 Läufe): Wort immer da, Strich immer am grünen Ring, nie über „km 6“, nie außerhalb. Bei neuer Bestzeit nennt sie die Überschrift |
| Eigene Menüleiste | bestanden (Quelltext und Test) | `Views/PageTabs.swift`: vier Reiter, je mindestens 50 pt hoch, Name und „ausgewählt“ für VoiceOver, langes Drücken zeigt den Reiter groß. Wörter jetzt auch bei größter Schrift (10,5 bis 13 pt), acht Sprachen ab 320 pt im Test. Das Ende jeder Seite bleibt über der Leiste |
| Erster Tag | bestanden (Quelltext) | `Views/TodayView.swift:22,82,86,135`: „Deine erste Runde“, Erklärung, Startknopf und andere Sportarten da. Die Woche fehlt nur, solange es keine Einheit gibt |
| Verlauf | bestanden | `Views/HistoryView.swift:171-198`: Name ganz, Herkunft nur noch, wenn die Einheit nicht vom iPhone stammt |

## Nachgerechnet
- **Y1, Fälle aus dem Bericht:** erster Ort 25 oder 35 m vor oder hinter der Haustür, GPS sofort, nach 3 oder 7 s: Abstand 0 (vorher 6 bis 7 s), nie „Ohne Abstand“.
- **Y1, je 300 Läufe,** ab 5 s falsch: Genauigkeit 20 m 4 bis 5 % (vorher 10 bis 11 %), 30 m 11 % (vorher 18 bis 20 %). „Ohne Abstand“ bei GPS nach 7 s: 0, 7 und 17 % (vorher 3, 18 und 30 %). Besser als der eigene Lösungsvorschlag im letzten Bericht.
- **Y2:** ein Ort 20, 30 oder 40 m quer: höchstens 2,5 s falsch, Sprung 1,5 s (vorher bis 23 s, Sprung 12 s). 55 m für 4 s: 4,5 s (vorher 32 s). 35 m für 20 s auf offener Strecke: 7 s, 21 s lang (vorher 19 s, 84 s lang). Alle 60 s ein Ausreißer: höchstens 2,5 s.
- **Unverändert richtig:** versetzter Start, andersherum, Ampel und Berg in einem der beiden Läufe, kurzer Spurt in dreifachem Tempo, doppelt so schnell. Anhalten mit Auto-Pause: höchstens 4,6 s, wie vorher.
- **Langsames Wandern** des GPS ist wie vorher (Streuung 5 m: im Mittel größter Fehler 6 s). Das war nicht Teil von Y2.

## Neue Mängel
**Z1 (klein) Etwas vor der Haustür gestartet und rund 8 s gestanden: falsches Vorzeichen** · `Track/Rival.swift:128-135`. Die Rückrechnung nimmt an, dass man von der ersten Sekunde an lief.
- **Ablauf:** Rundweg, Start 18 m weiter vorn, 8 s stehen, dann gleich schnell. Angezeigt werden 3 s „vor“ bis kurz vor dem Ziel, richtig sind 8 s „hinter“ (vorher richtig). Ebenso 24 m und 12 s Stehen. Ende und Auswertung stimmen.
- **Wie oft:** selten, Weg und Stehzeit müssen zusammenpassen: Mit 0, 4 oder 20 s Stehen und beim Start an der Haustür stimmt alles.
- **Lösung (nicht gerechnet):** nur zurückrechnen, wenn in den ersten 8 s wirklich gelaufen wurde.
- **Test:** Start 12, 18 und 24 m weiter vorn, 0 bis 20 s Stehen: überall die Stehzeit, auf 3 s genau.

**Z2 (klein) Mehr als 2,5-mal so schnell wie die Bestzeit: Vorsprung viel zu klein** · `Track/Rival.swift:107`. Je Ort zählt höchstens das doppelte Tempo; der Vergleich verliert dann die Stelle.
- **Ablauf:** Bestzeit gegangen (12:00 je km, als Lauf gespeichert), heute 4:00 je km: im Ziel 23 statt 43 Minuten „vor“. Bei 2,4-fachem Tempo nur 6 s daneben.
- **Wie oft:** sehr selten und höchstens einmal je Runde, danach gilt die neue Bestzeit. „Vor“ stimmt, die Auswertung auch.
- **Lösung (nicht gerechnet):** Grenze am schnelleren von beiden messen, Bestzeit oder eigener Schnitt bisher.
- **Test:** `testDoppeltSoSchnellBleibtRichtig` auch mit drei- und vierfachem Tempo.

## Verlorene Funktionen
Keine. Der entfernte Startknopf der alten Leiste war auf allen vier Reitern ausgeblendet; gestartet wird wie bisher auf „Heute“ und in jeder Runde. Aus der Farberklärung sind „gleich“, „Bestzeit“ und „ohne Vergleich“ weg: „Bestzeit“ steht am Ring, „ohne Vergleich“ als Satz darunter (`Views/SummaryView.swift:334`) und weiter im Bild zum Teilen. „Gleich“ (dünn grau) wird nicht mehr erklärt.

## Tests
171 → 179, 8 neu (`Runde14Tests`), kein alter Test geändert oder entfernt. Lauf 52161242583 selbst gelesen: Prüfstand c246f56be, 179 Tests, 0 Fehler, „TEST SUCCEEDED“; die neuen Tests sind im Protokoll nicht einzeln genannt, die Zahl stimmt aber mit dem Quelltext überein. App-Ordner gleich 5bd2596e3 bis auf `screenshots.txt`; sonst weichen nur Bau- und Fotoskripte ab. `check_strings.py`: Übersetzungen OK. C617.1 vorhanden. Es verlässt nichts Neues das Gerät.

## Wartet auf Fotos (Lauf 52174304256, in der Warteschlange)
- Menüleiste auf kleinem iPhone, mit Home-Taste, bei größter Schrift und auf Polnisch.
- `6c`, `6h`, `17b`, `22b`: „Bestzeit“ am Ring lesbar, auch neben „km 6“.
- `14`, `14b`, `14c`: erster Tag, „Start“ in der Zeichnung.
- `8d`: lange Namen im Verlauf.

## Nur am Gerät
VoiceOver und langes Drücken auf der Menüleiste, wahre Genauigkeit des ersten Orts, Häufigkeit von Ausreißern.
