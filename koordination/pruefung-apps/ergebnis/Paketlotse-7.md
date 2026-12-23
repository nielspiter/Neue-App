# Paketlotse (Pakuno): Ergebnis Runde 7

- Zweig `claude/paket-leitbild`, letzter Commit `243612e04` (davor `d545589e4` mit dem Hauptteil). Kern (`Packages/`) nicht geändert.

| Lauf | Inhalt | App-Stand | Prüfstand | Ergebnis |
|---|---|---|---|---|
| 51342704290 | Bau und Tests | d545589e4 | 738a1a714 | grün, 80 Tests, 0 Fehler |
| 51346279927 | alle Fotos (81 neu abgelegt) | d545589e4 | 738a1a714 | grün |
| 51381189771 | Bau und Tests | **243612e04** | f602c5636 | grün, 80 Tests, 0 Fehler |
| 51435991650 | 6 Fotos der geänderten Seiten, Intel-Mac | **243612e04** | f7cdfaf41 | grün |

- Zwei Runden statt einer: Die Fotos zeigten zwei kleine Mängel (unten, „Nachgebessert“). Die übrigen Fotos stammen vom Stand davor; geändert wurden danach nur der untere Rand der Bezahlseite und zwei deutsche Sätze.
- Läufe ohne Mac wurden neu angestellt. Abgebrochen habe ich nur einen eigenen, noch wartenden Foto-Lauf (51389897434), weil er den Intel-Lauf blockierte.
- Der Prüfstand weicht vom App-Zweig nur ab in `scripts/aktive_apps.txt`, `ci.yml` (Kern-Tests auf demselben Mac) und zuletzt `screenshots.yml` (Intel, 150 Minuten), dazu die abgelegten Fotos.

**Kern-Tests:** Der eigene Auftrag startet nur, wenn alle Apps betroffen sind, auf App-Zweigen also nie. Auf dem Prüfzweig liefen sie als Zusatzschritt mit: 106 Tests, 0 Fehler, `testTrialReminderLeavesTimeToCancel` darunter und grün, in beiden Läufen.

Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Fotos: `docs/screenshots/Paketlotse-*.jpg` auf `claude/pruef-paketlotse`.

## Design
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| D1 | umgesetzt | V`Paket.swift` `PaketReihe`, V`ShipmentsView.swift` `KopfBild`. Bilder 2-start-Fall (12-start-dunkel, 2f): eines; 2e, 2g: drei verschiedene; 2i, 12-start-fuenf-dunkel: drei und „+2“. Tests: 0 bis 5 und 15 Pakete; Zahl nach „angekommen“ und „Rückgängig“ von 5 bis 0; Reihe passt ab 320 Breite, auch „+22“; Vorlesetext als ein Satz | Zwei Pakete auf keinem Foto. Auf niedrigen iPhones (SE) und bei Bedienungshilfen-Schrift bleiben die Bilder wie bisher weg, dort steht nur die Zahl (13-klein-start-fuenf, 11-start-fuenf) |
| D2 | umgesetzt | V`ProfileView.swift`; Bilder 9-ich, 12-ich-dunkel, 13-klein-ich, 11-ich: kein Orange, zwei gleiche Zeilen, ein Satz | „Aktive Sendungen“ nach Vorgabe; die Bezahlseite sagt weiter „Offene Sendungen“. Wer nach Ablauf von Plus mehr offen hat, sieht z. B. „7 von 5“ |
| D3 | umgesetzt | V`Einstieg.swift`, V`Bezahlseite.swift` `fuss`; Bild 11-willkommen: kurzer Satz und Preishinweis ganz lesbar über der Trennlinie. 11-bezahlseite: Knopf in derselben Schriftgröße wie „Abgeholt“, zweizeilig, Zeile darunter rund 23 pt | Monatspreis steht dort knapp über der Linie, „pro Monat“ erst nach Rollen |
| D4 | umgesetzt | `Tarif.bedingungen`, Bilder 7, 12, 13-klein, 11-bezahlseite: Datum einmal; am Knopf Testdauer, erste Abbuchung, Preis, Zeitraum, Verlängerung, Kündigung. Abstand zur Linie rund 80 pt. Test in 8 Sprachen, auch Monatsabo | Abweichung: „Verlängert sich automatisch …“ steht am Knopf statt im rollenden Text (Vorgabe Apple-Regel). „7 Tage gratis testen“ steht nur noch im Knopf, nicht mehr in der Jahreszeile. Monatsabo nicht fotografiert. Auf dem SE liegen die drei Verweise dicht an der Linie |
| D5 | umgesetzt | V`AddShipmentView.swift` `einfuegen`, V`Bausteine.swift` `PasteBar`; Bilder 6, 6d, 12-neue-sendung, 13-klein-neue-sendung, 11-neue-sendung mit Beispielnummer. Test `testPasteButtonDeliversTheNumber` | Das Wort kommt von Apple und heißt auf Deutsch „Einsetzen“, nicht änderbar. Ist nichts kopiert, fehlt der Knopf (sonst zeigt iOS ihn blass und gesperrt). Beim Öffnen fragt die App nur, OB Text da ist (`hasStrings`), gelesen wird erst beim Antippen; dass iOS dabei nicht nachfragt, ist nur am iPhone zu sehen |
| D6 | umgesetzt | V`PickupView.swift` `leerseite`, `PaketWahl`; Bilder 3e, 3k, 3l, 13-klein-abholen-leer, 11-abholen-leer. Paket wählen, Zeiger im Codefeld, Speichern macht es zur Abholung und zeigt es oben. Nichts unterwegs: anlegen, danach öffnet sich das Codefeld. Drei Tests, auch Abbruch, ohne Code, Nachbar | Regeln getestet, der Weg selbst nicht durchgetippt |

## Funktion
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| R1 | umgesetzt | Datum ausgeschrieben. Zusatzfund: Die Erinnerung an die Rücksendefrist hatte denselben doppelten Punkt, ebenfalls behoben. Test: alle Mitteilungen mit Datum, 8 Sprachen, 12 Monate | |
| R2 | umgesetzt wie empfohlen | Kommentar in `Sources/Models.swift` berichtigt | Verhalten bleibt: in Neuseeland, Samoa, Tonga im Winter ein Tag zu spät |
| R3 | umgesetzt | `BandStueck`, `BandTrennung` enden am Zeilenrand; Test `testTapeNeverLeavesTheRow` | nicht als Bewegung gesehen |
| R4 | umgesetzt | `STORE.md`: „2 offene Retouren“ | |

**Nachgebessert nach den ersten Fotos:** Bezahlseite auf dem SE stand unten fast am Bildschirmrand (jetzt 8 pt Abstand); „ist.“ und „gratis.“ standen allein in einer Zeile (nur Deutsch behoben).

**Tests:** 11 neue, keiner gelöscht. Einer angepasst: `testTrialReminderMatchesTheSentence` erwartet wegen R1 das ausgeschriebene Datum.

## Nicht geprüft
- Nichts auf einem echten iPhone: Kauf, Mitteilungen, Einfügen von Hand, Kamera, VoiceOver angehört, „Bewegung reduzieren“, Nachrücken der Pakete, Bandabriss.
- Kein Test drückt Tasten. App-Store-Fassung (Release) nicht gebaut.
- Neue Texte in 7 Fremdsprachen von keinem Muttersprachler gelesen, die geänderten Seiten nur auf Deutsch fotografiert (Start mit drei Paketen auch polnisch).
- Offen beim Inhaber wie zuvor: Ja zum App-Symbol, Name und Anschrift auf den Webseiten, P3, P5.
