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

## Runde 2 (15.12.2026, ca. 02:30 UTC)

Astra Runde 1 (`docs/qualitaet/gegenlesen/frage-prio-abstimmung-boerse-1.md` auf cznay1, nur Claude-Entwürfe): Grundstil **Lagune**;
s1 v4, s2 v2, s3 v3 (v4 gesperrt: übergroßer Kameraknopf), s4 v2, s5 v4 (v2/v3 gesperrt: Kassenbon), s6 v2, s7 v4.
Astra eigener Entwurf 2 (`astra/`, 3 Grundstile, Empfehlung „Lichtmaß“ Himbeere; je Bildschirm X/Y, gerendert in `astra/bilder/`): Empfehlung 1X 2X 3X 4Y 5X 6X 7Y.
Claude-Unter-Agent blind über alle 6 Kandidaten je Bildschirm (`runde2/bewertung-runde2.md`, Schlüssel `runde2/r2-schluessel.json`):
s1 astra-y 4,15 (2. claude-v4) · s2 claude-v4 4,55 (2. claude-v2) · s3 astra-x 4,80 · s4 claude-v5 4,65 (2. astra-y 4,55) ·
s5 claude-v3 4,45 (2. claude-v4) · s6 astra-y 4,40 (2. astra-x) · s7 claude-v4 4,80.

| Punkt | Ergebnis | Begründung |
|---|---|---|
| Grundstil | **Lagune** – einig | beide Bewerter Platz 1 |
| 2 Erfassen | **claude-v2 mit Element aus v4** – einig | bei beiden v2 und v4 vorn; unsicheres Feld einzeln groß bestätigen, Speichern erst nach Bestätigung, Originalausschnitt zeigen (Astra) |
| 3 Wissen/Menü | **astra-x** „Wörter am eigenen Beleg“ – einig | Claude blind Platz 1, Astra eigene Empfehlung; Leiste bleibt Kern-Leiste (übergroßer Kameraknopf gesperrt) |
| 5 Auswertung | **claude-v4** „Von je 100 €“ – einig | Astra Platz 1, Claude Platz 2 (Claude-Platz-1 v3 hat Kassenbon-Anklang = Sperre); Datenabdeckung „x % offen“ zeigen |
| 7 Ich | **claude-v4** – einig, eingebaut | |
| 1 Depot | offen: astra-y / claude-v4 / astra-x | Runde 3 |
| 4 Position | offen: claude-v5 / astra-y / claude-v2 | Runde 3 |
| 6 Ausschüttungen | offen: astra-y / astra-x / claude-v2 | Runde 3 |

Einwände beider, übernommen: Klappziffern und Kassenbon-Kanten raus (erledigt); „laut Auszug vom …“ statt Kurs-Anschein; erwartete Zahlungen
klar „Schätzung nach Vorjahr – nicht erhalten“; Streuung nur mit Quelle und sichtbarem Anteil „offen“; kein „monatlich kündbar“ beim Jahresabo.

## Runde 3 (15.12.2026, ca. 02:50 UTC) – letzte Runde
Astra `frage-prio-abstimmung-boerse-2` (Bilder `eingabe/design-boerse-abstimmung-3/`, Schlüssel `runde2/r3-schluessel.json`: A/B/C je Bildschirm).

## Eingebaut nach Runde 2 (15.12.2026, Teil 5)
- s3 Wissen nach astra-x: Suche „Begriff nachschlagen“, oben ein Begriff aus der eigenen Abrechnung mit den eigenen Zahlen
  (Ordergebühr der neuesten Kauf-/Verkaufsabrechnung mit Rechnung „Betrag + Gebühr = Summe“, sonst laufende Kosten eines Fonds), darunter alle Begriffe.
- s5 Auswertung nach claude-v4: „Von je 100 € in Ihrem Depot liegen …“ als 100 Punkte (Land/Branche/Anbieter umschaltbar), Anteil ohne Angabe
  hellgrau als „offen“, „Und je 100 € kosten Sie im Jahr …“, Quelle und Stand („laut Ihren Abrechnungen, Stand …“). Kosten-Balken entfallen.
  Streuungsfarben jetzt nur Petrol-Familie (Magenta bleibt allein für „bitte prüfen“).
- s2 Prüfmaske: unsichere Felder (fehlend, nur errechnet, Rechenprobe passt nicht) einzeln groß bestätigen („Stimmt so“ oder Zeile ändern),
  Speichern erst danach; Originalausschnitt als erkannte Zeile des Dokuments („Auf Ihrem Dokument steht: …“).
  Abweichung: Ausschnitt als Text statt Bildausschnitt (Bildausschnitt mit Rahmen aus der Texterkennung später möglich).

Astra `frage-prio-abstimmung-boerse-2` (auf cznay1): **1A · 4B · 6A** = s1 astra-y, s4 astra-y, s6 astra-y.

| Punkt | Ergebnis | Begründung |
|---|---|---|
| 1 Depot | **astra-y** – einig | Claude blind R2 Platz 1, Astra R3 Platz 1 |
| 4 Position | **astra-y** (Patt aufgelöst) | Claude blind R2: claude-v5 4,65 / astra-y 4,55; Astra: astra-y in Entwurf und R3 Platz 1. Regel „höhere Summe beider Bewertungen“ (Rangsumme): astra-y 1+2 vor claude-v5 1+≥2 |
| 6 Ausschüttungen | **astra-y** – einig | Claude blind R2 Platz 1, Astra R3 Platz 1 |

Übernommene Korrekturen (Astra R3): Depot ohne „seit Kauf ±“ je Zeile, Quelle/Zeitraum bei Gebühren und Freistellung, „Freistellungsauftrag“,
„Direkt bezahlte Gebühren“, Link „Auswertung“, dezenter Foto-Zugang. Position: Fragen „Was habe ich?“/„Was habe ich bezahlt?“, Entstehung des
Bestands aus den Käufen mit Gebühr je Kauf, „Wert laut Depotauszug vom …“, Differenz nachrangig und „ohne Ausschüttungen“, keine Renditeprozente,
„ausschüttend“ + bereits ausgezahlte Beträge. Ausschüttungen: Monatsliste (Wertpapier, Datum, netto, Steuer), „Netto gutgeschrieben · Stand …“,
„Aus n erfassten Gutschriften“, Monate nach dem Stichtag „Noch nicht im Auszug“, Jahreswechsel mit Pfeilen, keine Prognose in dieser Ansicht
(Schätzung nach Vorjahr entfällt hier).
