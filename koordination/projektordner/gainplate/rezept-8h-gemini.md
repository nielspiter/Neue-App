# Rezept 8h für Gemini: Eiweiß nachgeschärft

Stand 2.12.2026. Commit 9b5f6492 auf rszyxa. Gebaut nur an den 40 öffentlichen Einstell-Tellern; die verdeckten Wertungs-Teller habe ich nicht geöffnet.

## Was 8h ist

- **8h = 8g plus drei Zusätze:**
  - Jede Eiweiß-Quelle wird aus Fläche und Höhe gewogen. Stücke, Scheiben, Eier und Löffel werden gezählt.
  - Sind zwei Größen möglich, nimmt Gemini die größere. Gemini wiegt Eiweiß-Quellen sonst zu leicht.
  - Die Eiweiß-Summe ist die Summe der einzelnen Posten.
- **Wer was bekommt:**
  - Nur Gemini bekommt die Zusatzregeln, also der Anbieter „google“ oder ein Modell mit „gemini“ im Namen.
  - Terra und alle anderen Modelle bekommen @8 wortgleich. Ein Test prüft das.
- **Schnittstelle zum Kern:** `system(language, target)` und `versionFor(target)` passen zum Kern ab vw10q6 05a6b1b4 (`ModelTarget`). Die gemeldete Fassung ist „8h“.

## Ehrliche Obergrenze (aus den gespeicherten Gemini-Antworten, ohne neuen Aufruf)

| Annahme | Eiweiß: Abweichung, ⅓, ½, Median | Ergebnis |
| --- | --- | --- |
| Gemini @8 wie gemessen | 28,6 %, 67,5 %, 85 %, 0,84 | durchgefallen |
| Regeln schließen die halbe Lücke zu Terras Eiweiß | 27,3 %, 73 %, 90 %, 0,895 | Median knapp unter 0,90, sonst bestanden |
| Regeln schließen die ganze Lücke zu Terras Eiweiß | 29,7 %, 71 %, 92,5 %, 0,94 | bestanden, aber knapp wie bei Terra |
| Feste Nachrechnung „Eiweiß ×1,10 bis ×1,19“ | etwa 31 %, 71–72 %, 82–83 % | verworfen, Abweichung und ½ reißen |

- **Damit Gemini besteht, muss zweierlei klappen:**
  - Gemini muss mindestens etwa 60 % der Eiweiß-Lücke zu Terra schließen.
  - Der streuende Salat-Teller (1,63) muss durch die Regel „gleiches Foto, gleiche Antwort“ ruhiger werden.
- **Meine Einschätzung:** Die Chance liegt bei etwa einem Viertel bis einem Drittel. Selbst im besten Fall ist das Eiweiß so knapp wie bei Terra.
- **Warum sich der Lauf trotzdem lohnt:** Er kostet etwa 0,40 €. Gemini spart je Abonnent etwa 0,50 € im Monat und ist viermal schneller.
