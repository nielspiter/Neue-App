# Blindtest Design (DESIGN_STANDARD Nr. 4) – echte Bildschirmfotos, 16.12.2026

Grundlage: Lauf 49792177934 (`docs/screenshots/Wegbuch-*` auf `claude/fahrtenbuch-leitbild-lauf`), Prüfer: Claude-Unter-Agent ohne Vorwissen. Astra: offen.

| Frage | Antwort |
|---|---|
| (a) leicht, modern, hochwertig wie Cal AI? | **nein** – sauber und weiß, aber dicht, textlastig, nüchtern |
| (b) menschlich oder KI-Standard? | **KI** – austauschbares Standard-Layout, generisches Blau, viele Mikro-Texte |
| (c) ähnelt einer anderen App? | nein, eigenständig, aber wenig markant |

**Ergebnis: nicht bestanden → Überarbeitung.** Befunde je Bildschirm:
1. Eingang: zu viele kleine graue Texte (Fußnoten, „Automatik aus“, Wisch-Hinweise), unruhig.
2. Fahrten: sehr dicht, lange Ortsnamen brechen um, gelbe Lücken-Karten stören den Rhythmus, letzte Zeile unter der Leiste.
3. Bericht: Legende mit % und km verschachtelt, Hinweiszeilen mit Punkten schwer erfassbar, CSV-Knopf angeschnitten.
4. Bezahlseite (Kern): dritte Karte unter dem Knopf angeschnitten, Fußlinks klein (Kern – nur als Wunsch).
5. Erstes Fahrzeug: senkrechte Linie verwirrt, „0“ wirkt deaktiviert, „My car“ englisch (behoben 16.12.), Felder blass.

Plan: weniger Text je Bildschirm (Hinweise in Hilfe/erstes Mal), mehr Luft (8er-Raster, 24 pt Ränder), eine große Zahl je Bildschirm als Markenzeichen,
Lücken als schlanke Zeile statt Karte, Ortsnamen einzeilig mit Kürzung, Legende als einfache Zeilen, Hinweise gesammelt in einer ruhigen Zeile.

## Runde 2 (16.12.2026, nach Überarbeitung, Lauf 49814491164)
(a) **nein** – sauber, aber nüchternes Werkzeug, dichte Listen, kleine Schrift · (b) **KI** – generisches System-Blau, gleichförmige Linien, keine Handschrift ·
(c) nein, eigenständig. Probleme: Eingang dichte Liste mit kleinem Grau + großer Leerraum; Fahrten enge Tacho-Spalte, Gelb/Blau konkurrieren;
Mehr Fahrzeugkarte schief ausgerichtet, viele Mini-Zeilen; Menüleiste kleine Symbole, Plus losgelöst. Ersteinrichtung-Foto leer (wird neu fotografiert).
**Runde 3:** Cal-AI-Aufbau – hellgraue Fläche, weiße große Karten, gerundete große Zahlen, Markenzeichen „Kilometerstein“-Wochenleiste (7 Kapseln).

## Runde 3 (16.12.2026, Cal-AI-Aufbau, Lauf 49846717681)
(a) **nein** – sauber, wirkt aber wie solides Standard-iOS · (b) **KI** – Karten, Blau, Systemschrift „generisches Muster“ · (c) nein, eigenständig.
Konkret: Eingang/Bericht Karten unter dem festen Knopf angeschnitten; Silbentrennung im Hinweis; Mehr viel Kleintext; Ersteinrichtung Platzhalter groß und blass, Weiter-Knopf nicht sichtbar.
**Entscheidung (DESIGN_STANDARD 5: bis 3 Runden, dann Platz 1):** Runde 3 ist Platz 1 und bleibt eingebaut; die konkreten Punkte werden behoben.
Hinweis: Der Prüfer bemängelt Systemschrift und weiße Karten, die der Standard ausdrücklich erlaubt – Widerspruch gemeldet.
Astra-Blindtest `frage-design-wegbuch-blind-1` angefragt (cznay1 anfrage.txt), scheitert derzeit an fehlendem OpenAI-Guthaben (HTTP 429).
