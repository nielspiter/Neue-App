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
- Körperumbau und Eiweiß: erledigt, siehe Nachtrag.
- Fotolauf 52220496639 abgebrochen (App-Bau hatte nicht begonnen). Der neue Fotolauf hat den Stand vor `changedAt`; an den Bildern ändert das nichts. Prüflauf 52260940741 war überholt und ist abgebrochen.
- Aus Runde 4 weiter offen: Datenschutzseite veröffentlichen; Kern soll Herkunft und Aufnahmezeit eines Mediathek-Fotos mitgeben; vier leichte Gerichte mit festen Wassermengen. Kein Rezept zu veröffentlichen.

# Nachtrag: Gesundheits-Angabe und Eiweiß (N7), T3, T4

App-Zweig: `ac7c68f8e9fa4b0b25451eb01df4daafa34b93e0`
Prüfzweig: `88f158c831e9a4c4179ec124b56fce07ee5f6f79`
Prüflauf 52263935546, Ergebnis offen. Er ersetzt 52261071285, dessen App-Bau noch nicht begonnen hatte. Fotolauf 52260941011 läuft weiter, zeigt aber den Stand vor diesem Nachtrag.

| Punkt | Lösung | Test |
|---|---|---|
| N7, eine Angabe | `HealthAnswer` schreibt App-Schlüssel und Fragebogen-Antworten zusammen. Widersprechen sie sich beim Start oder nach dem Einlesen einer Sicherung, gilt „trifft zu“. „Angabe ändern“ beim Abnehmen löscht die alte Angabe nicht mehr | jede Angabe x fünf Wege (Angaben ändern, Neu berechnen, Begrüßung noch einmal, Sicherung, Neustart), widersprüchliche alte Stände |
| Eiweiß | „Trifft zu“ setzt sofort den vorsichtigen Wert, Kohlenhydrate gleichen aus. Ein Satz nennt Arztpraxis oder Ernährungsberatung. Ein eigenes höheres Ziel (auch je Tag) bleibt, die App fragt einmal. Nach „Nichts davon“ nur ein Angebot | sieben Antwortfolgen x drei Ausgangslagen, mit Erfahrung und Vorliebe; Körperumbau später begonnen oder beendet; alte Pläne |
| Widget | Beim Prüfen gefunden: Nur die alte Heute-Seite schrieb die Tageswerte. In der neuen Oberfläche bekam das Tages-Widget kein Ziel. Jetzt schreibt `DeviceSync` | Widget, Uhr und Heute zeigen denselben Wert |
| T3 | Rechnerfaktor nur in der Gegenprobe auch unter 1 | `testRealSlowdownExceedsTheLimit` |
| T4 | Speicher nach der Übernahme dreimal neu geöffnet | `testOldFieldNameIsTakenOver` |

**Eigene Entscheidungen**
- Eine ältere Sicherung mit „Nichts davon“ nimmt „trifft zu“ nicht weg. Wer es ändern will, tut das von Hand.
- Wer nach „Nichts davon“ das Angebot ablehnt und später selbst neu berechnet, bekommt die höhere Stufe, wie bei direkter Angabe.
- „Angaben ändern“ und „Neu berechnen“ ersetzen wie bisher auch ein eigenes Ziel.
- Im Schutzfall und zahlenarm steht der vorgeschlagene Wert nicht dabei.
- Mitteilungen nennen kein Eiweißziel; dort war nichts zu ändern. Der Wochen-Abgleich übernimmt das Eiweiß aus dem Plan.

**Geprüft:** Rechen-Dateien unter Linux übersetzt und 11 der 14 neuen Tests dort ausgeführt, mit einfachem Ersatz für XCTest, Kern-Altersprüfung, Verbrauch und einige Nebenteile: 2580 Vergleiche, 0 Fehler. Dabei fiel auf, dass das Angebot die Eiweiß-Vorliebe nicht beachtete; behoben. Texte: Übersetzungen OK. Syntax der geänderten Dateien ohne Fehler.
**Nicht geprüft:** Bau auf iOS, Ansichten, Widget- und Uhr-Test, Text-Test, T3 und T4 (brauchen den Mac), Aussehen des neuen Hinweises, Übersetzungen durch Muttersprachler. Kein Rezept zu veröffentlichen.
