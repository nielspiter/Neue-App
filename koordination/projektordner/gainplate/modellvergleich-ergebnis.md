# GainPlate: günstigere KI-Modelle im Vergleich (Ergebnis)

Stand 2.12.2026, Test-Strang. Alle Modelle bekamen dieselbe Anweisung (gainplate@7) und dieselben 20 Einstell-Teller, je einmal. Gezählt wird nach G-15 Fassung d. Zum Vergleich steht Terra @7 auf denselben 20 Tellern darüber.

- Die Rohzahl der kleinen Teller ist die Schätzung der KI vor der Rückfrage.
- „Cent/Foto“ ist der Listenpreis ohne Zwischenspeicher-Rabatt. Bei Terra liegt er mit Rabatt real bei etwa 0,5 Cent.
- „Test-Nutzer (42)“ bedeutet 14 Tage mit 3 Fotos am Tag.
- „Abonnent (90/Monat)“ bedeutet 3 Fotos am Tag. Beides sind Annahmen.
- Kosten aller Vergleichsläufe zusammen: etwa 0,20 €.

| Modell | Teller | fehlt | kcal Abw. | ≤⅓ | weit | Median | klein Abw. / Median | kleine Teller (wahr → roh) | Eiweiß Abw. | Fragen | s/Foto | Cent/Foto | Test-Nutzer (42) | Abonnent (90/Monat) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| gpt-6.1-terra (gainplate@7) | 20 | 0 | 22 % | 80 % | 0 | 0.971 | 36 % / 1.25 | 220→285, 242→380, 257→420, 258→205, 274→300 | 41 % | 50 % | 18.0 | 0.837 | 0.352 € | 0.753 € |
| google/gemini-3-flash-preview (gainplate@7) | 20 | 0 | 21 % | 90 % | 0 | 0.926 | 31 % / 1.136 | 220→240, 242→385, 257→415, 258→230, 274→300 | 31 % | 70 % | 4.0 | 0.35 | 0.147 € | 0.315 € |
| google/gemini-3.1-flash-lite (gainplate@7) | 20 | 0 | 23 % | 90 % | 0 | 1.063 | 49 % / 1.277 | 220→280, 242→455, 257→490, 258→230, 274→345 | 28 % | 20 % | 2.7 | 0.209 | 0.088 € | 0.188 € |
| google/gemini-2.5-flash-lite (gainplate@7) | 20 | 0 | 27 % | 75 % | 1 | 1.194 | 46 % / 1.446 | 220→285, 242→485, 257→520, 258→280, 274→535 | 32 % | 95 % | 2.3 | 0.046 | 0.019 € | 0.041 € |
| anthropic/claude-haiku-5.5 (gainplate@7) | 20 | 3 | 31 % | 65 % | 2 | 1.068 | 70 % / 1.751 | 220→255, 242→610, 257→425, 258→300, 274→525 | 38 % | 25 % | 9.2 | 0.131 | 0.055 € | 0.117 € |
| meta-llama/llama-4-maverick (gainplate@7) | 20 | 0 | 30 % | 65 % | 2 | 1.018 | 67 % / 1.362 | 220→370, 242→890, 257→470, 258→90, 274→220 | 44 % | 60 % | 6.8 | 0.133 | 0.056 € | 0.12 € |
| qwen/qwen3-vl-30b-a3b-instruct (gainplate@7) | 20 | 0 | 34 % | 75 % | 2 | 1.024 | 81 % / 1.825 | 220→690, 242→725, 257→420, 258→295, 274→480 | 38 % | 100 % | 9.7 | 0.083 | 0.035 € | 0.075 € |

Gratis-Modell Gemma 4 31B: Es kam nur 1 von 20 Antworten. 16 Aufrufe scheiterten an der Gratis-Grenze, 3 fanden keinen Anbieter. Nicht brauchbar.

## Urteil nach Niels' Regel (mindestens gleich genau, höchstens halb so teuer)

**Gemini 3 Flash Preview** erfüllt sie auf dieser Stichprobe.

| | Terra @7 | Gemini 3 Flash Preview |
| --- | --- | --- |
| Kalorien: Abweichung | 22 % | 21 % |
| Höchstens ⅓ daneben | 80 % | 90 % |
| Weit daneben | 0 | 0 |
| Median | 0,97 | 0,93 |
| Kleine Teller: Abweichung / Median | 36 % / 1,25 | **31 % / 1,14** |
| Eiweiß: Abweichung | 41 % | 31 % |
| Cent je Foto | 0,84 | 0,35 (42 % von Terra) |
| Sekunden je Foto | 18 | 4 |

Gemini 3 Flash Preview trifft als einziges Modell **kleine Teller besser als Terra**.

Vorbehalte:

- Nur 20 Teller, je einmal geschätzt.
- Es fragt bei 70 % der Teller zurück. Die neue Frage-Regel aus @8 dürfte das deutlich senken.
- Der Name sagt „Preview“: Das Modell kann sich ändern oder wegfallen, und der Preis kann sich ändern.
- Rechnet man Terra mit Zwischenspeicher-Rabatt (etwa 0,5 Cent), ist Gemini nur noch etwa zwei Drittel so teuer. Gemini hat aber ebenfalls einen solchen Rabatt.

**Gemini 3.1 Flash-Lite** ist knapp dahinter.

- Kalorien: Abweichung 23 %, im Drittel 90 %, Median 1,06.
- Eiweiß: 28 %.
- Rückfragen: 20 %.
- Kosten: 0,21 Cent, also ein Viertel von Terra.
- Kleine Teller: 49 % / 1,28, damit schlechter als Terra.

Gemini 2.5 Flash-Lite, Haiku 5.5, Llama 4 Maverick und Qwen3-VL 30B sind klar ungenauer:

- Kalorien 27–34 % daneben.
- Weit daneben bis zu 2.
- Kleine Teller bis zu 81 % daneben.

## Empfehlung

1. **Vor einer Umstellung bestätigen.** Gemini 3 Flash Preview mit @8 an den 40 Einstell-Tellern ×3 laufen lassen: gleicher Satz und gleiche Frage-Regel wie Terra @8. Das kostet etwa 0,45 € und dauert etwa 5 Minuten. Erst wenn es dort mindestens gleich gut ist und die kleinen Teller hält, die Wertung mit diesem Modell.
2. **Für die echte App:** Gemini müsste direkt bei Google über das bezahlte Konto laufen. Dort werden die Daten nicht zum Training genutzt, OpenRouter nur für Tests. Dafür braucht der Proxy einen dritten Anbieter. Das ist eine Kern-Änderung, die Niels entscheidet.
3. **Kosten je Nutzer mit Gemini 3 Flash Preview:** etwa 0,15 € je Test-Nutzer und 0,32 € je Abonnent im Monat. Mit Terra sind es 0,35 € und 0,75 €, mit Rabatt etwa 0,22 € und 0,48 €.

---

# Bestätigungslauf: Gemini 3 Flash Preview mit @8, 40 Einstell-Teller ×3

Lauf 46909699348, 2.12.2026 15:04 UTC. Gleicher Satz und gleiches Rezept wie Terra @8.

| Fassung d | Terra @8 | Gemini 3 Flash Preview @8 | Grenze |
| --- | --- | --- | --- |
| Kalorien: Abweichung | 23 % | 24 % | ≤ 25 % ✓ beide |
| Kalorien: höchstens ⅓ / ½ daneben | 80 % / 91 % | 80 % / 94 % | ✓ beide |
| Weit daneben | 0 | 0 | ✓ beide |
| Median Zahl/wahr | 0,97 | 0,98 | ✓ beide |
| **Kleine Portionen** | 47 % / 1,43 ✗ | **38 % / 1,25** ✗ (knapp) | ≤ 35 % / ≤ 1,25 |
| Rückfragen | 22,5 % | 19 % | ≤ 40 % ✓ beide |
| **Eiweiß** (Abweichung, ⅓, Median) | 30 %, 77 %, 0,93 ✓ | 29 %, **68 %**, **0,84** ✗ | ⅓ ≥ 70 %, Median ≥ 0,90 |
| **Streuung** (gleicher Teller, 3 Versuche) | alle ≤ 1,25 ✓ | 95 % ≤ 1,3, ein Teller **1,63** ✗ | ≥ 85 % ≤ 1,3, keiner > 1,6 |
| Kosten je Foto (Skript, ohne Rabatt) | 0,89 Cent | **0,33 Cent** | |
| Sekunden je Foto | 19 | **4,9** | |

**Urteil:** Beide bestehen Fassung d nicht.

- Gemini trifft kleine Portionen deutlich besser. Es kostet ein Drittel und ist viermal schneller.
- Es schätzt aber Eiweiß zu niedrig (Median 0,84) und streut bei einem Teller zu stark. Bei beidem ist Terra besser.
- Nach Niels' Regel (mindestens gleich genau, höchstens halb so teuer) ist Gemini **nicht** klar gleich genau. Eine Umstellung ist damit nicht gedeckt.
- Lohnen könnte eine eigene kleine Anpassung des Rezepts an Gemini, vor allem beim Eiweiß.

## Gemini direkt bei Google (für die Entscheidung)

Quelle: [Google-Preisseite](https://ai.google.dev/gemini-api/docs/pricing), gelesen am 2.12.2026.

- **Preis gemini-3-flash-preview:** 0,50 $ Eingabe und 3,00 $ Ausgabe je 1 Mio. Token, gleich wie über OpenRouter.
- **Daten:** Im bezahlten Konto werden die Daten laut Google **nicht** zur Produktverbesserung genutzt. In der Gratis-Stufe schon, deshalb kommt die Gratis-Stufe für Nutzerfotos nicht in Frage.
- **„Preview“** heißt, nach meinem allgemeinen Wissen und nicht für dieses Modell nachgeprüft:
  - Google kann Modell und Verhalten noch ändern.
  - Die Grenzen für Anfragen sind meist enger.
  - Das Modell kann mit kurzer Ankündigung durch eine feste Fassung ersetzt oder abgeschaltet werden.
  
  Für eine App im Store ist das ein Risiko: Die Schätzqualität kann sich ohne unser Zutun ändern. Dann müsste man nachmessen.
- **Nicht-Vorschau mit ähnlicher Leistung:** Auf der Google-Seite stehen als feste Modelle:
  - **gemini-3.5-flash** zu 1,50 / 9,00 $. Das ist teurer als Terra (1 / 5 $), also kein Spargewinn.
  - **gemini-2.5-flash** zu 0,30 / 2,50 $. Das ist älter und nicht gemessen; der ähnlich alte 2.5 Flash-Lite war klar schlechter.
  - **gemini-3.1-flash-lite** zu 0,25 / 1,50 $. Gemessen auf 20 Tellern: Kalorien fast wie Terra, kleine Teller schlechter.
  
  Ob 3.1 Flash-Lite als Vorschau geführt wird, habe ich nicht geprüft.
