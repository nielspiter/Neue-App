# Heimtunnel: Entwürfe je Bildschirm (Projekt `vpn`)

Stand 14.12.2026 · Leitbild NordVPN (`../LEITBILD.md`), Soll `../SOLL.md`. Regeln: koordination/SOLL.md Nachträge 14:40–19:15 (Zweig cznay1).

- **`auswahl.html`** – Auswahlseite: oben 5 Grundstile (Klick färbt alle Bildschirme um, ohne Script), darunter 7 Bildschirme mit je 5 Varianten.
  Grau gestrichelt = „So macht es der Marktführer (NordVPN)“ (Nachzeichnung, nie gebaut), farbig umrandet = „Empfehlung“ (Platz 1).
- **`vpn-entwuerfe.json`** – Entwurfs-Frage für `koordination/projektseite/fragen/` (Format LIESMICH, wie zyklus-entwuerfe.json).
- **`bilder/`** – `<Bildschirm>-<n>.jpg` (1 = Marktführer, 2 = Empfehlung, 3–5 eigene) im Hauptstil Statuslampen, `stil-<k>-Start.jpg`,
  `stile-start.jpg`, `graustufen-platz1-vs-marktfuehrer.jpg`.
- **`bewertung.md`** – Punkte A–F, Abstand (6 sichtbare Punkte, Aufbau a–f), Gegenproben. **`abstimmung.md`** – Runden mit Zweitprüfer und Astra.
- **`platz1-fuer-bau.md`** – Stil-Werte und Bau-Beschreibung je Bildschirm. **`stilregister-zeilen.md`** – Zeilen fürs Stilregister.
- **`zweitbewerter-auftrag.md`** / **`bewertung-zweiter.md`** – Auftrag und Ergebnis des Unter-Agenten ohne Vorwissen.
- **`quellen/`** – `stile.py`, `bildschirme.py` (alle HTML-Entwürfe), `bewertung_daten.py`; `bauen.py` erzeugt JSON + auswahl.html,
  `render.js` die Bilder (Playwright) und die Astra-Tafeln in `docs/qualitaet/gegenlesen/eingabe/design-vpn/`.

Neu bauen: `python3 Apps/Heimtunnel/entwuerfe/quellen/bauen.py && node Apps/Heimtunnel/entwuerfe/quellen/render.js`

| Bildschirm | Platz 1 (Variante 2, Fassung 2) | Claude / Zweitprüfer / Mittel |
|---|---|---|
| Unterwegs (Start) | Strecke als Gerätefront mit Prüf-Leuchten | 4,65 / 4,30 / 4,47 |
| WLAN-Prüfung | Prüfprotokoll mit Sicherheit der Aussage | 4,65 / 4,10 / 4,38 |
| Meine Zuhause | Netzplan mit „Verbinden“ je Ziel | 4,35 / 4,05 / 4,20 |
| Einrichten | Vier Leuchten wie an der Router-Front | 4,50 / 3,85 / 4,17 |
| Tagebuch | Zählwerk und Wochenbänder | 4,35 / 3,95 / 4,15 |
| Ich (Profil) | Regeln in Sätzen mit Schiebeschaltern | 4,60 / 4,30 / 4,45 |
| Bezahlseite | Fahrkarte: einmal 9,99 € | 4,60 / 4,30 / 4,45 |

Grundstil: **Statuslampen** (Gehäusegrau #DDE0E3, Schwarz #16181A, Leuchten grün/bernstein/rot; Bai Jamjuree / Geologica / Sometype Mono).
Fassung 1 (Liniennetz, Lila auf Weiß) wurde vom Zweitprüfer blind als KI-Standard eingestuft und ersetzt (Stil „Schaltplan“). Bis zur Astra-Einigung wird mit Fassung 2 gebaut.
