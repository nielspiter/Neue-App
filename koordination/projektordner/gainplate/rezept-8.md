# GainPlate: Anweisung an die KI, Fassung 8

Stand 2.12.2026. Grundlage: nur die 40 öffentlichen Einstell-Teller aus dem Lauf mit Fassung 7 (Lauf 46884382447, je Teller eine Schätzung). Keine verdeckten oder frischen Wertungsteller angesehen. Kein neuer KI-Lauf, also keine Kosten. Alle Zahlen sind Circa-Angaben.

## Was der Lauf mit Fassung 7 zeigt

- **Kleine Teller sind zu schwer geschätzt, volle Teller zu leicht.** Bei den kleinen Tellern rechnet die KI mit 1,2- bis 2-mal so viel Gramm, wie wirklich auf dem Teller liegt. Beispiele:
  - 158 g wahr, 340 g geschätzt
  - 225 g wahr, 330 g geschätzt
  - 221 g wahr, 370 g geschätzt
  
  Bei vollen Tellern ist es umgekehrt: etwa 800 g wahr und 535 g geschätzt, 645 g wahr und 460 g geschätzt. Die KI landet also fast immer bei „einem normalen Teller“. Das ist die Hauptursache für die kleinen Ausreißer und für den zu niedrigen Wert ab 300 kcal.
- **Typische Ausreißer bei kleinen Tellern:**
  - Rührei als „3 Eier“ (150 g), obwohl weniger zu sehen ist
  - Fleisch und Beilagen als volle Portion
  - Dressing und Öl zusätzlich oben drauf
- **Eiweiß ist zu niedrig, weil Fleisch, Fisch und Ei zu leicht geschätzt werden.** Bei großen Tellern ist das Eiweiß zu niedrig (Median 0,85), bei kleinen zu hoch (Median 1,21). Die Werte je 100 g stimmen meistens. Falsch ist das Gewicht der Stücke. Manchmal fehlt auch ein Posten, zum Beispiel eine Wurst.
- **Rückfragen:** 20 von 40 (50 %).
  - 10 davon sind Portionsfragen der KI bei Tellern mit „mittel“, auf denen das Essen gut zu sehen ist. Die nachgestellte Antwort war hier fast immer „mittel“, die Zahl hat sich also nicht geändert.
  - Kleine Teller fragt die App ohnehin selbst, sobald die Schätzung unter etwa 260 kcal liegt.

## Was in Fassung 8 geändert ist

Geändert ist nur der Vermittler (`proxy/src/recipes/gainplate.ts`). Die App bleibt unverändert, es gibt keine Korrekturzahl, und das Antwortformat ist gleich geblieben.

1. **Gewichtsprobe in beide Richtungen.** Neuer Schritt vor den Kalorien: Die KI zählt alle Gramm zusammen und vergleicht die Summe mit der bedeckten Fläche. Auf einem 26-cm-Teller gilt ungefähr:
   - ganz bedeckt: 480 g
   - halb bedeckt: 240 g
   - ein Viertel bedeckt: 120 g
   - gehäuft: bis 1,5-mal so viel
   - Salat und lose Blätter: etwa die Hälfte
   
   Liegt die Summe deutlich darüber (mehr als etwa 1,3-mal), senkt die KI die Posten, die sie nicht gezählt hat. Liegt sie deutlich darunter (weniger als etwa 0,75-mal), hebt sie gestapelte Posten an. So werden kleine Teller leichter und volle Teller schwerer.
2. **Gewicht nach Größe der Stücke:** Fleisch, Fisch, Ei und Kartoffeln wiegen etwa 1 g je Kubikzentimeter. Ein Stück von 4 × 4 × 1,5 cm wiegt also etwa 25 g. Größere oder kleinere Stücke werden danach geschätzt und nicht mit einer Standard-Portion gleichgesetzt.
3. **Eiweiß:** Es gibt mehr feste Werte je 100 g gegart, zum Beispiel Schwein 27 g, Pute 29 g, Schinken 18 g, Garnelen 24 g, Parmesan 35 g, Hähnchenwurst 15 g. Jede sichtbare Eiweiß-Quelle bekommt einen eigenen Posten, auch kleine Mengen. Fleisch, Fisch und Ei werden nach der Größe der Stücke geschätzt.
4. **Gebratene Kartoffeln:** Rösti und Kartoffelpuffer haben etwa 200 kcal je 100 g, Pommes etwa 300 kcal, jeweils mit dem Fett und ohne zusätzlichen Öl-Posten. Vorher wurden Rösti einmal mit rund 100 kcal und einmal mit rund 190 kcal je 100 g gerechnet.
5. **Rückfrage zur Portion nur, wenn die Menge wirklich nicht zu sehen ist:**
   - Das gilt bei einer Schüssel oder einem Gefäß, dessen Tiefe man nicht kennt, bei verdecktem, gestapeltem oder gefülltem Essen und bei Essen, das teilweise außerhalb des Bildes liegt.
   - Ein kleiner Teller allein ist kein Grund mehr für die Frage, denn die App fragt dort selbst.
   - Die Regel „sichtbare Menge“ ist klarer gefasst: Essen, das offen auf dem Teller liegt, zählt als sichtbar, auch auf einem kleinen Teller.
   - Zusätzlich gibt es eine feste Regel im Vermittler: Sagt die KI „mittel“ und die Menge ist sichtbar, wird ihre Portionsfrage gestrichen. Die Frage bleibt, wenn die Menge nicht zu sehen ist, wenn die KI „niedrig“ sagt und bei der Fett- und der Tellerfrage.
6. **Unverändert:** die Regel für volle Teller, die Öl-Regel, die Selbstprüfung für kleine Teller und die Stückgewichte.

## Nachgerechnet ohne KI-Kosten (nur Punkt 5)

Die gespeicherten Antworten aus dem Lauf mit Fassung 7 habe ich mit der neuen Frage-Regel neu bewertet. Die neuen Anweisungen an die KI lassen sich so nicht prüfen.

| | Fassung 7 | mit Frage-Regel aus Fassung 8 |
|---|---|---|
| Rückfragen | 50 % | ca. 28 % |
| Kalorien, mittlere Abweichung | 22 % | 22 % |
| Kleine Teller: Abweichung / Median | 38 % / 1,25 | 41 % / 1,31 |
| Ab 300 kcal: Median | 0,90 | 0,90 |

Die Frage-Regel allein macht die kleinen Teller etwas schlechter. Grund ist ein überschätzter kleiner Teller, der vorher die Antwort „klein“ bekam. Diesen Teil soll die Gewichtsprobe (Punkt 1) übernehmen. Dann fallen kleine Teller unter etwa 260 kcal, und dort fragt die App ohnehin selbst.

Zur groben Einordnung habe ich eine Annahme durchgerechnet: Die Gewichtsprobe schließt ein Viertel bis die Hälfte der Gramm-Lücke. Dann ergibt sich:

- kleine Teller: Abweichung 27 bis 32 %, Median 1,11 bis 1,24
- ab 300 kcal: Median etwa 0,92
- Rückfragen: 33 bis 38 %

Das ist **keine Messung**. Ob die KI die Gewichtsprobe so befolgt, zeigt erst der nächste Lauf.

## Risiken und worauf der nächste Lauf achten soll

- **Rückfragen:** Je besser die kleinen Teller geschätzt werden, desto öfter fragt die App selbst. Das Ziel liegt unter 40 %, der Spielraum ist nicht groß. Wichtig ist, dass die KI „Menge nicht sichtbar“ seltener meldet (bei Fassung 7: 7 von 40).
- **Ab 300 kcal:** Der Median soll bei 0,90 bis 1,10 bleiben. Die Gewichtsprobe soll ihn anheben, zu viel wäre aber auch falsch.
- Die Einstellung stützt sich auf nur 9 kleine Teller und eine Schätzung je Teller.

Fassung: `gainplate@8`. Proxy-Tests grün (75 von 75), Typprüfung ohne Fehler.
