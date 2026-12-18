# Pictolex – Vorstellung (Ordner Wortfang)

Stand 18.12.2026 · Testversion: fertig gebaut, Upload zu TestFlight wartet nur auf den App-Eintrag bei Apple (Frage `sprachen-appstore-eintrag`) ·
Begründung je Bildschirm mit Alternativen: `BEGRUENDUNG.md` · Entscheidungsweg: `koordination/entscheidungen/sprachen.md` (Zweig `claude/project-thread-cznay1`).

## Was die App kann
- **Der eigene Alltag wird zum Sprachkurs:** Küche, Speisekarte, Bahnhofsschild fotografieren → Pictolex setzt die Wörter als Marken direkt aufs Foto,
  mit Artikel, Mehrzahl, Beispielsatz und Aussprache. Jedes Foto wird eine „Szene“.
- **Jedes Wort prüfbar:** unsichere Wörter sind markiert („bitte prüfen“), jedes Wort lässt sich ändern oder löschen, bevor es geübt wird.
- **Tagesrunde in 3–5 Minuten:** Bild → Wort, Hören, Satz legen, Paare, Tippen, Nachsprechen (Spracherkennung auf dem iPhone).
- **Merktreppe statt Punkten:** Wörter steigen über fünf Stufen (1 – 3 – 7 – 14 – 30 Tage); oben sitzt das Wort.
- **Ohne Strafe:** keine Energie, keine Herzen, keine Sperre, keine Werbung, kein Konto. Ein Fehler heißt nur: das Wort kommt früher wieder.
  Serie mit einem freien Tag pro Woche.
- **Startpaket:** 12 Alltagsszenen je Lernsprache (Café, Bahnhof, Arzt …) – die App trägt vom ersten Tag an, auch ohne Kamera.
- **Reise-Modus:** Reisedatum eintragen → bis 60 Tage vorher kommen Wörter aus Reise-Szenen zuerst; der Start zählt die Tage.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) als Oberfläche und als Lernsprache, Sprachwahl in der App.
- **Datenschutz:** nur das aufgenommene Foto (verkleinert) geht zur Auswertung an den KI-Dienst, mit Zustimmung vorher; alles andere bleibt auf dem iPhone.

## Wichtigste Entscheidungen (alle umkehrbar, Alternativen in `BEGRUENDUNG.md`)
| Thema | Entscheidung | Grund in einem Satz |
|---|---|---|
| Vorbild | Duolingo für den vertrauten Ablauf (Runde, Serie, Menü unten), eigener Inhalt | Branchenführer, aber seine Hauptklagen (Energie-Sperre, Lehrbuch-Wörter) sind unser Vorsprung |
| Name | Pictolex | in allen 8 Sprachen aussprechbar, von Claude und Astra gewählt |
| Aussehen | „Mohn leicht“: hell, Systemschrift, schwarze Pillen-Taste, eine Akzentfarbe Mohnrot | Ihr Projektstandard Design vom 14.12.; Rot heißt bei uns nie „falsch“ (falsch = ruhiges Graphit) |
| Symbol | Sucher-Ecken mit mohnroter Wort-Marke | zeigt die Kernhandlung „Ding fotografieren → Wort bekommen“ |
| Start | Tagesrunde oben, Merktreppe, eigene Szenen, Reise | ein Tipp bis zur Runde, zwei eigene Markenzeichen |
| Preis | Startpaket, Tagesrunde und 3 Fotos gratis; Plus 49,99 €/Jahr oder 8,99 €/Monat, 7 Tage gratis | deutlich unter Duolingo Super und Babbel, kein Wochenabo |

## Was als Alternative bereitliegt
- Farbe Blau oder Schwarz statt Mohnrot: ein Schalter (`-stil blau` / `-stil tinte`), Bilder in `docs/screenshots/Wortfang-a-*.jpg`.
- Je Bildschirm die zwei nächstbesten Aufbau-Varianten als Bild (`entwuerfe/bilder/`, `entwuerfe/astra/`, Farbproben `entwuerfe/v2/`).

## Was noch bei Ihnen liegt (`koordination/FUER_NIELS_AM_ENDE.md`)
App-Eintrag in App Store Connect (3 Minuten, blockiert TestFlight), Abo-Preise anlegen, Markenprüfung „Pictolex“, Angaben für Datenschutz-/Hilfeseite,
Muttersprachler-Prüfung PT/NL/PL, Einreichen bei Apple.
