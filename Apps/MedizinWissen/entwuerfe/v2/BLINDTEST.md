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
