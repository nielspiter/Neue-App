# GainPlate: Anweisung an die KI, Fassung 7 (kleine Portionen)

Stand 2.12.2026. Grundlage: nur die 40 öffentlichen Teller von Lauf 1 (Rezept gainplate@5, je 3 Wiederholungen, 120 Schätzungen). Keine verdeckten oder frischen Wertungsteller angesehen, kein neuer KI-Lauf (keine Kosten). Ob es wirkt, zeigt erst der nächste Lauf.

## Was Lauf 1 zeigt

| Gruppe | Teller | KI-Zahl durch wahren Wert (Median) | mittlere Abweichung |
|---|---|---|---|
| unter 300 kcal | 9 | 1,61 (zu hoch) | 61 % |
| ab 300 kcal | 31 | 1,01 (passt) | 18 % |

(Zahlen hier vor Rückfrage und Rundung, darum etwas anders als im Prüfbericht: dort 53 % und 1,45.)

Große Teller sind also in Ordnung. Die kleinen Teller werden fast immer zu hoch geschätzt. Der Grund ist fast immer derselbe: Die KI setzt eine **Standard-Portion** ein, obwohl weniger auf dem Teller liegt.

| Teller (wahr) | KI | was zu viel war |
|---|---|---|
| Rührei, Rosenkohl, Bratkartoffeln (257) | 430–475 | „3 Eier“ (150 g) und 2 TL Öl |
| Rindfleisch, Blumenkohl, Pilze (274) | 385–595 | Fleisch „handtellergroß“ 130 g |
| Spaghetti, Pizza, Salat (253) | 510–695 | „1 Tasse“ Spaghetti, Pizza 100 g, Dressing, Öl |
| Hähnchenflügel, Kartoffeln, Ananas (242) | 390–540 | jede Beilage als volle Portion, dazu 2 TL Öl |
| Pizzastück mit Salat (210) | 365–370 | 1 EL cremiges Dressing (95 kcal) ohne sichtbares Dressing |
| Reis, Mais, Blumenkohl, Apfel (220) | 295–310 | „1 ganzer Apfel“ 150 g |

Dazu: Öl wurde auf 10 von 27 kleinen Schätzungen pauschal mit 2 Teelöffeln dazugerechnet. Das allein macht im Schnitt gut ein Zehntel des wahren Werts aus.

Rückfragen: Die KI selbst wollte bei 45 von 120 Schätzungen fragen (29 Portion, 16 Fett), dazu kommt die Portionsfrage der App bei kleinen Tellern. Zusammen 49 %, erlaubt sind 40 %. Viele „niedrig“ kamen nur daher, dass die KI nicht sicher wusste, *welches* Fleisch oder welche Melone es ist.

## Was in Fassung 7 geändert ist

Nur die Anweisung an die KI (`proxy/src/recipes/gainplate.ts`). Keine Korrekturzahl in der App, die App selbst ist unverändert.

1. **Erst Gramm, dann Kalorien.** Feste Reihenfolge: zuerst die Tellergröße (an Gabel, Messer, Löffel, Hand, Glas; ohne Bezug 26-cm-Teller, ein kleiner Beilagenteller etwa 20 cm), dann jeden Posten zählen oder nach Fläche und Höhe schätzen, dann Gramm, zuletzt die Nährwerte.
2. **Stückgewichte** für das Zählen: z. B. 1 Ei 50 g, 1 Speckstreifen 8 g, 1 Fleischscheibe 20 g, 1 Kartoffelstück 20 g, 1 Röschen 15 g, 1 Apfelschnitz 20 g, 1 kleines Pizzastück 60 g, 1 Gabel Nudeln 35 g, 1 EL Dressing 15 g.
3. **Standard-Portionen nur, wenn sie wirklich da sind:** „handtellergroß“ (130 g), „3 Eier“, „1 Tasse“ nur, wenn das Essen so viel Platz einnimmt. Sonst zählen.
4. **Selbstprüfung bei kleinen Tellern:** Bedeckt das Essen weniger als den halben Teller und kommt die KI trotzdem über etwa 350 kcal, prüft sie jeden Posten noch einmal auf eine eingesetzte Standard-Portion.
5. **Öl und Dressing nur nach Sicht und Menge:** Öl nur bei gebratenem, glänzendem Essen, etwa 1 TL je 150 g, höchstens 2 TL je Teller. Dressing nur, wenn es zu sehen ist.
6. **Volle Teller bleiben, wie sie sind:** Die Regel „volle Teller nicht verkleinern“ steht weiter drin, damit große Teller nicht nach unten kippen.
7. **Rückfragen gezielt:** Portionsfrage bei kleinen oder unklaren Mengen. Die Fett-Frage nur, wenn verstecktes Fett die Zahl um etwa ein Drittel ändern kann. Ein normaler Teller ohne Zweifel bekommt keine Frage (Ziel höchstens jeder vierte Teller von der KI). „Welches Fleisch genau“ ist kein Grund mehr für „niedrig“.
8. **Eiweiß:** feste Werte je 100 g für häufige gegarte Lebensmittel (z. B. Hähnchenbrust 31 g, Ei 13 g, Eiklar 11 g, Wurst 13 g).
9. **Vorbereitet für den Tiefensensor:** Schickt die App später eine gemessene Bildgröße mit (Schlüssel `scene_size`, z. B. „Bild zeigt ca. 38 × 29 cm, Kamera 41 cm entfernt“), nimmt die KI das als wichtigsten Maßstab und fragt nicht mehr nach der Tellergröße. Ohne diese Angabe ändert sich nichts. Die App schickt das erst, wenn der Kern es kann.

Fassung: `gainplate@7`. Proxy-Tests grün (71 von 71).

## Was offen ist

- Wirkung ungeprüft, bis der nächste Lauf an den Tellern läuft. Die Einstellung stützt sich auf nur 9 kleine Teller.
- Risiko: Große Teller könnten etwas niedriger ausfallen (weniger Öl, weniger Standard-Portionen). Darum bleibt die Regel für volle Teller stehen. Im nächsten Lauf auf den Median „ab 300 kcal“ achten (soll 0,90 bis 1,10 bleiben).
- Die Portionsfrage der App bei kleinen Tellern bleibt unverändert; sie hilft gerade bei kleinen Tellern (die Antwort „klein“ senkt die Zahl).
