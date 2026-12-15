# Abstimmung Entwürfe Fassung 2 (leicht und modern) – Homevia

Kriterien A–F (25/20/15/10/20/10 %), E mit Sperre „leicht und modern“ + „kein KI-/Claude-Look“ (SOLL.md 22:55/23:00). Blindtafeln: cznay1
docs/qualitaet/gegenlesen/eingabe/design-vpn/vpn2-*.jpg (Reihenfolge quellen/blind.json). Nachzeichnung NordVPN überall erkannt und letzter Platz.

## Runde 1 (14.12.2026 ca. 23:58) – Claude (Entwurfs-Agenten) und blinder Claude-Zweitprüfer
| Bildschirm | Platz 1 Claude | Platz 1 Zweitprüfer | Mittel (Claude/Zweit) | Stand |
|---|---|---|---|---|
| Start | 2 Ort, Strecke, Zeugnis | 2 (4,80) | 4,80 / 4,80 | einig |
| WLAN | 2 Zeugnis mit Herkunft | 2 (4,40, gleichauf mit 4) | 4,70 / 4,40 | einig |
| Zuhause | 2 Standard-Ziel groß | 2 (4,80) | 4,85 / 4,80 | einig |
| Einrichten | 3 Schritte auf feiner Linie | 3 (4,50) | 4,60 / 4,50 | einig |
| Tagebuch | 2 „11 von 12“ + Wochenlinien | 4 Nach Orten (4,35; 2 = 4,00) | Mittel 2 = 4,40, 4 = 4,40 | Gleichstand → Astra entscheidet |
| Profil | 2 Regeln als Sätze | 5 Verzeichnis (4,55; 2 = 4,15) | Mittel 2 = 4,48, 5 = 4,38 | 2 vorn |
| Bezahlen | 2 Zahlungsplan 9,99 € | 2 (4,80) | 4,85 / 4,80 | einig |

Grundstile: Claude **Klarlicht** · Zweitprüfer **Stillgrau** (3 > 1 > 2; Stillgrau „am nächsten an Cal AI“, Klarlicht „solide, grüner Vollbreiten-Knopf üblich“,
Lagune „Petrol auf Schiefergrau = Baukasten-Look“ → Lagune fällt aus). Blindfrage gesamt: „eher Design-Agentur“.
Bis Astra (frage-design-vpn-v2-1, frage-prio-design-vpn-entwurf-2) bleibt Klarlicht eingebaut; Stillgrau ist gleichwertiger Kandidat für Runde 2.

Verbesserungen des Zweitprüfers (für Runde 2 / Bau übernehmen):
- Start: geschützter Zustand = Variante 3, Pause = Variante 5 (Zustände desselben Bildschirms); Herkunfts-Zusätze kontrastreicher/größer.
- WLAN: Variante 4 als Zustand „Anmeldeseite gefunden“; Mono-Schrift bei „gemessen“ durch Grotesk ersetzen.
- Zuhause: Antwortzeit als große leichte Zahl (aus 4); „Verbinden“ grau, solange nicht erreichbar.
- Einrichten: nachgebaute iOS-Abfrage als „So sieht es gleich aus“ kennzeichnen; QR-Sucher (5) als nächster Schritt.
- Tagebuch: Fußzeile „Nur auf diesem iPhone · Teilen · Löschen“; Reiter „Nach Tagen“ = Variante 3.
- Profil: Kopf „Bei Homevia: nichts“ (aus 4); Auto-Schutz/Notbremse als direkte Schalter.
- Bezahlen: Zahlungsplan größer/kontrastreicher; ein Satz Auto-Schutz-Nutzen darüber.
- Allgemein (KI-Spuren): nicht überall derselbe grüne Pillen-Knopf; Strecke nicht auf jedem Bildschirm.

## Runde 2 – Zwischenstand Claude (15.12. ca. 00:40 Wien, Astra noch in der Warteschlange)
- **Grundstil: Stillgrau** (vorher Klarlicht). Grund: Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12. 23:25) verbietet Grün als Markenfarbe;
  Klarlicht (#0E9F6E) fällt damit aus, Lagune fiel in Runde 1. Stillgrau = Wahl des Zweitprüfers („am nächsten an Cal AI“), Akzent-Familie Schwarz/Monochrom
  (Grafit #17181B), Limette nur als kleiner Punkt „geschützt“, Grün/Rot nur als Status-Ampel. Schrift: iOS-Systemschrift SF Pro statt Fustat (Standard Nr. 1).
- **Tagebuch:** Gleichstand 2 vs 4 aufgelöst als Variante 2 (große Zahl, Ausreißer in Worten, Wochenlinien, Heute/Früher) mit Umschalter „Nach Orten“ aus Variante 4
  (ohne Datenmenge – wird nicht gemessen; stattdessen geschützte Zeit als feine Linie). Fuß „Nur auf diesem iPhone gespeichert · Teilen · Löschen“ (Zweitprüfer).
- **Profil:** Variante 2 mit Kopf „Ich“ groß und leicht + Plus-Stand, Untertitel unter den Schaltern (Auto-Schutz/Notbremse), vertraute WLANs als helle Pillen,
  Datenschutz als schlichter Satz „Bei uns gespeichert: nichts“ (Zweitprüfer aus 4).
- In SwiftUI eingebaut (Commit ab672c8c, Prüflauf). Astra (frage-design-vpn-v2-1, frage-prio-design-vpn-entwurf-2) kann das noch ändern → Runde 3.

## Runde 2 – offen (Astra-Bewertung + Astras eigene Stile/Varianten)

## Runde 2 – Ergebnis (15.12.2026 ca. 02:00 Wien): Claude-Platz-1 gegen Astras 14 Entwürfe (frage-prio-design-vpn-entwurf-2)
Astras HTML: `astra/html/` (Luftlinie = Astras Stil, Stillgrau = unser Stil), Bilder `astra/bilder/` (tafel-*.jpg, r2-<n>.jpg = Blindtafeln X/Y/Z,
Schlüssel `astra/vergleich_schluessel.json`). Werkzeuge `astra/rendern.py`, `astra/render_astra.js`, `astra/vergleich.js`.

**Grundstil bleibt Stillgrau.** Astras drei Stile sind im Stilregister schon vergeben: Luftlinie Petrol (Finmetra, Belego), Höhenluft Azur/Kobalt (Kilovia,
Flug-Tracker), Freiraum Himbeere (Pakuno, Monatsrest). Astras Favorit Luftlinie wurde deshalb nur mit unseren Farben verglichen (alle Tafeln Stillgrau).

Stimmen: Claude = bisheriger Platz 1 · Astra = eigene Matrix (A–F, nur eigene Entwürfe; Blindbewertung frage-design-vpn-v2-1 steht noch aus) ·
blinder Claude-Zweitprüfer (r2-Tafeln, gewichtete Mittel):
| Bildschirm | Claude | Astra | Zweitprüfer (Claude / Astra a / Astra b) | **Platz 1 Runde 2** |
|---|---|---|---|---|
| Start | Start-2 | 1-a (96) | 4,15 / **4,55** / 3,65 | **Astra 1-a** (2 von 3) + „gemessen/vermutet“ aus Start-2, Ziel im Knopf |
| WLAN | WLAN-2 | 2-a (96) | 4,30 / 3,90 / **4,35** | **Claude WLAN-2 bleibt** (kein Mehrheitssieger, Abstand 0,05) + Zustand „Zuerst anmelden / Erneut prüfen“ aus 2-a |
| Zuhause | Zuhause-2 | 3-b (94) | **4,40** / 3,80 / 3,75 | **Claude Zuhause-2 bleibt** (2 von 3) + Satz „Zugangsdaten bleiben auf diesem iPhone, kein Konto“ (3-b) |
| Einrichten | Einrichten-3 | 4-b (96) | 2,85 (Überlappung, nicht baubar) / **4,20** / 4,00 | **Astra 4-a** mit Menüfinder aus 4-b als Schritt 2 |
| Tagebuch | Tagebuch-2 | 5-a (96) | 3,50 (durchgefallen: „11 von 12 geschützt“ verspricht zu viel, Widerspruch Railjet) / **4,20** / 4,15 | **Astra 5-a** + Tageswechsler/Zeitleiste und Satz „zeigt nicht deine gesamte Internetnutzung“ aus 5-b |
| Profil | Profil-2 | 6-a (96) | 3,60 (KI-Look-Verdacht bei 6-b, nicht bei uns) / **4,65** / 3,55 | **Astra 6-a** + Notbremse-Zeile, Satz wann Auto-Schutz nicht greift |
| Bezahlen | Bezahlen-2 | 7-a (96) | 3,55 (durchgefallen: „nur Ihr eigener Router sieht den Verkehr“ ist falsch) / 4,15 / **4,65** | **Astra 7-b** (Mittel Zweit+Astra 4,60 vs 4,48) + „Bleibt gratis / Plus gibt dazu“ aus 7-a, „Zahlung über Apple · Familienfreigabe“ |

Querschnitt: Menüleiste mit vier Symbolen bleibt (robuster bei großer Schrift / 8 Sprachen als Astras drei Wörter). Anrede einheitlich „du“.
Blindfrage gesamt: „eher Design-Studio“ (viel Weißraum, dünne große Titel, ehrliche Herkunfts-Hinweise). Ehrlichkeit vor Glanz: Datenmengen (MB) aus Astras
Tagebuch entfallen (iOS liefert sie für das eingebaute VPN nicht) – stattdessen Dauer.
Runde 3 nur, falls Astras Blindbewertung (frage-design-vpn-v2-1) ein anderes Bild ergibt. Platz 1 wird ohne Rückfrage eingebaut (Vorab-Zusage 18:15).

## Runde 3 – Abschluss (15.12.2026 ca. 02:55 Wien): Astras Blindbewertung frage-design-vpn-v2-1 (nur Claude-Varianten, Tafeln vpn2-*)
Entschlüsselt über quellen/blind.json: Start E = Start-2, WLAN D = WLAN-2, Zuhause E = Zuhause-2, Einrichten D = Einrichten-2 (dann A = 5 QR-Sucher),
Tagebuch D = Tagebuch-2, Profil E = Profil-5 (Verzeichnis), Bezahlen E = Bezahlen-4. Grundstil: Stil 3 **Stillgrau** Rang 1, „keine weitere Stilfindungsrunde“.
NordVPN-Nachzeichnung überall erkannt.

**Endgültig (keine Runde 4):** Stillgrau; WLAN-2 und Zuhause-2 (Claude, von Astra blind bestätigt); Start Astra 1-a (Zweitprüfer direkt gegen Start-2, und
Astras Einwand M1 „Startseite übererklärt“ spricht für die knappere 1-a); Einrichten Astra 4-a + Menüfinder (deckt Astras „Anleitung D → Scanner A“, WireGuard
später als empfohlener Weg); Tagebuch Astra 5-a (Zweitprüfer ließ Tagebuch-2 wegen „11 von 12 geschützt“ durchfallen, Astra M4 gleicher Einwand);
Profil Astra 6-a (= Astras eigene Forderungen „Einstellungen“ statt „Ich“, direkte Schalter); Bezahlen Astra 7-b.
**Pflicht-Nacharbeit aus Astras Einwänden (H1, H2, H7, M4, M6, M7, M10, N2):** alle Sicherheits- und Datenschutzsätze nach Astras Tabelle 4.4 ersetzen
(„Der VPN-Tunnel ist aus. Deine Verbindung läuft direkt über dieses WLAN.“ statt „ungeschützt“; „Bisher keine Anmeldeseite erkannt“; „Der VPN-Tunnel endet an deinem
eigenen Router“; „Dein Tagebuch wird lokal auf diesem iPhone gespeichert“; „In nicht vertrauten WLANs automatisch verbinden“), Preis nur aus StoreKit,
Familienfreigabe nur wenn eingerichtet, keine unbelegten Zeit-/Leistungsangaben. Notbremse nicht als Garantie formulieren (H3).
