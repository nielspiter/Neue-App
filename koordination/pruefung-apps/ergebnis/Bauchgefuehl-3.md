# Bauchgefuehl (Trinota), Runde 3: U5-Rest und K13 bis K17

**Stand:** Zweig `claude/schwangerschaft-leitbild`, Commit `7beaaba93d23b9503bcee2040a11036b568080b3` (28.12.2026).
**Prüflauf:** Zweig `claude/pruef-bauchgefuehl3`, Commit `21d9dee9c6017fc4e5e71c76fbe27341b68f702c`: CI **52271784820**, voller Fotosatz **52271783612**. Bei der Übergabe wartete der App-Bau noch, Ergebnis offen.
Abgebrochen, App-Bau nie begonnen, also keine Baufehler daraus: 52218376770, 52218374928 und zwei eigene überholte (52264490598, 52264489785). Prüf-Arbeitsbäume entfernt.

**Hier geprüft (Linux, ohne Oberfläche):** 114 Tests der Logik, 0 Fehler, vollständiger Lauf. Dienst: 98 Tests, 0 Fehler. Übersetzungen OK. Läufe, die die Zeitgrenze oder das Nutzungslimit traf, habe ich wiederholt; alle Zahlen unten stammen aus vollständigen Läufen. Die Listen wurden kurz vor der letzten kleinen Korrektur (Mousse) gemessen.

## Je Punkt

| Punkt | Änderung | Test (`NachpruefungDreiTests`) |
|---|---|---|
| U5 | Wörter zerlegt: Tier + Fleischstück ergibt die Garfrage, Mehl-, Nudel- und Obstwörter passen, Vorsilben wie Vollkorn- und Trocken- werden erkannt. Heikle Bestandteile gewinnen (Rinderleber, Wildsalami, Biolachs). Für andere Sprachen, Gerichte und Etiketten kamen doch viele einzelne Wörter dazu, dort hilft Zerlegen kaum. | `testEverydayWordsPlatesAndLabelsGetAnAnswer`, `testReviewersWords` |
| K13 | Um 400 Zeichen gilt eine Liste nur noch als gekürzt bei „…“ oder sichtbarem Abbruch (Komma, offene Klammer, Bindewort). | `testACompleteListOfAboutFourHundredLettersIsNotCut` |
| K14 | Geschnittenes Obst fragt immer, acht Sprachen. Ausgenommen: Bananen, Zitronen, Getrocknetes, Gekochtes, Fruchtstücke in Packungen. | `testCutFruitAlwaysAsks` |
| K15 | Fenchel im Mischtee ist rot wie Fencheltee; Salbei, Pfefferminze und Süßholz zählen wie Kräutertee. | `testFennelInATeaCountsLikeFennelTea` |
| K16 | Bekannte heikle Gerichte schlagen die Zutaten: Frage nach rohem Ei, Garen oder Alkohol, oder rot. Neuer Eintrag „Kuchen und Gerichte, oft mit Alkohol“ (106 Einträge). | `testAKnownRiskyDishBeatsItsIngredients`, `testRiskyNamesNeverFit` |
| K17 | Mascarpone mit Löffelbiskuit (oder Kaffee und Kakao) fragt nach rohem Ei, auch als „Dessert im Glas“. | `testMascarponeWithSpongeFingersAsksForTheEgg` |

**Gegenprobe:** U5 und K13 bis K17 einzeln zurückgenommen (7 Fälle), jedes Mal schlug der passende Test an.
**Endungs-Test mit allen Kombinationen:** einmal vollständig gelaufen. Er fand eine echte Lücke, eine zu weite Ausnahme bei „Mousse…“ (Mousseröllchen, Mousseriegel ergaben „Passt“). Behoben und als Test aufgenommen; danach lief der normale Umfang (jede dreizehnte Kombination) vollständig ohne Fehler, der große nicht noch einmal.

**Übernommen:** `c9bbd5ca4` (Antworten auf Niederländisch und Polnisch). **Nicht übernommen:** `b2a1e7da4` und `e8c1ea99c`, weil die App die Essstörungs-Hilfe des Kerns nicht zeigt (`showsEatingDisorderHelp: false`).

## Zahlen (eigene Listen)

„Nicht sicher“ heißt: weder „Passt“ noch eine Frage, nach deren Antwort es passt.

**Vorab geschriebene Listen** (152 harmlose, 155 heikle):

| | vorher | nachher |
|---|---|---|
| harmlos, „Nicht sicher“ | 28 (18 %) | 0; beim ersten Messen nach der Änderung 1 |
| heikel, „Passt“ als Zutat | 2 | 0 |
| heikel, „Passt“ allein durch das Ja auf die Titelfrage | 47 | 0 |

Der Wert 0 ist geschönt: Beim Vorher-Messen habe ich die durchgefallenen Wörter gesehen und danach gebaut. Ehrlicher sind **frische Listen, je einmal gemessen**. Aus den ersten vier habe ich danach weiter ergänzt, aus der letzten nichts:

| Frische Liste | „Nicht sicher“ beim ersten Messen | alter Stand |
|---|---|---|
| 80 Namen | 8 (10 %) | 16 (20 %) |
| 60 Namen, viele Fremdsprachen | 13 (22 %) | 19 (32 %) |
| 60 Namen | 10 (17 %) | 17 (28 %) |
| 20 Teller und 20 Etiketten | 7 von 40 (18 %) | 7 von 40 |
| **letzte: 25 Namen, 12 Teller, 13 Etiketten** | **4 von 50 (8 %)** | 9 von 50 (18 %) |

**Das Ziel von 5 von 100 ist bei unbekannten Wörtern also nicht erreicht**, eher 8 bis 20 je nach Mischung. Die Reste sind ungefährlich.

Heikle frische Listen (93, 55, 55 Namen): als Zutat **0 „Passt“**. Durch das Ja auf die Titelfrage beim ersten Messen 19, 9 und 12 „Passt“; die meisten sind ergänzt, vollständig wird so eine Liste nie.

## Entscheidungen

- **Titelfrage verschärft**, weil immer heikle Namen fehlen werden: „Den Namen kennt die App nicht. Ist nur drin, was in der Liste steht, ohne Alkohol und ohne rohes Ei, Fleisch oder Fisch?“ (acht Sprachen). Ein falsches Ja ergibt bei unbekannten Namen weiter „Passt“.
- **Test aus Runde 2 geändert (K13):** Eine Liste mit 391 Zeichen ohne Punkt galt dort als gekürzt. Sie ist von einer vollständigen nicht zu unterscheiden, das Beispiel endet jetzt mit Komma.
- **Schillerlocken** sind rot (Dornhai), auch wenn das Gebäck gemeint ist. **Bœuf bourguignon** und Käsefondue fragen nach Alkohol.
- Suchmuster werden zwischengespeichert, damit die längeren Prüfungen die Ansichten nicht bremsen (rund 6 ms je neuem Namen auf diesem Rechner, wie vorher).

## Von einer Fachperson zu bestätigen

`docs/bauchgefuehl/tabelle-fachperson.md`, neu sind die Punkte 9 bis 12: Gerichte mit Alkohol, Carbonara und Mousse beim rohen Ei, Mischtees, geschnittenes Obst.

## Offen

- **Reihenfolge bei der Veröffentlichung:** erst das Rezept (1.500 Zeichen), dann die App. Kürzt der Dienst noch bei 400 und vergisst das „…“ an einer glatten Stelle, kann die App das nicht mehr erkennen. Das alte Rezept verlangt „…“ ebenfalls.
- Tiramisu fragt nur nach rohem Ei, nicht nach Alkohol (Amaretto, Marsala).
- Ergebnis beider Läufe. Ansichten habe ich in dieser Runde nicht geändert, die aus Runde 2 hat noch keine CI gebaut.
- Unverändert: K9 (Kauf-Test), Adresse „Moeders van Morgen“ vor der Einreichung öffnen.
