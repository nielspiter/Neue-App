# Auftrag: Eigene Entwürfe für „Jagd-Karte“ (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Revierkarte für Jäger in Deutschland/Österreich auf Apple-Karten (keine Flurstücke).
Reviergrenze zeichnen, Einrichtungen setzen (Hochsitz, Kanzel, Kirrung …) mit guten Windrichtungen je Sitz, Wind von Hand oder aus Wetterdaten,
daraus „Welcher Sitz passt heute?“ (passt / knapp / heute nicht) und Geruchsrichtung (Witterung) auf der Karte; Büchsenlicht als Richtwert
(bürgerliche Dämmerung, auf dem Gerät berechnet), Sonne und Mond; Abschuss eintragen (Wildart, Geschlecht, Altersklasse → weidmännischer Name wie
„Rehbock, Jährling“, Gewicht aufgebrochen, Zeit, Ort/Sitz, Jagdart, Foto), Sichtungen; Strecke im Jagdjahr (1.4.–31.3.) mit Liste zum Teilen;
Profil mit Revieren, Sicherung als Datei, Sprache, ehrliches Abo (22,99 €/Jahr, 2,99 €/Monat, gratis 1 Revier/8 Einrichtungen). Alle Daten nur auf
dem iPhone. Menü unten: Karte · Strecke · [+] · Ansitz · Ich. Zielgruppe: Jäger 25–75 Jahre, draußen, Dämmerung, oft mit Handschuhen.
Marktführer Jagdgefährte: Bilder m-1 … m-6 (Graustufen-Nachzeichnung des Aufbaus, nur Vergleich) in dieser Reihenfolge: 1 Start Karte,
2 Abschuss eintragen, 3 Menüleiste mit geöffnetem Plus-Menü, 4 Strecke, 5 Ansitz heute (Wetter/Wind/Sitze), 6 Profil „Ich“.

Beispieldaten: Revier „Eichwald“ (412 ha), Sitze „Eichenkanzel“ (gut bei W, SW), „Buchenbock“ (S, SO), „Wiesenleiter“ (N, NO), Wind SW 2 Bft,
Büchsenlicht bis 16:59, Strecke 2026/27: Rehwild 7, Schwarzwild 5, Fuchs 2; „Überläufer, männl. · Eichenkanzel · 48 kg · 12.12.“.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung) und ≥ 4 von 6 sichtbaren Punkten (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl); ≥ 2 eigene
Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen
Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände,
kein Creme mit Grün/Rost, kein Tarnmuster/Camouflage, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit, ≥ 3 Schriftstufen,
Darstellungen passend zur Jagd (Wind, Witterung, Dämmerung, Jagdjahr), echte Beispielinhalte, Details mit Absicht. Tipp-Ziele ≥ 44 pt, besser 56 pt
(Handschuhe); 8 Sprachen (lange Wörter). Karte als Inline-SVG (Feld, Wald, Wasser, Grenze, Sitze). Keine Schrift, die schon vergeben ist:
Bricolage Grotesque, Atkinson Hyperlegible, Syne, Figtree, Lexend, Lilita One, Zilla Slab, Libre Franklin, Instrument Sans, Instrument Serif, JetBrains Mono,
Epilogue, Saira, Anton, Barlow, Literata, Fraunces, Onest, Archivo, Space Mono, DM Mono, IBM Plex, Manrope, Rubik, Hanken Grotesk, Work Sans, Public Sans,
Karla, Chivo, Sora, Outfit, Unbounded, Space Grotesk, Young Serif, Gloock, Bodoni Moda, Red Hat, Sofia Sans, Source Sans/Serif, Courier Prime, Encode Sans,
Asap, Mona Sans, Martian Mono, Fira Sans, Libre Caslon, Golos, Rammetto One, Chakra Petch, Share Tech Mono, Teko, Tomorrow, Rajdhani, Spline Sans Mono.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --fg --mute --ac --ac2 --card --line --radius --font --font-head --ok --warn --bad --map1 --map2 --map3
   (--ok/--warn/--bad = Sitz passt/knapp/heute nicht; --map1..3 = Feld, Wald, Wasser).
2. Für JEDEN der 6 Bildschirme 2 Varianten (also 12) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); Symbole als kleines Inline-SVG (stroke="currentColor");
   kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 5 KB. Menüleiste unten auf jedem Bildschirm außer im Abschuss-Formular.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
