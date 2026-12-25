# CookTab: Meisterentwurf „Die Menge ist das Bild“

**Bildsprache:** Jedes Rezept ist ein farbiges Bild aus seinen eigenen Mengen, alles von oben gesehen und aufgeschnitten. Stücke stehen in echter Zahl (2 Zitronen = 2 Scheiben), Loses liegt als ein Zeichen je Gramm da (320 g Reis = 320 Körner, nachgezählt), Flüssiges ist eine Scheibe. Die Größe wächst gedämpft mit der Menge, sie ist kein genauer Maßstab: so auch nie behaupten.
Der Grund kommt von der Zutat, die dem Gericht den Namen gibt. Bild = nur da, wo heute Foto oder Zeichnung stehen; die Seite selbst bleibt weiß. Leitidee „Aufgeschnitten“ bleibt.

## Satz je Seite
01 Aus einem Link wird ein Rezept. · 02 Heute Abend gibt es Zitronen-Risotto. · 03 Jetzt 1 Liter Brühe, 18 Minuten rühren. · 04 Aus den Zutaten ist das Gericht geworden. · 05 Jedes Rezept hat sein eigenes Bild. · 06 Fünf Rezepte sind da, mit Plus jedes weitere. · 07 wie 02. · 08 Noch 2 rote Paprika. · 09 Das gehört hinein. (08 und 09 sind Zugaben.)

## Erzeugung (arbeit/kunst.js, direkt nach Swift `Canvas` übertragbar)
- Feld 400 × 350, fest je Rezept: Zufall mit fester Saat aus der Rezept-Kennung (kein `Hasher`). Einmal rechnen, Lage merken, überall dasselbe Bild (`plan`).
- Stoff je `ZutatForm`: Form, Farben, Grund (`STOFF`). Neun Grundformen reichen: zitrus, zwiebel, tomate, paprika, zucchini, apfel, ei, zehe, block; dazu fluss und loses (korn, staub, wuerfel, span, stange, blatt, kugel).
- Gewicht hoch 0,33 (Flüssiges 0,36), Namensgeber × 1,55, Summe der Flächen 60 % (ohne Loses 68 %), höchstens 144 Radius. 60 Anordnungen zu je 150 Versuchen, die mit den wenigsten Überdeckungen gewinnt. Stücke bleiben ganz im Bild, nur Flüssiges darf angeschnitten sein.
- Loses: ein Zeichen je Gramm, 3 bis 600; Oliven je 5 g, Kapern je 2 g. Fällt zuletzt, nie auf Stücke.
- Rand jeder Form leicht unregelmäßig (1,8 %), Spalten und Ringe ungleich breit, Saftfasern: So wirkt es geschnitten statt gestanzt.
- „Gericht“ (04): dieselben Stücke und Körner in einer Scheibe. Mindestens 400 ml Flüssiges gibt die Farbe, sonst dunkle Pfanne #20242C; weiteres Flüssiges geht auf.
- Unbekannte Zutat: Rückfall je Gang wie `Zutaten.fallback`: Obst & Gemüse = zucchini, Fleisch = block rot, Kühlregal = fluss weiß, Vorrat = korn, Gewürze = staub, Sonstiges = block kühlgrau. Grund dafür #A9C6F2. Noch zu übersetzen: die übrigen Werte von `ZutatForm` auf diese Grundformen (nur Farbtabelle).
- Geprüft auch an: nur Reis, 12 Eier, Suppe mit 12 Zutaten, Brot (arbeit/probe2.html).

## Farben und Maße
Seite #FFFFFF, Schrift #111318, Nebentext #5F6672, Linie #ECEDF0, Zweitknopf #EEF0F3. Safran #F59614 nur heute und Timer.
Gründe: Zitrone #FFCF2E, Feta #8FBCF7, Tomate #F0432E, Apfel #A6D94B, Olive #8C82E0, Paprika #FFB7C5, Zwiebel #FFC4D3, Getreide/Zucker #A9C6F2. Kein Beige.
Bild randlos bis oben: Start 399, Kochen 398, Fertig 484, Laden 430, Rezept 300, größte Schrift 284; Komposition beginnt 58 unter der Oberkante. Text im Bild nur auf weißen Schildern (Radius 18/22). Kopfknöpfe weiß 44 rund. Rand 20, Knopf 56, „Weiter“ und „Im Wagen“ 72. Kochbuch-Fries: drei Bilder ohne Lücke, 124 hoch, Radius 20.
Dunkel: Bilder unverändert, Seite #0B0B0F, Schilder und Kopfknöpfe bleiben weiß mit dunkler Schrift.

## Bewegung
Kochen: Was dazukommt, füllt seinen Umriss (0,35 s), Loses rieselt in 0,5 s. „Fertig gekocht“: alle Teile rücken in die Scheibe (Feder 0,6 s). Portionen ändern: neue Stücke wachsen am freien Platz, vorhandene bleiben liegen, Körner kommen dazu. „Bewegung reduzieren“: nur überblenden.

## Änderungen im Code
- `Logic/Stillleben.swift`, `Logic/Auslage.swift` (place, teile, tellerPlaetze), `Logic/ZutatFormen.swift`, Zeichnungen in `Views/ZutatView.swift` → neue Rechnung und neue Zeichner. Stichworttabelle, `inTitle`, `firstStep`, `grams` bleiben. Eigenes Foto ersetzt das Bild weiterhin.
- `HomeView`: Bild randlos, „Rezept ansehen“ wird zum Pfeil am Titel (ganzer Titel tippbar), Kopfknöpfe aufs Bild, Woche unter den Knopf. Fehlen Zutaten, steht „Es fehlen noch …“ weiter anstelle der Meta-Zeile.
- `CookModeView`: Bild statt Punktreihe und statt Zutatenzeile. Umriss = kommt noch, gefüllt = ist drin. Bis drei Zutaten des Schritts bekommen ein Schild, ab vier die bisherigen Zeilen unter dem Text. VoiceOver sagt weiter „5 von 7 Zutaten verwendet“. Fehlende Uhr: Knopf „Timer starten“ an derselben Stelle.
- `CookModeView.finishPage`: Gericht statt `FertigTeller`; Notiz klappt auf Tipp auf.
- `CookbooksView`: Fries; „Alle 5 Rezepte ›“ in die Kopfzeile. `PlusView`: Fries statt Zeichen, Monatswert unter dem Jahrespreis.
- `ShoppingView.storeItem`: Stücke versetzt auf Farbgrund (1: Radius 150, 2: 114, 3 bis 6: Raster, darüber eines); „Später“ neben „Im Wagen“. Reihenfolge der Zutaten unverändert.
- Einstieg 01: Begrüßung gehört dem Fragebogen des Kerns; der Kern kennt `.showcase(imageName:…)` (OnboardingFlow.swift:280, nicht näher geprüft), sonst als eigene Seite vor den Fragen. Keine Kernänderung.
- Größte Schrift: Knopftext 50 statt 53, sonst passt „Jetzt kochen“ nicht in eine Zeile.
- Neue Texte (8 Sprachen): Aus einem Link wird Ihr Rezept · Planen Sie damit die Woche … · Heute Abend · %@ für %d, fertig gekocht. · und jedes weitere · Alle %d Rezepte · noch %d Zutaten · Wiederherstellen.

## Behauptungen am Code geprüft
5 Importe je Woche gratis: `ImportAllowance.freePerWeek`, `Models.swift`. Preise und 7 Tage: `Recipe.swift` (`SubscriptionConfig`). Plus-Leistungen: `PlusView.benefits`, `plus.b.*`. Link lesen, zusammenzählen: `Importer.swift`, `ShoppingBuilder`. Timer, +1 Min: `CookTimers`. Notiz und Foto am Ende: `finishPage`. Die Erinnerung vor Testende ist nicht gezeichnet; `PlusView.reminder` bleibt, wo Mitteilungen erlaubt sind (Text duzt noch, auf „Sie“ bringen).

## Daten
Eine Quelle (arbeit/daten.js): Heute Fr 15.01.2027, erste Abbuchung 22.01.2027. Einkauf wird aus dem Plan gerechnet: 23 Posten, 8 offen; Paprika 2 von 4, Zwiebeln 1 von 3. 12:58 von 18:00 = Ring 72 %.

## Befunde aus geraet4.md
1 Startbild: Komposition mit einer Ordnung, gleiche Ansicht für alles. 2 Farbe aus dem Gericht: Grund, auch beim Kochen. 3 Stückzahl als Bild: überall. Splitter zwischen Topf, Käse, Butter und schwarze Trennkonturen: entfallen mit der neuen Zeichnung. 14 „4 Portionen“ eigene Zeile, Bild randlos. 16 Kleingedrucktes 13, Tarif 17; in größter Schrift Tarif nie kleiner als Kleingedrucktes setzen. 11 Monatswert steht. 02 (Plan) „12 Port.“: Minuten bei „Gekocht“ weglassen. 12: „Unbekannt, ohne Größe übernehmen“ als Knopf mit Rand wie „250 g“; Dosentomaten bekommen `dose` als Tomatenscheibe im runden Metallrand. Ordnen und Teilen im Einkauf wieder als sichtbare Knöpfe neben „+ Eintrag“.
