# Eigene Entwürfe für „Pflanzen bestimmen“ (Arbeitsname Blattkunde; Astra entwirft selbst, SOLL.md Nachtrag 18:35)

Du entwirfst unabhängig, ohne unsere Entwürfe zu kennen. Beigelegt: das Soll der App (`design-pflanzen-soll.md`) und je Bildschirm ein Bild,
wie der Marktführer PictureThis es macht (`marktfuehrer-1..6-*.jpg`; Nachzeichnung, wird nie gebaut).
Bildschirme: 1 Start · 2 Aufnahme (bis 4 Fotos: Blatt, Blüte, ganze Pflanze, Rinde/Frucht) · 3 Ergebnis (Name DE + botanisch, Sicherheit in Stufen,
woran erkannt, womit verwechselbar, Gift für Kinder/Katze/Hund, Pflege kurz) · 4 Pflanzen-Doktor (2–3 mögliche Ursachen, ein nächster Schritt,
Nachkontrolle) · 5 Garten (eigene Pflanzen, Gießplan, Herbar = gesammelte Bestimmungen) · 6 Profil (Gratis-Kontingent, Preis, Sprache 8 + „wie iPhone“, Kündigen, Hilfe).

## Regeln (alle bindend)
- Eigenständig: in mind. 4 von 6 sichtbaren Punkten anders als PictureThis (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl)
  und je Bildschirm in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge, Aufteilung).
  Gleich bleiben dürfen nur: Reihenfolge der Schritte, Menüleiste unten, übliche Apple-Bedienelemente und Begriffe. Kein Grün/Weiß als Hauptwelt.
- Kein KI-Look: höchstens 1 dieser Muster: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im
  farbigen Kreis vor jeder Zeile; „Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole;
  nur Systemschrift; überall Titel + grauer Untertitel; gleiche Abstände überall; zentrierte Leer-Zustände; Creme mit Grün/Rost;
  jede Seite nach derselben Schablone. Pflicht: bewusste Ungleichheit (Wichtiges groß), 3 klar verschiedene Schriftstufen, eigene
  Symbole, zur Sache erfundene Diagramme, echte Inhalte (z. B. Fensterblatt Monstera deliciosa, Spitz-Ahorn, Basilikum), Details mit Absicht.
- Lesbar: Text ≥ 15 px, Nebentext ≥ 12 px, Tippflächen ≥ 44 px; alle 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL) müssen hineinpassen.
  Keine Pilz-Bestimmung, keine Essbarkeits- oder Heilaussagen, kein Experten-Chat, kein Konto.
- Bereits vergebene Stile, die du NICHT nachahmen sollst: Herbarbogen in Bogengrau mit Violett (Petrona/Geologica); Cyanotypie Weiß auf
  Preußischblau; Pflanzenlampe Magenta auf Schwarz; Samentüte Gelb/Tomatenrot (Shrikhand); Bestimmungsschlüssel Schwarz/Weiß/Orange.

## Lieferung
1. Ein eigener Grundstil: Name, Inspiration, Begründung, CSS-Variablen genau dieser Namen: --bg --fg --mute --ac --ac2 --card --line
   --radius --font --font-head --font-num --on-ac (Schriften nur frei lizenzierte Google Fonts, Namen nennen).
2. Je Bildschirm 1–6 genau 2 eigene Varianten als statisches HTML: ein einziges `<div>` mit fester Größe 390×844 px, alle Stile inline
   oder in einem `<style>` innerhalb des div, Farben/Schriften/Ecken NUR über die CSS-Variablen (var(--bg) usw.), keine Bilder, kein
   Skript, Symbole und Pflanzen als inline-SVG. Jede Variante in einem eigenen Codeblock, davor genau die Zeile
   `### Bildschirm <n> Variante <X|Y>: <Name>` und ein Satz, worin sie sich von PictureThis unterscheidet.
3. Am Ende deine eigene Empfehlung je Bildschirm (X oder Y) in einer Tabelle.
