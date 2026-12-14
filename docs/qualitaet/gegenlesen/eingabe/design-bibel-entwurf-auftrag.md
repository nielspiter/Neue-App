# Eigene Entwürfe für „Bibel & Glaube“ (Astra entwirft selbst, SOLL.md Nachtrag 18:35)

Du entwirfst unabhängig, ohne unsere Entwürfe zu kennen. Beigelegt: das Soll der App (`design-bibel-soll.md`) und je Bildschirm
ein Bild, wie der Marktführer YouVersion es macht (`marktfuehrer-1..7.jpg`; Nachzeichnung, wird nie gebaut).
Bildschirme: 1 Startseite „Heute“ · 2 Lesen (Kapitel, ein Vers ausgewählt, Werkzeuge Farbe/Notiz/Lesezeichen/Kopieren/Teilen) ·
3 Stelle wählen (Buch + Kapitel) · 4 Menüleiste (5 Ziele Heute · Bibel · Pläne · Entdecken · Ich, zeige sie auf der Seite „Entdecken“) ·
5 Lesepläne (eigene Pläne, Rückstand, neue Pläne) · 6 Tag geschafft (Plan-Tag fertig, Serie) · 7 Profil „Ich“ (Markierungen, Notizen,
Lesezeichen, Gebete, Einstellungen).

## Regeln (alle bindend)
- Eigenständig: in mind. 4 von 6 sichtbaren Punkten anders als YouVersion (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl)
  und je Bildschirm in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge,
  Aufteilung). Gleich bleiben dürfen nur: Reihenfolge der Schritte, Menüleiste unten, übliche Apple-Bedienelemente und Begriffe.
- Kein KI-Look: höchstens 1 dieser Muster: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im
  farbigen Kreis vor jeder Zeile; „Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole;
  nur Systemschrift; überall Titel + grauer Untertitel; gleiche Abstände überall; zentrierte Leer-Zustände; Creme mit Grün/Rost;
  jede Seite nach derselben Schablone. Pflicht: bewusste Ungleichheit (Wichtiges groß), 3 klar verschiedene Schriftstufen, eigene
  Symbole, zur Sache erfundene Fortschrittsanzeige, echte Inhalte (Luther 1912, z. B. Jesaja 41,10; Johannes 3,16; Psalm 23),
  ruhiger, kirchennaher Ton ohne Frömmelei, Details mit Absicht.
- Zielgruppe oft über 50: Lesetext ≥ 17 px, Nebentext ≥ 13 px, Kontrast ≥ 7:1 für Text, Tippflächen ≥ 44 px. Alle 8 Sprachen (DE, EN,
  FR, ES, IT, PT, NL, PL) müssen hineinpassen. Keine Gemeinschafts-, Konto-, Video- oder KI-Funktionen (gibt es in der App nicht).
- Vorhandene andere Stile, die du NICHT nachahmen sollst: kühles Hellblau-Weiß mit Nachtindigo und Gold (Literata/Familjen Grotesk);
  Bleiglas Rubin/Smaragd auf Weinrot-Schwarz; Siegelrot auf Kohlebraun; Violett auf Papierweiß (Gesangbuch); Schwarz/Magenta auf Safrangelb.

## Lieferung
1. Ein eigener Grundstil: Name, Inspiration, Begründung, CSS-Variablen genau dieser Namen: --bg --fg --mute --ac --ac2 --card --line
   --radius --font --font-head --onac --lw (Schriften nur frei lizenzierte Google Fonts, Namen nennen).
2. Je Bildschirm 1–7 genau 2 eigene Varianten als statisches HTML: ein einziges `<div>` mit fester Größe 390×844 px, alle Stile inline
   oder in einem `<style>` innerhalb des div, Farben/Schriften/Ecken NUR über die CSS-Variablen (var(--bg) usw.), keine Bilder, kein
   Skript, Symbole als inline-SVG. Jede Variante in einem eigenen Codeblock, davor genau die Zeile `### Bildschirm <n> Variante <X|Y>: <Name>`
   und ein Satz, worin sie sich von YouVersion unterscheidet.
3. Am Ende deine eigene Empfehlung je Bildschirm (X oder Y) in einer Tabelle.
