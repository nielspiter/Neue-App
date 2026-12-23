# Boerse (Belego): Ergebnis Runde 5

- Zweig `claude/boerse-leitbild` · Commit `fa80345a5293fca8eb295e9b58abb9837e077fb8`
- Bau und Tests: Lauf 51263478307 (Endstand, mehrere Anläufe ohne Mac), grün, 68 Tests, 0 Fehler. Davor 51253972790 (Commit 1cffc4623), ebenfalls grün.
- Fotos: 51254129684 (volle Serie, vorletzter Commit) und 51267973207 (Auswahl, Endstand), beide grün. `docs/screenshots/` auf `claude/pruef-boerse`.
- Zwei Mac-Runden statt einer: Auf den ersten Fotos verschwand hinter dem Blatt der ganze Depotwert, und der Strich wirkte auf kleiner Schrift wie eine Unterstreichung.
- Nicht auf einem iPhone geprüft.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O1 „Aus 16 Belegen“ | umgesetzt | `DepotView.quellen`: nur Belege, aus denen der heutige Bestand entstand; „und eigenen Eingaben“ auch bei selbst eingetragenem Kurs; Test `testDepotSourceCountsOnlySlipsBehindTheHoldings` (gemischtes Depot); Foto 3-depot: „Aus 9 Belegen und eigenen Eingaben“ | – |
| D1 Menüleiste | umgesetzt | vorhandene Leistenform `quiet` des Kerns, Kern nicht geändert; kurze Fondsnamen (Test `testShortNamesKeepTheShareClass`); Fotos 3-depot, dunkel, 3e | Knopf ist ein gerundetes Rechteck statt Kreis |
| D2 ein Textmarker | teilweise | ein Strich ohne Rand überall, je Bild nur einer; Test `testMarkerIsASlantedStroke`; Fotos 3-depot, 3b, 3c, dunkel, 6-wissen | Ab iOS 18 wächst das Blatt aus dem Strich, dort wird er in 0,45 s neu gezogen. Ein einzelner Strich, der sichtbar frei hinüberfliegt, ist es nicht. Kein Zwischenbild, Bewegung nur am Gerät prüfbar |
| D3 zweites Bild | umgesetzt | dritter Weg statt Schritte 1–3: Beleg, Linie, Depotzeile; Foto 2-startplan | Allianz statt Vanguard, weil 296,05 € je Stück nicht zum Vanguard-Kurs passt. Ein kurzer Satz „Foto oder PDF genügt“ ersetzt die Schritte |
| D4 leeres Depot | umgesetzt | leerer Beleg mit Marker; Foto 2c-leer | – |
| D5 Position | umgesetzt | Wert, Stück, Käufe, zuletzt „Was ist das?“ mit „Mehr“; Kurs und Gebühr im Beleg; Foto 3e: drei Käufe ganz sichtbar | „Mehr“ aufgeklappt auf keinem Foto |
| D6 große Schrift, Kleingedrucktes | umgesetzt | Steuerhinweis hinter „So gerechnet“; Fotos 7-ich, 10-ich | iOS trennt „Freistellungsauf-trag“ (richtig, mit Bindestrich), nicht an der hinterlegten Stelle „Freistellungs-auftrag“. Blatt hinter „So gerechnet“ auf keinem Foto |
| Vorbereitete Nachbesserung | überflüssig | Der Strich liegt jetzt ganz auf dem Papier, die Kante kann nicht mehr durchscheinen | – |
| 5-ausschuettungen | wieder da | Foto aus 51254129684 gefüllt | – |

## Weißes Foto 10-ich-groesste-schrift (Lauf 51267973207), gemessen
```
Leeres Bildschirmfoto Boerse-10-ich-groesste-schrift (-shotStage 2 -seedDemo YES -startTab ich -UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL): App läuft, Ansicht bleibt leer
Leeres Foto Boerse-10-ich-groesste-schrift: Rechenlast der App (Prozent, Laufzeit):  32.8   0:04.18
1064 Thread_42401   DispatchQueue_1: com.apple.main-thread  (serial)
… 1064 __CFRunLoopRun … 1064 mach_msg2_trap (in libsystem_kernel.dylib)
Boerse-10-ich-groesste-schrift: nach frischem Start gefüllt
```
Schluss: In allen 1064 Proben wartet der Hauptfaden in der Ereignisschleife, genau wie bei Startbahn. In diesem Moment lief keine Endlosschleife der Ansicht und kein wartender Schlüsselbund-Zugriff. Das passt zu einem Aussetzer der Anzeige im Simulator; bewiesen ist die Ursache damit nicht.

## Offen
- Braucht Inhaber: P1 echte Belege. Nur am Gerät: echte Belege, Weg des Strichs in den Beleg, auch mit „Bewegung reduzieren“, VoiceOver.
