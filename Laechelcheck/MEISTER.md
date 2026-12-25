# Lächelcheck, Meisterentwurf (25.12.2026)
**Leitidee: Das Blatt.** Nur diese App stellt neben jedes Lächeln einen Maßstab, den jeder versteht: ein weißes Blatt Papier. Ist es auf zwei Fotos gleich weiß, zählt der Unterschied der Zähne. Ist es gelb, hat das Licht getäuscht. Man sieht das, ohne etwas zu lernen. Das Papier trägt zugleich die Schrift: Datum und Schließen stehen auf dem Blatt im Foto.
Verworfen: „Abstand zum Blatt“ (Mundausschnitte rücken je Stufe näher an eine weiße Kante). Sah nach Diagramm aus, brauchte eine Erklärung, und das Papier fehlte im Foto. 

## Ein Satz je Seite
| Bild | Satz | Laute Stelle |
|---|---|---|
| 01 Einstieg | Dieselben Zähne sehen unter der Lampe gelber aus, das Blatt verrät es. | zwei Fotos |
| 02 Heute (08 dunkel, 07 größte Schrift) | 2 Stufen heller als am 14. November, heute ist ein Foto dran. | Fotopaar |
| 03 Foto | Mach es wie letztes Mal. | Kamerabild unter dem letzten Foto |
| 04 Ergebnis | 3 Stufen heller als am Anfang, seit letzter Woche höchstens 1 Stufe. | Fotopaar mit Aussage |
| 05 Verlauf | 3 Stufen heller, 4 von 5 Fotos zählen. | der gelbe Streifen |
| 06 Bezahlseite | Jede Woche vergleichen, mit Beispiel. | Fotopaar |
| 09 Tagebuch | 6 Kaffee, 2 Tee, 1 Rotwein, 1 Cola. | glatte Farbpunkte je Tag (keine Tassenränder) |
| 10 Ich, 11 erster Tag, 12 Lampenlicht | in `quelle/z-zustaende.png` und `bilder/` | |

## Farben und Schrift
- **Akzent: Kirschrot #8C1232**, dunkel #F0A3B4, Tönung #FAEEF1 (Pflaume gehört Ketoblick). Ersetzt Himbeere #D9466F und Minze #2BB3A3. Nur Knöpfe, Auswahl, heutige Spanne.
- Grund Weiß, dunkel #0D0C10. Ein farbiger Grund (heute rosa) verfälscht den Blick auf Zahnfarben. Fotos werden im Dunkeln nicht abgedunkelt.
- Lampengelb #8A5200 (dunkel #F0B45A) heißt nur „zählt nicht“. Text #17151A, leise #66636E, Linie #E8E7EC, Fläche #F4F4F7.
- SF Pro. Titel 36/41 semibold, Zwischentitel 20/25, Text 17/22, klein 15/20 und 13/18. Rand 20, Knopf 54 hoch als Pille.
- Fotostreifen: randlos, ohne Ecken, ohne Abstand, gleiche Breite gleich gleicher Mundmaßstab. Höhen: Heute 182, Ergebnis 232 und 122, Verlauf 96 (276 breit), Bezahlseite 104.

## Bewegung
Nach der Auswertung schiebt sich das alte Foto in 0,45 s von unten an das neue, bis die Blätter aneinanderliegen; dann erscheint die Aussage. Tagebuch: Der Punkt erscheint in 0,25 s über dem Tag, mit leichtem Klopfen. Bei „Bewegung reduzieren“ nur Einblenden.

## Was entfällt
Rosa Verlauf, Kussmund, Karten mit Schatten, Großbuchstaben-Titel, Kurve als erste Ansicht, runder Fotorahmen, Schild-Symbole, Punktzahl der Färbe-Last, Abzeichen und Serie auf Heute. Kurve, Tipps, Beobachtungen, Zahnarzt-Hinweis und Erwartung zur Aufhellung bleiben erreichbar (BAUPLAN 3, 4 und 8).

## Fotos: was echt ist und was gebraucht wird
In der App gibt es kein Mundfoto, nur gezeichnete Gesichter. Der Entwurf nutzt das CC0-Foto „girl“ (GB82) aus Lichtprobe, nur Nase bis Kinn, aufgehellt und vergrößert (aus der verlustfreien Fassung neu hochgerechnet; `quelle/hoch.py`, `quelle/foto3.py`). **Blatt, Lampenlicht und Zahnfarbe je Datum sind für den Entwurf simuliert**. Die Bilder sind also kein Beleg für eine Aufhellung und dürfen so nicht in den Store. Das Alter der abgebildeten Person ist nicht bekannt.
**Gebraucht:** eine erwachsene Person mit schriftlicher Einwilligung, Nase bis Kinn, Frontkamera auf Mundhöhe, breites Lächeln, normale Zähne, A4-Blatt senkrecht an der Wange auf der linken Bildseite (rund 30 % der Breite), ab 2000 Pixel breit:
1. am Fenster, Lampen aus; 2. sofort danach unter einer warmen Lampe; 3. bis 6. am Fenster an vier Tagen im Wochenabstand. Zeigen sie keine Aufhellung, zeigt das Beispiel eben „unverändert“; nicht nachfärben.

## Offene Schwächen
- Die App weiß nicht, wo das Blatt im Foto liegt. Ohne sicheren Platz bekommt das Datum einen weißen Grund (BAUPLAN 1).
- Der Freigabetest aus SOLL.md fehlt. Bis dahin ist jede Aussage „Stufen heller“ unbewiesen; fällt er durch, bleibt der Aufbau, und die Aussage lautet nur „vergleichbar“ oder „nicht vergleichbar“.
