# Wiederwert: Hauptablauf im Simulator und Zeitvergleich (Messlatte Nr. 28/33)

Stand 28.11.2026, 23:19 UTC. App, Kern und Rezept aus dem Sammelzweig (`claude/project-thread-hebc7k`, Stand mit f11ad63
„Wunschablauf und erste Aussehens-Runde“). Echte KI-Auswertung über den Vermittler dieses Stands (gpt-5.4-mini), iPhone-Simulator,
Deutsch. Werkzeug: `qa/UIAblauf/HauptablaufTests.swift`, `scripts/qa_hauptablauf.sh`, Workflow „Hauptablauf“.
Rohdaten und alle Bildschirmfotos: [hauptablauf/](hauptablauf/README.md). Kosten: 2 Auswertungen, rund 1 Cent.

Gemessen wurden zwei Teile hintereinander: Teil 1 mit Zustimmung (erster Start), Teil 2 ist die wiederkehrende Hauptaufgabe.
Fotos: Jeans (Denimjeans2.JPG) und weiße Sneaker (A pair of white shoes.jpg) aus Wikimedia Commons.

## Ergebnis

| Schritt (Teil 2) | Bildschirmfoto | Stand |
| --- | --- | --- |
| Start: Stapel mit „Nächstes Teil fotografieren“ | [teil2-01](hauptablauf/teil2-01-vor-nächstes-teil-fotografieren.jpg) | da |
| Foto | (im Test vorgegeben, Auslöser und „Weiter“ entfallen) | da |
| Preis | [teil2-02](hauptablauf/teil2-02-vor-angaben-stimmen---an-vinted-üb.jpg): 15 €, Spanne 8–25 €, drei Preisstufen, Einstellpreis 17 € | da |
| Plattform vorausgewählt | Knopf „Angaben stimmen – an Vinted übergeben“ | da |
| Anzeige | Titel, Farbe, Mängel, Text; „Als Karte teilen“ | da |
| Übergabe | [teil2-03](hauptablauf/teil2-03-uebergabe.jpg): Teilen-Menü von iOS, Text in der Zwischenablage | da, siehe Befund 2 |

Beide Teile kamen ohne Fehler bis zur Übergabe. Die Auswertung dauerte 5,8 s (Teil 1) und 3,8 s (Teil 2), gemessen am Vermittler.

### Tipper bis zur Übergabe (Teil 2)

| Weg | Tipper |
| --- | --- |
| Vom Stapel: „Nächstes Teil fotografieren“, Auslöser, „Weiter“, „Angaben stimmen“, Vinted im Teilen-Menü | **5** |
| In Serie (nach „Ablegen und nächstes Teil“ ist die Kamera schon offen): Auslöser, „Weiter“, „Angaben stimmen“, Vinted | **4** |

Das Ziel „höchstens 4“ ist in Serie erreicht, vom Stapel aus nicht. Das Soll zählt 4 und setzt dabei die offene Kamera voraus.
Vorschlag: Nach der Übergabe kehrt die App mit dem Knopf „Nächstes Teil fotografieren“ zurück (sie tut es, siehe
[teil1-05](hauptablauf/teil1-05-uebergabe.jpg)). Der Weg über den Stapel kostet den einen Tipper mehr nur beim ersten Teil einer Sitzung.

Die Sekunden im Test (33 s für Teil 2) sind keine Nutzerzeit: Der Testroboter wartet nach jedem Tipper fest 2 bis 3 s.

## Nachmessung 29.11.2026 (Stand hebc7k ~03:45 UTC)

Der Übergabe-Knopf heißt jetzt „An Vinted übergeben“. Die Auswertung startet nach dem Foto von selbst. Die Tipper bleiben bei 4 in
Serie und 5 vom Stapel (Start über die Kamera-Taste in der Leiste). Das Teilen-Menü bietet jetzt „Bild sichern“ an, das Foto geht also
mit (Befund 2 im Simulator teilweise erledigt; ob Vinted es übernimmt, zeigt weiter nur das iPhone). Details:
[messung-2026-11-29.md](messung-2026-11-29.md), Abschnitt B.

## Befunde

1. **Gleiche Preise bei verschiedenen Teilen.** Jeans und Sneaker bekamen beide 15 € (Spanne 8–25 €), „Unsicher“, „Zustand Gut,
   2 sichtbare Mängel“. Das kann Zufall sein, wirkt aber schablonenhaft. Mit dem stärkeren Modell (Modellvergleich) prüfen.
2. **Übergabe nur so gut wie die Ziel-App.** Die App gibt Foto und Text an das Teilen-Menü und kopiert den Text. Ob Vinted aus dem
   Teilen-Menü ein neues Inserat mit Foto anlegt, lässt sich im Simulator nicht prüfen (Vinted ist dort nicht installiert). Im
   Simulator zeigt die Vorschau oben nur den Text. **Am iPhone prüfen:** Erscheint Vinted im Teilen-Menü, und kommt das Foto mit?
   Wenn nicht, muss der Nutzer in Vinted das Foto erneut wählen und den Text einfügen (rund 4 Tipper mehr).
3. Der Preis ist „Unsicher“ bei No-Name-Teilen. Das ist ehrlich, die drei Preisstufen helfen trotzdem bei der Entscheidung.

## Zeitvergleich Nr. 33: App gegen neuen KI-Chat (Schätzung)

Gemessen sind nur die Auswertungszeiten. Die Bedienzeiten sind geschätzt (rund 1 s je Tipper, Lesen nach Textmenge).

| Schritt | Wiederwert | Neuer KI-Chat (z. B. ChatGPT-App) |
| --- | --- | --- |
| App öffnen, Foto | Kamera offen, Auslöser, Weiter: ~4 s | Chat öffnen, neuer Chat, Foto aufnehmen oder wählen: ~8 s |
| Frage | entfällt | „Was ist das wert, schreib mir eine Vinted-Anzeige“ tippen: ~10–15 s |
| Warten | 4–6 s (gemessen) | 6–20 s (Astra ohne Rezept gemessen ~6 s, übliche Chat-Modelle länger) |
| Ergebnis lesen | Preis groß, drei Stufen: ~5 s | Fließtext mit Spanne und Anzeige: ~15–20 s |
| Zur Plattform | „Angaben stimmen“, Vinted: 2 Tipper, ~3 s | Text markieren, kopieren, Vinted öffnen: ~8 s |
| **Bis zur Übergabe** | **~16–18 s, 4–5 Tipper** | **~47–70 s, 10–14 Tipper und Tippen** |
| In Vinted | Foto und Text vermutlich neu einfügen (Befund 2) | Foto neu wählen, Text einfügen, Preis von Hand |
| Danach | Teil liegt im Stapel mit Preis und Stand, Einnahmen | nichts gespeichert |

Ergebnis: Bis zur Übergabe ist die App etwa dreimal so schnell und braucht kein Tippen. Der größte offene Punkt ist der letzte
Schritt in Vinted (Befund 2). Dort verlieren beide Wege Zeit, und erst ein Test am iPhone zeigt, wie viel.

## Grenzen

- Simulator statt iPhone. Die Kamera ist durch ein vorgegebenes Foto ersetzt, und das Teilen-Menü enthält keine Marktplatz-Apps.
- Je Weg ein Lauf mit zwei Fotos, die Streuung ist nicht gemessen.
- Heutiges Modell (gpt-5.4-mini). Mit gpt-6.1-terra dauert die Auswertung im Modellvergleich etwa 11 s statt 4 s. Die App läge dann bei
  rund 23–25 s bis zur Übergabe und wäre immer noch etwa doppelt so schnell wie der Chat. Die Wartezeit sollte dann sichtbar sinnvoll gefüllt sein.
