# Heimtunnel: Entwürfe je Bildschirm (Projekt `vpn`)

Stand 14.12.2026 · Leitbild NordVPN (`../LEITBILD.md`), Soll `../SOLL.md`. Regeln: koordination/SOLL.md Nachträge 14:40–19:15 (Zweig cznay1).

- **`auswahl.html`** – Auswahlseite: oben 5 Grundstile (Klick färbt alle Bildschirme um, ohne Script), darunter 7 Bildschirme mit je 5 Varianten.
  Grau gestrichelt = „So macht es der Marktführer (NordVPN)“ (Nachzeichnung, nie gebaut), violett = „Empfehlung“ (Platz 1).
- **`vpn-entwuerfe.json`** – Entwurfs-Frage für `koordination/projektseite/fragen/` (Format LIESMICH, wie zyklus-entwuerfe.json).
- **`bilder/`** – `<Bildschirm>-<n>.jpg` (1 = Marktführer, 2 = Empfehlung, 3–5 eigene) im Stil Liniennetz, `stil-<k>-Start.jpg`,
  `stile-start.jpg`, `graustufen-platz1-vs-marktfuehrer.jpg`.
- **`bewertung.md`** – Punkte A–F, Abstand (6 sichtbare Punkte, Aufbau a–f), Gegenproben. **`abstimmung.md`** – Runden mit Zweitprüfer und Astra.
- **`platz1-fuer-bau.md`** – Stil-Werte und Bau-Beschreibung je Bildschirm. **`stilregister-zeilen.md`** – Zeilen fürs Stilregister.
- **`zweitbewerter-auftrag.md`** – Auftrag für den Unter-Agenten ohne Vorwissen (noch offen).
- **`quellen/`** – `stile.py`, `bildschirme.py` (alle HTML-Entwürfe), `bewertung_daten.py`; `bauen.py` erzeugt JSON + auswahl.html,
  `render.js` die Bilder (Playwright) und die Astra-Tafeln in `docs/qualitaet/gegenlesen/eingabe/design-vpn/`.

Neu bauen: `python3 Apps/Heimtunnel/entwuerfe/quellen/bauen.py && node Apps/Heimtunnel/entwuerfe/quellen/render.js`

| Bildschirm | Platz 1 (Variante 2) | Punkte Claude |
|---|---|---|
| Start | Strecke mit WLAN-Zeugnis | 4,65 |
| WLAN-Prüfung | Zeugnis Zeile für Zeile mit Urteil | 4,65 |
| Meine Zuhause | Liniennetz der Zuhause | 4,35 |
| Einrichten | Geführte Strecke mit vier Halten | 4,50 |
| Tagebuch | Wochen-Tagesbänder + Fahrtenbuch | 4,35 |
| Profil | Regeln in Sätzen | 4,60 |
| Bezahlseite | Fahrkarte: einmal 9,99 € | 4,60 |

Grundstil: **Liniennetz** (Weiß, Linienviolett #7A2E9E, Funnel Display/Funnel Sans). Bis zur Astra-Einigung wird damit gebaut.
