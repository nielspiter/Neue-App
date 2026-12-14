# Eigene Entwürfe für „Notenpult“ (Instrument lernen; Astra entwirft selbst, SOLL.md Nachtrag 18:35)

Du entwirfst unabhängig, ohne unsere Entwürfe zu kennen. Beigelegt: das Soll der App (`design-instrument-soll.md`) und je Bildschirm
ein Bild, wie der Marktführer Simply Piano es macht (`marktfuehrer-1..7.jpg`; Nachzeichnung, wird nie gebaut).
Die App ist ein Übe-Begleiter für die EIGENEN Noten, jedes Instrument: Notenblatt fotografieren → Auswertung (Titel, Tonart, Takt, Tempo,
schwere Stellen) → Übeplan in Abschnitten → Abschnitt üben mit Metronom und Tempo-Leiter → Übe-Tagebuch, Stimmgerät, Fahrplan bis zum Auftritt.
Bildschirme: 1 Pult (Startseite: heutiges Stück, nächster Abschnitt, Werkzeuge Metronom/Stimmgerät mit einem Tipp) · 2 Notenblatt-Auswertung
(erkannte Angaben + vorgeschlagene Abschnitte, „Übeplan übernehmen“) · 3 Üben (ein Abschnitt, Metronom läuft, Tempo-Leiter, „sauber“/„nochmal“) ·
4 Menüleiste (Pult · Stücke · Foto in der Mitte · Tagebuch · Profil; zeige sie auf der Seite „Stücke“) · 5 Tagebuch (Übe-Einheiten, Minuten,
Tempo, Lehrer-Notiz) · 6 Fortschritt (Stück / Woche, bis zum Auftritt) · 7 Profil (Instrument, Erinnerung, Sprache, Plus-Abo, Datenschutz).

## Regeln (alle bindend)
- Eigenständig: in mind. 4 von 6 sichtbaren Punkten anders als Simply Piano (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl)
  und je Bildschirm in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge,
  Aufteilung). Gleich bleiben dürfen nur: Reihenfolge der Schritte, Menüleiste unten, übliche Apple-Bedienelemente und Begriffe.
- Kein KI-Look: höchstens 1 dieser Muster: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im
  farbigen Kreis vor jeder Zeile; „Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole;
  nur Systemschrift; überall Titel + grauer Untertitel; gleiche Abstände überall; zentrierte Leer-Zustände; Creme mit Grün/Rost;
  jede Seite nach derselben Schablone. Pflicht: bewusste Ungleichheit (Wichtiges groß), 3 klar verschiedene Schriftstufen, eigene
  Symbole, zur Sache erfundene Fortschrittsanzeige, echte Inhalte (z. B. Clementi Sonatine op. 36 Nr. 1, C-Dur, 4/4, ♩=120; Bach „Air“;
  Chorsatz „Abendlied“), Ton des Musikunterrichts, Details mit Absicht.
- Lesbar: Text ≥ 15 px, Tippflächen ≥ 44 px, Kontrast ≥ 4,5:1. Alle 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL) müssen hineinpassen.
  Keine Kurse, keine Lieder-Bibliothek, keine Gemeinschaft, kein Konto (gibt es in der App nicht).
- Schriften, die andere Apps schon nutzen (nicht als Hauptschrift): Inter, Instrument Sans, Bricolage Grotesque, Atkinson Hyperlegible,
  Archivo, Young Serif, Schibsted Grotesk, IBM Plex Mono, Figtree, Anton.

## Lieferung
1. Ein eigener Grundstil: Name, Inspiration, Begründung, CSS-Variablen genau dieser Namen: --bg --fg --mute --ac --ac2 --card --line
   --radius --font --font-head --onac --lw (Schriften nur frei lizenzierte Google Fonts, Namen nennen).
2. Je Bildschirm 1–7 genau 2 eigene Varianten als statisches HTML: ein einziges `<div>` mit fester Größe 390×844 px, alle Stile inline
   oder in einem `<style>` innerhalb des div, Farben/Schriften/Ecken NUR über die CSS-Variablen (var(--bg) usw.), keine Bilder, kein
   Skript, Symbole als inline-SVG. Jede Variante in einem eigenen Codeblock, davor genau die Zeile `### Bildschirm <n> Variante <X|Y>: <Name>`
   und ein Satz, worin sie sich von Simply Piano unterscheidet.
3. Am Ende deine eigene Empfehlung je Bildschirm (X oder Y) in einer Tabelle.
