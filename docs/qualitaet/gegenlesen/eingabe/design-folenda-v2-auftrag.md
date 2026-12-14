# Auftrag: Eigene Entwürfe für „Folenda“ (Scanner & PDF, Konto 2) – Astra, Fassung 2 nach Projektstandard Design (ersetzt frage-design-hausakte-entwurf-1)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. Name: **Folenda** (Folio + Agenda). App: iPhone-Scanner für die wichtigen Papiere eines Haushalts
(Deutschland zuerst, 8 Sprachen): Ausweis, Verträge, Policen, Zeugnisse, Garantien fotografieren → saubere PDF → automatisch in die passende Mappe
(Ausweise, Wohnen, Versicherung, Auto, Gesundheit, Arbeit, Garantien) → erkannte Ablaufdaten und Kündigungsfristen mit Erinnerung (immer mit Textstelle)
→ „Notfallmappe“ als ein PDF für Angehörige. Alles bleibt auf dem iPhone, kein Konto, keine Wolke, kein Wasserzeichen. Soll-Konzept: design-hausakte-soll.md,
Bildschirm-Katalog aus 47 Videos: BILDSCHIRME.md.
Marktführer CamScanner: Liste zuletzt gescannter Dokumente mit Vorschaubild, Suchfeld, Reihe Werkzeug-Symbole, runder Kamera-Knopf unten Mitte, Ordner-Raster,
Werbung/Wasserzeichen, Weiß mit Türkis/Grün. Unsere Menüleiste: Akte · Fristen · [Scannen] · Notfallmappe · Ich (Wörter, beschrifteter Scannen-Knopf).
Bildschirme: 1 Akte (Start: nächste Fristen, Mappen, zuletzt abgelegt, Suche), 2 Scannen (Kamera, Seitenzähler, „bleibt auf dem iPhone“), 3 Ablegen (Vorschlag
Art, Mappe, Person, erkannte Frist mit Textstelle; ein Tipp bestätigt), 4 Dokument (Seiten, Text, Frist, Teilen), 5 Fristen (zeitlich, Erinnerung),
6 Notfallmappe (Mappen wählen, Inhaltsverzeichnis, als PDF teilen), 7 Ich (Personen, Face ID, Sprache, Kauf, Datenschutz).

PROJEKTSTANDARD DESIGN (Inhaber, bindend, ersetzt alle älteren Stilregeln):
- Grundlage wie Cal AI: Hintergrund #FFFFFF oder kühles Hellgrau #F6F7F9…#FAFAFB; Karten weiß auf Hellgrau, Radius 16–24, Schatten sehr leicht (0 4 16 rgba(0,0,0,.05))
  oder feine Linie #ECEDF0; Schrift SF Pro (im HTML: -apple-system, 'SF Pro Text', 'SF Pro Rounded' für Zahlen) oder Inter/Manrope/Plus Jakarta Sans; große Zahlen leicht,
  Titel semibold, Nebentext #6B7280; viel Weißraum, 8er-Raster, ein klarer Hauptknopf (schwarz oder Akzent, Pillenform); feine Linien-Symbole.
- Individualität: EINE Akzentfarbe (+ helle Tönung) und 1–2 Markenzeichen. Vorschlag Amethyst #9A3BD9 (Tönung #F5ECFD); frei wählbar nur, wenn nicht belegt
  (belegt: Mandarine, Himmelblau #0EA5E9, Violett #6A4BE0, Petrol #0E9AA7, Koralle, Orange, Signalrot, Kobalt #1F4FD8, Pink #C41E6E, Gelb, Limette, Schwarz/Graphit).
- Verboten: Beige/Creme/Papier/Erdtöne als Grund, Serifen-Titel, Versal-Etiketten über jedem Kasten, dicke dunkle Rahmen, dunkle Bänder, Stempel, Etiketten,
  Retro, klobige Knöpfe, Folien-Optik, KI-Standard (Verläufe, Glas, Funkeln, Emoji, Symbol im Farbkreis vor jeder Zeile, 2×2-Kacheln).
- Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als CamScanner; Fristrot nur für Fristen; echte deutsche Beispielinhalte (erfundene Namen); gut lesbar für 60+.

Liefere:
1. Drei eigene Grundstile nach dem Standard (je Name, Akzent, 1 Satz Idee, Markenzeichen) mit CSS-Variablen:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für deinen besten Grundstil je Bildschirm 2 Varianten (14) als statisches HTML: je Codeblock ```html … ``` mit Zeile davor
   „### <Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“; jeder Block EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>,
   Inline-Styles, Farben/Schriften/Ecken nur über var(--…), kein Script, keine externen Bilder, je Block ≤ ca. 6 KB.
3. Empfehlung je Bildschirm (a/b) nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %) und Blindtest-Antworten: leicht/modern wie Cal AI? menschlich oder KI?
