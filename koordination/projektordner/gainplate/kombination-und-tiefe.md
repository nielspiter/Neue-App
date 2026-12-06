# GainPlate: Kombination Terra + Gemini, Gemini allein, Tiefensensor-Plan

Stand 2.12.2026, Test-Strang. Alles ist aus gespeicherten Antworten nachgerechnet, es gab keine neuen bezahlten Aufrufe.

**Datengrundlage**

- Terra @8: Lauf 46888206284.
- Gemini 3 Flash Preview @8: Lauf 46909699348.
- Beide auf denselben 40 Einstell-Tellern, je dreimal geschätzt.

**Grenzen für kleine Portionen**

- Alte Grenze: Abweichung höchstens 35 %, Median höchstens 1,25.
- Absicherung K (Prüfer 535e58cb): Abweichung höchstens 50 %, Median höchstens 1,5, mittlerer Fehler höchstens 125 kcal, kein Teller dreimal weit daneben.

**Gegenprobe:** Jeder der 40 Teller wurde einmal weggelassen. Gezählt ist, wie oft sich das Urteil dadurch ändert. Je kleiner die Zahl, desto stabiler ist das Ergebnis.

## Ergebnis (Fassung d)

| Variante | Kalorien gesamt | klein alt (35 % / 1,25) | klein mit K | Eiweiß | Streuung | Cent je Foto¹ | Gegenprobe: Urteil kippt |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Terra allein** | ✓ 23 %, ⅓ 80 %, Median 0,97 | ✗ 47 % / 1,43 | ✓ 47 % / 1,43 / 115 kcal | ✓ 29,8 % (Grenze 30) | ✓ | 0,89 | Eiweiß in 20 von 40 Fällen (Messerschneide), K in 2 |
| **Gemini allein** | ✓ 24 %, ⅓ 80 %, Median 0,98 | ✗ knapp 38 % / 1,25 | ✓ 38 % / 1,25 / 92 kcal | ✗ ⅓ 68 %, Median 0,84 | ✗ ein Teller 1,63 | 0,33 | Streuung in 1, klein alt in 2 |
| Kombi unter 300, Eiweiß von Terra | ✓ 22 % | ✗ 46 % / 1,43 | ✓ | ✓ 29,8 % | ✓ | 0,93 | Eiweiß in 20 |
| Kombi unter 300, Eiweiß mitgezogen | ✓ | ✗ | ✓ | ✗ 30,6 % | ✓ | 0,93 | Eiweiß in 4 |
| Kombi unter 350, beide Eiweiß-Arten | ✓ knapp (½ genau 90 %) | ✗ 44 % / 1,42 | ✓ | Terra-Eiweiß ✓, mitgezogen ✗ | ✗ 1,63 | 0,98 | Kalorien in 35 (knapp) |
| Kombi unter 400, beide Eiweiß-Arten | ✓ knapp | ✗ 42 % / 1,36 | ✓ | Terra-Eiweiß ✓, mitgezogen ✗ | ✗ 1,63 | 1,02 | Kalorien in 35 |

¹ Laut Skript, ohne Zwischenspeicher-Rabatt. Bei der Kombination wird Gemini nur ein zweites Mal gefragt, wenn Terras Zahl unter der Schwelle liegt. Das betrifft 14 %, 29 % bzw. 41 % der Fotos.

**Warum die Kombination kaum hilft:** Die Schwelle hängt an Terras Zahl. Terra schätzt kleine Teller aber zu hoch, zum Beispiel 242 kcal auf ca. 450. Genau diese Teller rutschen deshalb nicht unter die Schwelle. Bei höheren Schwellen mischen sich die Zahlen beider Modelle bei demselben Teller, und dann reißt die Streuung.

## Empfehlung

1. **Kombination: nein.** Sie bringt kaum etwas, kostet mehr und macht die App verwickelter.
2. **Terra mit Absicherung K besteht heute alles.** Beim Eiweiß ist es aber eine Messerschneide: 29,8 % bei einer Grenze von 30 %, und in der Gegenprobe kippt das Urteil in der Hälfte der Fälle. Die Wertung an frischen Tellern kann daran scheitern.
3. **Gemini allein lohnt sich wirtschaftlich deutlich.**
   - Je Abonnent mit 90 Fotos im Monat kostet es etwa 0,29 € statt 0,80 € (Skriptpreise). Bei 5 $ Umsatz sind das etwa 6 % statt 17 %.
   - Dazu ist es viermal schneller.
   - Es fällt heute aber an zwei Stellen durch: Eiweiß zu niedrig (Median 0,84) und ein Teller mit Streuung 1,63.
   - Mein Vorschlag: einmal das Rezept für Gemini beim Eiweiß nachschärfen (GainPlate-Strang, ohne Kosten) und dann **einen** Lauf 40×3 mit Gemini machen, etwa 0,40 €.
     - Besteht Gemini dann mit K, umstellen.
     - Wenn nicht, bleibt es bei Terra mit K.
   - Beides kann danach in die Wertung, mit dem Modell, das erscheinen soll.
4. **Vorbehalte bei Gemini:**
   - „Preview“: Verhalten und Preis können sich ändern. Die monatliche Modellprüfung fängt das auf.
   - In der App nur über Googles bezahltes Konto: Dort werden die Daten nicht zum Training genutzt.
   - Das ist eine Kern-Änderung, ein dritter Anbieter im Proxy.

## Tiefensensor: Auswertung von Niels' gewogenen Fotos

**Ziel:** Zeigen, ob die gemessene Bildgröße (`scene_size` aus dem Tiefensensor) die Schätzung verbessert. Dafür gibt es dasselbe Motiv einmal mit und einmal ohne Tiefe.

**Was die App je Foto speichern und exportieren muss.** Alles lokal. Niels teilt die Daten selbst über „Teilen“ als ZIP-Datei.

- Das Foto genau so, wie es an die KI geht (JPEG nach dem Verkleinern).
- Den Text `scene_size`, den die App aus der Tiefe bildet, und ob Tiefe vorhanden war.
- Die gewogenen Gesamtgramm, die Niels mit der Küchenwaage misst. Optional die Gramm je Bestandteil und die Bestandteile als Stichworte.
- Tellergröße (Durchmesser in cm), iPhone-Modell, Datum.
- Kein Name und kein Ort. Die Standortdaten im Foto entfernt die App ohnehin.

**Was verglichen wird**

- In erster Linie die **geschätzten Gramm** gegen die gewogenen Gramm. Genau dabei hilft die Tiefe, und es braucht keine Nährwert-Datenbank.
- Kalorien nur, wenn Niels die Bestandteile nennt.
- Urteil „Tiefe hilft“: Die mittlere Abweichung der Gramm sinkt um mindestens 5 Prozentpunkte, und die Schätzung wird bei höchstens 30 % der Motive schlechter.

**Aufrufe und Kosten**

- 20 Motive × 2 Fassungen (mit und ohne Tiefe) × 2 Wiederholungen = 80 Aufrufe.
- Mit Gemini etwa 0,26 €, mit Terra etwa 0,70 € (Skriptpreise).
- Ein einziger Lauf.

**Technik**

- Das Prüfskript muss je Fall einen Kontext mitschicken können, nämlich `scene_size`. Das ist eine kleine Änderung, die ich mache, sobald das Export-Format steht.
- Der Export selbst ist eine App-Funktion. Er gehört zum Kern bzw. zum GainPlate-Strang, eventuell als versteckter Entwickler-Schalter.
