# Auftrag: Eigene Entwürfe für „NotaVolta“ (Instrument lernen; Astra, unabhängig; SOLL.md Nachträge 18:35, 22:55, 23:00) – Fassung 2, leicht und modern

Ersetzt frage-design-instrument-entwurf-1 (alter, schwerer Stil). NEU (Inhaber 14.12. 22:55/23:00, bindend und vorrangig): Der Grundstil muss **leicht und modern**
wirken wie eine aktuelle Spitzen-App (Stil-Vorbild Cal AI, nicht kopieren): hell und luftig, viel Weißraum, reines Weiß oder kühles Hellgrau als Hintergrund,
moderne Grotesk mit feinen bis mittleren Strichstärken, große leichte Zahlen, feine Linien (1 px) oder dezente Schatten statt dicker Rahmen, sanft gerundete
Flächen (12–24 px), wenige gezielte Farbakzente, klare Hierarchie. VERBOTEN: schwer, dunkle oder dicke Balken/Bänder, harte Kanten und schwere Rahmen als
Grundmotiv, Retro/Papier/Stempel/Etiketten/Notenstich-Optik, klobige Knöpfe, Folien-Optik mit großen einfarbigen Kästen, viele kräftige Farben;
**kein Beige/Creme/Sand/Papyrus/warmes Off-White** und keine Buch-Serifen (auch nicht als Variante). Dunkel nur als echter Dunkelmodus.

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: NotaVolta fürs iPhone – Übe-Begleiter für die EIGENEN Noten, jedes Instrument. Soll als Datei
design-instrument-soll.md. Ablauf: Notenblatt fotografieren → Auswertung (Titel, Tonart, Takt, Tempo, Takte; Abschnitte als Rahmen direkt auf dem eigenen
Notenfoto, gestrichelt = schwere Stelle; „Übeplan übernehmen“) → Abschnitt üben mit Metronom (Countdown, große Tempo-Ziffer, Foto-Ausschnitt des
Abschnitts, große Knöpfe „Sauber“/„Nochmal“, Protokoll der Durchgänge; Tempo-Treppe: nach 2 sauberen Durchgängen +4 bis zum Zieltempo) → Übe-Tagebuch →
Fahrplan bis zum Auftritt. Stimmgerät und Metronom mit einem Tipp. Kein Konto, keine Kurse, keine Lieder-Bibliothek. Alles bleibt auf dem iPhone.
Zwei Markenzeichen (Pflicht auf dem Start): Takt-Streifen (Stück als Leiste aus Abschnitten sauber/wackelig/offen) und Tempo-Treppe – Form frei, aber leicht.

Marktführer ist Simply Piano. Bilder marktfuehrer-1 … 7 sind Nachzeichnungen seines Aufbaus je Bildschirm (Kurs-Karte, Lernpfad mit Sternen, Lieder,
bunte Karten). Bildschirme (je 2 Varianten a und b im Favoriten-Stil):
1 Pult (Start: heutiges Stück, nächster Abschnitt, Takt-Streifen, Tempo-Treppe, Metronom/Stimmgerät, Menüleiste Pult · Stücke · Foto · Tagebuch · Profil),
2 Notenblatt-Auswertung, 3 Üben, 4 Stücke mit Menüleiste, 5 Tagebuch, 6 Fortschritt bis zum Auftritt, 7 Profil (Instrument, Erinnerung, Sprache: wie das
iPhone + DE EN FR ES IT PT NL PL, NotaVolta Plus ehrlich, Datenschutz).
Echte Inhalte: Clementi Sonatine op. 36 Nr. 1, C-Dur, 4/4, ♩ = 120, 38 Takte, Abschnitte T. 1–8 / 9–16 / 17–24 / 25–32 / 33–38, heute T. 9–16 bei ♩ 76;
Bach „Air“ (Cello); Vorspiel Musikschule 24. Jänner (noch 41 Tage); Lehrer-Notiz „Linke Hand in T. 12 leiser“.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (a Hauptelement, b Anordnung, c Diagrammart, d Lage/Form der Hauptknöpfe,
e Gruppierung/Menge, f Aufteilung). Kein KI-Look: keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile,
keine Begrüßung, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, nicht jede Seite nach derselben Schablone;
stattdessen bewusste Ungleichheit, ≥ 3 Schriftstufen, Diagramme passend zur Sache. Text ≥ 15 px, Tippflächen ≥ 44 px, 8 Sprachen (lange Wörter).
Schrift nicht Inter/Roboto/SF/Helvetica/Instrument Sans/Bricolage/Archivo/Schibsted/Figtree als Hauptschrift; wir nutzen schon Mona Sans, Readex Pro, Epilogue.
Farben, die wir schon haben (meiden): Tomatenrot #FF5B3A, Blau #2E6BFF + Mint, Violett #6D5BFF + Rosa.

Liefere:
1. DREI eigene, klar verschiedene leichte Grundstile (je: Name, Inspiration (1 Satz), Schrift (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --fg --mute --ac --ac2 --warn --on-ac --card --line --hair --radius --stroke --shadow --font --font-head --font-mono)
   als JSON-Codeblock ```json [ {"name":…, "inspiration":…, "fonts":"<Google-Fonts-Familienname>", "vars":{…}} ] ```.
   --stroke höchstens 1.5px, --line nicht Schwarz, --bg Weiß/kühles Hellgrau (kein warmer Ton). Nenne Deinen Favoriten.
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
   mit Inline-Styles (oder <style> im div mit eigenem Präfix je Block); Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…));
   kein Script, keine Bilder von außen, keine Logos; Notenfoto als inline-SVG angedeutet; je Block höchstens ca. 7 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A Hauptaufgabe schnell 25 %, B lesbar 20 %, C ehrlich 15 %, D vertrauter Ablauf 10 %,
   E eigenständig + leicht/modern 20 %, F baubar, 8 Sprachen, große Schrift 10 %).
Antworte auf Deutsch.
