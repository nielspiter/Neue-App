# Aspekta – Astro-Tagebuch (Projekt „astrologie“)

Ordner `Apps/Astrologie`, Projekt/Schema `Astrologie` (so findet die CI die App), Ziel/Modul `Aspekta`, Bundle `com.nielspiter.aspekta`,
App-ID `astrologie`, Abos `astrologie.premium.yearly` / `astrologie.premium.monthly` (Beispielpreise 34,99 € / 4,99 €, 7 Tage gratis).
Proxy-Rezept `proxy/src/recipes/astrologie.ts` (nur Tagebuch-Foto → Stichworte, Szene, Stimmungs-Vermutung, ein Satz).

## Menü
Heute · Horoskop · Tagebuch · Himmel · Profil (normale Leiste ohne Mittelknopf, Design-Prüfung D2)

## Aufbau-Variante (docs/VARIANTEN.md, Welle 3)
| Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| classic (ohne Kamera-Knopf) | counter | rows | mittig | planThenMain (Plan-Seite = Geburtsdaten) | comparison | rings | none | timeline | outlined | capsule, solid | grouped (App-Seiten #F5F7FB) | Systemschrift, semibold |
Abstand (gezählt 15.12.2026): Briefklar 7, Mitklage 8, Bibel 7, Grünteller ≥ 8 Punkte.

## Datenblatt
| Daten | Verlässt das iPhone? | Wann, an wen | Zweck |
|---|---|---|---|
| Geburtsdatum, -zeit, -ort, Name | nein | – | Berechnung auf dem Gerät (Sources/Astro) |
| Ortssuche (Suchwort; gewählter Ort nur, wenn Apple keine Zeitzone mitliefert) | ja | bei der Eingabe, an Apple (MKLocalSearch, CLGeocoder) | Koordinaten + Zeitzone |
| Tagebuch-Foto (verkleinert) | ja, mit Zustimmung (3 gratis, danach Plus) | beim Tagebuch-Foto, Proxy → KI, nichts gespeichert | Stichworte/Stimmung |
| Tagebuch-Satz, Stimmung, Transite | nein | – | Muster-Bericht auf dem Gerät |
| Kamera-Bild Himmel, Lage-Sensoren | nein | – | Himmel-Ansicht (nicht gespeichert) |
| Standort | nein | – | Himmel und Himmelsbogen; auf 0,1° gerundet auf dem iPhone gemerkt, „Alle Daten löschen“ entfernt ihn |
| Vergleichs-Personen | nein | – | Synastrie auf dem Gerät |

## Schutz
Altersgrenze 16+ (geprüft am eingegebenen Geburtsdatum), Hinweis „Unterhaltung und Selbstbeobachtung, keine Wissenschaft“ (Heute + Profil), Hilfe-Hinweis bei belastenden
Worten im Tagebuch-Satz oder Foto (findahelpline.com), keine Aussagen zu Gesundheit, Geld, Tod, Trennung (Texte + Rezept).

## Texte
`texte/de_en.py` (DE + EN) und `texte/<sprache>.json` (fr es it pt nl pl) → `python3 Apps/Astrologie/texte/build.py`.

## Rechnung und Genauigkeit
`Sources/Astro`: Planeten aus gekürzten VSOP87-Reihen, Mond nach Brown (Reihen aus Astronomy Engine, MIT, `Resources/Lizenzen.txt`), scheinbare Orte mit
Lichtlaufzeit, Aberration, Nutation. Gegen Swiss Ephemeris (nur Prüfwerkzeug, AGPL, nicht in der App), 3000 Zufallszeitpunkte 1920–2050:
alle Planeten ≤ 0,006°, Pluto ≤ 0,017°, Mond ≤ 0,003°, Aszendent und Häuser ≤ 0,001°. Auf-/Untergang Sonne und Mond: ≤ 12 s bis 60° Breite,
≤ 90 s bis 80°; in Polarnähe fehlten 2 von 550 Sonnen-Ereignissen, bei denen die Sonne den Horizont nur streift. Nachrechnen: `tools/pruefung/`, feste Werte in `Tests/ReferenzWerte.swift`.
Muster-Bericht: Zufallsprobe gegen den stärksten Zufallsfund über alle Transite; Fehlalarm bei Zufallsstimmung gemessen 0–3,5 % (14–120 Tage),
bei träger Stimmung 1–7,5 %. Ein deutliches echtes Muster wird nach 28 Tagen in rund 34 %, nach 60 in 71 %, nach 120 in 95 % der Fälle erkannt.
