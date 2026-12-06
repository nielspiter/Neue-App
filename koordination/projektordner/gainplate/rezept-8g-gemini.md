# Rezept 8g: eine Gemini-Fassung des GainPlate-Rezepts

Stand 2.12.2026. Ein einziger Versuch, gebaut nur an den 40 öffentlichen Einstell-Tellern.
Ohne neuen KI-Aufruf, also ohne Kosten. Die verdeckten Wertungs-Teller habe ich nicht geöffnet.

## Kurz gesagt

- Gemini bekommt dieselbe Anweisung wie Terra (@8) und dazu sechs Zusatzregeln. Das ist Fassung **8g**.
- Terra und alle anderen Modelle bekommen @8 **wortgleich** wie bisher. Das prüft ein Test.
- **Ehrliches Urteil:** Ob 8g wirkt, lässt sich ohne neuen Lauf nicht messen. Meine Schätzung:
  - Die kleinen Portionen schafft Gemini dann wahrscheinlich knapp.
  - Beim Eiweiß hilft es etwas, aber **wohl nicht genug**.
  - Ob der eine streuende Teller ruhiger wird, kann ich nicht sagen.
- Für eine Umstellung auf Gemini reicht das nicht. Klarheit bringt nur ein Lauf mit 40 Tellern ×3. Er kostet etwa 0,40 €.
- Eine feste Nachrechnung nach der KI (z. B. „Fleisch mal 1,25“) habe ich geprüft und **verworfen**. Bei Tellern, die nicht zum Einstellen dienten, hilft sie beim Eiweiß nicht, und die Streuung wird schlechter.

## Woran es bei Gemini liegt (Teller für Teller)

Ich habe jeden Posten der 120 Gemini-Antworten neben die von Terra gelegt:

- **Die Werte je 100 g stimmen.** Gemini rechnet Hähnchen mit 31 g Eiweiß, Rind mit 28 g, Ei mit 13 g, genau wie Terra.
- **Fleisch wird zu leicht gewogen.** Auf denselben Tellern schätzt Gemini 100 bis 120 g, wo Terra 150 bis 170 g schätzt und richtig liegt.
  Beispiele: 120 g statt 153 g, 100 g statt 167 g, 80 g statt 133 g.
  Über alle 40 Teller fehlen bei reinem Fleisch zusammen rund 180 g Eiweiß.
- **Eiweiß steckt in Mischposten.** Statt „Rindfleisch“ und „Reis“ schreibt Gemini „Fleischpfanne mit Reis“ mit nur 10 g Eiweiß je 100 g.
  Ähnlich bei „Hähnchen in cremiger Sauce“ und „Pizza Hawaii“ (ohne eigenen Käse und Belag). Einmal wird Eiklar als „Weichkäse“ erkannt.
- **Bratfett doppelt:** Bratkartoffeln oder Speck enthalten ihr Fett schon, Gemini legt trotzdem oft „Bratöl 10 g“ dazu (21 Mal).
  Das macht vor allem kleine Teller zu groß.
- **Der streuende Teller** (Salat mit Hähnchen und Walnüssen, wahr 519 kcal) kam auf 465, 285 und 340 kcal.
  Der Unterschied: einmal mit Öl-Dressing und einmal ohne, dazu Hähnchen 100 oder 80 g und Walnüsse 30 oder 20 g.
  Gemini entscheidet solche Grenzfälle bei jedem Versuch neu.

## Die sechs Zusatzregeln (nur für Gemini)

1. Jede Eiweiß-Quelle ist ein eigener Posten, auch in Sauce, auf Reis oder auf der Pizza. Mischposten gibt es nur, wenn man die Teile wirklich nicht trennen kann.
2. Fleisch und Fisch nach Größe wiegen, nicht aus Gewohnheit 100 oder 120 g. Als Maß dient ein Stück so groß wie ein Kartenspiel (etwa 100 g) und die Haufen-Regel, die schon in @8 steht.
3. Den Eiweiß-Wert des genannten Lebensmittels aus der Liste nehmen (z. B. Parmesan 35), keinen niedrigeren Wert für das ganze Gericht.
4. Fett nur einmal zählen: kein extra Öl zu Bratkartoffeln, Pommes, Speck, Wurst oder Paniertem. Höchstens ein Öl-Posten je Teller, auf kleinen Tellern höchstens 1 Teelöffel.
5. Auf kleinen Tellern bei Beilagen und Obst die kleinere von zwei möglichen Größen nehmen, beim Eiweiß nicht.
6. „Gleiches Foto, gleiche Antwort“: Grenzfälle nach festen Regeln entscheiden. Wo möglich, Stücke zählen. Bei zwei möglichen Lebensmitteln das nehmen, das zum Rest des Tellers passt. Ist unklar, ob Dressing auf dem Salat ist: Ein Hauptsalat mit Fleisch, Fisch, Käse, Nüssen oder Croutons bekommt 1 Esslöffel, ein reiner Beilagensalat keins.

## Zahlen (Fassung d, nur die 40 öffentlichen Teller ×3)

| | Gemini @8 (Lauf 46909699348) | Grenze |
| --- | --- | --- |
| Kalorien: Abweichung, ⅓, ½, Median | 23,6 %, 80 %, 94 %, 0,98 | ≤ 25 %, ≥ 75 %, ≥ 90 %, 0,90–1,10 |
| Kleine Portionen: Abweichung, Median | 37,7 %, 1,25 | ≤ 35 %, ≤ 1,25 |
| Rückfragen | 19 % | ≤ 40 % |
| Eiweiß: Abweichung, ⅓, ½, Median | 28,6 %, 67,5 %, 85 %, 0,84 | ≤ 30 %, ≥ 70 %, ≥ 85 %, 0,90–1,10 |
| Streuung: Anteil bis 1,3, größter Wert | 95 %, 1,63 (ein Teller über 1,6) | ≥ 85 %, keiner über 1,6 |

Das Nachrechnen der gespeicherten Antworten ergibt genau diese Zahlen. Die Messung selbst ist also in Ordnung.

### Grobe Schätzung, was die Regeln bewirken könnten

Wie gut Gemini den neuen Regeln folgt, weiß niemand vorher. Darum habe ich nur einzelne Regeln an den gespeicherten Antworten durchgespielt:

- **Regel 4 (Fett nur einmal)**, als ob Gemini sie genau befolgt:
  - Kleine Portionen: 35,1 % und 1,22 (vorher 37,7 % und 1,25), also knapp an der Grenze.
  - Kalorien-Median: 0,93 (vorher 0,98).
  - Rückfragen: 22 %.
- **Regeln 1 und 2 (Fleisch)**, bestenfalls so, als wöge Gemini das Fleisch genau wie Terra:
  - Eiweiß-Median: 0,89.
  - Anteil höchstens ⅓ daneben: weiter 67,5 %.

  Selbst im besten Fall reicht das also nicht ganz für die Eiweiß-Grenzen. Gemini schätzt auch die übrigen Posten etwas leichter.
- **Regel 6 (Streuung):** Wie stark sie wirkt, lässt sich nicht nachrechnen.

### Geprüfte feste Nachrechnung (verworfen)

Diese Varianten lassen sich mit den gespeicherten Antworten nachrechnen. Die Werte habe ich zweimal bestimmt:

- **„eingestellt“:** an allen 40 Tellern ausgesucht.
- **„Gegenprobe“:** jeden Teller einmal weggelassen, die Werte an den übrigen 39 ausgesucht und am weggelassenen geprüft.

| Variante | Eiweiß (Abw., ⅓, ½, Median) | Kleine Portionen | Streuung (bis 1,3, größter) | Rückfragen |
| --- | --- | --- | --- | --- |
| ohne (Gemini @8) | 28,6 %, 67,5 %, 85 %, 0,84 | 37,7 %, 1,25 | 95 %, 1,63 | 19 % |
| Fleisch ab 120 g ×1,2–1,3, eingestellt | 27,5 %, 70 %, 85 %, 0,89 | 37,7 %, 1,25 | 95 %, 1,63 | 19 % |
| dasselbe, Gegenprobe | 28,2 %, 69,2 %, 85 %, 0,89 | 39,4 %, 1,28 | 92,5 %, 1,63 | 18 % |
| kleine Teller (unter 400 kcal) ohne Fleisch ×0,85, eingestellt | 28,9 %, 71,7 %, 85 %, 0,84 | 28,7 %, 1,11 | 87,5 %, 1,72 | 30 % |
| dasselbe, Gegenprobe | 29,4 %, 70,8 %, 84 %, 0,84 | 29,5 %, 1,11 | 87,5 %, 1,72 | 30 % |
| beides, eingestellt | 27,7 %, 70,8 %, 85 %, 0,89 | 28,7 %, 1,11 | 87,5 %, 1,72 | 28 % |
| beides, Gegenprobe | 30,8 %, 68,3 %, 83 %, 0,88 | 29,9 %, 1,11 | 87,5 %, 1,66 | 27 % |

**Warum verworfen:**

- Beim Eiweiß bleibt in der Gegenprobe nichts übrig: Das Fleisch hochzurechnen macht schon zu hohe Teller noch höher.
- Die Kürzung kleiner Teller hilft dort zwar, aber:
  - Die Streuung wird schlechter (größter Wert 1,72 statt 1,63). Ob ein Teller knapp über oder unter der Grenze liegt, ändert sich von Versuch zu Versuch.
  - Es gibt mehr Rückfragen.
- Außerdem weiß die Nachrechnung im Vermittler nicht, welches Modell geantwortet hat. Sie würde also auch Terra treffen.

## Was im Code steht (Zweig gp-recipe8g)

- `proxy/src/recipes/gainplate.ts`:
  - `GEMINI_RULES_8G`: die sechs Regeln.
  - `isGeminiModel(model)`: erkennt ein Gemini-Modell am Namen.
  - `recipe.systemFor(model, language)`: @8, bei Gemini plus die Regeln.
  - `recipe.versionFor(model)`: „8g“ bei Gemini, sonst „8“.
  - Die Nachrechnung `finalizeMeal` ist unverändert.
- Test in `proxy/test/gainplate.test.ts`: Für Nicht-Gemini-Modelle ist die Anweisung wortgleich @8, für Gemini ist sie @8 plus die Regeln.

**Noch nicht angeschlossen.** Der Vermittler (`proxy/src/index.ts`) kennt das Modell zwar, ruft aber nur `system(language)` auf. Damit 8g wirklich bei Gemini ankommt, braucht der Kern eine kleine Änderung. Ich habe sie bewusst nicht gemacht:

- `proxy/src/recipes/types.ts`: Zwei freiwillige Felder in `AnalysisRecipe`:
  - `systemFor?(model: string, language: string): string`
  - `versionFor?(model: string): string`
- `proxy/src/index.ts`, in `handleAnalyze`:
  - Statt `recipe.system(language)` heißt es `recipe.systemFor ? recipe.systemFor(model, language) : recipe.system(language)`.
  - Statt `recipe.version ?? "1"` heißt es `recipe.versionFor?.(model) ?? recipe.version ?? "1"`.
  - Dann steht im Ergebnis `gainplate@8g`.
- Für den Testlauf über OpenRouter (`qa/testfotos/local_proxy.ts`) genügt das. Im fertigen Vermittler gibt es heute nur OpenAI und Anthropic. Ein Gemini-Zugang wäre dort ein eigener Schritt.

## Empfehlung

- Terra @8 bleibt, wie es ist.
- 8g lohnt höchstens **einen** Messlauf (40 Teller ×3, etwa 0,40 €), nachdem der Kern die zwei Zeilen bekommen hat.
- Nach meiner Schätzung wird Gemini beim Eiweiß auch dann wahrscheinlich knapp unter der Grenze bleiben.
