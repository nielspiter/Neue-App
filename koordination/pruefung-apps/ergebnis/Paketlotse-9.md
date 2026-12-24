# Paketlotse (Pakuno): Ergebnis Runde 9

- Zweig `claude/paket-leitbild`, letzter Code-Commit **`bdb56d209`** (davor `fa1274b43`, der Hauptteil). Kern (`Packages/`) nicht geändert.
- Fotosatz: 108 Bilder, vollständig nach `screenshots.txt`, abgelegt mit `77de3f47d`. 24 zeigen den letzten Stand, 84 `fa1274b43`; auf deren Seiten hat sich danach nichts geändert

| Lauf | Inhalt | App-Stand | Prüfstand | Ergebnis |
|---|---|---|---|---|
| 51551157719 | Bau und Tests | fa1274b43 | 1a45a3b97 | grün, 104 Tests, 0 Fehler |
| 51551672687 | alle Fotos, 106 | fa1274b43 | 1a45a3b97 | grün |
| 51591898429 | Bau und Tests | **bdb56d209** | 58e6b8c28 | grün, 104 Tests, 0 Fehler |
| 51592071644 | Fotos der geänderten Seiten | **bdb56d209** | 58e6b8c28 | grün, 25 Bilder |

Alle Läufe auf Intel-Macs. Zwei Stände statt einem, weil die ersten Fotos Mängel zeigten (unten). Der Prüfstand weicht vom App-Zweig nur in `scripts/aktive_apps.txt`, `ci.yml` und `screenshots.yml` ab. Keine fremden Läufe angefasst.

Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Fotos `docs/screenshots/Paketlotse-*.jpg`. Tests in `RundeNeunTests`.

## Funktion
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| T1 | umgesetzt | `Resources/PrivacyInfo.xcprivacy`: Datei-Zeitstempel mit Grund C617.1; sonst nichts dazu, weil nichts hinausgeht. Test liest die Datei aus der gebauten App | Ob Apple beim Hochladen noch etwas bemängelt, zeigt erst das Hochladen |
| T2 | umgesetzt | `waehleStand`, `wiederherstellen` (`Sources/PaketlotseApp.swift`), `letzterVorZustellung` (`Sources/Models.swift`). `testDeliveredPickupSetBackIsNoPickup`, `testRestoreGoesBackToTheStateBeforeDelivery` (alle Stände) | Wiederhergestellt wird der Stand **mit seinem alten Tag**: Mit dem heutigen stünde „In Zustellung“ von voriger Woche unter „Heute“ |
| T3 | umgesetzt | `MoneyInput` (`Sources/Models.swift`): nicht eindeutig lesbar heißt Hinweis unter dem Feld und „Speichern“ gesperrt, Bild 5e. „1,299“ ist jetzt 1299. `testUnreadableAmountIsNeverZero`, `testAmountSurvivesEveryLanguage` (hin und zurück in 8 Sprachen, de_CH, de_AT, fr_CH und weiteren, auch mit Tausendertrenner und Eurozeichen) | |
| T4 | umgesetzt | `loescheAlles`, `removeDelivered`, eine Liste aller Schlüssel (`Prefs.vomNutzer`). `testDeleteAllLeavesNoStoredKey`, `testDeleteAllClearsTheNotificationCentre` (alle vier Arten; Erinnerung ans Testende bleibt) | Die echte Mitteilungszentrale prüft kein Test, nur eine nachgebaute |
| T5 | umgesetzt | Satz zur iPhone-Sicherung unter „Was gespeichert wird“ (9c) und unten auf „Ich“ (9b), 8 Sprachen; `docs/paketlotse/privacy.html` (deutsch, englische Kurzfassung), `STORE.md` in 8 Sprachen | Die Datenschutzseite selbst gibt es nur auf Deutsch mit englischer Kurzfassung |

## Design
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| D1 | umgesetzt | `AbholFrist(retoure:)` (V`Bausteine.swift`), eigene Regel `RetourenBand` (`Sources/Anzeige.swift`). 5-retouren: genau ein Band bei „Kleid“, keins bei „Stiefel“; 5d: zwei Resttage, kurz und rot. Drei Tests, einer misst das Bauteil. VoiceOver liest die Resttage mit | Heute zählt mit wie bei „Abholen“: zwei Resttage sind drei Felder. Ist eine Retoure schon überfällig, trägt die nächste noch laufende das Band |
| D2 | umgesetzt | `problemSchritt` (`Sources/Anzeige.swift`), V`ShipmentsView.swift`. 2d: ein schwarzer Knopf, „DHL · Überfällig“; 2-start, 2e, 2i ohne. Tests für alle Stände | Knopf bei überfällig, „Problem“, „Zustellversuch“; **nicht** bei „Verzögert“. „Sendung ansehen“ kommt praktisch nur ohne Nummer vor, denn auch „Weltweit“ hat eine Seite (17TRACK); dafür kein Foto |
| D3 | umgesetzt | V`Bausteine.swift` (`UndoZeile`). 3d „Kaffeebohnen abgeholt“, 3m langer Name gekürzt, „abgeholt“ ganz. Test in 8 Sprachen | FR, ES, IT, PT, PL mit Doppelpunkt („Café en grains : retiré“), weil das Wort sonst gebeugt werden müsste |
| D4 | umgesetzt | `LeerBild`; 2h, 3e, 3k, 5c, dunkel und klein: gleich hoch, gleicher Abstand. 5-retouren beginnt auf Höhe von 3-abholen | Der Karton in 2h ist dafür auf 96 verkleinert |
| D5 | umgesetzt | „Einklappen“ / „Alle zeigen“ statt Pfeil; Kopierzeichen, Auswahl- und Zeilenpfeile wachsen bis 28 (`Zeichen`). Bilder 11-start-heute-offen, 11-start-fuenf, 11-sendung | |
| D6 | umgesetzt | V`ShipmentDetailView.swift`; 4d „Zugestellt · Mi. 23. Dez.“, gleich wie 8-archiv | |

## Beim eigenen Durchgang gefunden und behoben
Kanten
- Der große Code ragte links zwei Punkte über die Textkante; Schalter ragten rechts zwei Punkte über die Linien.
- „Anderer Dienst“ stand nicht unter den Diensten darüber (6c, 6e).
- Zwei oder drei kleinere Kartons standen in einem Feld für einen großen, darüber klaffte eine Lücke (2e, 2i, 2j).

Zwei Wege für dasselbe
- Plus und schwarzer Knopf für denselben Schritt auf 3k und 5c: Plus entfällt dort, wie auf 2h.
- „Neu scannen“ und kleines Kreuz im Feld taten dasselbe (6b): eins davon.
- Unten auf „Ich“ stand der Satz aus „Was gespeichert wird“ noch einmal.

Sieht aus wie ein Knopf oder eben nicht
- „Ist angekommen“ und das zweite „Abgeholt“ sahen aus wie Bildunterschriften: jetzt Umriss-Knopf. Der schwarze bleibt der einzige gefüllte.
- „Angaben ändern“, „Löschen“, „Entfernen“, „Neu scannen“: halbfett wie „Rückgängig“.
- „Code fehlt“ war so groß wie der Name und zugleich ein Knopf über dem Knopf „Code eintragen“ (3c): kleiner, nur noch Text.
- „Anderen Dienst wählen“ und „Anderer Dienst“ öffnen eine Auswahl und tragen jetzt deren Zeichen.

Klarheit und tote Fläche
- Beim Nachbarn hieß es „Code fehlt“, obwohl er keinen verlangt (auch für VoiceOver; Test `testNeighbourNeedsNoCode`).
- „Angaben ändern“: Die Adresse hatte als einzige Zeile keine Beschriftung (3f).
- Leerer Streifen unter dem Kalender kleiner.
- Größte Schrift: Text klebte an den Linien der Zeilen.

**Nach dem ersten Fotolauf:** Knopf „Speichern“ lag bei größter Schrift halb unter der Tastatur · Trennlinie am Fuß der Blätter fehlte bei größter Schrift · „Kaffeebohnen“ klebte dort an der Linie · Untertitel der Bezahlseite auf dem kleinen iPhone zweimal getrennt · Kalender fehlte auf Foto 3g (der Foto-Aufruf öffnete ihn zu früh; jetzt wieder da). `11-neue-sendung` stammt aus dem ersten Fotolauf: Im zweiten hatte iOS den Knopf „Einsetzen“ beim Aufnehmen noch nicht gezeichnet.

**Tests:** 16 neue, zusammen 104, keiner gelöscht. Einer angepasst: `testUndoNeverRemovesNewerEntries` erwartete nach „Wiederherstellen“ immer „Unterwegs“, jetzt den letzten Stand („Problem“), wie in T2 entschieden.

**Neue Fotos (14):** 3m, 5d, 5e, 10-abholen-rueckgaengig-fr, 11-abholen-rueckgaengig, 11-angaben-aendern, 12-start-probleme, 12-abholen-leer, 12-retouren-leer, 13-klein: bezahlseite-monat, bezahlseite-groesste-schrift, start-probleme, retouren-leer, angaben-aendern.

## Nicht geprüft
- Nichts auf einem echten iPhone: VoiceOver angehört, „Bewegung reduzieren“, Tippen auf die neuen Knöpfe, Mitteilungszentrale, Sicherung, Kauf, Kamera. Kein Test drückt Tasten.
- Keine App-Store-Fassung (Release) gebaut, nichts hochgeladen. Kern-Tests übersprungen (Kern unverändert).
- Neue Texte in 7 Fremdsprachen von keinem Muttersprachler gelesen; im Bild nur französisch, spanisch und polnisch.
- Offen beim Inhaber wie zuvor: App-Symbol, Name und Anschrift auf den Webseiten, 7 Tage Test nur beim Jahresabo in App Store Connect, P3, P5.
