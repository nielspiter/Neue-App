# Homevia (Heimtunnel): Entwürfe Fassung 2 – leicht und modern (Projekt `vpn`)

Stand 14.12.2026 ca. 23:55 Wien. Regeln: koordination/SOLL.md Nachträge 22:55 (leicht und modern, Vorbild Cal AI) und 23:00 (kein Beige/Claude-Look),
Auftrag 23:05. Fassung 1 (Statuslampen, schwer) liegt unverändert in `alt/`.

- **`auswahl.html`** – 3 Claude-Grundstile (Klick färbt alle Bildschirme um) + 7 Bildschirme × 5 Varianten (1 = „So macht es der Marktführer (NordVPN)“, nie gebaut).
- **`vpn-entwuerfe-v2.json`** – Entwurfs-Frage für `koordination/projektseite/fragen/` (zum Ansehen, vorab freigegeben).
- **`bilder/`** – `<Bildschirm>-<n>.jpg` im Empfehlungs-Stil Klarlicht, `stil-<k>-Start.jpg`, `stile-start.jpg`, Graustufen-Gegenprobe.
- **`quellen/`** – `stile.py` (3 Grundstile + Beige-Prüfung), `basis.py` (Bausteine, Regeln), `s_<bildschirm>.py` (je 4 eigene Varianten),
  `bildschirme2.py`, `bauen.py`, `render.js`, `vorschau.js`. Neu bauen: `cd quellen && python3 bauen.py && AST=<cznay1>/docs/qualitaet/gegenlesen/eingabe/design-vpn node render.js`.

| Grundstil (Claude) | Hintergrund | Akzent | Schrift |
|---|---|---|---|
| **Klarlicht** (vorläufig Platz 1, in HTStyle eingebaut) | #FFFFFF | #0E9F6E Leuchtgrün | SUSE + Azeret Mono |
| Lagune | #F4F6F9 | #0A9BB0 Türkis | Parkinsans / Afacad |
| Stillgrau | #FFFFFF | #17181B Grafit + #B8E04A Limette | Fustat |

Astra: eigene ≥ 3 Grundstile + 2 Varianten je Bildschirm (frage-prio-design-vpn-entwurf-2), blinde Bewertung (frage-design-vpn-v2-1). Abstimmung in `abstimmung.md`.
