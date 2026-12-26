# Beispielbilder Kartenwert: Herkunft

Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026: das Spielerfoto auf `sample-1`, die Nahaufnahmen der Kartenecke (`corner-0` bis `-3`, `stufe-1` bis `-7`).
Den Spieler „Milo Tarven“ gibt es nicht. Rahmen und Schrift seiner Karte sind im Code gesetzt (`entwuerfe/serien/spielerkarte.js`,
`spielerkarte_druck.py`); `spielerkarte_stufen.py` gleicht die Farben an, setzt die Stufen 2 und 4 aus den Aufnahmen zusammen, legt die Spur der Stufe 3 auf die ganze Karte und
baut die drei übrigen Ecken. `stufe_gut.py` gibt der Stufe 4 danach etwas Abrieb und feine Kratzer der Stufe 5.
Die Münze (`demo-coin`, auch auf `welcome`) ist ein eigenes, selbst gerechnetes Relief.

Alle anderen Karten (Serie „Solara“, `sample-9`, Rückseite) sind im Code gezeichnet (`entwuerfe/serien/serien.js`); `gebraucht.py` macht daraus gebrauchte Stücke, `rand.py`
glättet Kanten, `fotos.py` legt sie auf den selbst gerechneten Tisch (welcome, demo-scan). Figuren, Spieler und Vereine sind erfunden.
Es sind erfundene Karten: keine echten Kartenbilder, keine Marken, keine Figuren aus bestehenden Spielen, keine fremden Fotos.

| Datei | Inhalt |
| --- | --- |
| sample-1, 2, 3, 7, 9 (.jpg) | Erfundene Beispielkarten für die Beispielsammlung (`-seedDemo YES`) |
| sample-back.jpg | Rückseite der erfundenen Karten (leerer Start, leerer Wert, Bezahlseite ohne eigene Stücke) |
| welcome.jpg | Karte „Vulcanus“ offen zwischen verdeckten Karten auf einem Tisch (erste Seite) |
| demo-scan.jpg | Karte „Vulcanus“ auf einem Tisch (Kamerabild und Auswertung für Bildschirmfotos) |
| corner-0.jpg … corner-3.jpg | Nahaufnahmen der vier Ecken der Karte „Milo Tarven“: oben links, oben rechts, unten links, unten rechts |
| demo-coin.png | Freigestellte Münze „5 Mark“ (`-qaPhoto demo-coin`) |
| stufe-1.jpg … stufe-7.jpg | Vergleich beim Wählen des Zustands: dieselbe Ecke von „Milo Tarven“ von makellos bis beschädigt, gleicher Ausschnitt und gleiches Licht wie corner-2 (= stufe-3) |
