# Menüwahl: Meisterentwurf „Der gedeckte Tisch“
**Was nur diese App kann:** Sie sitzt mit am Tisch und übersetzt zwischen zwei Menschen: Aus der Karte wird ein Satz, den die Bedienung lesen kann. **Gegenstand:** der Tisch von oben. Weiß oben ist die App, das Tischtuch darunter ist der Tisch. Darauf liegt immer nur das, worum es gerade geht.
Verworfen: Passungsbalken, Kartenstapel, Sprechblasen, Ringe. Skizzen in `skizzen/tafel.png`: A „Tisch“ gegen B „Foto der Karte, drei Zeilen leuchten“. A gewählt, weil B dem Übersetzer Zeilenweise ähnelt, Zeilenpositionen braucht, die der Dienst nicht liefert, und die Hauptseite vom Zustand eines Kundenfotos abhinge.

## Zeichen (je eine Bedeutung, im Bild erklärt)
- **Teller** = eine Mahlzeit. Hauptseite: Größe = Hunger, das Wort steht darauf. Restaurants: ein Teller je Besuch (Satz steht oben). Bilanz: Haken = passte zum Ziel.
- **Messer und Gabel** = gewählt, nur auf der Hauptseite (dazu Vorlesetext „ausgewählt“).
- **Weiße Karte** = von der App für dich geschrieben. **Fotografierte Karte** = das Original.
- **Punktlinie** = Zeile wie auf einer Speisekarte.

## Satz und große Stelle
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 | Aus der Karte wird dein Satz. | Karte mit weißem Kärtchen |
| 02, 08 | Teller wählen, Karte fotografieren. | drei Teller |
| 03 | Nimm den Wolfsbarsch. | Gerichtname |
| 04 | iPhone hinlegen, beide können lesen. | Satz, der Bedienung zugedreht |
| 05 | Wo du warst und was du hattest. | Tisch des letzten Restaurants |
| 06 | Unbegrenzt Karten, 29,99 € im Jahr. | Beispielsatz |
| 07, 07b | wie 02, größte Schrift | der gewählte Teller |
| 09 | Danach wird ausgesucht. | Kärtchen mit deinen Angaben |
| 10 | 4 von 5 passten. | fünf Teller |

## Farbe
Vorschlag Akzent **Zitrone #FFDC14** (nicht im STILREGISTER; bisher Weinrot #9B1D4C). Nur im Tischtuch, nie als Schrift. Faden #FFF1A6, Grund #FFFFFF. Dunkel: Kreuzung #A88E0C, Faden #3F3816, Grund #1A1A20, Teller #2B2C33. Schrift und Knöpfe #14151A, Nebentext #626875, Linie #E6E8EC, dunkel #F4F5F7 / #A3A8B4 / #2A2B32 auf #0B0B0F.
Nächster Nachbar ist VentoMap #FFC700 (wärmer, Jagdkarte). Rot, Blau und Orange wurden als Tuch gezeichnet: Rot wirkt nach Pizzeria und schwer, Blau und Orange sind vergeben.

## Bewegung
Hunger: Messer und Gabel gleiten in 0,35 s zum neuen Teller. Ergebnis: Foto liegt zuerst allein auf dem Tuch, dann schiebt sich die weiße Karte von unten darüber (0,5 s). Bestellen: die Karte klappt einmal am Falz auf. „Drehen“ dreht den oberen Teil um 180°. Bei „Bewegung reduzieren“ nur einblenden.

## Fotos, die gebraucht werden
`menu-1.jpg` ist künstlich erzeugt und sieht so aus (graubeige Ränder). Gebraucht: ein echtes Foto einer gedruckten, eigenen Speisekarte „Trattoria da Lucia“ mit genau diesen 12 Zeilen, flach auf hellem Tisch, Tageslicht von links, senkrecht von oben, mindestens 2000 px hoch.

## Was sich ändert und was wegfällt
- „Das nehme ich“ und „Am Tisch zeigen“ werden EIN Knopf: „Wolfsbarsch bestellen“ merkt die Wahl und öffnet die Bestellkarte. Wer nur merken will, schließt sie wieder.
- Schwebender Kameraknopf entfällt auf „Am Tisch“; auf den anderen Seiten bleibt der Weg über den Reiter oder den Knopf im leeren Zustand.
- Tipp des Tages, Pillen, Passungsbalken und Kacheln entfallen. Sicherheit mit Grund, Bestelltipps, Kalorienspanne, „steht nicht auf der Karte“ und Hinweistext bleiben, sie liegen im aufgeklappten Gericht bzw. unter „Alle 12 Gerichte“.
- Tippen auf eine Zeile klappt sie auf; Titel und Knopf wechseln mit.

## Nicht gezeichnet, so lösen
Offene Entscheidung: statt „Zuletzt bei …“ steht „Noch offen: Trattoria da Lucia“. Ohne Abo: dritte Zeile „Noch 2 Speisekarten gratis“. Leere Restaurants: gedeckter Tisch mit leerem Teller, Satz, Kameraknopf. Leere Bilanz: fünf leere Teller, „Nach dem ersten Essen siehst du hier, was passte“. Keine Speisekarte erkannt: Foto auf dem Tuch, Grund, „Neues Foto“. Sehr langer Satz: 35 bis 24 pt, danach rollt die obere Hälfte. Gleiche Sprache wie das iPhone: Übersetzung entfällt, unten stehen die Bestelltipps.

## Vor dem Bau im Code gefunden
1. **Sperrfehler 3 im Bestand:** `PlacesView.swift`, `VisitDetailView`, öffnet `WaiterCardView` ohne `allergyQuestion` und `allergies`. Aus dem Verlauf fehlt damit die Allergie-Nachfrage. Zuerst beheben.
2. `DemoMenu.json`: „Una minestrone“ muss „Un minestrone“ heißen; „Gemüse statt Bratkartoffeln“ passt nicht zur Karte, dort steht schon Gemüse. Neuer Satz siehe daten.md.
3. `RootView.swift`: Beispielbesuche zeigen überall die Gerichte der Trattoria. Eigene Gerichte je Restaurant nach daten.md.
