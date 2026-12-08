# Wiederwert gegen die Messlatte – Neubewertung 8.12.2026 (08:50 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1` @ `d965167e`), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“. Geprüft wurde `origin/claude/project-thread-e4wcma` @ `94b92c0c` (8.12.2026, 08:44 UTC; letzter Code-Stand von `Apps/Wiederwert` ist `a58ec014`, 08:15 UTC), Ordner `Apps/Wiederwert`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Methode und Gliederung wie die Bewertung von 07:20 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0720.md`, Stand `3c8bdf43`). Seitdem eingemischt: WW-0127 bis WW-0137 (#393 bis #405) und Kern-Belege #406 (Kamera-Datenschutz-Satz je App, `-shotCameraPreview`, `-shotCorrect`, `-shotScrollTo subscription`), dazu #408 (CI-Foto-Ablage), der Fotolauf `70275d38` und die Beleg-Liste #412. „Inserat baut sich beim Warten auf“ (Kern-Sitzung) wird weiter nicht bewertet. Ich habe nur gelesen, nichts gebaut, nichts am Gerät gesehen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle 8 Fotos bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 31,4 → **31,4** (33 von 42) | 20,0 → **20,0** (21 von 42) | **24,8** (26 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | **15,0** (6 von 8) |
| Eigenes Soll (40) | 29,7 → **29,7** (46 von 62) | 18,1 → **18,1** (28 von 62) | **21,3** (33 von 62) |
| **Summe (100)** | 81,1 → **81,1** | 48,1 → **48,1** | **61,1** |

- **Belegfotos:** Alle 8 Pflichtfotos sind für die neue Oberfläche **vorhanden, Inhalt ungeprüft** (verschlüsselt in `qa/privat/Wiederwert.enc`, Abschnitt 1a). Sie sind neuer als der Code: Code-Stand `a58ec014` 08:15:12 UTC, Fotolauf 48017830634 auf genau diesem Stand (`head_sha` a58ec014, alle Jobs `success`, nachgeprüft per `gh api`), abgelegt mit `70275d38` 08:43:04 UTC. Seitdem keine Änderung in `Apps/Wiederwert` (`git log -1 -- Apps/Wiederwert` = `a58ec014`).
- **Punkte, die mit bestätigten Fotos von „teilweise“ auf „erfüllt“ steigen (Fall b), 12 Stück:** A3 und A6 und A11 und A14 und A21 (Teil A), B4.1 und B4.3, P1, P8, P12, F2, F7 (Soll). Zuordnung mit Fotonamen in Abschnitt 1a. Im Fall (a) steigt nichts.
- **Von den 10 Lücken der letzten Bewertung:** **8 geschlossen** (1, 2, 4, 6, 7, 8, 9, 10), **2 teilweise** (3: Einlesen der Sicherung unverändert; 5: eBay-Karte noch im Kern-Kartenrahmen), 0 offen (Abschnitt 5a).
- **Warum sich das Code-Urteil nicht bewegt:** Die Pakete schließen Lücken innerhalb von Punkten, die aus anderen Gründen „teilweise“ bleiben (A19 ohne Gerätebeleg, A17 wegen Datenschutzseite und neu wegen des Kamera-Satzes, F8 wegen des Einlesens).
- **Bau und Tests:** Jedes Paket hat einen grünen Nachweis-Lauf auf macOS (Wegwerf-Zweig `claude/konto1-ww-XXXX-lauf`, per `gh api`): WW-0127 48010045112, WW-0128 48010050475, WW-0129 48010163430, WW-0130 48010217462, WW-0131 48013012921, WW-0132 48010272261, WW-0133 48010344730, WW-0134 48010411025, WW-0135 48010535788, WW-0136 48010460785, WW-0137 48010745987 (alle `success`). Der gemeinsame Stand `a58ec014` wurde im Fotolauf gebaut („App für Fotos bauen (Wiederwert)“ `success`), die Tests dort nicht; die Haupt-CI baut weiter nur GainPlate (`scripts/aktive_apps.txt`). Gewertet als gebaut und im Simulator getestet, nicht als Gerätebeleg. Neue Tests prüfen weiter oft nur den Quelltext auf Wörter (`WW0127` Teil 2, `WW0128` Teil 2, `WW0129` Fehlertext, `WW0131`, `WW0135`, `WW0136`).
- **Sperrpunkte:** A21 im Code erfüllt, Foto 1 vorhanden (ungeprüft). A12 im Code erfüllt (Regelfrage beim Inhaber). A19 bleibt teilweise (am Gerät unbelegt, neue kleine Lücken 2 bis 4). A20 im Code erfüllt, Fotovergleich zweier Apps fehlt. **Freigabe: nein.**
- **Code-Urteil 81,1 liegt weiter unter 85;** auch Fall (b) 61,1 ist kein Freigabe-Stand.
- **Neu gefunden:** 6 Lücken, davon **eine mit Wirkung auf den App-Store-Stand**: Der neue Kamera-Satz (`capture.privacy.ww`) lässt den Pflicht-Zusatz zu Training und Vorhalten weg und nennt nur Fotos – er gilt auch mit alter Oberfläche (Lücke 1). Liste in 5b.
- **Wichtig, unverändert:** Alles außer Lücke 1 gilt nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift`, `released = false`).

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `docs/qualitaet/Wiederwert/LIESMICH.md` (#412, eingemischt als `94b92c0c`), `Apps/Wiederwert/screenshots.txt:167-177`. Die Fotos der neuen Oberfläche liegen nicht offen unter `docs/qualitaet/Wiederwert/`, wie die Messlatte wörtlich verlangt, sondern verschlüsselt in `qa/privat/Wiederwert.enc` (32,7 MB); das folgt der Auslegung des Koordinators vom 8.12. (LIESMICH, Absatz 2). Ich kann sie nicht öffnen.

| Nr. | Pflichtfoto | Foto (verschlüsselt) | Schalter geprüft im Code | Stand | Hebt im Fall (b) |
| --- | --- | --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-beleg-1-zustimmung` | `-shotConsent YES` wie das offene Foto der alten Oberfläche | **Foto vorhanden, Inhalt ungeprüft** | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera` | `-shotCameraPreview YES`: Kamera öffnet sofort mit Beispielfoto, ohne Zustimmungsseite und Kamera-Abfrage (Kern `ScanFlow.swift`, `CaptureView.swift`, `CoreServices.swift`); Satz unter dem Auslöser (`privacyLine` Standard `.belowShutter`), Text `capture.privacy.ww` | **Foto vorhanden, Inhalt ungeprüft** | nichts: A17 bleibt im Code teilweise, und der Satz selbst verfehlt A17 (Lücke 1) |
| 3 | ganzes Ergebnis bis zum Ende | `privat-beleg-3a-ergebnis-anfang`, `privat-beleg-3b-ergebnis-ende` | `-shotScrollTo end` → Anker `resultEnd` (`Views/ItemResultView.swift:357-358`, `:401-403`) | **Foto vorhanden, Inhalt ungeprüft** | A14, B4.1, B4.3, P1, P12 |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | `-shotCorrect YES` öffnet das Korrektur-Blatt nur, wenn `canReanalyze` (`ItemResultView.swift:391`; `RootView.swift:95` verlangt zusätzlich `FairCap.start(core) == .allowed`) – Zugang 2 bitte prüfen, ob das Blatt wirklich offen ist | **Foto vorhanden, Inhalt ungeprüft** | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | `-shotScrollTo subscription` scrollt zur Zeile „Käufe wiederherstellen“ mit „Abo kündigen“ darunter (Kern `CoreSettingsView.swift`, Anker `core.settings.subscription`) | **Foto vorhanden, Inhalt ungeprüft** | A6 |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-beleg-6-bezahlseite` | `-showPaywall YES` | **Foto vorhanden, Inhalt ungeprüft** | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | `-AppleInterfaceStyle Dark` | **Foto vorhanden, Inhalt ungeprüft** | nichts (A19 im Code teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | `AccessibilityXXXL` | **Foto vorhanden, Inhalt ungeprüft** | nichts (A19 im Code teilweise) |

Regel für Fall (b): Ein Punkt steigt nur, wenn sein Code-Urteil „erfüllt“ ist und eines der 8 Pflichtfotos genau sein Beleg nach der Tabelle der Messlatte ist. Nicht gehoben werden darum A1 (Beleg „Rundgang Foto bis Ergebnis ohne Kauf“; alle Fotos zeigen ein Demo-Ergebnis mit `-seedDemo`), A2 (Preis im Fragebogen, kein Pflichtfoto), A4 (Preis in App Store Connect alt; Bezahlseite sagt „Beispielpreise, nur für Bildschirmfotos“), A10, A12, A15, A20 (Beleg sind Testfotos, Verlauf oder der Zwei-App-Vergleich) und B4.2/B4.4 (Demo zeigt keine Preisorientierung; Kartenpreise passen nicht).

**Offene Fotos der alten Oberfläche** (gleicher Lauf, `docs/screenshots/`, zählen nicht als Beleg für die neue Oberfläche; angesehen):

- `Wiederwert-3-zustimmung.jpg`: Seite „Kurz vorab: Was zur Auswertung gesendet wird“; Fotos und bestimmte Angaben (Sprache, Land, Marktplätze, Ziel, eigener Text), „ohne Standort- und Kameradaten“, Vermittler an „KI-Dienst OpenAI“, Vermittler speichert nichts, OpenAI kann kurz vorhalten; dritter Punkt „Dein Bestand wird nur auf dem iPhone gespeichert“ läuft unter die Knopfleiste (scrollbar). Knöpfe „Einverstanden, weiter zur Kamera“ und „Nicht jetzt“, Fußzeile „Ohne deine Zustimmung wird nichts gesendet …“. Inhaltlich sauber (A21).
- `Wiederwert-4-ergebnis.jpg`: Pullover-Demo, Kopf mit Marke, Titel, Farbe, „Freistellen“; Karte „Dein Inserat“ mit Reitern Vinted/Kleinanzeigen/eBay, Titel und Beschreibung mit „Ändern“/„Kopieren“. Feste Leiste: „Bei Vinted fehlt dann noch: Preis und Größe … Wiederwert erfindet nichts“, „Du bestätigst: …“, Hauptknopf „Inserat ohne Preis teilen“. Kein Preis sichtbar.
- `Wiederwert-4-ergebnis-ende.jpg`: Ende des Ergebnisses: Paketgröße mit Vorschlag „Päckchen M“, „Wie verlässlich ist das?“, „So holst du mehr heraus“ (zwei konkrete Tipps), Kennzeichen „Beispiel-Ergebnis (Demo)“, Unabhängigkeits-Satz, „Im Stapel ablegen und nächstes Teil“. Nichts abgeschnitten.
- `Wiederwert-6-profil.jpg`: Profil, Bereich „Verkaufen“ (Preisorientierung, Versandart, Abend-Runde, Ladenhüter, Sparziel, „Begrüßung neu starten“), darunter „Abo“ mit „Teile noch gratis erfassen 3“ – **„Abo kündigen“ ist auf diesem Foto nicht zu sehen** (unter dem Rand). Das alte Foto würde Pflichtfoto 5 nicht erfüllen; das neue scrollt dorthin.
- `Wiederwert-7-bezahlseite.jpg`: Schließen-X oben links, Jährlich 39,99 € (vorgewählt, „7 Tage gratis testen“) und Monatlich 4,99 €, Gratis-Zeile (3 Teile ohne Ablauf, Tages- und Monatsgrenzen), erste Abbuchung 15. Dezember 2026, Erinnerung an Tag 6, Knopf „7 Tage kostenlos testen – danach 39,99 € pro Jahr“, „Beispielpreise, nur für Bildschirmfotos“, Wiederherstellen, Bedingungen, Datenschutz. Erfüllt A3 inhaltlich.
- `Wiederwert-8-ergebnis-dunkel.jpg`: wie 4-ergebnis im dunklen Modus, Kontraste lesbar, Akzentfarbe aufgehellt.
- `Wiederwert-16b-ergebnis-groesste-schrift.jpg`: größte Schrift (AX5), Foto, „Freistellen“, Titel umbrechend, Leiste mit „Inserat ohne Preis teilen“ zweizeilig. Die Hinweise „Bei Vinted fehlt …“ und „Du bestätigst …“ fehlen in der Leiste (bewusst bei AX, wie 07:20 vermerkt). Nichts abgeschnitten.

## 1. Teil A, Punkt für Punkt

Schema: 2 = erfüllt, 1 = teilweise, 0 = offen. „Code“ = Quelltext-Urteil, „(a)“ = gezählt mit ungeprüften Fotos, „(b)“ = gezählt mit bestätigten Fotos. Geändert gegenüber 07:20 UTC: **fett**.

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert; Beleg ist ein Rundgang mit echter Auswertung, Fotos zeigen Demo. | `Sources/Recipe.swift:47`, `APP.md:70-80` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:54-55` |
| A3 ⛔ | 2 | 1 | **2** | **Foto 6 vorhanden** (`privat-beleg-6-bezahlseite`). | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | Preis in App Store Connect alt (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 1 | 1 | 1 | Unverändert. | `SOLL.md:146` |
| A6 | 2 | 1 | **2** | **Foto 5 vorhanden** (`privat-beleg-5-profil`, Sprung zu „Abo kündigen“). | Kern `CoreSettingsView.swift` (Anker `core.settings.subscription`) |
| A7 | 1 | 1 | 1 | Vorgewählt wird weiter eine Einzelzahl. **Vorliebe aus der ersten Einrichtung gilt jetzt sofort (WW-0134).** | `Sources/ResultPreselect.swift:44-50`, `Views/ItemResultView.swift:571-583` |
| A8 | 1 | 1 | 1 | Unverändert. | `Views/ListingCheckCard.swift` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md:145` |
| A10 | 2 | 1 | 1 | Unverändert. | `Views/ItemResultView.swift:270-296` |
| A11 | 2 | 1 | **2** | **Foto 4 vorhanden** (`privat-beleg-4-korrigieren`); Bedingung `canReanalyze` am Foto prüfen. | `Views/FactPickRows.swift`, `Views/ItemResultView.swift:391` |
| A12 ⛔ | 2 | 1 | 1 | Unverändert; Beleg sind Testfotos mit Fallen. | `Views/ItemResultView.swift:449-456` |
| A13 | 1 | 1 | 1 | Unverändert. | `Sources/PriceChoice.swift:67-70` |
| A14 | 2 | 1 | **2** | **Foto 3 vorhanden** (`privat-beleg-3a/3b`); alte Oberfläche zeigt am Ende „Im Stapel ablegen und nächstes Teil“. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | Unverändert. | `Views/StackView.swift:102-109` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | **Neu: Kamera-Satz der App ersetzt den Kern-Satz und lässt den Pflicht-Zusatz weg** (Lücke 1). Datenschutzseite weiter beim Inhaber. | `Resources/de.lproj/Localizable.strings:62`, `Sources/Recipe.swift:147` |
| A21 ⛔ | 2 | 1 | **2** | **Foto 1 vorhanden** (`privat-beleg-1-zustimmung`); altes offenes Foto zeigt die Seite vollständig richtig. | `Localizable.strings` `core.consent.*` |
| A18 | 1 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:14-76` |
| A19 ⛔ | 1 | 1 | 1 | **Die meisten Lücken von 07:20 geschlossen** (Warteschlange im Hintergrund, Sicherung erstellen im Hintergrund, Tippen im Profil, Knopfreihen, Ansagen). Am Gerät unbelegt; neu Lücken 2 bis 4; Einlesen der Sicherung (Lücke 5). Fotos 7 und 8 heben den Punkt nicht, solange das Code-Urteil teilweise ist. | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert; Beleg ist der Zwei-App-Vergleich. | `Sources/Design/SurfaceStyle.swift` |

Code 33/42 → 31,4. (a) 21/42 → 20,0. (b) 26/42 → 24,8.

## 2. Teil B, Gruppe B4 (Verkaufen)

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| B4.1 | 2 | 1 | **2** | Foto 3: Reiter Vinted/Kleinanzeigen/eBay, Euro. | `Sources/BoerseSetup.swift:28` |
| B4.2 | 2 | 1 | 1 | Demo-Ergebnis zeigt keine Preis-Orientierung; kein Pflichtfoto dafür. | `Resources/de.lproj/Localizable.strings` (Vorliebe-Sätze, WW-0119) |
| B4.3 | 2 | 1 | **2** | Foto 3: Inseratstext mit abgefragtem Zustand und Mangel („leichte Knötchen“). | `Sources/BoerseAssistant.swift` |
| B4.4 | 2 | 1 | 1 | Unverändert. | `Views/BargainView.swift` |

Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 6/8 → 15,0.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Kein Code-Urteil hat sich geändert. Durch Fotos (nur Fall b) steigen:

| Nr. | Code | (a) | (b) | Kurzbegründung | Foto |
| --- | --- | --- | --- | --- | --- |
| P1 | 2 | 1 | **2** | Formular-Reihenfolge sichtbar | `privat-beleg-3a/3b` |
| P8 | 2 | 1 | **2** | Bezahlseite trennt Gratis-Teile und Testtage | `privat-beleg-6-bezahlseite` |
| P12 | 2 | 1 | **2** | „Bei Vinted fehlt dann noch …“ (`Selling.platformGaps`) | `privat-beleg-3a` |
| F2 | 2 | 1 | **2** | Nur Jahr und Monat | `privat-beleg-6-bezahlseite` |
| F7 | 2 | 1 | **2** | Monatsgrenze auf der Bezahlseite | `privat-beleg-6-bezahlseite` |
| F8 | 1 | 1 | 1 | **Erstellen jetzt ganz im Hintergrund mit eigenem Datenkontext und eigenem Fehlertext (WW-0129).** Bleibt teilweise: Einlesen unverändert (ganze Datei dekodiert, alle Teile im Hauptfaden angelegt, ein `save`); der Datenkontext beim Erstellen behält alle geholten Teile; Test mit 2-KB-Fotos. | `Sources/StackBackup.swift:172-184`, `:215-223`, `Tests/WW0129BackupContainerTests.swift:16` |

Code 46/62 → 29,7. (a) 28/62 → 18,1. (b) 33/62 → 21,3.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 07:20) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Stapel | Fehler-Karte still (`StackView.swift:97`), Ansage kommt von der Fehlerseite | – |
| Ergebnis/Formular | Nach der ersten Börsen-Einrichtung neuer Vorwahl-Preis mit Satz und Sprung zum Preis, kein stilles Weitergeben (`ItemResultView.swift:571-583`) | `handoverNotes` fehlt bei AX weiter (bewusst, kein Abzug; im alten Foto 16b sichtbar) |
| Fotos sortieren | „Zusammenlegen“ und „Entfernen“ sichtbar, umbrechend (`PhotoStackSheet.swift:85-104`); „Weitere Fotos hinzufügen“ hängt an (`:161`) | „Entfernen“ ein Tipp ohne Rückfrage oder Rückgängig (Lücke 3) |
| Sicherung | Eigener Fehlertext beim Erstellen (`BackupView.swift:79`) | Einlesen (Lücke 5) |
| Häkchen-Tafel | Hauptknopf der neuen Oberfläche, Leiste im Seitengrund (`BoerseBoardSheet.swift:139-142`) | – |
| Alle prüfen | Knöpfe umbrechend, eigener Stil, Seitengrund (`AllCheckSheet.swift:61-75`); Fortschritt und Ende angesagt (`:91`, `Sources/AllCheck.swift`) | – |
| Fester Satz | Knöpfe umbrechend (`SignatureCard.swift:28-41`); Profilzeile tippt normal, bereinigt beim Verlassen (`:52-75`) | – |
| eBay-Karte (ab Werk unsichtbar) | Lade-Zeile „Wird bei eBay veröffentlicht …“, Ergebnis angesagt, Abbruch kein Fehler (`EbayConnectCard.swift:39-52`, `:102`, `:117`) | Rahmen weiter Kern-`Card` statt Oberflächen-Karte (`:26`, Lücke 6) |
| Einnahmen nach Zeitraum | Überschrift (`EarningsPeriodCard.swift:18`), Zeilen bei AX untereinander (`:46-55`) | – |
| Kamera | – | Satz unvollständig (Lücke 1) |
| Ganze App | | Tests weiter oft Quelltext-Suche; Läufe nur als Wegwerf-Nachweis |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 10 Lücken der Bewertung von 07:20 UTC

| Nr. | Lücke | Stand | Fundstelle / Beleg |
| --- | --- | --- | --- |
| 1 | Neu wählen ersetzt die Warteschlange; Entfernen nur versteckt | **geschlossen** | Anhängen `Views/PhotoStackSheet.swift:161`, `Sources/PhotoStack.swift:87-90`; Knopf heißt „Weitere Fotos hinzufügen“ `Resources/de.lproj/Localizable.strings:417` (en gleich); „Zusammenlegen“/„Entfernen“ sichtbar `PhotoStackSheet.swift:85-104`; Test `Tests/WW0127PhotoStackAppendTests.swift`. Folgelücken neu: 2 (keine Obergrenze), 3 (Entfernen ohne Rückgängig) |
| 2 | Warteschlange im Hauptfaden geschrieben | **geschlossen** | Laden in `.task` im Hintergrund `Views/RootView.swift:151-156`, Speichern entprellt 0,6 s im Hintergrund `:158-163`, `Sources/PhotoStackStore.swift:31-47`; Test `WW0128PhotoStackBackgroundTests.swift` (40 × 50 KB). Weiter ein JSON mit allen Fotos als Base64, jetzt aber nicht im Hauptfaden. Folgelücke neu: 4 (Ladewettlauf) |
| 3 | Sicherung: Speicher-Spitze und falscher Fehlertext | **teilweise** | Erstellen ganz im Hintergrund mit eigenem `ModelContext`, Teil für Teil `Sources/StackBackup.swift:172-205`, `Views/BackupView.swift:74-79`; eigener Text `backup.makeFailed` `Localizable.strings:1115`. Rest: Einlesen unverändert `StackBackup.swift:215-223`; der Hintergrund-Kontext behält jedes geholte Teil (kein Zurücksetzen), der Speicher wächst also doch mit dem Stapel; Kommentar `:141` weiter zu stark; Test 2-KB-Fotos. Weiter als Lücke 5 |
| 4 | Fester Satz lässt sich nicht tippen | **geschlossen** | `Views/SignatureCard.swift:52-75` (Entwurf, `ListingSignature.typing`, `clean` beim Verlassen und `onDisappear`), `Sources/ListingSignature.swift:33-36`; Test `WW0130SignatureTypingTests.swift` |
| 5 | Knopfreihen ohne Umbruch, Systemstil | **teilweise (fast geschlossen)** | `SignatureCard.swift:28-41`, `AllCheckSheet.swift:61-75`, `BoerseBoardSheet.swift:131-142`, `EbayConnectCard.swift:39`, `:64`; Helfer `Views/LargeType.swift:60-66`; Test `WW0131ButtonRowsTests.swift` (Quelltext). Rest: eBay-Karte im Kern-`Card` (`EbayConnectCard.swift:26`), Lücke 6 |
| 6 | Alle prüfen: Fortschritt und Ende nicht angesagt | **geschlossen** | `Views/AllCheckSheet.swift:91`, `Sources/AllCheck.swift:41-47` (`announcement`); Test `WW0132AllCheckAnnounceTests.swift` |
| 7 | eBay-Karte: kein Lade-Zustand, Abbruch als Fehler | **geschlossen** | `EbayConnectCard.swift:42-49`, `:102`, `:117`; `Sources/EbayConnect.swift:167-174` (Domäne und Code 1 = `canceledLogin`); Test `WW0133EbayCardStatesTests.swift` |
| 8 | Preis-Vorliebe aus erster Einrichtung wirkt nicht | **geschlossen** | `Views/ItemResultView.swift:571-583`, `Sources/ResultPreselect.swift:44-50`; eigene Wahl bleibt (`setDecision` setzt `pricePreselected = false`, `:1003-1005`); Test `WW0134PreferenceNowTests.swift` |
| 9 | Ansagen: Fehler im Stapel, „Grenze erreicht“ | **geschlossen** | `Views/StackView.swift:97`, `Views/RootView.swift:234-235`; Test `WW0135AnnounceRestTests.swift` |
| 10 | Einnahmen nach Zeitraum: Überschrift, große Schrift | **geschlossen** | `Views/EarningsPeriodCard.swift:18`, `:44-55`; Test `WW0136PeriodCardTests.swift` |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Lücken 1 bis 4 sind neu; 5 und 6 sind Reste. Keine liegt nur außerhalb `Apps/Wiederwert`; Lücke 1 berührt den Kern-Text nur als Vergleich.

1. **Kamera-Satz lässt den Pflicht-Zusatz weg und nennt nur Fotos (neu, gilt auch im App-Store-Stand).** Fundstelle: `Resources/de.lproj/Localizable.strings:62` und `Resources/en.lproj/Localizable.strings:62` („Fotos gehen erst zur Auswertung und nur mit deiner Zustimmung über unseren Vermittler, der nichts speichert, an %@, ohne Orts- und Kameradaten.“), gesetzt ohne Schalter für alle Oberflächen in `Sources/Recipe.swift:147`. Er ersetzt den Kern-Satz `capture.private` (Kern `Packages/PhotoCore/Sources/PhotoCore/Resources/de.lproj/Localizable.strings:183`), der den Zusatz hatte. Warum: A17 verlangt „überall gleich … nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten. Nie ‚nicht gespeichert‘ ohne diesen Zusatz“; Messlatte „Texte gegen das Soll prüfen“ (Befund hoch); Begrüßung (`:12-13`) und Zustimmung (`core.consent.who.lead`, `:911`) sagen es richtig, die Kamera nicht. Außerdem nennt der Satz nur Fotos, obwohl an derselben Kamera der Text zum Foto mitgeht (Datenblatt `APP.md`, Zeile „Optionaler Text“), und „gehen erst zur Auswertung“ ist missverständlich. Belegfoto 2 zeigt genau diesen Satz. Vorschlag: Satz nach dem Wortlaut der Begrüßung, z. B. „Fotos und dein Text zum Foto gehen nur mit deiner Zustimmung über unseren Vermittler an %@, ohne Orts- und Kameradaten. Von uns nicht gespeichert und nicht zum Training verwendet; der Dienst kann Anfragen kurz vorhalten.“ (de/en); Test, der den Satz gegen die Pflichtteile („Training“, „vorhalten“) und gegen das Datenblatt prüft; danach Belegfoto 2 neu. Wortlaut bleibt Rechtsfrage des Inhabers (vorgemerkt), die Pflichtteile nicht. **S**
2. **Fotos sortieren: Warteschlange ohne Obergrenze; Kommentar verspricht eine (neu).** Fundstelle: `Sources/PhotoStack.swift:87-90` (`existing + new`, Kommentar „höchstens so viele Fotos insgesamt wie erlaubt“), `Views/PhotoStackSheet.swift:25` (Grenze 40 nur je Galerie-Wahl). Warum: Nr. 38 (keine unbelegte Aussage), Nr. 39.6, A19. Wer mehrmals „Weitere Fotos hinzufügen“ tippt, kommt auf 80, 120 … Fotos; die ganze Liste wird nach jeder Änderung als ein JSON mit Base64 geschrieben und beim Start ganz geladen (`Sources/PhotoStackStore.swift:13-28`), Speicher und Zeit wachsen mit. Vorschlag: Gesamtgrenze (z. B. 40 Fotos in der Warteschlange) mit Hinweis „Erst ein paar Artikel auswerten“, oder Speicher je Eintrag als eigene Datei; Kommentar richtigstellen; Test „40 + 10 → Hinweis, nichts verloren“. **S**
3. **Fotos sortieren: „Entfernen“ in jeder Zeile, ein Tipp, kein Rückgängig (neu).** Fundstelle: `Views/PhotoStackSheet.swift:101-103` (`role: .destructive`, sofort `PhotoStack.removing`), direkt neben „Passt so“/„Zusammenlegen“ (`:85-100`). Warum: Nr. 40 (jede Ausnahme mit Ausgang), Fassung 3.0 Nr. 9 (Datenverlust): Die Fotos sind aus der Galerie, der Artikel aber aus der Warteschlange weg; ein Fehltipp kostet erneutes Auswählen und Sortieren. Vorschlag: Rückgängig-Hinweis für einige Sekunden (wie Mail) oder Rückfrage; Test der Regel. **S**
4. **Fotos sortieren: Ladewettlauf beim Start (neu).** Fundstelle: `Views/RootView.swift:151-156` (`if photoStack.isEmpty { photoStack = loaded }`), `:158-163`. Wählt jemand neue Fotos, bevor das Laden fertig ist (großes JSON, einige hundert Millisekunden), wird die gespeicherte Liste verworfen und danach überschrieben. Außerdem wartet das Speichern 0,6 s in einer losgelösten Aufgabe; wird die App in dieser Zeit beendet, fehlt die letzte Änderung; nach jedem Laden wird die ganze Liste einmal unnötig neu geschrieben. Warum: Nr. 40, Fassung 3.0 Nr. 9, A19. Vorschlag: `photoStack = loaded + photoStack` (Anhängen wie WW-0127), Knopf „Fotos wählen“ bis zum Laden gesperrt; beim Wechsel in den Hintergrund (`scenePhase`) sofort speichern; nach dem Laden nicht speichern. **S**
5. **Sicherung einlesen: alles auf einmal im Hauptfaden (Rest von Lücke 3).** Fundstelle: `Sources/StackBackup.swift:215-223` (`@MainActor`, ganze Datei dekodiert, alle Teile angelegt, ein `save`), `:172-184` (Hintergrund-Kontext behält alle geholten Teile), `:141` (Kommentar), `Tests/WW0129BackupContainerTests.swift:16` (2-KB-Fotos). Warum: A19 ⛔, Nr. 39.8, Soll F8. Vorschlag: Einlesen über eigenen `ModelContext` im Hintergrund in Stücken (z. B. 20 Teile je `save`, danach `context.reset()` o. ä.), beim Erstellen den Kontext stückweise zurücksetzen; Test mit echten Fotogrößen und Messung der Speicher-Spitze. **M**
6. **eBay-Karte im Kern-Rahmen (Rest von Lücke 5, ab Werk unsichtbar).** Fundstelle: `Views/EbayConnectCard.swift:26` (`Card(padding: 16)` statt Oberflächen-Karte). Warum: Nr. 39.4 (ein Stil). Wirkung gering, solange eBay ohne Schlüssel unsichtbar ist. Vorschlag: `surfaceCard`-Rahmen wie die übrigen Karten; Datei in `WW0131ButtonRowsTests` aufnehmen. **S**

**In Arbeit (Kern-Sitzung), hier nicht bewertet:** „Inserat baut sich beim Warten auf“ (`Sources/ListingBuildUp.swift`, `Sources/Recipe.swift:142-145`, Vermittler `proxy/src/stream.ts`). Unverändert wie 07:20.

Insgesamt: **6 offene Lücken ohne Niels-Bezug** (Datenschutz-Text, wirkt im Store-Stand: 1; Datenverlust oder Speicher: 2, 3, 4, 5; Stil: 6). Keine liegt nur im Kern, in der CI, im Vermittler oder im Börsen-Fenster.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk Zugang 2 zu den 8 verschlüsselten Belegfotos** (Leser-Schlüssel): je Foto sichtbar ja/nein. Besonders: Foto 4 (ist das Korrektur-Blatt offen?), Foto 5 („Abo kündigen“ sichtbar?), Foto 2 (zeigt den Satz aus Lücke 1; nach deren Behebung neu aufnehmen). Erst danach gilt Fall (b). Formal liegen die Fotos nicht unter `docs/qualitaet/Wiederwert/`, wie die Messlatte schreibt; die Auslegung des Koordinators sollte in die Messlatte übernommen werden (außerhalb `Apps/Wiederwert`, Regelzweig).
- **CI-Pause (außerhalb Apps/Wiederwert):** `scripts/aktive_apps.txt` lässt nur GainPlate bauen. Der gemeinsame Stand `a58ec014` ist im Fotolauf gebaut, seine Tests liefen nur paketweise auf Wegwerf-Zweigen.
- **Datenschutzseite:** `docs/wiederwert/privacy.html` weiter mit falschen Sätzen und fehlenden Angaben (`docs/DATENSCHUTZ_ABGLEICH.md`), „1 bis 4 Fotos“ nachzuziehen; Wortlaut Kamera-Satz (Lücke 1) ist Teil derselben Rechtsfrage.
- **Regel für den vorgewählten Preis** (Tipp auf „Weitergeben“ als Bestätigung).
- **Freigabe der neuen Oberfläche für alle (`NewSurface.released`).**
- **Gerätetest W-12, VoiceOver und größte Schrift durch Bedienen (Nr. 10)**, Speicher und Tempo von Sicherung und Fotostapel mit echtem großem Stapel.
- **Verdeckter Freigabe-Lauf (P10, V2, F5), Direktvergleich (A16), Dienst während der Apple-Prüfung (P14), Wiederholbarkeit und Wartezeit neu messen (A9, F11, F12), Zwei-App-Fotovergleich (A20), Rundgang mit echter Auswertung ohne Kauf (A1).**
- **eBay verbinden und veröffentlichen:** Schlüssel und Sandbox fehlen.
- **Abo-Preis in App Store Connect (A4), Wortlaut Datenschutz und Verantwortlicher, echte Menschen:** unverändert.

## 7. Grenzen dieser Prüfung

Nur Quelltext und die offenen Fotos der alten Oberfläche gelesen; kein Bau, kein Simulator. Die verschlüsselten Fotos der neuen Oberfläche habe ich nicht gesehen; was sie zeigen, habe ich nur aus den Schaltern im Code abgeleitet. Die Läufe habe ich über die GitHub-Schnittstelle nachgesehen (Status, Kopf-Stand, Job-Namen), nicht ihre Protokolle. Aussagen zu Speicher und Zeit (Lücken 2, 4, 5) beruhen auf dem Code und bekanntem Verhalten von iOS und SwiftData und sind am Gerät zu bestätigen.
