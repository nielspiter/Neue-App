# Eigene Entwürfe für „Autolupe“ (Gebrauchtwagen-Besichtigung, Astra entwirft selbst, SOLL.md Nachtrag 18:35)

Du entwirfst unabhängig, ohne unsere Entwürfe zu kennen. Beigelegt: das Soll der App (`design-autolupe-soll.md`) und je Bildschirm
ein Bild, wie es der Marktführer carVertical macht (`design-autolupe/m-1..7.jpg`; Nachzeichnung im Aufbau, wird nie gebaut;
carVertical hat keinen Foto-Rundgang und keine Checklisten – m-2 zeigt einen Assistenten in seinem Stil, m-4 seine Leiste auf der Hilfe-Seite).
Bildschirme: 1 Garage/Start (aktuelles Auto, „Fahrgestellnummer prüfen“, gemerkte Autos) · 2 Rundgang-Foto-Station (Station 2 von 12
„Kotflügel vorn rechts“, Sucher, Hinweise, Überspringen, bis 4 Fotos) · 3 Prüfbericht (Urteil, Befunde mit Sicherheitsstufe und Begründung,
Verhandlungsspanne, Teilen als PDF) · 4 Menüleiste (Garage · Berichte · [Besichtigung starten] · Checklisten · Profil, klassische Leiste mit
beschriftetem Knopf über der Leiste; zeige sie auf der Seite „Checklisten“ mit der Probefahrt-Liste) · 5 Berichte/Vergleich (2–3 Autos
nebeneinander, Liste aller Berichte) · 6 Fahrgestellnummer-Ergebnis (offline entschlüsselte Felder, Abgleich mit dem Inserat) ·
7 Profil (ohne Konto: Abo, Sprache, Land, km/Meilen, Datenschutz, Daten sichern/löschen).

## Regeln (alle bindend)
- Eigenständig: in mind. 4 von 6 sichtbaren Punkten anders als carVertical (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl)
  und je Bildschirm in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge,
  Aufteilung). Gleich bleiben dürfen nur: Reihenfolge der Schritte, Menüleiste unten, übliche Apple-Bedienelemente und Begriffe.
- Pflicht-Markenzeichen auf dem Start: (1) Draufsicht-Schadenkarte des Autos mit den 12 Stationen und ihrem Befund, (2) Fahrgestellnummer-
  Streifen mit entschlüsselten Feldern. Beide in deiner eigenen Gestaltung.
- Kein KI-Look: höchstens 1 dieser Muster: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im
  farbigen Kreis vor jeder Zeile; „Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole;
  nur Systemschrift; überall Titel + grauer Untertitel; gleiche Abstände überall; zentrierte Leer-Zustände; Creme mit Grün/Rost/Petrol;
  jede Seite nach derselben Schablone. Pflicht: bewusste Ungleichheit (Befund groß, Nebensachen klein), 3 klar verschiedene Schriftstufen,
  eigene Symbole, zur Sache erfundene Auswertungen (z. B. Reifenprofil-Skala, Kilometer-Plausibilitätsstreifen), echte Inhalte aus dem
  Soll (VW Golf VII 1.4 TSI, 118.400 km, WVWZZZAUZGW123456, Verhandlungsspanne 400–700 €), sachlicher Ton eines Kfz-Meisters auf der
  Seite des Käufers. Ehrlich: Befunde sind Einschätzungen aus Fotos, kein Gutachten; Preise und Gratis-Umfang klar.
- Einsatz draußen bei Sonne und abends in Garagen; Käufer jeden Alters: Lesetext ≥ 15 px, Nebentext ≥ 12 px, Kontrast ≥ 4,5:1 (Text),
  Tippflächen ≥ 44 px. Alle 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL) müssen hineinpassen. Kein Konto, keine eingekaufte Historie,
  keine Gemeinschaftsfunktionen. Keine Marken, Logos oder Farben echter Firmen (auch keine Prüforganisationen).
- Vorhandene Stile, die du NICHT nachahmen sollst (unsere fünf Grundstile dieser App):
  1. Prüfbericht – fast weißes Formular #F5F6F7, Schwarz, Zinnober #D9381E nur für Befunde, Antonio / Bai Jamjuree / Fragment Mono, 2-px-Ecken, Tabellenlinien;
  2. Nachtgarage – Graphit #121417, Handlampen-Gelb #FFC83D, Allerta Stencil / Titillium Web;
  3. Plakette – Weiß mit Rosa #E8257A, Kanit (fett, kursiv), 14-px-Rundungen, 2,5-px-Konturen;
  4. Technikzeichnung – Weiß mit 12-px-Raster, Tusche-Dunkelblau #0B1B33, Magenta #D1007A, Jost (gesperrte Versalien), Haarlinien, 0 px;
  5. Kennzeichen – Weiß, Schilder mit schwarzem 2,5-px-Rand und 6-px-Ecken, Blau #0039A6 nur als Markierung, Tektur / Pathway Extreme.
  Ebenfalls belegt (andere Apps, nicht nachahmen): Autobahn-Wegweiser-Blau mit Sofia Sans; blassgrüner Fahrzeugschein mit Red Hat;
  Leitplanken-Grau/Orange mit League Gothic; Straßenatlas-Gelb mit Fjalla One; gelber Zollstock mit Saira.

## Lieferung
1. Ein eigener Grundstil: Name, Inspiration (aus der Autowelt, ohne Marken), Begründung, CSS-Variablen genau dieser Namen:
   --bg --fg --mute --ac --ac2 --card --line --radius --font --font-head --onac --lw (Schriften nur frei lizenzierte Google Fonts, Namen nennen;
   nicht system-ui/Inter/Helvetica als Grundschrift).
2. Je Bildschirm 1–7 genau 2 eigene Varianten als statisches HTML: ein einziges `<div>` mit fester Größe 390×844 px, alle Stile inline
   oder in einem `<style>` innerhalb des div, Farben/Schriften/Ecken NUR über die CSS-Variablen (var(--bg) usw.), keine Bilder, kein
   Skript, Symbole als inline-SVG, höchstens ca. 8 KB je Variante. Jede Variante in einem eigenen Codeblock, davor genau die Zeile
   `### Bildschirm <n> Variante <X|Y>: <Name>` und ein Satz, worin sie sich von carVertical unterscheidet.
3. Am Ende deine eigene Empfehlung je Bildschirm (X oder Y) in einer Tabelle.
