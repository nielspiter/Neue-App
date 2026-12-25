# Pictolex (Ordner Wortfang): Meisterentwurf, 25.12.2026, in Swift umgesetzt

**Leitidee: Das Wort hängt am Ding, und was dir heute fehlt, ist ein leeres rotes Schild.** Das eigene Foto ist Lehrbuch, Aufgabe und Fortschritt zugleich.
Zustände, überall gleich: rotes leeres Schild = fehlt heute · weißes Schild = wird gelernt · Fragezeichen am Schild = KI unsicher · grüner Haken = richtig · Wort auf Rot = daneben · Ring ohne Schild = sitzt (ab 7 Tagen Pause).
Rot heißt nur „fehlt heute“ oder „daneben“. Schwarz ist Bedienung.

## Satz je Seite
| Bild | Satz |
|---|---|
| 01 Einstieg | An jedem Ding hängt sein Wort. |
| 02 Heute, 07 größte Schrift, 08 dunkel | 8 Wörter fehlen heute. |
| 03 Runde, 03b richtig, 03c daneben | Welches Wort fehlt hier? |
| 04 Ergebnis | 6 Wörter erkannt, bei einem ist die KI unsicher: zwei Vorschläge oder eigenes Wort. X fragt: Neues Foto oder Verwerfen. |
| 05 Fotos | Deine Fotos, und wo etwas fehlt. |
| 06 Bezahlseite | Fotografiere, so oft du willst. |
| 09 Wörter | Deine 31 Wörter, jedes mit seinem Ding. |
| 10 Ich | 16 Wörter sitzen. |
| 11 Geschafft | Heute fehlt keins mehr. |

## Eine Rechnung
Demo: 31 Wörter in 6 Fotos, Stufen 8/7/6/6/4, 16 sitzen. Heute fehlen 8 = 3 (Frühstück) + 3 (Küche) + 2 (Im Park). Nach der Runde (7 richtig, 1 daneben) sitzen 19; morgen fehlen 8 (Mindestgröße einer Runde).
Im Bild rechnet `quelle/screens.js`, in der App `Tagesstand` (`Lernlogik.swift`); dieselben Zahlen stehen als Test in `WortfangTests.swift`.
Schilder legen: `quelle/platz.js` = `Schilder.anordnen` in `Szenenbild.swift`. Passt ein großes Schild nicht, wird es kleiner; nur in sehr flachen Fotos darf es den Rand des Dings berühren, nie seine Mitte.

## Maße
Rand 20, Kopfknöpfe 44 rund, Hauptknopf 56 hoch, große Fotos randlos, kleine Fotos Radius 14, Ausschnitte 50 (Radius 10), 42 (9). Titel 32/36, Zwischentitel 24/29, Text 17/22, Nebentext 15/20, Kleingedrucktes 13/18. SF Pro (im Bild steht Inter dafür).

## Bewusste Abweichungen der App
Statuszeile auf Einstieg und Bezahlseite verborgen · freie Tage als Zeile unter der Woche · Mehrzahl und Fundort im offenen Wort · Schilder blenden über, statt zu fliegen.

## Fotos
Lizenzen: `Apps/Wortfang/BILDNACHWEISE.md`. Das Startpaket braucht noch zwölf echte Fotos: `Apps/Wortfang/APP.md`, „Fotos vor dem Store“.

Neu erzeugen: `node quelle/shot.js entwurf.html bilder` (prüft auch, dass kein Schild anstößt oder überlappt).
