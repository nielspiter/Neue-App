# marke/ – Name und Logo (Claude-Seite)

Stand 14.12.2026 · Auftrag nach `koordination/SOLL.md` (Zweig `cznay1`), Nachträge 18:15 B (kein KI-Look), 19:40, 19:50.
Dies ist der **unabhängige Claude-Vorschlag**; Astra schlägt getrennt vor, danach blinde gemeinsame Bewertung (bis 3 Runden).
Alle Vorschläge bleiben hier liegen, auch verworfene.

| Datei | Inhalt |
|---|---|
| `namen-claude.md` | 15 geprüfte Namen + 10 vorab verworfene, Prüfwege und -grenzen, Punkte A–D, Platz 1–3 |
| `markenidee.md` | Markenidee je Platz 1–3 in einem Satz, Passung zum Grundstil „Wegweiser“ |
| `logo-claude-1.svg` / `-dunkel.svg` | Symbol 1 „Kilometerstein“: Stein mit gelber Kappe und Haken am Fahrbahnrand (**Empfehlung**) |
| `logo-claude-2.svg` / `-dunkel.svg` | Symbol 2 „Mittellinie wird Haken“: Haken aus Leitlinien-Strichen im Schildrahmen, letzter Strich gelb |
| `logo-claude-3.svg` / `-dunkel.svg` | Symbol 3 „Leitpfosten“: vier Pfosten = vier Fahrten, der offene gelb |
| `render.js` | erzeugt alle Bilder: `node Apps/Wegbuch/marke/render.js` (Playwright/Chromium) |
| `bilder/logo-claude-<n>[-dunkel]-1024.png`, `-60.png` | Symbol in 1024 px und 60-px-Probe |
| `bilder/startbildschirm-claude-<n>[-dunkel].png` | Probebild iPhone-Startbildschirm: Symbol zwischen 11 neutralen Platzhaltern, Beschriftung „Kilovia“ |
| `bilder/vergleich-claude-symbole.png` | alle drei Symbole in 180/60/40/29 px, hell und dunkel |

## Stand nach Abstimmung (Astra Runde 1b, 14.12.2026)
- **Name: Kilovia** (bleibt). **Symbol: „Straßenbuch“** (Astra-Geometrie, Straßenatlas-Farben): `logo-platz1-strassenbuch*.svg`,
  seit 15.12.2026 als App-Symbol eingesetzt (`render_appicon.js`). Begründung: `abstimmung-name.md`.
- Markenidee jetzt: „Kilovia: jeder Kilometer auf dem Weg, sauber im Buch“ (Straße im aufgeschlagenen Buch, Mittelstreifen).

## Ergebnis Claude-Seite (Runde 1, überholt)
- **Name Platz 1: Kilovia** (16/20), Platz 2 Etapo (15), Platz 3 Balizo (14). Begründung und Prüfungen in `namen-claude.md`.
- **Symbol-Empfehlung: Symbol 1 „Kilometerstein“** – am eigenständigsten (kein Auto, keine Stecknadel), trägt Name und Markenidee direkt,
  auf 60 px klar (gelbe Kappe + Haken). Eigene Selbstkritik für die Blindprüfung: könnte flüchtig als Wahlurne/Grabstein gelesen werden
  (darum flache Kappe mit Schrägen und Fahrbahnrand). Symbol 2 ist auf 29 px am klarsten, wirkt aber nahe an einem gewöhnlichen
  „Kästchen mit Haken“ (Aufgaben-App). Symbol 3 sieht auf dem Startbildschirm wie ein Balkendiagramm aus (verwechselbar mit Aktien-Apps) – nur Reserve.
- Flach, ohne Verlauf/Glanz/Funkel, nur Farben des Grundstils (`#1450A0`, `#F6C200`, `#0D1B2A`, Weiß; dunkel `#0B1420`, `#2A6BC4`, `#E8EEF4`).

## Nicht prüfbar (Hürde vor Veröffentlichung)
App-Store-Suche (itunes.apple.com gesperrt; ersetzt durch Websuche), Domains .app/.com/.de (DNS in der Umgebung abgeschaltet, DoH gesperrt),
Markenregister DPMA/EUIPO/USPTO (tmdn.org, tmsearch.uspto.gov gesperrt; nur Websuche über Justia/Aggregatoren), Muttersprachler-Gegenlesen.
→ Eintrag in `koordination/HUERDEN.md` durch die Steuerung bzw. den App-Chat (in diesem Auftrag nur unter `marke/` geschrieben).

## Abstimmung Runde 1 mit Astra (14.12.2026, abends) – gilt
- Ergebnis: `abstimmung-name.md`. **Name bleibt Kilovia** (20,7/25 vor Kilomo 20,3 und ViaFolio 20,0).
- **Symbol neu: „Straßenbuch“** (Idee Astra A) in Straßenatlas-Farben: `logo-platz1-strassenbuch.svg` (hell, Gelb), `-dunkel`, `-getoent`, `-schwarz` (Reserve).
  Der Kilometerstein (Symbol 1) ist damit abgelöst; `render_appicon.js` muss noch umgestellt werden (macht der App-Chat).
- Astras Original-SVGs: `logo-astra-A…D.svg`; Blindbogen `bilder/symbole-blind-runde1.png` + `symbole-blind-zuordnung.json`; Prüferläufe in `werkzeuge-abstimmung/`.
