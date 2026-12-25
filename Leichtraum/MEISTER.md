# Leichtraum: Meisterentwurf „Was geschafft ist, verschwindet“
Bilder `bilder/01…12`, `tafel.png`, Daten `daten.md`, Skizzen `skizzen/zwei-aufbauten.png`. Neu rechnen und messen: `node quelle/shot.js`. Inter steht für SF Pro.

## Die eine Sache
Nur diese App kennt das Foto deines vollen Schranks und arbeitet es Fläche für Fläche ab. Also ist das Foto selbst der Fortschritt: Jede geschaffte Zone verschwindet aus dem Bild und wird Seitengrund. Was noch zu sehen ist, ist noch zu tun. Kein Ring, kein Balken, keine Prozentzahl. Im frei gewordenen Platz stehen Überschrift und Aufgabe.
Verworfen: Aufbau B (Liste der Dinge, die Lücken bekommt). Ehrlich und eigen, aber ohne Foto kalt und nach drei Tagen unverständlich; er lebt klein auf „Losgelassen“ weiter.

## Satz und laute Stelle je Seite
| Seite | In drei Sekunden | Laut |
|---|---|---|
| 01 Einstieg | Was geschafft ist, verschwindet aus dem Foto. | der verblassende Schrankboden |
| 02 Heute, 08 dunkel | Nur noch die Kleiderstange, 10 Minuten. | der übrige Fotostreifen |
| 03 Block | Noch 6:24. | die Uhr |
| 04 Plan | Fang unten an. | der Schrank in drei Teilen |
| 05 Räume | Der Schrank ist fast leer, der Schreibtisch fertig. | die zwei Fotos |
| 06 Bezahlseite | So wurde dein Schreibtisch, jetzt jeder Raum. | Vorher und Nachher |
| 07, 07b größte Schrift | wie 02 | Überschrift und Streifen |
| 09 Stapel | Passt die Winterjacke noch? | die Frage |
| 10 Nachher | Der Schrank ist geschafft. | der Schieber |
| 11 Losgelassen | Das ist weg. | die Namen |
| 12 Ich | Dein Warum: Mehr Platz. | das eigene freie Zimmer |

## Zeichen (überall gleich)
- **Fehlender Bildteil = geschafft**, immer mit Haken und Zonenname daneben. Er füllt sich mit der Seitenfarbe, also Weiß oder im Dunkeln fast Schwarz.
- **Gelb = das tust du jetzt**: der Hauptknopf und in 04 die Zone Nummer 1. Sonst ist nichts gelb.
- Ist alles weg, kommt das Bild als echtes Nachher-Foto zurück. Die App erzeugt nie ein aufgeräumtes Bild.

## Farben
Akzent, Vorschlag für das STILREGISTER: **Zitrone #F6EE2B**, Schrift darauf #14151A, nie als Schriftfarbe. Dort nicht vergeben; Nachbarn sind VentoMap #FFC700 (wärmer, nur Karte) und Hausrunde #C8F031 (nur ein Punkt). Malve #9A4F7A entfällt, sie liegt neben Trinota #B43E7C. Pfirsich und die vier Stapelfarben entfallen.
Hell: Grund FFFFFF, Schrift 14151A, Nebentext 616672, Linie E7E9EE, Fläche F3F4F7. Dunkel: 0D0E12, F3F4F7, A2A7B4, 262932, 1B1D24; Fotos auf 86 % Helligkeit.

## Maße (pt)
Rand 20. Titel 42/46 Regular, Laufweite −1,3 (Bezahlseite 36/41). Zwischentitel 22/28 Semibold. Text 17/23, Nebentext 15/20. Uhr 112 Light, gleich breite Ziffern. Hauptknopf 56, Radius 28. Kopfknopf Kreis 44. Zeilen 53 bis 62. Fotostreifen ohne Rand und ohne Radius über die volle Breite, Fugen 5 (nur 04), zwischen Räumen 2.

## Bewegung
Aufgabe geschafft und Zone fertig: Der Streifen verblasst in 0,9 s, dann rücken die Texte in den freien Platz (0,5 s). Seite 01 zeigt genau diesen Augenblick, angehalten. Bei „Bewegung reduzieren“ nur Überblendung 0,3 s.

## Was entfällt
Wochenleiste, Serie auf Heute, Balken „Wird jeden Tag leichter“, drei Zahlenkarten, Fortschrittsbalken, Ring, Konfetti, Abzeichen-Raster (bleibt hinter „Abzeichen“), schwebende Leiste, Symbole der vier Stapel.

## Fotos: benötigt
Die Bilder im Entwurf sind **eigene gerechnete 3D-Bilder** (`quelle/szene`, ohne fremde Vorlagen), keine echten Fotos. Die App hatte nur grobe Zeichnungen (`SeedBefore/After.jpg`). Für Store und Beispiel werden gebraucht, jeweils Hochformat, gleicher Standpunkt, Tageslicht, ohne Personen und Schriftstücke:
1. offener voller Kleiderschrank, oben Stapel, Mitte Stange, unten Schuhe, Kartons, Ledertasche; dasselbe danach.
2. voller Schreibtisch mit Büchern und Kartons darunter; dasselbe danach.
Bis dahin tragen die gerechneten Bilder; sie dürfen nicht als Kundenfotos bezeichnet werden.

## Noch schwach
- Die Idee braucht die Lage jeder Zone im Foto. Die liefert die KI heute nicht (siehe BAUPLAN 1). Ungenaue Grenzen schneiden Dinge an.
- Zimmer mit verstreuten Zonen ergeben Rechtecke statt Streifen; das ist hier nicht gezeichnet.
- 09 kann das einzelne Ding nicht hervorheben, nur seine Zone.
- „Ich“ ist außer dem Foto eine normale Liste.
