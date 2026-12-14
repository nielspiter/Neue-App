# Eigene Entwürfe für der Depot-App (Name wird gerade gewählt) (Projekt Börse, Runde neu nach SOLL.md 22:55/23:00; Astra entwirft selbst)

Du entwirfst unabhängig, ohne unsere Entwürfe zu kennen. Beigelegt: das Soll der App (`design-boerse-soll.md`) und je Bildschirm
ein Bild, wie der Marktführer im Depot-Verfolgen (getquin-Aufbau) es macht (`m-1..7.jpg`; Nachzeichnung, wird nie gebaut).
Bildschirme: 1 Depot (Start: Gesamtwert mit Stand-Datum, Freibetrag-Uhr, Kosten im Jahr, Positionen) · 2 Erfassen (fotografierte
Wertpapierabrechnung, erkannte Zeilen prüfen und korrigieren, speichern) · 3 Menüleiste (Depot · Erfassen · Ausschüttungen · Wissen · Ich;
zeige sie auf der Seite „Wissen“) · 4 Position (z. B. Vanguard FTSE All-World: Einstand, Stück, Kosten, Ausschüttungen, „Was ist das?“) ·
5 Auswertung (Streuung nach Ländern/Branchen/Anbietern, Kosten-Röntgen, Klumpen als Feststellung) · 6 Ausschüttungen (Jahr, Monate,
Gutschriften, einbehaltene Steuer) · 7 Ich (Land DE/AT/CH, Freistellungsauftrag, Sprache, Export, Daten löschen, Abo).

## Regeln (alle bindend)
- Keine Anlageberatung: nirgends Kauf-/Verkaufsempfehlungen, Kursziele, „Tipps“. Nur eigene Daten und allgemeine Erklärungen. Kein laufender Kurs:
  jeder Wert zeigt sein Stand-Datum (z. B. „Stand: Depotauszug 30.11.2026“).
- Eigenständig: in mind. 4 von 6 sichtbaren Punkten anders als der Marktführer (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl)
  und je Bildschirm in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge,
  Aufteilung). Gleich bleiben dürfen nur: Reihenfolge der Schritte, Menüleiste unten, übliche Apple-Bedienelemente und Begriffe.
  Keine Linien-Charts mit Zeitraum-Chips, keine Donuts als Hauptelement.
- Kein KI-Look: höchstens 1 dieser Muster: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im
  farbigen Kreis vor jeder Zeile; „Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole;
  nur Systemschrift; überall Titel + grauer Untertitel; gleiche Abstände überall; zentrierte Leer-Zustände; Creme mit Grün/Rost;
  jede Seite nach derselben Schablone. Pflicht: bewusste Ungleichheit (Wichtiges groß), 3 klar verschiedene Schriftstufen, eigene
  Symbole, zur Sache erfundene Anzeigen (Freibetrag z. B. als Zählwerk, Kosten als Beleg), echte Inhalte (Vanguard FTSE All-World,
  iShares Core MSCI World, Allianz, Siemens; deutsches Zahlenformat), ruhiger, sachlicher Ton ohne Verkaufsdruck, Details mit Absicht.
- Zielgruppe Einsteiger und Ältere: Lesetext ≥ 17 px, Nebentext ≥ 13 px, Kontrast ≥ 7:1 für Text, Tippflächen ≥ 44 px. Alle 8 Sprachen
  (DE, EN, FR, ES, IT, PT, NL, PL) müssen hineinpassen. Keine Gemeinschafts-, Konto-, Handels- oder Chart-Funktionen.
- NEU, bindend (Inhaber 14.12. 22:55/23:00): LEICHT und MODERN, Vorbild-Anmutung Cal AI (hell, luftig, viel Weißraum, moderne Grotesk mit
  feinen bis mittleren Strichen, große leichte Zahlen, feine Linien oder dezente Schatten, sanft gerundet, wenige gezielte Akzente).
  Verboten: Beige/Creme/Sand/Papier/Papyrus-Hintergründe (z. B. #F4F0E6), Erdtöne als Hauptpalette, Buch-Serifen, Stempel/Etiketten/Retro,
  dunkle oder dicke Bänder, klobige Knöpfe, Folien-Optik mit großen einfarbigen Kästen. Hintergrund: reines Weiß, kühles Hellgrau oder sehr hell getönt.
  Die Ideen Beleg, Buchungszeile, Zählwerk dürfen bleiben, aber leicht und modern umgesetzt (keine Papier-Nachahmung).
- Andere Stile im Haus, die du NICHT nachahmen sollst: Ultramarin/Orange auf Weiß mit Mona Sans/Martian Mono (Kursblatt); Signalgelb/Schwarz
  (Zollstock); Indigo/Gold auf Hellblau-Weiß; Orange auf Hellgrau mit Anton.

## Lieferung
1. DREI klar verschiedene eigene Grundstile (je Name, Inspiration, Begründung): Name, Inspiration, Begründung, CSS-Variablen genau dieser Namen: --bg --fg --mute --ac --ac2 --card --line
   --radius --font --font-head --onac --lw (je Stil ein Satz Variablen) (Schriften nur frei lizenzierte Google Fonts, Namen nennen).
2. Je Bildschirm 1–7 genau 2 eigene Varianten (im Stil deiner Wahl unter den drei) als statisches HTML: ein einziges `<div>` mit fester Größe 390×844 px, alle Stile inline
   oder in einem `<style>` innerhalb des div, Farben/Schriften/Ecken NUR über die CSS-Variablen (var(--bg) usw.), keine Bilder, kein
   Skript, Symbole als inline-SVG. Jede Variante in einem eigenen Codeblock, davor genau die Zeile `### Bildschirm <n> Variante <X|Y>: <Name>`
   und ein Satz, worin sie sich vom Marktführer unterscheidet.
3. Am Ende deine Empfehlung: bester Grundstil und je Bildschirm X oder Y, in einer Tabelle.
