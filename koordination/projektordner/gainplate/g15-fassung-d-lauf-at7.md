# GainPlate @7: Messung an den 40 Einstell-Tellern (Fassung d)

- Lauf 46884382447, 2.12.2026 12:59 UTC.
- Modell Terra, Rezept gainplate@7 (4a5b7fab).
- 40 Teller, je einmal geschätzt.
- Bericht im Repo: `docs/qualitaet/teller/gainplate-gainplate-7-gpt-6-1-terra-20261202-1259.md`.

## Ergebnis

Kalorien sind deutlich besser als mit @5. Zwei Grenzen sind noch gerissen: kleine Portionen und der Anteil der Rückfragen.

### Kalorien

| Kalorien | @5 (Lauf 1, 40×3) | **@7 (40×1)** | Grenze Fassung d |
| --- | --- | --- | --- |
| Mittlere Abweichung | 26 % | **22 %** | ≤ 25 % ✓ |
| Höchstens ⅓ daneben | 78 % | **85 %** | ≥ 75 % ✓ |
| Höchstens ½ daneben | 90 % | **92,5 %** | ≥ 90 % ✓ |
| Weit daneben | 2 | **0** | ≤ 3 % ✓ |
| Median Zahl/wahr | 1,06 | **0,99** | 0,90–1,10 ✓ |
| Kleine Portionen (unter 300 kcal): Abweichung | 53 % | **38 %** | ≤ 35 % ✗ |
| Kleine Portionen: Median | 1,45 | **1,25** | ≤ 1,25 ✓ (genau auf der Grenze) |
| Ab 300 kcal: Abweichung | 18 % | 17 % | – |
| Ab 300 kcal: Median | – | **0,90** | leicht zu niedrig, wie vom GainPlate-Strang erwartet |
| Rückfragen | 49 % | **50 %** | ≤ 40 % ✗ |
| Fehlende Antworten | 0 | 0 | ≤ 3 von 120 ✓ |

### Eiweiß

| Eiweiß | @7 | Grenze |
| --- | --- | --- |
| Mittlere Abweichung | 33 % | ≤ 30 % ✗ |
| Höchstens ⅓ daneben | 68 % | ≥ 70 % ✗ |
| Höchstens ½ daneben | 85 % | ≥ 85 % ✓ |
| Median | 0,895 | 0,90–1,10 ✗ (knapp darunter) |

Die Streuung ist nicht gemessen, weil jeder Teller nur einmal geschätzt wurde.

## Woran es hängt

- **Rückfragen.**
  - Die KI fragt bei 18 von 40 Tellern nach der Portion und bei 1 nach dem Teller. Das sind 50 %, obwohl die Anweisung höchstens etwa jeden vierten Teller sagt.
  - Bei 7 Tellern meldet sie „Menge nicht sichtbar“.
  - Die Rückfrage hilft der Zahl. Es sind aber zu viele.
- **Kleine Portionen.** Neun Teller liegen unter 300 kcal. Drei davon werden stark überschätzt:
  - 253 → ca. 500 kcal,
  - 257 → ca. 400 kcal,
  - 242 → ca. 400 kcal.
  
  Die übrigen sechs liegen gut.
- **Eiweiß** ist eher zu niedrig geschätzt (Median 0,895).

## Kosten je Foto, jetzt mit echter Aufteilung

| | je Foto |
| --- | --- |
| Eingabe | 4.046 Token, davon **89 % aus dem Zwischenspeicher** |
| Ausgabe | 953 Token, davon **die Hälfte verdecktes Nachdenken** (477) |
| Laut Skript (ohne Rabatt gerechnet) | 0,84 Cent |
| Mit üblichem Zwischenspeicher-Rabatt (90 % auf gespeicherte Eingabe, für Terra nicht nachgeprüft) | **ca. 0,53 Cent** |

Der Zwischenspeicher greift also schon von selbst. Die größten Kostenteile sind jetzt:

- die Antwort mit 0,23 Cent,
- das Nachdenken mit 0,23 Cent.

Ein Lauf mit geringerem Denkaufwand (Hebel f) könnte das Nachdenken etwa halbieren. Er müsste aber gemessen werden.

## Empfehlung

Die Wertung mit 20 frischen Tellern × 3 **jetzt noch nicht** starten. An den Einstell-Tellern reißt @7 noch zwei Grenzen: kleine Portionen und Rückfragen. Die frischen Teller wären damit verbraucht, ohne dass Bestehen realistisch ist.

Stattdessen:

1. **GainPlate @8 vorbereiten:**
   - Rückfragen auf höchstens etwa 35 % begrenzen, zum Beispiel nur fragen, wenn die Menge nicht sichtbar ist oder die Portion die Zahl um mehr als etwa ein Viertel verschieben würde.
   - Die drei überschätzten kleinen Teller ansehen.
   - Eiweiß leicht anheben.
2. **Einen der beiden schon freigegebenen Läufe** für @8 an den Einstell-Tellern nutzen, besser 40×3, damit auch die Streuung gemessen wird. Kosten nach Skript etwa 1,00 €, mit Rabatt etwa 0,65 €.
3. **Erst wenn dort alles grün ist:** Wertung, danach der verdeckte Satz.

---

# Nachtrag: @8 an den 40 Einstell-Tellern, 40×3 (Lauf 46888206284, 13:48 UTC)

| Kalorien | @7 (40×1) | **@8 (40×3)** | Grenze |
| --- | --- | --- | --- |
| Mittlere Abweichung | 22 % | **23 %** | ≤ 25 % ✓ |
| Höchstens ⅓ / ½ daneben | 85 % / 92,5 % | **80 % / 91 %** | ≥ 75 % / 90 % ✓ |
| Weit daneben | 0 | **0** | ✓ |
| Median | 0,99 | **0,97** | ✓ |
| Rückfragen | 50 % | **22,5 %** | ≤ 40 % ✓ |
| Streuung | – | **alle 40 Teller höchstens 1,25-fach** | ✓ |
| Kleine Portionen: Abweichung / Median | 38 % / 1,25 | **47 % / 1,43** | ≤ 35 % / ≤ 1,25 ✗ |
| Eiweiß: Abweichung, ⅓, ½, Median | 33 %, 68 %, 85 %, 0,90 | **30 %, 77 %, 91 %, 0,93** | ✓ (jetzt bestanden) |

Damit ist alles bestanden bis auf die kleinen Portionen.

**Ursache.** Die KI schätzt kleine Teller schon in der Rohzahl zu hoch:

- 242 kcal → ca. 450,
- 247 → 400,
- 253 → 500,
- 257 → 400.

Mit @7 fing die Portionsfrage das teilweise ab. Die fällt bei @8 weg.

**Nachgerechnet, ohne Kosten:** Selbst wenn die App bei jeder Schätzung unter 500 kcal nach der Portion fragt, bleibt der Median der kleinen Teller bei 1,28. Die Rückfragen stiegen dann auf 78 %. Die Antwortstufen „klein / mittel / groß“ sind zu grob für eine 1,6-fache Überschätzung. Über die Frage-Regel ist das also nicht zu lösen. Es ist eine Grenze des Modells.

**Kosten:** 0,89 Cent je Foto laut Skript. Mit Zwischenspeicher-Rabatt (96 % der Eingabe kommen aus dem Speicher) sind es etwa 0,5 Cent. 89 % der Kosten entstehen jetzt durch die Antwort, davon ist die Hälfte Nachdenken.

**Empfehlung:** Wertung noch nicht. Zuerst den schon geplanten Modellvergleich auswerten. Er läuft auf denselben 20 Tellern, unter denen 4 kleine sind, und zeigt, ob ein anderes Modell kleine Teller besser trifft. Falls keines das tut, ist die Grenze für kleine Portionen eine Frage an den Prüfer und Niels, keine Rezeptfrage.
