# Bauplan Habgut, nach Wirkung
Pfade unter `Apps/Habgut/Sources`. Maße in pt bei 393 × 852. Neue Texte in allen 8 Sprachen über `tools/texte.py`, hier de / en. Nichts davon ist gebaut oder am Gerät geprüft.

**Nach Prüfung 1 geändert, die Bilder gelten:** 01 Bild bis 460, Feld „Fernseher weg“. 03 Haken-Kreis 28 (Tippfläche 44) statt „dabei/offen“, Tippen auf den Text öffnet Details, Textknopf „Alle 7“, Satz „Hake ab, was stimmt. Ohne Haken kommt es nicht in die Liste.“ 05 Fotoausschnitt 64 × 64, Radius 10, Modellbild nur ohne Foto. 06 „bleiben dir 2 Raumfotos“. 07 Raumnamen 40, Knopf rollt mit. 08 Fernseher mit hellerer Fläche (eigenes dunkles Bild). 09 leerer Raum „nicht erfasst“. 10 Balken 12 pt statt Möbelreihen, Hauptknopf „Liste als PDF“, „Schaden melden“ als Zeile. 11 ohne Tür.

## 1. Modell statt Linien: `Plan.swift`
- Bilder: `meister/quelle/bild/<stück>.png` (200 Pixel je Meter, durchsichtig, mit Schatten) und `<stück>-frei.png` (ohne Schatten, für Listen) in `Assets.xcassets`; `masse.json` = [links, oben, Breite, Höhe] in Metern ab Bodenmitte des Stücks. `objekt.json` = nur das Stück.
- Projektion: x·s, Tiefe·0,743·s, Höhe·0,669·s. Raum: Wandhöhe 2,0 m, Tiefe 3,4 m. s = (353 − 4·(n+1)) / Summe der Raumbreiten je Reihe. Rückwand und Boden sind Rechtecke, Mauer 4 pt oben und seitlich, vorn offen. Reihenabstand 10, Sockel 44: Name 15 halbfett, Wert 13.
- Breiten je Raumart: living 5,2 · bedroom 4,8 · kids 4,4 · office 4,0 · kitchen/basement/garage 3,6 bis 4,4 · bathroom 2,8 · hallway 2,4. `PlanLayout.rows` bleibt.
- Leerer Raum: Fläche w0/f0, Kreis 42 mit Plus. In der Schadensakte ohne Plus.
- `FurnitureShape` und Schraffur in `PlanPainter` entfallen. Reihenfolge: hinten nach vorn (Wandstück, Teppich, Rest nach Tiefe). Höchstens 7 Stücke je Raum, die teuersten; Bücher erscheinen im Regal.
- Plätze: `spotX` der Sache bestimmt die Reihenfolge links nach rechts, Überschneidungen werden auseinandergeschoben. Ohne `spotX` feste Plätze je Form. Dafür `Item.spotX: Int?`, `Item.shapeRaw: String?` neu (beide freiwillig, in `Backup.swift` mitnehmen, alte Sicherung muss lesbar bleiben).
- Form: neues Feld `shape` in `proxy/src/recipes/inventory.ts` (sofa, table, dining_table, shelf, tv, lamp, rug, bed, wardrobe, desk, laptop, dresser, stove, jewelry, books, other). In `DetectedItem` freiwillig. Fehlt es, gilt die heutige Zuordnung über `category`. `other` = Kommode. Datenblatt in `APP.md` ergänzen (nur Rückgabe, nichts geht zusätzlich hinaus).

## 2. Schadensakte: `Views/ClaimView.swift`
- Betroffene Stücke als rote Form: Bild als Maske, Fläche hitbg, Kontur hit 1,1. Unter dem Raum ein Name bei genau einer Sache, sonst „3 von 7 weg“. Bei Wasser/Feuer „betroffen“ statt „weg“, Titel „Das ist betroffen“.
- Reihenfolge: Titel 34, Ursache und Tag (antippbar zum Ändern), Wohnung, Summe, nächster Schritt, darunter gerollt: alle Schritte, Nummern, Akte schließen. Fuß: „Schadensliste als PDF“.
- `claim.gone.title` „Das ist weg“ / “This is gone”; `claim.hit.title` „Das ist betroffen“ / “This is affected”; `claim.gone.one` „%@ weg“ / “%@ gone”; `claim.gone.count` „%1$@ von %2$@ weg“ / “%1$@ of %2$@ gone”; `claim.next` „Als Nächstes: %@“ / “Next: %@”; `claim.step` „Schritt %1$@ von %2$@“ / “Step %1$@ of %2$@”.

## 3. Foto prüfen: `Views/RoomResultView.swift`
- Foto randlos 393 × 314. Titel 25 bei y 326, rechts daneben Raumwahl (15 halbfett, `chevron.up.chevron.down`). Zeilen 50, Name 16, Wert 14, rechts „dabei“ / „offen“ und Pfeil für Einzelheiten (Tippfläche 44, übriger Teil der Zeile wählt an und ab).
- Vorauswahl bleibt nur „sicher“ (Messlatte Nr. 37). Alle an: „Alle 7 übernehmen“. Mehr als 7 Sachen: Liste rollt.
- `result.sub` „%d sind sicher erkannt. Tippe an, was noch stimmt.“ / “%d are certain. Tap whatever else is right.”; `result.in` „dabei“ / “added”; `result.open` „offen“ / “open”; `result.save` „%1$@ von %2$@ übernehmen“ / “Add %1$@ of %2$@”; `result.save.all` „Alle %d übernehmen“ / “Add all %d”.
- Darunter gerollt bleiben `missedHint`, `result.honest`, „Neues Foto machen“.

## 4. Neu: Raum erfasst (`Views/RoomDoneView.swift`), nach `save()` in `RootView`
- Raum randlos ab y 92, s = 393/Breite, darüber Wandfarbe. Titel 34 bei 404, Betrag 41. Zeile Beleg nur, wenn `NextStep.receiptItems` etwas liefert. Knopf „Nächsten Raum fotografieren“, darunter „Zum Grundriss“ (44 hoch).
- `done.title` „%@ ist erfasst.“ / “%@ is on your list.” (ohne „Dein“, wegen eigener Raumnamen); `done.next` „Nächsten Raum fotografieren“ / “Photograph the next room”; `done.home` „Zum Grundriss“ / “Go to floor plan”. Wahl per Knopf, nie automatisch Bezahlseite.

## 5. Zuhause: `Views/HomeView.swift`
- Kopf 15 / 41 / 15 ab y 62, Wohnung ab 166, eine Zeile, Knopf 54 über der Leiste. Ab fünf Räumen rollt die Seite, der Knopf bleibt im Fuß.
- Knopf nennt den ersten leeren Raum und übergibt ihn (`onScan(room)`), sonst `scan.button`. `home.scan.room` „%@ fotografieren“ / “Photograph: %@”.
- `home.value.about` „Deine Sachen kosten neu etwa“ / “Your things cost about this new”; `home.things` „%1$@ in %2$@ von %3$@ Räumen“ / “%1$@ in %2$@ of %3$@ rooms”; `home.check` „%d Werte sind noch unsicher“ / “%d values are still uncertain”, darunter bis zu drei Namen.
- Offene Schadensakte steht rot an erster Stelle, dann Garantie, dann nächster Schritt; „Räume ändern“ wandert ans Ende der Seite.
- Größte Schrift: Wohnung ohne Sockel bleibt sichtbar (Räume weiter antippbar), Räume darunter als Text 53. Knopf zweizeilig, 34, 88 hoch.

## 6. Übrige Seiten
- `RootView`/Einstieg (`onboardingHero`): Wohnzimmer mit roter Lücke „Fernseher“. `q.welcome.title` „Weißt du noch, was alles da war?“ / “Would you remember everything you had?”; `q.welcome.sub` „Ein Foto je Raum, und Habgut schreibt die Liste, die deine Hausratversicherung nach einem Schaden sehen will.“ / “One photo per room, and Habgut writes the list your home insurer asks for after a loss.”; `q.welcome.start` „Räume auswählen“ / “Choose rooms”.
- `RoomsView`: Titel „12 Sachen“, Suche als runder Knopf 44 (Filter in derselben Ansicht), Zeile 78 mit Stück 70 × 58, rechts „Beleg“ oder „unsicher“. Eigenes Foto erst in der Sache (`ItemEditView`).
- `Recipe.swift` `paywall`: `headline` „Jeden Raum per Foto erfassen“ / “Capture every room by photo”; `sub` „So viele Raumfotos, wie du willst.“ / “As many room photos as you like.”; `example` „Beispiel Wohnzimmer: ein Foto, 7 Sachen, neu etwa 2.500 bis 4.300 €.“ / “Example living room: one photo, 7 things, about €2,500 to €4,300 new.” `paywallHero` = Wohnzimmer und Küche eingerichtet. Abbuchungstext direkt über den Knopf; Tag und Preise kommen aus dem Store, im Kern-Aufbau `.calm` braucht das eine eigene Ausführung.
- `CheckView`: `ShareBar` entfällt, stattdessen zwei Reihen mit den bis zu 12 teuersten Stücken (52 pt je Meter). Summe antippbar zum Ändern. Wertsachen, Tabelle, ZIP und Sicherung darunter gerollt. `check.claim` „Schadensakte öffnen“ / “Open claim file”.
- `ProfileScreen`: Haustür oben (Höhe 178), dann Liste. Abo verwalten, Käufe wiederherstellen, Impressum und Rechtliches bleiben darunter vollständig.

## 7. Farben `Tone` (hell / dunkel)
bg FFFFFF / 0B0F15 · soft F2F5F9 / 161D27 · ink 0F1E2E / EDF2F8 · mute 56657A / A2B0C2 · line E3E9F1 / 222C39 · Akzent und Mauer 1F4E8C / 8FB6EA · Wand DDE6F1 / 263649 · Boden F0F4F9 / 182230 · leer F7F9FB und F2F5F9 / 111821 und 141C26 · hit C22F25 / FF9A8F · hitbg F9CFCA / 4A2422. Knopf 54, Pille; Kopfknopf 44 rund; Rand 20.

## 8. Beispieldaten und Prüfung
- `ScreenshotSupport.seedIfRequested`: Bett 700/1.200, Kommode 500/950 ins Schlafzimmer; `DemoInventory.json` und Foto nach `daten.md`.
- Tests ergänzen: Platzrechnung ohne Überschneidung, alte Sicherung ohne `shape`, Knopfzahl gleich Auswahl. Bestehende Tests bleiben; Texte mit geändertem Schlüssel dort nachziehen.
