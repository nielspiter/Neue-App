# Wiederwert gegen die Messlatte – Neubewertung 8.12.2026 (06:15 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, unverändert seit 6.12.). Geprüft wurde der Code von `origin/claude/project-thread-e4wcma` @ `6d5ad461` (WW-0104, 8.12.2026), Ordner `Apps/Wiederwert`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`), gleiche Methode und Gliederung wie die erste Bewertung (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md`, Stand `6e7a1fe8`). Seitdem eingemischt: WW-0102 bis WW-0116 (ohne WW-0114/0115 nur Doku), dazu WW-0100 und DA-Z2-0017. Der Kern wurde nur zum Verständnis gelesen. Ich habe nur gelesen, nichts gebaut, nichts am Gerät gesehen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt (maßgeblich) |
| --- | --- | --- |
| Teil A (40) | 30,5 → **31,4** (33 von 42) | 20,0 → **20,0** (21 von 42) |
| Teil B4 (20) | 17,5 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) |
| Eigenes Soll (40) | 27,7 → **29,7** (46 von 62) | 17,4 → **18,1** (28 von 62) |
| **Summe (100)** | 75,7 → **81,1** | 47,4 → **48,1** |

- **Von den 30 Lücken der ersten Bewertung:** 26 geschlossen, 4 teilweise (1, 23, 24, 26 mit neuer Leistungs-Lücke), 0 offen. Die Pakete haben fast alles getroffen, was vorgeschlagen war.
- **Warum die gezählte Zahl kaum steigt:** Die Belegregel zählt „erfüllt“ nur aus Code als „teilweise“. Es gibt weiter **kein einziges gültiges Belegfoto** am Stand, und die CI baut Wiederwert noch immer nicht (`scripts/aktive_apps.txt`: nur GainPlate bis etwa 9.12.; `scripts/changed_apps.sh` filtert Wiederwert auch bei `workflow_dispatch` heraus). Gebaut und getestet wurde jedes Paket trotzdem: Für jedes gibt es einen grünen Nachweis-Lauf auf macOS auf einem Wegwerf-Zweig (`claude/konto1-ww-XXXX-lauf` = PR-Kopf, `scripts/aktive_apps.txt` nur auf „Wiederwert“ umgestellt), u. a. WW-0102 47978663713 (623 Tests), WW-0106 47979583298 (633), WW-0105 47979363798 (631), WW-0108 47979882848 (633), WW-0107 47979752655 (632), WW-0111 47980820147 (634), WW-0113 47985092927 (660), WW-0109 47982375646 (655), WW-0112 47981343840 (645), WW-0110 47982603016 (662), WW-0116 47993274642 (661), WW-0103 47997335461 (685), WW-0104 47997340401 (690, alle 0 Fehler). Laut Koordinator ist der Baum von e4wcma nach dem letzten Einmischen gleich dem Stand des Laufs 47997340401. Die Haupt-CI von e4wcma selbst baut Wiederwert wegen der Pause weiter nicht. (Korrektur von Konto 1 zur Aussage des Prüfers, der die Wegwerf-Läufe nicht kannte.) Viele der neuen Tests prüfen außerdem nur den Quelltext auf Wörter (`#filePath`-Tests), nicht das Verhalten.
- **Sperrpunkte:** A12 ist im Code jetzt erfüllt (vorgewählter Preis bleibt am Teil offen). A19 bleibt teilweise (am Gerät unbelegt, neue Leistungs- und Datenverlust-Risiken, siehe Lücken 1, 4, 5). A21 und A20 sind im Code erfüllt, aber nicht fotografiert. **Freigabe: nein.**
- **Code-Urteil 81,1 liegt weiter unter 85.** Die Stufe „Einreichbar“ fehlt also schon vor den Belegen.
- **Wichtig:** Alle Barrierefreiheits-Verbesserungen gelten nur mit der neuen Oberfläche. Im App Store ist sie ab Werk aus (`Sources/NewSurface.swift`, `released = false`), dort bleibt alles wie am 8.12. früh.

## 1. Teil A, Punkt für Punkt

Schema: 2 = erfüllt, 1 = teilweise, 0 = offen. „Code“ ist das Urteil aus dem Quelltext, „gez.“ die gezählte Zahl nach Belegregel. Geändert gegenüber der ersten Bewertung: **fett**.

| Nr. | Code | gez. | Begründung | Fundstelle |
| --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | Unverändert: 3 Teile gratis ohne Ablauf; misslungener Versuch zählt nicht. | `Sources/Recipe.swift:47`, `APP.md:70-80` |
| A2 | 2 | 1 | Unverändert. | `Sources/Recipe.swift:54-55` |
| A3 ⛔ | 2 | 1 | Unverändert; Foto am Stand fehlt. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | Unverändert; Preis in App Store Connect alt (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 1 | 1 | Künstliche Wartezeit seit 28.11. nicht nachgeprüft. Wartegefühl wird gerade im Kern bearbeitet (in Arbeit, Kern-Sitzung). | `SOLL.md:146` |
| A6 | 2 | 1 | Unverändert (Kern `CoreSettingsView`). | – |
| A7 | 1 | 1 | Vorgewählter Preis weiter als einzelne Zahl. Neu: Der Satz darüber nennt immer „Mitte der groben Orientierung“, auch wenn die Vorliebe 10 % ab- oder aufschlägt (Lücke 3). | `Views/ItemResultView.swift:1451`, `Sources/PricePreference.swift:16-31` |
| A8 | 1 | 1 | Unverändert. | `Views/ListingCheckCard.swift` |
| A9 | 1 | 1 | Messung älter als der Stand. | `SOLL.md:145` |
| A10 | 2 | 1 | Seite „nicht erkannt“ scrollt jetzt in der neuen Oberfläche. | `Views/ItemResultView.swift:270-296` |
| A11 | 2 | 1 | Unverändert. | `Views/FactPickRows.swift` |
| A12 ⛔ | **2** | 1 | **Geschlossen im Code:** Ein nur vorgewählter Preis wird am Teil als `.orientation` (unbestätigt) gespeichert, zählt in keiner Summe und steht als „Preis offen“. Bestätigt wird er durch „Ändern“, eigene Wahl oder den Tipp auf den Weitergeben-Knopf. Rest: Dieser Tipp bestätigt still, ohne den Preis zu nennen (Lücke 2). | `Sources/ResultPreselect.swift:29-34`, `Views/ItemResultView.swift:985-989`, `:1034-1035`, `Tests/WW0102PreselectOpenTests.swift:11-34` |
| A13 | 1 | 1 | Kein Datum/Stand der Orientierung am Ergebnis. | `Sources/PriceChoice.swift:67-70` |
| A14 | 2 | 1 | Unverändert. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | Neu dazu: Sammel-Vorschlag „Preise ansehen“ bei mehreren Ladenhütern (WW-0113), Geld-Ziel je Monat. | `Views/StackView.swift:102-109`, `Views/OtherViews.swift:29-44` |
| A16 | 1 | 1 | Direktvergleich fehlt (Nr. 24). | – |
| A17 | 1 | 1 | Besser: PLZ im Datenblatt, Abfang-Test zusätzlich mit neuer Oberfläche. Aber: Test nur im Nachweis-Lauf, nicht in der Haupt-CI; Datenblatt sagt „1 bis 3 Fotos“, der Fotostapel schickt bis zu 4 (Lücke 6); Datenschutzseite hat 4 falsche Sätze (`docs/DATENSCHUTZ_ABGLEICH.md`, wartet auf den Inhaber). | `Tests/WW0107DataSheetTests.swift:6-19`, `APP.md:148`, `Sources/PhotoStack.swift:13` |
| A21 ⛔ | 2 | 1 | Unverändert. | `Localizable.strings` `core.consent.*` |
| A18 | 1 | 1 | Unverändert (Frage „Erfahrung“ ohne sichtbaren Nutzen). | `Sources/Recipe.swift:14-76` |
| A19 ⛔ | 1 | 1 | Abgeschnittenes bei größter Schrift im Code weitgehend behoben (Lücken 3–9 der ersten Bewertung). Weiter teilweise: am Gerät unbelegt (nur Simulator-Tests im Nachweis-Lauf 47997340401), neue Risiken für Hänger/Absturz (Sicherung im Hauptfaden, Originalfotos im Fotostapel) und neue enge Stellen (Lücken 4, 5, 9). | `scripts/aktive_apps.txt`; Abschnitt 5 |
| A20 ⛔ | 2 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 33/42 → 31,4. Gezählt 21/42 → 20,0.

## 2. Teil B, Gruppe B4 (Verkaufen)

| Nr. | Code | gez. | Begründung | Fundstelle |
| --- | --- | --- | --- | --- |
| B4.1 | 2 | 1 | Unverändert. | `Sources/BoerseSetup.swift:28` |
| B4.2 | **2** | 1 | **Geschlossen im Code:** „Marktwert“ heißt jetzt „Mitte der Orientierung“ / „Middle of the rough guide“, mit Test. | `Resources/de.lproj/Localizable.strings:1128`, `Tests/WW0102PreselectOpenTests.swift:55-62` |
| B4.3 | 2 | 1 | Unverändert; neu: Kategorie je Börse nur als „Vorschlag der KI – bitte prüfen“ (WW-0116). | `Sources/BoerseAssistant.swift` (`BoerseCategory`), `Localizable.strings:486` |
| B4.4 | 2 | 1 | Unverändert. | `Views/BargainView.swift` |

Code 8/8 → 20,0. Gezählt 4/8 → 10,0.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Nur geänderte Zeilen; alle anderen wie in der ersten Bewertung (P1, P2, P4–P9, P11–P13, P15, V1–V4, F1, F2, F4–F7, F9–F11 unverändert; P10, P14, F12 weiter 0).

| Nr. | Code | gez. | Kurzbegründung | Fundstelle |
| --- | --- | --- | --- | --- |
| P3 | **2** (vorher 1) | 1 | Vorwahl gilt nicht mehr als bewusste Wahl. | `Sources/ResultPreselect.swift:26-34` |
| F3 | **2** (vorher 1) | 1 | Kein „Marktwert“ mehr. | `Localizable.strings:1128` |
| F8 | **1** (vorher 0) | **1** (vorher 0) | Sicherung als Datei mit Einlesen gebaut, mit Hin-und-zurück-Test. Nur „teilweise“, weil Erstellen und Einlesen den ganzen Stapel samt Fotos im Hauptfaden in eine Datei packen (bei großem Stapel Hänger oder Absturz, Lücke 4) und weil nie gelaufen. Gezählt 1, weil „teilweise“ auch nach Belegregel teilweise bleibt. `SOLL.md:142` führt F8 noch als „offen“. | `Sources/StackBackup.swift:142-158`, `Views/BackupView.swift:57-77`, `Tests/WW0110BackupTests.swift` |

Code 46/62 → 29,7. Gezählt 28/62 → 18,1.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

**Insgesamt deutlich besser:** Segment-Schalter werden bei Bedienhilfen-Größen zum Menü (`Views/LargeType.swift:27-37`, an allen 8 Stellen, Quelltext-Test `WW0103LargeTypeTests.swift:29`), Rand-Seiten scrollen, Ansagen über `Announce` (`Views/SpokenHelp.swift`), Überschriften über `.sectionHeader()`, eigene Farben für „Erhöhter Kontrast“ (`SurfaceStyle.swift:10-37`, `Tone.swift:39-47`) und Kontrast-Test für die Ton-Farben auf allen Flächen (`Tests/WW0105ToneContrastTests.swift:36-50`; nachgerechnet: `openText` hell 4,89:1 auf `accentTint`, 5,25:1 auf Grund).

| Bildschirm | Gut (neu) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Stapel | VoiceOver-Aktionen an jeder Zeile (`StackView.swift:281`), Abschnittstitel als Überschrift (`:262`), Menü-Hinweis stimmt (`:245`), Filter-Kontrast | Hinweis-Karten werden bei jedem Erscheinen angesagt, auch die dauernden („erster Start“, Ladenhüter) – Lücke 7 |
| Sammel-Vorschlag (`BulkSuggestCard`, neu) | Titel als Überschrift, zwei klare Wege | Zwei Knöpfe immer nebeneinander, Systemstil statt Hauptknopf der neuen Oberfläche – Lücke 9 |
| Ergebnis/Formular | Feld und Knopf untereinander bei AX-Größen, Knöpfe 44 pt, Wörter an Symbolen, Leiste im Seitengrund | Satz „Vorgewählt: Mitte …“ stimmt bei Vorliebe nicht (Lücke 3); Weitergeben bestätigt den Preis still (Lücke 2) |
| Börsen-Assistent | Zeilen untereinander, „Mehr zeigen“, „kopiert“ angesagt, leere Karte ersetzt | – |
| Häkchen-Tafel, Preise anpassen | Fortschritt und „übernommen“ angesagt, Bestätigen und Rückgängig | Fortschritts-Ansage `onAppear` fällt mit dem Bildschirmwechsel zusammen (oft verschluckt) – Lücke 7 |
| Fotos je Teil | Laden- und Fehlerzustand, Stern statt Wort bei AX-Größen | – |
| Zuschnitt | Größer/kleiner durch Wischen, Verschieben als Aktionen, Ecken einzeln benannt | Name sagt weiter „ziehen zum Verschieben“ – Lücke 10 |
| Einnahmen | Monatsliste bei AX-Größen, Kurve als Satz | – |
| Fotos sortieren (`PhotoStackSheet`, neu) | Zeilen mit VoiceOver-Aktionen, Fortschritt sichtbar | Zusammenlegen/Trennen/„Passt so“ nur über langes Drücken; „Bitte prüfen“ ohne sichtbaren Weg; Ergebnis und Fehlzahl nicht angesagt – Lücke 8 |
| Sicherung (`BackupView`, neu) | Systemformular mit Worten | Kein Lade-Zustand, Ergebnis nicht angesagt – Lücke 4 |
| Ganze App | Ansagen, Erhöhter Kontrast, Layout-Regeln mit Tests | Alle Tests nur Regeln oder Quelltext-Suche; Läufe nur als Wegwerf-Nachweis (Haupt-CI pausiert) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 30 Lücken der ersten Bewertung

| Nr. | Lücke | Stand | Fundstelle / Beleg |
| --- | --- | --- | --- |
| 1 | Vorgewählter Preis gilt als bestätigt | **teilweise** | Gespeichert als offen: `Sources/ResultPreselect.swift:29-34`, `Views/ItemResultView.swift:985-989`; Test der Regel `Tests/WW0102PreselectOpenTests.swift:11-34`. Rest: Weitergeben bestätigt still, ohne Satz mit Preis; der Abnahme-Test über alle Ansichten (CSV, Vorschau) fehlt, der Oberflächen-Test sucht nur Text (`:43-53`). Weiter als neue Lücke 2 |
| 2 | „Marktwert“ als Preis-Vorliebe | geschlossen | `Localizable.strings:1128` (de/en), `Tests/WW0102PreselectOpenTests.swift:55-62` |
| 3 | Seite „nicht erkannt“ scrollt nicht | geschlossen | `Views/ItemResultView.swift:270-296` (`GeometryReader` + `scrollsOnSurface`, Bild 96 pt bei AX) |
| 4 | Blatt „Grenze erreicht“ scrollt nicht | geschlossen | `Views/RootView.swift:228` |
| 5 | Segment-Schalter kürzen | geschlossen | `Views/LargeType.swift:27-37`; alle 8 Stellen umgestellt, kein `.pickerStyle(.segmented)` mehr außerhalb des Bausteins |
| 6 | Börsen-Assistent zu eng, Beschreibung gekürzt | geschlossen | `Views/BoerseAssistantView.swift:58-72`, `:284-319` |
| 7 | Größe/Preis: Feld und Knopf nebeneinander | geschlossen | `Views/ItemResultView.swift:968-974`, `:1296`, `:1359` |
| 8 | Hauptknopf ohne „gesperrt“, ohne Innenabstand | geschlossen | `Sources/Design/SurfaceStyle.swift:211-238`, Test `WW0106StatesTests.swift:57` |
| 9 | Monatssäulen feste Höhe | geschlossen | `Views/OtherViews.swift:155-168` |
| 10 | Keine VoiceOver-Ansagen | geschlossen | `Views/SpokenHelp.swift:6-31`, genutzt in `Quiet.swift:96`, `BoerseAssistantView.swift:253`, `BoerseBoardSheet.swift:116`, `BulkPriceSheet.swift:113`. Neue Folge-Lücke 7 |
| 11 | Stapel-Aktionen nur über langes Drücken | geschlossen | `Views/StackView.swift:281` |
| 12 | Überschriften fehlen | geschlossen | `StackView.swift:262`, `OtherViews.swift:153`, `BoerseSafetyView.swift:77`, `BoerseBoardSheet.swift:89` |
| 13 | Kontrast gewählter Zahl-Filter | geschlossen | `Views/StackCountFilters.swift:45`, `:53`; `Views/Tone.swift` (`ToneContrast`) |
| 14 | Kontrast Hinweis im Zuschnitt | geschlossen | `Views/PhotoCropView.swift:46` |
| 15 | Zuschnitt mit VoiceOver nicht bedienbar | geschlossen | `Views/PhotoCropView.swift:110-125`, `:157`; Regeln getestet `WW0109CropVoiceOverTests.swift`. Rest-Wort als Lücke 10 |
| 16 | Fotos hinzufügen ohne Laden/Fehler | geschlossen | `Views/ItemPhotosCard.swift:44-53`, `:61-71` |
| 17 | „Hauptfoto“-Schild läuft über | geschlossen | `Views/ItemPhotosCard.swift:114-123` |
| 18 | Symbol-Knöpfe ohne Wort | geschlossen | `Views/ItemResultView.swift:176`, `:191`, `Views/SellPlanView.swift:88-93` (Anzeige in der Navigationsleiste am Gerät prüfen) |
| 19 | Schmuck-Symbole | geschlossen | `Views/BargainView.swift:19-21`, `Views/SellPlanView.swift:652` |
| 20 | Hinweis am Menü „Mehr“ falsch | geschlossen | `Views/StackView.swift:245`, `Localizable.strings:143` |
| 21 | Preise für viele Teile ohne Rückgängig | geschlossen | `Views/BulkPriceSheet.swift:64-67`, `:96-104`; `Sources/BulkPrice.swift` (`snapshot`, `undo`); Test `WW0106StatesTests.swift:29` |
| 22 | Assistent ohne Angaben: leere Karte | geschlossen | `Views/BoerseAssistantView.swift:148-151`, `Sources/QuietStates.swift:36-40` |
| 23 | Vorschaubilder jedes Mal entschlüsselt | **teilweise** | Merken: `Views/ThumbCache.swift`, Test mit 500 Teilen `WW0108ThumbCacheTests.swift:41`. Rest: Schlüssel hasht bei jedem Zeichnen das ganze Foto (`ThumbCache.swift:22-26`), erste Verkleinerung synchron im Hauptfaden (`Views/SellPlanView.swift:726`); bei Originalfotos im Fotostapel spürbar. Weiter als Lücke 5 |
| 24 | Abfang-Test ohne neue Oberfläche | **teilweise** | Zweiter Lauf mit `newSurface` und gesetzter PLZ: `Tests/WW0107DataSheetTests.swift:6-19`. Rest: gelaufen nur im Nachweis-Lauf (z. B. 47979752655, 47997340401); der eBay-Weg ist als ganze Datei freigestellt (`Tests/DataSheetTests.swift:298-300`, Prüfwort leer), sein Inhalt wird nicht gegen das Datenblatt geprüft; der Fotostapel-Weg (4 Fotos) wird nicht abgefangen. Weiter in Lücke 6 |
| 25 | Datenblatt und Soll stimmen nicht | geschlossen | PLZ `APP.md:165`, Preis-Satz `APP.md:39`, F7 `SOLL.md:141`, PLZ `SOLL.md:159`. Neue Widersprüche als Lücke 6 |
| 26 | Keine Sicherung des Stapels | geschlossen (Funktion), mit neuer Lücke 4 | `Sources/StackBackup.swift`, `Views/BackupView.swift`, `Tests/WW0110BackupTests.swift` (inkl. Feld-Abgleich mit `Models.swift`) |
| 27 | Kontrast-Test ohne Ton-Farben, kein Erhöhter Kontrast | geschlossen | `Tests/WW0105ToneContrastTests.swift:36-50`, `Tests/WW0112HighContrastTests.swift` |
| 28 | „Päckchen S/M“ unübersetzt | geschlossen | `Resources/en.lproj/Localizable.strings:740-741` |
| 29 | Kurve: nur letzter Wert | geschlossen | `Views/EarningsExtras.swift:74`, `Views/SpokenHelp.swift:27-31` |
| 30 | Leiste in Systemfarbe | geschlossen | `Views/ItemResultView.swift:470` |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Keine der Lücken liegt nur außerhalb `Apps/Wiederwert`; die CI-Pause steht in Abschnitt 6.

1. **Fotostapel verliert Artikel bei Fehler oder Abbruch.** Fundstelle: `Views/RootView.swift:131-133` (Eintrag wird beim *Start* aus der Warteschlange genommen), `:17` (Warteschlange nur im Speicher). Warum: Nr. 40 (jede Ausnahme mit Ausgang), Nr. 9 (Datenverlust), A19. Scheitert die Auswertung (kein Netz, Guthaben), sagt der Nutzer „Nicht jetzt“ zur Zustimmung, bricht er die Bezahlseite ab oder schließt er die Fehlerseite, ist der Artikel samt Fotos aus der Warteschlange verschwunden. Wird die App beendet, sind alle sortierten Artikel weg. Vorschlag: Eintrag erst in `countsAsScan` (brauchbares Ergebnis) entfernen, beim Schließen ohne Ergebnis an alter Stelle lassen; Warteschlange klein (verkleinerte Fotos) in den App-Daten halten, bis sie leer ist. Test: Start ohne Ergebnis → Eintrag bleibt. **M**
2. **Weitergeben bestätigt den vorgewählten Preis still.** Fundstelle: `Views/ItemResultView.swift:1034-1035` (`pricePreselected = false` schon beim Tipp, der nur zur Börsen-Karte scrollt oder die Vorschau öffnet; „Zurück und ändern“ in der Vorschau macht es nicht rückgängig), Knopfleiste `:446-460` ohne Satz zum Preis, bei AX-Größen fehlt sogar `handoverNotes` (`:448`). Warum: Nr. 37, A12 ⛔, Soll P3. Der Verkäufer erfährt nicht, dass er mit diesem Tipp „30 €“ bestätigt. Vorschlag: über dem Knopf solange vorgewählt eine Zeile „Du bestätigst damit den Preis 30 €“ (auch bei AX-Größen), Bestätigung erst beim echten Teilen bzw. beim Kopieren im Assistenten; Abnahme-Test über Stapel, Summe, CSV und Vorschau (Rest von Lücke 1 der ersten Bewertung). Ob der Tipp überhaupt als Bestätigung gelten darf, bleibt eine Frage an den Inhaber (Abschnitt 6). **S–M**
3. **Satz „Vorgewählt: Mitte der groben Orientierung“ stimmt bei Vorliebe nicht.** Fundstelle: `Views/ItemResultView.swift:1451`, `Resources/de.lproj/Localizable.strings:680`, Vorliebe `Sources/PricePreference.swift:16-31` (0,9 / 1,1, freundlich gerundet), angewendet `Sources/ResultPreselect.swift:22`. Warum: Nr. 38 (keine unbelegte Aussage), A7. Wer „Etwas günstiger“ gewählt hat, liest „Mitte“, sieht aber 10 % weniger. Vorschlag: drei Sätze je Vorliebe („Vorgewählt: etwa 10 % unter der Mitte der groben Orientierung“), Test für alle drei. **S**
4. **Sicherung packt den ganzen Stapel im Hauptfaden.** Fundstelle: `Sources/StackBackup.swift:142-146` (alle Teile mit bis zu 10 Fotos à 2048 px als Base64-JSON in einem Stück), `:150-158` (Einlesen: ganze Datei in den Speicher, Entschlüsseln im Hauptfaden), `Views/BackupView.swift:57-77` (kein Lade-Zustand, Ergebnis nicht angesagt). Warum: A19 ⛔ (keine Abstürze), Nr. 39.8 (Laden gestaltet), Soll F8. Bei 300 Teilen sind das schnell mehrere hundert MB: Hänger, Speicher-Abbruch. Der Test prüft nur 2 kleine Teile. Vorschlag: Schreiben in einer Hintergrund-Aufgabe (Teil für Teil in eine Datei, z. B. Ordner mit JSON plus Fotos als ZIP oder JSON-Zeilen), Fortschritt „Sicherung wird erstellt …“, `Announce.say` für das Ergebnis; Test mit 500 Teilen und Fotos (Zeit und Größe). **M**
5. **Fotostapel und Vorschaubilder: Originalfotos im Speicher und im Hauptfaden.** Fundstelle: `Views/PhotoStackSheet.swift:113-127` (bis zu 40 Originalfotos als `Data`, HEIC 3–6 MB), `:76` (`ItemThumb` darauf), `Views/ThumbCache.swift:22-26` (Schlüssel hasht bei jedem Zeichnen das ganze Foto), `Views/SellPlanView.swift:726` (erste Verkleinerung synchron). Warum: Leistung bei vielen Teilen (Rest von Lücke 23), A19. Vorschlag: Fotos beim Einlesen auf `ItemPhotos.longEdge` verkleinern und nur das behalten; Vorschau über `.task` wie `PhotoThumb` (`ItemPhotosCard.swift`), Schlüssel aus Eintrag-ID und Index statt Inhalt. Test: 40 große Fotos, Zeichnen ohne neues Hashen. **M**
6. **Datenblatt und Doku widersprechen dem Code (neu).** Fundstelle: `APP.md:148` („in Wiederwert 1 bis 3“ Fotos) gegen `Sources/PhotoStack.swift:13` (Fotostapel schickt bis zu 4); `APP.md:33` („Abfang-Test für die nahe Fassung nicht neu gefahren“) gegen `Tests/WW0107DataSheetTests.swift` (Test da und im Nachweis-Lauf grün); `SOLL.md:142` (F8 „offen“) gegen `SOLL.md:513` („gebaut“); eBay-Weg im Abfang-Test ohne Inhaltsprüfung (`Tests/DataSheetTests.swift:298-300`). Warum: Nr. 17 (Datenblatt vollständig, an einer Stelle), Nr. 5, A17. Vorschlag: Fotozeile auf „1 bis 4 (Fotostapel)“; Satz in `APP.md:33` auf „Test vorhanden, grün im Nachweis-Lauf 47997340401“; F8 auf „gebaut (Code), Leistung offen“; einen Abfang-Fall für `EbaySell` mit aufzeichnender Leitung, der jedes gesendete Feld der eBay-Zeile im Datenblatt zuordnet, und einen Fall mit 4 Fotos aus dem Fotostapel. Die Datenschutzseite selbst passt der Koordinator nach dem Ja des Inhabers an (Abschnitt 6). **S–M**
7. **Ansagen beim Erscheinen wiederholen sich oder gehen unter.** Fundstelle: `Views/Quiet.swift:96` (jede `QuietNoticeCard` sagt bei `onAppear` an), betroffen dauernde Karten `Views/StackView.swift:112` (Ladenhüter), `:133` (erster Start) in einem `LazyVStack` (`:152`) – jede Rückkehr auf den Reiter oder Scrollen löst die Ansage neu aus; `Views/BoerseBoardSheet.swift:116` fällt mit dem Bildschirmwechsel zusammen, VoiceOver verschluckt solche Ansagen oft. Warum: Nr. 40 (Ersatz für Nutzertest „VoiceOver“), A19. Vorschlag: Ansage nur für neu entstehende Hinweise (Fehler, kopiert, übernommen; Parameter `announces` an der Karte), Fortschritt nach kurzer Verzögerung oder als Teil des Bildschirm-Titels. Test für die Regel. **S**
8. **Fotos sortieren: Prüfen nur versteckt möglich, nichts angesagt.** Fundstelle: `Views/PhotoStackSheet.swift:91` (Zusammenlegen, Trennen, „Passt so“ nur über langes Drücken; Hinweis nur in der Fußzeile `:50`), `:69-71` („Bitte prüfen“ ohne sichtbaren Knopf), `:36-38` und `:113-127` (Fehlzahl und „x Artikel gefunden“ ohne Ansage). Warum: Nr. 40 (jede Ausnahme mit Ausgang), Leitfaden Frage 5, A19. Vorschlag: bei unsicheren Gruppen sichtbare Knöpfe „Passt so“ und „Trennen“ in der Zeile; nach dem Sortieren `Announce.say("x Artikel gefunden, y nicht geladen")`. **S**
9. **Sammel-Vorschlag: Knöpfe nebeneinander, fremder Stil.** Fundstelle: `Views/BulkSuggestCard.swift:18-24` (`HStack`, `.borderedProminent`). Warum: Nr. 39.3 (nichts abgeschnitten bei größter Schrift), Nr. 39.4 (ein Stil). Vorschlag: `AnyLayout` mit `LargeType.stacks`, Hauptknopf über `SurfacePrimaryButtonStyle`, „Nicht jetzt“ als `TextButton`; in `WW0103LargeTypeTests` aufnehmen. **S**
10. **Zuschnitt: Name spricht VoiceOver-Nutzer mit „ziehen“ an.** Fundstelle: `Resources/de.lproj/Localizable.strings:925` („Ausschnitt, ziehen zum Verschieben“), genutzt `Views/PhotoCropView.swift:109`. Warum: Nr. 40, Wort passt nicht zur Bedienung über Wischen und Aktionen. Vorschlag: Name „Ausschnitt“, die Bedienung steht schon im Hinweis (`crop.area.hint`). **S**

**In Arbeit (Kern-Sitzung), hier nicht doppelt:** „Inserat baut sich beim Warten auf“ (DiscoveryView/ScanFlow, Zweig `claude/konto1-ww-streaming`). Berührt A5 und Soll F12 (Wartezeit); danach dort neu messen.

Insgesamt: **10 offene Lücken ohne Niels-Bezug** (davon 4 Barrierefreiheit: 7 bis 10; 3 Leistung oder Datenverlust: 1, 4, 5). Keine liegt nur im Kern, in der CI, im Vermittler-Kern oder im Börsen-Fenster.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **CI-Pause (außerhalb Apps/Wiederwert):** `scripts/aktive_apps.txt` lässt nur GainPlate bauen (Entscheidung des Inhabers, „bis etwa 9.12.“). Die Pakete WW-0100 bis WW-0116 sind je über einen Wegwerf-Lauf gebaut und getestet (siehe Abschnitt 0, letzter gemeinsamer Stand Lauf 47997340401, 690 Tests); die Haupt-CI von e4wcma selbst baut Wiederwert erst nach der Pause wieder.
- **Datenschutzseite:** `docs/wiederwert/privacy.html` hat vier falsche Sätze (Rückfrage, 1 bis 3 Fotos, Angebot-prüfen-Vermerk an die KI, Löschen nur im Fahrplan) und zwölf fehlende Angaben (`docs/DATENSCHUTZ_ABGLEICH.md`, Abschnitte A und B). Umsetzung zurückgehalten bis zum Ja des Inhabers.
- **Regel für den vorgewählten Preis:** Ob der Tipp auf „Weitergeben“ als Bestätigung gelten darf (Lücke 2).
- **Freigabe der neuen Oberfläche für alle (`NewSurface.released`):** Ohne sie wirken alle Barrierefreiheits- und Zustands-Verbesserungen nur in TestFlight.
- **Gerätetest W-12, Belegfotos 1 bis 8 am aktuellen Stand, VoiceOver und größte Schrift durch Bedienen (Nr. 10):** brauchen einen Bau und ein Gerät oder Simulator.
- **Verdeckter Freigabe-Lauf (P10, V2, F5), Direktvergleich (Nr. 24, A16), Dienst während der Apple-Prüfung (P14), Wiederholbarkeit und Wartezeit neu messen (A9, F11, F12):** Modellwahl und Kosten.
- **eBay verbinden und veröffentlichen (WW-0081, WW-0100):** Schlüssel und Sandbox fehlen; bis dahin ab Werk unsichtbar.
- **Abo-Preis in App Store Connect, Wortlaut Datenschutz und Verantwortlicher, Store-Vergleich am Gerät, echte Menschen:** wie in der ersten Bewertung.

## 7. Grenzen dieser Prüfung

Nur Quelltext gelesen: kein Bau, kein Simulator, keine Fotos. Kontraste habe ich nach der WCAG-Formel aus den Werten im Code gerechnet. Aussagen zu Hängern bei großem Stapel und zum Verschlucken von Ansagen beruhen auf bekanntem Verhalten von iOS und sind am Gerät zu bestätigen. Den Bau habe ich nicht selbst gesehen (Nachweis-Läufe siehe Abschnitt 0); geprüft habe ich zusätzlich, dass genutzte Kern-Schnittstellen (`ScanFlowView(presetImages:)`, `Haptics.tap`, `TextRole.bodyStrong`) und alle Text-Schlüssel (de/en je 1057, keine fehlenden) vorhanden sind.
