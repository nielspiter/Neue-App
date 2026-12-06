# GainPlate: feste Korrektur für kleine Portionen (Ausweg „B“, Fassung 9)

Stand 2.12.2026. Grundlage sind nur die 40 öffentlichen Einstell-Teller. Gerechnet wurde mit den gespeicherten Antworten aus dem Lauf mit Fassung 8, je Teller 3 Schätzungen (120 Schätzungen). Ich habe keine verdeckten Wertungsteller angesehen und keinen KI-Aufruf gemacht, es gab also keine Kosten.

## Kurz gesagt

- Ich habe eine feste Rechenregel gefunden, die kleine Teller leichter macht und dabei die vollen Teller nicht unter die Grenze drückt.
- **Sie reicht aber nicht.** Bei den kleinen Tellern liegt der Median danach bei 1,36. Erlaubt ist höchstens 1,25. Die Abweichung liegt bei 37 %, erlaubt sind 35 %.
- Mit dieser Regel besteht G-15 Fassung d also weiterhin nicht.
- Stärkere Regeln schaffen die kleinen Teller zwar auf dem Papier. Sie fallen aber durch, sobald man sie an Tellern prüft, die nicht zum Einstellen benutzt wurden (Kreuzprüfung, siehe unten).
- Meine Empfehlung: Fassung 9 **nicht** als Lösung für die Freigabe ansehen. Sie ist gebaut und getestet, aber nicht hochgeladen.

## Die Regel (Fassung 9, im Vermittler `proxy/src/recipes/gainplate.ts`, `smallPortionFactor`)

Die KI hält einen kleinen Teller oft für einen „normal vollen“ Teller: Sie nimmt viele Gramm an, kommt aber auf wenig Kalorien. Genau dann verkleinert die Regel alle Posten. Gramm, Eiweiß, Kohlenhydrate und Fett werden mit derselben Zahl malgenommen. Die Kalorien jedes Postens werden danach wie bisher aus den Nährwerten neu berechnet, und die Summe ergibt sich aus den Posten.

- **Kalorien** (Summe der Posten):
  - bis 300 kcal: volle Stärke
  - ab 500 kcal: keine Korrektur
  - dazwischen: gleichmäßiger Übergang
- **Gramm** (Summe der Posten):
  - bis 280 g: keine Korrektur
  - ab 340 g: volle Stärke
  - dazwischen: gleichmäßiger Übergang
- **Volle Stärke** heißt mal 0,75. Gerechnet wird so: Faktor = 1 − 0,25 × Anteil aus den Kalorien × Anteil aus den Gramm.
  - Beispiele:
    - 300 kcal bei 340 g ergibt 0,75.
    - 400 kcal bei 400 g ergibt 0,875.
    - Ab 500 kcal oder bis 280 g ergibt sich 1, also keine Änderung.
- **Wo die Regel nicht gilt:**
  - bei Einträgen per Text
  - bei Speisekarte, Packung, Rezept und Link
  - sobald ein Posten ein Getränk, eine Suppe, Wasser oder Alkohol ist, denn dort sind viele Gramm mit wenig Kalorien normal
- **Die App** bleibt unverändert. Fällt die Zahl durch die Korrektur unter etwa 260 kcal, stellt die App wie bisher ihre eigene Portionsfrage.
- **Fassung:** `gainplate@9`. Die Anweisung an die KI ist gleich geblieben.

## Ergebnisse, nachgerechnet ohne KI-Aufruf (40 öffentliche Teller × 3)

| | Grenze | Fassung 8 | Fassung 9, an den 40 Tellern eingestellt | Fassung 9, Kreuzprüfung |
|---|---|---|---|---|
| Kalorien alle: mittlere Abweichung | ≤ 25 % | 22,9 % | 21,6 % | ca. 22 % |
| höchstens ⅓ daneben | ≥ 75 % | 80 % | 83 % | ca. 78 % |
| höchstens ½ daneben | ≥ 90 % | 91 % | 95 % | ca. 95 % |
| weit daneben | ≤ 3 % | 0 | 0 | 0 |
| Median alle | 0,90–1,10 | 0,97 | 0,93 | 0,94 |
| Rückfragen | ≤ 40 % | 22,5 % | 29 % | ca. 32 % |
| **kleine Teller: Abweichung** | ≤ 35 % | 47 % | **37 %** | **ca. 36 %** |
| **kleine Teller: Median** | ≤ 1,25 | 1,43 | **1,36** | **1,36** |
| ab 300 kcal: Median | 0,90–1,10 | 0,91 | 0,90 (knapp) | **0,89 (darunter)** |
| ab 300 kcal: Abweichung | – | 16 % | 17 % | ca. 18 % |
| Eiweiß: mittlere Abweichung | ≤ 30 % | 29,8 % | 29,4 % | ca. 30 % |
| Eiweiß: Median | 0,90–1,10 | 0,93 | 0,91 | 0,91 |
| Streuung bis 1,3 | ≥ 85 % | 100 % | 95 % | – |

**Kreuzprüfung, so gerechnet:** Jeder der 40 Teller wurde einmal weggelassen. Die besten Einstellungen habe ich nur an den übrigen 39 Tellern gesucht und dann am weggelassenen Teller geprüft. Gesucht wurde in derselben Regel-Art, mit diesen Möglichkeiten:

- Grenze bei den Kalorien: 300 bis 500
- Breite des Übergangs: 100 bis 200 kcal
- Stärke: 0,55 bis 0,85
- Grenze bei den Gramm: 220 bis 340 g

Dabei mussten alle anderen Grenzen halten. Bei den weggelassenen Tellern geht der Median ab 300 kcal auf 0,89 und liegt damit unter der Grenze. Die Werte mit „ca.“ können um etwa 1 Prozentpunkt schwanken.

## Was sonst noch geprüft wurde, alles ohne Erfolg

- **Nur nach Kalorien**, zum Beispiel „unter 300 kcal mal 0,8, gleichmäßig bis 450 kcal“:
  - Keine Einstellung besteht alle Grenzen.
  - Wenn die Teller ab 300 kcal nicht unter 0,90 rutschen dürfen, liegt der Median der kleinen Teller bestenfalls bei 1,36.
  - Dazu steigt die Eiweiß-Abweichung über 30 %.
  - Mit stärkerer Korrektur kommen die kleinen Teller auf 1,22. Dann fällt aber der Median ab 300 kcal auf 0,86, und es gibt über 40 % Rückfragen.
- **Kalorien zusammen mit Kalorien je Gramm:** Keine Einstellung besteht. Die beste erreicht bei den kleinen Tellern 1,22, rutscht aber bei den Tellern ab 300 kcal auf 0,89.
- **Harte Schwellen** (zum Beispiel „bis 400 kcal und ab 340 g sofort mal 0,65“):
  - Die Regel besteht an den 40 Tellern sogar: Median der kleinen Teller 1,17.
  - In der Kreuzprüfung fällt sie durch: kleine Teller 1,24, ab 300 kcal 0,89, Eiweiß über 30 %.
  - Sie macht außerdem Sprünge: Bei 399 kcal zeigt sie 260 kcal, bei 401 kcal zeigt sie 401 kcal.
- **Weitere Merkmale** wie die Zahl der Posten, der Eiweiß-Anteil oder die Gramm-Spanne:
  - 12 Einstellungen bestehen an den 40 Tellern, die beste mit „genau 4 Posten“.
  - In der Kreuzprüfung fallen alle durch: kleine Teller 1,31 und 39 %, ab 300 kcal 0,86.
  - Das ist klares Auswendiglernen der 9 kleinen Teller.

**Warum es nicht geht:** Die Antworten der KI zu kleinen Tellern sehen fast genauso aus wie ihre Antworten zu vollen Tellern, die sie zu leicht schätzt. Beide haben etwa 280 bis 450 kcal, 250 bis 400 g, 4 bis 6 Posten und die Stufe „mittel“. Eine Regel, die nur die Antwort der KI sieht, kann diese beiden Fälle nicht sicher trennen. Jede Verkleinerung trifft deshalb auch volle Teller, die schon zu niedrig liegen. Der Median ab 300 kcal liegt schon bei Fassung 8 nur knapp über der Grenze (0,91). Es dürfen höchstens 4 der 93 Schätzungen von oberhalb auf unter 0,90 rutschen.

## Risiken

- **Nur 9 kleine Teller** (27 Schätzungen) tragen die ganze Einstellung. Ein einziger Teller verschiebt den Median spürbar.
- **Volle Teller mit viel Gemüse** werden mitgetroffen, weil sie viele Gramm und wenig Kalorien haben. Beispiele:
  - Teller n5k-1565035858 (375 kcal): einmal von 0,93 auf 0,73
  - Teller n5k-1565107211 (524 kcal): einmal von 0,76 auf 0,67
  - Teller n5k-1561576767 (408 kcal): von 0,86 auf 0,74
- **Mehr Rückfragen:** Es sind 29 % statt 22,5 %, weil mehr Teller unter die Frage-Grenze der App (etwa 260 kcal) fallen.
- **Schwankung:** Die Zahl schwankt zwischen den Wiederholungen etwas mehr. Der größte Unterschied je Teller steigt von 1,25 auf 1,4. Das ist noch innerhalb der Grenze.
- **Nicht geprüft:** Getränke, Suppen und Schüsseln mit Flüssigkeit kommen in den 40 Tellern nicht vor. Darum habe ich sie über die Namen der Posten ausgenommen. Erkennt die KI so ein Gericht unter einem anderen Namen, greift die Korrektur trotzdem.
- **Keine Freigabe nur mit dieser Regel.** Freigegeben werden darf nur nach der Freigaberegel der Messlatte und mit deinem Ja.

## Für den Test-Strang (Nachrechnen)

- **Neuer Lauf mit Fassung 9:** Der Vermittler wendet die Korrektur schon an, bevor die Antwort gespeichert wird. `qa_bekannte_teller.py` muss dafür **nicht** geändert werden. Die Fragen und die Spanne der App rechnet das Skript ja aus der gespeicherten Antwort nach.
- **Alte Antworten aus Fassung 8 neu bewerten:** Vorher muss jede gespeicherte `antwort` so umgerechnet werden wie in `finalizeMeal` von Fassung 9:
  1. Faktor aus der kcal-Summe und der Gramm-Summe der Posten berechnen.
  2. Je Posten die Gramm mal Faktor auf 10 g runden, Eiweiß, Kohlenhydrate und Fett mal Faktor auf 1 g runden.
  3. Die kcal des Postens auf 5 kcal runden, gerechnet aus 4 × Eiweiß + 4 × Kohlenhydrate + 9 × Fett.
  4. `total` als Summe der Posten bilden.
  5. Bei Getränk, Suppe oder Alkohol nichts ändern.
- Das kann man vor `--nachrechnen` machen (so habe ich es lokal gemacht) oder in `schaetzungen()` direkt vor `q.teller_nachstellen`.
- Die Nachrechnung mit dem Werkzeug `qa_bekannte_teller.py --nachrechnen` ergibt genau die Zahlen der Spalte „eingestellt“ oben. 41 der 120 Antworten ändern sich.
