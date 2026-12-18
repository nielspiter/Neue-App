# Blindtest Design v2 (DESIGN_STANDARD §4) – 15.12.2026, Teil 4

Nachbau Start · Fallfrage · Ergebnis als HTML (nachbau*.html, v21.html; render.js), geprüft von zwei Claude-Unter-Agenten ohne Vorwissen.

## Befund vorab
Akzent **Himmelblau #1A8FE3 ist seit 14.12. 23:07 Wien für Murento (Wandklar) reserviert** (#0EA5E9, gleiche Formensprache). Doppelungen sind verboten
(DESIGN_STANDARD §2) → Akzent musste wechseln.

## Runde 1 (variante-a/b/c.png: gleiches Layout, A Himmelblau, B Klee-Grün #12A150, C Orchidee #C2309F)
- (a) leicht/modern: ja (mit Abstrichen) · (b) alle drei **KI-Standard** (Platzhalter-Symbole, FAB, Tailwind-Hinweiskasten, rote Linkskante, Streifen ohne Aussage, Ankreuzkästchen vor Stapeln)
- (c) A ja (Murento), B eher nein, C ja (Pakuno/Fonotinta) · Rang: **B > A > C**

## Runde 2 (v21.png = B mit Umbauten aus Runde 1)
Umbauten: Lernpuls (Herzschlag-Linie der letzten 7 Tage bis zur Prüfungsfahne) statt Strichleiste und Stapel-Kante; große Zahl in Schwarz; Skripte mit Fach-Kürzel statt Kästchen;
Fallfrage: Befund-Feld, Antworten als Flächen mit Buchstaben-Kreis; Quelle mit Textmarker-Hinterlegung; „Bitte prüfen“ als kleines Zeichen statt roter Kante; echte Linien-Symbole.
- X (= Runde-1-B): (a) nein, (b) KI-Standard, (d) erinnert an AMBOSS-Kreuzansicht
- **Y (v2.1): (a) ja, (b) eher menschlich, (c) nein (Grün nah an Rondaro-Mint #00A88E, aber anderer Ton), (d) nein** → **bestanden, Platz 1 Claude**
- Restmängel: Grün nicht zu nah am „Lern-App-Grün“ führen; Kamera-Knopf verdeckt Liste (Kern-Menüleiste); Fallfrage braucht klare nächste Handlung (in der App vorhanden: Weiter/Nochmal).

## Eingebaut (15.12.)
Palette.swift (Klee #12A150, dunkel #34D27A, Schrift-Grün #0B7F3E), AccentColor, App-Symbol marke/logo/tintatempo-klee.svg, StartView (LearnPulse), LearnView (LetterDot,
Befund-Feld, Quelle), ResultView (Prüfen-Zeichen), keine Versal-Etiketten mehr (learn.card/learn.question). Befund-Chips aus Einzelwerten: später (Proxy-Schema).
Astra-Gegenprüfung: frage-design-medizinwissen-leicht-1 (noch offen) – Ergebnis wird mit v2.1 abgestimmt (bis 3 Runden).

## Runde 3 (18.12.2026, Konto 1, Claude-Unter-Agent statt Astra – Astra ohne Guthaben, ENTSCHEIDUNGSWEG Nr. 7)
Geprüft blind: X = v21.png, Y = v22.png (mit Astra-Elementen), Z = Astra „Fundspur“ (tintatempo-fundspur-full.png).
- Y: (a) eher nein (zu viel Grün: zwei große grüne Knöpfe + schwebender Knopf; Klammern und rote Punkte unruhig), (b) eher KI-Standard; Fehlerspur „guter eigener Einfall“ – 6/10
- X: (a) eher ja (Weißraum, schwarzer Hauptknopf, große dünne Zahlen), (b) eher Studio (Lernpuls als eigene Note) – 7,5/10
- Z: (a) eher ja, dichter; viele Textlinks zerstreuen; Kamera-Knopf in der Menüleiste gut – 7/10
- **Rang X > Z > Y.** Folge: Aufbau und Funktionen bleiben (Astra-Elemente Fundklammer, Umschalter, Gezielt üben, Fehlerspur), aber im Aussehen von X:
  1. Hauptknöpfe in Tinte (Schwarz / dunkel: Weiß) – `InkButtonStyle` in Palette.swift; Grün nur für Richtig, Fortschritt, Lernpuls.
  2. „Gezielt üben“ als schmaler Textlink mit Pfeil statt zweitem großen Knopf (Fehlerspur bleibt).
  3. Antworten weiß mit feiner grauer Linie, Abstand 10 pt.
  4. Abschnittsabstand Start 28 pt, Karten ohne Schatten auf hellgrauem Grund.
  5. Foto-Knopf bleibt in der Mitte der Menüleiste (Kern `.dock`), kein schwebender Knopf (in der App schon so; nur der HTML-Nachbau hatte ihn).
