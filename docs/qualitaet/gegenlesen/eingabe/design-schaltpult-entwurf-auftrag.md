# Auftrag: Eigene Entwürfe für die TV-Fernbedienung „Schaltpult“ (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: TV-Fernbedienung fürs iPhone über das eigene WLAN (Samsung, LG, Roku, Google/Android TV,
Sony, Philips; kein Apple TV, kein Infrarot). Eigener Nutzen: Einrichtung per Foto vom Typenschild/Original-Fernbedienung (KI erkennt Marke, Modell,
Baujahr, zeigt die eine nötige Einstellung am Fernseher), Verbindungs-Prüfung im Klartext (4 Zeilen mit nächstem Schritt), Großtasten-Tafel mit Sperre
für Eltern/Gäste, Lautstärke-Rad am Rand. Ehrlich: Grundtasten gratis ohne Werbung, Einmalkauf statt Wochenabo. Soll-Konzept: design-schaltpult-soll.md.
Marktführer ist „Smart Fernbedienung Universal“ (und die typischen Universal-Remote-Apps): dunkler Vollbild-Hintergrund (Schwarz/Dunkelgrau), oben
Gerätename mit grünem Verbindungspunkt, darunter rundes Ein/Aus-Symbol rot, großes rundes Steuerkreuz (Kreis mit OK in der Mitte), links/rechts
senkrechte Pillen-Wippen für Lautstärke und Programm, Reihe runder Knöpfe (Home, Zurück, Stumm), Akzent Blau/Lila, alles in runden Knöpfen mit
leichtem Schatten; Menüleiste Fernbedienung · Touchpad · Apps · Spiegeln · Einstellungen; Bezahlseite als Vollbild mit Wochenabo vorausgewählt.
Davon gibt es keine Bilder, nur diese Beschreibung. Unsere Menüleiste unten: Pult · Tafel · Apps · Geräte · Ich. Alles bleibt auf dem iPhone.
Bildschirme: 1 Pult (Start: gewählter Fernseher + Verbindungszustand, Ein/Aus, Steuerkreuz + OK, Zurück/Home, Lautstärke, Programm, Stumm,
Zugang Ziffern/Quelle/Tastatur), 2 Tafel (Großtasten-Tafel mit 4–8 frei belegten Tasten, Sperre), 3 Geräte/Verbinden (gefundene Fernseher, IP von Hand,
„Typenschild fotografieren“), 4 Typenschild-Ergebnis (Marke, Modell, Baujahr mit Sicherheitsstufe, geht/geht nicht, Anleitung in Schritten),
5 Verbindungs-Prüfung (4 Klartext-Zeilen mit Status und nächstem Schritt), 6 Tastatur/Touchpad (Text an den Fernseher, Wischfläche),
7 Bezahlseite (ehrlich: gratis-Umfang, Einmalkauf 9,99 €, Jahr 4,99 €, kein Wochenabo).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten/Schattenknöpfe, keine
2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas,
keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen
bewusste Ungleichheit, ≥ 3 Schriftstufen, eigene Tasten-Symbole, Details mit Absicht (z. B. Bedienpult, Stellwerk, Röhrenradio-Skala, Studiotechnik),
echte Beispielinhalte („Wohnzimmer · LG OLED65C3 · 2023“, „Küche · Roku Express“; keine Hersteller-Logos). Daumen-Bedienung einhändig, große Treffflächen,
gut lesbar im dunklen Wohnzimmer, 8 Sprachen (lange Wörter). Nicht Schwarz + Blau/Lila wie der Marktführer. Schrift nicht Inter/Roboto/SF/Helvetica
als Hauptschrift. Bereits vergebene Stilwelten anderer Apps meiden (u. a. Signalorange + Anton, Rotlicht + Chakra Petch, LCD-Graugrün + Tomorrow,
Graphit + Teko, Eisengrau + Big Shoulders, Safrangelb + Alfa Slab One).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
