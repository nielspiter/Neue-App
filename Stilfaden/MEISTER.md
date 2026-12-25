# Stilfaden, Meisterentwurf (25.12.2026)
**Leitidee:** Was du trägst, wird festgenäht. Der rote Faden verbindet die Teile einer Kombi, ein roter Stich heißt: einmal getragen. Vor dem Tragen liegt der Faden lose, die Nadel wartet. Nach dem Tippen ist genäht.
Nur Stilfaden kann das: Es kennt die eigenen Teile und jedes Tragen. Verworfen: Kleiderbügel-Reihen, Kartenstapel, Ringe, Balken, Wochenserien.

## Zwei Aufbauten verglichen (quelle/skizzen.png)
A: Teile frei verteilt, Faden schlingt sich quer. B: Teile stehen wie am Körper übereinander. Gewählt ist B ohne die angeschnittenen Nachbarteile: sofort als Outfit lesbar, rechts bleibt Platz für Namen und „Tauschen“. Beim Ergebnis gewinnt A (ein Teil oben, drei Fäden zu drei Kombis), weil die Zahl 3 zu sehen ist.

## Satz je Seite
| Bild | Satz | laute Stelle |
| --- | --- | --- |
| 01 Einstieg | Zieh an, was du schon hast. | Naht auf echtem Stoff |
| 02 Heute (08 dunkel, 07 größte Schrift) | Das ziehst du heute an. | das Outfit |
| 03 Getragen | Jedes Teil hat einen Stich mehr. | die drei Nähte |
| 04 Vor dem Kauf | Diese Stiefel ergeben 3 neue Kombis. | Stiefel mit drei Fäden |
| 05 Bilanz | Das hattest du im April an. | der Monat am Faden |
| 06 Bezahlseite | Im Laden sehen, was zu Hause dazu passt. | Stiefel und Kleid |
| 09 Schrank | Das trägst du am meisten. | die Teile, oben größer |
| 10 Ich | 180-mal angezogen. | das Stichfeld |

## Zeichen und Farben
Rot nur für Faden und Stich: Zwirn #C81F22 mit Glanz #F0504A, dunkel #E03A38 / #FF7A70. Tinte #1A1A1A, Nebentext #62656B, Fläche #F2F3F5, Linie #E4E6E9, Grund weiß, dunkel #0E0E10 (wie `Tone`). Knöpfe schwarz, Höhe 56, ganz rund. Runde Kopfknöpfe 44. Rand 24.
STILREGISTER.md hat für Stilfaden noch keine Zeile. Vorschlag: Schwarz/Weiß, Fadenrot #C81F22 nur als Faden.

## Bewegung
- Heute: Faden zieht sich in 0,55 s durch die Teile, Nadel wippt einmal aus. Bei Tausch nur der betroffene Bogen.
- „Trage ich heute“: Nadel zieht nach unten weg, auf 03 erscheint je Teil der neue Stich nacheinander (je 0,18 s, je ein leiser Taktimpuls).
- Bewegung reduzieren: alles steht sofort.

## Fehler aus note.md
- Kleidung wie Schablonen: im Entwurf nur echte, freigestellte Fotos. Bauauftrag 1 und 2 (`Wardrobe.swift` Beispiel-Schrank, `GarmentFigure` in `Style.swift`).
- Namen abgeschnitten: `ClosetCell` in `ClosetView.swift` hat `lineLimit(1)`, `ThreadRow` in `BalanceView.swift` ebenso. Bauauftrag 5 und 6.
- „Grau“ ohne Kennzeichnung: Zwei Stellen kommen in Frage. Die grauen Striche im Monat (`MonthCalendar`) sind nirgends erklärt; sie entfallen (Bauauftrag 6). Farbwort beim Teil: siehe Bauauftrag 8.

## Fotos: Herkunft und was fehlt
Hemd, Jeans, Sneaker, Stiefel, Kleid, Mütze: `docs/qualitaet/modellvergleich/fotos/resale-*.jpg` (Wikimedia Commons, Links in `docs/qualitaet/direktvergleich/Wiederwert/README.md`). **Die Lizenz je Foto ist noch nicht geprüft**, vor dem Einbau nachsehen, CC BY braucht Namensnennung, CC BY-SA oder unklar nicht nehmen. Pullover, Laufschuhe, Streifenstoff: CC0, `qa/beispielfotos/Stilfaden`. An der Mütze sind Markenschild und Flagge wegretuschiert, Hemd und Jeans leicht entsättigt.
Gebraucht werden (flach gelegt oder am Bügel, von vorn, ganz im Bild, neutraler heller Grund, ohne Marke, ab 1.500 px):
1. Strickpullover, ausgebreitet. Der jetzige liegt als Haufen und wirkt im Monat wie ein Bündel. Wichtigstes Foto.
2. modernes weißes oder hellblaues Hemd statt des langen Museumshemds.
3. graue Stoffhose oder Chino, damit es mehr als eine Hose gibt.
4. gelbes Kleid in höherer Auflösung (jetzt 317 × 505 px).

## Bewusst weggelassen
Fünf Zeilen unter „Heute“ (Outfit prüfen, Vor dem Kauf, Woche, Reise, Kombi bauen) wandern in Plus und Mehr-Menü. Abzeichen, nächster Schritt und Teilen in der Bilanz rutschen unter die erste Bildschirmhöhe. Gezeichnete Teile stehen nie neben Fotos.

## Noch schwach
Pullover-Haufen, altes Hemd, Fransen am Rand der Jeans bei starker Vergrößerung. Bei Teilen über etwa 100-mal braucht die Naht eine Grenze (Bauauftrag 4). Ein Monat mit fast gleicher Kleidung sieht gleichförmig aus, das ist wahr, aber mit größerem Schrank schöner. Nicht gezeichnet: Ergebnis „Outfit prüfen“, leerer Schrank, Teil im Detail, Woche, Reise.
Alle Zahlen: daten.md, nachgerechnet mit quelle/planer.py (Nachbau von `Planner.swift`).
