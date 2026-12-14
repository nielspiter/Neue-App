# Eigene Entwürfe für die Hausaufgaben-Hilfe (Arbeitsname Margino, bisher „Rotstift“; Astra entwirft selbst, SOLL.md Nachtrag 18:35)

Du entwirfst unabhängig, ohne unsere Entwürfe zu kennen. Beigelegt: das Soll der App (`design-hausaufgaben-soll.md`, mit Funktionsliste Gauth gegen uns –
bitte auch sagen, ob dort eine wichtige Funktion fehlt) und je Bildschirm ein Bild, wie der Marktführer Gauth es macht (`marktfuehrer-1..3-*.jpg`;
Nachzeichnung, wird nie gebaut).
Nutzer: ELTERN (auch Nachhilfe). Die App PRÜFT die fertige Arbeit des Kindes (bis 4 Seiten): Korrekturzeichen je Aufgabe (Haken, halber Haken, Kreuz),
Punkte, Notenvorschlag (DE 1–6, AT 1–5, Oberstufe 0–15), Erklärung „Für mich“ und „Fürs Kind“ (ohne Note), 3 Übungen, Nachbereitung, Mappe, Lernstand.
Bildschirme: 1 Start (Heute) · 2 Ergebnis (Korrektur einer Arbeit) · 3 Lernstand (typische Fehler, Verlauf der Noten, je Fach) · 4 Profil
(Gratis 3 Korrekturen, Abo, Sprache 8 + „wie iPhone“, Notenschlüssel/Land, Kündigen, Hilfe).
Markenidee (vorläufig): „die zweite Meinung am Heftrand“ – ruhig, genau, ermutigend. Du darfst eine eigene Bildwelt vorschlagen.

## Regeln (alle bindend)
- Eigenständig: in mind. 4 von 6 sichtbaren Punkten anders als Gauth (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl) und je Bildschirm
  in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge, Aufteilung). Gauth: Vollbild-Kamera
  als Start, Fächer-Karussell, schwarz/rot, Systemschrift, Lösung mit Schritten, Chatzeile. Kein Schwarz/Rot als Hauptwelt.
- Kein KI-Look: höchstens 1 dieser Muster: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im farbigen Kreis
  vor jeder Zeile; „Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole; nur Systemschrift; überall
  Titel + grauer Untertitel; gleiche Abstände überall; zentrierte Leer-Zustände; Creme mit Grün/Rost; jede Seite nach derselben Schablone.
  Pflicht: bewusste Ungleichheit, 3 Schriftstufen, eigene Symbole, zur Sache erfundene Diagramme, echte Inhalte (z. B. Brüche 5. Klasse, Diktat 3. Klasse).
- Lesbar: Text ≥ 15 px, Nebentext ≥ 12 px, Tippflächen ≥ 44 px; 8 Sprachen müssen passen. Keine Kindernamen, kein Konto, kein Experten-Chat.
- Vergebene Stile, die du NICHT nachahmen sollst: Linienheft mit roter Randlinie (Gelasio/Mukta/Kalam); Füller-Königsblau auf Hellblau (Lora/Lexend);
  Karopapier Graphit/Grün/Rot (Recursive); Nachttinte Dunkelblau (Merriweather/Outfit); Textmarker Gelb/Rosa (Syne/Albert Sans).

## Lieferung
1. Ein eigener Grundstil: Name, Inspiration, Begründung, CSS-Variablen genau dieser Namen: --bg --fg --mute --ac --ac2 --card --line
   --radius --font --font-head --font-num --on-ac (nur frei lizenzierte Google Fonts, Namen nennen).
2. Je Bildschirm 1–4 genau 2 eigene Varianten als statisches HTML: ein einziges `<div>` mit fester Größe 390×844 px, Stile inline oder in einem
   `<style>` innerhalb des div, Farben/Schriften/Ecken NUR über die CSS-Variablen, keine Bilder, kein Skript, Symbole als inline-SVG. Jede Variante in
   einem eigenen Codeblock, davor genau die Zeile `### Bildschirm <n> Variante <X|Y>: <Name>` und ein Satz, worin sie sich von Gauth unterscheidet.
3. Am Ende deine Empfehlung je Bildschirm (X oder Y) in einer Tabelle und fehlende Funktionen der Funktionsliste.
