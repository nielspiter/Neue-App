# Bewertung Entwürfe v3 (Projektstandard Design) · 14.12.2026

Aufbau je Bildschirm = Einigung mit Astra Runde 1 (`../abstimmung.md`). Geprüft wird der Grundstil nach DESIGN_STANDARD §4.
Automatische Prüfung (`pruefung.py`): alle 3 Stile bestanden (Grund Weiß/kühles Grau, kein Braun/Ocker-Akzent, keine Serifen).

## Runde 1 (Claude-Unter-Agent, blind)
Alle drei „KI-Standard“ (2×2-Kacheln, schwebende Kamera-Taste, Ring im Profil, Tönungs-Zweitknöpfe, doppeltes Foto, „1 Fragen“).
Punkte: Galerie 3,50 · Auktionslicht 3,30 · Kobalt 3,10. Vorschlag „Serifen für Titel“ abgelehnt (Standard §1/§3 verbietet Serifen-Titel).

## Runde 2 (neuer Unter-Agent, blind) nach Umbau
Umbau: Losnummer je Stück, Objekte auf Studio-Grau, Start mit großem letzten Fund statt Kacheln, Werkzeuge als Textzeilen, Kamera als normaler
Reiter, Ergebnis mit Klartext-Urteil „Standpreis 60 € – unter der Spanne“, Sicherheit als 3-Stufen-Balken mit Wort, Profil Satz + Balken,
Aufnahme mit Miniaturen der 4 Schritte, Nebentext dunkler/größer.

| Stil | (a) leicht/modern | (b) menschlich? | (c) ähnelt App? | A | B | C | D | E | F | Summe |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Auktionslicht (Orange) | ja | Studio | nein | 5 | 3 | 5 | 4 | 3 | 4 | **4,00** |
| Galerie (Schwarz) | ja | handgemacht, aber Cal-AI-Nachbau | ja (Cal AI) | 4 | 5 | 5 | 4 | 2 | 4 | 3,95 |
| Kobalt | austauschbar | eher KI-Standard | ja (Banking) | 4 | 4 | 5 | 4 | 1 | 4 | 3,55 |

Nur **Auktionslicht** besteht §4 (ja / menschlich / nein). Zusätzlich: Schwarz/Grafit ist schon von Homevia (VPN) belegt → Doppelung vermieden.

## Runde 3 (Verbesserungen für Platz 1, umgesetzt)
Orange #FF5A1F → **#E5470F** (Weiß darauf ≥ 4,5:1 für Knopfschrift), Preise in Inter/SF ohne Ziffern-Luft („80–140 €“), Nebentext #4B5058 ≥ 14 pt,
Losnummer als kleine Auktionsmarke, Kamera-Reiter als Kreis mit Ring (nicht Cal-AI-Pille), Zeile „Schätzung aus 1 Foto, kein Gutachten“,
kein doppeltes Foto. Große Schrift: Ergebnis-Knöpfe stapeln, Reiter scrollen (beim Bau).

**Claude-Platz 1: Auktionslicht** (vorläufig, Astra `frage-prio-design-fundwert-v2-1` läuft; Astra entwirft dort auch 3 eigene Stile).
Bis zur Astra-Antwort wird Auktionslicht gebaut (Auftrag 22:00/23:25: nie warten, Platz 1 ohne Rückfrage).

## Astra Runde 1 (`astra/antwort-runde1.md`, 0,76 $; sah Runde-2-Bilder mit altem Orange #FF5A1F)
Blindtest: Galerie ja/menschlich/ähnlich (Homevia, Cal AI) · Kobalt ja/KI-Standard/nein · Auktionslicht nein (Kontrast)/menschlich/nein → keiner besteht.
Punkte: Galerie 3,55 · Kobalt 3,35 · Auktionslicht 3,35. Astra-eigene Stile: **Wertklammer** (Kobalt #2049CE, Spanne in offenen Klammern, Klammer-Logo) 3,90,
Nahsicht (Gelb) 3,55, Gegenprobe (Lila-Pink) 3,45. Astra-Platz 1: **Wertklammer**; Kritik: drei Farbvarianten statt Stile, Losnummer/Balken in allen,
„Fairer Kauf“ zu weit, „Foto 1 von 4“ wirkt wie Pflicht, Gratis-Balken missverständlich, Speicher-Aussage widersprüchlich.

## Stellungnahme Claude / Runde 2 (`gen2.py` → `jpg2/`)
Wertklammer übernommen (macht „Spanne statt Preis“ zur Marke, stärker als Losnummer). Strittig nur die Akzentfarbe: Claude-Prüfer nannte Kobalt 2× „Banking-Standard“.
Runde 2: Wertklammer Kobalt #2049CE (Astra) · Wertklammer Orange #CC3F0B (Claude, Weiß darauf 4,9:1) · Galerie als Kontrolle; alle mit Astras 5 Verbesserungen und
absichtlich unaufgeräumten Handyfotos. Astra-Zeile `frage-prio-design-fundwert-v2-2`, Claude-Blindtest Runde 4 läuft.

## Runde 4 Claude-Prüfer (blind, neue Tafeln `jpg2/`)
| Stil | (a) | (b) | (c) | A | B | C | D | E | F | Summe |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Wertklammer Orange** | ja | Studio | nein | 4 | 4 | 5 | 5 | 4 | 3 | **4,15** |
| Wertklammer Kobalt | ja | eher Studio, Blau = KI-Standard | ja (Fintech: N26, Revolut) | 4 | 4 | 5 | 5 | 3 | 3 | 3,95 |
| Galerie (Kontrolle) | ja | Losnummer menschlich, Schwarz = Cal-AI-Look | ja (Cal AI) | 4 | 4 | 5 | 5 | 2 | 4 | 3,85 |
Hinweise: Klammern nur an Hauptstellen (Ergebnis, Sammlungs-Summe, Start-Karte), klein ohne Klammer; Zahlen Regular statt Light; Orange-Text ≥ 4,5:1;
Sicherheit als Bildzeichen; Foto-Reiter/„Fragen“-Doppelbedeutung; Logo „[-]“ wirkt wie Minus → App-Symbol bleibt das messende E.

**Claude-Platz 1: Wertklammer Orange (#CC3F0B)** → eingebaut (15.12. ca. 02:30 Wien): `WertKlammer`/`KlammerPaar` in `Inventar.swift`, Ergebnis/Detail groß,
Start-Karte und Sammlungs-Summe mit Klammer, Listen ohne; `InvFont.wert` Regular; App-Symbol/AccentColor #CC3F0B. Astra Runde 2 (`frage-prio-design-fundwert-v2-2`)
entscheidet Kobalt ⇄ Orange mit; bei Astra „Kobalt“ → Runde 3 (letzte), sonst einig.

## Astra Runde 2 (`astra/antwort-runde2.md`) – **EINIG: Wertklammer Orange #CC3F0B**
Astra: Orange 4,35 · Kobalt 4,15 · Galerie dahinter. „Claude hatte mit der wärmeren Farbrichtung recht … Wertklammer Orange: einig. Keine vierte Stilrunde.“
Verbindliche Regel: ein adaptives Bauteil; Vorrang Betrag → Lesbarkeit → Spanne → Klammer; „[ 80–140 € ]“ → ohne Klammer → zweizeilig „von/bis“;
VoiceOver „Geschätzter Wert: 80 bis 140 Euro“; Klammer in Fragen entfernen; Losnummern entfallen; Galerie und Kobalt nicht weiterverfolgen.
Umgesetzt 15.12. ca. 03:30 Wien: `WertKlammer(estimate:)` mit `ViewThatFits`, Texte `inv.value.from/to/a11y` in 8 Sprachen, Losmarke aus Start/Fragen entfernt.
Offen (Astra 3–5): Zusatzfoto-Hinweis je Objektart (Kern-Aufnahme), KI-Antworten ohne unbelegte Preisgrenzen (Proxy-Rezept prüfen),
Datenschutztext gegen tatsächlichen Datenfluss prüfen (KI-Anbieter-Aufbewahrung!) – keine Aussage „nicht gespeichert“ ohne Beleg.
