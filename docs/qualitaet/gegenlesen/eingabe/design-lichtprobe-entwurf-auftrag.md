# Eigene Entwürfe für „Lichtprobe“ (Foto-/Video-Befund und Reparatur auf dem Gerät; Astra entwirft selbst, SOLL.md Nachtrag 18:35)

Du entwirfst unabhängig, ohne unsere Entwürfe zu kennen. Beigelegt: das Soll (`design-lichtprobe-soll.md`) und je Bildschirm ein Bild,
wie der Marktführer CapCut es macht (`m-1..5.jpg`; Nachzeichnung, wird nie gebaut; für 3 und 4 der nächstverwandte CapCut-Bildschirm).
Bildschirme: 1 Startseite (letztes Foto geprüft oder Auswahl) · 2 Befund (was stimmt nicht: Horizont 2,4° schief, Person −1,3 Stufen zu dunkel,
Blaustich +600 K, Schärfe ok; Reparatur je Punkt oder alles) · 3 Korrektur mit Probestreifen (5 Stufen −1 … +1, eine wählen) ·
4 Serie (24 Urlaubsfotos „Rügen“ mit gleicher Richtung richten, 5 brauchen einen Blick) · 5 Bezahlseite (gratis 5 Befunde/Woche ohne Wasserzeichen;
Voll: Monat 3,99 €, Jahr 24,99 €, für immer 49,99 €).

## Regeln (alle bindend)
- Eigenständig: in mind. 4 von 6 sichtbaren Punkten anders als CapCut (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl) und je Bildschirm
  in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge, Aufteilung).
- Kein KI-Look: höchstens 1 dieser Muster: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im farbigen Kreis
  vor jeder Zeile; „Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole; nur Systemschrift; überall Titel +
  grauer Untertitel; gleiche Abstände überall; zentrierte Leer-Zustände; Creme mit Grün/Rost; jede Seite nach derselben Schablone. Pflicht: bewusste
  Ungleichheit, 3 klar verschiedene Schriftstufen, eigene Symbole, zur Sache erfundene Anzeigen, echte Inhalte, knapper Ton wie ein Fotolaborant.
- Lesetext ≥ 15 px, Tippflächen ≥ 44 px, alle 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL) müssen passen. Keine Vorlagen-Welt, kein Netzwerk, kein Konto.
- Vorhandene eigene Stile, die du NICHT nachahmen sollst: Laborgrau mit Cyan/Magenta/Gelb (Sometype Mono); Schwarz mit Bernstein-Randnummern (Overpass Mono);
  Aluminiumgrau mit rotem Zeiger (Michroma); Bläulich-Weiß mit Pappton-Rähmchen (Fragment Mono); Braunschwarz mit Sepia (Gloock).

## Lieferung
1. Ein eigener Grundstil: Name, Inspiration, Begründung, CSS-Variablen genau dieser Namen: --bg --fg --mute --ac --ac2 --ac3 --card --line --radius --font --font-head
   (nur frei lizenzierte Google Fonts, Namen nennen).
2. Je Bildschirm 1–5 genau 2 eigene Varianten als statisches HTML: ein einziges `<div>` 390×844 px, Stile inline oder in `<style>` im div, Farben/Schriften/Ecken
   NUR über die CSS-Variablen, keine Bilder (Fotos als einfache inline-SVG-Szene), kein Skript. Jede Variante in eigenem Codeblock, davor genau die Zeile
   `### Bildschirm <n> Variante <X|Y>: <Name>` und ein Satz, worin sie sich von CapCut unterscheidet.
3. Am Ende deine Empfehlung je Bildschirm (X oder Y) in einer Tabelle.
