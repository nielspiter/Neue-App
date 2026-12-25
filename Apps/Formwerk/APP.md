# Formwerk (Arbeitsname)

**Zweck:** Körper-Verlauf mit Fotos: alle paar Wochen ein Foto in gleicher Haltung, die eigene Körperlinie aller Check-ins
übereinander, auf Wunsch eine KI-Schätzung (Körperfett als Spanne, Muskelgruppen in Worten, Trainings-Schwerpunkte).

**Zielgruppe:** Erwachsene, die Krafttraining machen und sehen wollen, ob es wirkt. Sprachen: de, en, fr, es, it, pt, nl, pl.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.formwerk` |
| Proxy-ID | `physique` (`proxy/src/recipes/physique.ts`) |
| Abos | `formwerk.premium.yearly` (Vorschlag 39,99 €, 7 Tage gratis), `formwerk.premium.monthly` (9,99 €), kein Wochenabo |
| Gratis | 2 KI-Auswertungen; ohne Grenze: Fotos ohne KI speichern, ältere Fotos einlesen, Vergleich, Körperlinie, Export |
| Aufbau | eigene flache Menüleiste mit 4 Plätzen, Knopf für die Kamera im Inhalt, „Plan, dann App“ |
| Farben | Grund `#F5F7FA`, Schrift `#0E1116`, eine Aktionsfarbe `#3D3DF5` (dunkel aufgehellt), keine Verläufe, keine Karten |
| Bildmotiv | Körperlinie auf einem Maßband: 12 Wochen, Körperfett-Spanne und Zeitleiste sind Maßbänder, die Trainingswoche ist eine Strichliste |
| Symbol | `icon_motif.py` zeichnet App-Symbol und Willkommensbild aus derselben Linie wie `ExampleBody.swift` |

## Eigener Nutzen
- **Körperlinie:** Außenlinie des Körpers, auf dem iPhone mit Apples Personen-Erkennung (Vision) berechnet (`Outline.swift`,
  `OutlineVision.swift`). Alle Check-ins liegen gleich groß übereinander.
- **Maße nur bei gleicher Aufnahme:** Schultern und Taille in Prozent zur Körperhöhe. Weichen Haltung, Neigung, Abstand
  oder Armhaltung ab, nennt die App den Grund und zeigt keine Zahl. Unter 2 % gilt als gleich.
- **Zeitleiste im Vergleich:** Am Punkt ziehen, und die Linie wandert von Foto zu Foto. Zwischenstände sind als gerechnet
  beschriftet, nach dem Loslassen rastet der Punkt am nächsten Foto ein (`LineMorph`, `LineTimeline`).
- **Prüfung gleich nach der Aufnahme:** Passt das Foto zum letzten? Sonst steht der Grund da, solange das iPhone noch
  aufgebaut ist (`ShotCheck`, nur auf dem iPhone).
- **Eigene Kamera:** letztes Foto durchscheinend mit seiner Körperlinie als Schablone, Selbstauslöser 3 oder 10 Sekunden mit Lampen-Blinken.
- **Ältere Fotos einlesen** mit dem Aufnahmedatum aus dem Bild, ohne KI und gratis.
- Vergleich als Linie, mit Schieber oder zwei Fotos; Fotos werden automatisch auf gleiche Größe gebracht.
- Gewicht und Taille (Maßband) von Hand, Training abhaken und zurücknehmen, 12-Wochen-Termine,
  danach auf Wunsch die nächsten 12 Wochen.

## Schutz
- Fotos liegen als Dateien im App-Ordner `CheckInFotos` (Dateischutz „vollständig“: gesperrt, solange das iPhone gesperrt
  ist), nicht in der Mediathek und nicht in der iPhone-Sicherung (Schalter im Profil). Datenbank im gesperrten Ordner `Verlauf`.
- App-Umschalter zeigt nie ein Foto; freiwillige Sperre mit Face ID oder Code.
- Löschen entfernt Eintrag, Fotodateien, Zwischenspeicher der KI-Antworten und Zwischendateien.
- Alterstor: Der Kern fragt nur das Jahr. Die App verlangt 19 Kalenderjahre, damit niemand noch 17 ist. Die KI lehnt Fotos
  ab, auf denen jemand minderjährig wirken könnte.
- Körperfett nur als Spanne (mindestens 4 Punkte breit), ganz ausblendbar. Keine Note für den Körper, kein Vergleich mit
  anderen, keine Diäten, keine Gesundheitsversprechen.
- Entwicklung von Muskelgruppen und Körperfett nennt die App nur, wenn beide Fotos gleich aufgenommen sind.
- „Zahlen ausblenden“ blendet Körperfett, Gewicht, Maßband, Eiweiß-Menge und gemessene Unterschiede aus.
- Listen zeigen die gezeichnete Linie statt des Körperfotos.
- Keine Aussagen zur Körperhaltung (das macht Haltungscheck); das Feld `posture` der KI wird nicht angezeigt.
- Fett-Ziele werden bei niedrigem BMI oder „belastet mich sehr“ zu „Fit bleiben“ (`effectiveGoal`), auch gegenüber der KI.
- Kein Abnehm-Rat bei niedrigem BMI (< 18,5) oder sehr niedriger Schätzung; Hilfe-Karte statt Definitions-Tipps.
- Check-in nach weniger als 3 Tagen: freundliche Rückfrage.

## Braucht Inhaber
- **Foto mit Rechten:** Beispiele sind gezeichnete, neutrale Flächen (`ExampleBody.swift`), kein echter Mensch. Für den
  App Store wäre ein echtes Foto mit schriftlicher Freigabe besser.
- Name und Anschrift in `docs/formwerk/privacy.html`.
- Altersfreigabe 18+ in App Store Connect; Datenschutz-Angaben: Fotos und Gesundheit (Größe, Gewicht), nicht mit der Person verknüpft.
- Rechtliche Prüfung der Einwilligung (Körperfotos, DSGVO Art. 9) und Markenrecherche zum Namen.

## Datenblatt: was das iPhone verlässt

Stand 2026-12-22. Nur nach der Zustimmungs-Seite und nur, wenn der Nutzer „Auswerten“ wählt.

| Feld | Warum | Wann | An wen |
| --- | --- | --- | --- |
| Foto (1 bis 3) | neu gerechnet, höchstens 1280 Pixel, ohne Ort und Kameradaten (`ImagePrep.swift` im Kern) | bei jeder Auswertung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) |
| App-Kennung, Sprache, Region | Sprache der Antwort | bei jeder Auswertung | wie oben |
| Geräte-Kennung (X-Device-Id) | zufällig, ohne Personenbezug, nur für die Begrenzung der Anfragen | bei jeder Auswertung | nur Vermittler |
| Geschlecht, Alter, Größe, Gewicht | Körperfett-Spanne | bei jeder Auswertung | wie oben |
| Ziel und Trainingserfahrung | Schwerpunkte und Übungen | bei jeder Auswertung | wie oben |
| „Zahlen ausblenden“ | Texte ohne Körperfett-Bezug | wenn eingestellt | wie oben |
| Ergänzung des Nutzers (Freitext) | neue Einschätzung | nur wenn eingetragen | wie oben |

Nie gesendet: Körperlinie und ihre Maße, Taille, Verlauf, frühere Ergebnisse, eingelesene und ohne KI gespeicherte Fotos,
Antwort zum Körperbild, Name.

## Was auf dem iPhone liegt
Fotos, Körperlinien, KI-Ergebnisse, Gewicht, Taille, Training, Plan mit Fragebogen-Antworten, Abzeichen, Einstellungen.
KI-Antworten zusätzlich im Zwischenspeicher des Kerns (nur Text); nach 14 Tagen beim nächsten Start gelöscht.
Prüfung am gebauten Stand (Netzwerk mitschneiden, Dateischutz am echten iPhone) steht aus.
