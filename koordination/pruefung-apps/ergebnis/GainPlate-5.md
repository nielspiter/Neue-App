# GainPlate, Runde 5 (28.12.2026)

App-Zweig `claude/gp-0356-auswahl`: `246ff658ec916685492eefdf0c5429091b54aeff`
Prüfzweig `claude/pruef-gainplate5`: `6d2473b7557ed42db43288ce8ffe2dcfa3a7c82f`
Prüflauf 52261071285 (mit Bedien-Test Essenszeit), Fotolauf 52260941011 (voller Satz). Ergebnisse offen.

## Geändert

| Punkt | Lösung | Test |
|---|---|---|
| N6 | `HealthNote` steht bei jeder Antwort auf dem Plan und den drei Ziel-Seiten. „Trifft zu“: ganzer Hinweis. Sonst eine kurze Zeile, ein Tipp öffnet die Frage aus dem Fragebogen. Offene Seiten (Heute, Fortschritt, Abgleich, Grundlage) beobachten die Angabe und rechnen neu | drei Ausgangslagen x zwei neue Angaben, Höhe der Ansicht je Antwort, keine Seite versteckt die Zeile |
| K17 | „nur“ gestrichen, Sprache, Region und zufällige Geräte-Kennung genannt, acht Sprachen. Derselbe Fehler stand unter „Gericht aus Link“ und ist mit behoben | Wörter je Sprache |
| K18 | `-qaAsksWhen YES` schaltet die Frage ein. `UITests/FotoZeitfrageUITests.swift`: Eintragen, Frage, andere Zeit, gestern, Eintragen, Heute unverändert | der Bedien-Test selbst, dazu Buchung am Vortag ohne Oberfläche |
| T2 | Gegenprobe mit Bremse: Tagessumme x6, Wochenleiste x9, alles zusammen x4 müssen über der Grenze liegen. Grenzen nicht angehoben | `testRealSlowdownExceedsTheLimit` |
| Kern | 62617f06e (Norwegen) übernommen | im Kern enthalten |
| `updated` | `ProductCorrection.changedAt` mit `originalName: "updated"`. Das Datum entscheidet nur, welche von mehreren Berichtigungen zu einem Code gilt, und steht in der Sicherung; angezeigt wird es nicht. In der Sicherungsdatei heißt das Feld weiter `updated` | speichern und neu öffnen, alter Speicher, alte Sicherung, kein Feldname wie bei Core Data |

## Geprüft und nicht geprüft

- Lokal: Texte in acht Sprachen (`check_strings.py`: Übersetzungen OK), Syntax der geänderten Swift-Dateien, Wortlaut alter Tests gegen die geänderten Quellen.
- Nicht lokal: Typen, alle Tests, Bedien-Test, Bremse, Aussehen. Unter Linux wurde diesmal nichts übersetzt; an den Rechen-Dateien änderte sich nur ein durchgereichter Wert.
- Der Durchgang über alle Swift-Dateien (nur Syntax) lief in die Zeitgrenze und wurde abgebrochen.
- Der alte Test zu K3 verlangte die Bedingung, die N6 abschafft. Er verlangt jetzt die Zeile ohne Bedingung.

## Grenzen und Offenes

- Bremse: Weniger als etwa das 3- bis 4-Fache (Tagessumme) fällt auch auf dem Apple-Chip nicht auf; das war vorher schon so. Die Vergleichsarbeit liest `Meal.date`. Würde nur dieses Feld langsamer, wüchse die Grenze mit.
- Bedien-Test: nutzt das Beispielfoto, nicht den Bildwähler von iOS. Er läuft nur auf dem Prüfzweig als eigener Schritt, nicht in der normalen CI.
- Körperumbau: Wer mit „Nichts davon“ gestartet ist und später „trifft zu“ angibt, behält das erhöhte Eiweißziel, bis es geändert wird. Der Hinweis rät zur ärztlichen Klärung. Nicht geändert, weil nicht beauftragt; bei Nierenerkrankung wichtig, bitte entscheiden.
- Fotolauf 52220496639 abgebrochen (App-Bau hatte nicht begonnen). Der neue Fotolauf hat den Stand vor `changedAt`; an den Bildern ändert das nichts. Prüflauf 52260940741 war überholt und ist abgebrochen.
- Aus Runde 4 weiter offen: Datenschutzseite veröffentlichen; Kern soll Herkunft und Aufnahmezeit eines Mediathek-Fotos mitgeben; vier leichte Gerichte mit festen Wassermengen. Kein Rezept zu veröffentlichen.
