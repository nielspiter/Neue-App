# Entwürfe Startbahn (Flug-Tracker) · Runde 2 (14.12.2026 23:20 Wien, Konto 2)

Anlass: SOLL.md Nachträge 22:55 („leicht und modern, Vorbild Cal AI“) und 23:00 („kein Claude-Look, kein Beige“), Auftrag 23:05.
Runde 1 (Grundstil „Bordkarte“: Creme-Papier, Hepta-Slab-Serife, dunkle Klappziffer-Kästen, Stempel) fällt durch und liegt in `alt/`.

- `gen2.py` → `auswahl.html` (lädt die Bildschirm-Aufbauten aus `alt/gen.py`, neue Optik; prüft automatisch, dass kein Hintergrund im Beige-Bereich liegt),
  `render2.js` → `bilder/` (Start in allen 3 Stilen, alle Varianten im empfohlenen Stil), `grau/` (Graustufen-Gegenprobe Platz 1).
- 3 neue Claude-Grundstile: **Höhenluft** (Empfehlung; Geist Light/Regular/SemiBold; Kobalt #2459FF auf #FFFFFF, Flächen #F3F5F9, Koralle #F0483E nur für Verspätung/Geld),
  **Lagune** (Manrope; Petrol #008C95 auf #F7FAFB), **Startlicht** (Inter Tight; Signal-Orange #FF6A13 auf #FFFFFF).
- Markenzeichen neu: große, leichte Zeit mit feiner Ziffernfuge (statt dunkler Klappziffer-Kästen) und helle Bordkarte mit feiner Perforation, Schatten statt Rahmen.
- Astra entwirft ≥ 3 eigene Grundstile (Auftrag `frage-design-flugtracker-2`), danach gemeinsame Blindbewertung bis 3 Runden (`abstimmung.md`).

## Ergebnis Abstimmung (15.12. 02:50): Platz 1 **Taktlinie** (Astra), Akzent Himbeere #C8175F auf #F7F9FC, Onest/Outfit – in der App eingebaut.
Astras Entwürfe: `astra/taktlinie-start.html`, `astra/taktlinie-rechte.html` → `bilder/taktlinie-*.png` (`node entwuerfe/astra/render.js`).
