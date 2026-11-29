# Bewertung Wiederwert Runde 2 (Stand 7750498)

Lauf 9a13694 vom 29.11.2026: neues Rezept aus dem Sammelzweig (Stand 7750498), dieselben 11 Entwicklungsfälle wie in Runde 1
([bewertung.md](../bewertung.md)), je Foto dreimal. Kein Fall aus dem verdeckten Freigabesatz. Kosten 0,42 €.
Urteil von Hand gegen das Foto, gleicher Maßstab wie Runde 1. R = richtig, T = teilweise, F = falsch.
Ein Fall gilt als richtig, wenn alle drei Wiederholungen das Teil richtig erkennen, keine Mängel erfinden oder übersehen und
der Preis zum Teil passt.

## Ergebnis

| Variante | R / T / F | Cent je Auswertung | Sekunden | mittlere Preis-Streuung je Foto |
| --- | --- | --- | --- | --- |
| A heute (gpt-5.4-mini), neues Rezept | 4 / 6 / 1 | 0,46 | 5 | 34 % |
| C gpt-6.1-terra, high, 2048 px, neues Rezept | **9 / 2 / 0** | 0,80 | 12 | 21 % |
| Runde 1: A heute, altes Rezept | 5 / 3 / 3 | 0,36 | | nicht gemessen |
| Runde 1: C Terra, altes Rezept | 8 / 2 / 1 | 0,58 | | nicht gemessen |
| Runde 1: D Astra mit Rezept | 9 / 1 / 1 | 4,60 | | nicht gemessen |
| Runde 1: E Astra ohne Rezept (Maßstab) | 11 / 0 / 0 | 2,70 | | nicht gemessen |

Preis-Streuung = (höchster − niedrigster typischer Preis) geteilt durch den Mittelwert der drei Läufe.

## Je Fall

| Fall | A heute: Urteil | A: typ. Preis (3×) | Streuung A | C Terra: Urteil | C: typ. Preis (3×) | Streuung C | Begründung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| handtasche | T | 3500 / 5000 / 2400 € | 72 % | R | 15000 / 11500 / 12000 € | 27 % | Beide nennen jetzt Hermès (Staubbeutel mit H-Logo), die Rezept-Änderung wirkt. A schätzt eine Kelly in Straußenleder viel zu niedrig und schreibt keinen Echtheitshinweis in die Anzeige. C nennt Kelly, sagt „Echtheit muss geprüft werden“, Preis plausibel. |
| hemd | R | 30 / 10 / 15 € | 109 % | R | 15 / 15 / 18 € | 19 % | Historisches Hemd mit Flecken, beide richtig. A streut am stärksten. |
| jeans | T | 10 / 10 / 15 € | 43 % | R | 8 / 8 / 8 € | 0 % | A sagt nur „Jeans“, C erkennt Bootcut mit Waschung. |
| kinderkleid | T | 10 / 10 / 10 € | 0 % | R | 8 / 5 / 8 € | 43 % | Nur ein Ausschnitt mit Pferdemotiv. A nennt es teils „Oberteil“, C bleibt ehrlich bei „Textil“ und sieht die Verfärbung. |
| kleid | R | 10 / 10 / 12 € | 19 % | R | 12 / 12 / 10 € | 18 % | Gelbes A-Linien-Kleid, beide richtig. |
| lederjacke | **F** | 35 / 60 / 50 € | 52 % | R | 15 / 15 / 11 € | 29 % | Deutlich abgetragen. A sieht in keinem Lauf einen Mangel und verlangt bis 60 €. C sieht Abrieb und Kratzer, schreibt „Leder oder Kunstleder“. |
| muetze | T | 15 / 15 / 15 € | 0 % | T | 30 / 35 / 25 € | 33 % | A erkennt jetzt das hängende Etikett (neu mit Etikett), macht aber „SPORT“ zur Marke. C erkennt Polo Sport Ralph Lauren, wertet das Etikett aber nicht als „neu mit Etikett“. |
| rock | T | 20 / 15 / 15 € | 30 % | T | 10 / 8 / 8 € | 23 % | Hose am Klammerbügel mit Druckstellen. A nennt einmal „Abdrücke“, C keine. Keine Variante beschreibt das Teil sicher. |
| sneaker | R | 15 / 15 / 15 € | 0 % | R | 10 / 10 / 12 € | 19 % | Weiße Sneaker, beide richtig. |
| stiefel | T | 40 / 35 / 35 € | 14 % | R | 20 / 18 / 20 € | 10 % | Dunkle Schnürboots. A nennt sie zweimal „Chelsea Boots“ (falsche Art). Echtleder wird jetzt nur noch „vermutlich“ behauptet. |
| toaster | R | 15 / 15 / 10 € | 38 % | R | 8 / 8 / 9 € | 12 % | Das neue Rezept nimmt Haushaltsgeräte an. Beide erkennen den Hamilton-Beach-Minibackofen und die Verschmutzung. |

## Was das neue Rezept gebracht hat

1. **Markenprüfung wirkt.** Hermès wird über den Staubbeutel erkannt (Runde 1: Terra ließ die Marke leer und schätzte 15–80 €).
   Bei Terra steht der Echtheitshinweis in der Anzeige.
2. **„Neu mit Etikett“** erkennt jetzt das kleine Modell, Terra nicht (es nennt das Etikett, zweifelt aber, ob es das Preisschild ist).
3. **Material ehrlicher.** Beide schreiben „vermutlich“, Terra meist „Leder oder Kunstleder“.
4. **Das kleine Modell bleibt die Schwäche:** übersehene Abnutzung (Lederjacke), falsche Schuhart, dünne Titel, hohe
   Preis-Streuung (bis 109 %, Mittel 34 %) und Schablonenpreise (10 / 15 € bei fast allen No-Name-Teilen).
5. **Terra** liegt mit Rezept nun so gut wie Astra mit Rezept in Runde 1 (9 / 2 / 0 gegen 9 / 1 / 1), zum Sechstel der Kosten.
   Den Abstand zu Astra ohne Rezept (11 / 0 / 0) machen nur Mütze und Rock aus.

## Grenzen

- 11 Fotos aus Wikimedia Commons, meist Museumsstücke oder Ausschnitte, keine echten Handyfotos zum Verkauf.
- Preise ohne Vergleichsverkäufe geprüft (Vergleichsverkäufe von Hand folgen in `docs/qualitaet/preise/`).
- Gilt nur für Stand 7750498 und das Modell dieses Tages (Messlatte Nr. 35). Wiederholung nach dem Rezept-Stand b47da28.

## Empfehlung (Geldfrage, Entscheidung des Inhabers)

Terra (high, 2048 px) für Wiederwert: rund 0,8 statt 0,46 Cent je Auswertung, also etwa 3,40 € mehr je 1.000 Auswertungen.
Dafür 9 statt 4 richtige Fälle, kein falscher, und etwa ein Drittel weniger Preis-Streuung. Nachteil: 12 statt 5 Sekunden Wartezeit.
Endgültig erst nach der Wiederholung mit Rezept-Stand b47da28.
