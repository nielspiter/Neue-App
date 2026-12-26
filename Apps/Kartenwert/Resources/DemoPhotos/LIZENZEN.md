# Beispielbilder Kartenwert: Herkunft

Alle Bilder in diesem Ordner außer `stufe-1` bis `stufe-7` sind selbst erstellt (25.12.2026): Die Karten sind als Vektorgrafik gezeichnet, Tisch und
Nahaufnahmen daraus zusammengesetzt (`entwuerfe/karten`: draw.py, shot.js, hi.js, scene.py); die Münze ist ein eigenes, selbst gerechnetes Relief.
Alle Vorderseiten (Serien „Solara“ und „Liga“) sind im Code gezeichnete Flächen (`entwuerfe/serien/serien.js`); Figuren, Spieler und Vereine sind erfunden.
`entwuerfe/serien/gebraucht.py` macht daraus gebrauchte Stücke (Druckraster, Randspuren, Kratzer, Fensterglanz, Folienglanz bei „Pharos Ignis“ und „Vulcanus“, Patina der Münze), ganz gerechnet, ohne fremde Fotos. `entwuerfe/serien/rand.py` glättet danach die Kanten von `sample-2`, `-3` und `-back`; die Spuren von `sample-1` und `-9` sind weich gerechnet, `sample-7` hat keine. Karte, Eckfotos, Kamerabild und Einstieg stammen je Karte aus derselben Vorlage, darum zeigen sie dieselben Spuren.
`entwuerfe/serien/ecke.py` glättet die helle Stelle unten links auf `sample-1` und gleich auf `corner-2`.
`entwuerfe/serien/fotos.py` legt sie auf den selbst gerechneten Tisch (welcome, demo-scan, corner-0 bis 3).
Es sind erfundene Karten: keine echten Kartenbilder, keine Marken, keine Figuren aus bestehenden Spielen, keine fremden Fotos.

| Datei | Inhalt |
| --- | --- |
| sample-1, 2, 3, 7, 9 (.jpg) | Erfundene Beispielkarten für die Beispielsammlung (`-seedDemo YES`) |
| sample-back.jpg | Rückseite der erfundenen Karten (leerer Start, leerer Wert, Bezahlseite ohne eigene Stücke) |
| welcome.jpg | Karte „Vulcanus“ offen zwischen verdeckten Karten auf einem Tisch (erste Seite) |
| demo-scan.jpg | Karte „Vulcanus“ auf einem Tisch (Kamerabild und Auswertung für Bildschirmfotos) |
| corner-0.jpg … corner-3.jpg | Nahaufnahmen der vier Ecken der Karte „Pharos Ignis“: oben links, oben rechts, unten links, unten rechts |
| demo-coin.png | Freigestellte Münze „5 Mark“ (`-qaPhoto demo-coin`) |
| stufe-1.jpg … stufe-7.jpg | Vergleich beim Wählen des Zustands: dieselbe Ecke von makellos bis beschädigt. Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026; 2 bis 5 aus Bild 1 und 6 zusammengesetzt, alle in Farbe, Ausschnitt und Licht an corner-0 bis 3 angeglichen (`entwuerfe/serien/stufen.py`) |
