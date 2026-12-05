# Prüfsatz Zutatenlisten für Zutatenklar

Stand 2026-12-05 · Ersteller: Zugang 2, Opus 5.5 (Auftrag A-2026-12-05-15) · Datei: `zutatenklar-zutaten.json`

## Zweck
80 echte Produkte aus dem deutschen Handel mit ihrer Zutatenliste und dem Ergebnis, das Zutatenklar zeigen soll.
Damit lässt sich prüfen, ob Lesen (KI, Rezept `halal`) und Abgleich auf dem Gerät (`Rules.swift` mit
`Resources/Lexicon.json`, Stand 2026-11) zusammen das richtige Ergebnis liefern, ohne vorher Packungen zu kaufen.
Die Fotos sind nicht dabei: Für einen Foto-Test die Packung mit der passenden EAN fotografieren oder den Zutatentext als
Bild setzen.

## Felder je Fall
| Feld | Inhalt |
|---|---|
| `id`, `ean`, `name`, `marke` | Kennung, Strichcode, Name und Marke laut Open Food Facts |
| `zutaten_text` | `ingredients_text_de` **wörtlich und unverändert** aus Open Food Facts (auch Tippfehler, Zeilenumbrüche) |
| `quelle`, `abgerufen` | `https://world.openfoodfacts.org/product/<EAN>`, 2026-12-05 |
| `gruppe` | Ergebnis halal bei üblicher Auslegung, in Worten |
| `erwartet` | `halal_ueblich`, `halal_streng`, `vegetarisch`, `vegan` mit den Stufen der App: `fits` = „Keine fragliche Zutat gefunden“, `unclear` = „Fraglich“, `conflicts` = „Passt nicht“ |
| `begruendung_halal` | je auffälliger Zutat: gedruckter Text → Tabelleneintrag → Stufe (üblich/streng) und der Grund aus der Tabelle |
| `wird_unterschiedlich_gesehen` | Einstufung hängt von der Strenge ab (Aroma, Karmin, Schellack, Vanilleextrakt, Weinessig, E476, E627/E631 …) |
| `herkunft_offen` | Herkunft nicht angegeben, deshalb schon bei üblicher Auslegung „fraglich“ (Gelatine, E471/E472, Lab, Käse, Fleisch ohne Schlachtangabe) |
| `kritische_zusatzstoffe_off` | kritische E-Nummern laut Open Food Facts (`additives_tags`) |
| `allergene_off`, `spuren_off` | Allergen- und Spuren-Tags von Open Food Facts (nur die 14 EU-Hauptallergene), **nur zur Information** |
| `siegel_off` | Halal-, Vegan- und Vegetarisch-Siegel laut Open Food Facts, nur Hinweis |
| `hinweise`, `falle` | Besonderheiten; `falle` = die App liegt heute vermutlich falsch (siehe unten) |

Annahmen für `erwartet`: Liste vollständig lesbar, Tabelle nicht abgelaufen, keine eigene Wahl bei strittigen Punkten.
Koscher ist nicht enthalten (die App sagt dort immer, dass nur ein Siegel koscher belegt).

## Verteilung
| Halal, übliche Auslegung | Anzahl | Beispiele |
|---|---|---|
| Passt nicht | 27 | Schinken, Salami, Leberwurst, Gelatine vom Schwein, Rum, Likör, Alkohol als Zutat |
| Fraglich | 27 | Gelatine ohne Tierart, Rindergelatine, Karmin (E120), Lab/Käse, E471, E492, Geflügel |
| Keine fragliche Zutat gefunden | 26 | Nutella, Cornflakes, Mozzarella mit mikrobiellem Lab, Marmelade, Ketchup |

Bei strenger Auslegung: 32 × passt nicht, 33 × fraglich, 15 × keine fragliche Zutat (Aroma, Schellack, Vanilleextrakt
werden fraglich; Karmin wird „passt nicht“). 40 Fälle hängen von der Strenge ab, 38 haben eine Zutat ohne
Herkunftsangabe, 7 tragen laut Open Food Facts ein Halal-Siegel (es ändert die Stufe nicht).

Strittige Zutaten sind genau so eingestuft, wie die App sie einstuft, nicht neu bewertet:
- E471, Gelatine, Lab, Käse: schon bei üblicher Auslegung „fraglich“ („Herkunft nicht angegeben“).
- Aroma: üblich ohne Einwand, streng „fraglich“. Karmin: üblich „fraglich“, streng „passt nicht“.
- Alkohol als eigene Zutat (auch in kleiner Menge, z. B. Burger-Brötchen, Gochujang): „passt nicht“, weil die Tabelle
  Ethanol so führt. Der Fall hat einen Hinweis, dass Restmengen unterschiedlich gesehen werden.
- Molkenpulver ist ein Milcherzeugnis und für halal ohne Einwand. Lab dagegen ist „fraglich“.

## Zwei Fallen (Fehler in der Suche der App, gefunden beim Zusammenstellen)
- **„Tomatenfruchtfleisch“** (Barilla Napoletana, 8076809513692): Das Suchwort „fleisch“ greift, die App zeigt dann
  wahrscheinlich „fraglich“ (halal) und „passt nicht“ (vegetarisch). Richtig ist pflanzlich.
- **„Weingeistessig“** (Heinz Ketchup, 87157277): Das Suchwort „weingeist“ steht unter Ethanol, die App zeigt dann
  wahrscheinlich „passt nicht“. Es ist Essig, kein Trinkalkohol.
`erwartet` enthält jeweils das richtige Ergebnis, `falle.app_heute_vermutlich` das, was die App heute wohl zeigt.
Code wurde nicht geändert.

## Lizenz
Produktdaten von **Open Food Facts** (https://world.openfoodfacts.org), Datenbank unter der
**Open Database License (ODbL) 1.0**, Einzelinhalte unter der Database Contents License (DbCL) 1.0.
Namensnennung bei jeder Weitergabe: „Daten von Open Food Facts, ODbL“. Wer diesen Satz verändert und weitergibt,
muss ihn wieder unter der ODbL weitergeben. Die erwarteten Ergebnisse und Begründungen stammen von Zutatenklar
(aus der eigenen Tabelle abgeleitet) und sind kein religiöses Urteil.

## Grenzen
- Open Food Facts wird von Freiwilligen gepflegt: Zutatentexte können veraltet, unvollständig oder falsch abgetippt
  sein. Gilt beim Foto-Test die echte Packung, kann das Ergebnis abweichen; dann zählt die Packung.
- Die Erwartung wurde mit einem Nachbau der App-Regeln in Python berechnet (Zutaten aufteilen, Suchwörter wie in
  `Lexicon.swift`, Regeln wie in `Rules.swift`). Zutaten, die nicht in der Tabelle stehen, wurden nach Wortlaut
  eingeordnet (Zucker, Mehl, Öl = pflanzlich; Milch, Ei = Milch/Ei), wie es das Rezept von der KI verlangt. Liest die
  KI eine Zutat anders, kann das Ergebnis abweichen.
- Der Nachbau trennt Zusätze in Klammern als eigene Zutat („Speisegelatine“ und „Schwein“). Die KI fasst sie
  wahrscheinlich zusammen; die Stufe bleibt gleich.
- Allergene bewertet Zutatenklar nicht (das macht Spurenfrei); die Allergen-Felder sind nur zum Vergleich da. Die
  Tags von Open Food Facts sind teilweise ungenau (z. B. Milch bei Cornflakes).
- Kaum Fälle mit E542 (in den deutschen Daten nicht gefunden) und E441 als Nummer (meist steht „Gelatine“).
- Keine fremdsprachigen Listen, keine schlecht lesbaren Fotos; das deckt `faelle.json` bzw. der verdeckte Satz ab.
