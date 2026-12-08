# Messlatte auf Wiederwert, Stand e4wcma 6e7a1fe8, 8.12.2026

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`). Geprüft wurde der Code von `origin/claude/project-thread-e4wcma` @ `6e7a1fe8` (8.12.2026, 03:08 UTC), Ordner `Apps/Wiederwert`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Der Kern wurde nur zum Verständnis gelesen. Ich habe nur gelesen, nichts gebaut und nichts am Gerät gesehen.

## 0. Ergebnis in Kürze

| | Code-Urteil (was im Quelltext steht) | Gezählt nach Belegregel (maßgeblich) |
| --- | --- | --- |
| Teil A (40) | 32 von 42 → **30,5** | 21 von 42 → **20,0** |
| Teil B4 (20) | 7 von 8 → **17,5** | 4 von 8 → **10,0** |
| Eigenes Soll (40) | 43 von 62 → **27,7** | 27 von 62 → **17,4** |
| **Summe (100)** | **75,7** | **47,4** |

- **Warum zwei Zahlen:** Die Messlatte sagt, dass „erfüllt“ nur aus Code als „teilweise“ zählt, sobald ein Foto oder eine Messung möglich wäre („Belegstufe je Punkt“). Die Belegfotos müssen außerdem neuer sein als der letzte Code-Stand. Die privaten Bilder der neuen Oberfläche (`privat-w01` bis `w07`, Commit `93464914`, 6.12.) sind älter als der Stand vom 8.12. Seit dem 6.12. kamen über 20 Pakete dazu (WW-0075 bis WW-0101). Die CI baut Wiederwert zurzeit nicht (`scripts/aktive_apps.txt`: nur GainPlate bis etwa 9.12.). Deshalb ist kein Punkt mit einem gültigen Beleg belegt.
- **Sperrpunkte nur teilweise erfüllt:** A12 (vorgewählter Preis gilt als bestätigt, siehe Lücke 1) und A19 (Technik: CI pausiert, abgeschnittene Inhalte bei größter Schrift, siehe Lücken 3 bis 9). A21 und A20 sind im Code erfüllt, aber nicht am aktuellen Stand fotografiert. **Freigabe: nein.**
- Auch das Code-Urteil (75,7) liegt unter 85. Die Stufe „Einreichbar“ fehlt also schon vor den Belegen.

## 1. Teil A, Punkt für Punkt

Schema: 2 = erfüllt, 1 = teilweise, 0 = offen. „Code“ ist das Urteil aus dem Quelltext, „gez.“ die gezählte Zahl nach Belegregel.

| Nr. | Code | gez. | Begründung | Fundstelle |
| --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 3 Teile gratis ohne Ablauf; ein misslungener Versuch zählt nicht. | `Sources/Recipe.swift:47`, `APP.md:70-80` |
| A2 | 2 | 1 | Der Kern zeigt den Preis im Fragebogen, mit eigenem Beispielpreis 39,99 €. | `Sources/Recipe.swift:54-55`, `Sources/Recipe.swift:73-75` |
| A3 ⛔ | 2 | 1 | Ruhige Bezahlseite des Kerns mit Preis, Testzeit, Gratis-Zeile und Grenzen; Foto am aktuellen Stand fehlt. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | Nur Jahres- und Monatsabo, kein Wochenabo. Der Preis in App Store Connect ist noch alt (Inhaber). | `Sources/Recipe.swift:51-55`, `SOLL.md:50` |
| A5 | 1 | 1 | Keine Zusatzkäufe. Ob die künstliche Wartezeit wirklich weg ist, ist seit 28.11. nicht nachgeprüft (F12). | `SOLL.md:146` |
| A6 | 2 | 1 | Kündigen und Verwalten stehen im Profil des Kerns; kein aktuelles Foto. | Kern `CoreSettingsView` |
| A7 | 1 | 1 | Die grobe Orientierung steht als Spanne mit „etwa“. Der vorgewählte Preis ist aber eine einzelne Zahl ohne Sicherheitsstufe am Wert. | `Sources/PriceChoice.swift:67-70`, `Sources/ResultPreselect.swift:18-24` |
| A8 | 1 | 1 | Die Belegregel begründet Angaben. Ein „weil“ an jeder Kernaussage ist nicht durchgehend sichtbar. | `Views/ListingCheckCard.swift` |
| A9 | 1 | 1 | Ergebnisse werden gespeichert. Die Messung der Stabilität stammt vom 29.11. und ist älter als der Stand. | `SOLL.md:145` |
| A10 | 2 | 1 | Eigene Seite „nicht erkannt“ und Hinweis auf eine Nahaufnahme. | `Views/ItemResultView.swift:268-284`, `:589-605` |
| A11 | 2 | 1 | Korrigieren und neu auswerten; Auswahlzeilen für Marke, Größe und Zustand. | `Views/FactPickRows.swift:58-66` |
| A12 ⛔ | 1 | 1 | **Der automatisch vorgewählte Preis bekommt die Herkunft `.chosen` und gilt damit als bestätigt** (Verstoß gegen Nr. 37). | `Sources/ResultPreselect.swift:21`, `Sources/PriceChoice.swift:30-33`, `Sources/Models.swift:130-136` |
| A13 | 1 | 1 | „Grobe Orientierung“ und der Weg zu verkauften Artikeln sind da, aber ohne Datum oder Stand der Preis-Orientierung am Ergebnis. | `Sources/PriceChoice.swift:67-70` |
| A14 | 2 | 1 | Je Teil genau eine nächste Aufgabe; nach der Übergabe die Seite „Nächstes offenes Teil“. | `Sources/StackRowContent.swift`, `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | Stapel, Einnahmen mit Verlauf und Ladenhüter-Erinnerung. | `Views/OtherViews.swift:120-170`, `Views/StackView.swift:96-101` |
| A16 | 1 | 1 | Rechnen auf dem Gerät („Dir bleiben“, CSV) ist da. Nach Nr. 24 zählt A16 aber erst nach dem Direktvergleich. | `Views/StackView.swift:201-203` |
| A17 | 1 | 1 | Die Sätze sind ehrlich (`q.welcome.b3.new`). Der Abfang-Test läuft aber nur mit ausgeschalteter neuer Oberfläche, und die PLZ fehlt im Datenblatt. | `Resources/de.lproj/Localizable.strings:13`, `APP.md:142-167` |
| A21 ⛔ | 2 | 1 | Eigene Zustimmungsseite mit dem Dienstnamen (OpenAI) vor dem ersten Senden. | `Localizable.strings:834-844` |
| A18 | 1 | 1 | Sechs Fragebogen-Seiten (Begrüßung, Märkte, Erfahrung, Monatsziel, „Das füllt Wiederwert aus“, Ziel). Bei „Erfahrung“ ist kein Nutzen für das Ergebnis erkennbar. | `Sources/Recipe.swift:14-76` |
| A19 ⛔ | 1 | 1 | Gerade nicht gebaut (CI-Pause). Bei größter Schrift sind mehrere Ansichten abgeschnitten oder zu eng (Lücken 3 bis 9). | `scripts/aktive_apps.txt`; siehe Abschnitt 4 |
| A20 ⛔ | 2 | 1 | Eigene Farbe Violett, eigener Ablauf (Stapel → Inserat → Börsen), eigene Texte. Kein Nebeneinander-Foto am Stand. | `Sources/Design/SurfaceStyle.swift:107-131` |

## 2. Teil B, Gruppe B4 (Verkaufen)

| Nr. | Code | gez. | Begründung | Fundstelle |
| --- | --- | --- | --- | --- |
| B4.1 | 2 | 1 | Euro, deutsche Plattformen zuerst, Börsen nach Land vorausgewählt. | `Sources/BoerseSetup.swift:28` |
| B4.2 | 1 | 1 | „Geschätzt → erzielt“ ist getrennt. Die Preis-Vorliebe heißt aber „Marktwert“ und meint dabei nur die Mitte der KI-Orientierung. | `Localizable.strings:1049` (EN „Market value“) |
| B4.3 | 2 | 1 | Mängel werden in den Text gezwungen (`ensuringFlaws`), Zustand als feste Stufen, gemeinsame Export-Fälle. | `Sources/Selling.swift:730`, `Tests/export-faelle.json` |
| B4.4 (sinngemäß) | 2 | 1 | Die Orientierung und der Link zu verkauften Artikeln liegen nicht hinter einer harten Schranke. | `Views/BargainView.swift` |

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

| Nr. | Code | gez. | Kurzbegründung | Fundstelle |
| --- | --- | --- | --- | --- |
| P1 | 2 | 1 | Formular-Reihenfolge nach `ResultForm.sections`. | `Views/ItemResultView.swift:294-306` |
| P2 | 2 | 1 | Eine Belegregel für alle Ausgaben, mit Tests. | `Tests/ExportCasesTests.swift` |
| P3 | 1 | 1 | Die „bewusste Wahl“ ist durch die automatische Vorwahl (`.chosen`) aufgeweicht. | `Sources/ResultPreselect.swift:21` |
| P4 | 1 | 1 | Gebaut, am iPhone ungeprüft (W-12). | `APP.md:82-92` |
| P5 | 2 | 1 | Arbeitsliste, „brauchen dich“, Zahlen als Filter. | `Views/StackView.swift:349-395` |
| P6 | 2 | 1 | „Dir bleiben“ mit „vor Versandkosten“. | `Views/ItemResultView.swift` (`chosenPrice`) |
| P7 | 2 | 1 | Angebot prüfen ohne Urteil, solange ein Vergleich fehlt. | `Views/BargainView.swift` |
| P8 | 2 | 1 | Erster Start mit Mustertext; die Bezahlseite trennt Gratis-Teile und Testtage. | `Sources/Recipe.swift:95-110` |
| P9 | 2 | 1 | Texte vorhanden. | Localizable |
| P10 | 0 | 0 | Kein Freigabe-Protokoll im Repo. | `SOLL.md:79-81` |
| P11 | 1 | 1 | Code und `HandoverTests` da; der Gerätetest fehlt. | `APP.md:82-92` |
| P12 | 2 | 1 | `Selling.platformGaps`. | `APP.md:56-68` |
| P13 | 2 | 1 | Ein gescheiterter Versuch zählt nicht. | `APP.md:70-80` |
| P14 | 0 | 0 | Dienst während der Apple-Prüfung: offen. | `SOLL.md:116` |
| P15 | 1 | 1 | Rest (a) offen. | `SOLL.md:117` |
| V1 | 1 | 1 | Drei Texte da; die Übergabe ist ungeprüft. | `SOLL.md:126` |
| V2 | 1 | 1 | Regel da; der verdeckte Lauf fehlt. | `SOLL.md:127` |
| V3 | 2 | 1 | Stapel, Fahrplan, Ladenhüter. | `Views/StackView.swift` |
| V4 | 2 | 1 | Ehrliches Geld. | `Views/OtherViews.swift` |
| F1 | 2 | 1 | Nur Euro. | – |
| F2 | 2 | 1 | Nur Jahr und Monat. | `Sources/Recipe.swift` |
| F3 | 1 | 1 | Die Vorliebe „Marktwert“ wirkt wie ein Wertversprechen. | `Localizable.strings:1049` |
| F4 | 1 | 1 | Beweis offen (W-12). | – |
| F5 | 1 | 1 | Lauf offen; Maße inzwischen als Zeile da (`ItemDimensions`). | `Sources/ItemQuantity.swift` |
| F6 | 2 | 1 | Kein Konto, nichts in der Wolke. | `Tests/DataSheetTests.swift` |
| F7 | 2 | 1 | **Im Code erledigt:** Die Bezahlseite nennt die Monatsgrenze. Das Soll führt den Punkt fälschlich noch als offen. | `Localizable.strings:232-233`, `SOLL.md:141` |
| F8 | 0 | 0 | Keine Sicherung des Stapels (nur CSV ohne Fotos, ohne Einlesen). | `Views/StackView.swift:201` |
| F9 | 1 | 1 | Farbe eigen; die Durchsicht der Texte ist nicht belegt. | `Sources/Design/SurfaceStyle.swift:7` |
| F10 | 2 | 1 | Kein Konto, Chat oder Standort. Die PLZ wird aber jetzt erfasst (nur lokal). | `Sources/BoerseSetup.swift:11-19` |
| F11 | 1 | 1 | Messung älter als der Stand. | – |
| F12 | 0 | 0 | Nicht nachgeprüft. | `SOLL.md:146` |

Nr. 39 und 40 (Anmutung, Bedienung) zählen nicht getrennt. Ihre Barrierefreiheits-Anteile (Punkt 39.3, 39.6, 39.8, 39.9) sind in A19 und in Abschnitt 4 eingeflossen.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

**Insgesamt sorgfältig gebaut:** Zeilen sind gruppiert (`accessibilityElement(children: .combine)`), Schmuckbilder ausgeblendet, Werte und Hinweise gesetzt (`FactPickRows.swift:109-111`), Bildschirm-Wechsel bei großer Schrift (`isAccessibilitySize` in `SurfaceStackRow`, `FactPickRows`, `StackCountFilters`, `PlatformCategoryRow`) und Tippflächen von mindestens 44 pt. Die Kontraste von `SurfaceStyle` sind mit Test geprüft (`Tests/SurfaceContrastTests.swift`). „Bewegung reduzieren“ greift über `WWMotion`, mit Test für neue Dateien.

| Bildschirm | Gut | Lücke |
| --- | --- | --- |
| Stapel (`StackView`, `SurfaceStackRow`, `StackCountFilters`) | Zeile als ein Element mit Hinweis; Zahl-Filter mit Etikett, Wert und „ausgewählt“ | Abschnittstitel nicht als Überschrift markiert (`StackView.swift:239`); Bearbeiten, Verkauft und Löschen nur über langes Drücken, ohne eigene VoiceOver-Aktionen (`:256-260`); der Hinweis am Menü „Mehr“ nennt nur „CSV“ (`:227`); Kontrast im gewählten Filter 4,0:1 (`StackCountFilters.swift:42-52`) |
| Ergebnis/Formular (`ItemResultView`) | Fotoleiste mit Namen und Hinweis; feste Leiste kürzt Hinweise bei größter Schrift | Seite „nicht erkannt“ ohne Scrollen (`:268-284`); Größe und Preis als Feld und Knopf nebeneinander, auch bei größter Schrift (`:1268-1282`, `:1331-1345`); Symbol-Knöpfe ohne Wort oben rechts (`:175`, `:189`); Leiste unten in `systemBackground` statt in der Fläche der neuen Oberfläche (`:456`) |
| Preisart (`PriceKindRow`) | Etikett und Hinweis am Schalter | Segment-Schalter kürzt bei größter Schrift („Festpreis“, EN „Fixed price“, „Negotiable“) (`:16-24`) |
| Vorschau (`ListingPreviewSheet`) | Überschrift, Bilder mit Namen | Hauptknopf ohne Innenabstand (Stil, siehe Börsen-Einrichtung) |
| Nach der Übergabe (`AfterSharePage`) | Überschrift markiert, Knöpfe mit Text | Hinweise wie „Foto fehlt“ erscheinen still, ohne Ansage |
| Börsen-Einrichtung (`BoerseSetupView`) | Zeilen mit „ausgewählt“; PLZ-Feld mit Etikett | Drei Segment-Schalter mit langen Wörtern (`:76-98`); gesperrter Knopf „Fertig“ sieht aus wie aktiv (`SurfaceStyle.swift:198-222`, `BoerseSetupView.swift:109`); sichtbare Überschrift und Schalter-Name werden doppelt vorgelesen |
| Börsen-Assistent (`BoerseAssistantView`) | Feldnamen, „kopiert“-Zeichen mit Etikett | Zeile „Feldname … Kopieren“ bleibt nebeneinander (`:265-283`); Beschreibung auf 6 Zeilen gekürzt (`:287`); „Kopiert“ wird nicht angesagt |
| Häkchen-Tafel, Preise anpassen, Alle prüfen | Systemlisten mit Schaltern | Kopfzeilen nicht als Überschrift; Fortschritt (`BoerseBoardSheet.swift:116`) und „übernommen“ (`BulkPriceSheet.swift:85`) werden nicht angesagt |
| Fotos je Teil (`ItemPhotosCard`) | Eigene VoiceOver-Aktionen (Vorbild für den Stapel) | „Hauptfoto“-Schild in 64-pt-Bild läuft bei großer Schrift über (`:95-99`); kein Laden- oder Fehlerzustand (`:45-60`) |
| Zuschnitt (`PhotoCropView`) | Etiketten vorhanden | Rahmen mit VoiceOver nicht bedienbar, vier Griffe mit gleichem Namen (`:89-139`); Hinweistext 3,3:1 (`:45`) |
| Einnahmen (`OtherViews`, `EarningsExtras`) | Monatssäulen mit Monat und Wert | Feste Höhe 130 pt und einzeilige Beträge (`OtherViews.swift:136-158`); Kurve liest nur den letzten Wert vor (`EarningsExtras.swift:71-73`) |
| Grenze erreicht (`CapReachedSheet`) | – | Kein Scrollen bei größter Schrift (`RootView.swift:162-195`) |
| Ganze App | – | Keine Ansagen (`AccessibilityNotification`), keine eigenen Farben für „Erhöhter Kontrast“, keine Tests für Layout bei größter Schrift |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind (nach Wirkung)

Größe: S bis 1 Stunde, M halber Tag, L mehr.

1. **Vorgewählter Preis gilt als bestätigt.** Fundstelle: `Sources/ResultPreselect.swift:21` → `Sources/PriceChoice.swift:32` (`origin: .chosen`), `Sources/Models.swift:136`, `Views/ItemResultView.swift:475-480`. Warum: Nr. 37 und A12 ⛔ (ein unbestätigter Zustand bleibt überall offen), Soll P3 („bewusste Wahl“), `APP.md:39` („wählt nie selbst einen Preis“). Der Preis, den niemand angetippt hat, geht in den Inseratstext, in „Bestätigte Inseratspreise“ und in die große Zahl „liegen bereit“ (`StackView.swift:352-358`) und erscheint in der Stapel-Zeile nicht als „Preis offen“. Vorschlag: eigene Herkunft `.preselected` mit `isConfirmed == false`; bestätigt erst durch „Ändern“/„Übernehmen“ oder ausdrücklich durch den Übergabe-Tipp (Satz „Du bestätigst: … Preis 30 €“ immer zeigen). Dazu ein Abnahme-Test nach Nr. 37 über alle Ansichten (Stapel, Summe, CSV, Vorschau). **M**
2. **„Marktwert“ als Preis-Vorliebe.** Fundstelle: `Resources/de.lproj/Localizable.strings:1049`, EN „Market value“, `Sources/PricePreference.swift:13`. Warum: Soll F3 („nie als Wert-App“), B4.2, Nr. 38 (keine Scheinzahl). Gemeint ist nur die Mitte der groben Orientierung. Vorschlag: „Mitte der Orientierung“ / „Middle of the rough guide“. Falls Niels das Wort bewusst gewählt hat, kurz Bescheid geben. **S**
3. **Seite „nicht erkannt“ scrollt nicht.** Fundstelle: `Views/ItemResultView.swift:268-284`. Warum: A19 ⛔ und Nr. 39.3/39.9 (nichts abgeschnitten bei größter Schrift). Bild 152 pt, Titel `largeTitle`, zwei Absätze und der Knopf zwischen zwei `Spacer()`. Bei Bedienhilfen-Größe wird der Knopf „Neues Foto“ aus dem Bild gedrückt. Vorschlag: `ScrollView` mit `.frame(minHeight:)` per `ViewThatFits` oder den Knopf in `safeAreaInset`; Bild bei `isAccessibilitySize` verkleinern. **S**
4. **Blatt „Grenze erreicht“ scrollt nicht.** Fundstelle: `Views/RootView.swift:162-195`. Warum: wie 3 (A19, Nr. 39.8 Rand-Zustand). Vorschlag: `ScrollView` um die `VStack`. **S**
5. **Segment-Schalter kürzen bei großer Schrift.** Fundstelle: `Views/PriceKindRow.swift:16-24`, `Views/BoerseSetupView.swift:76-98` (Versand, VB, Vorliebe „Etwas günstiger/Marktwert/Etwas teurer“), `Views/PhotoCropView.swift:36-39`, dazu `Views/StackView.swift:856`, `Views/ListingCheckCard.swift:163`, `Views/SellPlanView.swift:238`, `:535`. Warum: A19 ⛔, Nr. 39.3 (UISegmentedControl schneidet ab „Etwas g…“). Vorschlag: bei `dynamicTypeSize.isAccessibilitySize` auf `.pickerStyle(.inline)`/`.menu` oder eine Zeilenliste wie `FactPickRows` umschalten; ein gemeinsamer Baustein `AdaptiveChoice`. **M**
6. **Börsen-Assistent: Zeile zu eng, Beschreibung gekürzt.** Fundstelle: `Views/BoerseAssistantView.swift:265-283` (Feldname, Spacer und „Kopieren“ immer nebeneinander), `:287` (`lineLimit(6)` bei der Beschreibung). Warum: Nr. 39.3 („nichts abgeschnitten“). Der Verkäufer sieht nicht, was er gerade kopiert. Vorschlag: `AnyLayout` wie in `FactPickRows` und die Beschreibung mit „Mehr zeigen“ statt einer festen Grenze. Gleiches gilt für die Börsen-Zeile `:55-67` (Name und Stand). **S**
7. **Größe und Preis: Feld und Knopf bleiben nebeneinander.** Fundstelle: `Views/ItemResultView.swift:1268-1282`, `:1331-1345`. Warum: A19, Nr. 39.3. Bei AX5 bleiben für das Feld nur wenige Zeichen Breite. Vorschlag: `AnyLayout(VStackLayout)` bei `isAccessibilitySize`; Knöpfe auf `PremiumMetrics.tapTarget` statt `minHeight: 32`. **S**
8. **Hauptknopf der neuen Oberfläche: kein Aussehen für „gesperrt“, kein Innenabstand.** Fundstelle: `Sources/Design/SurfaceStyle.swift:198-222`, genutzt gesperrt in `Views/BoerseSetupView.swift:109`. Warum: Nr. 40 (benannte Zustände) und Nr. 39.3. „Fertig“ sieht voll aktiv aus und tut nichts. Lange Texte stoßen bei großer Schrift an den Rand. Vorschlag: `@Environment(\.isEnabled)` im Stil lesen (Fläche `cardBorder`, Text `secondaryText`), `.padding(.horizontal, spacing.m)` und `.multilineTextAlignment(.center)` im Stil selbst. **S**
9. **Monatssäulen: feste Höhe, einzeilige Beträge.** Fundstelle: `Views/OtherViews.swift:136-158`. Warum: Nr. 39.3/39.5. Bei großer Schrift überlappen Beträge und Monatsnamen in 130 pt, und Beträge werden auf 70 % gestaucht. Vorschlag: bei `isAccessibilitySize` als Liste „Monat – Betrag“; sonst Höhe aus `@ScaledMetric`. **S**
10. **Keine Ansagen für VoiceOver.** Fundstelle: ganze App (kein `AccessibilityNotification`), z. B. Kopieren `Views/BoerseAssistantView.swift:231-234`, Hinweis-Karten `Views/Quiet.swift:83-128`, `Views/AfterSharePage.swift:153-157`, `Views/BulkPriceSheet.swift:85`, Fortschritt `Views/BoerseBoardSheet.swift:116`. Warum: Nr. 40 (jede Ausnahme mit Ausgang; Ersatz für Nutzertests: „VoiceOver“) und A19. Wer nicht sieht, erfährt nicht, dass kopiert wurde oder ein Fehler kam. Vorschlag: kleiner Helfer `Announce.say(T(...))` mit `AccessibilityNotification.Announcement`; bei `QuietNoticeCard.onAppear` ansagen. **S–M**
11. **Stapel-Zeilen: Aktionen nur über langes Drücken.** Fundstelle: `Views/StackView.swift:256-260`, `Views/SurfaceStackRow.swift:60-61`. Warum: A19 und Leitfaden Frage 5 (Löschen am Ort). `ItemPhotosCard.swift:30` zeigt schon den richtigen Weg. Vorschlag: `.accessibilityActions { surfaceMenu(item) }` an der Zeile, dazu `swipeActions` gibt es in `ScrollView` nicht, also die Aktionen-Liste nutzen. **S**
12. **Überschriften fehlen.** Fundstelle: Abschnittstitel `Views/StackView.swift:239`, `Views/BoerseSafetyView.swift:75`, Kopf `Views/BoerseBoardSheet.swift:83-89`, Abschnittstitel in `Views/OtherViews.swift` (z. B. `months.title` `:139`). Warum: A19; VoiceOver-Nutzer springen über den Rotor „Überschriften“. Vorschlag: `.accessibilityAddTraits(.isHeader)`. **S**
13. **Kontrast im gewählten Zahl-Filter.** Fundstelle: `Views/StackCountFilters.swift:42-52`. Warum: Nr. 39.9, Leitfaden Frage 27. Gerechnet (hell): `quietText` 3,97:1 und `openText` 4,01:1 auf Violett 18 % über `#F5F4F8` (unter 4,5:1 für die Rolle „Zusatz“). Vorschlag: Fläche `SurfaceStyle.accentTint` und Text `accentTextOnTint`/`secondaryTextOnTint`; Paar in `SurfaceContrastTests.textPairs` aufnehmen. **S**
14. **Kontrast Hinweistext im Zuschnitt.** Fundstelle: `Views/PhotoCropView.swift:45` (`.secondary`, hell etwa 3,3 bis 3,4:1). Vorschlag: `Color.quietText`, Rolle `.note`. **S**
15. **Zuschnitt mit VoiceOver nicht bedienbar.** Fundstelle: `Views/PhotoCropView.swift:89-139`. Warum: A19 und Nr. 40. Es geht nur durch Ziehen; die vier Griffe heißen gleich. Vorschlag: `accessibilityAdjustableAction` am Rahmen (größer/kleiner), `accessibilityActions` „nach oben/unten/links/rechts verschieben“, Griff-Namen je Ecke. **M**
16. **Fotos hinzufügen: kein Laden- und kein Fehlerzustand.** Fundstelle: `Views/ItemPhotosCard.swift:45-60`. Warum: Nr. 39.8 (Laden und Fehler gestaltet). Schlägt `loadTransferable` fehl (iCloud-Foto ohne Netz), passiert nichts. Vorschlag: Zeile „Fotos werden geladen …“ während `loading`, und ein `QuietNotice` „x Fotos konnten nicht geladen werden“. **S**
17. **„Hauptfoto“-Schild im 64-pt-Bild.** Fundstelle: `Views/ItemPhotosCard.swift:95-99`. Warum: Nr. 39.3. Vorschlag: Bild mit `@ScaledMetric` vergrößern oder ein Stern-Symbol mit VoiceOver-Name statt Text. **S**
18. **Symbol-Knöpfe ohne Wort.** Fundstelle: `Views/ItemResultView.swift:175` (Ablegen), `:189` (Mehr), `Views/SellPlanView.swift:88`. Warum: Leitfaden „kein Symbol ohne Wort“ (so in `StackView.swift:195-222` umgesetzt), Nr. 39.7. Vorschlag: `.labelStyle(.titleAndIcon)` wie im Stapel. **S**
19. **Schmuck-Symbole nicht ausgeblendet oder fest groß.** Fundstelle: `Views/BargainView.swift:18-19` (`.font(.system(size: 40))`, liest „Lupe“ vor), `Views/SellPlanView.swift:646`. Vorschlag: `.accessibilityHidden(true)`, Schrift `.largeTitle`. **S**
20. **Hinweis am Menü „Mehr“ im Stapel stimmt nicht.** Fundstelle: `Views/StackView.swift:226-227` (Hinweis „CSV exportieren“, das Menü enthält inzwischen Tafel, Alle prüfen, Preise anpassen). Vorschlag: Hinweis „Export, mehrere Börsen, Preise anpassen“. **S**
21. **Preise für viele Teile ohne Rückgängig.** Fundstelle: `Views/BulkPriceSheet.swift:79-86`. Warum: Nr. 40 (jede Ausnahme mit Ausgang; Leitfaden Frage 5). Ein Tipp ändert viele Preise, auch bei schon online stehenden Teilen. Vorschlag: vorher Satz „x Preise ändern“ und danach „Rückgängig“ mit gemerkten alten Preisen. **M**
22. **Börsen-Assistent ohne Angaben zeigt eine leere Karte.** Fundstelle: `Views/BoerseAssistantView.swift:94-99`, `:138-143` (bei `facts == nil` keine Schritte, Hauptknopf springt auf „als eingestellt markieren“). Warum: Nr. 39.8. Vorschlag: eigener Hinweis „Für dieses Teil fehlt die Auswertung“ mit Weg zurück. **S**
23. **Vorschaubilder im Stapel werden bei jedem Zeichnen neu entschlüsselt.** Fundstelle: `Views/SellPlanView.swift:719` (`ItemThumb`, `UIImage(data:)` eines 640-px-JPEG im Hauptfaden, ohne Zwischenspeicher). Warum: „Leistung bei vielen Teilen“ (WW-0032 hat nur die Rechenwerte gemerkt). Vorschlag: wie `PhotoThumb` in `ItemPhotosCard.swift:102-104` einmal mit `.task` verkleinern und merken (z. B. `NSCache` nach Teil-ID). Test mit 500 Teilen ergänzen (`WW0101MenuPerformanceTests`). **S–M**
24. **Abfang-Test prüft die neue Oberfläche nicht.** Fundstelle: `Tests/DataSheetTests.swift:186`; `NewSurface.testDefault` ist in DEBUG `false` (`Sources/NewSurface.swift:17-23`). Warum: Fassung 3.0 Nr. 4 und Nr. 17; A17 bleibt höchstens teilweise. Die neuen Wege (Börsen-Assistent, `ListingVariants`, eBay-Bausteine) fließen nie durch den Abfang. Vorschlag: den Test einmal mit `isOn(released: true)` beziehungsweise gesetztem `newSurface`-Schlüssel fahren. **M**
25. **Datenblatt und Soll stimmen nicht mit dem Code.** Fundstelle: PLZ wird erfasst und lokal gespeichert (`Sources/BoerseSetup.swift:11-19`), steht aber nicht im Datenblatt (`APP.md:142-167`) und widerspricht `SOLL.md:159` („nie erfasst“). `APP.md:39` sagt „wählt nie selbst einen Preis“, `SOLL.md:141` nennt die Monatsgrenze als fehlend (sie steht in `paywall.sub`). Warum: Nr. 17 (Datenblatt an genau einer Stelle, vollständig), Nr. 5 (Stand einfrieren). Vorschlag: Zeile „PLZ: nur auf dem iPhone, nur in die Zwischenablage für die Börse“ ergänzen; die Datenschutzseite `docs/wiederwert/privacy.html` angleichen; Soll F7 auf „erledigt (Code)“. **S**
26. **Keine Sicherung des Stapels (F8).** Fundstelle: `Views/StackView.swift:201` (nur CSV ohne Fotos und ohne Einlesen). Warum: Soll F8, Fehlerliste „Daten einsperren“, Nr. 9 (Test auf Datenverlust). Vorschlag: Export als Datei (JSON plus Fotos, ZIP über `ShareLink`) und Einlesen über `fileImporter`, ganz lokal. **L**
27. **Kontrast-Test deckt die Ton-Farben nicht ab.** Fundstelle: `Tests/SurfaceContrastTests.swift` (nur `SurfaceStyle.textPairs`), `Views/Tone.swift:7-40`. Warum: Nr. 39.9. `openText`, `quietText` und `goodText` stehen in der neuen Oberfläche auf `background`, `card`, `accentTint` und der Filter-Fläche. Vorschlag: diese Paare hell und dunkel in den Test aufnehmen (deckt Lücke 13 dauerhaft ab). Dazu für „Erhöhter Kontrast“ (`colorSchemeContrast == .increased`) dunklere Werte für Rand und Zweittext. **S**
28. **Englisch: „Päckchen S/M“ unübersetzt.** Fundstelle: `Resources/en.lproj/Localizable.strings` (`parcel.small`, `parcel.medium`). Warum: A19 (Englisch vollständig). Vorschlag: „Small parcel (DHL Päckchen S)“. **S**
29. **Einnahmen-Kurve: VoiceOver hört nur den letzten Wert.** Fundstelle: `Views/EarningsExtras.swift:71-73`. Warum: Nr. 39.5, A19. Vorschlag: `accessibilityChartDescriptor` (Audio-Grafik) oder eine Zusammenfassung „von … bis …, x Verkäufe“. **S**
30. **Feste Leiste im Ergebnis in Systemfarbe.** Fundstelle: `Views/ItemResultView.swift:456`. Warum: Nr. 39.4 und 39.9 (in der neuen Oberfläche ist der Grund `#F5F4F8`; die Leiste ist weiß und hebt sich als Naht ab). Vorschlag: `SurfaceStyle.current.background.color` bei `newSurface`. **S**

Insgesamt: **30 Lücken ohne Niels-Bezug** (16 davon Barrierefreiheit: 3 bis 9, 11 bis 15, 17 bis 19, 29).

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Gerätetest W-12 (Übergabe an Vinted, Kleinanzeigen, eBay):** nur am echten iPhone möglich; trägt P4, P11, V1, F4.
- **Belegfotos 1 bis 8 am aktuellen Stand:** brauchen einen Bau auf macOS; die CI-Pause für Wiederwert (`scripts/aktive_apps.txt`) ist eine Entscheidung des Inhabers.
- **VoiceOver und größte Schrift durch Bedienen (Nr. 10):** braucht ein Gerät oder einen Simulator auf dem Mac.
- **Verdeckter Freigabe-Lauf mit dem Veröffentlichungs-Modell (P10, V2, F5):** Modellwahl und Kosten entscheidet der Inhaber (Nr. 25, 36).
- **Direktvergleich mit allgemeiner KI (Nr. 24, A16):** kostet Geld und braucht die Modellentscheidung.
- **Dienst während der Apple-Prüfung (P14):** Guthaben und Warnung sind eine Geldfrage.
- **eBay verbinden und veröffentlichen (WW-0081, WW-0100):** eBay-Schlüssel und Sandbox fehlen.
- **Abo-Preis:** App Store Connect steht auf 30,99 €, die App auf 39,99 €; der Monatspreis 7,99 € ist offen. Das stellt der Inhaber um.
- **Wortlaut Datenschutz und Verantwortlicher (A17):** Rechtsfrage des Inhabers.
- **Freigabe der neuen Oberfläche für alle (`NewSurface.released`):** Ja des Inhabers.
- **Regel für den vorgewählten Preis:** Ob der Übergabe-Tipp als Bestätigung gelten darf (Lücke 1), sollte der Inhaber kurz bestätigen, weil die Vorwahl sein Wunsch aus dem Video war.
- **Wiederholbarkeit und Wartezeit neu messen (A9, F11, F12):** braucht laufende Auswertungen (kleine Kosten) und einen Bau.
- **Vergleich mit Kleinanzeigen am Gerät und Store-Auftritt (Nr. 33, 39.10):** braucht ein iPhone mit den Plattform-Apps.
- **Echte Menschen (Stufe „Von Menschen bestätigt“):** Rekrutierung.

## 7. Grenzen dieser Prüfung

Nur Quelltext gelesen: kein Bau, kein Simulator, keine Fotos. Kontraste habe ich aus den Hex-Werten im Code nach der WCAG-Formel gerechnet. Die Akzentfarbe des Kerns-Themas ist `0x5B3DF5` (`Sources/Recipe.swift:19`). Aussagen zum Verhalten von SwiftUI bei größter Schrift (Segment-Schalter, feste Höhen) beruhen auf bekanntem Systemverhalten und sind am Gerät zu bestätigen.
