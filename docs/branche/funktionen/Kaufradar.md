# Funktionsvergleich: Kaufradar (Foto oder Anzeige: Ist der Preis gut, und was biete ich?)

Stand 2026-11-28 · Methode, Kürzel und Noten: `README.md` in diesem Ordner · Keine fremde App wurde installiert.
Die App ist noch nicht gebaut. Statt „Wir heute“ steht deshalb „Im Soll“ (`docs/soll/Kaufradar.md`).

## Das Wichtigste

1. **Alle gefundenen Apps denken vom Verkäufer und Händler aus:** „Was ist es wert, wo verkaufe ich es, wie viel
   Gewinn?“ ThriftAI (USA 20.902 Bewertungen, Deutschland 51) heißt im deutschen Store „Profitfinder“. Die Frage des
   Käufers („Ist dieser Preis fair, was biete ich?“) stellt keine. Das ist unsere Lücke.
2. **ThriftAI zeigt, was schiefgeht:** 4,8 Sterne, geschriebene Bewertungen 2,6. „Durch ungenaue Preise zu
   Fehlkäufen verleitet“, „unterschätzt und überschätzt“. Genau davor warnt unser Soll (F1: im Zweifel niedriger).
3. **Zwei kleine deutsche Apps sind nah dran:** FlohmarktDealer (4,7 / 14: Spanne, beste Plattform, Verkaufstext)
   und Price Snap (5,0 / 3 in Deutschland: „Du stehst am Flohmarktstand …“, Spannen für neu und gebraucht).
   Rescalu (4,6 / 8, deutsche GmbH) dreht es um: ausmisten, mit einem „Ausmist-Pass“ für 4,99 € für 7 Tage statt Abo.
4. **Die beste fremde Idee:** What's It Worth zeigt den Gebraucht-Wert direkt neben dem besten Neupreis. Für eine
   Kaufentscheidung ist das die wichtigste Zahl überhaupt („neu kostet es 60, gebraucht sind 25 fair“).
   Value AI zeigt echte verkaufte Preise von eBay; ThriftWise zeigt „was es neu gekostet hat“ und laufende Angebote.
5. **Verhandlungs-Satz, Zielpreis, Prüfliste, Betrugs-Warnzeichen** (Soll V1 bis V4) hat niemand belegt.
   Auch das Bildschirmfoto einer Kleinanzeige als Eingang nicht (Pocket Pricer wird dafür kritisiert, dass
   Vergleiche aus einem Foto nicht gehen).
6. Das Soll deckt sieben von acht Muss-Funktionen ab. Es fehlt der Neupreis als Vergleich.

## Die Apps

| Kürzel | App | US-Store | DE-Store | Geschrieben (US / DE) | Deutsch | Preise (Käufe in der App) | Letzte Fassung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TA | **ThriftAI: Profitfinder** | 4,8 / 20.902 | 4,6 / 51 | 2,6 (50) | Store-Text deutsch | Monat 9,99 €, Quartal 34,99 €, Jahr 22,99 bis 59,99 €, Zusätze 5,99 und 34,99 € | 23.11.2026 |
| LA | Lens AI | 4,5 / 1.697 | 4,5 / 22 | 2,5 (28) | ja | Woche 6,99 €, Jahr 29,99 und 44,99 €, einmalig 69,99 € | 06.11.2026 |
| TW | ThriftWise | 4,7 / 392 | keine | 2,4 (nur 5) | nein | Monat 8,99 €, Jahr 44,99 und 59,99 € | 13.11.2026 |
| VA | Value AI | 4,5 / 126 | keine | zu wenige | nein | Woche 8,99 €, Monat 14,99 €, Jahr 99,99 und 149,99 € | 12.10.2026 |
| PP | Pocket Pricer | 4,4 / 39 | 5,0 / 1 | 3,9 (10) | nein | Woche 2,99 €, Monat 9,99 €, Jahr 69,99 € | 05.09.2026 |
| RV | Revalue | 4,4 / 34 | 5,0 / 2 | zu wenige, beide 1 Stern | nein | Monat 3,99 €, Jahr 29,99 € | 03.03.2026 |
| WW | What's It Worth | 4,9 / 13 | keine | keine | nein | Woche 6,99 €, Jahr 44,99 € | 29.09.2026 |
| PS | **Price Snap** | 4,1 / 30 | 5,0 / 3 | 2,0 (nur 5) | Store-Text deutsch | zehn Preise, Woche 5,99 bis 9,49 €, Jahr 34,99 bis 59,99 € | 15.06.2026 |
| FD | **FlohmarktDealer** (deutsch) | keine | 4,7 / 14 | – / 5,0 (nur 2) | ja | Pro 4,99 € Monat / 44,99 € Jahr, Premium 14,99 / 134,99 € | 26.11.2026 |
| RS | **Rescalu** (deutsch, Ausmisten) | nicht im US-Store | 4,6 / 8 | – / 5,0 (6) | Store-Text deutsch | Ausmist-Pass 4,99 € für 7 Tage, Monat 9,99 €, Jahr 29,99 € | 26.08.2026 |
| FP | Flip | 4,8 / 22 | 4,3 / 6 | zu wenige | ja | Guthaben 0,99 bis 22,99 € | 05.11.2026 |
| VS | Vintage Snap (Kleidung) | 3,8 / 4 | 5,0 / 7 | – / 5,0 (4) | Store-Text deutsch | Monat 22,99 €, Jahr 69,99 € | 21.11.2026 |

## Funktionen

★ = Muss-Funktion.

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Im Soll | Urteil |
| --- | --- | --- | --- | --- | --- |
| 1 ★ | Foto ergibt Gegenstand und übliche Preisspanne | alle (S); TA 1 (B: ungenau, verleitet zu Fehlkäufen), PS 1 (B: Designer-Möbel nicht erkannt), PP 2 | – | ja (P1), Spanne in Euro | übernehmen; „im Zweifel niedriger“ |
| 2 ★ | Urteil zum verlangten Preis | bei niemandem belegt; alle nennen nur den Wert | – | ja (P1): guter Preis, fair, zu teuer; rechnet das Gerät | **Vorsprung, Kern der App** |
| 3 ★ | Neupreis als Vergleich | WW 3 (V: Gebraucht-Wert neben dem besten Neupreis), TW 2 (S: „was es neu gekostet hat“), PS 2 (S: Spannen für neu und gebraucht) | What's It Worth | **nicht im Soll** | **aufnehmen:** Zeile „Neu etwa … €“ mit Kennzeichnung „geschätzt“ |
| 4 ★ | Zustand rechnet mit | FD 2 (S: erkennt Zustand), TA 2 | – | ja (P5): vier Stufen, Spanne verschiebt sich | übernehmen |
| 5 ★ | Echte Preise zum Selbst-Nachsehen | VA 3 (V: echte verkaufte Preise von eBay; Genauigkeit „von 65 auf bis zu 95 %“), TW 2 (laufende Angebote), VS 2; LA 1 (B: Wert nur über eBay-Links) | Value AI | ja (P7): „KI-Schätzung“ steht dran, Links zu Kleinanzeigen, eBay, Vinted | übernehmen; Link direkt auf „verkaufte Artikel“ |
| 6 ★ | Schnell, auch am Stand | VS 3 (S: „30 Sekunden“), PS 2 | Vintage Snap | ja (P2) | übernehmen; Zeit messen |
| 7 ★ | Sicherheitsstufe, bei „unsicher“ kein „guter Preis“ | VA 1 (wirbt mit Prozent) | – | ja (P4, F5) | **Vorsprung** |
| 8 ★ | Gratis ausprobieren, kein Wochenabo | RS 3 (Pass 4,99 € für 7 Tage, einmalig), RV 2; TW 1, LA 1, PP 1 (B: „nur noch eine App, die Dauer-Abonnenten will“; nichts geht ohne Abo) | Rescalu | ja (F6) | übernehmen; **Pass für ein Flohmarkt-Wochenende** prüfen (Entscheidung Niels) |
| 9 | Bildschirmfoto einer Anzeige auswerten | LA 2 (S: Screenshot hochladen), PP 1 (B: Vergleich aus Foto geht nicht) | – | ja (P3): Preis und Text werden gelesen | **Vorsprung** |
| 10 | Verhandlungs-Satz, Zielpreis und Schmerzgrenze | bei niemandem belegt | – | ja (V1, V2) | **Vorsprung** |
| 11 | Prüfliste für genau diesen Gegenstand | bei niemandem belegt | – | ja (V3) | **Vorsprung** |
| 12 | Betrugs-Warnzeichen | bei niemandem belegt | – | ja (V4) | **Vorsprung** |
| 13 | Merkliste | RV 2 (S: „Portfolio“), TW 2 (Funde und Verkäufe) | – | ja (P6) | übernehmen |
| 14 | Preisalarm | FP 2 (V) | – | nein | weglassen: braucht laufende Marktdaten |
| 15 | Verkaufstext, beste Plattform, Gewinn | FD 3, TA 2, VA 2, FP 2, RS 2 | FlohmarktDealer | nein (F2) | weglassen hier; Knopf „Selbst verkaufen?“ führt zu Verkaufsklar |
| 16 | Gemeinschafts-Feed der Schnäppchen | PS 2 (V) | – | nein | weglassen |
| 17 | Guthaben statt Abo | FP 2 | – | nein | weglassen |

**Bewusst nicht bauen:** Gewinn-Rechner und „Profit“-Sprache, Verkaufstexte, Preisalarm, Feed, Guthaben,
Echtheits-Urteil, Prozent-Angaben zur Genauigkeit.

## Was Nutzer ärgert (Klage-Liste für Kennzahl G4)

| Ärger | Bei wem (Beleg) | Unser Plan |
| --- | --- | --- |
| Ungenaue Preise führen zu Fehlkäufen | TA (B) | Spanne, Sicherheitsstufe, im Zweifel niedriger |
| Nischenware nicht erkannt | PS, TA (B) | bei „unsicher“ kein Urteil |
| Nichts geht ohne Abo | TW, PP, LA (B) | Gratis-Prüfungen, kein Wochenabo |
| Wechselnde Wochenpreise nach dem Test | LA (B) | ein Preis, Abbuchungstag als Datum |
| Bezahlt, Grenze bleibt (5 Fotos am Tag) | RV (B) | keine Grenze im Abo |
| Wert nur über Links nach außen | LA (B) | Urteil in der App, Links nur zum Prüfen |

## Lücken im Soll gegen den Bestand

**N5 heute: 0 von 8, weil noch nichts gebaut ist; im Soll abgedeckt: 7 von 8.** Ins Soll aufnehmen:

1. Zeile „Neu etwa … €“ neben der Gebraucht-Spanne (3).
2. Link direkt auf verkaufte Artikel (5).
3. Pass für ein Wochenende statt Abo prüfen (8).
4. Knopf „Selbst verkaufen?“ zu Verkaufsklar (15).

## Zusatznutzen, den keine der zwölf Apps zeigt

1. **Die Sicht des Käufers:** Urteil zum verlangten Preis statt Gewinn-Rechnung.
2. **Verhandlungs-Satz mit Zielpreis und Schmerzgrenze**, auf Deutsch, höflich.
3. **Prüfliste zum Abhaken** für genau diesen Gegenstand.
4. **Betrugs-Warnzeichen** bei Kleinanzeigen.
5. **Bildschirmfoto der Anzeige als Eingang.**
