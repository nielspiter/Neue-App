# Entwürfe Medizin-Wissen („Lernvisite“)

- `gen_v1.py` erzeugt `v1.json` (Format SOLL.md 15:40: `stile` mit CSS-Variablen, `bildschirme` mit je 5 Varianten inkl. `html`) und `quellen/*.html`.
- `render_v1.js` (Node + Playwright: `NODE_PATH=$(npm root -g) node render_v1.js`) rendert `bilder/<Bildschirm>-<n>.jpg` im Empfehlungs-Stil und `bilder/stil-<n>.jpg`.
- Variante 1 je Bildschirm = „So macht es der Marktführer (AMBOSS)“, nur zum Vergleich. Empfehlung je Bildschirm = Variante 2 (vorläufig, Abstimmung mit Astra läuft).
- Grundstile: 1 Karteikasten (Empfehlung), 2 Überwachungsmonitor, 3 Anatomie-Atlas, 4 Antwortbogen, 5 Blister. Astra-Entwürfe kommen nach `astra/`.
