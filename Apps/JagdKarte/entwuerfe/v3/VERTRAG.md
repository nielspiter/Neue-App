# Vertrag für Entwürfe v3 (Format nach koordination/SOLL.md Nachträge 14:50, 15:00, 15:40, 16:30)

Gemeinsame CSS-Variablen (jeder Stil setzt ALLE, jedes Bildschirm-HTML nutzt NUR diese für Farben/Schriften/Radien):
--bg (Seitenhintergrund), --fg (Text), --mute (Nebentext), --ac (Hauptakzent), --ac2 (Zweitakzent), --card (Fläche von Feldern/Leisten),
--line (Linien/Ränder), --radius (Eckenradius z. B. 0px oder 14px), --font (Fließtext-Schrift-Stack), --font-head (Titel-Schrift-Stack),
--ok (Wind passt), --warn (knapp), --bad (heute nicht), --map1, --map2, --map3 (drei Flächentöne für die gezeichnete Karte: Feld, Wald, Wasser).

Bildschirm-HTML: statisches HTML-Fragment, genau ein äußeres <div class="jk"> mit style="width:390px;height:844px;overflow:hidden;position:relative;
background:var(--bg);color:var(--fg);font-family:var(--font)". Eigene <style> nur mit Klassen-Präfix pro Variante (z. B. .k1-), keine globalen Selektoren
außer innerhalb .jk. Kein <script>, keine Bilder von außen, keine Emoji, keine fremden Logos/Namen in eigenen Varianten. Symbole als kleines Inline-SVG
(stroke="currentColor"). Karte als Inline-SVG mit --map1..3. Höchstens ca. 8 KB je Variante. Beispieldaten: Revier „Eichwald“, Sitze „Eichenkanzel“,
„Buchenbock“, „Wiesenleiter“, Wind SW 2 Bft, Rehbock, Überläufer, Jagdjahr 2026/27. Texte deutsch.

Variante „marktfuehrer“ = Nachzeichnung des Aufbaus von Jagdgefährte (Leitbild, Apps/JagdKarte/LEITBILD.md), ohne Namen/Logo, nimmt aber die Variablen an.
Varianten-Objekt: {"name": "...", "text": "ein Satz: worin unterscheidet sie sich vom Marktführer / warum gut", "html": "...", "marke": "marktfuehrer"|"empfehlung"|""}
