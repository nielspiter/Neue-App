# Restitu – Design v2 nach Projektstandard (14.12.2026)

Grundlage: `koordination/DESIGN_STANDARD.md` (Vorrang), SOLL.md 14/16/17, `marke/NAME.md`, Inhalte und Abläufe aus `../auswahl.html` (Runde 2).
Ansicht: `auswahl-v2.html` (Grundstil anklicken färbt alle Bildschirme um). Erzeugen: `python3 gen_v2.py && node render-v2.js`.
Bilder: `bilder/1-fristen.png` … `bilder/7-ich.png` (Platz 1 im empfohlenen Grundstil), `bilder/grundstil-1..4.png` (Start je Grundstil), `bilder/logos.png`.

## Grundstile

| Nr. | Name | Akzent (Familie) + Tönung | Grund | Schrift | Radius | Schatten |
|---|---|---|---|---|---|---|
| 1 | **Rückweg** (Empfehlung) | #15171C Schwarz/Monochrom + #ECEEF2 | #F6F7F9, Karten #FFFFFF | SF Pro / SF Pro Rounded (Zahlen) | 22 | 0 4 16 rgba(0,0,0,.05) |
| 2 | Rücklicht | #F25C05 Orange + #FFEEE4 | #FFFFFF, Flächen #F6F7F9 | Inter | 18 | keiner (Flächen statt Schatten) |
| 3 | Orchidee | #B0369B Lila-Pink + #F7E8F3 | #FAFAFB, Karten #FFFFFF | Manrope | 24 | 0 6 20 rgba(17,17,26,.06) |
| 4 | Zitrus | #FFCC1A Gelb (sparsam, Knopf schwarz) + #FFF6CF | #FFFFFF, Flächen #F7F7F8 | Plus Jakarta Sans | 16 | keiner, feine Linie #ECEDF0 |

Belegte Akzente laut Stilregister (Zeilen „v2“/„Standard“/„23:25“): Limette (Satzbuch), Violett (Satzbuch-Vorschlag, Autolupe gesperrt), Koralle (Satzbuch-Vorschlag),
Minze/Petrol-Mint (PlanDuo, Autolupe), Himbeere und Kobalt und Lagune (PlanDuo-Vorschläge), Himmelblau (Murento), Petrol-Türkis (Fangbuch), Signalrot (Autolupe).
Restitu nimmt keine davon: Schwarz/Monochrom, Orange, Lila-Pink, Gelb sind frei.

**Empfehlung Grundstil 1 „Rückweg“.** Markenidee „Kontrolle zurück, ruhig, präzise; Beleg findet Weg zurück“: Schwarz auf kühlem Weiß wirkt wie ein sauber geführtes Konto, nicht wie
Werbung. Weil die Marke keine bunte Farbe beansprucht, bleiben Grün (zurückgeholt), Gelb (Frist naht) und Rot (abgelehnt) als Status eindeutig – bei Geld und Fristen wichtiger als
jede Markenfarbe. Das Eigene tragen die zwei Markenzeichen **Fristfaden** und **Rückhol-Bogen**. Am nächsten am Cal-AI-Bezug des Inhabers. Zweite Wahl: 2 „Rücklicht“ (Orange),
falls mehr Wiedererkennung im App-Store gewünscht (Nachteil: Weiß auf Orange nur ca. 3,3:1, Knopfschrift daher fett 16 pt).

### Automatische Standard-Prüfung (`python3 pruefung_standard.py`)

| Grundstil | Hintergrund | Akzent | Schrift | Ergebnis |
|---|---|---|---|---|
| 1 Rückweg | #F6F7F9 erlaubt | #15171C (H 223°, S 0.14, L 0.10) → Schwarz/Monochrom: erlaubt | keine Serifen | bestanden |
| 2 Rücklicht | #FFFFFF erlaubt | #F25C05 (H 22°, S 0.96, L 0.48) → Orange: erlaubt | keine Serifen | bestanden |
| 3 Orchidee | #FAFAFB erlaubt | #B0369B (H 310°, S 0.53, L 0.45) → Blau/Violett/Pink: erlaubt | keine Serifen | bestanden |
| 4 Zitrus | #FFFFFF erlaubt | #FFCC1A (H 47°, S 1.00, L 0.55) → Gelb: erlaubt | keine Serifen | bestanden |

Zusätzlich von Hand geprüft (alle 28 Varianten): kein Beige/Creme, keine Großbuchstaben-Etiketten (außer „LOGO“-Platzhalter in der Nachzeichnung V1), keine Stempel,
keine dicken Rahmen, keine Monospace-Schrift, keine Emoji, keine Verläufe; Grün/Gelb/Rot nur als Status. Blindtest (Unter-Agent + Astra, Abschnitt 4 b/c) steht noch aus.

## Aufbau-Punkte gegen den Marktführer (Settlemate, V1 je Bildschirm)

1 Startelement oben · 2 Listen-/Kartenform · 3 Betragsangabe · 4 Hauptknopf/Handlung · 5 Menü · 6 Diagramm/Markenzeichen.
Marktführer: Begrüßung + „bis zu … $“, Logo-Fallkarten mit Abzeichen, „bis zu“-Beträge, Knopf „Anspruch stellen“ nach draußen, 4 Reiter, Ring.
Restitu: 5 Reiter Fristen · Prüfen · Verfahren · Akten · Ich (Bezahlseite ohne Menü).

## Bewertung V2–V4 je Bildschirm

A Nutzen (25) · B Bedienung (20) · C Vertrauen (15) · D Machbarkeit SwiftUI (10) · E Eigenständigkeit inkl. Abstand Marktführer (20) · F Marke/passt zu Name (10)

| Bildschirm | Variante | anders in Punkt | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|---|---|
| 1 Fristen | **V2 Fristfaden** | 1–6 | 23 | 18 | 14 | 8 | 19 | 10 | **92** |
| | V3 Zwei-Wochen-Leiste | 1, 2, 3, 5 | 20 | 17 | 12 | 9 | 14 | 6 | 78 |
| | V4 Ein ruhiger Satz | 1, 2, 3, 6 | 18 | 16 | 13 | 10 | 16 | 7 | 80 |
| 2 Prüfen | **V2 Zwei Wege, Bescheid mit Rechenweg** | 1, 3, 4, 5, 6 | 24 | 18 | 15 | 9 | 16 | 8 | **90** |
| | V3 Rechen-Lineale | 1, 3, 4, 6 | 21 | 16 | 14 | 8 | 17 | 7 | 83 |
| | V4 Gelesen und was daraus folgt | 1, 2, 3, 4 | 21 | 17 | 15 | 9 | 14 | 6 | 82 |
| 3 Verfahren | **V2 Register nach Klage-Art** | 1–5 | 23 | 17 | 15 | 9 | 16 | 7 | **87** |
| | V3 Drei Fragen zuerst | 1, 2, 3, 4 | 19 | 18 | 13 | 9 | 16 | 6 | 81 |
| | V4 Mini-Fristfaden je Verfahren | 2, 3, 5, 6 | 20 | 15 | 14 | 8 | 17 | 9 | 83 |
| 4 Fall | **V2 Fristfaden über eigenem Anschreiben** | 1–6 | 24 | 18 | 15 | 9 | 18 | 10 | **94** |
| | V3 Amtsformular Feld für Feld | 1, 3, 4, 5 | 22 | 18 | 15 | 9 | 15 | 6 | 85 |
| | V4 Ein Schritt pro Seite | 1, 2, 3, 4 | 19 | 19 | 13 | 10 | 14 | 6 | 81 |
| 5 Akten | **V2 Rückhol-Bogen** | 1, 2, 3, 5, 6 | 23 | 18 | 14 | 8 | 19 | 10 | **92** |
| | V3 Treppe übers Jahr | 1, 2, 3, 6 | 20 | 16 | 13 | 8 | 16 | 7 | 80 |
| | V4 Säule je Akte | 2, 3, 6 | 20 | 17 | 13 | 9 | 13 | 6 | 78 |
| 6 Bezahlseite | **V2 Gratis zuerst, Probezeit als Fristfaden** | 1, 2, 3, 4, 6 | 22 | 18 | 15 | 9 | 17 | 9 | **90** |
| | V3 Zwei Spalten Gratis/Plus | 2, 3, 4 | 21 | 18 | 14 | 10 | 12 | 6 | 81 |
| | V4 Rechnung gegen Provision | 1, 3, 6 | 20 | 16 | 13 | 9 | 16 | 8 | 82 |
| 7 Ich | **V2 Auf diesem iPhone** | 1, 2, 4, 5 | 23 | 18 | 15 | 10 | 16 | 8 | **90** |
| | V3 Datenblatt als Tabelle | 1, 2, 4, 5 | 21 | 16 | 15 | 9 | 15 | 6 | 82 |
| | V4 Schalter mit einem Satz | 1, 2, 5 | 19 | 19 | 13 | 10 | 12 | 5 | 78 |

**Platz 1 je Bildschirm (alle V2):** 1 Fristfaden 92 · 2 Bescheid mit Rechenweg 90 · 3 Register nach Klage-Art 87 · 4 Fristfaden über Anschreiben 94 · 5 Rückhol-Bogen 92 ·
6 Gratis zuerst 90 · 7 Auf diesem iPhone 90. Begründung kurz: V2 trägt jeweils mindestens ein Markenzeichen (Fristfaden auf 1/4/6, Rückhol-Bogen auf 5), nennt Beträge
ehrlich (fester Betrag mit Bedingung oder Spanne, nie „bis zu“), führt zum eigenen Anschreiben bzw. zum kostenlosen Amt statt nach draußen, und passt auf 390 × 844 ohne Überlauf
(Prüfung in `render-v2.js`). Gute Teile aus V3/V4 zum Übernehmen: „Zeile antippen und ändern“ (2 V4), Mini-Fristfaden für Musterfeststellungen (3 V4), Feld-für-Feld-Kopieren
als zweiter Reiter für BfJ-Anmeldungen (4 V3).

Markenzeichen:
- **Fristfaden:** feine Linie mit Knoten Geschickt → Frist 1 → Frist 2 → Schlichtung, „heute“-Punkt; dieselbe Form für die 7 Probetage der Bezahlseite (ehrlich: Erinnerung, erste Zahlung).
  SwiftUI: `Canvas` oder `HStack` mit `Circle`/`Capsule`, keine Fremdbibliothek.
- **Rückhol-Bogen:** Anspruch als dünner Hinweg, Wende im Bogen, Rückweg kräftig = zurückgeholt, gepunktet = offen, rot = abgelehnt; Pfeil endet „bei Ihnen“. SwiftUI: `Path` mit `addArc`, `StrokeStyle(dash:)`.

## App-Symbol

| Datei | Idee | Bewertung |
|---|---|---|
| **`logo-restitu.svg`** (Empfehlung) | Astras Idee 3.1: Beleg mit Zackenrand geht in Rückführungspfeil über; #15171C auf Weiß, flach, auf 80 % verkleinert, damit der Zackenrand nicht in die iOS-Ecke läuft | trägt die Markenidee wörtlich, bei 60 px noch lesbar; auf Akzentfläche umkehrbar (Vorschau in `bilder/logos.png`) |
| `logo-alt-1.svg` | Rückhol-Bogen als Symbol: dünner Hinweg mit Startpunkt, Wende, kräftiger Rückpfeil; weiß auf #15171C | gleicht dem Diagramm in der App (Wiedererkennung), aber ohne Beleg weniger eigen |
| `logo-alt-2.svg` | Beleg mit Zackenrand, darin Kreis-Pfeil gegen den Uhrzeigersinn | klar, aber Kreis-Pfeil erinnert an „Neu laden“-Symbole – verwechselbar |

## Stilregister-Zeile (zum Eintragen auf `cznay1`)

| App | Stilname | Akzent | Hintergrund | Schrift | Formen | Hauptelement Start | Diagrammart | Inspiration | Status |
|---|---|---|---|---|---|---|---|---|---|
| Restitu (früher Mitklage; Sammelklagen & Fahrgastrechte) | Rückweg (v2, Standard 23:25) | #15171C Schwarz/Monochrom (Tönung #ECEEF2; Grün/Gelb/Rot nur Status) | #F6F7F9 / Karten #FFFFFF | SF Pro / SF Pro Rounded (Zahlen) | Radius 22, Schatten 0 4 16 rgba(0,0,0,.05), feine Linien #ECEDF0, Pillenknopf, Linien-Symbole 1,6 | nächste Frist groß mit Resttagen + Fristfaden | Rückhol-Bogen (Hinweg/Rückweg, voll = zurück, gepunktet = offen), Fristfaden | Beleg findet Weg zurück; Cal-AI-Leichtigkeit | v2 Empfehlung (Claude), Akzent reserviert, automatische Prüfung bestanden, Blindtest + Astra offen |
