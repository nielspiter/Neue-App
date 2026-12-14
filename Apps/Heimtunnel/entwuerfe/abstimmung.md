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
