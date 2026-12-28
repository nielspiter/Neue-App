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
- Ausnahme: Schutzregeln heben ein zu niedriges Kalorienziel weiter mit Meldung an. (Berichtigung: Im geführten Programm stimmte das in diesem Stand nicht, siehe N10 im nächsten Nachtrag.)
- Kohlenhydrate bekommen keine eigene Frage. Wer einen anderen Vorschlag übernimmt, verschiebt sie als Ausgleich, auch selbst gesetzte.
- Das eigene Tempo zählt jetzt auch beim Neuberechnen in die Kalorien. Vorher rechnete die Seite mit dem Standard-Tempo.
- Im Schutzfall und zahlenarm fragt die App ohne Zahlen.

**Geprüft:** Rechen-Dateien unter Linux übersetzt, mit einfachem Ersatz für XCTest und einige Nebenteile. 19 der 23 Tests aus `Nachpruefung28EiweissTests` ausgeführt: 9163 Vergleiche, 0 Fehler. Dazu 18 bestehende Tests zu „Angaben ändern“ und „Neu berechnen“: 17 ohne Fehler, einer scheiterte nur, weil er Quelldateien liest, die in der Probe fehlen. Übersetzungen OK, Syntax der geänderten Dateien ohne Fehler.
**Geänderte alte Tests:** `testOlderPlanWithoutMarksIsLoweredToo` legt den alten Plan jetzt mit seinen Antworten in den Speicher, wie in der App. `Z2Gp0345StartTests` sucht die neue Zeile, prüft aber dieselbe Reihenfolge.
**Nicht geprüft:** Bau auf iOS, alle Ansichten und ihr Aussehen, Text- und Quellen-Tests, übrige Tests der App, Übersetzungen durch Muttersprachler. Kein Rezept zu veröffentlichen.

# Nachtrag: Gesundheitsschutz vor eigenem Ziel (N10 bis N13, N9-Rest)

App-Zweig: `a937ffa0bcad19c4f01478c6bfc827a7019a761b`
Prüfzweig `claude/pruef-gainplate7`: `5745d3e42f6c9abe83386bcdcb7a907c4e321c9b`
Prüflauf 52285948792, Ergebnis offen. 52271892023 und Fotolauf 52271897500 (Stand davor) stehen gelassen. Kein neuer Fotolauf: neu sind nur einzelne Zeilen und Karten in seltenen Zuständen.

| Punkt | Lösung | Test |
|---|---|---|
| Rangfolge | `TargetPriority` legt sie an einer Stelle fest: Schutz, eigenes Ziel, Vorschlag | `testEveryWayUsesTheOnePriority` |
| N10 | Eigene Kalorien unter der Grenze werden auch geführt und im Schutzfall angehoben, mit der vorhandenen Meldung | `testOwnKcalBelowTheLimitAreRaisedWithNotice`, `testProtectionThroughNewDetailsComesFirst` |
| N11 | „Trifft zu“ und mehr als der vorsichtige Wert: auf jedem Weg die Gesundheitsfrage, auch nach dem Fragebogen und bei alten Plänen | `testHealthQuestionComesOnEveryWay`, `testOlderPlanCalculatedWithAnotherWeight` |
| N12 | Eigene Kohlenhydrate: automatisch gleicht Fett aus. Geht das nicht, nennt die App beide Zahlen. Vor einer Wahl steht die Zeile ebenfalls da | `testOwnCarbsNeverMoveWithoutBothNumbers` |
| N12, Zusatzfund | Kohlenhydrate galten als selbst gesetzt, obwohl sie nur Ausgleich waren. Jetzt nur, wenn jemand sie einträgt | `testCarbsCountAsOwnOnlyWhenTyped` |
| N13 | Ist die Gesundheitsfrage zuständig, entfällt die allgemeine Eiweiß-Frage | in den Tests zu N11 |
| N9-Rest | Alte Pläne mit „eher mehr“ bekommen die volle Stufe | `testOlderPlansOfferTheFullLevel` |
| Zufall | 300 Abläufe mit je 14 Schritten, 800 bis 6000 kcal, 20 bis 300 g: Schutz geht nie verloren, eigenes Ziel ändert sich nie ohne Meldung oder Wahl | `testRandomWaysKeepProtectionAndOwnTargets` |

## Vergleich mit ac7c68f8e

6996 Fälle (jede fünfte Kombination aus Person, Ziel, Angabe, Stil, eigenen Werten und Weg), beide Stände gerechnet. Unter der Schutzgrenze: vorher 324, jetzt 0. Keine Gesundheitsfrage und keine Meldung fiel weg. Im geführten Programm liegt bei „trifft zu“ kein Eiweiß ohne Frage über dem vorsichtigen Wert.

| Unterschied | Fälle | Grund |
|---|---|---|
| Kalorien höher, eigene Werte | 1529 | Eigenes Ziel bleibt stehen, oder ein zu niedriges wird jetzt angehoben |
| Kalorien niedriger, eigene Werte | 1390 (davon 263 ohne Meldung) | Früher ersetzte die Rechnung das eigene Ziel oder zog es in den Sollbereich. Jetzt nur bis zur Schutzgrenze: Verbrauch × 0,9. Ohne Meldung: Das eigene Ziel liegt schon darüber und bleibt |
| Kalorien niedriger, Schutzfall | 222 (weitere 30 ohne Meldung) | Aufbau: früher der Vorschlag mit Zuschlag, jetzt das eigene Ziel, mindestens der volle Verbrauch |
| Kalorien höher ohne eigene Kalorien | 3 | Früher rückte der Plan in den Sollbereich nach, jetzt bleibt der gerechnete Vorschlag. Ursache nicht einzeln nachverfolgt |
| Eiweiß anders | 1155 | Eigenes Eiweiß bleibt stehen (N8) |
| Eiweiß höher bei „trifft zu“ | 637 | Früher still ersetzt, jetzt bleibt es stehen und die Gesundheitsfrage kommt |
| Eiweiß niedriger bei „trifft zu“ | 382 | Eigener Wert unter dem vorsichtigen Wert bleibt |
| Tempo-Bremse greift zusätzlich | 39 | Aufbau mit eigenen Kalorien unter dem Verbrauch, Gewicht fällt |

**Eigene Entscheidungen**
- Schutz geht auch vor einem gesperrten Ziel.
- Eine bewusste Antwort auf die Gesundheitsfrage gilt bis zum behaltenen Wert. Ein höheres Ziel fragt wieder. Wer schon in ac7c68f8e geantwortet hat, wird einmal erneut gefragt.
- Alter Plan mit bekanntem Gewicht der letzten Rechnung: Eine Stufe der App wird auf den vorsichtigen Wert gesenkt, mit Hinweis. Ohne dieses Gewicht kommt die Frage.
- Sehr niedriges eigenes Eiweiß (z. B. 20 g) bleibt stehen. Eine Untergrenze war nicht Teil des Auftrags.
- Im Schutzfall und zahlenarm steht die Kohlenhydrat-Ansage ohne Zahlen.

**Geprüft:** Rechen-Dateien unter Linux übersetzt, mit einfachem Ersatz für XCTest und Nebenteile. Rechen-Tests aus `Nachpruefung28EiweissTests` samt Zufallsabläufen: 7923 Prüfungen, 0 Fehler. Vier bestehende Test-Dateien (Angaben ändern, Neu berechnen, Schutzregeln, Sollbereich), ohne 8 dort nicht übersetzbare Tests: 38 ohne Fehler, 28 einzelne Fehler in den übrigen. Der Stand ac7c68f8e liefert in derselben Probe genau dieselben Fehler. Übersetzungen OK, Syntax ohne Fehler.
**Geänderte alte Tests:** `testOlderPlanKeepsOwnTargets` nutzt 2700 statt 2300 kcal, weil 2300 unter der Schutzgrenze liegt. `testRandomWaysNeverChangeOwnTargetsSilently` ist durch den strengeren Zufallstest ersetzt.
**Nicht geprüft:** Bau auf iOS, Ansichten und ihr Aussehen, Text- und Quellen-Tests als Lauf, übrige Tests der App, Übersetzungen durch Muttersprachler. Kein Rezept zu veröffentlichen.

# Nachtrag: Vorschläge der App und der Schutz (N14 bis N16)

App-Zweig: `b62b402d05505444565527d4c26e612abb9cb38b`. Kein neuer Lauf. 52285948792 (Stand davor) bleibt stehen und enthält diese Änderungen nicht.

| Punkt | Lösung | Test |
|---|---|---|
| N14, Wochen-Abgleich | Vorschlag nie unter `EffectProtection.lowestHandTarget` (auf 10 aufgerundet). Liegt das Ziel schon dort, bleibt es mit dem vorhandenen Satz | `testWeeklyCheckStopsAtTheLimitOfTheProtection`, `testWeeklyCheckNeverOffersWhatTheProtectionRaises` |
| N14, andere Stellen | Derselbe Fehler steckte in „Ziel und Tempo“, im Phasenwechsel (Verbrauch aus der Waage weit unter der Formel), beim Zurücksetzen der Tage und in offenen Vorschlägen im kooperativen Programm. Alle gehen jetzt durch `TargetPriority.offered` oder `withSafeSuggestion` | `testEveryOfferStaysAfterTaking` |
| N14, ohne Befund | Eiweiß- und Kohlenhydrat-Vorschläge ändern die Kalorien nicht. Eigene Eingaben hebt weiter der Schutz mit Meldung an | `testOfferNeverHidesTheNoticeForOwnKcal` |
| N15 | „Dein eigenes Eiweißziel“ nur geführt und wenn eingetragen oder behalten, sonst neuer neutraler Satz `gp414.protein.ask` in acht Sprachen | `testHealthQuestionSaysOwnOnlyWhenEntered` |
| N16 | Im eigenen Programm zählt der behaltene Wert je kg | `testKeptProteinIsNotAskedAgainForANewWeight` |

**Alt gegen neu** (a937ffa0b, 20.000 Zufallsfälle, je Abgleich und Tempo): Der Schutz änderte einen Vorschlag gleich nach dem Übernehmen vorher in 372 Fällen (Abgleich) und 38 (Tempo), jetzt in 0. Alle 410 Unterschiede liegen genau in diesen Fällen, das neue Ziel ist nie niedriger.

**Eigene Entscheidungen**
- Der Schutz der eigenen Kalorien rechnet jetzt mit dem neueren Gewicht: Trend der Waage oder letzte Neu-Berechnung. Vorher galt immer die Waage, darum konnte er ein frisch berechnetes Ziel sofort ändern. Die Prüfungen zu BMI und Zielgewicht bleiben beim Trend.
- Im eigenen Programm steht immer der neutrale Satz, auch wenn jemand dort einen Tag selbst gesetzt hat. Die App merkt sich das nicht je Tag.

**Offen:** Steht ein übernommenes Ziel genau an der Grenze und steigt das Gewicht später weiter, steigt auch die Grenze. Dann hebt der Schutz um etwa 10 kcal an, mit dem Satz „Dein selbst gesetztes Tagesziel …“. Das ist die Regel aus N10, nicht mehr der Vorschlag selbst.

**Geprüft:** Linux-Probe mit Ersatzteilen: 32 Tests, 66.032 Prüfungen, 0 Fehler, samt Zufallsabläufen mit dem Schritt „Abgleich übernehmen“. Gegenprobe ohne die Änderungen: sechs dieser Tests scheitern. Bestehende Tests aus acht Dateien, soweit dort übersetzbar: 749 Prüfungen, 62 Fehler, im Stand a937ffa0b genau dieselben. Übersetzungen OK, Syntax ohne Fehler.
**Nicht geprüft:** Bau auf iOS, Ansichten, Text- und Quellen-Tests als Lauf, Übersetzungen durch Muttersprachler. Kein Rezept zu veröffentlichen.

# Nachtrag: Meldung beim Anheben (N17), Programmstil (N18)

App-Zweig: `ab247667a0ab667a451e73c61af2f133bbf8d7fb`. Kein Lauf.
- N17: Alle sechs Meldungen `p9.notice.hand…` ohne „selbst gesetzt“ und ohne „einmal“, acht Sprachen. Tests `testLaterRaiseAfterWeeklyCheckHasANotice` und `testRaiseNoticesFitOwnAndSuggestedTargets`.
- N18: `TargetPriority.offered` prüft auch bei geändertem Stil. Ältere Tageswerte unter der Grenze werden beim Wechsel ohne eigene Meldung angehoben. Test `testStyleChangeWithOlderDaysStaysAfterTaking`.
- Linux-Probe: 34 Tests, 66.041 Prüfungen, 0 Fehler. Der Text-Test lief dort nicht; die Wörter sind per Skript in allen acht Sprachdateien geprüft. Übersetzungen OK. Nicht geprüft: iOS-Bau, Ansichten, Übersetzungen durch Muttersprachler.
