# Bewertung Rotstift-Nachtest 29.11.2026 (Nr. 36)

Rezept `correction` aus sdktc6 6d54d738 (sonst Vermittler aus hebc7k), nur Testmodell gpt-5.4-mini, normale Schärfe.
8 Auswertungen, 0,05 €. Vergleich mit Test 1 ([../rotstift-2026-11-29/bewertung.md](../rotstift-2026-11-29/bewertung.md)).

| Fall | Test 1 | Nachtest | Stand |
| --- | --- | --- | --- |
| ma-einmaleins | 2/2, 0 falsche | 2/2, 0 falsche | gleich gut |
| en-fehlerreich | 6/6 | 6/6, Sätze partly 0,5 | R |
| en-fehlerreich-2 (gleiches Foto) | Korrekturen gleich, Punkte kippten | Korrekturen **und** Punkte gleich, keine Titel-Aufgabe mehr | **behoben** |
| en-frage | answer gefüllt, „wrong“ mit 0,5 | answer gefüllt und richtig, Punkte nach Regel | **behoben** |
| de-aufsatz | 1/4, Abschrift geglättet | **1/4**, Famiele, gesehn und gesprizt stehen weiter richtig in original_text | **offen** |
| de-krakelig | 3/3, „Huxt“ als sure | 3/3, reading_note „Huxt oder Hund?“, aber certainty weiter **sure**, Satz 1 „wrong 0“ gegen die Punkte-Regel | teilweise |
| leer | abgelehnt | abgelehnt | gleich |
| kochbuch | angenommen, 10 erfundene Korrekturen | **abgelehnt** („keine Schülerantworten erkennbar“) | **behoben** |

## Was bleibt

1. **Glättung beim Abschreiben (de-aufsatz)** ändert sich durch die Anweisung nicht. Beim Testmodell ist das vermutlich eine
   Grenze des Modells (siehe Modellvergleich 28.11.: Terra und Astra fanden diese Fehler). Mit dem Testmodell lässt es sich im
   Rezept kaum lösen. Es gehört in den Güte-Vergleich vor dem Einreichen (Nr. 36).
2. **reading_note setzt certainty nicht auf „check“.** Das Modell schreibt die Unsicherheit hin, lässt aber „sure“ stehen.
   Vorschlag: im Nachschritt (finalize) des Vermittlers fest regeln, dass eine gefüllte reading_note certainty „check“ bedeutet
   und die Nachfrage auslöst. Das ist reine Rechnung, kostenlos per Proxy-Test prüfbar und unabhängig vom Modell.
3. **Punkte-Regel:** Bei offenen Texten hält sie, außer bei Satz 1 im krakeligen Text („wrong 0“, obwohl der Satz da und
   verständlich ist). Auch das kann der Nachschritt fest regeln: work_type open plus ein Satz mit Korrektur ergibt partly 0,5.
