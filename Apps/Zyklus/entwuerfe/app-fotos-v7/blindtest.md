# Blindtest Calendula, App-Fotos v7

Grundlage: nur die 8 Bilder in diesem Ordner, verglichen mit `docs/screenshots/` (Bauchgefuehl-3, Ketoblick-3, Leichtraum-3, Stilfaden-3, Rotstift-3) und dem Bild von Flo, Clue und Cal AI. Kein Quellcode und keine früheren Blindtests gelesen.

## Urteil

**(a) Leicht, modern, hochwertig: teilweise.**
- Leicht: ja. Viel Luft, wenige Farben (Rot, Blau, Grau), Karten ruhig, keine Bildflut. Das Eintragen (Bild 4) wirkt schnell.
- Modern: ja. Schwebende Menüleiste als Pille, großer Titel, Bogenanzeige, Dunkelmodus sauber.
- Hochwertig: noch nicht. Es fehlt ein eigenes Gestaltungsmerkmal: Systemschrift überall, Systemsymbole, kein Bild, keine eigene Illustration, keine eigene Typo für Zahlen. Der Name „Calendula“ (Ringelblume) kommt optisch nirgends vor: kein Orange/Gelb, keine Blüte, kein Wortbild. Die Bezahlseite ist die schwächste Seite (allgemeines Dokument-Symbol, untere Hälfte leer). Die Begrüßung hat einen Bogen ohne Beschriftung, der wie ein Platzhalter wirkt.

**(b) Menschlich oder KI-Standard: eher KI-Standard.**
Sichtbare Muster:
- Weiße Karte mit 16er-Rundung auf hellgrauem Grund, auf jedem Bildschirm gleich (Bild 3, 5, 6, 7).
- Begrüßung = Titel, grauer Untertitel, Karte mit drei Zeilen „Symbol + fetter Satz“, Hinweiszeile, breiter roter Knopf. Das ist die häufigste Schablone für Einführungsseiten.
- Bezahlseite = Symbol, Titel, Untertitel, zwei Tarif-Karten mit Kreis-Auswahl, Badge „Günstiger pro Monat“, roter Knopf, drei Textlinks. Nichts daran ist Calendula-eigen.
- Menüleiste (Pille links + runder Plus-Knopf rechts) ist baugleich mit Leichtraum-3-heute (dort lila). Rot als einzige Akzentfarbe wie Rotstift.
- Viele Mittelpunkte „·“ als Trenner in Sätzen (Bild 3, 5, 6, 7): typisches Generator-Muster.
Menschlich wirken: der Zyklusbogen mit schraffierter Vorausschau, der Satz „Spanne 23.–25. Dez.“ und die Zeitleiste unten im Kalender. Das sind gute, eigene Ideen, aber noch nicht zu Ende gestaltet.

**(c) Zu ähnlich: teilweise ja.**
- Flo: Bogen/Kreis mit großer Zykluszahl in der Mitte und „Periode in 6 Tagen“ ist genau das Flo-Startbild (Flo: Kreis mit „Periode in X Tagen“). Rot/Blau für Periode/fruchtbar ist ebenfalls Flo-Standard. Unterschied nur: Halbbogen statt Vollkreis.
- Clue: Kalender mit schraffierter vorausberechneter Periode und Legende ähnelt Clue; Clue hat aber eigene Farben und Formen, Calendula wirkt neutraler, nicht kopiert.
- Firmen-Apps: Menüleiste identisch mit Leichtraum (Pille + runder Knopf rechts), Rot-Akzent nah an Rotstift. Die übrigen Firmen-Apps (Bauchgefuehl, Ketoblick, Stilfaden) haben Farbverlauf-Hintergrund, Mittelknopf und teils Serifenschrift; Calendula ist davon klar unterscheidbar.
- Cal AI: nicht ähnlich (Cal AI = schwarz/weiß, Ringe pro Nährwert).

## Sichtbare Fehler und Widersprüche

Zahlen geprüft und stimmig:
- Zyklustag 24 am 18.12. → Beginn 25.11. (Kalender-Zeitleiste „25. Nov.“, Verlauf „25. Nov.“) ✓
- 25.11. + 29 Tage = 24.12. („ca. 24. Dez.“, „Periode in 6 Tagen“) ✓
- Verlauf: 4.7.+28 = 1.8., +29 = 30.8., +30 = 29.9., +28 = 27.10., +29 = 25.11. ✓; Mittel 28,8 → „Ø 29“, Spanne 28–30 ✓
- „5 Zyklen“ / „6 Perioden“ (Bild 7) passt zu 5 abgeschlossenen Zyklen + laufendem ✓
- Probezeit: 18.12. + 7 = 25.12. ✓
- Vorausgesagte Periode 24.–28.12. = 5 Tage = „Dauer Ø 5 Tage“ ✓

Fehler:
1. **Bild 6 Verlauf, laufender Zyklus:** Balken „läuft · 24“ endet bei etwa 21–22 von 29 Teilen, die senkrechte Marke steht bei ca. 272 px, bei allen anderen Zeilen bei ca. 290 px. Maßstab der ersten Zeile weicht ab.
2. **Bild 6 Verlauf:** Balken für 28 und 29 Tage sind kaum unterscheidbar (je ca. 1 %). Die Zahl rechts trägt alles, der Balken ist Dekoration.
3. **Bild 3 Heute (hell):** Unter der Menüleiste schimmert grauer Text durch (Zeile ca. y=800). Wirkt wie ein Darstellungsfehler. Im Dunkelmodus nicht sichtbar.
4. **Bild 5 Kalender:** Die Tageskarte „Freitag, 18. Dezember“ wird von der Menüleiste abgeschnitten, „25. Nov.“ und „ca. 24. Dez.“ sind nur halb lesbar.
5. **Bild 5 Kalender:** Die Legende zeigt „Periode (eingetragen)“, im sichtbaren Monat gibt es aber keine eingetragene Periode (nur 30.11. grau, ohne Markierung). Der 30. Nov. (Periodentag 6 oder schon danach?) ist uneindeutig.
6. **Bild 5 Kalender:** Fruchtbare Tage sind Flächen hinter den Zahlen, vorausberechnete Periode ist ein Strich unter den Zahlen. Zwei Formsprachen für dasselbe Thema „Zeitraum“. Der Strich in der Reihe 28.–3.1. ist nur unter dem 28. (sehr kurz), wirkt abgerissen.
7. **Bild 5 Kalender:** 3. Januar ist blau hinterlegt (nächste fruchtbare Phase?), 2. Januar nicht. Ohne Erklärung wirkt es wie ein Zufallsfeld.
8. **Bild 3/9 Heute:** Die Zahl 24 steht doppelt (Badge „Zyklustag 24“ oben rechts und groß im Bogen).
9. **Bild 3/9 Heute:** Der Heute-Punkt steht optisch bei ca. 75–78 % des Bogens, 24 von 29 sind 83 %.
10. **Bild 3/9 Heute:** „wie Eiweiß“ ohne Kontext (gemeint ist Zervixschleim). Für Laien unverständlich bis befremdlich.
11. **Bild 1 Begrüßung:** Das rechte Ende des Bogens ist ein leeres rotes Rechteck mit eckiger Kante, links rund gefüllt. Sieht wie ein Grafikfehler aus. Bogen hat keine Beschriftung, Erklärwert null.
12. **Bild 1 Begrüßung:** Großes Leerfeld zwischen Karte und Hinweis (ca. 100 px).
13. **Bild 7 Ich:** „Zyklus verfolgen“ bricht im Auswahlknopf auf zwei Zeilen um, der Nachbar „Kinderwunsch“ einzeilig: ungleiche Höhen. „Pille täglich“ wird von der Menüleiste verdeckt.
14. **Bild 7 Ich:** „2 Tage vor der Periode erinnern“ bricht um, Schalter sitzt dadurch nicht mittig zur ersten Zeile.
15. **Bild 8 Bezahlseite:** „7 Tage gratis testen“ (Karte) vs. „7 Tage kostenlos testen“ (Knopf): zwei Wörter für dasselbe. Der Satz „7 Tage gratis. Erste Abbuchung am 25. Dezember 2026 …“ steht zweimal (Kasten über dem Knopf und Kleingedrucktes).
16. **Bild 8 Bezahlseite:** Kein Monatspreis beim Jahrestarif (35,99 € / 12 = 3,00 € pro Monat) trotz Badge „Günstiger pro Monat“; die Ersparnis (57 % gegenüber 6,99 €) ist nicht sichtbar. Untere 30 % der Seite nur drei Links und Leerraum.
17. **Bild 4 Eintragen:** „Speichern“ ist grau-auf-weiß fast unsichtbar (Kontrast zu niedrig, auch wenn deaktiviert gewollt). Chip-Raster ohne Symbole, sehr textlastig; das Herzsymbol bei „Körper & Schmerzen“ (gebrochenes Herz) passt inhaltlich eher zu Stimmung.
18. **Bild 9 Dunkel:** Badge „Zyklustag 24“ Rot auf Dunkelbraun: Kontrast knapp. „Eisprung“-Beschriftung grau auf schwarz klein. Sonst sauber.

## Korrekturen je Bildschirm

**1 Begrüßung**
- Bogen beschriften (Periode / fruchtbar / heute) oder durch ein Calendula-eigenes Bild ersetzen (Blüte, deren Blätter die Zyklusphasen sind).
- Rechtes Bogenende wie links gestalten (abgerundet, schraffiert = „Vorausschau“).
- Leerraum schließen: Karte nach unten oder Hinweis direkt darunter.
- Wortbild „Calendula“ mit eigener Schrift statt Systemschrift fett.

**3 Heute (hell)**
- Badge „Zyklustag 24“ entfernen oder durch Phase ersetzen („Lutealphase“ / „vor der Periode“).
- Heute-Punkt exakt auf 24/29 setzen.
- Durchscheinenden Text unter der Menüleiste beheben (Inhalt mit Abstand nach unten oder Verlauf deckend).
- „wie Eiweiß“ → „Ausfluss: wie Eiweiß“ oder kurzes Etikett davor.
- Eine Zeile mit Nutzen für heute ergänzen (z. B. „Häufig bei dir ab Tag 25: Kopfschmerz“), sonst sagt die Seite nur ein Datum.

**4 Eintragen**
- „Speichern“ dunkler, auch deaktiviert lesbar (mind. 3:1).
- Kleine Symbole in den Chips der Blutung (Tropfen 1–3) für schnelleres Erfassen.
- Symbol bei „Körper & Schmerzen“ tauschen (z. B. Körperumriss/Blitz).

**5 Kalender**
- Untere Tageskarte über der Menüleiste enden lassen oder Raster kompakter (Zeilenhöhe 60 statt ca. 70 px).
- Zeiträume einheitlich darstellen (beides Fläche oder beides Band).
- Legende nur mit Einträgen, die im Monat vorkommen, oder 25.–29. Nov. sichtbar rot zeigen.
- Blau am 3. Jan. erklären oder erst ab vollständigem Zeitraum zeigen.

**6 Verlauf**
- Laufenden Zyklus im selben Maßstab zeichnen, Marke an gleicher Stelle.
- Balken-Achse bei 25 statt 0 beginnen, damit 28/29/30 sichtbar verschieden sind.
- „Beschwerden rund um die Periode“ nicht von der Menüleiste anschneiden lassen.

**7 Ich**
- Zielauswahl als Segmentschalter gleicher Breite und Höhe, einzeilig („Zyklus“ / „Kinderwunsch“).
- Untersten Eintrag mit Abstand über der Menüleiste enden lassen.

**8 Bezahlseite**
- Eigenes Bild statt Dokument-Symbol: Vorschau des Arzt-PDFs oder einer Muster-Grafik (das ist der gekaufte Nutzen).
- „3,00 € / Monat“ unter 35,99 € und „spart 57 %“ ins Badge.
- Ein Wort für Probezeit („gratis“ oder „kostenlos“), Abbuchungssatz nur einmal.
- Leerraum unten nutzen: 2–3 Zeilen „Was Premium zeigt“ mit Mini-Vorschau.

**9 Heute (dunkel)**
- Badge-Kontrast erhöhen (helleres Rot oder hellerer Grund).
- „Eisprung“-Beschriftung eine Stufe heller.

## Die 3 wirkungsvollsten Maßnahmen

1. **Eigene Bildsprache aus dem Namen ableiten.** Ringelblumen-Orange als Zweitfarbe neben Rot, Bogen bzw. Blüte als Markenzeichen auf Begrüßung, Heute und Bezahlseite, eine eigene Schrift für Titel und Zahlen. Das hebt die App aus der Karten-Schablone, trennt sie von Flo (Kreis + Rosa/Rot) und von Leichtraum/Rotstift (gleiche Menüleiste, gleiches Rot).
2. **Alle Überlagerungen durch die Menüleiste beseitigen und Maßstäbe korrigieren.** Durchscheinender Text (Bild 3), abgeschnittene Karten (Bild 5, 6, 7), falscher Balken „läuft · 24“ (Bild 6), Heute-Punkt nicht bei 24/29 (Bild 3/9). Diese Fehler fallen in jedem Test zuerst auf und kosten den Eindruck „hochwertig“.
3. **Bezahlseite mit sichtbarem Gegenwert neu bauen.** Vorschau des Arzt-Berichts bzw. einer Musterauswertung statt Symbol, Monatspreis und Ersparnis beim Jahrestarif, Doppeltexte streichen. Heute ist sie die Seite mit der meisten Schablone und dem wenigsten Inhalt.
