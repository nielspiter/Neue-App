# VentoMap: App-Symbol (Stufe c, SOLL.md 19:40 / 19:50)

Entwürfe: Astra A „Windmarke“, B „Gefaltetes V“, C „Windpunkt“ (`marke/astra/`, aus `frage-design-jagdkarte-name-1.md`);
Claude 1 „Witterungs-V“, 2 „Revier mit Witterungsfahne“, 3 „Hochsitz-Signal“ (`marke/claude/`). Gemischtes Blindbild `blind-symbole.png`
(Schlüssel `blind-schluessel.txt`: 1=Astra B, 2=Claude 1, 3=Astra A, 4=Claude 3, 5=Astra C, 6=Claude 2).

## Runde 1 – blinder Prüfer (Claude-Unter-Agent ohne Vorwissen, 14.12.2026 ~22:55 Wien)
Kriterien je 1–5: a 60 px · b Name/Markenidee · c eigenständig/kein KI-Look · d Agentur · e richtige Kategorie (Jagd, nicht Wetter/Golf).

| Blind | Entwurf | a | b | c | d | e | Summe | Einwand |
|---|---|---|---|---|---|---|---|---|
| 4 | Claude 3 Hochsitz-Signal | 4 | 4 | 4 | 3 | 4 | **19** | Striche lesen sich wie Text; Kanzel/Dach andeuten |
| 2 | Claude 1 Witterungs-V | 4 | 3 | 3 | 4 | 2 | 16 | nur „V + Ortsmarke“, Jagd fehlt |
| 6 | Claude 2 Revier-Fahne | 2 | 4 | 4 | 3 | 3 | 16 | Strichlinie zerfällt bei 60 px, heller Grund passt nicht |
| 1 | Astra B Gefaltetes V | 4 | 3 | 3 | 3 | 2 | 15 | Wind fehlt, wirkt wie Reise-/Karten-App |
| 5 | Astra C Windpunkt | 4 | 3 | 3 | 3 | 1 | 14 | Golffahne/Flugplatz |
| 3 | Astra A Windmarke | 4 | 2 | 1 | 3 | 1 | 11 | fast gleich dem Standard-Windsymbol von Apple → KI-Look |

Platz 1: Blind 4 (Claude 3), Platz 2: Blind 6 (Claude 2). Astras eigene Wahl war A (33/35).
Verbesserung nach Runde 1: **Claude 3b „Hochsitz mit Witterungskeil“** (`claude/symbol-3b-hochsitz-witterung.svg`, Vorschau `claude/vorschau-3b.png`):
Kanzeldach, Witterungskeil statt Strichen. Risiko: Keil kann als Scheinwerfer gelesen werden.

## Runde 2 – Astra (blind, gleiche 6 Bilder)
Angefragt: `frage-design-jagdkarte-symbol-1` (cznay1, anfrage.txt). Danach Runde 3 mit 3b, falls keine Einigung.
