# Auftrag: Eigene Entwürfe für das Fahrtenbuch „Wegbuch“ (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: digitales Fahrtenbuch fürs iPhone für Selbstständige und Dienstwagenfahrer in Deutschland
und Österreich (Soll-Konzept und Aufbau des Marktführers Driversnote unten als Datei design-wegbuch-soll.md; vom Marktführer gibt es keine Bilder,
nur die Beschreibung). Menüleiste unten: Eingang · Fahrten · ＋ · Bericht · Mehr. Alles bleibt auf dem iPhone, kein Konto.
Bildschirme: 1 Eingang (Start: offene Fahrten mit 7-Tage-Frist, Wisch geschäftlich/privat, „Alle bestätigen“), 2 Einordnen (eine Fahrt: Zweck,
Arbeitsweg, Pflichtangaben Reiseziel/Zweck/Geschäftspartner), 3 Plus-Menü (Fahrt von Hand · Kilometerstand · Fahrt starten/beenden),
4 Fahrten (Buch nach Monat, lückenlose Tachostände, Lücken und Korrekturen sichtbar), 5 Bericht (Zeitraum, Fahrzeug, Vorschau, PDF/CSV teilen,
Jahr geschäftlich/privat, Vergleich mit der 1-%-Regel), 6 Mehr (Fahrzeuge, Orte, Arbeitszeiten, Erinnerung, Sprache, Abo, Datenschutz),
7 Ersteinrichtung (erstes Fahrzeug mit Kennzeichen und Tachostand).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine
Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Diagramme passend zur Sache (Tacho, Kilometer, Frist), echte Beispielinhalte (deutsch: Orte, Kennzeichen, Kilometer, Zwecke),
Details mit Absicht. Gut lesbar im Auto und draußen; 8 Sprachen (lange Wörter). Kein Blau-Türkis-Weiß wie vermutlich Driversnote; nie „vom Finanzamt
anerkannt“ oder „GoBD-konform“ schreiben. Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
