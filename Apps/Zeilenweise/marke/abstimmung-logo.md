# Logo ManuLinea – Abstimmung Claude + Astra (Runde 1, 15.12.2026)

Dateien: `marke/logo/*.svg` (+ PNG 1024), Blind-Tafel `marke/logo/tafel-blind.png` (K1–K5, Urheber verdeckt).

| Blind | Datei | Herkunft | Idee |
|---|---|---|---|
| K1 | claude-3-zeilenkarte.svg | Claude | UV-Fläche, weiße Zeilenkarte mit Handschrift |
| K2 | astra-A-uv.svg | Astra A (umgefärbt Zinnober → UV-Orchidee) | Beleuchtetes Zeilenfenster |
| K3 | claude-1-hand-linie.svg | Claude | „m“ (manus) läuft in eine gerade Zeile (linea) aus |
| K4 | astra-C-uv.svg | Astra C (umgefärbt) | Klammer Original ↔ Abschrift |
| K5 | claude-2-lineal.svg | Claude | Handschriftzeile über dem Leselineal |

## Blinder Zweitbewerter (Claude-Unter-Agent, nur die Tafel gesehen), A–F je 1–5
| | A 60/40 px | B Name/Idee | C eigenständig | D leicht | E hell/dunkel | F international | Σ /30 |
|---|---|---|---|---|---|---|---|
| K1 | 5 | 4 | 3 | 4 | 5 | 4 | **25** |
| K2 | 3 | 3 | 3 | 3 | 4 | 4 | 20 |
| K3 | 3 | 2 | 1 | 5 | 3 | 3 | 17 |
| K4 | 3 | 5 | 4 | 3 | 4 | 4 | 23 |
| K5 | 4 | 4 | 2 | 5 | 3 | 4 | 22 |

Befund: K1 stärkstes Symbol auf jedem Grund und bei 40 px, aber nur Original ohne Abschrift (Gefahr „Unterschriftsfeld“);
K3/K5 lesen sich als Unterschrift auf Linie; K4 inhaltlich am klarsten, bei 40 px zu viele Teile.
Vorschlag für K1: blasse Zierlinien durch eine kräftige weiße Abschrift-Zeile aus 2–3 Blöcken ersetzen.

## Umgesetzt: K1b `claude-3b-zeile-abschrift.svg` = vorläufiges App-Symbol
Original (Handschrift auf weißer Karte) oben, Abschrift (zwei weiße Blöcke) darunter – die Markenidee „Originalzeile ↔ Abschrift“.
In `Resources/Assets.xcassets/AppIcon.appiconset/icon.png` eingesetzt (Platzhalter `icon_motif.py` entfernt).

## Astra
Auftrag `frage-logo-manulinea-1` (cznay1, 15.12. ~03:15 Wien): Blindbewertung K1–K5 + 3 eigene SVG. Ergebnis
`docs/qualitaet/gegenlesen/frage-logo-manulinea-1*.md` → K1b + Astra-Neue gemeinsam bewerten (bis 3 Runden), Platz 1 ohne Rückfrage einsetzen.
