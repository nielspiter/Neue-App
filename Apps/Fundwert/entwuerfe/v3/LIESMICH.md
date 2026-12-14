# Entwürfe v3 · Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12.2026 23:25)

3 Claude-Grundstile × 6 Bildschirme (Aufbau = Platz 1 aus der Astra-Einigung, `../abstimmung.md`).
- `gen.py` erzeugt `html/<stil>-<bildschirm>.html` und PNG (2×) in `png/` über `render.js` (Node-Playwright). `pruefung.py` = automatische Prüfung §4.
- Stile in `stile.json`: **Galerie** (Schwarz #111114, Losnummern, Studio-Grau), **Kobalt** (#2547F4), **Auktionslicht** (Orange #FF5A1F).
- Fotos: gemeinfreie Beispielfotos aus `Resources/DemoPhotos` (Lizenzen dort).
- `runde1/`: erste Fassung (Claude-Blindtest: alle „KI-Standard“, Platz 1 Galerie 3,50). Aktuell: `jpg/` (je Stil und Bildschirm), `tafel-*.jpg`; `runde1/`, `runde2/` = Tafeln der früheren Runden. `png/` (2×) wird von gen.py erzeugt, nicht im Repo.
- Bewertung und Abstimmung: `bewertung.md`.
