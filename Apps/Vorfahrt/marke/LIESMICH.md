# marke/ – Name und Logo (Claude-Seite)

Stand 14.12.2026 · Auftrag nach koordination/SOLL.md (cznay1), Nachträge 18:15 B, 19:40, 19:50. Unabhängiger Claude-Vorschlag;
Astra schlägt getrennt vor (anfrage.txt: frage-name-fuehrerschein-1), danach blinde gemeinsame Bewertung (bis 3 Runden).

| Datei | Inhalt |
|---|---|
| `namen-claude.md` | 18 geprüfte Namen + verworfene, Prüfwege und -grenzen, Punkte A–D, Top 3 mit Markenidee |
| `logo-claude-1(-hell).svg` | Symbol 1 „Lernkasten-Raute“: Raute aus vier Spuren (neu → sicher), oberste gelb |
| `logo-claude-2(-hell).svg` | Symbol 2 „Etappe“: Fahrbahn mit kürzer werdender Leitlinie, gelber Zielpunkt (**Empfehlung**) |
| `logo-claude-3(-hell).svg` | Symbol 3 „Dreieck aus Leitlinien“ mit Haken |
| `render.js` | `node Apps/Vorfahrt/marke/render.js <Name>` erzeugt bilder/ (1024 px, 60 px, Vergleich, Startbildschirm-Probe) |

## Ergebnis Claude-Seite
- Name Platz 1 **Zebro** (16/20), Platz 2 Semaro (16), Platz 3 Kurso (15). Risiko Zebro: Z-Anlaut wie Zutobi → Fahrschüler-Probe.
- Symbol-Empfehlung **2 „Etappe“**: auf 60 und 29 px am klarsten, trägt die Tagesetappe. Selbstkritik: Straßen-Motiv ist verbreitet.
  Symbol 1 ist am eigenständigsten, aber auf 29 px matschig; Symbol 3 erinnert an Warndreieck/Aufgaben-App.
- Flach, nur Farben des Grundstils Leitlinie (#1E2023, #FFD23F, #F2F2EC, Grautöne).

## Nicht prüfbar (Hürde vor Veröffentlichung)
App-Store-Suche, Domains, DPMA/EUIPO/USPTO (in der Umgebung gesperrt; nur Websuche), Muttersprachler-Gegenlesen.

## Astra Runde 1 (14.12. 21:05 UTC, `astra-runde1.md`)
Name Platz 1 **Etavo** (Etappe), 2 Gradino, 3 Passora. Symbole `logo-astra-1..3(-hell).svg`: A „Etappen-E“ (Favorit), B „Die freie Spur“
(Raute mit Straße im Negativraum), C „Etappenziel“ (Haken + Punkt). Achtung: Etavo ähnelt „Etapo“ (Platz 2 der Fahrtenbuch-App) – Abgrenzung prüfen.

## Runde 2 (blind)
Claude-Blindbewertung: `bewertung-blind.md` (Unter-Agent, Namen N1–N6, Symbole S1–S6 in `bilder/blind-symbole.png`;
Zuordnung S1=claude-1, S2=astra-2, S3=claude-3, S4=astra-1, S5=claude-2, S6=astra-3). Astra-Blindbewertung: frage-name-fuehrerschein-2 (anfrage.txt).
Wenn beide denselben Platz 1 nennen → übernehmen (project.yml-Name, InfoPlist, Texte „app.name“, Symbol als App-Icon). Sonst Runde 3.

## Ergebnis (14.12.2026, übernommen)
**Etavo** + **Etappen-E** (Claude-Blind 17/20, Astra Runde 1 Platz 1). Feinschliff: `logo-platz1-etappen-e(-dunkel|-getoent).svg`
(2 längere/breitere Lücken, Senkrechte 240 statt 200). App-Icon: `node marke/render_appicon.js` (danach RGB ohne Alpha). Probe 29/60/120 px:
`bilder/probe-29-60-120.png` – auf 29 px klar lesbar. Astra Runde 2 nur noch Bestätigung.

## Websuche Marke „Etavo“ (15.12.2026, nur Websuche – Register gesperrt)
Kein Treffer für „Etavo“ selbst. Ähnlich: „Letavo“ (UK-Anmeldung Kl. 9, Trade Mark Journal 24.04.2026, ipo.gov.uk), „Elavo“ (US 99684809, Kl. 44,
Medizin – anderer Bereich), „ETVOS“ (Kosmetik). Risiko „Letavo“ Kl. 9 vor Veröffentlichung von Fachleuten prüfen lassen (Hürde Name).
