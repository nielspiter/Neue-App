# Aspekta – Astro-Tagebuch (Projekt „astrologie“)

Ordner `Apps/Astrologie`, Projekt/Schema `Astrologie` (so findet die CI die App), Ziel/Modul `Aspekta`, Bundle `com.nielspiter.aspekta`,
App-ID `astrologie`, Abos `astrologie.premium.yearly` / `astrologie.premium.monthly` (Beispielpreise 34,99 € / 4,99 €, 7 Tage gratis).
Proxy-Rezept `proxy/src/recipes/astrologie.ts` (nur Tagebuch-Foto → Stichworte, Szene, Stimmungs-Vermutung, ein Satz).

## Menü
Heute · Horoskop · [Tagebuch-Foto] · Himmel · Profil

## Aufbau-Variante (docs/VARIANTEN.md, Welle 3)
| Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dock | counter | rows | mittig | planThenMain (Plan-Seite = Geburtsdaten) | timeline | rings | none | timeline | outlined | capsule, solid | plain | rounded, semibold |
Abstand (gezählt 15.12.2026): Briefklar 7, Mitklage 8, Bibel 7, Grünteller ≥ 8 Punkte.

## Datenblatt
| Daten | Verlässt das iPhone? | Wann, an wen | Zweck |
|---|---|---|---|
| Geburtsdatum, -zeit, -ort, Name | nein | – | Berechnung auf dem Gerät (Sources/Astro) |
| Ortssuche (Suchwort) | ja | bei der Eingabe, an Apple (MKLocalSearch) | Koordinaten + Zeitzone |
| Tagebuch-Foto (verkleinert) | ja, mit Zustimmung (3 gratis, danach Plus) | beim Tagebuch-Foto, Proxy → KI, nichts gespeichert | Stichworte/Stimmung |
| Tagebuch-Satz, Stimmung, Transite | nein | – | Muster-Bericht auf dem Gerät |
| Kamera-Bild Himmel, Lage-Sensoren, Standort | nein | – | Himmel-Ansicht |
| Vergleichs-Personen | nein | – | Synastrie auf dem Gerät |

## Schutz
Altersgrenze 16+ (Kern), Hinweis „Unterhaltung und Selbstbeobachtung, keine Wissenschaft“ (Heute + Profil), Hilfe-Hinweis bei belastenden
Worten im Tagebuch-Satz oder Foto (findahelpline.com), keine Aussagen zu Gesundheit, Geld, Tod, Trennung (Texte + Rezept).

## Texte
`texte/de_en.py` (DE + EN) und `texte/<sprache>.json` (fr es it pt nl pl) → `python3 Apps/Astrologie/texte/build.py`.
