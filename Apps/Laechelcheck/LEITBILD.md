# Leitbild Lächelcheck

**Leitidee: Das Blatt.** Neben jedem Lächeln liegt ein weißes Blatt Papier. Ist es auf zwei Fotos gleich weiß, zählt der
Unterschied der Zähne. Ist es gelb, hat das Licht getäuscht. Das sieht man, ohne etwas zu lernen. Das Papier trägt auch die
Schrift: Das Datum steht auf dem Blatt im Foto.

**Eine Seite, ein Satz.** Die großen Fotostreifen sind das Lauteste, der Titel sagt in Worten, was man daran sieht. Heute
zeigt das letzte Foto groß und direkt darunter, über dem Knopf, das leere Blatt mit dem nächsten Termin; „Kein sicherer Unterschied“ (oder „4 Stufen heller“) ist dort nur eine
kleine Zeile. Ist heute kein Foto dran, stehen dort erstes und letztes Foto untereinander, der Termin am Knopf. Im Ergebnis stehen unter den Fotos zwei schmale Leisten mit Stufe und geschätzter Spanne. Der Vergleich beginnt mit dem
Schieberegler (Münder deckungsgleich, `PairPlacement`) und zeigt beide Spannen auf einer gemeinsamen Leiste. Jede Leiste nennt „hell“ und „dunkel“. In der neuen Gestaltung (Test) steht auf „Heute“ zuerst das Ergebnis: Urteil als Titel (die Farbstufe, ab vier zählenden Fotos der Vergleich), ein großes Foto, darunter die Farbleiste mit 20 Punkt Rand und bis zum Vergleich eine Zeile mit der Reihe der zählenden Fotos (klein, mit Datum) und dem leeren, gestrichelten Platz für das nächste; ab dem Vergleich stehen statt des einen großen Fotos zwei breite untereinander, oben das frühere, unten das neueste, die Münder deckungsgleich (`PairPlacement`) und die Zähne ganz zu sehen; beide Schilder nennen Tag und geschätzte Stufe, über der Leiste steht „Geschätzte Zahnfarbe im neuen Foto“, und der Termin steht direkt unter dem Knopf (der Hinweis bleibt direkt darüber). Dort füllt der Mund die Breite (0,82), vom Blatt bleibt ein schmaler Rand, und das Datum steht als kleines dunkles Schild unten links im Foto (Jahr erst, wenn es älter als ein Jahr ist). Zählt das neueste Foto nicht, bleibt das Blatt breit: Dann geht es um weiß gegen gelb.

**Eine Reihenfolge.** Überall steht das frühere Foto oben (oder links), das neue darunter (oder rechts), jedes mit Datum.
Ein Foto, das noch fehlt, hat schon seinen Platz: leeres Blatt mit Datum, rechts daneben, was zu tun ist (`SheetStrip`:
leerer Verlauf, Heute, „Ich“; im Plan steht rechts ein Beispielfoto). Auf der Ziel-Seite steht auf jedem Blatt, was darauf kommt. Im Tagebuch
liegen die Punkte zwischen dem letzten Foto und dem von heute.

## Farben
| Rolle | hell | dunkel |
|---|---|---|
| Akzent Kirschrot: Knöpfe, Auswahl, heutige Spanne | `#8C1232` | `#F0A3B4` |
| Tönung (erledigt) | `#FAEEF1` | `#2E161C` |
| Grund | `#FFFFFF` | `#0D0C10` |
| Text / leiser Text | `#17151A` / `#66636E` | `#F4F2F7` / `#A6A2B0` |
| Linie / Fläche | `#E8E7EC` / `#F4F4F7` | `#2A2830` / `#1B1A20` |
| Lampengelb, heißt nur „zählt nicht“ | `#8A5200` | `#F0B45A` |

Die Farben der Getränke im Tagebuch stehen in `Sources/Look.swift` und kommen sonst nirgends vor.

## Schrift und Maße
Systemschrift. Titel 36 halbfett, Zwischentitel 20 halbfett, Text 17, klein 15 und 13. Rand 20. Knopf 54 hoch als Pille.
Fotostreifen randlos, ohne Ecken, ohne Abstand; der Mund füllt in jedem Streifen gut die halbe Breite (0,56). Höhen: Heute 224, Regler 240,
Ergebnis zweimal 176, Verlauf 96, Bezahlseite 104. Kamera: Vorbild und laufendes Bild gleich groß, darüber eine feine Linie genau auf dem Lippenrand des letzten Fotos (`LipLine`).

## Verbote
- Kein farbiger oder getönter Grund: Er verfälscht den Blick auf Zahnfarben. Fotos im Dunkeln nicht abdunkeln.
- Keine Note für das Lächeln, keine geschönte Vorschau, kein „strahlend weiß“.
- Keine Veränderung melden, die nicht größer ist als die angenommene Unsicherheit beider Fotos; dann heißt es „Kein sicherer Unterschied“, nie „unverändert“. „Gelb statt weiß“ nur, wenn das iPhone es am Blatt misst.
- Beispielbilder nie ohne das Wort „Beispiel“.
- Möglichst nie dieselbe Aufnahme als zwei Tage zeigen. Ausnahme seit 26.12.2026: `beispiel-4` und `demo-scan` stammen aus fast derselben Aufnahme (anderer Ausschnitt, andere Neigung und Mundhaltung). Einstieg, erster Tag und Reihe zeigen verschiedene Menschen.
- Keine Karten mit Schatten, keine Verläufe, keine Großbuchstaben-Titel, kein Mund-Symbol, keine Tassenränder.
- Akzent nicht als Fläche hinter Text oder Fotos, Lampengelb nicht als Schmuck.
