# Auftrag: Eigene Entwürfe für „Zeilenweise“ (Übersetzer für alte Handschrift) (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: iPhone-App, die alte Handschrift (Kurrent, Sütterlin, Kirchenbuch-Latein, Feldpost,
Rezepthefte) per Foto Zeile für Zeile liest: Original-Abschrift, heutige Schreibweise, Übersetzung in die eigene Sprache; unsichere Wörter markiert
mit Lesarten; Namen und Daten (Geburt, Taufe, Hochzeit, Tod) herausgezogen; Wörterbuch alter Begriffe. Soll-Konzept: design-zeilenweise-soll.md.
Marktführer der Kategorie ist iTranslate (Alltags-Übersetzer): Start = Text-Übersetzer mit Sprachpaar-Pille oben (Tausch-Pfeil), großes Eingabefeld,
Ergebnisfeld mit Vorlesen/Kopieren/Stern, Mikrofon-Kreisknopf; Kamera-Modus legt Übersetzung über das Live-Bild; Menüleiste Übersetzen · Gespräch ·
Kamera · Sammlung · Einstellungen; Weiß mit kräftigem Blau, runde Felder. Davon gibt es keine Bilder, nur diese Beschreibung.
Unsere Menüleiste: Lesen (Start) · Mappe · [Fotografieren] · Wörterbuch · Ich. Alles bleibt auf dem iPhone außer den Fotos zur Auswertung.
Bildschirme: 1 Lesen (Start: zuletzt gelesene Seite mit Lesbarkeits-Lineal, weiterlesen, Mappe-Auszug, großer Foto-Knopf), 2 Fotografieren (Kamera
mit Seitenrahmen, bis 4 Seiten, Schrift/Quellsprache automatisch, Zielsprache wählen), 3 Ergebnis zeilenweise (je Zeile Bildstreifen der Originalzeile,
darunter Original · heute · Übersetzung, Umschalter der Ebenen, Vorlesen/Kopieren/Teilen PDF), 4 Wort-Detail (unsicheres Wort groß aus dem Bild,
2 Lesarten mit Sicherheitsstufe, Begriff erklärt), 5 Mappe (Briefe/Urkunden nach Person, Namen & Daten-Liste), 6 Wörterbuch alter Begriffe
(Suche, Gruppen: Berufe, Maße, Krankheiten, Kirchenbuch-Kürzel), 7 Ich (Zielsprache, App-Sprache 8 Sprachen, Abo, Datenschutz).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start (Vorschlag: Zeilen-Streifen, Lesbarkeits-Lineal). Kein KI-Look: keine gleich
runden Schattenkarten, keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein
Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände, nicht jede Seite nach derselben Schablone.
Ausdrücklich NICHT das naheliegende Klischee Sepia/Creme-Papier mit Serifen-Titel und Braun. Nicht Weiß+Blau wie iTranslate.
Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift; die Lesung muss in 8 Sprachen gut lesbar sein (Zielgruppe 45–75 Jahre).
Echte Beispielinhalte (z. B. Feldpost 1916 „Liebe Mutter, wir sind gestern in Rendsburg angekommen …“, Taufeintrag 1843 Latein, Rezept „Pflaumenkuchen“).
Bereits vergebene Stilwelten anderer Apps meiden (u. a. Indigo+Literata, Signalgelb+Schwarz, Ultramarin+Archivo, Pflaume+Schibsted, Tinte-Blau+Epilogue).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
   Den Bildstreifen der Originalzeile als gezeichnete Andeutung (z. B. kursive Schrift auf getönter Fläche), keine Bilder.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
