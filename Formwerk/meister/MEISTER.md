# Formwerk: Meisterentwurf

**Leitidee: Der blaue Spalt.** Nur diese App legt die eigene Körperlinie von heute genau über die vom ersten Foto. Was dazwischen liegt, ist die Veränderung, und genau dieser Spalt ist blau. Sonst ist in der App nichts blau: Knöpfe, Leiste, Schalter und Kreise sind schwarz (dunkel: hell).
Damit ist der Fehler „zwischen den Fotos keine sichtbare Veränderung“ gelöst: Die Linie wird nah herangeholt, statt den ganzen Körper klein zu zeigen. Nichts wird verzerrt oder übertrieben, nur vergrößert.

Verworfen: ganze Figur mit zwei Lupen (Skizze B; die Kreise wirken wie ein Baukasten, die Figur bleibt ein Piktogramm). Skizzen: `arbeit/skizze.png`. Durchgänge: `arbeit/durchgang1.png` bis `durchgang3.png`.

## Satz je Seite
| Bild | Satz | laute Stelle |
|---|---|---|
| 01 Einstieg | Blau ist, was sich an dir verändert hat. | Schulterpartie randvoll |
| 02 Start (08 dunkel, 07 größte Schrift) | Noch 12 Tage für Schultern und Rumpf. | halbe Körperlinie, Übungen stehen auf ihrer Höhe |
| 03 Kamera | Stell dich in deine letzte Linie. | helle Form im abgedunkelten Raum |
| 04 Ergebnis | Deine Schultern sind 3 % breiter. | „+3 %“ steht im Körper |
| 05 Verlauf | Der blaue Spalt wächst von Foto zu Foto. | Schulterlinien stehen auf ihrem Datum |
| 06 Bezahlseite | Nach jedem Foto wissen, was dran ist. | echte Auswertung an der Linie |
| 09 Vergleich | Zieh von November bis Dezember. | ganze Linie mit Maßen |
| 10 Ich | Deine Linie gehört dir. | Kopf-Schulter-Linie als Bild ohne Gesicht |

## Farben
Grund #FFFFFF / #0B0B0F · Schrift und Knopf #0E1116 / #F3F4F7 · Nebentext #5A6170 / #A3A9B8 · Haarlinie #E6E9EF / #262934 · stille Fläche #F1F3F7 / #1B1D25 · Körperfläche #F3F5F9 / #17181F · erste Linie #A4ACBB / #626A7C · **Spalt #3D3DF5 / #7C7CFF**, Schrift in Spaltfarbe dunkel #9A9AFF.
Schrift: SF Pro (im Entwurf Inter), Titel 34/40 halbfett, Text 17, Nebentext 15, Fußnote 13. SF Expanded entfällt. Rand 24. Hauptknopf 56 hoch, Pille.

## Bewegung
Beim Öffnen steht zuerst die graue erste Linie, dann läuft die neue Linie in 0,9 s hinaus, der Spalt füllt sich dabei blau. Nur auf Start und Ergebnis, einmal je neuem Foto. Bei „Bewegung reduzieren“ steht das Endbild sofort. Vergleich: Linie und Spalt folgen dem Finger, an jedem Fototermin ein leichter Tick.

## Schutz (unverändert streng)
- Kein Körperfoto auf Start, Verlauf, Ergebnis, Ich, Bezahlseite; nur die Linie. Das eigene Foto steht weiter unter „Zwei Fotos“, „Schieber“ und in der Einzelansicht.
- Breiter und schmaler sind gleich gefärbt. Kein Grün, kein Rot, kein Lob, keine Vorhersage-Linie.
- Die große Zahl auf Ergebnis und Verlauf nennt nur Schultern, nie Taille oder Körperfett als Überschrift.
- „Zahlen ausblenden“: große Zahl, Maße, Körperfett, Taille und Gewicht verschwinden; Überschrift „Deine neue Linie“. Spalt bleibt.
- Hilfe-Karte (`CareNote`) hat auf Start und Ergebnis Vorrang und steht direkt unter der Überschrift; „Hilfe bei Essen und Körperbild“ ist auf „Ich“ eine eigene, sichtbare Zeile.
- Sind die Aufnahmen nicht vergleichbar, gibt es keinen Spalt und keine Zahl, sondern den Grund.

## Fehler aus note.md
- Keine sichtbare Veränderung: gelöst durch Spalt und Nahansicht (Bilder 01, 02, 04, 05, 09). „Zwei Fotos“ und „Schieber“ sind nicht gezeichnet: Bauauftrag in `CompareView.swift`, Schulterausschnitt statt ganzem Foto (BAUPLAN 6).
- Datum neben den Balken: Jede Linie steht über ihrem Punkt, das Datum mittig darunter. Für Körperfett und Gewicht gilt dieselbe Achse (BAUPLAN 5).

## Fotos, die fehlen
Das Zimmer in Bild 03 ist ein gerendertes Raumbild aus Wohnidee, ein Platzhalter. Gebraucht werden mit schriftlicher Freigabe:
1. Leeres Zimmer, hochkant 3:4, iPhone auf Hüfthöhe, freie Wand, freier Boden, 2 bis 3 m Tiefe, Licht von vorn.
2. Dieselbe Person über 30 zweimal im Abstand von 6 bis 12 Wochen, gleicher Platz und gleiche enge Sportkleidung, von vorn, ohne Muskelpose, Gesicht nicht zu erkennen. Nur für „Zwei Fotos“, Schieber und Store.

## Runde „auf 8“ (geht vor)
Blau heißt nur noch „breiter“ (Fläche), schmaler ist schraffiert in Schriftfarbe; neben jeder Zahl steht das Wort. Die Beispiel-Figur ist ungleichseitig und trägt auf dem Einstieg ein Hemd, das Beispielfoto Sportkleidung. Bezahlseite: zwei statt drei Beschriftungen, Knopf direkt unter den Preisen, Bedingungen darunter.
