# Eigene Entwürfe für die App für getrennte Eltern (Name vorläufig „Tando“, Projekt eltern; Astra entwirft selbst, SOLL.md 18:35, LEITBILD_VERFAHREN Dauerregel 3)

Du entwirfst unabhängig, ohne unsere Entwürfe zu kennen. Beigelegt: das Soll der App (`design-eltern-soll.md`) und je Bildschirm ein Bild, wie der
Marktführer OurFamilyWizard es macht (`m-1..8.png`; Nachzeichnung, wird nie gebaut). Markenidee: „Zwei Zuhause, ein ruhiger Takt“ – die App ist der
Fahrplan der Kinder zwischen zwei Zuhause, sachlich, neutral, ohne Partei. Alles bleibt auf dem iPhone, kein Konto, kein Chat zwischen den Eltern.
Bildschirme: 1 Heute (bei wem sind Leo 8 und Mia 5 heute, nächste Übergabe Mi 16. Dez 16:30 Kita Sonnenblume, was mitgeben, 14 Tage Plan, offene Punkte,
Knopf „Foto: Brief oder Beleg“) · 2 Plan-Assistent Schritt 3/5 (Modell wählen: 7/7, 2-2-3, 2-2-5-5, jedes 2. Wochenende, Nestmodell, eigenes; Vorschau
Tage/%) · 3 Ausgaben + Saldo („Jana schuldet dir 43,15 €“; Winterjacke Leo 59,90 € 50/50, Kita Dezember 182,00 € Jana zahlt, Schwimmkurs Leo 26,40 € 50/50,
Brille Mia 120,00 € abgelehnt; Status offen/bezahlt/abgelehnt) · 4 Foto-Ergebnis Elternbrief (3 Termine erkannt: Elternabend Do 7. Jan 19:00 – Uhrzeit
unsicher; Schulfrei Fr 22. Jan; Ausflug Tierpark Di 2. Feb, 8 € mitgeben; abhaken/ändern, übernehmen) · 5 Kinder-Infos Mia (Ärztin, Erdnuss-Allergie,
Kita, Schuhe 28, Kleidung 110, Notfallkontakte) · 6 Bericht/Export (Zeitraum, Bereiche, Vorschau mit Prüfsumme, „Nur du entscheidest, wer ihn bekommt“,
PDF/.ics) · 7 Ich (Sprache: Wie das iPhone + DE EN FR ES IT PT NL PL, Face-ID-Sperre, Datensicherung, Bundesland, Abo, Daten löschen) · 8 Bezahlseite
(gratis: Plan, Heute, Kinder; Plus: Ausgaben + Saldo, Foto-KI, Ferien je Bundesland, PDF; 3,99 €/Monat oder 29,99 €/Jahr, 7 Tage gratis, „Jana braucht kein Abo“).

## Regeln (alle bindend)
- Eigenständig: in mind. 4 von 6 sichtbaren Punkten anders als der Marktführer (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl) und je
  Bildschirm in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge, Aufteilung). Nicht übernehmen:
  Dashboard-Kacheln, Monatskalender als Start, Postfach, runder Plus-Knopf.
- Kein KI-Look: höchstens 1 dieser Muster: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im farbigen Kreis vor
  jeder Zeile; „Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole; nur Systemschrift; überall Titel + grauer
  Untertitel; gleiche Abstände überall; zentrierte Leer-Zustände; Creme mit Grün/Rost; jede Seite nach derselben Schablone. Keine Herzen, Häuschen,
  Familien-Figuren, Regenbogen, Pastell. Pflicht: bewusste Ungleichheit, 3 klar verschiedene Schriftstufen, eigene Symbole, zur Sache erfundene Anzeigen,
  ruhiger, nie wertender Ton. Nie „gerichtsfest“ oder „Beweis“.
- Lesetext ≥ 16 px, Nebentext ≥ 13 px, Tippflächen ≥ 44 px; alle 8 Sprachen müssen hineinpassen. Menüleiste: Heute · Plan · Ausgaben · Kinder · Ich.
- Andere Stile im Haus, die du NICHT nachahmen sollst: Koralle/Kobalt mit Fahrkarten-Lochrand (Alata/Mukta); Messing auf Nachtblau (Tenor Sans);
  Orange/Violett-Magnete (Lilita One); Magenta/Senf geteilt (Rubik Mono One); Pflaume/Olive Briefbogen (Besley).

## Lieferung
1. Mindestens 3 eigene Grundstile (Designvorlagen): je Name, Inspiration, Begründung, CSS-Variablen genau dieser Namen: --bg --fg --mute --ac --ac2 --card
   --line --radius --font --font-head --font-num --onac --lw (--ac = Zuhause A „bei mir“, --ac2 = Zuhause B; nur frei lizenzierte Google Fonts, Namen nennen).
2. Je Bildschirm 1–8 genau 2 eigene Varianten als statisches HTML: ein einziges `<div class="s">` (390×844 px) mit eigenem `<style>` darin, Farben/Schriften/
   Ecken NUR über die CSS-Variablen, keine Bilder, kein Skript, Symbole als inline-SVG, je höchstens 8 KB. Jede Variante in einem eigenen Codeblock, davor
   genau die Zeile `### Bildschirm <n> Variante <X|Y>: <Name>` und ein Satz, worin sie sich vom Marktführer unterscheidet.
3. Am Ende deine Empfehlung je Bildschirm (X oder Y) und welcher deiner Grundstile Platz 1 ist, in einer Tabelle.
