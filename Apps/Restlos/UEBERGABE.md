# Restlos: Übergabe

## Bis fertig fehlt nur noch (Inhaber/Steuerung/Kern)
Stand Lauf 13 (Funktion). App-seitig ist nichts Bekanntes offen; offen ist nur, was die App nicht selbst erledigen kann.
- **Steuerung:** Mac-Bau, Tests (jetzt 194 + 10 neue `testLauf13…`) und Bildschirmfotos in der CI anstoßen und prüfen
  (Lauf 12 und 13 ohne CI-Lauf, `[skip ci]`). Erster Bau mit `VersionedSchema`/`SchemaMigrationPlan` (Lauf 13): rot
  wird er am ehesten in `testLauf13SchemaVersionOne` oder an den Signaturen in `Models.swift`. Am Bild nachsehen:
  Start/Gerettet/Rezept ohne Inhalt unter Knopf und Leiste (M1/M3/M5), Zahlen auf „Gerettet“ (M2), neue Zeichnung leerer
  Kühlschrank (M6), Datenschutz-Satz Seite 1 in einer Zeile (M10; falls er bei 40 Zeichen doch umbricht, nur noch kürzen).
- **Steuerung (Proxy, P3):** den veröffentlichten Proxy mit `allergens` und `animal_products` je Rezept ausliefern; bis
  dahin stehen die Hinweise „Allergie-Prüfung eingeschränkt“ und neu „Ernährungs-Prüfung eingeschränkt“ bei jeder
  Auswertung. Dazu die neuen Wörter aus X1/AA1–AA3 in die Allergen-Hinweise des Prompts übernehmen.
- **Inhaber:** Preis (P7) festlegen; Eintrag „ruht“ in `docs/PORTFOLIO.md` klären; Ja zum Einreichen (Freigaberegel der
  Messlatte 3.1 Nr. 11).
- **Kern (nur notiert, App ändert den Kern nicht):** K5 Fragebogen (weiß/SF/Strich-Symbole, 3 Kacheln im 2er-Raster),
  K6/K7 Bezahlseite (weiß, generisches Symbol, kein Nutzenbild, „Günstiger“ ohne Zahl, Links gestapelt, größte Schrift),
  K12 Grund/Größe/graue Auswahl-Kapsel der Menüleiste (`TabShell`/iOS), Zustimmung „Nicht jetzt“ fast so stark wie der
  Hauptknopf. Aus Lauf 12 dazu M7 Bezahlseite bei größter Schrift, M8 Weiß/SF auf Kern-Bildschirmen (Fragebogen,
  Zustimmung, Bezahlseite), M9 Auswahl im 2er-Raster, M10 Kern-Teil Fortschrittsbalken des Fragebogens.
- **Bild nötig:** K12 (Menüleiste) am Bildschirmfoto der CI nachsehen.
- **Prüfer (Entscheidung):** „Kokos-Pudding“ ist jetzt wie „Kokospudding“ ein Treffer (AC2 verlangt Merkmal; AA6-Rest
  nannte es frei) und „panieren“ im Schritt zählt nicht mehr (AC4); beides zur sicheren bzw. vom Prüfer verlangten Seite,
  bei Bedarf umkehren.

## Lauf 23: Design (vereinfachen statt hinzufügen)

Grundlage: `lauf22-design.md` AF1–AF13 (AF14–AF17 Kern, nicht bearbeitet). Kern, FoodWords und SwiftData unverändert,
kein CI-Lauf. Ränder aus den Bildern von Lauf 22 nachgemessen (414 × 900 px ≈ 1 pt/px).
- **AF1** Start-Streifen nur „15 Min.“ (`TimelineRecipes.meta(minutes:)`); „Rettet 3“ nur auf Rezeptkarte/-seite.
- **AF2** unter jedem Tag „ca. <Datum>“ (auch Heute, vorher „geschätzt“); Tage je Sache nur bei verschiedenen Tagen in
  „Später“ (`TimelineDay.showsItemDays`); Eier „4 Stück“ statt „4 Stück · noch ca. 13 Tage“, leere Vorschau ohne Tage.
- **AF3** In 2 Tagen hell #6E5B00 (5,9:1 Grund, 6,6:1 Karte, 5,8:1 Streifen; vorher #766800 4,9:1).
- **AF4/AF5** Rezeptseite: Kachel nur „Heute“ (farbig), Fußnote „Tage geschätzt.“; Kacheln je Reihe gleich hoch (Reihen
  statt `LazyVGrid`, `RecipeTiles.rows`); Titel volle Breite, Bildkachel 88 statt 128, „15 Min. · 2 Portionen“ eine Zeile
  (Portionen-Symbol entfernt). Nachrechnung neu aus Bild L22 (Schritt 3 lag dort schon unter der Dock-Linie).
- **AF6/AF7** Ring „Ziel 30“; Kleingedrucktes unten entfernt (Gesamtzahl, Wert), Weggeworfenes in der Ring-Karte
  (`ProgressNotes`).
- **AF8** Profil-Symbol auch rechts in der Datumszeile des Starts (`ProfileButton`, gleiche Stelle wie Gerettet).
- **AF9/AF10** Ergebnis: kleine Leiste (Leerband ≈ 52 pt weg), Namensschilder einzeilig 12 pt, Überschrift „So sortiert
  sich dein Vorrat“ und Fußzeile entfernt, „antippen zum Ändern“ in der Zeile mit der Zahl; alle vier Tage über dem Knopf.
- **AF11** Rezeptkarte: „Fehlt: Basilikum“ + „Auf der Liste: Nudeln“ (`ShoppingMatch`); **AF12** „Keine Einschränkung“;
  **AF13** Kapsel-Bildchen 20 pt im runden 28-pt-Feld, Foto-Knopf 12 pt über der Menüleiste.
- Bild nötig: Ergebnis (Leerband weg? Eier sichtbar?), Rezeptseite (Schritt 3 über der Linie, Kacheln gleich hoch),
  Start (Profil-Symbol und Kamera), Gerettet.

## Lauf 22: Design (vereinfachen statt hinzufügen)

Grundlage: `lauf21-design.md` AD1–AD13, AD15 (AD14, AD16–AD18 Kern, nicht bearbeitet). Kern, FoodWords und SwiftData
unverändert, kein CI-Lauf.
- **AD1** „Rettet n“ aus einer Funktion (`Pantry.rescueCount(recipe, pantry:)`, `Pantry.rescuedUses`): Start-Streifen,
  Rezeptliste, Rezeptseite, Sortierung. Reispfanne überall „Rettet 3“ (Streifen vorher „Rettet 2“ = nur Sachen des Tages).
- **AD2–AD4** Gerettet: Zeile „Noch 26 bis zu deinem Monatsziel“ entfernt; „Nächstes Abzeichen: Wochenziel“ ohne zweites
  „2 von 3“ (`MedalNote.listSub`); Kalender nur noch laufende Woche (`RescueGoal.weekRow`, 88 statt ≈ 298 pt).
- **AD5–AD7** Einkauf: „Schon im Kühlschrank“ nur Zutaten von Rezepten mit Fehlendem, eine Zeile Namen (`UnbrokenText`),
  entfernt: Bildfelder, Tage, Zweispalten-Raster (`haveCell`, `ShoppingLayout.rows/haveColumns/haveSpacing`). Alle Zeilen
  Kachel + `ShoppingRowText` + ein Aktionssymbol; sichtbares × je Zeile entfernt (Löschen: langes Drücken, VoiceOver).
- **AD8/AD9** Morgen #A35000/#FF9F45, In 2 Tagen eigene Stufe `TimelineKind.inTwo` #766800/#E8D45A (Fläche
  #F6F1D6/#2F2C17); Später dunkel #C4CDDA (11,7:1). Kontraste und Farbton-Abstand im Test gerechnet.
- **AD10** „Rettet n“ ohne Symbol; **AD11** „ca. 340–520 kcal pro Portion“ (8 Sprachen); **AD12** eigenes Foto füllt die
  Ergebnis-Fläche (Vorschaubild 44 pt entfernt), ohne Foto Zeichnung mit „Symbolbild“; **AD13** leerer Start: „Etwas
  hinzufügen“ als Kapsel in „Schnell eintragen“ (eigene Zeile entfernt); **AD15** `q.welcome.b3` zwei ganze Sätze.
- Bild nötig: Einkauf (Zeilen mit Kachel), Gerettet (Wochenreihe, Kleingedrucktes jetzt über der Leiste), Farben Morgen/
  In 2 Tagen hell und dunkel, Willkommens-Satz (zwei Zeilen?).

## Lauf 20: Richtung Zeitleiste

Grundlage: Blindwahl 3 (Sieger Z = Entwurf E „Zeitleiste“, 41/50), Bau-Hinweise 1–5 und die drei Schwächen von Z,
Befunde Lauf 19. Kern unverändert, Erkennung (FoodWords) und Datenmodell (SwiftData) unverändert, kein CI-Lauf.

### Geändert
- **Aussehen überall (Theme-Werte in `Views/Kitchen.swift`):** kühles Grau-Blau #EEF1F5 statt Creme, dunkel Nachtblau
  #0B1220; Karte #FFFFFF / #172133, Tinte #142033 / #EEF2F8, Text 2/3, Tagesfarben Heute Rot #B8361E / #FF7C5E, bald
  Braun #9A5800 / #F2B24E, später Grau; „fehlt“ wieder Blau #2A5583 (Braun heißt jetzt „bald“). Serifen entfallen,
  Titel und Tagnamen gerundet (`Kitchen.titleLarge`, `dayName`). Karten Radius 18 mit zwei leichten Schatten, Knopf 54 pt.
  Vorrat-Bearbeiten, Einkauf, leerer Start und Kern-Seiten (über `AppRecipe.theme`) übernehmen das ohne Umbau.
- **Start (neu `Views/Timeline.swift`, `PantryTimeline`):** „Was wann weg muss“ ohne Zahl, Kamera rund 46 pt oben rechts
  (kein Knopf unten, kein „gerettet“-Zähler, keine „Gemerkt“-Zeile, keine Wochenleiste). Zeitleiste als `LazyVStack`, ein
  Abschnitt je Tag (Heute, Morgen, in 2 Tagen, Später), feste Tagesspalte 82 pt, Linie und Punkt als `overlay`; ab
  Accessibility-Größen steht der Tag über der Karte (Hinweis 1). Jede Tageszeile trägt die Schätzung: „geschätzt“,
  „ca. Mi 30.“, „ca. Do 31. / in 2 Tagen“, „ca. 11. Jan.“ (Hinweis 2, Schwäche 2). Rezept-Streifen nur, wenn das Rezept
  mindestens zwei Sachen dieses Tages verbraucht, Text „15 Min. · verbraucht …“ aus den Daten (`TimelineRecipes`; Hinweis 3,
  Schwäche 1: das Zucchini-Omelett hängt nicht mehr unter „Morgen“). Tippen auf eine Sache öffnet ein Menü: Tag ändern
  (Heute/Morgen/In 2 Tagen/Später = 1 Woche), verbraucht, bearbeiten, weggeworfen; dieselben Aktionen für VoiceOver;
  kein Ziehen (Hinweis 4). Profil jetzt oben rechts auf „Gerettet“.
- **Ergebnis nach Foto:** oben × / „Ergebnis“ / „Neu“ mit Kamera; Regal-Zeichnung, „So sortiert sich dein Vorrat“,
  „✦ KI-Schätzung“ und „6 Zutaten erkannt · bitte prüfen“, dann die Funde auf derselben Zeitleiste (`IngredientTimeline`,
  Tippen: Tag ändern oder „Nicht da“). Feste Leiste ohne Verlauf mit „In den Vorrat übernehmen“, danach „<Rezept> kochen“.
  Rezeptkarten, Prüfliste, Tipp und Erinnerung bleiben darunter.
- **Rezept:** Gericht als weiße Kachel 128 pt neben Titel, Zeit, Portionen, kcal (statt großem Bild); „ZUTATEN · ALLES
  DA“ als Kacheln zu zweit mit Tag in Tagesfarbe („heute · 1 Schale“, `RecipeTiles`); „ABLAUF“ als Minuten-Leiste
  („0 Min., 4 Min., 6 Min.“ aus den Zeiten im Schritt, ohne Zeiten Nummern, `RecipeMinutes`). Feste Leiste „Jetzt kochen“.
- **Gerettet:** Ring „23 von 30“ mit „… Lebensmittel rechtzeitig verbraucht“, Wert und Rest zum Monatsziel; Monatskalender
  als `LazyVGrid` (7 Spalten, Kreise 44 pt, Zahl im grünen Kreis = an dem Tag gerettet, heute umrandet) mit Legende;
  Liste Serie + nächstes Abzeichen; „Alle Abzeichen (2 von 7)“ klappt die Medaillen auf (Hinweis 5).
- **Eigenes Zeichen „gerettet“:** `leaf.arrow.triangle.circlepath` (Blatt im Kreislauf, SF Symbols 2) statt
  Kalender-Haken des Entwurfs (Schwäche 3) und statt Recycling-Pfeilen; Reiter, Rezeptkarten, „Rettet …“.
- **Texte:** 32 neue Schlüssel (`timeline.*`, `recipe.flow`, `progress.ring.*`, `progress.calendar.*`,
  `progress.badges.nextTitle/all`) in 8 Sprachen; `check_strings.py` OK.
- **Tests:** 7 neue `testLauf20Zeitleiste…` (Tage und feste Spalte, Schätzung je Zeile in 8 Sprachen, Rezept nur bei ≥ 2
  Sachen, Menü statt Ziehen, Zeichen und Monatskalender, Minuten-Leiste, Kontraste ≥ 4,5:1 hell/dunkel im Test
  gerechnet). Alte Aussehens-Tests fachlich angepasst bzw. auf die neue Entsprechung umgeschrieben (Kommentar „Lauf 20
  Zeitleiste“), Logik-Tests unverändert.

### Offen
- Mac-Bau, Tests und Bildschirmfotos (kein CI-Lauf). Kompilier-Risiken am ehesten in `Timeline.swift` (Generika
  `TimelineRow`/`TimelineDay`, `Menu` mit `.menuStyle(.button)`), `ProgressScreen` (Kalender) und `RecipeDetailView`.
- Zeichnungen (`warm_art.py`: Regal, Lebensmittel, Gerichte) sind noch warm/cremig gezeichnet; im kühlen Grund prüfen.
- Ältere Konstanten (`FridgeView`, `HomeLayout`, `RecipeFold`, Wochen-Funktionen in `RescueGoal`) stehen noch, werden
  vom Start nicht mehr genutzt; Aufräumen in einem späteren Lauf.

## Prüfrunde 28.12., Lauf 14 Design

Grundlage: Design-Nachprüfung Lauf 13 (Bilder 5d3517ac3 aus 09ea5b2ec, Noten 8 · 8 · 7,5 · 8,5 · 6,5), Kern-Befund,
N1–N4, N6, N7, N12, Dunkel. Kern unverändert, kein CI-Lauf angestoßen, an der Erkennung (FoodWords/Pantry) nichts geändert.

### Geändert
- **Kern-Befund, N1, N3, N4** Statt harter Kante überall derselbe sanfte Verlauf: `KitchenBottomFade` 44 pt (vorher 40 mit
  steiler 12-pt-Kante auf 92 %), Deckkraft 0 · 0,2 · 0,5 · 0,8 · 1 (`opacities`, Sprung je Viertel höchstens 0,3,
  `maxStep`). Gilt über dem Knopf (Start, Rezept, Ergebnis) und über der Leiste: `KitchenBarEdge.height` 44 statt 16
  (Gerettet, Rezepte, Einkauf). Weil der Bereich per `safeAreaInset` so hoch ist wie der Verlauf, steht ganz unten beim
  Scrollen der letzte Inhalt vollständig darüber. `Kitchen.barClearance` als Gesamtmaß 124 (64 + 44 + 16).
- **N2** Gerettet: Abzeichen vor dem Wochenblock (Medaillen und Namen in Ruhelage ganz über der Leiste), Woche danach.
- **N6** Fächer: Sortierung nach Tag, dann Name, dann Datum (`FridgeShelf.comesFirst`); vorher nach Uhrzeit, die beim
  Anlegen der Beispieldaten zufällig war (Feta/Cherrytomaten hell und dunkel vertauscht).
- **N7** Start-Überschrift eine Zeile: `HomeHeadline.options` liefert kurz mit höchstens zwei Namen („Heute: Reis,
  Spinat“, sonst „+1“) und als Ausweich die Zahl („Heute weg: 2 Sachen“, 7 neue Schlüssel `home.headline.*`, 8 Sprachen
  höchstens 22 Zeichen). `KitchenHeader.oneLine(short:)` wählt per `ViewThatFits`; erst bei sehr großer Schrift bricht
  die Zahl um (nie abgeschnitten); VoiceOver liest die Fassung mit Namen. Knopf „Daraus etwas kochen“ mit Pfanne
  (`frying.pan`), leerer Kühlschrank behält die Kamera. `Pantry.homeTitle` unverändert (Tests der Bedeutung).
- **N12** Bearbeiten: − / + nur bei zählbarer Menge (`AmountStep.canStep`; „1 Schale“ zeigt keine Tasten mehr), aktive
  Taste in Textfarbe auf Kapselfläche, gesperrte als feiner Ring in Platzhalter-Grau (statt 40 % Deckkraft). Datum:
  links „Verbrauchen bis“, rechts „Heute“ mit kleinem Datum ohne Jahr (`UseByLabel.shortDate`), Tippen klappt den
  Kalender (`.graphical`) darunter auf (neuer Schlüssel `pantry.edit.date.hint`). Blatt 426 statt 410 pt (unten rund
  33 statt 17 pt Luft).
- **Dunkel** Nebentext #CFC3B2 statt #C2B5A3 (`Kitchen.darkSecondaryHex`): 9,5:1 auf der Karte, 8,2:1 auf der Bildfläche.

### Tests
- Neu: `testLauf14DesignSoftFadeEverywhere`, `…BadgesBeforeWeek`, `…HeadlineOneLine`, `…SoonShelfStableOrder`,
  `…EditSheet`, `…DarkSecondaryBrighter`.
- Angepasst mit Kommentar: `testLauf12DesignBarEdgeOnScrollViews` (`KitchenBarEdge.height` 16 → = `fade`),
  `testLauf12DesignHomeDockAndEdge` (`edgeHeight`/`edgeOpacity` entfallen → `maxStep` ≤ 0,3).

### Offen
- **Bild nötig:** Verlauf in Ruhelage (3-start, 5-fortschritt, 4-rezept, 9-ergebnis), einzeilige Überschrift (DE: mit
  Beispieldaten passt „Heute: Reis vom Vortag, Spinat“ nicht → „Heute weg: 2 Sachen“), aufgeklappter Kalender im Blatt
  (Blatt bleibt 426 pt hoch, Formular scrollt) an den nächsten Bildern prüfen.
- N5, N8–N11 betreffen den Kern (nicht geändert).

## Prüfrunde 28.12., Lauf 13

Grundlage: Nachprüfung Lauf 11/12 Funktion (AC1–AC6, AA4-/AA6-Rest, M12-Rest, Fleischwörter), Stand 1e94299ed (CI grün,
194 Tests). Kern unverändert, kein CI-Lauf angestoßen. Nachbau `py32/port.py` (aus py30, Regeln wie unten nachgezogen):
alle Proben py19…py32 alt/neu verglichen (3998 Proben, 77 Unterschiede, alle beabsichtigt wie unten), alle
Literal-Kombinationen aus RestlosTests alt/neu (1,2 Mio. Aufrufe; Unterschiede nur in den neuen `testLauf13…`, in
Schritt-Kombinationen von Lauf 11 AA4 und bei „ossobuco“ deutsch in Lauf 6 Q6, keine bestehende Zusicherung außer den drei
mit Kommentar geänderten), Lauf-11-Listen 259/259, Lauf-13-Listen 234/234, Vorrats-Abgleich 262/262 gleich.

### Geändert
- **AC1 (stille Entwarnung):** `RecipeSafety.warnings` ordnet Allergie-Treffer, Ernährungs-Konflikt, „eingeschränkt“; sind
  Allergie- und Ernährungs-Prüfung beide eingeschränkt, steht das in einem Satz (`result.checks.unreported`/`.limited`,
  8 Sprachen). Karte (`RecipeDetailView`) und Start-Empfehlung (`HomeRecommendation.note`) nehmen `RecipeSafety.note`.
- **AC2:** neues Suchwort `milchreis` (streng): „Dinkelmilchreis“, „Mandel-Milchreis“, „Kokos-Milchreis“ sind Treffer;
  frei nur mit Pflanzenmilch im Wort („Kokosmilchreis“, „Mandelmilch-Milchreis“), „mit Kokosmilch“ oder Merkmal.
  „Mandelpudding“, „Kokospudding“ aus den Beiwörtern von `pudding` genommen (Test Lauf 11 AA6 mit Kommentar angepasst).
- **Fleischwörter:** Nürnberger, Thüringer, Knacker, Debrecziner/Debreziner, Schaschlik, Saltimbocca, Ossobuco/Osso buco,
  Köttbullar, Falscher Hase, Zunge, Niere (nur Wortanfang: „garnieren“, „marinieren“, „panieren“ enden auf „nieren“),
  Talg, Schäufele/Schäuferla, Presskopf. Fehlfreunde: Nürnberger Lebkuchen, Thüringer Klöße/Blechkuchen, Katzenzunge,
  Nierenbohne, Nussknacker, Knackerbse, Gemüse-/Obst-/Frucht-/Halloumi-/Käse-/Paneer-Schaschlik, Schaschlikspieß/-soße.
- **AC5:** „gehackte“ vor einem Lebensmittel ist kein Hack: `nounStops` um 50 Wörter erweitert, dazu jedes Suchwort einer
  Gruppe (`isPlainFoodWord`, ohne Akzent-Suchwörter: „brät“ steckt in „anbraten“). „Gehacktes und Zwiebeln“ bleibt Fleisch.
- **AC3:** `tatar` in `ingredientOnly`; Beiwörter für `tatar` (Gemüse davor, im Wort, „von der/vom/von/aus <Gemüse>“).
  `keyMarkers` können jetzt Wendungen direkt nach dem Suchwort sein. „Tatar mit Tomaten“, „Tatar vom Rind“ bleiben Treffer.
- **AC4:** `panier`, `panade` in `ingredientOnly` (Test Lauf 11 AA4 „coated“ mit Kommentar angepasst: Panade jetzt in den
  Zutaten).
- **AC6:** Zucker-/Schoko-/Schokoladen-/Regenbogenstreusel (ganze Wörter; „Schokostreuselkuchen“ bleibt), „bunte
  Streusel“, Tortenschmuck/-deko, Berliner Currywurst/Weiße/Art ohne Gluten; Reispapier-Frühlingsrollen („aus/in
  Reispapier“) frei. Kebabgewürz, Zucchini-/Kohlrabi-Geschnetzeltes, Gemüseaufschnitt, Wiener Grießnockerl, Wiener Luft
  ohne Fleisch; Wiener Zwiebelrostbraten bleibt Fleisch.
- **AA4-/AA6-Rest:** Beiwörter mit Bindestrich („puten-schnitzel“, „soja-pudding“, „mandelmilch-pudding“ …) und „natur“
  für Schnitzel; ein so harmloses ganzes Wort deckt seine Bindestrich-Teile (`Hit.byKeyMarker`). „Pudding mit/aus
  Hafermilch“ (und andere Pflanzenmilch) frei. Der Bindestrich wird bewusst nicht weggelassen („Mandel-Milchreis“ ≠
  „Mandelmilchreis“).
- **M12-Rest:** `AmountStep`: keine Spanne („2-3“, „2–3“); zwischen 1 und mehr nur ohne Wort oder mit Einheit, die gleich
  bleibt (`sameInPlural`: g, kg, ml, l, Stück, Bund, EL, TL …). „1 Schale“ + → kein Knopf (Test Lauf 12 mit Kommentar).
- **SwiftData:** `RestlosSchemaV1` (Fassung 1.0.0, Modelle unverändert) und `RestlosMigrationPlan` (noch ohne Stufe);
  `RestlosStore.makeContainer()` öffnet mit Plan, sonst wie bisher ohne Plan, sonst leer im Arbeitsspeicher (Datei bleibt).

### Bewusst so
- „Kokos-Pudding“ ist ein Treffer (wie „Kokospudding“, AC2), obwohl AA6-Rest es frei nannte.
- „Gehackte frische Kräuter“ (Beiwort dazwischen) bleibt wie vorher Fleisch; nur das direkt folgende Wort zählt.
- „Wiener Grießnockerlsuppe“ bleibt Fleisch (Rindsuppe).

### Kompilier-Risiken (kein Mac)
- `VersionedSchema`/`SchemaMigrationPlan` mit Modellen außerhalb des Schema-Typs; `Schema(versionedSchema:)`,
  `ModelContainer(for:migrationPlan:configurations:)`, `Schema.Version(1, 0, 0)` als `Equatable` im Test.
- `testLauf13SchemaVersionOne`: Speicher ohne Fassung angelegt, mit Plan geöffnet (zur Laufzeit; schlägt das fehl, öffnet
  die App ihn über den zweiten Weg ohne Plan).
- `RestlosApp`: `private let container` mit Startwert neben eigenem `init()`.
- `Hit` hat ein neues Feld mit Standardwert (`byKeyMarker`), weiter mit dem gleichen Initialisierer gebaut.

## Prüfrunde 28.12., Lauf 12 Design

Grundlage: Design-Nachprüfung Lauf 11 (M1–M12), Bilder 9f735413c aus Stand 223c875f7 (CI grün, 185 Tests). Kern
unverändert, kein CI-Lauf angestoßen. An der Erkennung (FoodWords/Pantry) nichts geändert.

### Ursache M1/M3/M5 (warum die Abstands-Konstanten aus Lauf 8–11 nichts zeigten)
- Restlos nutzt nicht die Kern-Leiste `TabShell`, sondern die `TabView` von iOS (schwebende Leiste). Die Leiste rückt den
  Inhalt jedes ScrollViews schon selbst über die safeArea hoch; der Start- und der Rezept-Knopf tun dasselbe per
  `safeAreaInset`. `barClearance` (96), `homeBottomPadding` (80) und `buttonClearance` (80) kamen als Innenabstand
  **zusätzlich** dazu, und ein Innenabstand am Inhaltsende wirkt nur ganz unten beim Scrollen.
- Die Bildschirmfotos zeigen die Seiten ungescrollt. Ist eine Seite länger als der Bildschirm (Gerettet, Start mit
  Beispieldaten, Rezept), läuft der Inhalt dort zwangsläufig unter Knopf und Leiste weiter, egal wie groß der Abstand am
  Ende ist. Sichtbar wurde das als Text neben/unter der durchsichtigen Leiste (Gerettet) und im langen, gleichmäßigen
  40-pt-Verlauf über dem Knopf, der den Inhalt halb durchscheinen ließ („Geistertext“, Start und Rezept).

### Geändert
- **M1** Gerettet, Rezepte, Einkauf: neuer Streifen `KitchenBarEdge` (`.kitchenBarEdge()`, Kitchen.swift) per
  `safeAreaInset` direkt am ScrollView: 16 pt über der Leiste, Grund deckend bis unter die Leiste. Kein Inhalt scheint
  mehr unter oder neben der Leiste durch; das Scroll-Ende liegt Leiste + 16 + `Kitchen.endPadding` (16) über dem Rand.
  Der doppelte Innenabstand `barClearance` hängt nicht mehr am Inhalt (Konstante bleibt als Gesamtmaß: 64 + 16 + 16 = 96).
  Abzeichen: Name einzeilig (`MedalLayout.titleLines` 1, kleiner statt Umbruch), Medaille 100 pt, Abstand 10:
  bewusster Anschnitt bei 3½ Medaillen (393–402 pt).
- **M2** Zahlen auf „Gerettet“: Ursache in den Beispieldaten (Logik stimmt). Gekocht/verbraucht wurde 1–4 Tage zurück;
  am Montag (Wochenanfang, Datum der Bilder) lag nichts in „Diese Woche“ (0 Sachen, leere Kreise, „0 von 3“), Monat 4,
  Serie 2. Neu `DemoTimeline` (RootView.swift): Kochtage heute und gestern (nur wenn gestern in derselben Woche und im
  selben Monat liegt, sonst beide heute), je Kochtag 2 verbrauchte Vorräte. Damit immer: Monat = Woche = Summe der
  Tageskreise = „Insgesamt“ = Summe „2 gerettet“ auf den Karten = 4, heutiger Kreis gefüllt, Serie = Kochtage,
  „2 von 3“. Glas (`warm_art.py`, `art_glass`): kräftiger warmer Umriss 2,2 pt, Körper 35 statt 45 % Weiß, damit die
  grüne Füllung (4 von 30) darunter kräftiger wirkt.
- **M3** Start: Knopf flacher (`Kitchen.homeButtonHeight` 50 statt 56, leichterer Schatten,
  `KitchenPrimaryButtonStyle(compact:)`), Inhalt nur noch `endPadding`. `KitchenBottomFade` steil statt gleichmäßig:
  nach 12 pt (`edgeHeight`) schon 92 % deckend, dann voll; darunter ruhiger Creme-Grund bis zum Knopf (Dock).
- **M4** Rezeptkarten: Meta „15 Min. · verbraucht …“ bis zwei Zeilen (`metaLines` 2), Titel ohne reservierten Platz
  (`reservesTitleSpace` false): Höhe am Inhalt. Test `testLauf11K14…` dazu angepasst (metaLines 1 → 2, mit Kommentar).
- **M5** Rezept: Zeile „5 Schritte · 15 Min.“ über dem Knopf entfernt; Taste „Jetzt kochen · 5 Schritte“
  (`RecipeSteps.buttonTitle`); Inhaltsende nur `endPadding` (vorher `buttonClearance` doppelt); klare Kante wie M3.
- **M6** Neue Vektor-Zeichnung `scene_fridge_open` (240 × 120, hell/dunkel, `warm_art.py`): offener, leerer Kühlschrank
  mit Licht, drei Fächern, Gemüsefach, offener Tür mit Türfächern, Sucher-Ecken als Kamera-Hinweis; in
  `EmptyFridgeView` ganz sichtbar (`fit`) auf der warmen Bildfläche (Plan-Seite und leerer Start). Leerer Start:
  „Etwas hinzufügen“ direkt unter der Karte, darunter „So geht es weiter“ (neu `PlanHowCard`, auch auf der Plan-Seite).
- **M10 (App-Teil)** `q.welcome.b3` in 8 Sprachen ≤ 40 Zeichen, ehrlich: „Bleibt lokal · gesendet: Fotos + Angaben“.
- **M11** Ergebnis: × oben links wie im Kern (`ResultClose.placement` = `.topBarLeading`); Quelle „KI-Schätzung“
  (`result.source`, eine Zeile) statt Kern-Text „KI-Schätzung aus dem Foto“ mit Waise.
- **M12** „Hat Zeit“: Bild 30 pt (`LaterCapsule.pictureSize`) auf warmem Kreis 36 pt, konzentrisch in der Kapsel.
  Bearbeiten: Zeile „Menge“ mit Feld rechts und − / + (`AmountStep`: nur ganze Zahl vorn, nie unter 1, Brüche/Komma/Text
  ohne Zahl → Knopf aus).

### Nur notiert (Kern, App ändert den Kern nicht)
- M7 Bezahlseite bei größter Schrift, M8 Weiß/SF statt Creme/Serifen auf Kern-Bildschirmen, M9 Auswahl im 2er-Raster,
  M10 Fortschrittsbalken des Fragebogens (`OnboardingFlow`, `PaywallView`).

### Kompilier-Risiken (kein Mac)
- `KitchenPrimaryButtonStyle`: eigener `init(compact:)` (der erzeugte wäre wegen privater `@Environment` nicht sichtbar).
- `LinearGradient(stops:)` mit `CGFloat`-Orten (`edgeShare` als CGFloat).
- `ResultClose.placement` als berechnete `static var` (`ToolbarItemPlacement`, iOS 17).
- Tests lesen Quelltext über `#filePath` (wie GainPlate `Z2Gp0225…`); Regex über `range(of:options: .regularExpression)`.

## Prüfrunde 27.12., Lauf 11

Grundlage: Nachprüfung Lauf 10 Funktion (AA1–AA8, K14-Rest, X6-Rest), Stand c8d7447a7 (CI 52112547732, 174 Tests grün).
Kern unverändert, kein CI-Lauf angestoßen. Python-Nachbau `py28/port.py` (aus `py26/` des Prüfers, 262/262 gleich;
angepasst nur `toBuy` für AA7). Alt (c8d7447a7 + py26) gegen neu:
- alle Literale aus RestlosTests.swift × 8 Sprachen × 5 Allergien + 2 Ernährungen als Zutat, Schritt, Titel und
  Vorrats-Paar: 1 166 122 Aufrufe, 38 Unterschiede, alle gewollt (Bratwurst kein Gluten, Leberkäse kein Käse, „Beeren“
  kein Gluten mehr, Zabaione Ei, Gratin Laktose, Erdbeersahnetorte zusätzlich Gluten, bloßes „Paprika“ im Grundvorrat).
  Betroffene Test-Erwartungen: nur `testLauf10X1…` (Bratwurst/Gluten gestrichen) und `testLauf10X7…` („Paprika“/„Paprika“
  von gestrichen nach bleibt), beide mit Kommentar.
- Proben py19–py26 (cases, c9b, neg, alle Literale der Prüfskripte) + eigene: 2 555 Proben, 155 Unterschiede, alle
  gewollt (AA1–AA6). Kein Verlust eines echten Treffers.
- Neue Testlisten (`py28/l11.py`, dieselben Werte wie testLauf11…): 263 Prüfungen, 0 falsch. Abgleich-Tests 262/262.

### Geändert
- **AA1** Fleisch-Suchwörter (de): Kasseler, Geschnetzelte(s), Sucuk, Cabanossi, Eisbein, Haxe, Wiener, Sauerbraten,
  Krustenbraten, Kebab, Aufschnitt, Vitello tonnato, Tatar (nur Wortanfang: „Tomatentatar“ frei), Grieben. Fehlfreunde:
  Palatschinken, Wiener Melange/Kaffee/Masse/Boden/Art …, Tatarsoße; als ganzes Wort Gemüse-/Pilzgeschnetzeltes,
  Gemüsekebab, Käseaufschnitt. **Neu:** `RecipeIdea.animalProductsMissing` (fehlt `animal_products` in der Antwort,
  bleibt beim Speichern erhalten) und `DietCheck.isLimited`/`limitedNote`: Hinweis „Ernährungs-Prüfung eingeschränkt –
  bitte selbst prüfen“ an derselben Stelle und in derselben Art wie der Allergie-Hinweis (Ergebnis-Seite unter dem
  Allergie-Hinweis, Rezept-Hinweise, Zeile der Empfehlung auf dem Start), Texte `result.diet.unreported` /
  `result.diet.limited` in 8 Sprachen.
- **X6-Rest** „Das Gehackte“: `gehackte` nur als ganzes Wort, als Hauptwort (`nounKeys`, „das“ in `nounLead`), mehr
  `nounStops` (Tomate, Paprika, Schokolade, Pilz …): „gehackte Tomaten“, „die gehackte Petersilie“ frei.
- **AA6** (Rückschritt) `keyMarkers` für Pudding (Laktose): Soja-, Hafer-, Mandel-, Kokos-, Cashew-, Kokosmilch-,
  Reismilch-, Hafermilch-, Mandelmilch-, Sojamilchpudding frei (als ganzes Wort, auch der Rückbezug „den Pudding“ im
  Schritt); Reis-, Grieß-, Vanille-, Schokopudding bleiben Treffer.
- **AA2** Gluten: Stollen, Spekulatius, Plätzchen, Hefezopf, Berliner, Krapfen, Donut, Windbeutel, Brownie, Torte, Tarte,
  Crumble, Streusel, Strudel, Börek, Lahmacun, Pide, Simit (beide nur ganz), Yufka, Gyoza, Frühlingsrolle, Samosa,
  Empanada, Pierogi, Taboulé, Tempura, Panade, panier…, Soßen-/Saucenbinder, Cantuccini, Cannelloni, Moussaka, Arme
  Ritter, Palatschinken. Fehlfreunde: Berliner Luft, Tortenguss/-heber/-form, Tarteform; ganz: Quinoa-/Hirse-/
  Blumenkohl-Taboulé. Gerichtsnamen nur als Zutat (`ingredientOnly`). Nebenbei: „Beeren“ war Gluten (en „beer“ + „en“),
  jetzt Fehlfreund als ganzes Wort („Beerenmüsli“ bleibt Treffer); „Donuts“ bei Nüssen (ganzes Wort) frei.
- **AA3** Laktose: weiße Schokolade, Milchschokolade (streng), Milchbrot/-brötchen/-hörnchen/-zopf (streng), Ayran,
  Lassi, Raita, Gratin, Moussaka, Cannelloni, Vanillesoße/-sauce, Crème brûlée, Mousse au Chocolat, Schokomousse, Dulce
  de leche, Toffee, Karamellsoße, Philadelphia, Kässpätzle, Hefezopf, Windbeutel, Brownie, Palatschinken, Arme Ritter;
  Ei: Zabaione, Mousse au Chocolat, Crème brûlée, Hefezopf, Windbeutel, Brownie, Palatschinken, Sauce Tartare,
  Tatarsoße, Arme Ritter, Vanillesoße, Vitello tonnato, panier…, Panade (Fehlfreund Paniermehl); Fisch: tonnato.
- **AA4** `keyMarkers` für Schnitzel (Gluten, Ei) nur als ganze Wortanfänge (Putenschnitzel, Hähnchen(brust)schnitzel,
  Schweine-/Kalbs-/Rinder-/Lammschnitzel, Naturschnitzel, Schnitzelfleisch), damit „Wiener Schnitzel vom Kalb“ Treffer
  bleibt; Fehlfreund „Schnitzel natur“. „paniert“/„panieren“ zählt für Gluten und Ei. Bratwurst aus Gluten gestrichen
  (Leberkäse bleibt). Porridge aus Hirse, Reis, Buchweizen, Quinoa (ganzes Wort, mit Bindestrich oder zwei Wörter) und
  „Amaranthporridge“ frei; „Porridge mit Reismilch“ bleibt Treffer.
- **AA5** `middleKeys` Milch: + Mandel, Reis, Erbsen, Cashew, Hanf, Haselnuss, Dinkel; Hanf als pflanzlicher Wortanfang.
  Gebäck mit Milch bleibt über strenge Suchwörter Treffer („Dinkel-Milchbrötchen“ war vorher still frei,
  „Haselnussmilchschokolade“). Leberkäse/Fleischkäse kein Käse (ganzes Wort; „Käseleberkäse“ bleibt Treffer).
  Fehlfreunde im Schritt: butterweich, milchig, Käsereibe, Milchaufschäumer, Buttermesser, Gratinform.
- **AA7** `Staples.toBuy`: Ein Gewürz im Grundvorrat streicht bloßes „Paprika“/„2 Paprika“ (de, nl) nie mehr, auch
  nicht gleichnamiges „Paprika“; mit Gewürz-Hinweis („1 TL“, „edelsüß“, „gemahlen“) wie bisher. nl „paprikapoeder“,
  „kaneelpoeder“, „kurkumapoeder“ als Gewürz-Namen, „poeder“ als Form-Wort.
- **AA8** Start: Abstand unten jetzt `Kitchen.homeBottomPadding` = `buttonBarClearance` − Knopf (= Leiste + 16 = 80 pt,
  vorher fest 16); Knopf weiter über `safeAreaInset`.
- **K14-Rest** Überschrift „Noch offen“ (en „Still to cook“) statt „Heute dran“; Rezeptkarten einheitlich hoch: Titel
  immer zwei Zeilen (`lineLimit(2, reservesSpace: true)`), Zeile darunter eine.
- Tests: `testLauf11AA1MeatWithoutKeyword`, `…AA1DietLimitedNote`, `…X6GehackteAsNoun`, `…AA2GlutenWithoutKeyword`,
  `…AA3DairyAndEggDishes`, `…AA4SchnitzelBratwurstPorridge`, `…AA5PlantMilkInsideWords`, `…AA6PlantPuddings`,
  `…AA7PaprikaStapleNeedsSpiceHint`, `…AA8HomeUsesButtonBarClearance`, `…K14OpenTitleAndCardSize` (11 neue). Geändert:
  `testLauf10X1…`, `testLauf10X7…` (mit Kommentar).

### Bewusst so (Grenzfälle, immer zur sicheren Seite)
- Bindestrich-Formen „Puten-Schnitzel“, „Soja-Pudding“ und „Schnitzel (natur)“ bleiben Treffer (Fehlalarm, keine
  falsche Entwarnung); „Mandel-Milchreis“ bleibt wie bisher frei (pflanzliches Wort davor), „fein geschnetzelte
  Zwiebeln“ wäre Fleisch (selten).
- Ein Wortanfang wie „Schwein“ oder „Kalb“ als Nachbarwort macht Schnitzel nicht harmlos (sonst „Wiener Schnitzel vom
  Kalb“ ohne Ei).

### Kompilier-Risiken (kein Mac)
- `RecipeCard.titleLines`/`metaLines` (Statics eines View): Test ist `@MainActor`.
- `Text.lineLimit(_:reservesSpace:)` (iOS 16).
- `RecipeIdea` hat ein neues Feld mit Vorgabe (`animalProductsMissing`); der einfache Aufbau mit Namen bleibt gültig.
- `DietCheck.limitedNote(language:)` mit Vorgabe `AppLanguage.current` wie bei `AllergyCheck.limitedNote`.

## Prüfrunde 27.12., Lauf 10

Grundlage: Nachprüfung Lauf 9 Funktion (X1–X7, U3-Rest, P2-Rest) und Design (K1–K15), Stand 20cbe9e39. Kern
unverändert, kein CI-Lauf angestoßen. Python-Nachbau (Scratchpad `py22/`, aus `py21/` des Prüfers): alle Literale aus
RestlosTests.swift × 8 Sprachen × 5 Allergien + 2 Ernährungen, als Zutat, Schritt, Titel und Vorrats-Paar (1 118 243
Aufrufe), alt (20cbe9e39) gegen neu: 1 232 Unterschiede, alle gewollt (X1 Buletten/Klopse/Frikadellen als Gluten und
Ei, Pudding/rice pudding, Quiche/Lasagne als Laktose, Bolognese/Carbonara nicht mehr in Schritt und Titel, black
pudding keine Laktose, X7 Paprika). Betroffene Test-Erwartung nur `testLauf9W9…` („Paprika“/„Paprikapulver“, X7,
angepasst mit Kommentar). Nachgerechnet: Abgleich-Tests 262/262, Lauf-8-Tests 0 falsch, Lauf-9-Prüfliste 0 falsch
(außer der angepassten W9-Zeile), alle neuen Lauf-10-Fälle 0 falsch (`py22/x10.py`), Proben py19–py21 (cases, c9b):
5 Zeilen geändert (Bratwurst, Gemüse-Frikadellen, Gemüse-Lachs-Lasagne, Grießbrei, Müsliriegel, alle gewollt), neg1/neg2
0 verfehlt.

### Geändert (Funktion)
- **X3** Merkmal-Wörter („glutenfrei“, „vegan“, „pflanzlich“, „dairy-free“, „plant-based“, „glutenvrij“) stehen auch
  unter `exempt`; `hasPlantNeighbor` überspringt sie jetzt (`isPlantWord`). „glutenfreie Nudeln“ + „Nudeln kochen.“,
  „vegan butter“ + „Melt butter in a pan.“ usw. frei; W1 (peanut butter, coconut milk, Kokos-Milch) bleibt Treffer.
- **X1/U3-Rest** Neue Suchwörter: Ei Frikadelle, Bulette, Klops, Schnitzel, Backfisch, Bandnudel, Kartoffelpuffer,
  Reibekuchen, Kaiserschmarrn, en nugget, cordon bleu, crepe, tagliatelle, pappardelle, fettuccine; Gluten Frikadelle,
  Bulette, Klops, Schnitzel, Cordon bleu, Backfisch, Quiche, Müsli, Bratwurst, Leberkäse, Kartoffelpuffer,
  Kaiserschmarrn, en muesli, granola, porridge, nugget, quiche; Laktose Lasagne, Pizza, Quiche, Flammkuchen, Auflauf,
  Grießbrei, Cordon bleu, Kaiserschmarrn, en lasagna, pizza, pudding, quiche, crepe. Gerichte mit Milch als
  `strictKeys` (kein pflanzlicher Wortanfang macht „Reisauflauf“, „Dinkelgrießbrei“, „rice pudding“ harmlos). Harmlos:
  Reis-/Glasbandnudeln, rice/egg-free tagliatelle, „ohne Ei“ (Merkmal `ohne-ei`, `eifrei`, Fehlfreund „ohne ei“),
  Pizzatomaten, Pizzateig/-boden, Lasagneplatten, Auflaufform, pizza dough, black pudding, chia pudding. Hinweis: en
  `pudding` ist jetzt `strictKeys`; de erbt das („Sojapudding“ nur mit Merkmal frei).
- **X2** Neues Gruppenfeld `middleKeys`: Milch, Butter, Käse, Quark, Joghurt, Sahne zählen auch mitten im Wort
  („Kräuterbutterbaguette“, „Vollmilchschokolade“, „Schinkenkäsetoast“, „Dinkelmilchbrötchen“). Harmlos, wenn ein
  Fehlfreund die Stelle deckt („Dosenbutterbohnen“) oder ein pflanzlicher Wortanfang direkt davor steht (je Wort eigene
  Liste: „Kokosmilchreis“, „Sojajoghurtdrink“, „Erdnussbutterkekse“; bewusst nicht Reis/Dinkel/Mandel vor Milch, wegen
  „Reis-Milchschokolade“, „Dinkel-Milchbrötchen“). Nachbarprüfung mit dem Wortrest ab dem Suchwort.
- **X4** Gerichtsnamen nur in den Zutaten (`ingredientOnly`): Pfannkuchen, Waffel, Kartoffelpüree/-brei/-stock/-gratin,
  Kartoffelpuffer, Reibekuchen, Kaiserschmarrn, Auflauf, Pizza, Lasagne, Quiche, Flammkuchen, Grießbrei, en pancake,
  waffle, crepe, mashed potato, potato gratin, lasagna, quiche, pizza. Ein ausgelassenes Suchwort deckt jetzt seine
  Stelle im Wort (`FoodWords.span`): „Apfelpfannkuchen“ im Titel zählt nicht mehr über „kuchen“; „Rinderfrikadellen“
  bleibt über „rind“ Treffer. Fehlfreund „Waffeleisen“.
- **X5** Carbonara und Bolognese nur als Zutat (`ingredientOnly` de/en): Titel „Zucchini-Carbonara“, „Pilz-Carbonara“,
  „Bolognese mit Sojagranulat“, Schritt „Die Bolognese … köcheln“ frei; Speck/Hackfleisch in den Zutaten und
  „Carbonara-Sauce“/„Bolognese“ als Zutat bleiben Treffer. Dazu: harmlose Treffer des Titels gelten auch in den
  Schritten (`found`, `titleHarmless`).
- **X6** Neues Gruppenfeld `nounStops`: „Gehacktes“ vor Kraut, Nuss, Gemüse (Basilikum, Petersilie, Thaibasilikum …)
  ist kein Fleisch; „Gehacktes anbraten“, „Gehacktes gründlich anbraten“ bleiben Treffer.
- **X7** `Staples.missingSpiceKind`: fehlt bloßes „Paprika“ oder „2 Paprika“ (de, nl), streicht es kein Paprikapulver
  und kein „Paprika edelsüß“ im Grundvorrat, nur derselbe bloße Name; mit TL/EL/Pulver/edelsüß/gemahlen bleibt es Gewürz.
- **P2-Rest** „Nudeln, glutenfrei“: ein Abschnitt nur aus Merkmalen nach dem Komma gilt fürs Wort davor (nicht für
  `keyMarkers`: „Brühe, Gemüse und Kartoffeln“ bleibt Fleisch).

### Geändert (Aussehen)
- **K1/K13** Woche als Tagesreihe (Kreis 30 pt je Tag, grün mit Blatt und Zahl, leer ein Ring) statt Balken, 52 statt
  100 pt hoch: Abzeichen-Namen rücken über die Leiste. Glas-Füllung 40 % statt 22 % mit grüner Oberkante.
- **K2** Knopf „Daraus etwas kochen“ an die Leiste angedockt (4 statt 12 pt), Verlauf 40 pt, „Hat Zeit“ in zwei gleich
  breiten Spalten, 18 statt 22 pt zwischen den Fächern.
- **K3/K4** Verlauf über allen Hauptknöpfen 40 pt (`KitchenBottomFade.fade`). Rezept: „5 Schritte · 15 Min.“ in voller
  Textfarbe über „Jetzt kochen“ (`RecipeSteps.summary`).
- **Grundregel** `Kitchen.buttonBarClearance` = Knopf + Leiste + 16 (Knopf über `safeAreaInset`, Leiste von iOS, dazu 16);
  Seiten nur mit Leiste weiter `barClearance` 96 ≥ 64 + 16.
- **K8** Leere Kühlschrank-Karte innen 16/16, Höhe nach Inhalt, kein Kamera-Symbol mehr auf dem Regal.
- **K9** Plan: Antworten als Kapseln mit Symbol („2 Personen“, „30 Min.“, „vegan“, „ohne Laktose“), `PlanSummary`.
- **K10** Vorrat bearbeiten: keine Stifte, Datum nur einmal (Auswahl rechts, links „Verbrauchen bis“ und in Worten
  „Heute“, `UseByLabel.words`), links „Abbrechen“ (setzt zurück), Blatt 410 statt 470 pt.
- **K11** „Beispieldaten“ dezent (caption2) als Kopfzeile unter dem Titel auf Start, Rezepte, Einkauf, Gerettet; bleibt
  im Bildschirmfoto-Modus sichtbar.
- **K12** (App-Mittel) Menüleiste mit Umriss-Symbolen (`symbolVariants .none`, `KitchenTabs`).
- **K14** Überschrift „Heute dran“ über den offenen Rezepten (neuer Text `saved.open.title`, 8 Sprachen).
- **K15** Ergebnis: oben nur das ×; „Neues Foto machen“ als Textknopf unter „5 Zutaten erkannt“; 14 statt 6 pt Luft vor
  „Daraus kochst du heute“.
- Tests: `testLauf10X3…` bis `testLauf10K11K12K14Labels` (14 neue); geändert nur `testLauf9W9…` (X7, mit Kommentar).

### Offen
- Mac-Bau, Tests und Bildschirmfotos (kein Lauf angestoßen); Aussehen nur im Code geprüft.
- K3 „Fehlendes in die Titelzeile“ nicht umgesetzt (Kapsel „Fehlt: …“ bleibt; Platz unten über Verlauf 40 pt). K11
  „Vorschläge füllen“ nicht umgesetzt. K14 Titel-Maß (148 vs 122 px) nicht eigens angeglichen.
- Kern (nur notiert): K5 Fragebogen weiß/SF/Strich-Symbole, Auswahl 3 Kacheln im 2er-Raster; K6 Bezahlseite weiß,
  generisches Symbol, kein Nutzenbild, „Günstiger“ ohne Zahl, Links gestapelt; K7 Bezahlseite bei größter Schrift;
  K12 Grund, Größe und graue Auswahl-Kapsel der Menüleiste (iOS/`TabShell`); Zustimmung: „Nicht jetzt“ fast so stark
  wie der Hauptknopf.
- Proxy-Text (Steuerung): X1-Wörter (Frikadellen, Schnitzel, Müsli, Lasagne …) in die Allergen-Hinweise übernehmen.

## Prüfrunde 27.12., Lauf 9

Grundlage: Nachprüfung Lauf 8 Funktion (W1–W9, U2-Rest, Einkaufsliste), Stand 8bbbfb255. Kern unverändert, kein CI-Lauf
angestoßen. Python-Nachbau (Scratchpad `py20/`, aus `py19/` des Prüfers): alle Literale aus RestlosTests.swift × 8
Sprachen × 5 Allergien + 2 Ernährungen, als Zutat, Schritt, Titel und Vorrats-Paar (1 086 670 Aufrufe), alt (5c1a9bba0,
von der CI geprüft) gegen neu: 429 Unterschiede, alle gewollt (27 Klammer-Merkmal aus 8bbbfb255, Bolognese im Schritt
oder Titel 314, Fertigprodukte, Gewürz-Grundvorrat); keine Test-Erwartung betroffen. Nachgerechnet: Abgleich-Tests
260/260, Lauf-8-Tests 0 falsch, alle 23 `Staples.toBuy`-Erwartungen, neue Lauf-9-Tests 0 falsch, Prüfer-Liste neg1
16 → 0 verfehlt, neg2 0.

### Geändert
- **W1** Roter Test RestlosTests.swift:2642 („peanut butter“ + „Melt butter.“) und falsche Entwarnung behoben: Ein
  bloßes Wort im Schritt meint die harmlose Zutat nur, wenn sie das Suchwort mit Merkmal ist („Nudeln (glutenfrei)“,
  „Sahne (vegan)“). Neues Feld `Hit.byMarker`, neue Prüfung `hasPlantNeighbor` (dieselben Pflanzen-Regeln wie
  `isExempt`). coconut milk, almond/rice flour, lait de coco, beurre de cacahuète, leche de coco, latte di cocco,
  Kokos-Milch, Soja-Joghurt + Schritt → Treffer.
- **W2** Seite 1 des Fragebogens: „Nur auf deinem iPhone gespeichert; kurz gesendet werden nur Fotos und Angaben zum
  Kochen“ (8 Sprachen, höchstens 90 Zeichen), passend zum Datenblatt in APP.md.
- **W3** Neue Suchwörter: Laktose Hollandaise, Béarnaise, Kartoffelpüree/-brei/-stock/-gratin, Tsatsiki (U2-Rest),
  Tiramisu, Panna cotta, Brioche, Croissant, Semmel-/Serviettenknödel, Pfannkuchen, Waffel, en mashed potato, potato
  gratin, pancake, waffle; Ei Waffel, Semmelknödel, Béarnaise, en waffle; Gluten Krokette, Fischstäbchen, Wan-Tan,
  Waffel, Pfannkuchen, en croquette, fish finger/stick, wonton, pancake; Fleisch „Gehacktes“ (nur als Hauptwort:
  `nounKeys`, de `nounLead` g, kg, gemischtes …; „fein gehacktes Basilikum“ frei), Bolognese, Carbonara. Fehlfreunde
  Linsen-/Gemüse-/Pilzbolognese, lentil/mushroom/vegetable bolognese, Reis-/Maiswaffel.
- **W4** Proxy (Zweig claude/proxy-spurenfrei-restlos, Commit 6c004aed2): Hafer und Haferprodukte in der Gluten-Liste,
  Hafermilch nur für Laktose harmlos, Garnelenpaste und Thai-Currypaste als Fisch (auch vegetarisch), Fertiggerichte
  mit Milch genannt. 178/178 Proxy-Tests grün.
- **W5** `notSame` „zucker|zuckerschote(n)“: Zuckerschoten sind kein Zucker. „schoten“ bleibt beschreibend
  („Paprikaschoten“ = Paprika, Test J10).
- **W6** de Gluten-Fehlfreunde „toasten“, „toastet“: „Pinienkerne ohne Fett toasten“ kein Gluten.
- **W7** pl Fehlfreunde „mielon + Gewürz“ als Wortstämme (kardamon, gałk, goździk, słodk, kurkum …).
- **W8** de `startOnly` „stock“: Kartoffelstock, Grundstock kein Fleisch (Kartoffelstock jetzt Laktose).
- **W9** `Staples.toBuy`: Gewürz-Namen (`Staples.spiceNames`, 8 Sprachen) gemahlen oder nicht in beide Richtungen
  gleich; Paprika/Paprikapulver/Paprika edelsüß gleich; ein Gewürz im Grundvorrat streicht nichts Frisches („rote
  Paprika“, „Paprikaschoten“), Geräuchertes bleibt getrennt.
- **Einkaufsliste** Sichtbares × je Zeile (44 pt, Warmgrau, `ShoppingLayout.deleteSize`), Aussehen sonst gleich;
  langes Drücken und VoiceOver bleiben.
- Tests: `testLauf9W1…` bis `testLauf9ShoppingDeleteButton` (9 neue), bestehende unverändert.

### Offen
- Mac-Bau und Tests (kein Lauf angestoßen). Proxy-Änderung nach hebc7k übernehmen und veröffentlichen (Steuerung).
- U7-Rest (korma/massaman/gelbe Currypaste als Fisch) bleibt vorsichtig so.
- Kroketten, Wan-Tan ohne Ei-Wort; Buchweizenpfannkuchen jetzt auch Gluten/Laktose (vorsichtig).

## Prüfrunde 27.12., Lauf 8

Grundlage: Nachprüfung Lauf 7 Funktion (U1–U10, P1-Rest, E6-Rest, E12-Rest) und Design (G1–G15), Stand 5aa61a58b.
Kern unverändert, Proxy unverändert, kein CI-Lauf angestoßen. Python-Nachbau (Scratchpad `py17/`, alt gegen neu, 1486
Texte aus Tests und Proben × 8 Sprachen × 14 Prüfungen als Zutat und als Schritt): 6 Zellen verloren (nur nl
„currypasta“/„kerriepasta“ nicht mehr Gluten, gewollt), 897 neu (238 Text×Sprache, alle U1–U8). 280 Rezept-Beispiele
der Tests mit Schritten: 3 geändert (nur „Nudeln einweichen“ nach „Reisnudeln“, Test angepasst; Hafer-Gluten in Tests
ohne Gluten-Erwartung). Vorrats-Paare 405, davon 5 geändert (U10, P1, alle gewollt). Prüfbeispiele lauf7-funktion.md:
65/65; neue Lauf-8-Tests im Nachbau 0 falsch; Lauf-7-Tests 0 falsch; Abgleich-Tests 260/260.

### Geändert (Funktion)
- **U1** Bindestrich-Teile werden einzeln geprüft (Zutaten, Titel, Schritte), mit den Teilen als Nachbarn
  („Soja-Joghurt“ bleibt harmlos). Merkmal am Wort gilt für alle Teile („vegetarische Spinat-Schinken-Röllchen“).
  Fehlfreunde auch über Teile hinweg, nur für die überdeckten Teile (`isPartFalseFriend`: „Burrata-Rinderherz-Tomaten“
  frei, „Lachs-Sole“ bleibt Fisch). Ein ganzes Wort als Fehlfreund blendet die Teile nicht mehr aus.
- **U2** „pesto“ in 8 Sprachen Laktose (neues Feld `strictKeys`: „Mandel-Pesto“ nicht harmlos, nur Merkmal „vegan“),
  Tzatziki/Zaziki, ranch dressing, white sauce, fr „glace“ (nur ganz, nur Zutaten; Fehlfreunde sucre glace, thé glacé,
  marrons glacés …), pl „beszamel“.
- **U3** Hafer in allen 8 Sprachen Gluten: de hafer, en oat/oats/oatmeal/oatcake, fr avoine, es/it avena, pt aveia, nl
  haver, pl owsian/owies/owsa. „glutenfrei“ hebt auf. Hafermilch bleibt in der Vorratsgruppe „other“ (`guessCategory`).
- **U4** Maultaschen → Ei; Spinatmaultaschen und Gemüsesülze nicht mehr Fehlfreund (vegetarisch Konflikt);
  `keyMarkers`: „ricotta“ macht Maultaschen vegetarisch („Spinat-Ricotta-Maultaschen“). Tortellini/Tortelloni/Ravioli
  → Ei + Laktose (de über en, it).
- **U5** Neues Feld `notInherited` (de: „toast“): englisches `exact`/`ingredientOnly` gilt nicht im Deutschen →
  Vollkorntoast, Buttertoast, Toastscheiben Gluten; en „toast“ Gluten-Suchwort, nur in Zutaten („Toast the pine nuts“).
  de Fehlfreund „toasted“.
- **U6** Rückbezug im Schritt nur mit Artikel (`articles` je Sprache, „die Milch“, „the milk“) oder bei Wörtern mit
  eigenen Beiwörtern („Brühe“ nach „Gemüsebrühe“); die harmlose Zutat darf auch im selben Satz stehen. Titel wie bisher.
  „1 EL Butter“ nach Erdnussbutter, „Melt butter“, „Schuss Milch“ nach Kokosmilch, „mit Mehl“ nach Mandelmehl → Treffer.
- **U7** Fisch: rote/grüne Currypaste, curry paste (+ fr/es/it/pt/nl/pl), caesar, fr lieu noir/jaune, bar, de Crevette.
  Merkmal zwei Wörter davor zählt, wenn dazwischen nur ein Beiwort steht („vegane rote Currypaste“; nicht über
  „und/mit“ = `linkWords`, nicht über ein Lebensmittel). fr „pâte de curry“, it „pasta di curry“, nl currypasta kein Gluten.
- **U8** Vegetarisch: it macinato und pl mielone nur als Hauptwort (`nounKeys`/`nounLead`; „pepe macinato“,
  „mielony pieprz“ frei), fr escalope, boulette (frei mit pois/lentille/légume …), pâté (nur mit Akzent, `accentKeys`;
  „pâtes“, „pâte“ frei), de Brät (mit Akzent; „braten“, „Bräter“ frei), Bratenfond/-saft/-soße. Brühe einheitlich:
  de Brühe/Brühwürfel, en stock/broth/gravy/bouillon, fr bouillon, it brodo, es/pt caldo, nl bouillon Konflikt, außer
  mit Gemüse-Beiwort (`keyMarkers`). Fehlfreunde: stocken, überbrühen, brühen, Stockbrot, court-bouillon, bouillonner,
  caldoso. „poulet au soja“ Konflikt (`withPrepositions` au/aux/al: kein Stoff). Titel zählt bei Ernährung als letztes
  Netz (nur wenn Zutaten und Schritte nichts zeigen); Fehlfreunde Pilz-/Gemüse-/Kartoffelgulasch, Blumenkohlsteak u. a.
- **U9** Grundvorrat nur in eine Richtung locker (`statesFit(oneWay:)`): Dosentomaten, Paprika geräuchert, Ingwer
  gemahlen, Räucherlachs im Grundvorrat streichen nichts Frisches mehr.
- **U10** Gemahlen/geräuchert wird bei Paprika, Ingwer, Knoblauch, Chili, Zwiebel (8 Sprachen, `freshAndSpiceWords`)
  nicht überbrückt: „Paprika“ bucht nicht „Paprika geräuchert“. Zimt, Speck, Kichererbsen wie bisher.
- **P1-Rest** Grundwort am Ende (`baseWords`, `sharesBaseWord`, nur de): Toastbrot/Brot, Olivenöl/Öl,
  Kidneybohnen/Bohnen, Rotkohl/Kohl, Kochschinken/Schinken, Büffelmozzarella/Mozzarella; Nachsilben „brustfilet“,
  „würfel“; Sperre `baseWordBlock` (Blumen-, Rosen-, Grünkohl, Kaffee-, Kakaobohnen, Paniermehl …), pflanzliche
  Wortanfänge und Lebensmittel vorn bleiben anders (Kokosöl, Eiernudeln). en „bell“ und „romaine“ beschreiben,
  „green beans“ = beans. Tomatenmark, Eierlikör, Süßkartoffeln, Milchreis bleiben getrennt.
- **E6-Rest** `SavedRecipe.openedAt` (beim Öffnen gesetzt); Einkaufs-Vorschläge nur aus geöffneten, ungekochten
  Rezepten (`ShoppingSuggestions.sources`).
- **E12-Rest** `SavedRecipe.rescuedCount` = beim Kochen abgebuchte Vorräte (nach „Rückgängig“ weniger); Karte, Abzeichen
  und Fortschritt zählen `rescuedItems` (ältere Einträge ohne Zahl: Zutaten wie bisher). Beispieldaten 2 + 2.
- Tests `testLauf8U1…` bis `testLauf8E12…`. Fachlich angepasst (mit Kommentar): „Nudeln einweichen“ → „Die Nudeln
  einweichen“ (U6); Spinatmaultaschen/Gemüsesülze von „fine“ nach „meat“ (U4); „bell peppers“, „green beans“ aus den
  Gegenproben (P1).

### Geändert (Aussehen)
- **G1** Ergebnis: oben links nur Kamera-Symbol „Neu fotografieren“; „KI-Schätzung aus dem Foto“ unter „5 Zutaten erkannt“.
- **G3 (App-Teil)** `theme.surface = .outlined` (Kacheln mit Rand), Ernährungs-Kacheln mit Unterzeile.
- **G4 (App-Teil)** `paywall.fine.sample` über `AppConfig(texts:)` mit U+2060 (wie Spurenfrei).
- **G5** Gerettet: Inhalt endet `Kitchen.barClearance` (96) über dem Rand.
- **G6** Start: `KitchenBottomFade` (24 pt Verlauf, deckend bis unten hinter Knopf und Leiste); „Hat Zeit“ bricht um
  (FlowLayout) statt halber dritter Kapsel.
- **G7** Bearbeiten: Bild und Namensfeld in einer Zeile, Gruppen mit 16 pt, Rand 20, eigene Kopfzeile mit „Fertig“
  als Text, Datum heute/drüber rot (`UseByLabel.isUrgent`).
- **G8** Rezept: Verlauf hinter „Jetzt kochen“, Inhalt endet Knopf + 24, Schritte mit großen Nummern und Linien.
- **G9** Einkaufsliste als eine Spalte mit 20 pt Rand (ScrollView statt eingerückter Liste; Löschen über langes Drücken
  und VoiceOver), Titelzeile fester Höhe, „+“ Espresso/Warmgrau, Hinweis mit Zeichnung statt leerer Fläche,
  „Beispieldaten“ unten.
- **G10** „fehlt“ Schieferblau #3B5878 auf #E4E7EC (5,9:1; dunkel #B4C6DB/#29323D 7,4:1); „Verwendet: …“ bricht nur
  ganze Wörter (`UnbrokenText`); Hauptknopf „<erstes Rezept> kochen“ unten mit Verlauf, „In den Vorrat“ umrandet;
  Häkchen im Namensschild (gleich hoch).
- **G11** Rezepte: gekochte Karten voll lesbar, nur Bild gedämpft mit Häkchen; Feld „Neue Rezepte“ (Kamera).
- **G13** Datenschutz-Zeile auf Seite 1 gekürzt (8 Sprachen, ehrlich: Foto wird übertragen).
- **G14 (App-Teil)** Profil: eigene Zeilen mit Symbol (Küchenprofil, Erinnerungen, Vorschlag Grundvorrat).
- **G15** Woche: leere Tage als Punkt, zwei Kennzahlen („2 von 3 Reste-Gerichte diese Woche“, „2 Tage in Folge gekocht“).
- Tests `testLauf8G…`. Neue Texte in 8 Sprachen, `check_strings.py` OK.

### Offen / nur im Kern oder Proxy
- **fridge.ts: Hafer in Gluten-Liste aufnehmen** (Proxy-Zweig, nicht hier geändert).
- G2 Fragebogen/Zustimmung/Bezahlseite: Kern kennt nur Weiß/Grau/Akzentverlauf (`Backdrop`), keinen Creme-Grund und
  keine eigene Überschrift-Schrift → Kern-Wunsch `Theme.screenColor`/`headingDesign`.
- G3 „Vegan“ allein in der zweiten Reihe, Fläche darunter leer: Kern-Raster (zwei Spalten).
- G4 Rest: Links gestapelt, Abzeichen ohne Zahl (Kern-Bezahlseite).
- G12 größte Schrift auf der Bezahlseite: Kern; kein App-Teil.
- G13 Fortschrittsbalken links 76 / rechts 21: Kern.
- G14 Rest: Einzüge der Kern-Zeilen (Gratis-Analysen, Käufe wiederherstellen), „Fertig“-Kapsel von iOS in Profil (Kern).
- Q9-Rest (echtes Antippen) unverändert ohne UI-Test-Ziel.
- pl kennt keine Artikel: Rückbezug im Schritt nur über ten/ta/to … oder Gemüse-Beiwort; mehr Treffer als vorher möglich.

### Kompilier-Risiken (kein Mac)
- `FoodWords.swift`: `if !wholeFriend, var hit = match(...)`; `if let accented …, let original, …` (Kurzform);
  getypte Tupel-Liste `[(text: String, isTitle: Bool)]`; `Hit` mit neuen Feldern (Memberwise-Init).
- `Models.swift`: `isDisjoint(with: spiceStates)` mit Set; `Array(long)` + `letters[..<split]`.
- `PantryView.swift`: `.listSectionSpacing(_:)`, `.contentMargins(.horizontal, _, for: .scrollContent)` (iOS 17),
  `SwiftUI.Section { } footer: { if … }`, `ForEach(Array(open.enumerated()), id: \.element.id)`.
- `OtherViews.swift`: `Toggle(isOn: Binding(get:set:)) { Label }` mit `Task` im Setter.
- SwiftData: neue Felder `openedAt`, `rescuedCount` (optional, leichte Migration).
- Tests `@MainActor` bei View-Statics (`UnbrokenText.words`, `DetectedScene.checkSize`, `KitchenBottomFade.fade`).

## Prüfrunde 27.12., Lauf 7

Grundlage: Nachprüfung Lauf 6 Funktion (S1–S8, Reste) und Design (E1–E15), Stand 5d4149930. Kern unverändert, Swift
nur in der CI prüfbar, kein Lauf angestoßen. Python-Nachbau (Scratchpad `py13/`, alt gegen neu, 1438 Texte aus Tests,
Prüfbericht und Proben × 8 Sprachen × 7 Prüfungen als Zutat und als Schritt): 184 Zellen verloren (45 Texte, alle
gewollt: S3/S4-Fehlalarme und Formwörter in Schritten wie „Buletten formen“, „batter“), 223 neu (46 Texte: S1, S2,
„runder tong“ vegetarisch). Prüfbeispiele: S1 8/8 Treffer, S2 65/65, S3 22/22 und S4 14/14 ohne Fehlalarm, 42
Gegenproben behalten. Vorrats-Paare der Tests streng 361/361 unverändert; Abgleich-Prüfungen der Swift-Tests 245/245,
neue Lauf-7-Tests im Nachbau 0 falsch.

### Geändert (Funktion)
- **S1** Neues Feld `falseFriendWords` (je Gruppe): Fehlfreund nur als ganzes Wort, Bindestrich-Teile einzeln. Gluten:
  de „buchweizen, -mehl, -grütze, -korn, -körner“, nl „boekweit, -meel, -grutten, -korrels“ statt Wortanfang.
  Buchweizenbrot/-brötchen/-kekse, „Buchweizen-Weizen-Mischbrot“, „boekweitpannenkoeken“ → Gluten (auch
  „Buchweizenpfannkuchen“; der Test dort prüft nur Ei). Test `testLauf7S1BuckwheatOnlyAsWholeWord`.
- **S2** Fisch-Suchwörter in 8 Sprachen (Liste des Berichts + Räucheraal, Welsfilet, Goldbrasse, angula, tongfilet,
  calamari). Kurze/mehrdeutige Wörter: `exact` wels (de), hake/pike/carp (en, hake streng), sole (fr), rombo (it),
  tong (nl); `exactStrict` + `ingredientOnly` dorada (es), dourada (pt), sola (pl, „solą“). Fehlfreunde: „runder/
  varkens/kalfs tong“ (dafür nl Fleisch „tong“), „cebola/batata/crosta dourada“, „cebolla/patata/costra dorada“,
  „caviar d'aubergine/de lentilles…“, „coquille d'œuf“, „pâtes coquilles“, en „eggplant/aubergine caviar“.
  Test `testLauf7S2FishWordGaps`.
- **S3** Fleisch-Fehlfreunde: de `falseFriendWords` Gemüse-/Spinatmaultaschen, Spinatroulade, Gemüse-/Kichererbsen-/
  Linsenbuletten, Linsen-/Gemüseklopse, -frikadellen, Selleriekotelett, Sellerieschnitzel, Gemüsesülze; „Frankfurter
  grün/Kranz/Kränzchen/Art/Brenten/Bethmännchen“ (Frankfurter allein und vor Würstchen bleibt Fleisch); nl kaas-/
  groente-/falafel-/linzenballetjes; it „cotoletta di melanzane/zucchine/…“, pt „costeleta de couve-flor/…“, fr
  „rillettes de légumes“, en „vegetable suet“, „hot dog bun/roll“. Formwörter `ingredientOnly`: klops, bulette,
  frikadelle (de), balletje (nl). Neu: `scan(…, skipping:)` sucht im selben Wort weiter, damit „Rinderfrikadellen
  braten“, „Fleischbuletten“ in Schritten Treffer bleiben; neue Schlüssel „königsberger klopse“, „rippchen“,
  kipballetje, vleesballetje. Neues Feld `falseFriendsAcross`: „celery, 2 ribs“ (nur diese Wendung, nur nach Komma/
  Klammer; „ribs, celery“ und „pork, 2 ribs“ bleiben Fleisch). Test `testLauf7S3VegetarianFalseAlarms`.
- **S4** en „pastry brush/bag/cutter/…“, „rice/chickpea/gram/corn flour batter“, „rice/chickpea batter“; en „batter“
  `ingredientOnly` (Schritt „Whisk into a batter“ zählt nur mit Mehl in den Zutaten); de „Chiapudding/Chia-Pudding“,
  „crushed/gestoßenes/zerstoßenes Eis“; pl Ei-Beiwörter sojow, grochow, serwatkow („białko sojowe“), „budyń na mleku
  roślinnym/sojowym/…“; pt „tortilha“ in `exemptKeys` („tortilhas de milho“, „de trigo“ bleibt). Test
  `testLauf7S4AllergyFalseAlarms`.
- **S5** `Pantry.matches(…, looseState:)`, `statesFit`, `bridgeableStates` (Dose, geräuchert, gemahlen; getrocknet
  bleibt getrennt). `usedBy`: je Zutat erst gleicher Zustand, nur ohne Treffer locker. „dry/seco/sec/secco“ bei Wein,
  Sherry, Cider zählt nicht als getrocknet (`dryDrinkWords`). „en“ vor Zustandswort ist kein „und“ (`isConjunction`),
  Füllwörter + in, en, em, uit. Test `testLauf7S5StatelessSideTakesStatefulItem`.
- **S6** `Staples.toBuy` locker; `isSpiceName` ohne Sortenwörter (black, white, cracked, freshly, coarsely, whole) und
  Zustände; „pepper“ = „black pepper“. Test `testLauf7S6StaplesCoverSpiceWithState`.
- **S8** `ResultGroups.titles`: „Es fehlt noch etwas“ vor der ersten Karte mit Fehlendem, „Alles da“ nur bei beiden
  Gruppen (vorhandene Texte `result.group.*`). Test `testLauf7S8ResultGroupTitles`.
- **Reste** Timer „fertig“ in Espresso (`TimerLook`), „Hat Zeit“-Kapsel ohne Abschneiden (`fixedSize`), Ergebnis
  schließen als × oben rechts („KI-Schätzung“ links). Test `testLauf7RestTimerAndInfo`.

### Geändert (Aussehen)
- **E4** Hinweis „Die Tage sind Schätzungen …“ und „Mindestens haltbar …“ hinter ⓘ am Fach „Hat Zeit“ (`InfoButton`,
  Sprechblase, `HomeInfo`); Start endet 28 pt über der Taste.
- **E5** Wert zweizeilig; Glas mit je einer Figur pro Gerettetem, 6 Reihen bis zum Ziel (`RescueGoal.glassLayout`).
- **E6** Einkaufsliste: eigene Serifen-Titelzeile mit Teilen, Kreise Espresso, „Beispieldaten“ unter dem Titel,
  Vorschläge „Fehlt für deine Rezepte“ aus gemerkten Rezepten (`ShoppingSuggestions`, ohne Grundvorrat/Doppeltes).
- **E7** Rezept-Unterseite ohne Menüleiste (`.toolbar(.hidden, for: .tabBar)`), Inhalt 40 pt über „Jetzt kochen“.
- **E8** Ergebnis-Karten: Bild 72 pt, Titel `Kitchen.serifCard` (17 pt); Blau „fehlt“ #1F4F9A auf #D3E0F5 (5,96:1),
  dunkel #9DBDF5 auf #203457 (6,5:1); „KI-Schätzung“ 13 pt Espresso. `testDesign…` IdeaCard 84 → 72 mit Kommentar.
- **E9** Kamera-Symbol 17 pt über der Regallinie (`cameraLift`); Plan-Seite mit drei gezeichneten Schritten (`PlanSteps`).
- **E10** Navigationsleisten-Titel in New York/Espresso app-weit (`KitchenNavBar`, UIKit-Erscheinung), auch Profil.
- **E11** Weicher Auslauf am rechten Rand für „Hat Zeit“ und Abzeichen (`trailingFade`), Gerettet endet 40 pt höher.
- **E12** Rezepte: Abschnitt „Schon gekocht“ gedimmt (`SavedRecipeSections`), grüne Kapsel „3 gerettet“ auf gekochten
  Karten (`RecipeCard.pills(…, rescued:)`; alte Form unverändert), „Beispieldaten“ unten.
- **E13** Wochenbalken mit Zahl, Skala mindestens 3 (`RescueGoal.barHeight`), heute als dunkle Kapsel, VoiceOver-Text.
- **E14** Blatt „Bearbeiten“: Bild + Name oben, „Heute (27.12.)“ in Worten, +1/+3 Tage (`UseByLabel`), Höhe 470.
- **E1** (App-Teil) Bezahlseite: Titel/Untertitel in 8 Sprachen gekürzt („Weniger wegwerfen“ / „Unbegrenzt Fotos und
  Rezepte.“).
- Tests `testLauf7E5E13…`, `…E8…`, `…E6…`, `…E9…`, `…E10E11…`, `…E12…`, `…E14…`; neue Texte in 8 Sprachen.

### Offen / nur im Kern
- Mac-Bau, Tests, Bildschirmfotos (kein Lauf angestoßen).
- **S7** (TabView statt TabShell, VARIANTEN „classic“): Steuerung.
- **E1/E15** Bezahlseite bei größter Schrift (Tarife unsichtbar, × ohne Kreis, Monatstarif ohne Rahmen, Links 55 px) und
  persönlicher Untertitel: Kern `PaywallView`; `PaywallContent` wird beim Start einmal gebaut.
- **E2** Weiß statt Creme auf Fragebogen, Zustimmung, Bezahlseite, Profil: `Theme.backdrop` kennt nur grouped/tinted/
  plain; Serifen nur für Leisten-Titel möglich (`theme.fontDesign = .serif` würde jeden Text im Kern umstellen). Kern.
- **E3** Fragebogen-Kacheln (nackte Symbole, verwaistes „Vegan“, Weiter/Auswahlzustand): Kern `OnboardingFlow`/VARIANTEN.
- **E10** Symbole/Trennlinien im Profil: Kern `CoreSettingsView`.
- **Q9** echtes Antippen des NavigationLink: braucht ein UI-Test-Ziel (keins im Projekt); geprüft bleibt `OpenedRecipeView`.
- pl „kostka bulionowa“ ohne „warzywna“ bleibt Konflikt (Brühwürfel kann Rind sein; nie falsche Entwarnung).
  „Spinatmaultaschen“ gilt jetzt als vegetarisch (Prüfer); klassische schwäbische enthalten Brät – Steuerung prüfen.

## Prüfrunde 27.12., Lauf 6 (Funktion)

Grundlage: Nachprüfung Lauf 5 Funktion (Stand 9237e1c13, Q1–Q9). Aussehen unverändert, Kern unverändert, Swift nur in
der CI prüfbar, kein Lauf angestoßen. Python-Nachbau (Scratchpad `py9/`, alt gegen neu): Allergie-Fälle der Prüfung
verpasst 161 → 8 von 1050 (übrig bewusst: bar, dorada, dourada, rape, tong, choco, Krebse, Kakao – Fehlfreunde oder
keine Allergie). Vegetarisch verpasst 113 → 13 von 384 (übrig u. a. Nieren, lever, łopatka, mielone, pâté allein –
Fehlfreunde). Alle Test- und Prüfwörter × 8 Sprachen: 424 Änderungen, nur neue Treffer, kein verlorener; neue
Treffer bei Alltagswörtern der eigenen Sprache nur „Batterie“ (batter), „sole purpose“, „lager storage“, „spammed“
in Schritten. 778 Vorrats-Paare: 56 von „verschieden“ zu „gleich“, 52 umgekehrt (alle Zustand, „pepper“, Sperrwörter).
Abgleich-Prüfungen der Swift-Tests 172/172 gleich.

### Geändert
- **Q5** Neue Suchwörter (Laktose, Gluten, Ei, Fisch, Nüsse) in 8 Sprachen, siehe `FoodWords.json` und Test
  `testLauf6Q5AllergyWordGaps`. Fehlfreunde: kurze Wörter nur ganz (ale, ijs, vla, eis), `exact` für lager, brie,
  sole, clam (en, gilt auch de), coppa, gelato, gelati (it, sonst „gelatina“ = Laktose), bolo (pt), noga (nl), lody (pl,
  sonst „łodyga“). Neu `ingredientOnly`: „Eis“, „Topfen“ (de), „ijs“ (nl), „gelado“ (pt) zählen nur in den Zutaten,
  nicht in Schritten („Mit Eis servieren“, „in zwei Töpfen“, „sirva gelado“). de Fehlfreund „sole“ (Sole, Solei),
  en „ginger ale“, nl „rijstcake“. Test `testLauf6Q5NoNewFalseAlarms`.
- **Q6** Fleisch ohne Suchwort (Beefsteak, Döner, Gyros … bulion) als Fleisch-Suchwörter. Fehlfreund „beefsteak“ ersetzt
  durch „beefsteak tomato“/„Beefsteaktomate“; Biskuit-/Schoko-/Gemüseroulade, Gyros-/Dönergewürz, Dönerbrot, „celery
  ribs“, nl Aardappel-/Kaas-/Groentekroket, it „una coppa“; pl „bulion warzywny/grzybowy“ und pt „almôndegas de
  lentilhas“ bleiben vegetarisch. Test `testLauf6Q6MeatWithoutKeyword`.
- **Q7** Neu `notFalseFriends` (Sprachebene): „panettone“ trotz Fehlfreund „panetto“ (Gluten, Ei, Laktose),
  „Buchweizennudeln“, nl „boekweitnoedels“ (Gluten). „buchweizen“ (de) und „boekweit“ (nl) nur noch Fehlfreund für
  Gluten, nicht mehr für alle Gruppen (Buchweizenpfannkuchen trifft Ei). soba in en/it/fr/nl/pt. Test
  `testLauf6Q7FalseFriendPrefixes`.
- **Q2** `Pantry.stateGroups`/`statePrefixes`/`states`: getrocknet, Dose, geräuchert, gemahlen (8 Sprachen, auch
  „Dosen-“, „Trocken-“, „Räucher-“) nur zu gleichem Zustand; „gemahlen“ zählt nicht bei Fleisch/Fisch („ground beef“).
  Zustandswörter aus `descriptiveWords` entfernt. Sperrwörter Schokolade, chocolade, edelsüß, rosenscharf, granuliert,
  passiert. Test `testLauf6Q2StateWordsKeepFreshApart`.
- **Q3** `descriptiveWords` + vegetable, sunflower, caster, granulated, mashed, beaten, whites, whipping, roast, day,
  old, stale, sharp, iceberg, streaky, green, doux, blanco, morado, triturado, ugotowany u. a.; `describingPairs`
  (flour|wheat, flour|bread, harina|trigo, farinha|trigo, farine|ble, maka|pszenna …); „semi“ nur it Sperrwort
  (`otherThingByLanguage`), „green“/„doux“ nur bei bestimmten Wörtern (green beans, green onions, piment doux);
  de Vorsilben weizen, rühr, basmati, jasmin, rinder, schweine, pell, gemüse (+ dosen, trocken, räucher mit Zustand),
  Nachsilben schenkel, keule, kotelett(s). Feste Liste statt „Grundwort am Ende“. Test `testLauf6Q3RealPairsAreBooked`;
  `testStaplesNeverGoOnTheShoppingList` und `testCookingAndShoppingUseWholeNames` fachlich angepasst (Weizenmehl ist
  Mehl, Gegenprobe Reismehl).
- **Q4** `Pantry.isSpiceName`: „pepper“ allein (auch „1 tsp pepper“) ist das Gewürz und passt nur zu „pepper“, nie zu
  „red peppers“. Test `testLauf6Q4SaltAndPepperKeepsPeppers`.
- **Q1** `UseByPlan.eveningDates(lastSent:)`; `PantryReminder.refresh` reicht das Ergebnis von `noteDelivered` weiter:
  17:00 zugestellt, 17:10 neu geplant → heute keine Abendfrage. Tests `testLauf6Q1NoEveningQuestionAfterDeliveredReminder`,
  `testLauf6Q1RefreshSkipsTodayAfterDelivery`.
- **Q8** `SavedRecipe.usedPantry(in:)`, `SavedRecipe.toBuy(_:staples:)`; im Rezept Abbuchung, Einkaufsliste, Vorrats-
  Treffer, „rettet“ und Bildgruppe in `recipeLanguage`, ebenso „rettet“ unter „Rezepte“ und auf der Startseite. Test
  `testLauf6Q8CookingAndShoppingUseRecipeLanguage`.
- **Q9** `testResultPageSavesNothingWhenShown` leert das Profil (danach zurück) und prüft `ResultPlan(…).shown.count == 2`.
  Neu `testLauf6Q9TapOpensAndSavesExactlyOnce` (`OpenedRecipeView` im Fenster: einmal geöffnet, ein Eintrag, nach neuem
  Zeichnen weiter einer); dafür expliziter `init(idea:open:)`.

### Offen
- Mac-Bau und Tests (kein Lauf angestoßen).
- Konserven: „Kichererbsen (Dose)“ oder „1 can coconut milk“ im Vorrat wird von „Kichererbsen“/„coconut milk“ im Rezept
  nicht mehr abgebucht (Dose = anderer Zustand, Prüfer-Regel „lieber zu vorsichtig“). „pomidory z puszki“/„pomidory“
  (Q3-Liste) und „canned tomatoes“/„tomatoes“ (Q2) widersprechen sich; umgesetzt wie Q2 und der Hinweis bei
  „Dosentomaten“: gleich nur, wenn beide Konserve.
- „pâté“ allein ist ohne Akzent gleich „pâte“ (Teig): nur „pâté de campagne/de foie“ und „foie“ zählen. „Vanille-Eis“ mit
  Bindestrich trifft nicht (nur „Vanilleeis“, „Eis“).
- Proxy mit `allergens` weiter unveröffentlicht.

### Kompilier-Risiken (kein Mac)
- `Pantry.stateGroups: [(String, [String])]` (lange Literal-Liste, typisiert), `otherThingByLanguage: [String: Set<String>]`.
- `FoodWordData.Language` mit zwei neuen optionalen Feldern (`notFalseFriends`, `ingredientOnly`).
- Test `testLauf6Q9TapOpensAndSavesExactlyOnce`: `@MainActor`, `var calls` in der `open`-Closure verändert, Fenster wie
  im Test aus Lauf 5. Test `testLauf6Q1RefreshSkipsTodayAfterDelivery`: `async`, `@MainActor`, `Calendar.current`.
- `OnboardingAnswers()` / `OnboardingStore.save` aus PhotoCore im Test (öffentlich).

## Prüfrunde 27.12., Lauf 5 Design Küchentisch

Grundlage: Entwurfswahl 27.12. (blind, Sieger A „Küchentisch“ 42 Punkte vor C 40,5 und B 37,5), Übernahmen 1–3 aus
C/B, Verbesserungen 1–8, dazu D18–D32 aus der Design-Nachprüfung Lauf 4. Kern unverändert, Swift nur in der CI
prüfbar, kein Lauf angestoßen.

### Geändert
- **Farben** (`Views/Kitchen.swift`): Grund Creme #FAF6F0, Karte Weiß mit Schatten 6 % (Radius 20), Schrift und Knopf
  Espresso #2B2118, Nebentext Warmgrau #6E645A (≥ 4,5:1 auf Grund, Karte, Bildfläche, Kapsel, Gerettet-Block). Eine
  Farbe je Bedeutung: Rot #C8412B nur „heute“, Blau #2F5FA8 nur „fehlt“, Grün #2E7D4F nur „gerettet“; Allergie- und
  Ernährungshinweise als neutrale Zeile mit Warnsymbol (kein Rot mehr). Dunkel nach A.md, Hauptknopf Creme mit
  Espresso-Schrift, voll deckend (D23). Theme-Akzent der Kern-Seiten = Hauptknopf (hell Espresso, dunkel Creme).
- **Menüleiste**: eigene iOS-Leiste (`TabView` + `KitchenTabBar`) im Ton des Grundes, aktiv Espresso, Linie oben; die
  Leiste `TabShell` des Kerns hat immer Weiß/Schwarz (D23). Vier Plätze wie bisher.
- **Zeichnungen**: `warm_art.py` (nur Standardbibliothek) erzeugt 31 PDF-Vektorbilder in `Assets.xcassets/Warm`:
  24 warme Lebensmittel (`warm_<FoodArt>`, 11 aus Entwurf A, 13 neu im selben Stil), 5 Gerichte (`dish_pan`, `bowl`,
  `bake`, `pasta`, `salad`, Wahl nach Titel `DishArt.match`, 8 Sprachen), Regal-Szene und Glas (je hell/dunkel). Die
  Linienzeichnungen (`food_icons.py`) bleiben im Katalog, werden nicht mehr gezeigt.
- **Start** (A-1): Datum als Oberzeile, rechts „23 gerettet“ (grün, kleines Glas, Monat, tippen → Gerettet) und Profil
  in der Titelzeile (D28), Titel New York. Heute: 2er-Raster, Bildfläche Rot 8 %, grau „seit 3 Tagen da“ (Verb. 5);
  Morgen und übermorgen 3er-Raster; Hat Zeit: Kapseln 44 pt zum Wischen (Verb. 3). Festes Raster (`Grid`), Namen ohne
  Silbentrennung höchstens zwei Zeilen (`NameSplit`, `BalancedName`, D20). Knopf schwebt über der Leiste.
- **Ergebnis** (A-2): Regal-Szene mit bis zu 8 Zutaten, dunkelbraunes Häkchen 20 pt, Namensschild am Bild (Übernahme
  3), Foto klein oben links, „+N“ bei mehr; „8 Zutaten erkannt“ SF + „Ändern“ (springt zur Prüfliste); eine
  Serifen-Zeile „Daraus kochst du heute“; Karten mit Gericht 84 pt, Titel New York, Kapseln Rettet/Alles da/Fehlt.
  KI-Schätzung oben rechts. Prüfliste, Neu-Vorschlag, Tipp, Vorratskarte, ausgeblendete Rezepte, „eingeschränkt“
  unverändert vorhanden.
- **Rezept** (A-3): Gericht auf warmem Verlauf, Blatt mit Radius 28, Zeit/Portionen/kcal, grüner Kasten „Rettet …“,
  Zutaten-Zeilen mit Bild (rot „heute verbrauchen“, grau „noch 2 Tage“, Menge aus dem Vorrat), fehlende blau mit
  „+ Einkaufsliste“ je Zeile (Blau 12 %, 32 pt, Verb. 6), Grundvorrat grau. „Jetzt kochen“ Espresso. Neuer Bildschirm
  `4-rezept` (`-shotRecipe YES`).
- **Gerettet** (A-4, D29): Zahl des Monats New York 72 grün, „≈ 41 € nicht weggeworfen · Schätzung“ eine Zeile,
  Balken 6 pt „23 von 30“, „Noch 7 bis zu deinem Monatsziel“ (Ziel = Wochenziel × 10), Glas 130 × 162 mit Füllstand
  als Form und Bildchen (Übernahme 1/2). Woche als Balken je Tag, Serien-Flamme dunkelbraun. Abzeichen als Medaillen,
  gesperrt Bild 40 % + Schloss, Name gleicher Ton (Verb. 4). Gesamt, Wert, Weggeworfenes klein unten.
- **Rezepte, Einkauf, Leerer Kühlschrank, Blätter**: Rezeptkarten mit Gericht (D18), Überschrift New York; leerer
  Kühlschrank als Zeichnung 220 pt (D19); Blätter Ändern/Ergänzen mit Höhe nach Inhalt, Creme-Grund, Stift am Feld,
  Platzhalter #857A6E (D26, D27); Einkaufsliste offen blau; Profil Creme-Grund + „Fertig“ + Griff (D31 teilweise).
- **Tests**: neu `testLauf5DesignOneColorPerMeaning`, `…GrayContrast`, `…MonthGoalText`, `…GlassFill`, `…NameSplit`,
  `…DishArtAndWarmDrawings`, `…FridgeNotesAndScene`, `…WeekBars` (96 → 104). Angepasst, weil das Aussehen es verlangt
  (Begründung im Test): `testOneGroundAndReadableButton` (Creme statt Weiß), `testRecipeCardWithoutPhotoIsCompact`,
  `testIdeaCardMetaIsOneLine` (Radius 20, Bild 84/16), `testOnlyUpperShelvesHaveFloors` (Raster 2/3/Kapseln),
  `testEmptyFridgeFloorsAvoidTheSentence` (Zeichnung 220 pt). 27 neue Texte × 8 Sprachen.

### Offen (bräuchte den Kern)
- Kern-Seiten (Fragebogen, Zustimmung, Bezahlseite, Profil-Liste) zeichnen ihren Grund selbst (`ScreenBackdrop`:
  Weiß/Schwarz) und nutzen SF statt New York; nur Akzent und Texte kommen aus der App.
- D24 Bezahlseite größte Schrift (X, Untertitel, Tarife), D32 Preis je Monat/Ersparnis, gleich gerahmte Tarife,
  Linkabstand: `PaywallView`. D25 drei Ernährungs-Kacheln: Kern bietet `.rows`, VARIANTEN.md weist Restlos aber
  `tiles` zu (Steuerung entscheidet). D30 Titelbild im Fragebogen: `.info` nimmt nur ein SF-Symbol. D31 Einrückung und
  Symbole der Profil-Liste: `CoreSettingsView`.
- VARIANTEN.md (Zeile Restlos: floating, tinted, serif) passt nicht mehr zum Stand (eigene Leiste, plain/Creme,
  Serifen nur in Überschriften) – Eintrag dort nachziehen.

### Kompilier-Risiken (kein Mac)
- `KitchenTabBar.apply()` ist `@MainActor` und wird in `RestlosApp.init` gerufen (App ist MainActor).
- `Grid`/`GridRow` mit `gridCellUnsizedAxes`, `ViewThatFits`, `UnevenRoundedRectangle`, `navigationDestination(item:)`,
  `presentationBackground` (alle iOS 16/17).
- Große `ForEach`-Inhalte in `DetectedScene` (Typprüfung), Tupel-Kapseln `[(String, KitchenPill.Kind)]`.
- PDF-Vektorbilder mit Deckkraft (`ExtGState`) und dunkler Variante im Katalog: Xcode-Asset-Compiler ungeprüft.

## Prüfrunde 27.12., Lauf 5 (Funktion)

Grundlage: unabhängige Nachprüfung Lauf 4 (Stand c671fcd54, L1–L9, J11-Rest, fehlende Tests). Swift nur in der CI
prüfbar, kein Lauf angestoßen. Kern unverändert. Python-Nachbau (Scratchpad `py5/`): 174 Fälle aus L1–L7 mit
Gegenproben erfüllt, 283 Abgleich-Prüfungen der Swift-Tests gleich (App-Sprache de und en), 80/80 Abnahmen.
Allergie-Treffer 929 Fälle: verpasst 145 → 103 (15,6 % → 11,1 %). Ernährung: Fehlalarme 11 → 10, verpasst 54 → 47.
Vorrat: 117 gleiche Paare verpasst 21 → 16, 119 verschiedene fälschlich gleich 4 → 0. 2289 Wörter × 8 Sprachen × 7
Prüfungen: 230 neue Treffer, in der eigenen Sprache alle gewollt (13 nur bei fremdsprachigen Wörtern, z. B.
„lardons végétaux“ in de), 52 weggefallen, alle gewollt (Klammer-Hinweise, nl „zonder“, Entenei, pt „banhar“).
779 Vorrats-Paare der Sprachlisten: 135 von „gleich“ zu „verschieden“, keines umgekehrt.

### Geändert
- **L1** Hinweis „Allergie-Prüfung eingeschränkt“ immer, wenn eine Allergie gewählt ist und `allergens` fehlt (der
  veröffentlichte Proxy meldet es noch nicht), auf der Ergebnis-Seite, im Rezept, unter „Rezepte“ und auf der Startseite;
  in den 8 Sprachen neuer Text `result.allergy.unreported` („nur mit Suchwörtern geprüft“), sonst der alte
  (`AllergyCheck.isLimited`, `limitedNote`). `animal_products` zählt für Milch, Ei, Fisch (`AllergyCheck.hits`).
  `exact` mit Endung e/en/s („2 Eigelbe“), außer `exactStrict` (hack, wild). „rinde“ nur noch Fehlfreund für Fleisch
  (Parmesan-, Käse-, Brotrinde treffen; Zimtrinde kein Rind). „kakao“ keine Laktose-Ausnahme mehr, dafür Fehlfreund
  „kakaobutter“. Neue Suchwörter: penne, fusilli, tagliatelle, rigatoni, farfalle, linguine (de/en/fr/nl/it), Sojasoße,
  Teriyaki, Hühnerei, Wachtelei, Entenei, Gänseei, Eidotter, homard, langosta, aragosta, lagosta, kreeft, homar, Austern
  (huître, ostra, ostrica, oester, ostryg), Jakobsmuscheln (vieira, capesante, coquille, jakobsschelp, przegrzebk),
  surimi (es/it/nl/pl); Fehlfreunde Austernpilz je Sprache, coquillette. Tests `testLimitedAllergyNoteInEveryLanguage`,
  `testAnimalProductsCountForAllergies`, `testExactWordsWithEndings`, `testRindAndCocoaWords`,
  `testMissedWordsAreFoundRound5`. `testMissingAllergensFieldShowsLimitedCheck` fachlich angepasst (de jetzt mit Hinweis).
- **L2** Klammer nur aus Beiwörtern gilt für das Wort davor (`FoodWords.pieces`, `FoodLexicon.isMarkerNote`):
  „Nudeln (glutenfrei)“, „Sahne (vegan)“, „pâtes (sans gluten)“ …; nl „zonder-gluten“, „zonder-lactose“. Test
  `testBracketNotesMakeAHitHarmless` (Gegenproben „Nudeln (Weizen)“, „Sahne (frisch)“, laktosefrei nicht vegan).
- **L3** Ergebnis: `NavigationLink(value:)` + `navigationDestination`; der Eintrag entsteht erst, wenn das Rezept
  erscheint (`OpenedRecipeView`, `RecipeStore.entry`); Beispiel-Rezepte nie gespeichert; „Schließen“ springt nur nach
  „Rezepte“, wenn eines geöffnet wurde. `FridgeResultView` hat einen zweiten Aufbau ohne Kamera (für Tests),
  `ResultPlan` bündelt Ausblenden, „alle ausgeblendet“ und Hinweis. Tests `testResultPageSavesNothingWhenShown`
  (Seite im Fenster gezeigt, danach kein Eintrag), `testOpeningSavesOnceAndDemoNever`, `testResultPageHidesAndNotes`.
- **L4** Vorrat, Sprachen mit getrennten Wörtern (alle außer de, nl): unbekanntes Zusatzwort = anderes Ding, außer
  `Pantry.descriptiveWords` (Farbe, Sorte, Zuschnitt, Zubereitung, „sin/sans/senza …“; „black“ bewusst nicht).
  Sperrwörter sfoglia, cotta, salad, chips, nuggets, flakes, pudding, curd, lump, épices, proszku, kakao; nur bei
  bestimmtem Wort pane|grattugiato („parmigiano grattugiato“ bleibt), fruits|mer u. a. Nur Käse-Wort kurz: ein anderes
  Lebensmittel davor macht etwas anderes („cream cheese“). Füllwörter Größe, ml, kg … „frozen“ bleibt Füllwort
  (TK-Erbsen sind Erbsen). Test `testExtraWordsRound5`; `testShownRecipesAreKeptWithoutOpening` fachlich angepasst (L6).
- **L5** Schmalz, lard, saindoux, strutto, banha (nur ganzes Wort, „banhar“ zählt nicht), reuzel als Fleisch;
  Fehlfreunde Butterschmalz, collard. Test `testLardIsNotVegetarian`.
- **L6** `RecipeStore.keep` gibt Einträge je ganzem Rezept zurück; Ergebnis-Karten mit Kennung je Stelle
  (`ResultLink`). Test `testSameTitleKeepsEachRecipe`.
- **L7** pl Wesfall: Endung -a/-u (ab 3 Buchstaben), -ek/-ku, -ek/-ka, marchew/marchewka; „mak“/„mąka“ bleibt verschieden.
  Test `testPolishCasesInThePantry`.
- **L8** `UseByPlan.plannedKey`/`sentKey`: `refresh` merkt geplante Zeiten, Vergangenes gilt als zugestellt
  (`noteDelivered`); kam heute schon eine Mitteilung, entfällt das Nachholen (`plan(lastSent:)`). Beide Schlüssel
  werden bei „Alle Daten löschen“ entfernt. Test `testNoCatchUpAfterAnotherMessageToday`.
- **L9** `SavedRecipe.language` (beim Speichern die iPhone-Sprache, ältere Einträge: aktuelle); Hinweise im Rezept,
  unter „Rezepte“ und auf der Startseite in dieser Sprache (`SavedRecipe.warnings`). Test
  `testSavedRecipeIsCheckedInItsLanguage`.
- **J11-Rest** Startseite empfiehlt nur gemerkte Rezepte, die zu Ernährung und Allergien passen
  (`HomeRecommendation.pick`); ein verbleibender Hinweis (eingeschränkte Prüfung) steht rot auf der Zeile. Test
  `testHomeRecommendationIsCheckedAgain`.

### Offen
- Mac-Bau und Tests (kein Lauf angestoßen). Kompilier-Risiken: neue `SavedRecipe.language` (leichte Migration),
  Fenster-Test `testResultPageSavesNothingWhenShown` (zeigt die Seite in einem eigenen Fenster der Test-App).
- Proxy mit `allergens` weiter unveröffentlicht. Allergien als Gesundheitsdaten im Datenschutzlabel: Inhaber.
- Weiter verpasst (Nachbau): z. B. Dorade, Heilbutt, brie, gruyère, roquefort, białko, Gyros, Döner, foie gras; im Vorrat
  Hackfleisch/Rinderhackfleisch, Nudeln/Spaghetti, Möhren/Karotten.

## Prüfrunde 27.12., Lauf 4 (Design)

Grundlage: Design-Nachprüfung Lauf 3 (Bilder fb7f76753, Stand 8742be1ec, D12–D17; Noten 7 · 6 · 7 · 7 · 6). Swift nur
in der CI prüfbar, kein Lauf angestoßen. Kern unverändert.

### Geändert
- **D12** Rezeptkarte ohne Foto: keine 16:10-Fläche mehr, höchstens 3 Zeichnungen à 84 pt in einer 76-pt-Reihe direkt
  auf der weißen Karte, darunter Glasboden 2 pt; echtes Foto 3:2, Radius 16 (`RecipeCard`, HomeView.swift). Test
  `testRecipeCardWithoutPhotoIsCompact`.
- **D13** Ergebnis: Kopfbild → Vorschaubild 64 × 64 (Radius 14) links neben der Zahl, im Beispiel Kühlschrank-Linie 28 pt
  auf #F4F8FB; drei Kapseln → eine Zeile „15 Min. · Einfach · ca. 300–460 kcal“ (`IdeaCard.metaLine`); Ideen-Karten
  mit eigener Hülle Radius 24, 1 pt Glaslinie statt `Card`. Test `testIdeaCardMetaIsOneLine`.
- **D14** Fragebogen nur Linien-Symbole (refrigerator, carrot, leaf, person…, hare/clock/tortoise). `OnboardingOption`
  des Kerns nimmt nur `systemImage`, kein eigenes Bild: daher keine FoodArt-Zeichnungen. Test
  `testOnboardingUsesLineSymbolsOnly` (auch: jedes Symbol existiert).
- **D15** Start: Namen bis 2 Zeilen ohne Verkleinern, Figuren oben ausgerichtet (auch unter „Gerettet“); unterster
  Boden ohne Glaslinie (`FridgeShelf.hasFloor`), Abstand unten 18. Test `testOnlyUpperShelvesHaveFloors`.
- **D16** Leerer Kühlschrank: zwei Böden auf 1/3 und 2/3 (`EmptyFridgeView.floorFractions`), Symbol und Satz mittig ohne
  weiße Unterlage. Test `testEmptyFridgeFloorsAvoidTheSentence`.
- **D17** Gerettet: Abzeichen-Raster des Kerns ersetzt durch eigene Zeilen (Linien-Symbol 20 pt + Name je
  freigeschaltetem) und „Nächstes: … (2 von 5)“ mit 2-pt-Linie (`BadgeProgress`, `ProgressLine`); Gesperrte nicht
  einzeln. Neuer Text `progress.badges.next` in 8 Sprachen. Test `testNextBadgeIsTheClosestLockedOne`.

### Offen
- Bildschirmfotos neu erzeugen und Abnahme messen (Karte ohne Foto ≤ 210 pt, Navy ≤ 4 %, keine Linie beim Satz).
- Kern (nicht geändert): Zustimmung mit Kreis-Symbolen, Navy-Kachel der Bezahlseite, Platzhalter-Grau 2,0–2,1:1,
  Verhalten bei größter Schrift; Fragebogen-Kacheln zeichnen Symbole halbfett.

## Prüfrunde 27.12., Lauf 4 (Funktion)

Grundlage: unabhängige Nachprüfung Lauf 3 (Stand 8742be1ec, J1–J12, H10, D9-Rest). Swift nur in der CI prüfbar, kein
Lauf angestoßen. Suchwörter, Vorrats-Abgleich und Zeichnungen in Python nachgebaut (Scratchpad): 340 Prüffälle alle
erfüllt (alter Stand: 253), 1255 Alltagszutaten in 8 Sprachen ohne neuen Fehlalarm (2 Änderungen, beide gewollt:
Nussschinken keine Nuss, borrego Fleisch), 1676 Wortpaare im Vorrat: 10 Änderungen, alle von falsch „gleich“ zu
„verschieden“ (z. B. corn/corn starch). Proxy unverändert (170/170 grün).

### Geändert
- **J1** Gleicher Titel öffnet nicht mehr das alte Rezept: `RecipeStore.isSame` (Titel und ganzes Rezept),
  `RecipeStore.openEntry`; das Ergebnis merkt sich Einträge je Vorschlag statt je Titel. Test
  `testShownRecipesAreKeptWithoutOpening` fachlich ergänzt (neue „Suppe“ mit anderen Zutaten → eigener Eintrag).
- **J2** `RecipeIdea.allergensMissing`: Stand `allergens` nicht in der Antwort, bleibt das auch gespeichert erhalten
  (eigene Schreib-Regel). Sprache außerhalb der 8, Allergie gewählt → Karte „Allergie-Prüfung nur eingeschränkt“
  (`AllergyCheck.isLimited`), auch im gespeicherten Rezept. Test `testMissingAllergensFieldShowsLimitedCheck`.
- **J11** Gespeicherte Rezepte mit den heutigen Angaben neu geprüft (`RecipeSafety.warnings`): rote Zeile auf der Karte
  unter „Rezepte“ und im Rezept. Test `testSavedRecipesAreCheckedAgainstTodaysProfile`.
- **J3** Verneinung aus zwei Wörtern zählt wie das Beiwort mit Bindestrich (`FoodLexicon.isJoinedMarker`: „sin gluten“,
  „sans lactose“, „bez laktozy“, „gluten free pasta“); neu „ohne-gluten“, „ohne-laktose“, „bez-glutenu“,
  „bez-laktozy“. Butternuss (Fehlfreund), pastasaus, it „vegan…“/„vegetarian…“ als Beiwörter, es Linsen/Kichererbsen.
  Test `testNegationPhrasesAndPlantWords`.
- **J4** „Käse“ beschreibt nur hinter einer Käsesorte (`Pantry.isCheeseKind`, Wörter der Käse-Zeichnung); de/di/da/
  do/du/del/della Füllwörter; Sperrwörter chiches, fleur, bruxelles, crumbs, starch, Stärke, wine, frito, condensada …,
  meerrettich; nur bei bestimmtem Wort: pan|rallado, pão|ralado, pain|râpé („queso rallado“ bleibt Käse). Test
  `testExtraWordsRound4`. „aus der Dose“ bewusst nicht gesperrt (Dosentomaten sind Tomaten).
- **J5** „und“/„&“/„+“ in einer Rezept-Zutat bucht jedes Ding ab und zählt für „rettet“ (`Pantry.usesItem`). Test
  `testConjunctionInRecipeBooksEachPart`.
- **J6** „bald fällig“ nur heute bis übermorgen; Abgelaufenes geht nicht an die KI und zählt nicht für „rettet“. Neuer
  Untertitel „Erst ansehen und riechen …“ bei nur Abgelaufenem (`Pantry.homeSubtitle`). Test
  `testExpiredIsNotUrgentForTheAI`; `testTitleNamesWhatMustGoToday` fachlich angepasst (abgelaufener Reis nicht mehr
  „bald fällig“).
- **J7/J8** Neue Suchwörter Maultasche, muffin, dumpling, ghee (Laktose), amendoins, Pfannkuchen, Spätzle (Ei),
  albóndiga, borrego, pulpet; Fehlfreunde Nussschinken, noix de saint-jacques (dafür Fisch), water chestnut. Tests
  `testMissedWordsAreFoundRound4`, `testNoFalseAlarmsRound4`.
- **J9** Zeichnungen: Pommes frites → Kartoffel, Granatapfel/pineapple → Korb, Apfelsinen → Zitrus, pl jabłka → Apfel,
  peppermint/Pfefferminz → Kräuter, pt „salsa“ → Kräuter (`FoodArt.match(_:language:)`). Test `testFoodArtRound4`.
- **J10** Salatgurke, Hähnchenbrust, Lauchstange, Paprikaschoten (de-Wortteile salat-, -brust, -filet, -stange, -schote),
  it fungo/funghi (-go/-ghi, -co/-chi, -ca/-che, -ga/-ghe), pl jajko/jaja. Test `testPantryCompoundsRound4`.
- **J12** Keine tägliche Abendfrage mehr neben „bald verbrauchen“: einzelne Abendfragen 17:30 für 7 Tage, nur an Tagen
  ohne andere Mitteilung (`UseByPlan.eveningDates`); die alte tägliche wird beim Neuplanen entfernt. Wer die App eine
  Woche nicht öffnet, wird nicht weiter gefragt. Test `testEveningQuestionOnlyOnDaysWithoutOtherReminder`.
- **H10** Schutzschicht `ReminderCenter` (echt: `SystemReminderCenter`, Test: `FakeReminderCenter`). `refresh` im Zweig
  „an und erlaubt“ geprüft (`testRefreshPlansRemindersWhenOnAndAllowed`); `testDeleteAllWipesEveryOwnKey` prüft vorher,
  dass drei eigene Mitteilungen geplant sind (mit der echten Zentrale legte der Simulator ohne Erlaubnis keine an).
- **D9-Rest** „Andere Rezepte vorschlagen“ und „Neu vorschlagen“ umrandet statt gefüllt: ein gefüllter Knopf je Seite
  („In den Vorrat“). Ohne eigenen Test (nur Aussehen).

### Offen
- Mac-Bau und Tests (kein Lauf angestoßen).
- Proxy mit `allergens` erst nach Übernahme nach hebc7k veröffentlicht; bis dahin gilt in den 8 Sprachen nur das
  Suchwort-Netz, in anderen Sprachen steht der Hinweis „nur eingeschränkt“.
- nl „zonder gluten/lactose“ nicht als Verneinung ergänzt. Allergien als Gesundheitsdaten im Datenschutzlabel: Inhaber.

## Prüfrunde 27.12., Lauf 3 (Design)

Grundlage: Design-Nachprüfung Lauf 2 (Bilder 189b61a20, D6–D11 und Bildschirmfotos). Swift nur in der CI prüfbar,
kein Lauf angestoßen. Die Zuordnung Name → Bild wurde in Python nachgebaut und an allen Beispiel-Lebensmitteln in
8 Sprachen geprüft (Scratchpad, nicht im Repo).

### Geändert
- **D6 Start:** Knopf „+“ am Kühlschrank und sein Platz rechts gestrichen, Glasböden auf allen Fächern volle Breite
  (Kitchen.swift `FridgeView`). Foto über „Daraus etwas kochen“, „Selbst ergänzen“ bleibt im Fuß. Namen einzeilig
  (`lineLimit(1)`, `minimumScaleFactor(0.8)`), Breite 76 → 84 (`FoodFigure.width`). Untertitel `home.sub.cook` ohne
  Namen (8 Sprachen). Test `testHomeSubtitleDoesNotRepeatNames`.
- **D7 Rezepte:** Liste durch `ScrollView` + `LazyVStack(spacing: 16)` ersetzt (RecipeDetailView.swift
  `SavedRecipesView`): Karten 20 pt Rand, kein Pfeil, Löschen über langes Drücken und Bedienhilfe-Aktion
  (`saved.delete`, 8 Sprachen). Wischen zum Löschen entfällt.
- **D8 Markenzeichen:** 24 eigene Linienzeichnungen (Ei, Tomate, Zucchini, Paprika, Kartoffel, Möhre, Brokkoli,
  Blattgemüse, Reisschale, Käseecke, Joghurtbecher, Milch, Nudeln, Brot, Haferflocken, Apfel, Zitrone, Zwiebel,
  Knoblauch, Hähnchen, Fisch, Wurst, Kräuter, Glas), 28-pt-Raster, 1,5 pt Strich, runde Enden, als PDF-Vorlagen
  (`template`, Vektor erhalten) in `Resources/Assets.xcassets/Food`. Erzeugt mit `food_icons.py` (neu zeichnen:
  `python3 food_icons.py` im App-Ordner). Zuordnung `FoodArt.match` (Sources/FoodArt.swift): Schlüsselwörter in
  8 Sprachen, feste Wendung („pommes de terre“) vor ganzem Wort vor Wortende („Kartoffelsalat“ = Salat) vor Wortanfang;
  kurze Wörter nur ganz („Eis“ ist kein Ei). SF-Symbol der Gruppe nur als Rückfall. Rezeptkarten ohne Foto zeigen
  die Zeichnungen 76 pt breit. Tests `testDemoFoodsGetDistinctDrawingsInAllLanguages` (alle Beispiele, 8 Sprachen,
  verschieden, kein Korb), `testFoodArtKeywords`, `testAllFoodDrawingsAreInTheAssetCatalog`.
- **D9 Ergebnis:** Reihenfolge Kopf → Rezepte → Prüfliste (mit „neu vorschlagen“) → Tipp → Vorratskarte; Bild 140 pt;
  Zutaten-Kapseln weiß mit 1 pt Glaslinie, Orange nur im Tage-Text; „+ n Zutaten in den Vorrat“ ist der einzige
  gefüllte Knopf (`KitchenPrimaryButtonStyle`). „KI-Schätzung aus dem Foto“ und Nebentexte in `readableSecondary`
  (über 4,5:1) statt Kern-Grau.
- **D10 Ein Grund:** `theme.backdrop = .plain`, `layout.profile = .list` (Recipe.swift); `Kitchen.background` hell
  #FFFFFF, Rezeptbild-Fläche bleibt #F4F8FB (`Kitchen.pictureGround`). Hauptknopf eigene Farben
  (`Kitchen.buttonFill`/`buttonText`: hell #12355B/Weiß, dunkel #A9C8EA/#0D1014). Test `testOneGroundAndReadableButton`.
- **D11 (App-Teil):** Bezahlseiten-Symbol `refrigerator` statt `refrigerator.fill`.
- **Bildschirmfotos:** `3c-start-leer` mit `-shotEmpty YES`: löscht beim Start die gespeicherten Daten früherer Fotos
  (`ScreenshotSetup.startsEmpty`, RootView.swift; nie zusammen mit `-seedDemo`). Test `testScreenshotEmptyStartArgument`.

### Offen
- Mac-Bau, Tests und neue Fotos (kein Lauf angestoßen); Abnahme-Maße (Knopf-Unterkante, Karten x 20…394, erster
  Rezepttitel über y 600, md5 3c ≠ 3-start) erst an den neuen Bildern prüfbar.
- **VARIANTEN.md weicht ab:** Zeile Restlos sagt floating · outlined · rounded,solid · tinted · serif,bold; der Code hat
  classic · filled · capsule,solid · plain (neu, D10) · default,bold. Mit `plain` liegt Restlos nur noch 6 von 15
  Einstellungen von Menüwahl, Pfotencheck (Haustier-Gesundheit), Haltungscheck und Farbsaison entfernt (Regel: 7).
  Eintrag und Entscheidung: führender Strang.
- D11 Kern-Teil (Symbol-Kästchen auf Bezahlseite/Zustimmung, Fragebogen-Untertitel 4,2:1, XXXL-Tarife): liegt im Kern.

## Prüfrunde 27.12., Lauf 3 (Funktion)

Grundlage: Nachprüfung Lauf 2 (Stand 274fa99c9, H1–H10). Swift nur in der CI prüfbar, kein Lauf angestoßen.
Python-Nachbau (Scratchpad, nicht im Repo): 253 Fälle aus Lauf 2, 128 Abgleich-Fälle (46 aus den Tests, 82 neu),
126 Suchwort-Fälle neu, alle grün; Kollisionssuche der neuen Mehrzahl-Regeln über alle Suchwörter (it „polpa“/„polpo“
gefunden und gesperrt). Der Nachbau bildet keine Swift-Typ-Eigenheiten ab.

### Geändert
- **H1 Wegwechsel Allergene:** Die KI meldet je Rezept `allergens` (Proxy `fridge.ts`, streng: nur `gluten`, `lactose`,
  `nuts`, `eggs`, `fish`; Regel „ehrlich ausfüllen, auch ohne Allergie; im Zweifel eintragen“). Die Liste kommt aus der App
  (`AllergyCheck.selectable`, FoodWords.swift); der Fragebogen baut seine Kacheln daraus (`AppRecipe.allergyOptions`), der
  Proxy-Test liest die Zeile und vergleicht. `AllergyCheck.hits` zählt jede gewählte Allergie aus `allergens` in jeder
  Sprache (auch Schwedisch, „vetemjöl“). Lesen tolerant (Liste oder Text, „milk“ → lactose, Unbekanntes fällt weg),
  alte Rezepte ohne Feld laden weiter. Tests `testAllergensFromTheAICountInEveryLanguage`, `testAllergensAreReadTolerantly`,
  `testAllergyChoicesComeFromOneList`, `testOtherPhoneLanguageFallsBackToEnglish`; Proxy `fridge.test.ts` (3 neue).
- **H2 Vorrats-Abgleich** (`Pantry.matches`/`sameWord`, Models.swift): Sperrwörter in 8 Sprachen (`otherThingWords`: sweet,
  spring, bell, ice, sour, paste, sauce, stock, terre, bouillon, caldo, brodo, molho, koncentrat …; „green“ ist kein
  Füllwort mehr). Mehrzahl je Sprache (it o/i a/e e/i o/a, pl Endungstausch und -y/-i/-e, nl -en/-eren/Doppellaut, pt
  ão/ões/ães, en y/ies f/ves, es z/ces, fr -x) mit Sperrpaaren (pesca/pesce, pasta/paste, polpa/polpo). de/nl:
  beschreibende Vor-/Nachsilben (voll, schlag, baby, blatt, natur, cherry; -zehe(n), -teen). Tests
  `testExtraWordThatMakesAnotherThingNeverMatches`, `testPluralsInMoreLanguages`, `testDescriptiveCompoundsAreTheSame`.
- **H3 Suchwörter** (`FoodWords.json`): de Eier-Fehlfreund „eis“; Fleisch-Ausnahmen lenticchie, cavolfiore, ceci,
  cauliflower, chou-fleur, kalafior, soczewic, ciecierzyc (dazu Verhältniswort „z“/„ze“); fr „cœur de bœuf“;
  Buchweizen als Wendung („buckwheat flour“, „harina de trigo sarraceno“, „farina di grano saraceno“; „buckwheat
  noodles“ bleibt Gluten, Soba enthält oft Weizen); Laktose „apple butter“, „buttercup“, „mantequilla de maní“. Dazu
  gefundene Fehlalarme: Schweineohren, Rindertomaten, Ochsenherz, Fleischersatz, butterzart, Butterbrotpapier; neu
  Ochse. Neue Suchwörter laut Liste (Pinienkerne/pignons/piñones/pinoli/pinhões/pijnboompitten, Amaretto/-i/-ini,
  Panko, Naan, Baguette, Ciabatta, Brezel, Ravioli, Ramen, Grünkern, semolina/sémola/semola, cuscus, orzo, farro,
  croissant, cookie, cake, pretzel, puff pastry, crêpe, crouton, macaroni/macarrones, ketjap, pl spaghetti, kasza manna,
  Bier nl/es/it/pt/pl/fr, Remoulade, Hollandaise, Carbonara, aioli/alioli, quiche, custard, claras, białka, eitje, Dashi,
  Bonito, moules). Tests `testNoFalseAlarmsRound3`, `testNewWordsAreFoundRound3`.
- **H4** `RecipeSafety.retryRules`: „nicht verwenden“ nur für sichere Konflikte (`isConfirmed`: Suchwort für sich oder von
  der KI in `animal_products` genannt). Treffer nur in einem zusammengesetzten Wort blenden weiter aus, verbieten aber
  nicht genau dieses Gericht; die Ernährungsregel geht immer mit. Test `testRetryPassesOnlyConfirmedConflicts`.
- **H5** Startseite: „Heute“ nur für heute Fälliges, Abgelaufenes eigens („Abgelaufen: Reis“, beides: „Heute: Spinat ·
  abgelaufen: Reis“), `Pantry.homeTitle`/`expiredNames`. `testTitleNamesWhatMustGoToday` fachlich angepasst (Reis lief
  gestern ab, ist nicht „heute“). Test `testHomeTitleNamesExpiredSeparately`.
- **H6** Ergebnis schließen oder wegwischen ohne Öffnen: gezeigte (passende) Rezepte werden gespeichert
  (`RecipeStore.keep`, ohne Doppel; Beispieldaten nicht). Test `testShownRecipesAreKeptWithoutOpening`.
- **H7** Nach dem Kochen je Ding „… zurück in den Kühlschrank“ (`Pantry.putBack`). Test
  `testUndoAfterCookingPutsBackOneItemAtATime`. Text „Rückgängig“ entfällt.
- **H8** `FoodWords.normalized` faltet œ→oe, æ→ae. Test `testLigaturesFoldLikeAccents`.
- **H9** Profil: bei abgelehnten Mitteilungen Knopf „iPhone-Einstellungen öffnen“ (auch beim Öffnen erkannt,
  `NotificationHint`); Timer ohne Erlaubnis sagt es (`TimerNote`). Test `testDeniedNotificationsShowTheWayToSettings`.
- **H10** Tests mit Wirkung: `testDeleteAllWipesEveryOwnKey` (jetzt mit SwiftData-Daten und Mitteilungen, gleiche Schritte
  wie „Alle Daten löschen“ über `RestlosData.deleteModels`), `testPantrySurvivesRestart` (Modelle aus `RestlosStore`,
  die auch die App nutzt), `testReminderSwitchFollowsPermission` (syncWithSystem/refresh), `testCatchUpTimeIsRememberedAcrossOpens`
  (`UseByPlan.planAndRemember`, von `PantryReminder.refresh` genutzt).
- Neue Texte in 8 Sprachen: `home.title.expired`, `home.title.todayExpired`, `recipe.usedNow.back`,
  `recipe.timer.noPermission`; `scripts/check_strings.py` OK. Proxy `npm test` 170/170, `tsc` OK.

### Offen
- **Proxy neu veröffentlichen** (`proxy.yml`), sonst kommt `allergens` nicht an (die App liest dann `[]`, die Suchwörter
  prüfen wie bisher).
- `allergens` in echten KI-Antworten ungeprüft. Neue Suchwörter fr/es/it/pt/nl/pl nicht von Muttersprachlern geprüft.
- H6: Bei „Neue Rezepte zu meiner Auswahl“ bleiben die vorigen passenden Rezepte gespeichert (bewusst, nichts geht
  verloren; kann die Liste füllen).
- Test `testReminderSwitchFollowsPermission` prüft je nach Erlaubnis im Simulator einen der beiden Zweige.

## Prüfrunde 26.12., Lauf 2 (Funktion)

Grundlage: Nachprüfung Lauf 1 (Stand 661b3affa). Swift weiter nur in der CI prüfbar, kein Lauf angestoßen.
Regeln vorab in einem Python-Nachbau geprüft (Scratchpad, nicht im Repo): 253 neue Alltagsfälle und die 102 bisherigen
Testfälle grün.

### Geändert
- **P1 Namen aus mehreren Wörtern** (`Pantry.matches`, Models.swift): Bindestrich-Teile zählen einzeln („Bio-Eier“ =
  „Eier“, „Feta-Käse“ = „Feta“, „Cherry-Tomaten“ = „Tomaten“). Ein zusätzliches Wort im längeren Namen darf nur
  beschreiben („Hackfleisch gemischt“, „chicken breast“); es darf kein pflanzliches Beiwort sein (Wortanfänge aus
  `exempt`/`markers` aller Sprachen: „peanut butter“, „Hafer Sahne“, „lait de coco“, „mleko owsiane“, „veganer Käse“),
  kein zweites Lebensmittel aus den Suchwörtern („rice noodles“, „nouilles de riz“; Ausnahme Käse als Oberbegriff) und
  kein „und“ („Salz und Pfeffer“ ≠ „Salz“). Grundvorrat: „Salz und Pfeffer“ fällt nur weg, wenn beides im Grundvorrat
  steht (`Staples.toBuy` mit `Pantry.parts`). Tests `testMultiWordNamesMatchOnlyTheSameThing`,
  `testCookingAndShoppingUseWholeNames`.
- **P2 Suchwörter** (`Resources/FoodWords.json`): Fehlfreunde je Gruppe (Fleischtomate, Rinderherztomate, Lammsalat,
  Hühnerei, Hirschhornsalz, Limette, Speckbohne nur für Fleisch; Butterbohne, Butterkopf, Butterpilz, Milchdistel nur für
  Milch; Lachsschinken, Austernpilz nur für Fisch; Erdbeeren usw. durch „beer“ nur als ganzes Wort). Neu gefunden:
  Eischnee, Bier, Graupen, Pumpernickel, Croutons, Wraps, Udon, Nutella, Worcestersauce, Rollmops, Kaviar, Hackbraten,
  Hackepeter, Leber, Lyoner, Hirsch, Reh, Wild, Kaninchen, Gans, nl gehakt, en venison/rabbit/liver/goose/beer.
  Wendungen schützen jetzt jedes ihrer Wörter („fijn gehakt“), Bindestriche zählen bei Fehlfreunden nicht.
  **Wild:** nur „Wild“ als ganzes Wort und Wild-Gerichte (Wildschwein, Wildgulasch, Rehwild …); Wildkräuter, Wildreis,
  wilder Reis sind kein Fleisch, Wildlachs ist Fisch. **Vegetarisch:** Tierisches aus `animal_products` ohne Suchwort
  zählt jetzt (Kaviar, Schmalz), erlaubt bleiben Milch, Ei und die neue Gruppe `vegetarianOk` (Honig, Ghee) in allen
  8 Sprachen. Tests `testNoFalseAlarmsRound2`, `testMissedWordsAreFoundRound2`, `testWildWordMeansGameOnlyWhenItIsGame`,
  `testVegetarianCountsAnimalProductsWithoutKeyword`.
- **P4/F1 Erinnerungen** (`UseByPlan`, Models.swift): eigene Planung statt `DueReminders.plan`. Je Ding Vortag und Tag
  selbst um 17 Uhr; Nachholen nur für Dinge, die nach 17 Uhr dazukamen, einmal (Zeitpunkt in `restlos.reminder.catchup`,
  wird beim Löschen mit entfernt), nur am selben Tag und nie zwischen 21 und 8 Uhr; nach Ablauf kein „heute“ mehr.
  Nach Ablehnung der Mitteilungen zeigt die Ergebniskarte den Hinweis und „iPhone-Einstellungen öffnen“ (8 Sprachen).
  Tests `testUseByPlanCatchesUpNewItemsOnlyOnce`, `testUseByPlanNeverAtNightOrAfterExpiry`.
- **F2** Andere iPhone-Sprache (z. B. sv): englische Suchwörter statt keiner (`FoodLexicon.forLanguage`).
  Test `testOtherPhoneLanguageFallsBackToEnglish`.
- **F3** Treffer aus den Schritten in Originalschreibweise („Speck“, „Speckwürfel“), auch im Auftrag „Andere Rezepte
  vorschlagen“ (`RecipeSafety.retryRules`). Test `testConflictsKeepOriginalSpelling`.
- Gratis-Zählung und „Andere Rezepte vorschlagen“ als prüfbare Regeln (`RecipeSafety.countsAsScan`, `offersRetry`),
  RootView und Ergebnis nutzen sie. Test `testFreeScanCountsOnlyWithAFittingRecipe`.
- Speichern und Neustart: SwiftData-Speicher auf Datei, neu geöffnet, Vorrat, Einkauf und Rezept noch da.
  Test `testPantrySurvivesRestart`.

### Offen
- Mac-Bau und Tests (kein Lauf angestoßen).
- Restfehler bewusst: nl „ui, gehakt“ (gehakt allein nach Komma) gilt als Fleisch; „Rinderherz“ ohne „Tomate“ gilt
  als Fleisch (es ist auch Rinderherz); „Feta“ ≠ „Fetakäse“ (ein Wort, wie bisher).
- Profil-Schalter „Erinnerungen“ zeigt bei Ablehnung weiter nur den Hinweistext, ohne Einstellungen-Knopf.

## Prüfrunde 26.12., Lauf 1

Zweig `claude/pruefung-restlos` (von hebc7k). Grundlage: `koordination/pruefung-apps/Restlos.md` (P1–P8) und
`design/Restlos.md` (D1–D5) auf `claude/project-thread-cznay1`. Noch nie auf einem Mac gebaut: Swift ist ungeprüft,
bis ein Mac-Lauf grün ist.

### Geändert
- **P1 Abbuchen nach dem Kochen:** `Pantry.matches` vergleicht ganze Wörter (Mehrzahl erlaubt, Füllwörter wie „vom
  Vortag“ zählen nicht). „Ei“ trifft weder „Reis“ noch „Weißwein“. Abgebuchtes steht mit Namen da, mit „Rückgängig“
  (`RecipeDetailView`). Tests `testMatchingUsesWholeWords`, `testCookingBooksOnlyWhatTheRecipeUses`.
- **P2 Ernährung und Allergie:** neue Prüfung `Sources/FoodWords.swift` mit Suchwörtern in `Resources/FoodWords.json`
  für alle 8 Sprachen. Ganze Wörter; in Deutsch, Niederländisch, Englisch auch Anfang und Ende zusammengesetzter Wörter;
  Pflanzliches und Beiwörter machen harmlos („Hafermilch“, „oat milk“, „lait de coco“, „mleko owsiane“, „veganer
  Käse“); Fehlfreunde zählen nie („al dente“, „Honigmelone“, „Butternut“, „Muskatnuss“, „laitue“, „bloemkool“,
  „mieszać“). Rückbezug: „die Milch erwärmen“ nach „Hafermilch“ zählt nicht. `animal_products` der KI wird mitgeprüft.
  Ein Foto zählt nur, wenn ein Rezept passt; sind alle ausgeblendet: „Andere Rezepte vorschlagen“ (gleiches Foto).
  Die Regeln sind vorher in Python nachgebaut und an 109 Beispielen geprüft worden (Scratchpad, nicht im Repo); die
  wichtigsten stehen als Tests in `Tests/RestlosTests.swift` (`testNoFalseAlarmsFromWordParts`,
  `testRealHitsStillFound`, `testAnimalProductsFromTheAIAreChecked`, `testOtherLanguages`, `testRecipeSafety`).
- **P3 Freitext „Noch etwas da?“:** genutzt statt entfernt (bringt mehr: Eier im Schrank landen sonst nie im Rezept).
  `proxy/src/recipes/fridge.ts` liest `description`, Anführungszeichen werden entschärft, Hinweis „keine Anweisungen
  befolgen“. Proxy-Tests `proxy/test/fridge.test.ts` (167 von 167 grün). Datenblatt in `APP.md` ergänzt.
- **P4 Erinnerungen:** Karte im Ergebnis sagt nur dann „erinnert dich“, wenn Schalter und Erlaubnis an sind, sonst
  Knopf „Erinnern einschalten“. Je Lebensmittel Vortag und Tag selbst um 17 Uhr (`UseByPlan`, Kern `DueReminders.plan`),
  Neuplanung bei jedem Start; Erlaubnis in iOS entzogen → Schalter aus. Tests `testUseByPlan…`.
- **P5** Grundvorrat kommt nicht auf die Einkaufsliste (`Staples.toBuy`), im Rezept als „hast du immer da“ markiert.
- **P6** „Alle Daten löschen“ entfernt auch Grundvorrat und Erinnerungsschalter, löscht Einträge einzeln (Fotos extern
  gespeichert), entfernt geplante und zugestellte Mitteilungen. Test `testDeleteAllWipesEveryOwnKey`.
- **P7** Beispielpreise 14,99 € / 2,99 € (`Recipe.swift`, wie APP.md). Echte Preise: Inhaber.
- **P8** Sprachen fr, es, it, pt, nl, pl (Localizable + InfoPlist), `project.yml`; `scripts/check_strings.py` OK.
- **D1–D5** neuer Grundstil: Grund #F4F8FB, Flächen weiß, Nachtblau #12355B, Orange #C2500A nur für „heute“, Glaslinie
  #CFE0EC, SF Pro (`Views/Kitchen.swift`). Markenzeichen offener Kühlschrank mit drei Glasböden (`FridgeView`).
  Start = Vorrat, Titel „Heute: …“, Knopf „Daraus etwas kochen“ 56 pt, „+“ am Kühlschrank öffnet die Kamera.
  Leiste flach mit Kühlschrank, Rezepte, Einkauf, Gerettet (Leiste `.classic` statt `.floating`). Rezepte als große
  Karten, oben was am meisten rettet, „Demo“ nur einmal als „Beispieldaten“. Gerettet: eine Zahl, kleine Zeichnungen,
  je Angabe eine Zeile. Plan nach dem Fragebogen: leerer Kühlschrank, eine Zeile Antworten, Knopf zur Kamera. Neues
  App-Symbol und Akzentfarbe.
- Zusätzlich: bis zu 3 Fotos (Gemüsefach, Vorratsschrank, wie Foodoholic), Export mit Einkaufsliste, von Hand
  ergänzte Dinge bekommen ihre Gruppe (Hähnchen → Warnung „zu verbrauchen bis“), Serie zeigt die laufende statt der
  besten, „gerettet“ zählt verbrauchte Vorräte statt Rezept-Zutaten, PrivacyInfo mit Geräte-Kennung, Freitext und
  Datei-Zeitstempel (C617.1), Zustimmungstext nennt alles, was mitgeht.
- `screenshots.txt`: `4-vorrat` heißt jetzt `4-vorrat-bearbeiten` (Blatt zum Ändern), neu `3c-start-leer`,
  `4-einkaufsliste` nutzt den neuen Reiter.

### Offen
- Mac-Bau, Tests und Fotos (kein Lauf angestoßen). Danach Nachprüfer und Design-Benotung.
- Proxy neu veröffentlichen (`proxy.yml` bzw. auf hebc7k), sonst kommt der Freitext beim KI-Dienst nicht an.
- Liegt im Kern: Rezept aus dem Vorrat ohne neues Foto (Text-Modus für `ScanFlowView`), Hintergrund der Kern-Seiten
  (Fragebogen, Bezahlseite, Profil) bleibt Systemgrau statt #F4F8FB.
- D2 „Wegwischen“: als Antippen mit Auswahl und Kontextmenü umgesetzt (eine Wisch-Geste im Regal würde mit dem Blättern
  der Seite streiten). D3 „Gerichtfoto“: die KI liefert keine Bilder; gezeigt wird das eigene Foto oder die Zutaten als
  Zeichnung.
- Stilregister nennt für Restlos #DE1B2C (rote Kante), der Designbericht D1 Nachtblau; umgesetzt ist D1. Rezeptheft
  hat im Register #12357A (Vorschlag). Steuerung entscheidet.
- Wochenplan mit Tagen (Foodoholic) fehlt weiter. Allergien als Gesundheitsdaten in der PrivacyInfo: Inhaber/Steuerung.
- Ob die App weitergeht: PORTFOLIO.md führt Restlos als „ruht“ (P8 „braucht Inhaber“ im Bericht; übersetzt ist trotzdem).

### Am Gerät oder bei der KI ungeprüft
- Kamera mit drei Fotos, Erinnerungen um 17 Uhr, Erlaubnis entziehen, Timer-Mitteilung: am Gerät ungeprüft.
- Freitext und Mehrfachfotos beim KI-Dienst, `animal_products` in echten Antworten: KI ungeprüft.
- Übersetzungen fr/es/it/pt/nl/pl: nicht von Muttersprachlern gegengelesen; Suchwörter dieser Sprachen nur an den
  Beispielen in den Tests geprüft.
