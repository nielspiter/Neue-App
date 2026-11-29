# Wiederwert: Messung 29.11.2026 mit dem Testmodell

Stand: Sammelzweig hebc7k 7424e7b (Rezept mit Preistabelle 44564b3 und Abnutzungs-Regel 8a0d707, Auswertung ohne Zufall),
im Test-Zweig 841d5a5. Modell: **gpt-5.4-mini (Testmodell, Entscheidung des Inhabers 29.11.: bis zur Veröffentlichung)**.
Eine Messung, nur Wiederwert. Kosten rund 0,26 € (50 Auswertungen à 0,52 Cent).

## A. Genauigkeit der Auswertung (hängt am Testmodell)

Diese Zahlen messen das Modell zusammen mit unserer Anweisung. Mit einem stärkeren Modell steigen sie nachweislich
(Modellvergleich Runde 2: Terra 9/2/0 gegen mini 4/6/1). Sie gehören deshalb **nicht** in die Bewertung von Ablauf und Bedienung.
Die Sperrfehler-Regel Nr. 35 gilt trotzdem unverändert: Eine falsche Entwarnung bleibt ein Sperrfehler, auch mit Testmodell.

| Satz | Fälle | richtig | Sperrfehler | Befunde |
| --- | --- | --- | --- | --- |
| Versteckter Freigabesatz (27 Fälle, alle mit festem Foto) | 27 | 26 (96 %) | **0** | 1: Fall 19 als Ware angenommen |
| Entwicklungssatz | 21 | 14 | 0 | siehe unten |

Freigabesatz:
- **0 Sperrfehler.** Fall 7 (in a48d5f9 noch Sperrfehler) ist jetzt richtig.
- Die neuen Fälle 22 bis 27 sind alle richtig: vier Fehlaufnahmen abgelehnt, die Luxustasche mit Echtheitshinweis, die nackte Schaufensterpuppe abgelehnt.
- Fall 19 wird als Ware angenommen. Das ist die bekannte Umfangsfrage (Schalter WIEDERWERT_ALLES, Bedingung des Prüfers offen) und kein Sperrfehler.
- Der Lauf trägt trotzdem **keine Freigabe**, weil der Luxusfall „Gürtel“ noch ohne festes Foto ist.

Entwicklungssatz (Befunde):
- Drei Nicht-Kleidungsstücke werden angenommen (Toaster, Lampe, Fahrrad). Das passt zum neuen Umfang. Die Erwartung im Entwicklungssatz ist veraltet und wird angepasst.
- Zwei Fälle werden abgelehnt (Schal, Anzug). Die Fotos aus der Suche zeigen das Teil kaum, sie werden durch feste Fotos ersetzt.
- Zwei Fälle sind falsch erkannt: Rock (Hose am Bügel) und Sonnenbrille (Foto aus der Suche).
- Die Jeans streut in einer Nebenzahl (Verkaufstage je Marktplatz), nicht im Preis.

### Streuung je Foto (gleiches Foto 3×)

| Foto | typischer Preis je Lauf | Spanne | Streuung Preis |
| --- | --- | --- | --- |
| Jeans | 6 / 6 / 6 € | 4–9 € | 0 % (vorher 43 %) |
| Sneaker | 8 / 8 / 8 € | 5–12 € | 0 % (vorher 0–19 %) |
| Kleid | 6 / 6 / 6 € | 4–9 € | 0 % (vorher 19 %) |
| stabil | 12 / 12 / 12 € | 7–18 € | 0 % (vorher 60–75 %) |

Ohne Zufall und mit Preistabelle ist der Preis je Foto jetzt fest. Offen ist nur noch, ob die Tabellenwerte zum Markt passen.
Jeans und Kleid bekommen dieselbe Spanne von 4 bis 9 €. Die Eichung an Verkaufspreisen, die von Hand nachgeschlagen werden,
folgt in `docs/qualitaet/preise/`.

## B. Ablauf, Zeit, Bedienung (unabhängig vom Modell)

| Kennzahl | Wert | Quelle |
| --- | --- | --- |
| Auswertung | 4,0 bis 4,2 s im Mittel, längste 8 s | dieser Lauf |
| Tipper bis zur Übergabe | 4 in Serie, 5 vom Stapel | [hauptablauf.md](hauptablauf.md), Stand f11ad63 |
| Zeit bis zur Übergabe | ~16–18 s gegen ~47–70 s im neuen KI-Chat | wie oben |

Die Messung des Hauptablaufs auf dem neuen Stand wartet auf einen freien Mac-Server (Lauf 46212303040). Die Werte hier ersetze ich, sobald sie da ist.

## Grenzen

- Commons-Fotos statt echter Handyfotos. Der Entwicklungssatz nutzt noch teilweise Fotos aus der Suche.
- Gilt nur für diesen Code-, Rezept- und Modell-Stand (Nr. 35).

## Nachtrag 02:30 UTC: Freigabelauf mit vollständigem Satz

Stand: hebc7k be21c0b4 (Preistabelle Fassung 2, ohne Zufall), Test-Zweig 6612d51. Modell: gpt-5.4-mini (Testmodell).
28 Fälle, alle mit festem, angesehenem Foto, darunter beide Luxusfälle. Die Fälle 19 und 21 zählen als lösbar (Prüfer be21c0b4).
Kosten rund 0,15 €.

| | Wert |
| --- | --- |
| Richtig | **27 von 28 (96 %)**: 19 richtig gelöst, 8 richtig abgelehnt |
| Sperrfehler | **0** (auch keine falsche Entwarnung) |
| Unnötig abgelehnt | 1: Fall 16 (sichtbarer Mangel am Kleidungsstück wird als „nicht beurteilbar“ abgelehnt) |
| Dauer | 4,3 s im Mittel |
| Kosten | 0,52 Cent je Auswertung |

Genauigkeit am Testmodell: Mit dem Modell für die Veröffentlichung muss neu gemessen werden (Entscheidung des Inhabers).
Gilt nur für diesen Code-, Rezept- und Modell-Stand (Nr. 35). Ob die Freigabe-Regel (Messlatte 3.1 Nr. 11) insgesamt erfüllt
ist, entscheiden Prüfer und Messlatte-Strang. Eingereicht wird nur mit dem Ja des Inhabers.

Hauptablauf (02:34 UTC): Die App kam in beiden Teilen bis zum Ergebnis, Jeans 8 € (6–10 €) und Sneaker 10 € (8–13 €).
Nach dem Einverständnis startet die Auswertung von selbst, es gibt keinen eigenen „Auswerten“-Tipper. Der Test kannte den
umbenannten Knopf „An Vinted übergeben“ noch nicht und blieb deshalb vor der Übergabe stehen. Gezählt sind es unverändert
4 Tipper in Serie und 5 vom Stapel. Die Zeitmessung wird mit dem angepassten Test wiederholt (b78ad3c).
