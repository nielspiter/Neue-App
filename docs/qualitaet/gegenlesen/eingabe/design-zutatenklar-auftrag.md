# Design-Prüfung „Zutatenklar“ (blind)

App: Zutatenliste einer Lebensmittelpackung fotografieren (1–4 Fotos, kein Barcode, auch Importware); die App sagt je
Ernährungsweise (halal, koscher, vegetarisch, vegan), ob das Produkt passt, nennt die betroffenen Zutaten mit Grund und hilft,
den Hersteller zu fragen. Keine Gesundheitsnote, kein religiöses Urteil. Einsatz: im Supermarkt, grelles Licht, eine Hand frei.
Zielgruppe: Muslime, Juden, Vegetarier/Veganer, Eltern; viele kaufen Importware. 8 Sprachen. Marktführer im Umfeld: Yuka
(Barcode-Scanner mit Note 0–100). Vorgeschlagener Grundstil „Zutatenverzeichnis“: Schwarz auf Weiß, Balkenlinien in drei
Stärken wie die Nährwerttabelle, Archivo Narrow (Titel, Großbuchstaben) und Libre Franklin (Text), Textmarker-Gelb nur für
angestrichene Zutaten, 0 px Ecken.

## Bilder
- `zutatenklar-1.jpg` … `zutatenklar-4.jpg`: je Bildschirm (1 Startseite, 2 Ergebnis, 3 Verlauf, 4 Profil) ganz links
  M = Nachzeichnung des Marktführers (wird nie gebaut, kann nicht Platz 1 werden), daneben vier eigene Varianten A–D
  in zufälliger Reihenfolge.
- `zutatenklar-grau-1.jpg`, `zutatenklar-grau-2.jpg`: Graustufen, je Bildschirm ein Paar X/Y; eines ist der Marktführer,
  das andere ein Entwurf (gemischt).
- `zutatenklar-stile.jpg`: fünf Grundstile (je Startseite + Ergebnis), von links Stil 1 bis 5.

## Aufgaben
1. Je Bildschirm 1–4 und je Variante A–D: Punkte 1–5 für
   A Hauptaufgabe schnell erledigt (25 %), B gut lesbar im echten Einsatz (20 %), C ehrlich/vertrauenswürdig (15 %),
   D vertrauter Ablauf wie beim Marktführer – Ablauf, nicht Aussehen (10 %), E eigenständig, keiner Konkurrenz und keinem
   KI-Standard ähnlich (20 %), F gut baubar und robust (8 Sprachen, große Schrift, kleine iPhones) (10 %). Gewichtete Summe (max 5).
2. Sperrregeln je Variante (wer durchfällt, kann nicht Platz 1 werden):
   - Abstand sichtbar: in mind. 4 von 6 Punkten anders als M (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl).
   - Abstand Aufbau: in mind. 3 von 6 Punkten anders als M (a Hauptelement, b Anordnung, c Diagrammart, d Lage/Form Hauptknöpfe,
     e Gruppierung/Menge, f Aufteilung der Bildschirme).
   - Kein KI-Look: verbotene Muster (gleich runde Karten mit weichem Schatten, 2×2-Kacheln mit Zahl + grauem Untertitel,
     Symbol im farbigen Kreis vor jeder Zeile, „Guten Morgen, …“-Kopf, Fortschrittsring als Hauptelement, Verläufe/Glas,
     Emoji, Funkel-/KI-Symbole, nur Systemschrift, überall Titel + grauer Untertitel, gleiche Abstände überall, zentrierte
     Leer-Zustände, Creme mit Grün/Rost, jede Seite nach derselben Schablone). Höchstens 1 Muster erlaubt.
3. Je Bildschirm: dein Platz 1 (A–D) mit 1–3 konkreten Verbesserungen.
4. Graustufen-Bilder: je Paar X/Y – welches ist der Marktführer, und würde ein normaler Nutzer den Entwurf für „dieselbe App“,
   „eine Kopie“ oder „eine klar andere App“ halten?
5. Grundstile 1–5: welcher passt am besten (Lesbarkeit im Laden, Vertrauen, Eigenständigkeit), welcher wirkt generisch?
6. Gesamturteil: „Wirkt die App wie mit KI-Standard gebaut (vibe-coded) oder wie von einer Design-Agentur gestaltet?“ mit Begründung,
   und die 2 stärksten eigenen Markenzeichen auf der Startseite (oder: fehlen).
Antwort als Markdown mit einer Tabelle je Bildschirm (Variante, A–F, Summe, Abstand sichtbar x/6, Aufbau x/6, KI-Muster, besteht ja/nein).
