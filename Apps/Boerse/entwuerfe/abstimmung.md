# Abstimmung der Entwürfe Belego (SOLL §12, leicht und modern)

Sperrkriterien: „leicht & modern“ (Vorbild Cal AI, kein Beige/Papier/Serifen/Etiketten/Retro/dicke Bänder) und „kein KI-/Claude-Look“,
dazu Kopie-Gegenprobe zu getquin (≥ 4/6 sichtbar, ≥ 3/6 Aufbau). Gewichte A25 B20 C15 D10 E20 F10. Bis 3 Runden.
Alte Entwürfe (Stil „Sparbuch“, Papiergrund) liegen in `alt/` und nehmen nicht teil.

## Runde 1 (14.12.2026, ca. 23:30 UTC)

Teilnehmer: Claude-Entwürfe (4 Grundstile Weißraum/Gletscher/Lagune/Grafit, 7 Bildschirme × 5 Varianten, `bilder/`, `html/`).
Astra-Entwurf `frage-design-boerse-entwurf-2` (3 Grundstile, je Bildschirm 2 Varianten) liegt noch in der Astra-Warteschlange
(Gegenlesen-Läufe arbeiten 84 offene Zeilen ab); er kommt in Runde 2 dazu und wird nach `astra/` übernommen und gerendert.

| Punkt | Entwurfs-Empfehlung (Claude, sehend) | Claude-Unter-Agent blind (`bewertung-claude-blind-v2.md`) | Stand nach Runde 1 |
|---|---|---|---|
| Grundstil | Weißraum | **Lagune** (Weißraum 2., Grafit 3., Gletscher 4.) | **Lagune** – Grün von Weißraum liegt fast auf getquin-Grün |
| 1 Depot | v2 Ruhige Übersicht | **v5 In einem Satz** 4,55 | v5-Kopf („Ihr Depot ist … wert. Bezahlt haben Sie …“) + Summenzeile, darunter Freibetrag/Kosten-Karte aus v2 |
| 2 Erfassen | v2 Gelesene Zeilen | v3 Markiertes Foto 4,55 (v5 gesperrt: Kopie) | vorläufig v2-Merkmale (Haken / „bitte prüfen“ je Zeile, Rechenprobe); Markierungen auf dem Foto offen bis Runde 2 |
| 3 Menüleiste | v2 Leiste mit Pille | v4 Erfassen in der Mitte 4,35 | Kern-Leiste „dock“ mit Erfassen in der Mitte = v4 (schon gebaut) |
| 4 Position | v2 | v3 Zeitleiste 4,55 | offen bis Runde 2 |
| 5 Auswertung | v2 | v3 Kosten im Mittelpunkt 4,55 (v5 gesperrt: Kopie) | offen bis Runde 2 |
| 6 Ausschüttungen | v2 | **v2** 4,40 | **v2** (einig) |
| 7 Ich | v2 | v4 „Was die App von Ihnen weiß“ 4,60 | offen bis Runde 2 |

Übernommene Einwände des blinden Bewerters (sofort eingebaut):
1. Fallblatt-Ziffern des Freibetrag-Zählwerks wirken retro → Ziffern ohne Fenster, groß und leicht (rollen weiter).
2. Zackenrand/gestrichelter Rand am Kosten-Beleg (Kassenbon) → ruhige Buchungszeilen in der Hauptkarte, feine Linie.
3. Flächiges Lila für „bitte prüfen“ → nur Punkt + Wort in Magenta (Lagune), keine Fläche.
4. Inhaltsfehler in Entwürfen: s6-v4 „letzte 12 Monate“ neben Jahresauswahl; s7-v5 „19,99 € im Jahr, monatlich kündbar“ – beide nicht übernommen.

Eingebaut (vorläufig, Vorab-Freigabe 18:15): `Sources/Stil.swift` Lagune (Weiß #FFFFFF, Karte #F1F7F8, Tinte #0C1A1E, Petrol #005C6F,
Magenta #9C2C63 nur „bitte prüfen“, Sora + Figtree, Rundung 26), Start nach Platz 1, Prüfmaske mit Haken/Rechenprobe.

## Runde 2 (offen)
Astra `frage-design-boerse-abstimmung-1`: blinde Bewertung aller Claude-Bildschirme (Übersichtsbilder je Bildschirm) und der Grundstile,
plus Astra-Entwurf-2, sobald gerendert. Danach Abgleich; bei Abweichung Erwiderung (Runde 3).
