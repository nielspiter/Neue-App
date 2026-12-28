# Leichtraum, Bau Runde 2 (28.12.2026)

Grundlage: `nachpruefung/Leichtraum.md`, Abschnitt „28.12., Funktion nach Lauf 1“ (M1, M2, k1 bis k4).

**Stand:** Zweig `claude/leichtraum-leitbild`, `010e2548a559a9ffe890f9f93d3780b207c84fcf` (gepusht).
`c9bbd5ca…` und `41a6a9c07…` sind übernommen. Kern unverändert; an gemeinsamen Dateien nur diese beiden Übernahmen.
**Läufe (Zweig `claude/pruef-leichtraum2`, `b63678b024cf1401d3869c7ed57dfed97c1c9ef1`), nicht abgewartet:** Bau und Tests 52220133515, voller Fotosatz 52220132434.

## Je Punkt

| Nr. | Änderung | Test |
|---|---|---|
| Grundsatz | KI meldet je Ding und Aufgabe eine feste Gruppe (`hazard`, zehn Werte), die eigene Liste prüft nach, die vorsichtigere Seite gilt. Unbekannter Wert = „unsicher“. Unsicher, oder Feld fehlt und Liste kennt das Ding nicht: statt „Entsorgen/Spenden“ der Satz „Frag im Zweifel beim Wertstoffhof nach“ | `testAWarningIsNeverTakenBack`, `testOldAndUnknownAnswersStaySafe`, Vermittler: fünf neue Tests |
| M1 | Eigene Gruppe Gas/Brennbares mit eigenem Satz (Munition: liegen lassen, Polizei), Wörter in acht Sprachen; Frostschutz, Quecksilber, Inhaler ergänzt. Bei Aufgaben bleibt die KI-Meldung, der Müll-Schritt wird ersetzt | `testDangerousThingsAlwaysGetAHint`, `testTasksKeepTheWarningOfTheAI`, `testRandomTasksKeepEveryWarning` |
| M2 | Ausnahmen aus dem Zusammenhang („Pile di riviste“, „in hellen Farben“, „Maglione di pile“); die genauere Regel gewinnt. Im Vermittler zählen „piles/pilas/pilhas/pile“ nur mit eindeutigem Zusatz | `testOrdinaryThingsGetNoWarning`, Vermittler „ordinary things in eight languages“ (dieselbe Liste) |
| k1 | Auch die Kamera des zweiten Schritts gibt das neue Foto nur zusammen mit dem Vorher-Foto weiter, mit Foto-Prüfung | `testANewAfterPhotoNeverTravelsAlone` (nur die Logik; der Ablauf auf dem Schirm ist gelesen, nicht ausgeführt) |
| k2 | „storage bin“, „into a bin“, „throw a blanket“ sind kein Müll; Entsprechungen in den anderen Sprachen | `testABoxIsNotTheTrash` |
| k3 | Ein Schritt, der selbst etwas anderes nennt, bleibt stehen; „Alles in den Müll“ meint weiter das Ding davor | `testOtherStepsStayAsTheyAre` |
| k4 | „Fita-cola“ ausgenommen, Test auf alle drei Beispiele erweitert | `testOrdinaryThingsAreUntouched` |

## Messung (nur die Wortliste, KI meldet „keine“)

| Liste | gefährlich erkannt | harmlos falsch eingeordnet |
|---|---|---|
| Eigene Listen (100 und 150 Dinge, je acht Sprachen), **alter Stand** | **444 von 800** | **24 von 1200** (im Vermittler 9) |
| dieselben, nach der Änderung | 800 von 800 | 0 von 1200 |
| Zweite Probe (80 und 80), geschrieben nach der ersten Ergänzung, **erste Messung** | **59 von 80** | **4 von 80** |
| dieselbe, danach ergänzt | 80 von 80 | 0 Gefahrwarnungen |

Die Werte nach der Änderung zeigen nur, dass die Listen daran angepasst sind. Für Neues ist die zweite Probe der ehrlichere Wert: Etwa jedes vierte
gefährliche Ding kannte die Liste noch nicht. Ich kannte die alte Wortliste beim Schreiben. Die Listen stehen in einem eigenen Commit vor der Änderung (`6de03a03e`), die zweite Probe nicht.
**Restlücke:** Meldet die KI „keine“ und kennt die Liste das Wort nicht, gibt es keinen Hinweis.

## Geprüft und nicht geprüft

- Regel-Tests unter Linux: 35 ohne Fehler. Zufallsaufgaben zusätzlich in allen acht App-Sprachen; sie fanden einen eigenen Fehler (zwei „In den Müll“ hintereinander), behoben.
- Gegenprobe: KI-Meldung bei Aufgaben, KI-Gruppe beim Ding, alte Antwort, k2 und k3 einzeln zurückgebaut, jedes Mal schlägt der passende Test fehl. Für k1 nicht möglich.
- Vermittler 176 von 176, Typprüfung ohne Fehler; `check_strings.py` ohne Fehler; Satzbau aller Swift-Dateien geprüft.
- **Nicht geprüft:** Ansichten nie übersetzt; `testANewAfterPhotoNeverTravelsAlone` nie gelaufen; keine echte KI-Antwort, also offen, ob sie die Gruppen richtig meldet.

## Entscheidungen

- Spraydosen, Grillanzünder und Feuerzeugbenzin gehören jetzt zu „Gas und Brennbares“, vorher „Chemie“. Dafür 10 vorhandene Beispiele umsortiert.
- **Acht Beispiele geändert:** Feuerzeuge standen in den alten Beispielen als harmlos. Das widerspricht dem Auftrag, sie stehen jetzt bei Gas. Kein Beispiel entfernt.
- Lampen nutzen den Satz für Geräte, Farbe den für Chemie. Alte Antwort mit „Behalten“ oder „Verkaufen“ bekommt keinen Hinweis.
- Fassung des Vermittlers auf 4 erhöht.

## Offen

- **Vor dem Hochladen:** Vermittler `declutter` Fassung 4 veröffentlichen. Mit einer alten Fassung kommt bei allem Unbekannten mit „Entsorgen/Spenden“ der Satz zum Nachfragen.
- Satz zu Munition: nur Suchauszüge aus zweiter Hand, nur Deutschland. Neue Texte nicht von Muttersprachlern gelesen.
- Am Gerät ansehen: Nachher-Foto, Auswertung abbrechen, neues Foto. Es muss mit beiden Fotos weitergehen.
- Kein eigenes Foto im Satz für den Gas- und den Unklar-Satz.
