# Paketlotse (Pakuno): Ergebnis Lauf 5, neue Oberfläche „Pakete“ (Entwurf B3)

- Zweig `claude/paket-leitbild` · Commit `6dace0c7f` (Umbau `0883e21ea`, danach zwei Nachbesserungen)
- Bau und Tests auf genau diesem Stand: Lauf 51302295487, grün, 56 Tests, 0 Fehler (Prüf-Zweig, Unterschied nur `scripts/aktive_apps.txt` und Fotos)
- Fotos: Lauf 51274960830 (alle 50, Stand davor) und 51302680182 (Auswahl, Endstand), beide grün. Abgelegt auf `claude/pruef-paketlotse`, `docs/screenshots/Paketlotse-*.jpg`
- Kein „Leeres Bildschirmfoto“ in beiden Läufen, also keine Messzeilen
- Läufe ohne Endstand: 51257834822 rot (ein zu langer Ausdruck auf der Bezahlseite, behoben); mehrere Versuche bekamen stundenlang keinen Mac und wurden neu angestellt
- Es waren damit drei Bauversuche statt eines: der erste scheiterte beim Übersetzen, der dritte war der vorgesehene Lauf für Nachbesserungen
- Alles unten ist im Simulator gesehen, nichts auf einem echten iPhone

## Funktionen vorher / nachher
Vorher = `0e262e026`. „da“ heißt: im neuen Quelltext vorhanden und erreichbar. Kein Finger hat es auf einem iPhone gedrückt.

| Nr. | Funktion vorher | Nachher | Wo |
|---|---|---|---|
| 1 | Begrüßung mit Beispiel und Preis | da | `Views/Einstieg.swift` |
| 2 | Danach direkt „hinzufügen“ | da | `Views/RootView.swift` `openAdd` |
| 3 | Start: heute, abholen, Problem, überfällig, unterwegs | da, neue Reihenfolge | `Anzeige.swift` `StartInhalt` |
| 4 | Wochenstreifen mit Sprung zur Zeile | entfällt nach Vorgabe 14 | Tage stehen in den Zeilen |
| 5 | Archiv auf dem Start aufklappen | da, eigene Seite nach Monaten | `ArchiveView` |
| 6 | Langes Drücken: zugestellt, heute wieder in Zustellung, wiederherstellen, löschen | da, dazu als VoiceOver-Aktionen | `SendungsMenue` |
| 7 | Plus mit Auswahlblatt Sendung/Retoure | Auswahlblatt entfällt nach Vorgabe 4; Plus richtet sich nach dem Reiter | `AppNav.anlegen` |
| 8 | Gratisgrenzen 5 und 2, sonst Bezahlseite | da | `AppNav.anlegen` |
| 9 | Etikett scannen, Strichcode, antippen, automatische Übernahme nur bei Sicherheit | da | `LabelScanner`, `Carriers.autoPick` |
| 10 | Nummer tippen, einfügen (Apple-Knopf, nur wenn etwas kopiert ist) | da | `AddShipmentView`, `PasteBar` |
| 11 | Kamera verweigert: Hinweis und Einstellungen | da | `AddShipmentView` |
| 12 | Dienst erkannt, mehrdeutig, unbekannt, ändern; Name | da | `AddShipmentView` |
| 13 | Nach dem Speichern um Mitteilungen bitten und planen | da | `ReminderPlanner.askAndRefresh` |
| 14 | Detail: Name ändern | da, im Titel | `ShipmentDetailView` |
| 15 | Stand eintragen (acht Stände), Herkunft | da | Zeile „Stand“ |
| 16 | Stationen-Strich | entfällt nach Vorgabe 7 | Stand als Wort |
| 17 | Bei … ansehen | da; Zwischenablage bleibt unberührt | `openURL` |
| 18 | Heute wieder in Zustellung | da | Hauptknopf im Detail |
| 19 | Als erhalten markieren | da, heißt „Ist angekommen“, umkehrbar | |
| 20 | Nummer kopieren | da | Zeile „Nummer“ |
| 21 | Erwarteter Tag eintragen, ändern, entfernen | da, über Kalenderblatt; nichts wird mehr vorbelegt | `DatumZeile` |
| 22 | Verlauf | da, ohne den aktuellen Stand | `frueher` |
| 23 | Paketdienst ändern, Notiz, Löschen mit Rückfrage | da, unter den drei Punkten | |
| 24 | Wiederherstellen | da, drei Punkte und langes Drücken | |
| 25 | Abholen: Code groß, Ort, Frist, volle Helligkeit | da | `PickupView` |
| 26 | Abgeholt mit Abreißen | da, Band reißt; 5 s Rückgängig | |
| 27 | Abholcode, Ort, Adresse, Frist ändern; Hinweis zur DHL-App; „zu spät für Erinnerung“ | da, Blatt „Angaben ändern“ | `PickupEditor` |
| 28 | Von der Abholung zu allen Angaben der Sendung | da, Tipp auf Name und Ort | `PickupView.name` |
| 29 | Ungefragt sieben Tage Frist | entfernt; frühere angenommene Fristen verschwinden einmal | `dropAssumedDeadlines` |
| 30 | Retouren: Summe kommt noch | da, nur Abgeschicktes | `RetourenKopf` |
| 31 | Retouren: Summe noch zurückzuschicken | entfällt nach Vorgabe 8, Betrag je Zeile | |
| 32 | Retoure anlegen, ändern: Name, Laden, Betrag, Zurück bis, abgeschickt, am, Nummer, Geld bis, Geld da | da | `ReturnEditor` |
| 33 | Retoure löschen | da, langes Drücken und VoiceOver-Aktion | |
| 34 | Erstattete Retouren | da, „Erledigt (n)“ klappt auf | |
| 35 | Ich: Gratis-Stand oder Plus, offene Rücksendungen, Plus ansehen | da | `ProfileView` |
| 36 | Sprache, Aussehen, Erinnerungen, vier einzelne Schalter | da | |
| 37 | Abo verwalten, Käufe wiederherstellen | da | |
| 38 | Datenblatt, Datenschutz, Bedingungen, Hilfe | da | |
| 39 | Alles löschen samt Einstellungen; Version, Testzugang | da | |
| 40 | Bezahlseite: Tarife, Test, erste Abbuchung, Erinnerung, Vergleich, Kleingedrucktes, Fehler und Laden, ausstehender Kauf | da | `Bezahlseite` |
| 41 | Zahl am Reiter „Abholen“ | entfällt nach Vorgabe 14 | |
| 42 | Erinnerungen planen und bei jeder Änderung neu planen | da, unverändert | `ReminderPlanner` |

## Punkte
| Punkt | Stand | Beleg |
|---|---|---|
| Farben, Raster, Schrift, Leiste ohne Symbole (1 bis 4) | umgesetzt | alle Fotos |
| Start: eine Regel für den Blickfang, Reihenfolge, Probleme oben, „2 weitere abholen“, heutige aufklappen (5) | umgesetzt | Fotos 2 bis 2g; Tests `testHeadFollowsTheRules`, `testListOrder`, `testNothingIsShownTwiceOrLost`, `testOnlyTheNextPickupIsListed` |
| Abholen, Band je Tag, letzter Tag, ohne Code und Frist, leer, Angaben ändern (6) | umgesetzt | Fotos 3 bis 3g; Tests `testBandHasOneFieldPerDay`, `testDeadlineStates` |
| Keine angenommene Abholfrist | umgesetzt | Test `testMissingDeadlineIsNeverInvented`; alte automatische Fristen: `testAssumedDeadlinesAreDroppedOnce` |
| Tausch in der Abholliste, Abreißen, Nachrücken (6, 13) | umgesetzt, Bewegung nicht gesehen | `PickupView.abholen`, `weitere` |
| Rückgängig fünf Sekunden | umgesetzt | Foto 3d (Zeile gestellt); Tests `testUndoRestoresExactlyTheOldState`, `testUndoAfterDeletingDoesNothing` |
| Detail in vier Zuständen (7) | umgesetzt; zugestellt auf keinem Foto | Fotos 4, 4b, 4c |
| O2 Zwischenablage | umgesetzt: „Bei … ansehen“ schreibt nichts mehr hinein, kopiert wird nur auf Tippen der Nummer | `ShipmentDetailView.wege`; kein Test |
| Retouren, Summe, Erledigt, neue Retoure (8) | umgesetzt; auch die Rücksendefrist wird nicht mehr vorbelegt | Fotos 5 bis 5c; Tests `testReturnsHeadShowsOnlyMoneyOnItsWay`, `testReturnOrderAndUrgency` |
| Neue Sendung: Kamera, erkannt, mehrdeutig, verweigert (9) | umgesetzt; Kamerabild im Simulator nur als graue Fläche | Fotos 6 bis 6d |
| Begrüßung, Bezahlseite, Archiv, Ich, Datenblatt, leer (10) | umgesetzt | Fotos 1, 7, 8, 9 bis 9d, 2h |
| Monatspreis aus dem Shop-Preis | umgesetzt | `Tarif.proMonat`, Test `testMonthlyValueIsCalculatedFromTheShopPrice` |
| Paketzeichnung zentral, sechs feste Formen (11) | umgesetzt | `Views/Paket.swift`, Test `testParcelShapeIsStable` |
| App-Symbol hell, dunkel, einfarbig (12) | eingebaut, auf keinem Foto; braucht laut Vorgabe das Ja des Inhabers | altes in `store/altes-symbol/` |
| Größte Schrift (13) | umgesetzt, zwei Abweichungen unten | Fotos 11 |
| VoiceOver (13) | Texte umgesetzt, nicht angehört | Test `testPickupIsReadAloudCompletely` |
| Dunkel, 8 Sprachen | umgesetzt; Fotos nur deutsch, polnisch, französisch, spanisch | Fotos 10, 12; `check_strings.py` ohne Fehler |
| Alte Daten laden | umgesetzt, Datenfelder unverändert | Test `testOldRecordsAreStillReadable`: alter Verlaufseintrag und neu geöffnete Datei, keine Datei eines echten alten Baus |
| Kleine iPhones, iPad | teilweise: großes Bild entfällt unter 700 Höhe, Breite begrenzt; auf keinem Foto | `Mass.niedrig`; die App bleibt eine iPhone-App |
| Altes Aussehen | entfernt: fünf Dateien, 46 Texte je Sprache | |
| `Paketlotse-naechster-lauf.patch` | nicht übernommen, die Lochlinie gibt es nicht mehr | |

## Bewusste Abweichungen von B3.txt
- Schalter dunkel in Paketblau `#6F8FC9` statt fast Weiß, sonst wäre der weiße Schaltknopf nicht zu sehen.
- Schon abgelaufene Abholungen stehen hinter den laufenden, damit sie nicht den Blickfang belegen.
- Große Codes haben eine breitere Lücke, in der iPhone-Schrift verschwand sie fast.
- Zeilenbeschriftungen wachsen bis Stufe 3 statt bis zur höchsten, „Rücksendungen“ wurde sonst abgeschnitten. Namen mit langen Wörtern wachsen weniger; sehr lange (Foto „lange Namen“) sind dadurch kleiner als ihre Unterzeile.
- Tage wählt man in einem Kalenderblatt, dessen Knopf den Tag nennt.
- Uhrzeiten erscheinen, wie iOS sie schreibt („09:05“ statt „9:05“).

## Geänderte Tests
Ersetzt, weil es die geprüfte Sache nicht mehr gibt: Kopfsätze, Löcher der Lochlinie, gleicher Name in Stand und Stationen-Strich. Der Test der Retourensumme prüft statt „alles Offene“ jetzt nur Abgeschicktes (Vorgabe 8). Neu sind 25 Tests.

## Nicht geprüft
- Auf einem echten iPhone: Kamera, Einfügen-Knopf, Abreißen des Bands, Zurückwischen, VoiceOver, „Bewegung reduzieren“, Helligkeit, lokale Mitteilungen, echter Kauf.
- Knöpfe drückt kein Test; geprüft sind die Regeln dahinter.
- Die Fassung für den App Store (Release) wurde nicht gebaut, nur die Testfassung.
- Übersetzungen hat kein Muttersprachler gelesen.
- Weiter offen: P3, P5 (Inhaber), P4/N4 (12 Webadressen am iPhone öffnen). `VORSTELLUNG.md`, `BEGRUENDUNG.md` beschreiben noch das alte Aussehen.
