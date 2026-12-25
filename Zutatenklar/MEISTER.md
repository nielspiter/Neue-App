# Listinta (Zutatenklar): Meisterentwurf
**Nur diese App kann:** das Wort finden, das auf der Packung FEHLT. Sie streicht die Zutat an und lässt im Strich ein weißes Feld frei: „Gelatine [woher?]“. Der Gegenstand ist der Leuchtstift mit Lücke. Er steht auf jeder Seite, und jedes Produkt erkennt man an seiner echten, angestrichenen Liste statt an Bild oder Punkt.
Verworfen: Produkte als Spalten mit Balken je Zutat, Ergebnis als Balkenliste (`quelle/varianten.png`, rechts): kürzt Wörter, sieht nach Tabelle aus, verliert den gedruckten Satz.

## Ein Satz je Seite
| Bild | Satz |
|---|---|
| 01 Einstieg | Die Packung sagt nicht alles. |
| 02 Start, 08 dunkel | Eine Antwort steht noch aus: Gelatine, woher? |
| 03 Hersteller fragen | Drei Fragen sind fertig, du kopierst sie nur. |
| 04 Ergebnis | Fraglich, und genau diese Stellen sind offen. |
| 05 Verlauf | Man sieht am Strich, welche Liste etwas hat. |
| 06 Bezahlseite | Jede Liste prüfen, so wie diese. |
| 07 Start groß | wie 02, Handlung bleibt sichtbar |
| z1 Profil | Danach wird angestrichen (Folge beider Einstellungen direkt gezeigt). |
| z2 Passt nicht, z3 geklärt („pflanzlich“ ohne Strich), z4 Grund, z5 Lexikon, z6 Ergebnis unten, z7 Kamera | `quelle/` |

## Zeichen und Farben (eine Bedeutung je Farbe)
- Gelb `#FFD05A`, Ende `#FFC23A` (dunkel `#F2B93B`/`#E3A621`) = fraglich. Rot `#FFA89E`/`#FF9488` (dunkel `#F28478`/`#E57165`) = passt nicht. Schrift auf Strich immer `#111318`, halbfett. Kein Strich = nichts Fragliches; nie Grün.
- Mandarine `#F2610D` mit schwarzer Schrift = nur Fotografieren. Alle anderen Hauptknöpfe `#111318`, Auswahl schwarz.
- Feld im Strich (Seitenfarbe, Radius .24 em, Schrift .82 em): „woher?“ wenn `worst != .fits` und `knownOrigins.isEmpty`; „strittig“ wenn die ausschlaggebende Regel `disputed` ist; sonst kein Feld. Bei `overridden`: kein Strich, graues Feld mit der eigenen Angabe (`source.*`).
- Bestand bleibt: Weiß / `#0B0B0F`, SF Pro, Linie `#E9EBEF` (dunkel `#25272E`), Nebentext `#646B78` (dunkel `#A0A6B2`).

## Maße
Rand 20. Großes Wort Start/Einstieg 76/101 semibold, Laufweite -3,5 %, Strich beginnt am Bildschirmrand, Buchstaben auf Rand 20. Urteil 46/52. Titel 34/40. Liste im Ergebnis 23/39, im Verlauf 15/24, Bezahlseite 28/47. Knopf 56, Kopfknöpfe 44, Tippflächen mindestens 44. Größte Schrift: großes Wort 84/111, Text 38/45, Knopf 76.

## Bewegung
Strich zieht je Zeile von links in 0,2 s, nacheinander; danach öffnet sich das weiße Feld (0,15 s). Antwort eingetragen: Feld füllt sich mit dem Wort, dann läuft der Strich nach links weg. „Bewegung reduzieren“: sofort fertig.

## Was sich im Code ändert
- `Views/MarkedList.swift`: Heute zeichnet jedes Wort einen eigenen Strich, daher die Stufen. Neu EINE Form je Zutat und Zeile: Rahmen der Wörter in `MarkedListLayout` nach `owner` und Zeile zusammenfassen, dahinter ein Pfad (schräges Ende .13 Zeilenhöhe-em, Kante höchstens 2 pt gebogen, dichteres Ende .24 em). Feld als letztes Element der Zutat, klebt am letzten Wort; Satzzeichen klebt am Feld. Kurze Zutaten (unter 16 Zeichen) nicht umbrechen, „Mono- und“ zusammenhalten. VoiceOver: „Gelatine, fraglich, Herkunft offen“. Kleine Fassung derselben Ansicht für Start, Verlauf, Lexikon, Profil, Bezahlseite.
- `Views/HomeView.swift`: Titel „Was steht drin?“ entfällt. Reihenfolge der großen Stelle: 1. offene Herstellerfrage (erste Zutat, sonst weitere im Produkt), 2. sonst neuestes Produkt mit Liste in 23 pt, 3. ohne Prüfungen das Beispiel vom Einstieg. Bei „strittig“ steht dieses Wort groß statt „woher?“. Kameraknopf fest über der Leiste (`safeAreaInset`), Liste rollt darunter mit weichem Rand. `CheckLine`: Liste statt Punkt und Datum; Datum steht im Ergebnis unten.
- `Views/ResultViews.swift`: Urteil im Strich seiner Farbe, Satz „Zu klären: …“ entfällt (steht als Strich in der Liste). **`bottomBar` immer zeigen, nicht nur im Prüf-Ablauf: bei fraglich „Hersteller fragen“ schwarz, daneben runder Kameraknopf; bei „passt nicht“ und „nichts Fragliches“ umgekehrt bzw. nur Kamera.** Produktname nur einmal (kein `navigationTitle`, solange der Kopf sichtbar ist). „Merken“ nur als Stern oben, der Knopf unter der Liste entfällt. „Unvollständig“: Verhalten und Knopf „Rest fotografieren“ bleiben, in Mandarine.
- `Views/Sheets.swift` `AskMakerSheet`: Titel nach Anzahl („Eine Frage“, „Zwei Fragen“ …), Zutat in der Frage angestrichen; kopiert wird unveränderter reiner Text samt Schlussformel und Betreff. Beide Knöpfe fest unten; „In einer Woche erinnern“ nach dem Kopieren wie bisher.
- `Views/ShelfView.swift`: Auswahl „Alle, Offen (fraglich und unvollständig), Passt nicht, Gemerkt“, nur mit Treffern. „Warten auf Antwort“ als eigener Block entfällt, Zustand heißt „fraglich, gefragt“; Tippen öffnet zum Eintragen. Suche hinter der Lupe.
- `Views/ProfileScreen.swift`: Ernährung und Umgang mit Unklarem wie z1; strittige Punkte, Sprache, Abo, Daten, Abzeichen folgen darunter unverändert.
- `Recipe.swift` / Kern-Bezahlseite: Beispiel-Liste als `paywallHero`, Tabelle mit ✓/∞ entfällt; Preise aus dem Store. Hat der Kern dafür keinen Platz, braucht es dort eine eigene Ausführung (Kern-Strang). Einstieg: `showcase` mit Foto und großem Wort.
- `ZKStyle`: Strichfarben oben. Neue Texte DE und alle Sprachen: „woher?“, „strittig“, „Antwort eintragen“, „seit gestern/… gefragt“, „Offen“. Im Polnischen/Spanischen Breite des Feldes prüfen.

## Fachlich unverändert
Stufen, Regeln, Spuren-Hinweis (Wortlaut), Koscher- und Siegel-Hinweis, „kein religiöses Urteil“, Tabellenstand, KI-Vermutung höchstens fraglich. z6 zeigt die Texte vollständig; Spuren-Hinweis steht schon im ersten Bild, bei langer Liste direkt hinter ihr.

## Fehler aus note.md
„Merken“ und Produktname doppelt: gelöst (ResultViews). Stufen im Marker: gelöst (MarkedList). „Hersteller fragen“ sofort sichtbar: gelöst (bottomBar). Fortschrittsbalken im Einstieg: Kern, hier nicht gezeichnet.

## Offen
- **Foto fehlt.** Alle Bilder der App sind gezeichnet, auch `demo-scan.jpg` (01 und z7). Gebraucht: echte Rückseite eines Fruchtgummi-Beutels ohne Marke, Folie leicht gewölbt, Tageslicht von links, Liste mit genau dem Text aus `DemoLabel.json`, 5 bis 8° schräg, 3000 px breit, scharf bis zum letzten Wort. Dazu die drei Strich-Vierecke neu einmessen.
- Erledigt: keine Frage zu Karmin mehr (Herkunft bekannt), dafür eine Frage nach dem Zertifikat.
- Beispieldaten in `RootView`: Fruchtgummi ist heute geprüft, aber gestern gefragt. Prüfung einen Tag früher legen.
- „noch 3 Prüfungen gratis“ entfällt in größter Schrift aus dem ersten Bild und steht dort unter der Liste.
- Knopfwort „7 Tage gratis testen“ setzt das vom Store gemeldete Gratis-Angebot voraus, sonst „Abo starten“.
