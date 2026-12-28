# Bauchgefuehl (Trinota), Runde 4: U5, U7, U8, Titelfrage, K19 bis K21

**Stand:** Zweig `claude/schwangerschaft-leitbild`, Commit `721cf81a46d8931ad0e23442dcbf270a0bcdea70` (28.12.2026).
**Prüflauf:** Zweig `claude/pruef-bauchgefuehl4`, Commit `a61c36e67d962636e97b8f4680a4b6f84b669732`: CI **52291163009**, voller Fotosatz **52291163579**. Bei der Übergabe ohne Ergebnis.
**Runde 3:** 52271784820 steht noch in der Schlange. Fotos 52271783612 abgebrochen, der App-Bau hatte nicht begonnen.
Eigene überholte Läufe abgebrochen, ebenfalls ohne begonnenen App-Bau: 52286823868, 52286822970 (Stand vor der Snack-Salat-Korrektur). Prüf-Arbeitsbaum entfernt.

**Hier geprüft (Linux, ohne Oberfläche):** 128 Tests der Logik, 0 Fehler, vollständiger Lauf mit dem Endstand. Dienst: 98 Tests, 0 Fehler (nicht geändert). Übersetzungen OK.
Die geänderte Ansicht (`FoodResultView`) ist nur auf Schreibfehler geprüft. Übersetzt und gezeigt wird sie erst in der CI.

## Je Punkt

| Punkt | Änderung | Test (`NachpruefungVierTests`) |
|---|---|---|
| U7 | Salat, Obst und Rohkost „to go“, aus dem Beutel, vom Buffet, von der Theke oder vorgeschnitten sind nie harmlos, als Regel in acht Sprachen. Es kommt die vorhandene Frage. Salat aus dem Beutel oder vorgeschnitten ist rot, wie der Eintrag schon war. | `testShopSaladAndFruitNeverFitWithoutAnAnswer`, `testShopSaladAndFruitAskTheExistingQuestion` |
| U7 | Roher Kuchen-, Keks-, Brownie-, Muffin- und Waffelteig ist rot. | `testRawSweetDoughIsRed` |
| U7 | Grüne Papaya ergibt nie „Passt“. Türkisch Pfeffer und Salmiak zählen als Lakritz. | `testUnripePapayaAndSaltyLiquorice` |
| U8 | Tiramisu, Zabaione, Sabayon, Trifle, Zuppa inglese, Schwarzwälder, Malakofftorte, Russische Creme und Welfenspeise fragen nach Ei und Alkohol. „Passt“ erst nach beiden guten Antworten. | `testDishesWithEggAndAlcoholAskBoth`, `testTheReasonFollowsTheDecidingQuestion` |
| Titelfrage | Zwei Fragen im bestellten Wortlaut. „Passt“ nur bei Ja und dann Nein. | `testAnUnknownNameNeedsTwoAnswers` |
| U5 | Neben „Nicht sicher“ steht fest „Prüf selbst: roh? Rohmilch? Leber? Alkohol?“, die Erklärungen auf Tippen. | `testNotSureAlwaysShowsWhatToCheck` |
| U5 | „Hart gekochtes Ei“ passt. | `testHardBoiledEggInTwoWords` |
| K19 | Fenchel zählt nur unter Teezutaten oder im Getränk als Tee, nicht neben einer Mahlzeit. | `testFennelIsTeaOnlyAmongTeaIngredients` |
| K20 | Muskateller-Trauben und Mimosa-Salat sind keine Getränke. | `testMuscatGrapesAndMimosaSaladAreNotDrinks` |
| K21 | Seelachsfilet und Wiener Schnitzel haben den richtigen Eintrag. | `testPollockAndWienerSchnitzelGetTheRightEntry` |

**Gegenprobe:** 21 Änderungen einzeln zurückgenommen, jedes Mal schlug mindestens ein neuer Test an.

## Alt gegen neu (Fund 40)

50.698 Fälle mit altem und neuem Stand gerechnet: alle alten Listen, die neue Liste und zufällige Kombinationen, als Zutat, als Titel und als Etikett.

- **Neu „Passt“ ohne Frage: 54 Fälle**, alle einzeln angesehen: nur hart gekochtes Ei, Seelachsfilet, Muskateller-Trauben.
- **Von Rot auf Gelb: 37 Fälle**, 32-mal Fenchel neben einer Mahlzeit, 5-mal Muskateller-Trauben neben einem unbekannten Wort.
- **Früher immer „Nicht sicher“, jetzt mit Frage:** vor allem Salat und Obst aus dem Laden (1.391 Fälle mit gewechselter oder neuer Frage). „Passt“ gibt es dort nur nach guter Antwort.
- **Von „Passt“ auf strenger:** 1.535 Fälle.
- Kein heikler Name wurde ohne Antwort zu „Passt“.

**Neue Liste, vor der Änderung geschrieben** („Passt“ ohne Frage, alt → neu):

| Gruppe | alt | neu |
|---|---|---|
| 481 Kombinationen Salat/Obst mit Laden-Wort | 86 | 0 |
| 42 weitere Namen, allein | 10 | 0 |
| dieselben 42 Namen neben Reis und Tomaten | 11 | 0 |
| 20 Teller | 12 | 0 |
| 33 rohe Teige | 5 | 0, alle rot |

Die 0 ist geschönt, weil ich nach dem Messen nachgebessert habe. Ehrlicher ist eine **zweite, frische Liste** mit 122 Namen (244 Fälle): beim ersten Messen noch **9 „Passt“ ohne Frage** (alt 18), etwa „Shredded lettuce“ und „Salat aus der Packung“. Danach auch behoben, jetzt 0. Einzelne fremde Formulierungen werden weiter fehlen.

Die harmlosen Namen der alten Listen haben nichts verloren. Von den 63 neuen harmlosen können 61 „Passt“ erreichen (alt 51). Offen bleiben „Teebeutel-Kekse“ und „Selbst gemachter Obstsalat“.

## Entscheidungen

- **„Ja“ auf „Ist etwas Rohes, … dabei?“ ergibt Gelb, nicht Rot:** Auch rohes Gemüse ist etwas Rohes.
- **Rohkost** nutzt die Frage zum geschnittenen Obst. Ganze Äpfel oder Birnen im Beutel bleiben „Nicht sicher“.
- **Kuchenteig als Zutat eines fertigen Kuchens** ist nicht rot, Keksteig immer.
- **Grüne Papaya** bleibt „Nicht sicher“, weil die Tabelle dafür keine Quelle hat.
- **Vitello tonnato** bleibt wegen des Thunfischs mindestens Gelb. „Torta mimosa“ bleibt rot.
- **Bestehende Tests angepasst, weil das Verhalten bestellt ist:** Tiramisu und Titelfrage brauchen zwei Antworten (`BegleitungTests`, `VorpruefungTests`, `NachpruefungZweiTests`, `NachpruefungDreiTests`). Der Zufallstest in `NachpruefungTests` nimmt „Vitamin A“ und „Folsäure“ als Zutat einer Packung aus; so verhielt sich die App schon vorher.
- **Endungs-Test aufgeteilt (Fund 26):** Er brauchte hier bis zu 188 Sekunden. Dieselben Kombinationen laufen jetzt in drei Gruppen, die längste mit 58 Sekunden. Auf dem GitHub-Mac nicht gemessen.

## Von einer Fachperson zu bestätigen

`docs/bauchgefuehl/tabelle-fachperson.md`, neu sind die Punkte 14 bis 18: Salat und Obst aus dem Laden, Speisen mit Ei und Alkohol, roher Teig, grüne Papaya und Salmiak, Fenchel mit Anis oder Kümmel.

## Offen

- Ergebnis beider Läufe, damit auch das Aussehen des neuen Hinweises „Prüf selbst“.
- Wer beide Titelfragen falsch beantwortet, bekommt bei unbekannten Namen weiter „Passt“.
- Reihenfolge bei der Veröffentlichung: erst das Rezept (1.500 Zeichen), dann die App.
- Unverändert: K9 (Kauf-Test), NP8, Adresse „Moeders van Morgen“ vor der Einreichung öffnen.
