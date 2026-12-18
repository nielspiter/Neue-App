# Aspekta – Design-Abstimmung (18.12.2026)

Grundlage: `koordination/DESIGN_STANDARD.md` (weiß, Grotesk, ein Akzent, kein KI-Look), `ENTSCHEIDUNGSWEG.md` (Claude entscheidet allein, Astra-Ausfall egal).
Entwürfe: `tools/entwuerfe.py` erzeugt `html/*.html`, `tools/bilder.js` macht daraus `bilder/*.jpg`.
Je Bildschirm 5 Varianten: v1 = Nachzeichnung des Marktführers Co–Star (nur Vergleich, wird nie gebaut), v2–v5 eigene.
Blindprüfung: Claude-Unteragent ohne Vorwissen, Gewichte A Nutzen 25 · B leicht/modern 20 · C menschlich statt KI 15 · D eigenständig 10 · E ehrlicher Ton 20 · F Bedienbarkeit 10.

## Grundstile (`bilder/stile.jpg`, `bilder/stile-horoskop.jpg`)
| Rang | Stil | Akzent | Summe /5 | wann besser |
|---|---|---|---|---|
| **1** | **Mitternacht** | #1B2550 + Sonnenpunkt #FF7A2F | **4,10** | ruhig, erwachsen; passt zum Kamerabild bei Nacht |
| 2 | Dämmerung | #B23A86 Magenta | 4,00 | auffälliger im App Store, stärkster Abstand zu Co–Star; kleine Magenta-Schrift schwächer lesbar |
| 3 | Sternkarte | #2747D9 Kobalt | 3,85 | wenn Linien-Grafiken (Kreis) im Vordergrund stehen |
| 4 | Mondlicht | Schwarz | 3,75 | zu nah an Co–Star |
| 5 | Zenit | #1E88E5 Himmelblau | 3,60 | wirkt wie Baukasten-Standardblau |

Platz 2 und 3 sind fertig im Code (`Sources/Style.swift`, `Stil`, Einstellung `stil.variante` = daemmerung | sternkarte), Fotos `docs/screenshots/Astrologie-9-alt-*.jpg`.

## Bildschirme
| Bildschirm | Platz 1 | Summe | Platz 2 | Übernommene Verbesserungen |
|---|---|---|---|---|
| s1 Heute | **v3 Himmelsuhr** (Mondbogen des Tages, Satz, Tun/Lassen untereinander) | 4,25 | v2 Spalten + Punktstreifen (4,10) | Tagebuch-Streifen klein unter dem Knopf (aus v2), „Teilen“ (aus v5), Zeitstrahl → bleibt „Tiefer schauen“ |
| s2 Horoskop | **v3 Tabelle zuerst** | 4,30 | v4 Drei Pfeiler (4,20) | Drei Pfeiler über der Tabelle (aus v4), Hinweis „Häuser nach Placidus“, kleiner Kreis öffnet groß (v2) |
| s3 Himmel | **v5 Horizont + Liste** als Start, Kamera mit Blatt aus **v3** | 4,40 / 4,35 | v2 Kamera mit Punkten (3,80) | Schließen-Knopf in der Kamera, Auswahl-Knöpfe ≥ 44 pt, „unter dem Horizont“ (v2) |
| s4 Tagebuch | **v4 Muster-Bericht** („x von y“, „kein Muster ist auch ein Ergebnis“) | 4,65 | v2 Streifen + Eintrag (4,30) | Eintrag + Foto-Knopf bleiben (v2); v5 Foto-Raster verworfen (Verlauf nah an verbotener Liste) |
| s5 Bezahlseite | **v3 Tabelle Gratis/Plus** | 4,40 | v4 Test-Zeitleiste (4,30) | Bezahlseite kommt aus dem Kern (`PaywallView` mit `PaywallBenefit` gratis/Plus = Tabelle); Schließen, Wiederherstellen, Bedingungen liefert der Kern |

## Blindtest Gesamtstand (Mitternacht + Platz 1)
- (a) leicht und modern: **ja** (viel Weiß, feine Linien, ein Akzent).
- (b) menschlich oder KI-Standard: **eher menschlich (Grenzfall)** – Himmelsuhr, Horizont-Streifen und „kein Muster“ wirken gestaltet; Pillen-Knöpfe und graue Karten sind Baukasten-nah. Gegenmaßnahme: eigene Zeichen (Himmelsuhr, Horizont-Streifen, Messkreis) tragen die Bildschirme.
- (c) sieht aus wie Co–Star: **nein** (keine Großbuchstaben, keine Schreibmaschine, Begründungen sichtbar).

Hinweis aus der Prüfung, nicht umsetzbar ohne Kern-Änderung: mittlerer runder Knopf der Menüleiste (Kern `TabShell`) – Beschriftung „Tagebuch“ liefert die App bereits (`scanLabel`).
