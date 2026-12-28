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
- (Überholt durch N8: „Nein, so lassen“ gilt auch nach jeder späteren Rechnung.)
- (Überholt durch N8, siehe unten: Ein eigenes Ziel wird nicht mehr ersetzt.)
- Im Schutzfall und zahlenarm steht der vorgeschlagene Wert nicht dabei.
- Mitteilungen nennen kein Eiweißziel; dort war nichts zu ändern. Der Wochen-Abgleich übernimmt das Eiweiß aus dem Plan.

**Geprüft:** Rechen-Dateien unter Linux übersetzt und 11 der 14 neuen Tests dort ausgeführt, mit einfachem Ersatz für XCTest, Kern-Altersprüfung, Verbrauch und einige Nebenteile: 2580 Vergleiche, 0 Fehler. Dabei fiel auf, dass das Angebot die Eiweiß-Vorliebe nicht beachtete; behoben. Texte: Übersetzungen OK. Syntax der geänderten Dateien ohne Fehler.
**Nicht geprüft:** Bau auf iOS, Ansichten, Widget- und Uhr-Test, Text-Test, T3 und T4 (brauchen den Mac), Aussehen des neuen Hinweises, Übersetzungen durch Muttersprachler. Kein Rezept zu veröffentlichen.

# Nachtrag: Selbst gesetzte Tagesziele (N8), Eiweiß-Vorliebe in alten Plänen (N9)

App-Zweig: `e73ead15d200fe10cec4a4f6fec0bc669f902064`
Prüfzweig `claude/pruef-gainplate6`: `e3f8254b9813c1df7512a1b2fde5e8be33b6f671`
Prüflauf 52271892023, voller Fotosatz 52271897500, beide Ergebnisse offen. Abgebrochen, weil der App-Bau noch nicht begonnen hatte: 52263935546 und der Fotolauf 52260941011 (alter Stand). Neue Fotos, weil sich Sichtbares ändert.

| Punkt | Lösung | Test |
|---|---|---|
| N8, eigene Ziele | `OwnTargets` merkt sich im Plan je Wert, was selbst gesetzt ist (Kalorien, Eiweiß, Fett, Kohlenhydrate). „Angaben ändern“, „Neu berechnen“, der Fragebogen, der Beginn des Körperumbaus und das Nachrücken in den Sollbereich auf „Heute“ lassen es stehen | 60, 100 und 160 g; 400 Zufallsabläufe mit je 14 Schritten |
| N8, Frage | Weicht der Vorschlag ab, stehen beide Zahlen mit „Mein Ziel behalten“ und „Vorschlag übernehmen“ da: beim Neuberechnen im Ergebnis, sonst auf den Ziel-Seiten, bei den Angaben und auf dem Plan | Übernehmen setzt genau die gezeigte Zahl |
| N8, ohne Änderung | Gleiche Angaben: keine neue Rechnung, eigener Satz | beide Seiten |
| N8, Antworten | „Mein Ziel behalten“ und „Nein, so lassen“ gelten auch danach | `testKeepingAnswersLast` |
| N8, Texte | `gp302.footer` und „Begrüßung noch einmal“ in acht Sprachen berichtigt; das Ergebnis zeigt das Eiweiß | Text- und Quellen-Test |
| N9 | Gespeicherte Vorliebe zählt bei alten Plänen mit: 78 kg, „eher mehr“, „trifft zu“ bleibt 156 g | `testOlderRecompPlanReadsTheProteinPreference` |

**Eigene Entscheidungen**
- Alte Pläne haben keinen Merker. Was von der Rechnung abweicht, gilt als selbst gesetzt. Im Zweifel fragt die App einmal zu viel.
- Ein übernommener Wochen-Abgleich gilt als eigene Wahl.
- Ein Phasenwechsel ändert die Kalorien weiter, zeigt aber jetzt überall vorher beide Zahlen (nicht im Schutzfall). Eiweiß und Fett bleiben.
- Ausnahme: Schutzregeln heben ein zu niedriges Kalorienziel weiter mit Meldung an.
- Kohlenhydrate bekommen keine eigene Frage. Wer einen anderen Vorschlag übernimmt, verschiebt sie als Ausgleich, auch selbst gesetzte.
- Das eigene Tempo zählt jetzt auch beim Neuberechnen in die Kalorien. Vorher rechnete die Seite mit dem Standard-Tempo.
- Im Schutzfall und zahlenarm fragt die App ohne Zahlen.

**Geprüft:** Rechen-Dateien unter Linux übersetzt, mit einfachem Ersatz für XCTest und einige Nebenteile. 19 der 23 Tests aus `Nachpruefung28EiweissTests` ausgeführt: 9163 Vergleiche, 0 Fehler. Dazu 18 bestehende Tests zu „Angaben ändern“ und „Neu berechnen“: 17 ohne Fehler, einer scheiterte nur, weil er Quelldateien liest, die in der Probe fehlen. Übersetzungen OK, Syntax der geänderten Dateien ohne Fehler.
**Geänderte alte Tests:** `testOlderPlanWithoutMarksIsLoweredToo` legt den alten Plan jetzt mit seinen Antworten in den Speicher, wie in der App. `Z2Gp0345StartTests` sucht die neue Zeile, prüft aber dieselbe Reihenfolge.
**Nicht geprüft:** Bau auf iOS, alle Ansichten und ihr Aussehen, Text- und Quellen-Tests, übrige Tests der App, Übersetzungen durch Muttersprachler. Kein Rezept zu veröffentlichen.
