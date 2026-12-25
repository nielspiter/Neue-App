# Etapio (Wohnidee): Meisterentwurf „Das Zimmer hat eine Leiste“
Bilder `bilder/01…10`, `tafel.png`. Neu rechnen: `node quelle/shot.js` (Seiten `quelle/seiten.js`, Maße `quelle/stil.css`). Farbprobe: `quelle/farbprobe.py`, Nachbau des Rechenwegs aus `WallPaint` auf `DemoBefore`. Alle Bilder sind vorhandene App-Bilder.

**Idee:** Foto randlos bis unter die Uhr. Direkt daran sitzt die Budgetstrecke wie die Fußleiste des Zimmers. Foto und Leiste sind immer ein Stück.

## Satz und große Stelle je Seite
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 Einstieg | Ein Zimmer ändert sich Etappe für Etappe. | dasselbe Zimmer in drei Ständen |
| 02 Start, 10 dunkel | Jetzt ist der Couchtisch dran. | Foto mit einer Marke |
| 03 Vorhaben | Welcher Stil, welches Budget, los. | gewählter Stil, darunter alle 16 |
| 04 Vorschlag | Fünf Schritte in meinem Foto, mit Preis. | Foto mit fünf Marken |
| 05 Räume | Meine Zimmer und wie weit sie sind. | zwei Fotos mit Leiste |
| 06 Bezahlseite | Das bekomme ich für den nächsten Raum. | Schlafzimmer mit drei Schritten und Preisen |
| 07 Start, größte Schrift | wie 02 | wie 02 |
| 08 Farbe testen | So sieht Salbei an meiner Wand aus. | Wand im Foto |
| 09 Geschafft | Fertig, alles blau. | Vorher und Nachher |

## Ein Zeichen, eine Bedeutung
- **Blau = erledigt.** Felder und Haken, dazu nur der Knopf, der etwas erledigt („Als erledigt abhaken“). Sonst nirgends: keine blauen Links, Leistensymbole, Ränder oder Regler.
- **Schwarz = jetzt dran** (dunkel: weiß): Feld, Marke, gewählter Eintrag, alle übrigen Hauptknöpfe.
- **Grau mit Zahl = kommt noch. Blasses Ende = bleibt sicher übrig.**
- Marke: Punkt genau an der Stelle, 1,5 pt Linie, Scheibe daneben. Sie verdeckt den Gegenstand nicht mehr.
- Weiße Pille ohne Schatten = Beschriftung, mit Schatten = Knopf.

## Rechnung der Leiste (ändert sich)
Feld = **höchster** Preis, bezahlt = bezahlter Betrag, volle Breite = Budget (bisher: Mitte der Spanne). So ist das blasse Ende genau der Betrag „mind. … übrig“. Beispiel: 85 + 75 bezahlt, 300 + 160 + 80 offen, Rest 100 von 800. Fertig: 685 bezahlt, 115 übrig. Über dem Budget weiter roter Strich und „… über dem Budget“. Budget frei: kein Rest, Text nur „160 € bezahlt“.

## Farben hell / dunkel
Grund FFFFFF / 0B0B0F · Schrift und „jetzt“ 111318 / F2F3F5 · Nebentext 5F6672 / A3A9B5 · blau 2B3BE8 / 3E4DF0 · „kommt noch“ DFE2E9 / 2C2F39 · Rest F1F2F6 / 17181E · Linie E4E6EB / 24262D. Oben im Foto 96 pt Schleier (weiß .72 → 0, dunkel 0B0B0F .55 → 0), damit die Uhr auf jedem Nutzerfoto lesbar ist.

## Maße (pt, 393 × 852)
- Rand 20. Kopfknöpfe rund 44, Oberkante 62. Hauptknopf 54, Oberkante 750, mit Leiste 699. Schilder 12 vom Rand.
- Foto: 01 506 · 02 492 · 03, 04 336 · 05 353 × 206 · 06 322 · 07 356 · 08 424 · 09 512. Auf kleinen iPhones wird nur das Foto niedriger, nie der Text.
- Leiste: 34 hoch, davon 2 Lücke; Lücken 2, eckig, randlos, Mindestfeld 26. Klein 18, in der Karte mit gerundet. Größte Schrift 46, Mindestfeld 42.
- Marke „jetzt“ 46 mit Linie 34, größte Schrift 56 mit 16. Marken im Vorschlag 28 mit 18. Untere Bildhälfte: Scheibe nach unten, obere: nach oben; bei Platzmangel (Knopf, Rand) andersherum.
- Schrift Schibsted Grotesk: Titel 33/37, Schrittname 25/30, „Geschafft.“ 48/52, Liter 52, Text 17/22, Neben 15/20, klein 13/18. Größte Schrift 42/46, Preis 38.
- 03: 16 Kacheln 41 × 52, Raster 44,6 × 56, Tippfläche füllt das Raster; gewählt: schwarzer Rand 4 mit weißem Abstand.
- 08: Farbfelder 5 je Bildschirmbreite, 62 hoch, gewählt 84. Weitere Töne und „Eigene Farbe“ durch Wischen, letztes Feld bricht auf der Seitengrenze um (Seitenweise rollen), nie angeschnitten.

## Bewegung
- Abhaken (02): das schwarze Feld füllt sich in 0,35 s von links blau, Haken erscheint, Haptik; dann wird das nächste Feld schwarz und das Foto fährt in 0,5 s zur nächsten Stelle.
- 01: von links nach rechts blendet Streifen um Streifen ein (je 0,5 s), die Felder darunter werden mit blau.
- 04: Marken erscheinen in Reihenfolge, je 0,08 s. 09: Vorhang zieht einmal von rechts auf 40 %. Bewegung reduzieren: nur einblenden.

## Was sich im Code ändert
| Datei / Ansicht | Änderung |
|---|---|
| `Grundriss.swift` | neue Farben; Hauptknopf schwarz, zweite Art „erledigt“ blau; `RundKnopf` weiß auf Foto; Leistensymbole Tusche |
| `Etappen.swift` `BandLayout.value` | `change.high` statt Mittelwert; Tests anpassen |
| `RaumFoto.swift` `Budgetstrecke` | eckig, randlos, direkt am Foto; darunter eine Zeile statt drei Spalten |
| `RaumFoto.swift` `SchrittMarke` / `RaumFoto` | Punkt, Linie, Scheibe; Start zeigt nur den gewählten Schritt und rückt dessen Stelle ins Bild (`SpotMap`: waagerechter Anker neu) |
| `IdeasView.swift` | Raumname als Pille im Foto, Beschreibung per Tipp auf den Schrittnamen; Feld antippen wählt den Schritt wie bisher. „Neues Foto vom Stand“ steht weiter unten beim Rollen |
| `StylePickerView.swift` | `reel` und Raster entfallen, 16 Kacheln in zwei Reihen; „Stil aus einem Foto“ und „Passend zum Raum“ als eigene Zeile; Raum und Wunsch hinter „Vorhaben“ (Blatt), damit alles auf eine Seite passt |
| `ProposalView.swift` | `Vorhang` mit allen Marken statt einer; fünf Zeilen ohne Rollen; Zeile antippen klappt wie bisher auf; Stift = „Korrigieren“ (VoiceOver-Name), X = „Neues Foto“ mit Rückfrage. Idee, Farben, Bleibt, Hinweise beim Rollen |
| `RoomsView.swift` | Karte mit angesetzter Leiste, ohne Marken; „Neuen Raum fotografieren“ fest über der Leiste; „Raum ohne Vorschlag“ beim Rollen am Ende |
| `EtapioPaywall.swift` | `DreiStile` ersetzt durch Schlafzimmer mit drei Schritten; Abos als Zeilen |
| `PaintView.swift` | Farbreihe direkt am Foto, Sichern unten, Rückgängig als Kopfknopf |
| `Geschafft` | Raumzeile mit Pfeil statt Kopf |
| Erster Start | eigene Ansicht vor `CoreRoot` (Kern bleibt unverändert), Frage „welcome“ entfällt, danach „Zur Miete?“ |
| `DemoProposal*.json` | Stellen: 1 = 52/36, 2 = 14/46, 3 = 48/72, 4 = 66/25, 5 = 83/56 (alle 8 Sprachen) |

Neue Texte (8 Sprachen): %@ von %@ bezahlt · %@ übrig · 2 Schritte (`done.steps`) · Beispielzimmer in drei Etappen · Stil aus einem Foto · Passend zum Raum · Beispielbild · zusammen %@ · Etapio Plus: Vorschläge ohne Limit, mit Schritten und Preisen. Auch für Fassade, Garten und Balkon. · Erledigt (größte Schrift; VoiceOver weiter „Als erledigt abhaken“).

## Ehrlich geblieben
- Die KI erzeugt kein Bild. 04 zeigt nur, was `WallPaint.automatic` rechnet, mit Schild „Farbprobe, nur die Wand“. Bei weißer Wand steht dort das Foto ohne Vorhang.
- 01 ist als Beispielzimmer beschriftet (gerechnete Bilder, darum nie „fotografiert“). 02 und 09 zeigen in der App eigene Fotos.
- 06: alle Pflichtangaben ohne Rollen. Die Zeile zur Erinnerung steht nur, wenn `Reminders.promise()` sie deckt. Bei „Monat“ Knopf „Abo starten“ und passender Text. „Nachttisch“ und „Vorhänge“ sind Kurzformen der drei Schlafzimmer-Schritte.
- Liter: Wand 4,70 × 2,50 m, zwei Anstriche, 7 m² je Liter = 3,5.

## Fehler aus `geraet2.md`
| Befund | Lösung |
|---|---|
| Vorschlag wirklich zeigen, Nummern fehlen | Vorhang plus alle fünf Marken; Möbel bleiben beschrieben, nicht gezeigt |
| Vorschaubilder zeigen das Alte, Couchtisch angeschnitten, Text stößt an | kleine Ausschnitte entfallen überall (auch Raum und Fahrplan), Zahl statt Bild |
| 13 wirbt mit Garten, zeigt Wohnzimmer | zeigt ein Schlafzimmer mit echten Schritten; Fassade und Garten nur noch als Nebensatz |
| Leiste 31 % grau bei „mind. 90 €“ | Feld = Höchstpreis, Ende = sicherer Rest |
| 06 Maßzahlen uneinheitlich | nicht gezeichnet: alle Zahlen 15 halbfett an der Linie, unter 30 cm daneben |
| Hauptknopf in größter Schrift nicht im Blick | fest über der Leiste, 78 hoch, sofort sichtbar; auch auf der Bezahlseite fest unten |
| „noch 3 Schritte“ klein; „Apple.“ allein | ersetzt durch „2 von 5 erledigt“, 15 pt; Satz ohne einsames Wort (geschütztes Leerzeichen) |

**Offen:** Für Fassade und Garten gibt es kein eigenes Beispielbild. Die Räume bleiben als gerechnete Bilder erkennbar.
