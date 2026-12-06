# GainPlate: günstigere KI-Modelle testen (Plan)

Stand: 2.12.2026, Test-Strang. Auftrag von Niels (2.12. 10:53 UTC): Wir arbeiten weiter mit ChatGPT (OpenAI, Terra) und testen parallel alle verfügbaren billigeren oder kostenlosen Modelle.

Es ist alles vorbereitet. Es lief noch kein Aufruf.

## Was technisch bereitsteht (Zweig 3eas0q, Commit a7f31e3f)

**Neuer Anbieter-Weg nur für die Tests.** Er läuft über OpenRouter, eine Sammel-Schnittstelle, die viele Modelle unter einer OpenAI-ähnlichen Adresse anbietet.

- Adresse: `https://openrouter.ai/api/v1/chat/completions`.
- Das Bild geht als data-URL mit, das feste JSON-Format über `response_format` (Typ json_schema, strict).
- Geprüft auf den Seiten [Structured Outputs](https://openrouter.ai/docs/guides/features/structured-outputs) und [Bilder](https://openrouter.ai/docs/guides/overview/multimodal/llms-full.txt), gelesen am 2.12.
- Die ausgelieferte App und der Proxy bleiben unverändert.
- Es gehen nur öffentliche Testfotos (Nutrition5k) raus, keine Nutzerdaten.

**Prüfung vor jedem Lauf.** Bevor ein Lauf startet, fragt das Skript die öffentliche Modellliste von OpenRouter ab und prüft drei Dinge:

- Gibt es das Modell?
- Kann es Bilder lesen?
- Kann es festes JSON liefern?

Falls nicht, bricht der Lauf ab, bevor etwas kostet. Der Listenpreis kommt direkt aus dieser Liste.

**Kosten.** Gezählt werden die Token je Aufruf. Wenn OpenRouter den abgerechneten Betrag mitschickt, zählt dieser Betrag.

**Datenschutz-Schalter.** Der Lauf nutzt nur Anbieter, die die Daten nicht zum Training verwenden (`data_collection: deny`). Für Gratis-Modelle muss man das ausnahmsweise erlauben, sonst gibt es dort oft keinen Anbieter. Das ist für öffentliche Testfotos unkritisch.

**Neue Eingaben im Workflow „KI-Testfotos“:**

- `anbieter = openrouter`
- `teller_satz = vergleich`: jeder zweite der 40 Einstell-Teller, also 20 Teller, alle drei Teile gemischt. Es werden keine Wertungs- und keine verdeckten Teller verbraucht.

**Schlüssel.** Das Repo-Geheimnis heißt `OPENROUTER_API_KEY`. Niels legt es selbst an, dazu ein kleines Guthaben.

Nicht selbst nachgelesen, sondern aus dem Gedächtnis:

- die genaue Schreibweise von `provider.require_parameters` und `provider.data_collection`,
- `usage.include`.

Der erste Lauf zeigt, ob das stimmt. Bei einem Fehler bricht er ab, ohne nennenswerte Kosten.

## Kandidaten

Grundlage der Kostenschätzung je Foto, mit der Anweisung gainplate@7:

- etwa 4.000 Token Anweisung,
- 300 bis 600 Token Bild,
- etwa 450 Token Antwort,
- Denk-Modelle brauchen mehr.

Die Preise sind Listenpreise in US-Dollar je 1 Million Token. Umrechnung: 1 $ = 0,95 €.

| Modell (vermutete Kennung bei OpenRouter) | Preis Eingabe / Ausgabe | Quelle | ca. Cent je Foto | je Nutzer bei 90 Fotos/Monat |
| --- | --- | --- | --- | --- |
| **Heute: OpenAI Terra** (gpt-6.1-terra) | 1,00 / 5,00 | Workflow-Preisliste | **0,8** (gemessen 0,64 mit @5) | **0,72 €** |
| Google Gemini 2.5 Flash-Lite (`google/gemini-2.5-flash-lite`) | 0,10 / 0,40 | [Google-Preisseite](https://ai.google.dev/gemini-api/docs/pricing) | 0,06 | 0,05 € |
| Google Gemini 3.1 Flash-Lite (`google/gemini-3.1-flash-lite`) | 0,25 / 1,50 | Google-Preisseite | 0,17 | 0,15 € |
| Google Gemini 3 Flash Preview (`google/gemini-3-flash-preview`) | 0,50 / 3,00 | Google-Preisseite | 0,34 | 0,31 € |
| Anthropic Claude Haiku 5.5 (`anthropic/claude-haiku-5.5`) | 0,10 / 0,50 (bis 100.000 Token je Anfrage) | [Anthropic-Preisseite](https://platform.claude.com/docs/en/about-claude/pricing?m=1) | 0,06 | 0,06 € |
| Qwen3-VL 30B A3B, offenes Modell (`qwen/qwen3-vl-30b-a3b-instruct`) | 0,15 / 0,60 | [OpenRouter-Modellseite](https://openrouter.ai/models/qwen/qwen3-vl-30b-a3b-instruct) | 0,09 | 0,08 € |
| Ein Llama-Vision-Modell (z. B. Llama 4 Scout) | nicht geprüft | Modellliste beim Lauf | ca. 0,05–0,1 | ca. 0,05–0,1 € |
| Gratis-Modelle mit Bild (Endung `:free`) | 0 | [OpenRouter-Grenzen](https://openrouter.ai/docs/api/reference/limits.md) | 0 | 0 € |
| Nur zum Vergleich: OpenAI „GPT-6 Luna“ | laut Presse 0,10 / 0,50 | [Artikel](https://www.implicator.ai/claude-haiku-5-5-matches-gpt-6-luna-pricing/), nicht offiziell geprüft | ca. 0,06 | ca. 0,06 € |

Hinweise zu den Kandidaten:

- **Gratis-Modelle:**
  - 20 Anfragen je Minute.
  - 50 Anfragen je Tag. Ab 10 $ gekauftem Guthaben sind es 1.000 je Tag.
  - Für die echte App sind sie ungeeignet: unzuverlässige Grenzen, und manche Anbieter speichern Eingaben.
- **Googles eigene Gratis-Stufe** nutzt die Daten zur Produktverbesserung. Für Fotos echter Nutzer kommt sie deshalb nicht in Frage, für den Test braucht man sie nicht.
- **Qwen3-VL 32B** wird bei OpenRouter seit 8.11. von keinem Anbieter mehr angeboten. Deshalb nehme ich 30B A3B.
- **Gemini 3.8 Flash** (laut einer Vergleichsseite 0,75 / 3,75, ab 1.1.2027 doppelt so teuer) und **Gemini 4** stehen nicht auf Googles Preisseite. Wegen des Preises sind sie nicht eingeplant.
- **Luna:** OpenAI direkt (ohne OpenRouter) ginge auch über den bestehenden Weg. Dafür bräuchte es aber die genaue Modellkennung und einen Preiseintrag im Workflow. Das ergänze ich, sobald die Kennung feststeht.

## Messplan

1. **Was gemessen wird.**
   - Gleiche Anweisung für alle: gainplate@7, `rezept_stand=4a5b7fab`.
   - 20 Einstell-Teller, je Modell einmal: `teller_satz=vergleich`, `wiederholungen=1`.
2. **Auswertung.**
   - Wie G-15 Fassung d: angezeigte Circa-Zahl nach der Rückfrage, mittlere Abweichung, im Drittel, in der Hälfte, weit daneben, Median, kleine Portionen, Fragenanteil, Eiweiß.
   - Dazu Kosten je Foto aus den echten Token (davon zwischengespeichert, davon Nachdenken) und je Nutzer bei 90 Fotos im Monat.
   - Dazu Sekunden je Foto.
   - Mit nur 20 Tellern × 1 ist das eine Vorauswahl, keine Freigabe.
3. **Klar durchgefallen** heißt: mittlere Abweichung kcal über 40 %, oder mehr als 2 von 20 weit daneben, oder mehr als 2 fehlende bzw. kaputte Antworten. Ein solches Modell wird nicht wiederholt.
4. **Die besten ein bis zwei Modelle** bekommen danach den vollen Wertungslauf: 20 frische Teller × 3, wie Terra. Die Kosten für dieses Modell liegen bei unter 0,15 € je Lauf.
5. **Reihenfolge der Starts** (je Start eine Eingabe `model=`): Flash-Lite 2.5, Haiku 5.5, Qwen3-VL 30B, Flash-Lite 3.1, Gemini 3 Flash Preview, ein Llama-Vision-Modell, ein Gratis-Modell.

Startwerte je Lauf, auf ref `claude/project-thread-3eas0q`:

```
recipes=teller  anbieter=openrouter  model=<Kennung>  teller_satz=vergleich  wiederholungen=1  rezept_stand=4a5b7fab
```

## Erwartete Kosten

- **6 bezahlte Modelle × 20 Fotos:** etwa 0,15–0,30 €, mit Puffer für Denk-Token höchstens 0,50 €.
- **Gratis-Modell:** 0 €.
- **Folge-Wertungsläufe** für die besten 1–2 Modelle: je unter 0,15 €.
- **Guthaben bei OpenRouter:** Es muss im Voraus geladen werden. Das macht Niels selbst. 10 $ reichen weit und schalten zusätzlich 1.000 Gratis-Anfragen je Tag frei. Ob beim Aufladen eine Gebühr anfällt, habe ich nicht geprüft.
- **OpenAI-Deckel:** Die Läufe zählen im Budget-Protokoll mit, der OpenAI-Deckel von 50 €/Monat bleibt unberührt.

## Was danach zu entscheiden wäre (nicht jetzt)

Ist ein günstiges Modell genauso genau wie Terra? Dann sinken die Kosten je Nutzer von etwa 0,72 € auf 0,05–0,30 € im Monat. Für die echte App bräuchte der Proxy dann einen zweiten Anbieter. Das ist eine Kern-Änderung und kommt mit Empfehlung auf die Entscheidungs-Liste.
