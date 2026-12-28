# Bauchgefuehl (Trinota), Runde 2: U1 bis U6 und K10 bis K12

**Stand:** Zweig `claude/schwangerschaft-leitbild`, Commit `219008af76ac302346f9ee64a20b0b0fe5e048fd` (28.12.2026).
**Prüflauf:** Zweig `claude/pruef-bauchgefuehl2`, Commit `2bee0fa14618e162603f42246032aeb8ec260363`: CI **52218376770**, Bildschirmfotos **52218374928**. Beide liefen bei der Übergabe noch, Ergebnis offen.
Abgebrochen (eigene, überholt, App-Bau nie begonnen): 52207372805, 52207372246, 52213735567, 52213734873.

**Hier geprüft (Linux, ohne Oberfläche):** 106 Tests der Logik, 0 Fehler. Danach kam nur noch ein Wort („crabsticks“) in die Ausnahmeliste eines Tests. Dienst: 97 Tests, 0 Fehler. Übersetzungen OK. Die geänderten Ansichten (`FoodResultView`, `RootView`) kompiliert erst die CI.

## Je Punkt

| Punkt | Änderung | Test (`NachpruefungZweiTests`) |
|---|---|---|
| U1 | Wörter werden zerlegt, der heikle Bestandteil bestimmt die Regel (Lachsbrötchen fragt, Leberpfanne rot). | `testRiskInsideACompoundWordKeepsItsRule`, `testNoCompoundOfARiskIsEverGreen` (einmal mit allen Stichwörtern mal 154 Endungen gelaufen: übrig nur geprüfte Ausnahmen wie Kaffeekuchen, Austernsoße, Eierwaffeln) |
| U2 | Sauce tartare, Remoulade, Mayonnaise: Frage nach dem Glas. Veganer Käse passt nur durcherhitzt. | `testTartarSauceAsksForTheJar`, `testVeganCheeseIsNeverSimplyFine`, `testAStrictEntryIsNeverTheSourceOfAGreen`; alter Test in `VorpruefungTests` berichtigt, Grund steht daneben |
| U3 | Vitamine als Zutat machen kein Mittel daraus; eine rote Zutat geht immer vor. | `testVitaminsNeverHideARedIngredient`, `testRandomRedWithAnyRemedyStaysRed` |
| U4 | „Nicht alles geprüft“ mit ehrlichem Satz; zählt nicht als Gratis-Prüfung. Rezept 400 → 1.500 Zeichen. | `testACutListSaysSoAndCostsNothing`, dazu ein Test im Dienst |
| U5 | Wortschatz stark erweitert; Käse, Schinken, Salat, Dressing ohne Angabe mit einer Frage; Antwort je Bestandteil. | `testOrdinaryNamesPlatesAndLabelsGetAnAnswer`, `testRiskyNamesNeverFitWithoutAnAnswer`, `testAPlateAnswersPerIngredient`, `testUnknownTitleNeedsKnownIngredients` |
| U6 | Auf Packungen keine Frage zu Ei, Mayonnaise und Käse ohne Sorte; rohes Ei bleibt rot. | `testPackagesDoNotAskForTheYolk` |
| K10 | Weitere Mittel und Pflegeprodukte erkannt (Vomex, L-Thyroxin, Floradix, Bepanthen …). | `testMoreRemediesAreKnown` |
| K11 | Geflügel und Hackbällchen fragen nach dem Garen. | `testPoultryAndMeatballsAskWhetherTheyAreDone` |
| K12 | Frage beim Feinkostsalat passt auch zur Packung. | `testDeliSaladQuestionFitsAPackToo` |

**Gegenprobe:** 10 Änderungen einzeln zurückgenommen (U1 bis U6 und K10), jedes Mal schlugen Tests an. Schwach ist sie bei der Tatarensoße: Dort schlug nur der Endungs-Test an, weil die Namen zusätzlich als Stichwort in der Tabelle stehen. K11 und K12 habe ich nicht einzeln zurückgenommen.

## Zahlen (eigene Listen, 8 Sprachen; die Listen des Prüfers habe ich nicht gelesen)

„Beantwortet“ heißt „Passt“ oder eine Frage, nach deren Antwort es passt.

| Liste | vorher | nachher |
|---|---|---|
| 104 harmlose, vor der Änderung geschrieben | 51 „Nicht sicher“ (49 %) | 0 |
| 101 heikle | 6 falsch „Passt“ | 0 |
| 70 Teller | 51 „Nicht sicher“ | 0 (53 „Passt“, 17 mit Frage)* |
| 16 Etiketten | 1 „Passt“ | 16 „Passt“ |
| Gegenprobe 103 harmlose | 34 (33 %) | 12 (12 %) beim ersten Messen, nach Ergänzung 1 |
| Gegenprobe 89 heikle | 8 falsch „Passt“ | 2 beim ersten Messen, behoben: 0 |
| Gegenprobe 28 Teller | 23 „Nicht sicher“ | 0 (12 „Passt“, 16 mit Frage) |
| **Dritte Liste, 50 harmlose, nichts daraus ergänzt** | 22 (44 %) | **3 (6 %)** |
| **Dritte Liste, 50 heikle** | 0 falsch „Passt“ | **0** |

Aussagekräftig ist die dritte Liste: knapp über den gewünschten 5 von 100, bei nur 50 Wörtern. Die ersten beiden kennt die Tabelle inzwischen.
*Brathähnchen war beim letzten Messen noch unsicher und wurde danach ergänzt; der Test dazu läuft, die Tabelle wurde nicht neu ausgezählt.

## Entscheidungen

- **Unbekannter Name des Gerichts, alle Zutaten bekannt:** Frage „Ist nur das drin, was in der Liste steht?“. Zuerst hatte ich das ohne Frage durchgelassen. Die dritte Liste zeigte 7 von 50 falschen „Passt“ (Lardo, Coppa, Obatzda …), falls die KI die heikle Zutat übersieht. Jetzt gibt es dort nie „Passt“ ohne Antwort. Wer falsch Ja sagt, bekommt es trotzdem.
- **Zu lange Liste** zählt gar nicht als Gratis-Prüfung (nicht nur die Wiederholung).
- **Veganer Käse, nicht erhitzt:** „Kommt darauf an“, nicht Rot.
- **Eigener Test aus Runde 1 geändert:** „Käse“ galt dort als unbekannt, jetzt kommt die Frage (Folge von U5). Ohne Antwort weiter nie „Passt“.
- **1.500 Zeichen:** geschätzt 300 bis 450 Ausgabe-Token mehr, nur bei langen Etiketten; Größenordnung Zehntel Cent oder weniger je Prüfung. Den aktuellen Preis habe ich nicht nachgesehen. Wirkt erst nach Veröffentlichung des Rezepts; bis dahin greift bei 400 Zeichen der ehrliche Satz.

## Von einer Fachperson zu bestätigen

Lesbare Tabelle: `docs/bauchgefuehl/tabelle-fachperson.md` auf dem App-Zweig (105 Einträge mit Stufe, Frage, Folge, Satz, Quelle, dazu alle Stichwörter). Vorn stehen neun Punkte, vor allem: veganer Käse, Käse und Schinken ohne Sorte, Mayonnaise und Dressing, Geflügel, Packungen ohne Eifrage, Zusatzstoffe, Gebäck.

## Offen

- Ergebnis beider Prüfläufe, damit auch Bau und Aussehen der geänderten Ansichten.
- Quelle zum veganen Käse (NEJM, Institut Pasteur, Santé publique France) nur als Suchauszug gelesen; in `QUELLEN.md` so vermerkt.
- Rezept nicht veröffentlicht. Der gemeinsame Dienst kürzt Zusatzangaben auf 300 Zeichen; ob das einen von Hand berichtigten Etikett-Text trifft, habe ich nicht geprüft (gemeinsamer Teil, nicht angefasst).
- Aus Runde 1: K9 (Kauf-Test), Adresse „Moeders van Morgen“ vor der Einreichung einmal öffnen.
- Der Endungs-Test dauert unter Linux rund eine Minute; in der CI läuft jede dreizehnte Kombination.
