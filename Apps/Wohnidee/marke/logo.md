# Etapio · Logo (SOLL.md 19:40/19:50)

## Runde 1 – Claude (15.12.2026, unabhängig)
Dateien: `marke/logo/etapio-<A–D>-<hell|dunkel>.svg`, Übersicht `logo/logo-etapio-entwuerfe.png`, Startbildschirme `logo/logo-etapio-start-<A–D>.png` (erzeugt mit `node marke/logo/render.js`).

| | Idee | Claude-Urteil |
|---|---|---|
| A | Grundriss mit Tür-Schwenk, darunter Maßkette in 3 Etappen (Pauspapier) | Wohnbezug stark; Maßkette auf 29 px zu fein |
| B | Treppenlinie in Etappen mit Zielpunkt (Ultramarin) | auf 60 px am klarsten; kein Wohnbezug, nahe an „Fortschritt“-Symbolen |
| C | L-förmiger Raum mit gestricheltem Etappenweg (3 Punkte) | Idee am vollständigsten; auf 29 px unruhig |
| D | Raum mit Tür-Schwenk + Etappenpunkt, weiß auf Ultramarin | **Claude-Favorit**: Wohnbezug + Marke + auf 60 px klar, hell/dunkel gleich gut |

Astra: `frage-logo-wohnidee-1` eingereiht (eigene ≥ 3 Symbole, dann blinde gemeinsame Bewertung). Danach bis 3 Runden, Platz 1 → `Resources/Assets.xcassets/AppIcon`.

## Runde 1 – Astra (frage-logo-wohnidee-1, 15.12.) und Runde 2
Astra: eigene E Stufenregal (mit Vase), F Nächster Raum (Bogen + Stufen), G Etappenleuchte; blind über alle 7: **E 22**, D 21, F 21, G 20, A 19, C 18, B 17. Datei `logo/astra-runde1.md`, SVGs `logo/etapio-{E1,E,F,G}-*.svg` (E = Astras Endfassung mit organischer Vase).
Runde 2 (gerendert auf bunten Startbildschirmen, `node marke/logo/render2.js`, Finalisten P = D, Q = D2 kräftigere Tür, R = D3 drei Etappenpunkte, S = E):
Claude-Unter-Agent blind: **S 20**, R 17, Q 15, P 14 („einziges mit klarem Wohnbezug + Etappen-Treppe, weder Haus noch Sofa noch Funkeln“).
**Ergebnis: Claude und Astra einig → E „Stufenregal“ wird das App-Symbol** (SOLL.md 19:40 Nr. 4, ohne Rückfrage). Feinschliff von beiden: Vase im Dunkelmodus heller (#6B78FF).
Gesetzt: `Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (hell) + `icon-dark.png` (Dunkel-Erscheinung). Astra-Runde 2 (`frage-logo-wohnidee-2`) zur Bestätigung eingereiht; nur ein abweichender letzter Feinschliff wird noch übernommen.
Offener Vorschlag Claude-Agent (nicht übernommen, Astra fragen): ein Fach in Ultramarin als „erledigte Etappe“.
