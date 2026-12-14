# Auftrag: Eigene Entwürfe für „Kartenwert“ (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Sammelkarten (Pokémon, Magic, Yu-Gi-Oh, Sport) und Münzen fotografieren, Ausgabe bestimmen
(bei Unsicherheit „Welche Ausgabe ist es?“ mit Sprache, Set, Nummer; Münze: Vorder- und Rückseite), Wert als ehrliche Spanne mit Quelle und Abrufzeit
(KI-Schätzung, kein Händlerpreis; kein Preis, solange die Ausgabe offen ist), Urteil in drei Stufen (Wertvoll / Ein paar Euro / Kleinkram), Sammlung in
Ordnern (Karten zu neun je Seite, Münz-Ordner), Profil mit ehrlichem Abo (Monat/Jahr, kein Wochenabo, Kündigen in einem Tipper), 5 Gratis-Auswertungen.
Menü unten: Start · Sammlung · [Bestimmen, Kamera] · Wert · Profil. Zielgruppe: Sammler und Erben von Sammlungen in Deutschland, alle Altersgruppen.
Marktführer CoinSnap (Münzen) / Collectr (Karten): Bilder m-1 … m-7 (Graustufen-Nachzeichnung, nur Vergleich) in dieser Reihenfolge: 1 Start,
2 Kernablauf „Welche Ausgabe?“, 3 Menüleiste, 4 Sammlung, 5 Ergebnis mit Urteil und Wertspanne, 6 Profil mit Abo, 7 Gesamtbild (Ablauf in drei Schritten).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung) und ≥ 4 von 6 sichtbaren Punkten (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl); ≥ 2 eigene
Markenzeichen auf „Start“. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen
Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände,
kein Creme mit Grün/Rost/Petrol, nicht jede Seite nach derselben Schablone, keine Kurslinie wie ein Börsen-Depot; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Darstellungen passend zur Sache, echte Beispielinhalte (z. B. „Glurak · Basis-Set 4/102 · 1. Auflage · Deutsch“, „2 Euro 2002 F“,
„5 Mark 1951 J“), Details mit Absicht. Gut lesbar auch für Ältere; Tipp-Ziele ≥ 44 pt; 8 Sprachen (lange Wörter). Keine Schrift, die schon vergeben ist:
Bricolage Grotesque, Atkinson Hyperlegible, Syne, Figtree, Lexend, Lilita One, Zilla Slab, Libre Franklin, Instrument Sans, Instrument Serif, JetBrains Mono, Epilogue, Saira, Anton, Barlow, Literata, Fraunces, Onest, Archivo, Space Mono, DM Mono, IBM Plex, Manrope, Rubik, Hanken Grotesk, Work Sans, Public Sans, Karla, Chivo, Sora, Outfit, Unbounded, Space Grotesk, Young Serif, Gloock, Bodoni Moda, Red Hat, Sofia Sans, Source Sans/Serif, Courier Prime.  Encode Sans, Asap, Mona Sans, Martian Mono, Fira Sans, Libre Caslon, Golos, Rammetto One.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 5 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
