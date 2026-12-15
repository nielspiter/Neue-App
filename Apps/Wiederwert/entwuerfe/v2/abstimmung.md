# Etikami – Design v2 nach koordination/DESIGN_STANDARD.md (15.12.2026)

Entwürfe: `gen_v2.py` → `html/`, Bilder `node render_v2.js` → `bilder/` (stil-1..3, bildschirm-1..6). Aufbau = Sieger der Runden 1+2.
Stil 1 „Stufen“ (Blattgrün #1A7F37, Karten auf #F6F7F9, Stufenbalken) · Stil 2 „Haarlinie“ (Orchidee #B5179E, Weiß, Ringe) · Stil 3 „Tönung“ (Grün-Tönung, schwarzer Knopf).
Akzent: Smaragd #0E9F6E verworfen (fast gleich Zapuno #0A9A63, dort früher reserviert). Kandidaten im Stilregister reserviert.

## Claude-Unter-Agent (blind, 15.12. ca. 02:40 UTC)
| Stil | leicht | Studio/KI | verwechselbar | Ergebnis | Summe |
|---|---|---|---|---|---:|
| 1 Blattgrün | ja | KI-Standard | ja (Kleinanzeigen-Grün, GitHub-Grün, nah Signalgrün/Jade) | durchgefallen | 3,85 |
| 2 Orchidee | ja | knapp menschlich | knapp nein | **besteht** | **3,95** |
| 3 Tönung | ja | KI-Standard (nah Cal AI) | ja (Schwarz bei mehreren Apps) | durchgefallen | 3,85 |

Beste je Bildschirm: Stil 1 bei Start, Fotos, Inserate, Inserat, Veröffentlichen (Karten); Profil Stil 2 (Abschnittstitel statt grauer Mini-Etiketten).
Platz 1: **Orchidee mit dem Kartenaufbau aus Stil 1**. Verbesserungen: (1) weiße Karten Radius 20 + Linie #E6E8EC auf #F4F5F7; (2) Ringe → Balken
oder „3 von 4 Angaben“, bereit = Häkchen; (3) keine rosa Flächen, je Bildschirm nur EIN gefüllter Orchidee-Knopf, Nebenaktionen Umriss/getönt;
(4) Farben trennen: bereit/online dunkel mit Häkchen, Orchidee nur Aktionen, Orange #C2410C nur „fehlt“; (5) Hinweise ≥ 15 pt in #5B6270,
Bezeichnung/Wert bei großer Schrift untereinander, lange Sprachen testen.

## Astra
Auftrag `frage-prio-design-etikami-v2-1` (cznay1, eingereiht 15.12. ca. 02:30 UTC, Eingabe `docs/qualitaet/gegenlesen/eingabe/design-etikami-v2*`). Ergebnis folgt hier.
Vorläufig (Regel 22:00: bis Einigung gilt der Claude-Platz-1): Orchidee + Karten (Stil 1-Aufbau) + 5 Verbesserungen.

## Umsetzung der 5 Verbesserungen (Stand 15.12.)
- (4) teilweise: Preis in der Stapel-Zeile rechts als große gerundete Zahl in Schriftfarbe statt Akzent (`SurfaceStackRow`).
- (5) Hinweise ≥ 15 pt: steht gegen die feste Regel „vier Textrollen“ (Titel 34, Kennzahl 32, Inhalt 17, Zusatz 13; Test `testNewSurfacePagesUseOnlyTextRoles`,
  Leitfaden Frage 15). Nicht umgesetzt; der Zusatz wächst mit der eingestellten Schriftgröße. Frage an Astra-Runde mitnehmen.
- (1)–(3) folgen nach Astras Stimme.
