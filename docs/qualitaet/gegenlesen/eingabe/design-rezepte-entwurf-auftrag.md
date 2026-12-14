# Auftrag: Eigene Entwürfe für die Rezepte-App „Rezeptheft“ (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Rezepte sammeln, Woche planen, einkaufen, kochen (Soll als Datei design-rezepte-soll.md).
Marktführer ReciMe: Bilder m-1 … m-8 (Graustufen-Nachzeichnung, nur Vergleich) in dieser Reihenfolge: 1 Start, 2 Rezept speichern (Plus-Blatt),
3 Rezept prüfen nach dem Import, 4 Rezept-Ansicht, 5 Kochmodus, 6 Wochenplan, 7 Einkaufsliste, 8 Kochbücher.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung) und ≥ 4 von 6 sichtbaren Punkten (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl); ≥ 2 eigene
Markenzeichen auf „Start“. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen
Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände,
kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone, kein Food-Foto-Kachelraster wie der Marktführer; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Darstellungen passend zur Sache, echte Beispielinhalte (deutsch: echte Gerichte, Mengen, Wochentage), Details mit Absicht.
Gut lesbar in der Küche aus 60 cm Abstand; Tipp-Ziele ≥ 44 pt; 8 Sprachen (lange Wörter). Keine Schrift, die schon vergeben ist: Bricolage Grotesque,
Atkinson Hyperlegible, Syne, Figtree, Lexend, Lilita One, Zilla Slab, Libre Franklin, Instrument Sans, Instrument Serif, JetBrains Mono, Epilogue, Saira,
Anton, Barlow, Literata, Fraunces, Onest, Archivo, Space Mono, DM Mono, IBM Plex, Manrope, Rubik, Hanken Grotesk, Work Sans, Public Sans, Karla, Chivo,
Sora, Outfit, Unbounded, Space Grotesk, Young Serif, Gloock, Bodoni Moda, Red Hat, Sofia Sans, Source Sans/Serif, Courier Prime.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 8 Bildschirme 2 Varianten (also 16) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 5 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
