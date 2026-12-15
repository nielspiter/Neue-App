# Entwürfe v2 – Bewertung (15.12.2026, Grundlage koordination/DESIGN_STANDARD.md 14.12. 23:25)

v1 („Rätselheft“: Arvo-Serife, 3-px-Rahmen, Stempel, Lochrand) ist nach dem Projektstandard verboten und nach `entwuerfe/alt/v1/` verschoben.

## Drei Claude-Grundstile (bauen.py, Bilder in bilder/)
| Stil | Akzent | Aufbau |
|---|---|---|
| A Orchidee | #A4268F | kühles Hellgrau, weiße Karten (Radius 22, Hauch-Schatten) |
| B Smaragd | #0E7C53 | reines Weiß, feine Linien statt Karten, Radius 18 |
| C Pflaume | #6E2A8C | fast Weiß, getönte Flächen (Radius 24), schwarzer Hauptknopf |

Markenzeichen in allen Stilen: (1) runder Sprech-Knopf statt Eingabezeile, (2) Betrugs-Check-Skala (feiner dreiteiliger Balken mit Punkt + Urteil als Wort).

## Blindtest Runde 1 (Claude-Unter-Agent, Stile als X/Y/Z, Fragen nach DESIGN_STANDARD Abschnitt 4)
| Stil | (a) leicht/modern | (b) menschlich/KI | (c) ähnelt eigener App | Lesbarkeit 60+ | Rang |
|---|---|---|---|---|---|
| B Smaragd (Y) | ja | eher menschlich | nein (nächste: Mint #00A88E, deutlich dunkler) | 8/10 | **1** |
| A Orchidee (X) | ja | KI (Ringe, Pillen) | ja (Tinten-Lila #8C1C9A) | 8/10 | 2 |
| C Pflaume (Z) | nein | KI (Lila + Lavendel) | ja (Amethyst/Tinten-Lila) | 7/10 | 3 |

Verbesserungen für Platz 1 (eingebaut): Akzentfarbe bedeutet nie „sicher“ (Frage-Zettel ohne grünen Punkt; Urteil immer als Wort),
keine Doppelringe um den Sprech-Knopf, Knöpfe in einer Reihe, Zwischenüberschriften größer und dunkler.
Hinweis Inhaber-Wunsch „nicht alles grün“: Smaragd nur als Akzent (Knöpfe, Auswahl, Sprech-Knopf), Grund bleibt Weiß/Hellgrau (DESIGN_STANDARD 23:35 erlaubt Grün als Akzent).

## Platz 1 (vorläufig, eingebaut 15.12.2026)
„Smaragd leicht“: #FFFFFF Grund, Flächen #F6F7F9, Linie #E6E8EC, Radius 20, SF Pro, Akzent #0E7C53 (Tönung #E6F3EE, dunkel #5CCB98).
Astra-Runde: frage-design-nachgefragt-2 (docs/qualitaet/gegenlesen/anfrage.txt auf cznay1). Wechselt Astra Platz 1, wird nur Style.swift getauscht.
