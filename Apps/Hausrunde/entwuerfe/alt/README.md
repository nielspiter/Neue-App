# Hausrunde – Entwürfe (Stand 14.12.2026)

- `auswahl.html` – eine Seite: oben die 5 Grundstile als Knöpfe (färbt alles um), darunter je Bildschirm 5 Varianten mit Marke und einem Satz.
- `quellen/<Bildschirm>-<n>.html` – jede Variante einzeln (n = 1 Marktführer-Nachzeichnung, 2 = Empfehlung/Platz 1, 3–5 Alternativen), im Stil „Startnummer“.
- `stile.json` – die 5 Grundstile (name, inspiration, text, vars, fonts, marke).
- `frage.json` – Entwurfs-Frage für die Projektseite (Stile, Bildschirme, Varianten mit HTML, Bild, Bewertung, Abstand).
- `bilder/<Bildschirm>-<n>.jpg` – alle 30 Varianten im Empfehlungs-Stil; `bilder/stil-<k>-start.jpg` – Heute-Empfehlung in jedem Stil; `bilder/grau/` – Graustufen.
- `bewertung.md` – Punkte A–F, Summen, Abstand zum Marktführer, Gegenproben.
- `astra-eingabe/marktfuehrer-<1..6>.jpg` – Graustufen der Marktführer-Nachzeichnungen für Astras unabhängigen Entwurf.
- `gegenprobe/` – Blind-Paket für den Zweitbewerter (AUFTRAG.md, anonyme Bilder; Schlüssel getrennt, dem Prüfer nicht zeigen).
- `werkzeug/` – Erzeuger: `node build.js alle` (Quellen + Bilder), `node ausgabe.js` (stile.json, frage.json, auswahl.html).

Bildschirme: Heute, Aufzeichnen, Auswertung, Runden, Verlauf, Ich.
