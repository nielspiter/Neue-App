# Auftrag: Eigene Entwürfe für „Hausakte“ (Scanner & PDF; Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Scanner fürs iPhone für die wichtigen Papiere eines Haushalts (Deutschland zuerst):
Ausweis, Verträge, Policen, Zeugnisse, Garantien fotografieren → saubere PDF → automatisch in die passende Mappe (Ausweise, Wohnen, Versicherung,
Auto, Gesundheit, Arbeit, Garantien) → erkannte Ablaufdaten und Kündigungsfristen mit Erinnerung (immer mit Textstelle) → „Notfallmappe“ als ein PDF
für Angehörige. Alles bleibt auf dem iPhone, kein Konto, keine Wolke, kein Wasserzeichen. Soll-Konzept als Datei design-hausakte-soll.md.
Marktführer ist CamScanner (Startseite: Liste der zuletzt gescannten Dokumente mit Vorschaubild, darüber Suchfeld und eine Reihe Werkzeug-Symbole
(PDF-Werkzeuge, Bild zu Text, Ausweis, Signieren); großer runder Kamera-Knopf unten Mitte; Kamera mit Modus-Leiste (Dokument, Ausweis, Buch, Tafel);
Filterleiste nach der Aufnahme; Ordner-Raster; Werbung und Wasserzeichen in der Gratis-Fassung; Farben Weiß mit Türkis-/Grün-Akzent, runde Symbole).
Davon gibt es keine Bilder, nur diese Beschreibung. Unsere Menüleiste unten: Akte · Fristen · [Scannen] · Notfallmappe · Ich (klassische Leiste mit
Wörtern, beschrifteter Scannen-Knopf, kein runder schwebender Knopf).
Bildschirme: 1 Akte (Start: nächste Fristen, Mappen des Haushalts, zuletzt abgelegt, Suche), 2 Scannen (Kamera mit Seitenzähler, Hinweis „alles bleibt
auf dem iPhone“), 3 Ablegen (Vorschlag: Art, Mappe, Person, erkannte Frist mit Textstelle; bestätigen in einem Tipp), 4 Dokument (Seiten, erkannter
Text, Frist, Teilen, „Mit KI auslesen“ optional), 5 Fristen (alle Ablaufdaten/Kündigungsfristen zeitlich, Erinnerung), 6 Notfallmappe (Mappen wählen,
Inhaltsverzeichnis-Vorschau, als PDF teilen), 7 Ich (Personen im Haushalt, Face-ID-Sperre, Sprache, Sicherung iCloud später, Kauf, Datenschutz).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas,
keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen
bewusste Ungleichheit, ≥ 3 Schriftstufen, Darstellungen passend zur Sache (Ordnerrücken, Registerreiter, Aktenzeichen, Fristen-Zeitstrahl, Stempel),
echte Beispielinhalte (deutsch, erfundene Namen wie „Familie Berger“, „Hausrat Nordstern Versicherung“; keine echten Marken), Details mit Absicht.
Gut lesbar (auch für 60+), 8 Sprachen (lange Wörter). Kein Weiß-Türkis wie CamScanner. Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift.
Bereits vergebene Stilwelten anderer Apps meiden (u. a. Signalgelb+Schwarz, Stempelblau, Autobahnblau, Ultramarin mit Archivo, Pflaume mit Schibsted,
Messing auf Eisengrau, Etiketten-Pink).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
