# Sepalio (Blattkunde): Meisterentwurf „Farbe ist Wasser“
Neu rechnen: `node quelle/shot.js`. Bilder `bilder/01…08`, Zusatz `z1` nach dem Gießen, `z2` Garten, `z3` Profil, `z4` Bezahlseite größte Schrift. Daten einmal in `quelle/lib.js` (`G`). Inter steht für SF Pro. Demotag Fr, 25.12.2026.

## Leitidee
Das eigene Foto ist die Anzeige. Die Farbe reicht von unten so hoch, wie das Wasser nach Gießplan noch reicht; darüber ist das Foto blass. Ganz blass = heute gießen. Antippen von „Abhaken“ lässt die Farbe zurücklaufen. Funktioniert mit jedem Foto, ohne Bilderkennung auf dem Gerät.
**Verworfen (quelle/skizze.png, rechts):** freigestelltes Blatt, das bei Durst hängt. Leichter und verspielter, aber ein sauber ausgeschnittenes Blatt ist bei dichtem Grün nicht zuverlässig zu bekommen; mit Nutzerfotos sähe es oft kaputt aus.
**Es ist der Plan, keine Messung.** Nie „ist trocken“ behaupten, nur „heute gießen“.

## Satz und große Stelle
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 | Ein Foto: Name, Gift, wie lange das Wasser reicht. | das halb gefärbte Foto |
| 02 / 08 | Der Farn braucht heute Wasser, die anderen noch nicht. | vier Fotos nebeneinander |
| 03 | Jetzt die Blüte fotografieren. | der Sucher |
| 04 | Fensterblatt, giftig für Katze und Hund. | Foto mit Name, Giftfeld direkt daran |
| 05 | Alles, was ich bestimmt habe, und was davon giftig ist. | die Fotowand |
| 06 | Drei Pflanzen gratis, danach jede. | drei schmale Fotos, ein breites (Lupine) |
| 07 | wie 02 | Satz und blasses Foto |
| z3 | Zwei meiner Pflanzen sind giftig für die Katze. | genau diese zwei Fotos |

## Zeichen
- **Blass über Farbe, weiße Linie = Wasserstand.** Nur bei Gartenpflanzen auf Einstieg, Start, Garten, Pflanzenseite. Auf Ergebnis, Herbar, Profil und Bezahlseite steht das Foto voll in Farbe und ohne Linie: dort gibt es keine Aussage zum Wasser.
- Tag steht immer direkt ÜBER der Linie. **Blau = Gießen**, sonst nichts blau.
- **Orangerot = giftig**, sonst nichts orangerot. Helle Tönung = leicht giftig. Weiße Marke = unbekannt, nie „ungiftig“. Immer Wort plus Dreieck; im Giftfeld 04 genügt das Wort.
- Jade = Hauptknopf. Schmale Fotos: Name senkrecht, von unten nach oben; breite Fotos: Name waagerecht.

## Maße (pt)
- Rand 20, Titel 32/37 Semibold, Name auf dem Foto 44/48, Hauptknopf 54, Kopfknopf Kreis 44. Fotos randlos, ohne Radius, 2 Abstand, keine Rahmen, keine Klebestreifen.
- **Start-Reihe:** Höhe 516 ab y 0. Erste fällige Pflanze 171 breit, die übrigen teilen den Rest gleich (hier 3 × 74). Höchstens vier; sortiert nach Gießtag. Bei 1 Pflanze volle Breite, 2: 60/40, 3: 171/111/111. Mehr als vier: zusätzlich die Zeile „5 weitere im Garten“ unter dem Satz. Sind mehrere heute fällig, ist die am längsten fällige breit; jede blasse Spalte lässt sich antippen und öffnet sie breit.
- **Wasserstand:** Anteil = Tage bis Gießtag ÷ Abstand (auf 0…1 begrenzt). Linie bei y = 92 + (1 − Anteil) × (H − 92). Oben bleiben 92 immer blass, dadurch ist die Uhrzeit auf jedem Foto lesbar. Linie 2, weiß. Im Garten (z2) ohne diese 92.
- Blass hell: Grund F3F6F5, Foto Sättigung 0, Kontrast 0,62, Helligkeit × 1,42, Deckkraft 0,5. Dunkel: Grund 0D1110, Sättigung 0, Helligkeit 0,75, Deckkraft 0,5.
- Abdunklung unten auf Fotos: 0A1A12, 0 → 77 %, Höhe 45 bis 72 %. Pflicht wegen weißer Namen auf hellen Blättern.
- Name senkrecht 23/28 Semibold, Tag 15/20 Semibold; schmale Spalte Wochentag kurz („Mo“), breite lang.
- Ergebnis: Foto 404, Giftfeld 84 randlos, Reihenfolge: wer im Haushalt lebt zuerst.
- Herbar: Zeilen 201 hoch, Breiten im Wechsel 236/157 und 157/236.
- Größte Schrift: Reihe 420 hoch, zwei Spalten 236/157, Name der ersten entfällt auf dem Foto (steht als Satz darunter), Knopf „Bestimmen“ 70 hoch.

## Farben (hell / dunkel)
Grund FFFFFF / 0D1110 · Text 121815 / F2F5F3 · Nebentext 5C6863 / 9DAAA4 · Linie E6EBE8 / 242B28 · Fläche F1F5F3 / 1A201E · Jade 12805C / 3FBF8F (Schrift darauf FFFFFF / 06231A) · Gießen 0E73AE / 5DB8EA (statt 1687C9, das mit weißer Schrift zu schwach war) · Gift C23B10, Tönung FDEBE4 mit Schrift 8F2A0A, Schrift auf Dunkel FF9A78.

## Bewegung
- **Abhaken (Signatur):** Linie steigt in 0,9 s mit leichtem Nachschwingen von unten bis oben, die Farbe folgt ihr; Tag wechselt oben auf den neuen; leichtes Tippgefühl am Ende. 6 Sekunden „Rückgängig“ (gibt es schon), dann ordnet sich die Reihe neu.
- **In meinen Garten:** Das große Foto schmilzt auf seine Spalte zusammen (`matchedGeometryEffect`) und rückt in die Reihe.
- Beim Öffnen keine Bewegung. „Bewegung reduzieren“: nur überblenden.

## Bauauftrag
| Datei | Änderung |
|---|---|
| neu `Views/WaterPhoto.swift` | Foto mit Wasserstand (zwei Lagen, obere mit `saturation(0)` und Maske), Name, Tag. Ein Baustein für Start, Garten, Pflanzenseite, Einstieg. Foto auf Anzeigegröße verkleinern, sonst ruckelt es. |
| `Models.swift` | `waterLevel(now:)` aus `daysUntilDue` und `waterEveryDays`. Ohne Gießplan: `nil`, Foto voll und ohne Linie. Test dazu. |
| `StartView.swift` | Reihe, Satz, eine Zeile Doktor, ein Knopf. `LatestSpecimenCard`, Aufgabenliste, Zähler entfallen. Lichtmesser wandert ganz in Garten (Sonne oben rechts) und Pflanzenseite. Nichts fällig: Satz „Nächster Gießtag: Montag“. Noch keine Pflanze: ein blasses Beispielfoto mit „Beispiel“, Knopf bleibt. |
| `GardenView.swift` | Fotowand statt Zeilen; Wochenpunkte, Heute-Spalte und Zeichenerklärung entfallen. Düngen steht als Wort beim Tag und auf der Pflanzenseite. Giftfilter = runder Dreieck-Knopf oben rechts im Herbar; im Garten steht er links neben der Sonne, sobald jemand im Haushalt lebt (in z2 nicht gezeichnet). |
| `Herbar.swift` | `SpecimenSheet`, `PaperSheet`, `tapedCorners`, `BadgeLeaf`-Streifen weg. Belegnummer nur noch auf der Pflanzenseite und dem teilbaren Etikett (auch dort ohne Klebestreifen). |
| `PlantResultView.swift` | Foto 404 randlos, Name darauf, Giftfeld direkt darunter, Merkmale als Satz statt Nummern (die Nummern zeigten auf nichts im Foto). Pflege, Doppelgänger, Quelle und Hinweis „Nie nach dieser App essen“ unter der Zeile „Pflege und Doppelgänger“, die nach unten rollt. Bei „wahrscheinlich/unsicher“: statt Hauptknopf „Foto ergänzen“ mit dem fehlenden Teil; „In meinen Garten“ wird zweiter Knopf; nirgends „ungiftig“. |
| Einstieg (`onboardingHero` in `Herbar.swift`) | wie 01, ohne Fortschrittsbalken auf dem Foto; ab Seite 2 Balken linksbündig bei 20 (heute rechts verschoben, Kernfehler). |
| `ProfileScreen.swift` | Kopf z3 aus Haushalt und `Household.isRisk`; niemand gewählt: Kopf „Wer lebt bei Ihnen?“ ohne Fotos. Darunter weiter: Abzeichen, Datenschutz, Daten löschen, Quellen. „3 gratis übrig“ kommt aus dem echten Zähler. |
| `Recipe.swift`, Kern `PaywallView` | siehe unten |
| Kern `ScanFlowView` | Fotoplätze als vier randlose Felder unter dem Sucher; „Bestimmen“ sichtbar ab dem ersten Foto. |
| Texte, 8 Sprachen | neu: „Farbe darin zeigt …“, „Abhaken“, „… hat Wasser.“, „in %d Tagen gießen“, „Sechs Pflanzen“ (Mehrzahl beachten), „Zwei sind giftig für Ihre Katze“ (Mehrzahl, Hund/Kinder). |

VoiceOver liest je Spalte „Basilikum, morgen gießen“; Farbe allein trägt nie die Aussage.

## Fehler aus note.md
- **Bezahlseite am Fuß angeschnitten** (`Packages/PhotoCore/Sources/PhotoCore/Paywall/PaywallView.swift`, Ausführung `.calm`): Alles passt auf 852 ohne Rollen (06). Rechtliches einmal, die drei Links in EINER Zeile. Auf kleineren iPhones schrumpft nur das Foto (246 → mindestens 130). Rollt es doch, dann unterer Abstand = gemessene Höhe des Knopfblocks + 16.
- **Größte Schrift, Preise erst nach Rollen:** z4: Foto nur 120, beide Preise und Abbuchungstag ohne Rollen über dem festen Knopf; Gratisteil, Kündigung und Links folgen darunter beim Rollen. Kein Zeichen mehr über dem Titel, Schließen-Kreuz wächst nicht mit, keine Trennung im Wort.
- **Fotos klein / Klebestreifen:** entfällt überall, siehe oben.

## Fotos
Vorhandene gemeinfreie Fotos aus `Resources/DemoPhotos`. Schwach:
- `garden-2` Zitronenbaum: dunkel, unscharf, unreife Frucht. Gebraucht: gelbe Zitrone mit Blättern in Tageslicht, hochkant, mindestens 1800 × 2400.
- `demo-scan` / `garden-0` Fensterblatt: gleiche Aufnahme aus einem Park mit Beckenrand, nur 900 breit. Gebraucht: eine Monstera im Zimmer am Fenster, ein Blatt formatfüllend, mindestens 1800 breit; dazu eine zweite Aufnahme mit Blüte oder ganzer Pflanze.
- `herbar-1` Lupine: zeigt Hülsen, Blüten kaum. Gebraucht: blühende Lupine von vorn.
- Demodaten: Farn heute fällig (3 Tage), Basilikum morgen, Zitronenbaum in 3, Fensterblatt in 6 Tagen; Lupine auf „sicher“, damit Herbar und Bezahlseite übereinstimmen.

## Noch schwach
Senkrechte Namen brauchen einen Blick länger als waagerechte. Der Wasserstand erklärt sich erst durch Einstieg und Tagesangabe. Gebaut und am Gerät geprüft ist nichts; die Wirkung sehr heller Nutzerfotos (weiße Blüten) in der blassen Lage muss am iPhone getestet werden.
