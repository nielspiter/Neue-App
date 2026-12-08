# Wiederwert gegen die Messlatte – Neubewertung 8.12.2026 (07:20 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, unverändert). Geprüft wurde der Code von `origin/claude/project-thread-e4wcma` @ `3c8bdf43` (WW-0123, 8.12.2026), Ordner `Apps/Wiederwert`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`), gleiche Methode und Gliederung wie die Bewertung von 06:15 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0615.md`, Stand `6d5ad461`). Seitdem eingemischt: WW-0117 bis WW-0126 und „Soll 3: Inserat baut sich beim Warten auf“ (#368, `Sources/ListingBuildUp.swift`, `proxy/src/stream.ts`, Änderungen in `proxy/src/index.ts`). Der letzte Teil ist **in Arbeit** (Kern-Sitzung, Zweig `claude/konto1-ww-streaming`) und wird hier nicht bewertet. Der Kern wurde nur zum Verständnis gelesen. Ich habe nur gelesen, nichts gebaut, nichts am Gerät gesehen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt (maßgeblich) |
| --- | --- | --- |
| Teil A (40) | 31,4 → **31,4** (33 von 42) | 20,0 → **20,0** (21 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) |
| Eigenes Soll (40) | 29,7 → **29,7** (46 von 62) | 18,1 → **18,1** (28 von 62) |
| **Summe (100)** | 81,1 → **81,1** | 48,1 → **48,1** |

- **Von den 10 Lücken der letzten Bewertung:** **7 geschlossen** (1, 2, 3, 5, 6, 9, 10; bei 2 und 6 bleibt nur ein Teil beim Inhaber), **3 teilweise** (4, 7, 8), 0 offen (Abschnitt 5a).
- **Warum sich keine Zahl bewegt:** Die zehn Pakete haben Lücken *innerhalb* von Punkten geschlossen, die schon „teilweise“ standen und nur durch Bedienen am Gerät auf „erfüllt“ kommen (A7 bleibt wegen der Einzelzahl teilweise, A17 wegen der Datenschutzseite, A19 wegen fehlender Gerätebelege und neuer Leistungs-Stellen, F8 wegen der Speicher-Spitze der Sicherung). Kein Soll-Punkt hat seinen Stand geändert.
- **Bau und Tests:** Jedes Paket hat einen grünen Nachweis-Lauf auf macOS auf einem Wegwerf-Zweig `claude/konto1-ww-XXXX-lauf` (nachgeprüft per `gh api`): WW-0117 48001102127, WW-0118 48001268016, WW-0119 48001273633, WW-0120 48001399554, WW-0121 48001881218, WW-0122 48001668705, WW-0123 48003860183 (722 Tests), WW-0124 48001884805 (706), WW-0125 48001491370, WW-0126 48001497022 (alle `success`). Der Baum des Laufs WW-0123 (`d6b6545f`) unterscheidet sich vom geprüften Stand `3c8bdf43` in `Apps/Wiederwert` und `Packages` nur durch WW-0126 (ein Text-Schlüssel de/en und ein Test). Gewertet als gebaut und im Simulator getestet, nicht als Beleg am Gerät. Die Haupt-CI von e4wcma baut Wiederwert wegen der Pause des Inhabers weiter nicht (`scripts/aktive_apps.txt`: nur GainPlate). Mehrere neue Tests prüfen weiter nur den Quelltext auf Wörter (`WW0123`, `WW0124`, `WW0125`, Teil von `WW0118`), nicht das Verhalten.
- **Sperrpunkte:** A12 im Code erfüllt, jetzt auch ohne stille Bestätigung (Zeile „Mit dem Tipp bestätigst du den Preis …“). A19 bleibt teilweise (am Gerät unbelegt; neue Hauptfaden-Last beim Speichern des Fotostapels; ein Eingabefehler im Profil; enge Knopfreihen in selten besuchten Ansichten). A21 und A20 im Code erfüllt, nicht fotografiert. **Freigabe: nein.**
- **Code-Urteil 81,1 liegt weiter unter 85.**
- **Neu gefunden:** 9 Lücken, die die ersten beiden Runden nicht hatten, davon 3 mit Datenverlust- oder Funktionswirkung (Warteschlange wird beim Neu-Wählen ersetzt, Hänger beim Speichern der Warteschlange, fester Satz im Profil lässt sich nicht tippen). Liste in 5b.
- **Wichtig, unverändert:** Alles gilt nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift`, `released = false`).

## 1. Teil A, Punkt für Punkt

Schema: 2 = erfüllt, 1 = teilweise, 0 = offen. „Code“ ist das Urteil aus dem Quelltext, „gez.“ die gezählte Zahl nach Belegregel. Geändert gegenüber 06:15 UTC: **fett** (nur Begründungen, keine Zahl).

| Nr. | Code | gez. | Begründung | Fundstelle |
| --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | Unverändert. | `Sources/Recipe.swift:47`, `APP.md:70-80` |
| A2 | 2 | 1 | Unverändert. | `Sources/Recipe.swift:54-55` |
| A3 ⛔ | 2 | 1 | Unverändert; Foto am Stand fehlt. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | Unverändert; Preis in App Store Connect alt (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 1 | 1 | Unverändert. Wartegefühl: „Inserat baut sich auf“ eingemischt, aber in Arbeit (nicht bewertet). | `SOLL.md:146`, `Sources/Recipe.swift:142-145` |
| A6 | 2 | 1 | Unverändert (Kern `CoreSettingsView`). | – |
| A7 | 1 | 1 | **Satz zum vorgewählten Preis stimmt jetzt je Vorliebe** (WW-0119). Weiter teilweise: vorgewählt wird eine Einzelzahl; neue Kleinigkeit Lücke 8. | `Sources/ResultPreselect.swift:44-50`, `Views/ItemResultView.swift:1459` |
| A8 | 1 | 1 | Unverändert. | `Views/ListingCheckCard.swift` |
| A9 | 1 | 1 | Messung älter als der Stand. | `SOLL.md:145` |
| A10 | 2 | 1 | Unverändert. | `Views/ItemResultView.swift:270-296` |
| A11 | 2 | 1 | Unverändert. | `Views/FactPickRows.swift` |
| A12 ⛔ | 2 | 1 | **Rest geschlossen:** Über dem Weitergeben-Knopf steht, solange der Preis nur vorgewählt ist, „Mit dem Tipp bestätigst du den Preis 30 €“, auch bei größter Schrift. Abnahme-Test nach Nr. 37 über Stapel, Summe, „Preis offen“, Inserat und CSV vorhanden. Ob der Tipp als Bestätigung gelten darf, bleibt Regelfrage an den Inhaber. | `Views/ItemResultView.swift:449-456`, `Sources/ResultPreselect.swift:37-41`, `Tests/WW0118ConfirmLineTests.swift:24-39` |
| A13 | 1 | 1 | Unverändert (kein Stand/Datum der Orientierung). | `Sources/PriceChoice.swift:67-70` |
| A14 | 2 | 1 | Unverändert. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | Unverändert. | `Views/StackView.swift:102-109` |
| A16 | 1 | 1 | Direktvergleich fehlt (Nr. 24). | – |
| A17 | 1 | 1 | **Datenblatt stimmt jetzt mit dem Code** (1 bis 4 Fotos, Abfang mit 4 Fotos und eBay-Weg mit Feldliste, WW-0122). Weiter teilweise: Datenschutzseite mit 4 falschen Sätzen wartet auf den Inhaber; Abfang-Tests nur im Nachweis-Lauf. | `APP.md:148`, `Tests/DataSheetTests.swift:210`, `Tests/WW0122EbayDataSheetTests.swift:33-60` |
| A21 ⛔ | 2 | 1 | Unverändert. | `Localizable.strings` `core.consent.*` |
| A18 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:14-76` |
| A19 ⛔ | 1 | 1 | **Risiken verschoben:** Sicherung und Vorschaubilder laufen im Hintergrund, Fotostapel hält nur verkleinerte Fotos. Neu: Warteschlange wird bei jeder Änderung im Hauptfaden als JSON mit allen Fotos geschrieben (Lücke 2), Sicherung lädt beim Erstellen weiter alle Fotos im Hauptfaden (Lücke 3), fester Satz im Profil lässt sich nicht normal tippen (Lücke 4), Knopfreihen in selten besuchten Ansichten ohne Umbruch (Lücke 5). Am Gerät unbelegt. | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 33/42 → 31,4. Gezählt 21/42 → 20,0.

## 2. Teil B, Gruppe B4 (Verkaufen)

| Nr. | Code | gez. | Begründung | Fundstelle |
| --- | --- | --- | --- | --- |
| B4.1 | 2 | 1 | Unverändert. | `Sources/BoerseSetup.swift:28` |
| B4.2 | 2 | 1 | Unverändert; die drei Vorliebe-Sätze sagen „grobe Orientierung“, kein „Marktwert“. | `Resources/de.lproj/Localizable.strings:685-690` |
| B4.3 | 2 | 1 | Unverändert. | `Sources/BoerseAssistant.swift` |
| B4.4 | 2 | 1 | Unverändert. | `Views/BargainView.swift` |

Code 8/8 → 20,0. Gezählt 4/8 → 10,0.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile hat ihren Stand geändert. Nur zur Begründung:

| Nr. | Code | gez. | Kurzbegründung | Fundstelle |
| --- | --- | --- | --- | --- |
| F8 | 1 | 1 | Schreiben und Lesen der Datei jetzt im Hintergrund, mit Lade-Zustand und Ansage (WW-0120). Bleibt „teilweise“: Beim Erstellen werden im Hauptfaden alle Felder aller Teile samt Fotos (Hauptfoto, Freisteller, Zuschnitt, bis 10 Aufnahmefotos) in eine Liste kopiert; das lädt bei großem Stapel alle Fotos auf einmal in den Speicher. Einlesen hält die ganze Datei im Speicher und legt alles mit einem `save` an. Der Test nutzt 500 Teile mit 4 KB-Fotos, nicht echte Größen. `SOLL.md:142` ist jetzt richtig („gebaut, am Gerät unbelegt“). | `Views/BackupView.swift:74`, `Sources/StackBackup.swift:141-188`, `Tests/WW0120BackupStreamingTests.swift:30` |

Code 46/62 → 29,7. Gezählt 28/62 → 18,1.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

Diesmal auch die selten besuchten Ansichten gelesen (Börsen-Einrichtung, eBay-Karte, fester Satz, Alle prüfen, Häkchen-Tafel, Einnahmen nach Zeitraum, Sicherung).

| Bildschirm | Gut (neu seit 06:15) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Stapel | Dauernde Karten (erster Start, Ladenhüter) sagen nicht mehr an (`StackView.swift:112`, `:133`); Sammel-Vorschlag untereinander bei AX-Größen, Hauptknopf der neuen Oberfläche (`BulkSuggestCard.swift:19-28`) | Fehler-Hinweis (`StackView.swift:96`) bleibt bis zum Tipp stehen und wird bei jeder Rückkehr wieder angesagt – Lücke 9 |
| Ergebnis/Formular | Bestätigungs-Zeile mit Betrag auch bei AX-Größen (`ItemResultView.swift:449-456`); Satz je Preis-Vorliebe | `handoverNotes` fehlt bei AX-Größen weiter (`:448`, bewusst, kein Abzug) |
| Fotos sortieren | Sichtbare Knöpfe „Passt so“ und „Letztes Foto abtrennen“ bei unsicheren Gruppen, umbrechend (`PhotoStackSheet.swift:82-96`); Ergebnis angesagt (`:154`) | „Zusammenlegen“ und „Entfernen“ nur über langes Drücken oder VoiceOver-Aktionen (`:108-126`) – Lücke 1 |
| Sicherung | Lade-Zustand mit Wort, Knöpfe gesperrt, Ergebnis angesagt (`BackupView.swift:41-49`, `:69-103`) | Fehlertext beim *Erstellen* fragt „Ist es eine Wiederwert-Sicherung?“ – Lücke 3 |
| Häkchen-Tafel | Fortschritt erst nach dem Bildschirmwechsel angesagt (`BoerseBoardSheet.swift:117`) | Knopf unten im Systemstil auf Systemgrund (`:131-142`) – Lücke 5 |
| Alle prüfen (`AllCheckSheet`) | Überspringen/Bestätigen, Unsicheres nicht vorausgewählt | Zwei Knöpfe immer nebeneinander, Systemstil, Systemgrund (`:117-134`); Fortschritt „Teil 2 von 6“ und „Fertig“ nicht angesagt (`:85`, `:107-108`) – Lücken 5, 6 |
| Fester Satz (`SignatureCard`) | Titel als Überschrift | Zwei Knöpfe nebeneinander im Systemstil (`:26-39`) – Lücke 5; Profil-Zeile verschluckt Leerzeichen – Lücke 4 |
| eBay-Karte (ab Werk unsichtbar) | Wörter, 44 pt | Kein Lade-Zustand beim Veröffentlichen, Ergebnis nicht angesagt, Abbruch der Anmeldung gilt als Fehler (`EbayConnectCard.swift:197-203`, `:259-266`) – Lücke 7 |
| Börsen-Einrichtung | Überschriften, Auswahl als „ausgewählt“, Menü statt Segmente bei AX | – (nur Lücke 8 zur Preis-Vorliebe) |
| Einnahmen nach Zeitraum | Segmente untereinander bei AX, `isSelected` | Titel ohne Überschrift, Betragszeilen nebeneinander auch bei AX (`EarningsPeriodCard.swift:165`, `:191-197`) – Lücke 10 |
| Zuschnitt | Name „Ausschnitt“ ohne „ziehen“ (de/en) | – |
| Ganze App | | Tests weiter überwiegend Quelltext-Suche; Läufe nur als Wegwerf-Nachweis |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 10 Lücken der Bewertung von 06:15 UTC

| Nr. | Lücke | Stand | Fundstelle / Beleg |
| --- | --- | --- | --- |
| 1 | Fotostapel verliert Artikel bei Fehler oder Abbruch | **geschlossen** | Eintrag wird erst bei brauchbarem Ergebnis entfernt: `Views/RootView.swift:73-80` (in `countsAsScan`, `output.isUsable`), Start merkt nur die Kennung `:140`, Schließen ohne Ergebnis lässt ihn stehen `:122-126`; Regel `Sources/PhotoStack.swift:97-100`; Warteschlange bleibt nach Beenden erhalten `Sources/PhotoStackStore.swift`, `RootView.swift:148-149`, gelöscht mit „Alle Daten löschen“ `Views/OtherViews.swift:362`; Test `Tests/WW0117PhotoStackQueueTests.swift`. Folgelücken neu: 1 (Neu-Wählen ersetzt die Liste), 2 (Speichern im Hauptfaden) |
| 2 | Weitergeben bestätigt den vorgewählten Preis still | **geschlossen (Code)** | Zeile mit Betrag `Views/ItemResultView.swift:449-456`, auch bei AX-Größen (Quelltext-Test `WW0118ConfirmLineTests.swift:41-48`); Abnahme über Stapel, Summe, „Preis offen“, Inserat, CSV `:24-39`. Regelfrage an den Inhaber bleibt (Abschnitt 6) |
| 3 | Satz „Mitte“ stimmt bei Vorliebe nicht | **geschlossen** | `Sources/ResultPreselect.swift:44-50`, `Views/ItemResultView.swift:1459`, `Resources/de.lproj/Localizable.strings:685`, `:689-690` (en gleich), Test `WW0119PreselectLabelTests.swift`. Kleiner neuer Rand als Lücke 8 |
| 4 | Sicherung packt den ganzen Stapel im Hauptfaden | **teilweise** | Schreiben Teil für Teil im Hintergrund `Sources/StackBackup.swift:141-167`, Lesen im Hintergrund `:170-178`, Lade-Zustand und Ansage `Views/BackupView.swift:41-49`, `:69-103`. Rest: Abschreiben aller Teile samt Fotos im Hauptfaden `BackupView.swift:74`; Einlesen hält die ganze Datei und alle Teile im Speicher, ein `save` für alles `StackBackup.swift:181-188`; der Kommentar `:141` („nie der ganze Stapel samt Fotos auf einmal im Speicher“) stimmt so nicht; Test mit 4-KB-Fotos `WW0120BackupStreamingTests.swift:30`. Weiter als Lücke 3 |
| 5 | Fotostapel/Vorschaubilder: Originale im Speicher und Hauptfaden | **geschlossen** | Originale sofort im Hintergrund auf 2048 px verkleinert, Aufnahmezeit vorher gelesen `Sources/PhotoStack.swift:67-85`, `Views/PhotoStackSheet.swift:137-150`; Vorschaubild nur aus dem Speicher oder per `.task` im Hintergrund `Views/SellPlanView.swift:722-751`, `Views/ThumbCache.swift:21-40`; Schlüssel ohne Hashen des ganzen Fotos `:23-29`; Test `WW0121PhotoStackMemoryTests.swift` |
| 6 | Datenblatt und Doku widersprechen dem Code | **geschlossen** | `APP.md:148` („1 bis 4“), `APP.md:33`, `SOLL.md:142`; Abfang mit 4 Fotos `Tests/DataSheetTests.swift:210`; eBay-Weg mit Feldliste gegen Datenblatt `Tests/WW0122EbayDataSheetTests.swift:33-60`. Die Datenschutzseite bleibt beim Inhaber (Abschnitt 6) |
| 7 | Ansagen wiederholen sich oder gehen unter | **teilweise** | Schalter `announces` `Views/Quiet.swift:88-99`, dauernde Karten still `StackView.swift:112`, `:133`, `:627`, `OtherViews.swift:135`, `BoerseAssistantView.swift:150`; Fortschritt nach Wechsel `Views/SpokenHelp.swift:18-25`, `BoerseBoardSheet.swift:117`. Rest: Fehler-Hinweis im Stapel bleibt stehen und sagt bei jeder Rückkehr wieder an (`StackView.swift:96`); Blatt „Grenze erreicht“ sagt beim Erscheinen des Blatts an (`RootView.swift:219`). Weiter als Lücke 9 |
| 8 | Fotos sortieren: Prüfen nur versteckt, nichts angesagt | **teilweise** | Sichtbare Knöpfe „Passt so“/„Letztes Foto abtrennen“ `Views/PhotoStackSheet.swift:82-96`; Ergebnis-Ansage `:154`, Text `Sources/PhotoStack.swift:88-90`. Rest: „Zusammenlegen“ und „Entfernen“ nur über langes Drücken (`PhotoStackSheet.swift:108-126`, Hinweis nur in der Fußzeile `Localizable.strings:420`). Weiter in Lücke 1 |
| 9 | Sammel-Vorschlag: Knöpfe nebeneinander, fremder Stil | **geschlossen** | `Views/BulkSuggestCard.swift:19-28`, Test `WW0125BulkSuggestLayoutTests.swift` (nur Quelltext) |
| 10 | Zuschnitt-Name „ziehen“ | **geschlossen** | `Resources/de.lproj/Localizable.strings:935` „Ausschnitt“, en „Crop area“; Test `WW0126CropNameTests.swift` |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Keine der Lücken liegt nur außerhalb `Apps/Wiederwert`; die CI-Pause steht in Abschnitt 6. Lücken 1 bis 4 sind neu oder Folge der neuen Pakete; 5 bis 7 und 10 sind älterer Code, den die ersten beiden Runden nicht gelesen haben.

1. **Fotos sortieren: Neu wählen ersetzt die gespeicherte Warteschlange ohne Rückfrage; Entfernen nur versteckt (neu).** Fundstelle: `Views/PhotoStackSheet.swift:26` (Knopf „Andere Fotos wählen“, sobald Einträge da sind), `:152` (`entries = PhotoStack.entries(...)` überschreibt die Liste), `:108-126` („Zusammenlegen“, „Entfernen“ nur im Kontextmenü und als VoiceOver-Aktion), `Resources/de.lproj/Localizable.strings:415`, `:420`. Warum: Nr. 40 (jede Ausnahme mit Ausgang, Wiederholung billiger als Neuerfassung), Fassung 3.0 Nr. 9 (Datenverlust), A19. Seit WW-0117 bleibt die Warteschlange über Tage erhalten; wer weitere Fotos sortieren will, verliert alle noch nicht ausgewerteten Artikel. Und ein Artikel, der nie ein brauchbares Ergebnis bekommt (z. B. „nicht erkannt“), steht nach jedem Schließen wieder oben im automatisch geöffneten Blatt; der einzige Ausweg ist langes Drücken. Vorschlag: neue Gruppen hinten anhängen (Knopf „Weitere Fotos hinzufügen“) oder vor dem Ersetzen fragen; „Entfernen“ als sichtbarer Textknopf in jeder Zeile (mindestens nach einem gescheiterten Versuch); Test: Liste mit 3 Einträgen, neu wählen → 3 + neue. **S**
2. **Warteschlange wird bei jeder Änderung im Hauptfaden mit allen Fotos geschrieben (neu).** Fundstelle: `Views/RootView.swift:148-149` (`onChange(of: photoStack)` → `PhotoStackStore.save`, `onAppear` → `load`), `Sources/PhotoStackStore.swift:13-28` (ganze Liste als ein JSON, Fotos als Base64, synchron). Warum: Nr. 39.6 (nichts ruckelt), A19. Bei 40 Fotos à 0,4–0,9 MB (`Sources/ItemPhotos.swift:8-10`) sind das 20–50 MB JSON, kodiert und geschrieben bei jedem Tipp auf „Passt so“, „Trennen“, „Entfernen“, nach jedem Ergebnis und beim App-Start gelesen. Spürbares Stocken ist wahrscheinlich. Vorschlag: je Eintrag ein Ordner mit JPEG-Dateien plus kleiner Index-Datei; Speichern entprellt in einer Hintergrund-Aufgabe; Laden in `.task`. Test mit 40 Fotos à 800 KB: Zeit im Hauptfaden unter 50 ms. **S–M**
3. **Sicherung: Speicher-Spitze und falscher Fehlertext (Rest von Lücke 4).** Fundstelle: `Views/BackupView.swift:74` (`items.map(StackBackup.Item.init)` im Hauptfaden lädt alle Fotos aller Teile aus dem Speicher), `Sources/StackBackup.swift:170-188` (ganze Datei dekodiert, alle Teile auf einmal angelegt, ein `save`), `:141` (Kommentar stimmt nicht), `Localizable.strings:1102` („Ist es eine Wiederwert-Sicherung?“ erscheint auch, wenn das *Erstellen* scheitert, z. B. Speicher voll). Warum: A19 ⛔, Nr. 39.8, Nr. 38 (keine unbelegte Aussage im Kommentar ist nur Doku, der Fehlertext ist sichtbar), Soll F8. Vorschlag: Erstellen über einen eigenen `ModelContext` im Hintergrund Teil für Teil lesen und schreiben; Einlesen in Stücken (z. B. 20 Teile je `save`); eigener Text `backup.make.failed` („Die Sicherung ließ sich nicht erstellen. Ist genug Speicher frei?“); Test mit echten Fotogrößen (z. B. 300 Teile à 3 MB, Speicher-Spitze messen). **M**
4. **Fester Satz im Profil lässt sich nicht normal tippen (neu, älterer Code WW-0094).** Fundstelle: `Views/SignatureCard.swift:52-53` (`set: { stored = ListingSignature.clean($0) }` bei jedem Tastendruck), `Sources/ListingSignature.swift:33-36` (`clean` entfernt Leerzeichen am Ende). Wer „Tierfreier Nichtraucherhaushalt“ Wort für Wort tippt, verliert das Leerzeichen sofort und bekommt „TierfreierNichtraucherhaushalt“; nur Einfügen funktioniert. Warum: Nr. 30 (Grundablauf „bearbeiten“), Nr. 40, A19. Vorschlag: lokaler `@State`-Text, `clean` erst beim Verlassen des Felds (`onSubmit`/Fokusverlust) speichern, so wie es die Stapel-Karte schon macht (`SignatureCard.swift:19-25`); Test der Regel „Leerzeichen am Ende bleibt beim Tippen“. **S**
5. **Selten besuchte Ansichten: Knopfreihen ohne Umbruch und im Systemstil (neu, älterer Code).** Fundstelle: `Views/SignatureCard.swift:26-39` (`HStack`, `.borderedProminent`/`.bordered`), `Views/AllCheckSheet.swift:117-134` (`HStack`, Systemstil, `Color(uiColor: .systemBackground)`), `Views/BoerseBoardSheet.swift:131-142` (`.borderedProminent`, Systemgrund), `Views/EbayConnectCard.swift:197-216` (`.borderedProminent`, Kern-`Card` statt `surfaceCard`). Warum: Nr. 39.3 (nichts abgeschnitten bei größter Schrift), Nr. 39.4 (ein Stil), A19. Gleiches Muster wie die geschlossene Lücke 9 und die alte Lücke 30 (Leiste im Seitengrund). Vorschlag: `LargeType.stacks` mit `AnyLayout`, Hauptknopf `SurfacePrimaryButtonStyle`, Nebenknopf `TextButton`, Leiste mit `ToneContrast.barBackground(surfaceOn:)`; die vier Dateien in `WW0103LargeTypeTests` aufnehmen. **S–M**
6. **Alle prüfen: Fortschritt und Ende nicht angesagt (neu).** Fundstelle: `Views/AllCheckSheet.swift:85` („Teil 2 von 6“ nur sichtbar), `:107-108` („Fertig: 6 Teile geprüft.“ nur sichtbar), `:144-148` (`next()` ohne Ansage). Warum: Nr. 40 (Ersatz für Nutzertest VoiceOver), A19; die Häkchen-Tafel macht es schon (`BoerseBoardSheet.swift:117`). Vorschlag: in `next()` `Announce.sayAfterTransition` mit Fortschritt bzw. Ende. **S**
7. **eBay-Karte: Veröffentlichen ohne Lade-Zustand, Abbruch gilt als Fehler (neu, ab Werk unsichtbar).** Fundstelle: `Views/EbayConnectCard.swift:197-203` (nur gesperrter Knopf, kein „Wird veröffentlicht …“, Ergebnis nicht angesagt), `:259-266` (bricht der Nutzer die Anmeldung im Systemfenster ab, steht „Die Verbindung hat nicht geklappt“). Warum: Nr. 39.8 (Laden und Fehler gestaltet), Nr. 40. Wirkung gering, solange eBay ohne Schlüssel unsichtbar ist. Vorschlag: `ProgressView` mit Text während `publishing`, `Announce.say` für Erfolg und Fehler, `ASWebAuthenticationSessionError.canceledLogin` still behandeln. **S**
8. **Preis-Vorliebe aus der ersten Börsen-Einrichtung wirkt nicht auf den gerade vorgewählten Preis (neu).** Fundstelle: Vorwahl einmal beim Erscheinen `Views/ItemResultView.swift:499-503`; der erste Tipp auf „Weitergeben“ öffnet die Einrichtung mit der Vorliebe-Wahl (`:1036-1040`, `Views/BoerseSetupView.swift:92-98`), nach „Fertig“ geht es sofort weiter und bestätigt den alten Preis (`ItemResultView.swift:561-563`, `:1043`). Warum: Nr. 37 (eigener Schritt), Nr. 40 (eindeutig, was gespeichert wird), A7. Wer dort „Etwas günstiger“ wählt, gibt dieses Teil trotzdem zur Mitte weiter, ohne die Zeile mit dem neuen Betrag gesehen zu haben. Vorschlag: nach der Einrichtung, solange der Preis nur vorgewählt ist, neu vorwählen und nicht automatisch weitergeben (Zeile mit Betrag zeigen, zweiter Tipp). Test der Regel. **S**
9. **Ansagen: Rest von Lücke 7.** Fundstelle: `Views/StackView.swift:96` (Fehler-Hinweis bleibt bis zum Tipp stehen, liegt im `LazyVStack` und sagt bei jeder Rückkehr auf den Reiter und beim Scrollen erneut an), `Views/RootView.swift:219` (Blatt „Grenze erreicht“ sagt beim Erscheinen des Blatts an, oft verschluckt). Warum: Nr. 40, A19. Vorschlag: Ansage des Fehlers einmal beim Entstehen in `failureHandler` (`RootView.swift:160-165`) statt in der Karte (`announces: false` an der Karte); im Blatt `Announce.sayAfterTransition`. **S**
10. **Einnahmen nach Zeitraum: Überschrift und große Schrift (neu, älterer Code DA-Z2-0011).** Fundstelle: `Views/EarningsPeriodCard.swift:165` (Titel ohne `.sectionHeader()`), `:191-197` (Bezeichnung und Betrag bei AX-Größen weiter nebeneinander, langer Betrag drückt das Wort zusammen). Warum: Nr. 39.3, Nr. 40, A19. Vorschlag: `.sectionHeader()`; Zeilen mit `LargeType.stacks` untereinander. **S**

**In Arbeit (Kern-Sitzung), hier nicht bewertet:** „Inserat baut sich beim Warten auf“ (`Sources/ListingBuildUp.swift`, `Sources/Recipe.swift:142-145`, Vermittler `proxy/src/stream.ts` und `proxy/src/index.ts`, Zweig `claude/konto1-ww-streaming`). Schon auf e4wcma eingemischt (#368), nur mit neuer Oberfläche. Berührt A5, Soll F12 und das Datenblatt (gleiche Angaben, aber neuer Übertragungsweg); nach Abschluss dort neu prüfen.

Insgesamt: **10 offene Lücken ohne Niels-Bezug** (Datenverlust oder Funktion: 1, 4; Leistung: 2, 3; Barrierefreiheit und Zustände: 5, 6, 7, 9, 10; Preislogik: 8). Keine liegt nur im Kern, in der CI, im Vermittler-Kern oder im Börsen-Fenster.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **CI-Pause (außerhalb Apps/Wiederwert):** `scripts/aktive_apps.txt` lässt nur GainPlate bauen (Entscheidung des Inhabers, „bis etwa 9.12.“). WW-0117 bis WW-0126 sind je über einen Wegwerf-Lauf gebaut und getestet (Abschnitt 0); der gemeinsame Stand entspricht Lauf 48003860183 plus WW-0126.
- **Datenschutzseite:** `docs/wiederwert/privacy.html` hat weiter vier falsche Sätze und zwölf fehlende Angaben (`docs/DATENSCHUTZ_ABGLEICH.md`); seit WW-0122 ist dort zusätzlich „1 bis 4 Fotos“ nachzuziehen. Wartet auf das Ja des Inhabers.
- **Regel für den vorgewählten Preis:** Ob der Tipp auf „Weitergeben“ (jetzt mit sichtbarem Satz und Betrag) als Bestätigung gelten darf.
- **Freigabe der neuen Oberfläche für alle (`NewSurface.released`).**
- **Gerätetest W-12, Belegfotos 1 bis 8 am aktuellen Stand, VoiceOver und größte Schrift durch Bedienen (Nr. 10)**, dazu Speicher und Tempo von Sicherung und Fotostapel mit echtem großem Stapel.
- **Verdeckter Freigabe-Lauf (P10, V2, F5), Direktvergleich (Nr. 24, A16), Dienst während der Apple-Prüfung (P14), Wiederholbarkeit und Wartezeit neu messen (A9, F11, F12).**
- **eBay verbinden und veröffentlichen (WW-0081, WW-0100):** Schlüssel und Sandbox fehlen.
- **Abo-Preis in App Store Connect, Wortlaut Datenschutz und Verantwortlicher, Store-Vergleich am Gerät, echte Menschen:** unverändert.

## 7. Grenzen dieser Prüfung

Nur Quelltext gelesen: kein Bau, kein Simulator, keine Fotos. Die grünen Nachweis-Läufe habe ich über die GitHub-Schnittstelle nachgesehen (Status `success`, Kopf-Stände), nicht ihre Protokolle. Aussagen zu Stocken und Speicher (Lücken 2, 3) beruhen auf Dateigrößen aus dem Code und bekanntem Verhalten von iOS und sind am Gerät zu bestätigen. Der Tippfehler im Profil (Lücke 4) folgt aus dem bekannten Verhalten einer SwiftUI-Bindung, die bei jeder Änderung bereinigt; am Gerät mit einem Satz aus zwei Wörtern sofort prüfbar. „Inserat baut sich beim Warten auf“ wurde bewusst nicht bewertet.
