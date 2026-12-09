# Wiederwert gegen die Messlatte – Neubewertung 9.12.2026 (03:47 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, zuletzt geändert in `28be1a90`, seit 02:15 unverändert; Freigaberegel Nr. 11 aus Fassung 3.1 gilt weiter), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, `docs/SCHLEIFE.md` und `Apps/Wiederwert/SOLL.md` am Code-Stand. Geprüft wurde der Code-Stand **`0101aa9e`** (PR 541, WW-0175) samt PR 539 (`dccd9be7`, WW-0174), Ordner `Apps/Wiederwert` und `Packages/PhotoCore`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 02:15 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0215.md`, Stand `c33cfcf1`).

Seitdem auf `e4wcma` eingemischt: `dccd9be7` (PR 539, WW-0174), `0101aa9e` (PR 541, WW-0175), `0e713a07` (Foto-Ablage), `b8c5e0c7` (PR 542, LIESMICH, nur Doku). `git diff --stat c33cfcf1 0101aa9e -- Apps/Wiederwert Packages proxy`: 16 Dateien, **keine im Kern, keine im Vermittler**. Ich habe nur gelesen (`git show`, eigener Worktree am Stand `0101aa9e`, danach entfernt), nichts gebaut, nichts am Gerät gesehen. Läufe über die GitHub-Schnittstelle und ihre Protokolle (`gh run view --log`) nachgesehen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `0101aa9e`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48220247923 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** WW-0174 schließt zwei der sechs Lücken von 02:15 im Code ganz (doppelte Ablehnungs-Ansage, Tafel-Schwelle), WW-0175 verbreitert die UI-Rundgänge deutlich (Erststart mit Fragebogen, zweites Teil, Häkchen-Tafel, Übergabe bis zur Einstell-Hilfe). Kein Punkt steigt voll, weil jeder betroffene Punkt entweder schon auf 2 steht (Code) oder sein Beleg Teile verlangt, die die Rundgänge nicht tragen: echte Auswertung (alle Rundgänge nutzen das Beispiel-Ergebnis, das nicht einmal als Gratis-Auswertung zählt, siehe 1d), Gerät, Übergabe **an** die Börse, Aufnahme in die CI. A19 bleibt im Code 1 (Sicherung iOS 17 offen). Kein Punkt sinkt; die zwei neuen Fehler (5b Nr. 1 und Nr. 4) treffen keinen gezählten Punkt unmittelbar.
- **Belegfotos: gültig nach Zeit-Regel.** Fotolauf **48220247923** (Workflow „Bildschirmfotos“, Zweig `e4wcma`, Kopf `0101aa9e`, gestartet 03:21:26 UTC, alle 7 Jobs `success`), abgelegt mit `0e713a07` in `qa/privat/Wiederwert-1.enc`; LIESMICH nennt Lauf, Stand und Ablage (PR 542, `b8c5e0c7`, laut Schnittstelle eingemischt). `0101aa9e` ist der letzte App-Code-Stand. **Inhalt ungeprüft** (verschlüsselt, alle acht Zeilen „offen“). Fall (b) braucht nur den Prüfvermerk von Zugang 2.
- **Bau und Tests (selbst in den Protokollen gelesen):**
  - PR 539: Lauf **48212998802** auf `claude/konto1-ww-0174-lauf` @ `f9ffd8b5`; `git diff --stat f9ffd8b5 dccd9be7 -- Apps/Wiederwert Packages` = nur `project.yml` (2 Zeilen: UI-Ziel zusätzlich im normalen Schema, Nachweis-Haken) → inhaltsgleich im Code. Protokoll-Ende: „QA-TIPPS 4: Teil fotografieren → Einverstanden, weiter zur Kamera → Foto aufnehmen → Inserat weitergeben“, `FotoBisInseratUITests` 1 Test 0 Fehler, „TEST SUCCEEDED“.
  - PR 541: Lauf **48218804912** auf `claude/konto1-ww-0175-lauf` @ `f1789348`; Unterschied zu `0101aa9e` wieder nur diese 2 Zeilen in `project.yml` → **inhaltsgleich im Code**. Protokoll: `HauptwegeUITests` 3 Tests, `WiederwertUITests.xctest` 4 Tests, 0 Fehler, „TEST SUCCEEDED“; QA-TIPPS: Erststart 7/8, ZweitesTeil 3/4, Tafel 3/3 über „Weiter (2)“, UebergabeBoerse 2/2 (Messlatte will 1).
  - Die Zahl der Unit-Tests steht in beiden Protokollen nicht (nur das Ende des Laufs, 120 Zeilen). „TEST SUCCEEDED“ gilt für das ganze Schema, also auch für `WiederwertTests` – grün ja, Anzahl unbelegt.
  - Damit ist zum ersten Mal der **letzte App-Stand selbst** (inhaltsgleich) mit Unit- und UI-Tests grün gelaufen; 02:15 war das nicht so.
- **Von den 6 Lücken von 02:15 (5b): 2 geschlossen** (1 doppelte Ablehnungs-Ansage, 5 Tafel-Schwelle), **3 teilweise** (3 Tests, 4 UI-Rundgang, 6 Doku), **1 offen** (2 Sicherung iOS 17). Einzelheiten 5a.
- **Neu gefunden (eigene Prüfung der neuen Änderungen):**
  1. **„Teile wählen“ wählt auch Teile vor, die schon bei derselben Börse online sind** – nämlich wenn sie über „Ist online? Ja“ statt über das Häkchen im Börsen-Assistenten als online markiert wurden. `BoerseBoard.prepicked` (`Sources/BoerseBoard.swift:31-34`) fragt wie `preselected` (`:40-45`) nur `isListed(on:)` = `listedBoersen` (`Sources/BoerseAssistant.swift:317`); `markOnline` setzt `stage = .listed`, aber kein Börsen-Häkchen (`Sources/Views/StackView.swift:1213-1224`), aufgerufen u. a. aus der Stapel-Zeile mit `item.marketplace = platform.rawValue` (`StackView.swift:967-969`) und aus dem Ergebnis (`Views/ItemResultView.swift:256`, `:564`). Ein so markiertes Teil steht vorgewählt und dieselbe Börse ist auf der Tafel angehakt → Einladung zum doppelten Einstellen. Der Fehler in `preselected` ist älter (WW-0082), wird durch die neue Vorauswahl aber vom Opt-in zum Opt-out (5b Nr. 1).
  2. **`-qaReset` ist nur in Debug wirksam – das stimmt; „wie nach einer frischen Installation“ stimmt nicht.** `QAReset.isRequested` liefert ohne `DEBUG` fest `false` (`Sources/QAReset.swift:23-29`); XcodeGen setzt `DEBUG` nur in der Debug-Konfiguration, `Config/Base.xcconfig` überschreibt das nicht, TestFlight baut `-configuration Release` (`.github/workflows/testflight.yml:88`). **Sicher.** Aber zurückgesetzt werden nur die Standard-Einstellungen, die Teile und der Foto-Stapel (`:13-20`). Es bleiben: Schlüsselbund (Kern `Access/Purchases.swift:30`, `:209`: `free-scans-used`, Paket-Guthaben; eBay-Zugang `Sources/EbayConnect.swift:149-164`), App-Gruppe (`PhotoCoreShared/SharedSnapshot.swift:20`) und die Abzeichen: `badges` wird als Eigenschafts-Startwert **vor** dem `init`-Rumpf geladen (`Sources/WiederwertApp.swift:8`), also vor dem Zurücksetzen, und behält die alten Abzeichen im Speicher. Für die heutigen Rundgänge ohne Folgen (Beispiel-Ergebnisse zählen nicht, 1d), für einen Rundgang mit echter Auswertung oder einen späteren Abzeichen-Test schon (5b Nr. 4).
  3. **Tafel-Weg prüft 2 statt 3 Teile** (bekannt, WW-0176 läuft, nicht gewertet): Ursache im Code bestätigt – „Schließen“ fragt bei Beispiel-Ergebnissen nicht nach dem Ablegen (`ResultClose.shouldAsk`, `Views/ItemResultView.swift:1851-1853`: `!isDemo`), Teil 3 landet also nie im Stapel; der Test wartet nur 3 s auf die Frage und läuft still weiter (`UITests/HauptwegeUITests.swift:123-127`). Die Grenze „3 Tipps“ ist trotzdem erreicht, weil sie nicht von der Teilezahl abhängt.
  4. **Grenzen der Rundgänge sind selbst gesetzt** und meist der heutige Stand (`HauptwegeUITests.swift:3-11`): Erststart 8 und Tafel 3 „der Masterplan nennt keine Zahl“; Übergabe 2, obwohl die Messlatte 1 verlangt. Ein grüner Lauf heißt also „nicht schlechter als heute“, nicht „Messlatte erfüllt“. Ehrlich vermerkt (Zeile nennt den Abstand), aber für Nr. 33 kein Beleg der Erfüllung.
- **Sperrpunkte:** A21 im Code erfüllt, Reihenfolge jetzt auch im Erststart belegt (Fragebogen → Zustimmung → Foto), Wortlaut nur per Foto (ungeprüft). A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise (Sicherung iOS 17). A1 im Code erfüllt, Erststart-Rundgang jetzt mit Fragebogen; echte Auswertung fehlt. A4: Bezahlseite kommt im Erststart gar nicht vor (Einstieg direkt zur Kamera), „Rundgang nach Schließen“ fehlt weiter. A20 im Code erfüllt, Zwei-App-Fotovergleich fehlt. **Freigabe: nein.**
- **Wichtig, unverändert:** Alles Neue gilt nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`). Alle Rundgänge starten mit `-newSurface YES`.

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt` (Block „Belegfotos der Messlatte“, seit 02:15 unverändert: `git diff c33cfcf1 0101aa9e -- Apps/Wiederwert/screenshots.txt` leer), LIESMICH `b8c5e0c7`. Lauf **48220247923**, Code `0101aa9e`, abgelegt `0e713a07` (`qa/privat/Wiederwert-1.enc`). Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung unverändert:

| Nr. | Pflichtfoto | Schalter | Hebt im Fall (b) |
| --- | --- | --- | --- |
| 1 | Zustimmung | `privat-beleg-1-zustimmung` | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` | nichts (A17 teilweise) |
| 3 | ganzes Ergebnis | `privat-beleg-3a/3b` | A14, B4.1, B4.3, P1, P12, A7, A13, B4.2 (die letzten drei nur, wenn die Preis-Zeilen sichtbar sind) |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | A6 |
| 6 | Bezahlseite | `privat-beleg-6-bezahlseite` | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | nichts (A19 teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | nichts (A19 teilweise) |

Kein Pflichtfoto zeigt WW-0174/0175 (Ansagen, Schwelle, Vorauswahl sind keine Pflichtfoto-Inhalte). Die Bildschirmfotos der Rundgänge (`privat-erststart-*`, `privat-tafel-*`, `privat-boerse-*`, Anhänge im Testergebnis) sind **nicht** abgelegt und nicht geprüft; sie zählen nicht als Belegfotos.

## 1b. Nachprüfung der eingemischten Pakete (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| WW-0174 Ablehnungsseite | nicht mehr doppelt | `Sources/FailureAnnounce.swift:17-19`: `.rejected` → `nil`; Fehlerseite unverändert wörtlich (`:12-16`). `Views/RootView.swift:228-230`: Kommentar berichtigt, Aufruf bleibt (spricht nur, wenn Text da). Kern `Capture/ScanFlow.swift:832-838` sagt die Ablehnung selbst an (Kern unverändert seit PR 532). Tests: `Tests/WW0170LueckenTests.swift:35-39` umgedreht (`testAblehnungSagtDerKern`), `Tests/WW0174LueckenTests.swift:8-12` | **stimmt (geschlossen im Code).** Rest klein und im Kern: die Zeile „zählt nicht“ der Ablehnungsseite spricht niemand. Gerät unbelegt |
| WW-0174 Tafel-Schwelle | Menü zählt tafelfähige Teile über `StackItemDerived.boardEligible` | `Sources/StackDigest.swift:114-115`, `:132`: `boardEligible = BoerseBoard.isEligible(sold:usable:)`, gerechnet einmal je Fingerabdruck; `boardEligibleCount` (`:143-144`); `Views/StackView.swift:218-221` nutzt `cache.current.boardEligibleCount`. Dieselbe Regel in `BoerseBoard.eligible` (`Sources/BoerseBoard.swift:25-26`, `:37`). Der Zwischenspeicher wird zu Beginn von `body` aufgefrischt (`StackView.swift:91`), aber nur mit neuer Oberfläche – das Menü erscheint auch nur dann (`surfaceOn: newSurface`). Test `testUeberblickZaehltTafelfaehige` mit echten Teilen | **stimmt (geschlossen).** |
| WW-0174 Satzzeichen | auch hinter „…?“ und „…“ kein Punkt dazu | `Sources/Views/SpokenHelp.swift:43-46`. Randfall: Ein Teil, das mit `.“` endet, bekommt noch „. “ (`„Weiter.“. `); heute ohne Wirkung (kein deutscher Text endet so, `grep` in `de.lproj`) | **stimmt.** |
| WW-0174 Rückkehr-Ansage | 5 min | `SpokenHelp.swift:88`, geprüft `:115`; Test `WW0174LueckenTests.swift:36` | **stimmt.** |
| WW-0174 Doku | `APP.md`, `SOLL.md`-Kopf | `APP.md:56-58` drei neue Zeilen (Einrichtung/Tafel, VoiceOver, UI-Rundgang); `SOLL.md:3-4` auf `c33cfcf1`/02:15 | **stimmt für 02:15,** mit WW-0175 aber wieder überholt (5b Nr. 6) |
| WW-0175 UI-Rundgänge | Erststart, drei Teile mit zweitem Teil, Tafel, Übergabe an Kleinanzeigen | `UITests/HauptwegeUITests.swift`: Start mit `-qaReset YES -newSurface YES -shotStage 0/2 -qaShutter YES` (`:32-40`). Erststart ab Stufe 0 (Fragebogen, `:44-52`); drei Teile (`:54-87`), Teil 2 gezählt von „Fotografieren“ bis Vorschau oder Börsen-Hilfe (`:62-68`), Teil 3 nur geschlossen (`:72-74`, umgeht absichtlich die Einrichtung beim dritten Teil); Tafel über „Mehr“ → „Bei mehreren Börsen einstellen“ → „Weiter (n)“ (`:76-86`); Übergabe vom Ergebnis bis „Bei Kleinanzeigen einstellen“, der **Einstell-Hilfe in der App** (`:89-104`). Eigenes Schema, nicht in der CI (`project.yml:66-97` unverändert, Kopf `:12-13`) | **stimmt, mit Grenzen** (1d; neue Fehler 3 und 4 in Abschnitt 0) |
| WW-0175 `-qaReset` | nur Debug | `Sources/QAReset.swift:23-29` `#if DEBUG`; Aufruf `Sources/WiederwertApp.swift:12` vor `CoreServices` (`:16`), also auch vor dem Setzen der `shotStage` (Kern `Shell/CoreServices.swift:27-30`) – richtige Reihenfolge. Gleicher Speicher wie die App (`ModelContainer(for: ClosetItem.self)`, wie `TaskScreenshots.swift:115`). Test `Tests/WW0175QAResetTests.swift` prüft nur „ohne Argument bleibt alles“ | **sicher nur in Debug; unvollständig** (Schlüsselbund, App-Gruppe, Abzeichen; 5b Nr. 4) |
| WW-0175 Vorauswahl `prepicked` | „Teile wählen“ startet mit allen Teilen, die nicht überall eingestellt sind | `Sources/BoerseBoard.swift:29-34`; einmal beim Erscheinen (`Views/BoerseBoardSheet.swift:59-65`, Merker `:15`, damit Zurück-Wechsel die Wahl nicht überschreibt). Nur tafelfähige Teile (`eligible`), nur gewählte Börsen; ohne Börsen leer. Test `WW0175BoardPrepickTests` | **stimmt in der Regel, aber Lücke:** „eingestellt“ heißt nur Häkchen im Assistenten, nicht „Ist online? Ja“ → Teil kann bei der Börse vorgewählt werden, bei der es schon online ist (neuer Fehler 1, 5b Nr. 1). Hinweis ohne Punktwirkung: Bei vielen offenen Teilen steht jetzt alles vorgewählt („Weiter (30)“) – gewollt nach Masterplan, aber Abwählen kostet dann Tipps |

## 1d. Was die UI-Rundgänge belegen und was nicht

| Belegt (Simulator, Debug-Bau, Lauf 48218804912, inhaltsgleich mit `0101aa9e`) | Nicht belegt |
| --- | --- |
| **Erststart (A1-, A18-, A21-Teil):** frische App → Fragebogen (5 Seiten: „Weiter“, „Überspringen“, drei Antworten) → Zustimmung → Auslöser → Ergebnis, **7 Tipps**, ohne Kauf, ohne Bezahlseite davor, ohne Absturz | **Echte Auswertung:** überall das feste Beispiel (`DemoItem.json`), kein Vermittler, keine KI. Das Beispiel zählt nicht einmal als Gratis-Auswertung (`Views/RootView.swift:89`, `:115` → `Sources/Selling.swift:1642-1643`: `!isDemo`), die Gratis-Sperre (3 Auswertungen) wird also **nie** verbraucht – die 02:15 notierte „echte Gratis-Sperre“ im Rundgang ist nur die Prüfung `canScan`, nicht das Zählen. A1 „erstes **echtes** Ergebnis“ bleibt offen |
| **Zweites Teil (Nr. 33, Tipper beim zweiten Mal):** „Fotografieren“ → Auslöser → „Inserat weitergeben“, **3 Tipps** bis Vorschau bzw. Börsen-Hilfe; keine Einrichtung, keine Zustimmung mehr beim zweiten Teil (WW-0173 im Simulator bestätigt) | **Übergabe an die Börse** (Kopieren, Öffnen, Teilen-Menü, „eingestellt“): alle Wege enden in der App. Damit weder Nr. 33 „Übergabe mit einem Tipper“ (heute 2 bis zur Einstell-Hilfe, dann weitere) noch P4, V1, F4, W-12 |
| **Kaskade „Häkchen-Tafel ab 2“:** Menüpunkt erscheint mit 2 tafelfähigen Teilen und 2 vorgewählten Börsen **vor** der Einrichtung; Tafel in 3 Tipps; Vorauswahl wirkt („Weiter (2)“ ohne einzelnes Antippen) | Tafel mit 3 Teilen (Test legt Teil 3 nicht ab, WW-0176 offen); Einrichtung beim dritten weitergegebenen Teil (absichtlich umgangen, `HauptwegeUITests.swift:72`); Erstellen über die Tafel (Schritt „run“) |
| **Übergabe-Weg:** Ergebnis → „Inserat weitergeben“ → Zeile „Kleinanzeigen, offen“ → Einstell-Hilfe, **2 Tipps** | **Zeit bis zum Ziel gegen einen KI-Chat** (Nr. 33): nicht gemessen; Testdauern (z. B. 26,7 s Übergabe-Weg) enthalten feste 2,6 s Beispiel-Wartezeit und Test-Wartezeiten und sind kein Maß |
| Zustimmung kommt im Erststart **nach** dem Fragebogen und **vor** dem ersten Foto (Tipp-Reihenfolge im Log) | Bezahlseite: kommt im Erststart nicht vor (Einstieg direkt zur Kamera, `Sources/WiederwertApp.swift:24-25`); „Rundgang nach Schließen“ (A4) also weiter offen |
| | Gerät, VoiceOver, größte Schrift, dunkle Darstellung (A19); Sicherung iOS 17 |
| | **Dauerhafte Wirkung:** nicht in der CI; ein Rückschritt fällt nur auf, wenn jemand den Nachweis-Lauf startet |

Punktwirkung: keine volle Hebung (Begründung je Punkt in Abschnitt 1). Für die Freigabe (Nr. 11, „Technik-Rundgang am selben Stand“) ist das ein deutlich breiterer Teilbeleg im Simulator, erstmals am (inhaltsgleichen) letzten Stand – nicht am Gerät, nicht mit echter Auswertung.

## 1. Teil A, Punkt für Punkt

Schema wie 02:15. Geändert gegenüber 02:15: **fett** (nur Begründungen, keine Zahl).

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | **Erststart-Rundgang: Fragebogen → Zustimmung → Foto → Ergebnis ohne Kauf (7 Tipps). Gezählt 1: Beispiel- statt echtes Ergebnis, Gratis-Zählung im Rundgang nie berührt (1d), nicht am Gerät.** | `Sources/Recipe.swift:47`, `UITests/HauptwegeUITests.swift:44-52` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | **Bezahlseite kommt in keinem Rundgang vor; „Rundgang nach Schließen“ fehlt weiter.** Preis in App Store Connect (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:49-50` |
| A6 | 2 | 1 | 2 | Foto 5. | Kern `CoreSettingsView.swift` |
| A7 | 2 | 1 | 2 | Unverändert; (b) nur, wenn Foto 3 die Zeile zeigt. | `Sources/PriceChoice.swift` |
| A8 | 2 | 1 | 1 | Unverändert. | `Sources/Selling.swift` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md` Abschnitt 3 |
| A10 | 2 | 1 | 1 | Unverändert; Testfoto-Lauf am Stand fehlt. | Kern `ScanFlow.swift:532-540`, `:832-838` |
| A11 | 2 | 1 | 2 | Foto 4. | `Sources/FactPick.swift` |
| A12 ⛔ | 2 | 1 | 1 | Unverändert. | `de/en:46`, `Sources/ResultPreselect.swift` |
| A13 | 2 | 1 | 2 | Unverändert; (b) nur mit Foto 3. | `Sources/PriceChoice.swift` |
| A14 | 2 | 1 | 2 | Foto 3. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | **Tafel-Menü zählt jetzt tafelfähige Teile (WW-0174); Tafel im Rundgang erreicht.** Gezählt 1 wie bisher. | `Views/StackView.swift:218-221` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | Unverändert (Datenschutzseite und App-Store-Angaben beim Inhaber). | `de:956`; Kern `CaptureView.swift:268-308` |
| A21 ⛔ | 2 | 1 | 2 | **Reihenfolge jetzt auch im Erststart belegt (nach dem Fragebogen, vor dem ersten Foto); Wortlaut mit Dienstnamen nur per Foto 1 (ungeprüft), darum (a) weiter 1.** | `core.consent.*`, Lauf 48218804912 |
| A18 | 2 | 1 | 1 | **Fragebogen im Rundgang gezählt (5 Seiten, 3 Antworten); zweites Teil ohne Einrichtung im Simulator belegt.** Gezählt 1: „Ergebnis nutzt die Antworten“ unbelegt, Gerät unbelegt, Einrichtung beim dritten Teil umgangen. | `Sources/BoerseSetup.swift:61-70`, `HauptwegeUITests.swift:62-68` |
| A19 ⛔ | 1 | 1 | 1 | **Ablehnungsseite einmal statt doppelt (WW-0174); Hauptwege im Simulator ohne Absturz.** Offen: Sicherung iOS 17 (5b Nr. 2); nichts am Gerät (Stufe 1 ohne Befund „hoch“ nicht geprüft). | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). B4.4 (Übergabe) hebt der Übergabe-Weg nicht, weil er in der App endet. Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich: `git diff c33cfcf1 0101aa9e -- Apps/Wiederwert/SOLL.md` betrifft nur den Kopf (`:3-4`). P4 und V1 („Rundgang; Gerätetest W-12“) hebt der Übergabe-Weg nicht, weil er vor der Börse endet. P8 (erster Start) hat jetzt einen Simulator-Rundgang, gezählt bleibt es am Foto (Begrüßung, Bezahlseite). F8 bleibt Code 2 / gezählt 1 (Sicherung iOS 17). F12 (keine künstliche Wartezeit) ist durch die Rundgänge nicht berührt, weil das Beispiel-Ergebnis absichtlich 2,6 s wartet (Kern `AI/AnalysisClient.swift:115`). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 02:15) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Ablehnungsseite (Kern) | **einmal angesagt** (nur Kern; App schweigt) | „zählt nicht“ nicht mitgesprochen (Kern, klein); Gerät unbelegt |
| Fehlerseite (Kern) | unverändert wörtlich | – |
| Ergebnis / Übergabe / Stapel-Zeile | „App fehlt“ verfällt nach 5 statt 15 min | 1,5 s Wartezeit geschätzt; Gerät unbelegt |
| Börsen-Assistent, Hinweise | auch „…?“ und „…“ ohne angehängten Punkt | Randfall `.“` (ohne heutige Wirkung) |
| Häkchen-Tafel | Menüpunkt nur, wenn die Tafel wirklich 2 Teile hat; Vorauswahl spart Tipps | Vorauswahl kann bei einer Börse anhaken, wo das Teil schon online ist (5b Nr. 1) |
| Stapel / Sicherung | – | nach dem Einlesen unter iOS 17 evtl. keine neuen Teile ohne Neustart (5b Nr. 2) |
| Ganze App | vier UI-Rundgänge im Simulator grün am letzten Stand | nicht in der CI (5b Nr. 3); Wortsuche-Tests geblieben (5b Nr. 5) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 6 Lücken der Bewertung von 02:15 UTC

| Nr. 02:15 | Lücke | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Ablehnungsseite doppelt angesagt | **geschlossen (im Code)** | `Sources/FailureAnnounce.swift:17-19` (`.rejected` → `nil`), Kommentare `:5-7`, `Views/RootView.swift:228-229` berichtigt; Tests `WW0170LueckenTests.swift:35-39`, `WW0174LueckenTests.swift:8-12`; `APP.md:57`. Gerät unbelegt |
| 2 | Sicherung einlesen, iOS 17 | **offen** | keine Änderung an `Views/BackupView.swift`, `Views/StackView.swift:15`, `Views/RootView.swift:31-36`; nur Gerätetest-Punkt `APP.md:55` → 5b Nr. 2 |
| 3 | Tests teils Wortsuche, Ablauf über mehrere Teile ungetestet | **teilweise** | neu: Ablauf über drei Teile im UI-Rundgang (`HauptwegeUITests.swift:54-87`, zweites Teil ohne Einrichtung); `testUeberblickZaehltTafelfaehige` mit echten Teilen. Geblieben als Wortsuche: `Tests/WW0168BoardThresholdTests.swift:17-23` (prüft weiter nur, dass `StackView.swift` den Text `BoerseBoard.menuShown(eligibleCount:` enthält), `Tests/WW0123AnnounceOnlyNewTests.swift:12-18`, `Tests/WW0165FreigabeBefundeTests.swift:28-30`, `Tests/WW0166LueckenTests.swift:39-42`. Einrichtung beim dritten Teil weiter nur als Einzelregel → 5b Nr. 5 |
| 4 | UI-Rundgang: nicht in der CI, ohne ersten Start, ohne Übergabe | **teilweise** | (b) erster Start: **erledigt** (`HauptwegeUITests.swift:44-52`, ab `-shotStage 0`), Bezahlseite allerdings gar nicht im Weg; Übergabe: nur bis zur Einstell-Hilfe in der App (`:101`); (a) CI: **offen** (`project.yml:66-97`, eigenes Schema; Nachweis nur über Wegwerf-Commit im Lauf-Zweig); (c) Anhänge verschlüsselt ablegen: **offen** → 5b Nr. 3 |
| 5 | Menü der Tafel zählt nicht verkaufte statt tafelfähige Teile | **geschlossen** | `Views/StackView.swift:218-221`, `Sources/StackDigest.swift:114-115`, `:132`, `:143-144`, eine Regel `BoerseBoard.isEligible` (`Sources/BoerseBoard.swift:37`); Test mit Teilen |
| 6 | Doku hinkt | **teilweise** | erledigt: `APP.md:56-58` (WW-0168/0170/0173/0174, UI-Rundgang), `SOLL.md:3-4` auf `c33cfcf1`/02:15. Offen bzw. neu überholt → 5b Nr. 6 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar, ohne den Kern zu ändern. „neu“ = durch die eingemischten Pakete entstanden oder erst jetzt gefunden.

1. **Vorauswahl der Häkchen-Tafel übersieht „Ist online? Ja“ (neu, WW-0175 verstärkt einen Fehler aus WW-0082).** Fundstelle: `Sources/BoerseBoard.swift:31-34` (`prepicked`) und `:40-45` (`preselected`), beide über `isListed(on:)` = nur `listedBoersen` (`Sources/BoerseAssistant.swift:317`); `markOnline` setzt nur `stage`, kein Börsen-Häkchen (`Sources/Views/StackView.swift:1213-1224`), Aufrufe mit bekannter Plattform `StackView.swift:967-969` (`item.marketplace = platform.rawValue`), `Views/ItemResultView.swift:256`, `:564`. Warum: Ein Teil, das schon bei Kleinanzeigen online ist, steht vorgewählt und Kleinanzeigen ist angehakt → doppeltes Inserat bei derselben Börse (Masterplan „ohne Schutz der Börse zu umgehen“, Tagesgrenze E5, V1; Nr. 40 Vertrauen). Vorschlag: In `BoerseBoard` eine Regel „bei Börse X schon online“ = `isListed(on: X)` **oder** `listing(on: X)?.status == .listed` **oder** (`stage >= .listed` und `marketplace == X.rawValue`); `prepicked`, `preselected` und `toggledRow` darüber; alternativ `markOnline` setzt bei bekannter Plattform das Häkchen mit (`recordListed`). Test: Teil über „Ist online? Ja“ bei Kleinanzeigen → nicht für Kleinanzeigen vorgewählt, für Vinted schon. **S**
2. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 19:16).** Fundstelle: `Sources/Views/BackupView.swift:88-105`, `Sources/Views/RootView.swift:31-36`, `Sources/Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19 ⛔, F8. Vorschlag wie 02:15: Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)`, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; Test für die Regel „wann neu laden“. **S–M**
3. **UI-Rundgänge: nicht in der CI, Tafel nur mit 2 Teilen, Übergabe endet in der App, Anhänge nicht abgelegt (Rest von 02:15 Nr. 4).** Fundstelle: `project.yml:66-97` (eigenes Schema; Nachweis nur über einen Wegwerf-Commit, der das UI-Ziel ins normale Schema hängt, Unterschied `f1789348`↔`0101aa9e`); `UITests/HauptwegeUITests.swift:72-74` und `:118-127` (Teil 3 wird bei Beispiel-Ergebnissen nicht abgelegt, weil `ResultClose.shouldAsk` `!isDemo` verlangt, `Views/ItemResultView.swift:1851-1853`; WW-0176 offen); `:101` (Ziel ist die Einstell-Hilfe, nicht die Börse); `:3-11` (Grenzen selbst gesetzt, Übergabe 2 statt Messlatte 1). Warum: Nr. 11 (Technik-Rundgang am selben Stand, dauerhaft), Nr. 33 (Übergabe in einem Tipp), A1 ⛔/A4 ⛔, Kaskade „Tafel ab 2“ mit drei Teilen. Vorschlag: (a) die UI-Rundgänge als eigenen Schritt in `ci.yml` bei jeder Wiederwert-Änderung (QA-TIPPS-Zeilen als Ergebnis); (b) WW-0176 einmischen und im Tafel-Weg „Weiter (3)“ verlangen statt „Weiter (“; (c) Übergabe-Weg bis „Titel kopieren“/„Kleinanzeigen öffnen“ verlängern und den Wechsel nach Safari prüfen (`XCUIApplication(bundleIdentifier: "com.apple.mobilesafari").wait(for: .runningForeground…)`), damit die Zahl bis zur Börse gezählt ist; (d) Anhänge `privat-*` verschlüsselt neben den Belegfotos ablegen. **M**
4. **`-qaReset` setzt nicht alles zurück (neu, WW-0175).** Fundstelle: `Sources/QAReset.swift:11-21` (nur Standard-Einstellungen, Teile, Foto-Stapel); bleiben: Schlüsselbund (Kern `Access/Purchases.swift:30`, `:209`: `free-scans-used`, Paket-Guthaben; `Sources/EbayConnect.swift:149-164`), App-Gruppe (Kern `PhotoCoreShared/SharedSnapshot.swift:20`), Abzeichen (`Sources/WiederwertApp.swift:8`: `badges` wird vor `QAReset.runIfRequested()` in `:12` geladen); Kopf-Kommentar `QAReset.swift:4-7` und `WiederwertApp.swift:11` versprechen „wie nach einer frischen Installation“. Warum: Ein Rundgang mit echter Auswertung (nötig für A1 „echtes Ergebnis“) verbraucht Gratis-Auswertungen im Schlüsselbund; nach drei Läufen auf demselben Simulator oder Gerät käme die Bezahlseite und der Rundgang bräche ab bzw. zeigte etwas anderes als eine frische Installation (Nr. 11, A1). Vorschlag: in `QAReset` (nur Debug) zusätzlich `SecItemDelete([kSecClass: kSecClassGenericPassword])` für die App, die App-Gruppe leeren, `badges` im `init` nach dem Zurücksetzen anlegen (`_badges = State(initialValue: …)`); Kommentar bis dahin ehrlich („Einstellungen und Teile, nicht Schlüsselbund“). Optional den ganzen Aufruf in `#if DEBUG` setzen, damit der Lösch-Code gar nicht im Release liegt. **S**
5. **Tests weiter teils Wortsuche; Einrichtung beim dritten Teil nur als Einzelregel (Rest von 02:15 Nr. 3).** Fundstelle: `Tests/WW0168BoardThresholdTests.swift:17-23`, `Tests/WW0123AnnounceOnlyNewTests.swift:12-18`, `Tests/WW0165FreigabeBefundeTests.swift:28-30`, `Tests/WW0166LueckenTests.swift:39-42`; UI-Rundgang umgeht die Einrichtung (`HauptwegeUITests.swift:72`). Warum: Nr. 10, Nr. 21. Vorschlag: die vier Wortsuchen durch Verhaltensprüfungen ersetzen (für WW0168 reicht jetzt `StackDigest.boardEligibleCount` + `menuShown`, der Quelltext-Test kann weg); im UI-Rundgang einen vierten Weg „Teil 3 weitergeben → Einrichtung erscheint genau jetzt“. **M**
6. **Doku hinkt wieder einen Schritt (Rest von 02:15 Nr. 6, Teile neu).** Fundstelle: `SOLL.md:3` (`c33cfcf1`, Code ist `0101aa9e`; Punktzahl-Verweis 02:15); `SOLL.md:259-268` (Abschnitt 11: „Gemessen? nein“ – es gibt jetzt Simulator-Messungen: zweites Teil 3 Tipps bis Vorschau/Börsen-Hilfe, Übergabe 2 bis zur Einstell-Hilfe, Erststart 7; Ziel bleibt die Plattform); `APP.md:58` sagt „Belegt nicht: Fragebogen, … zweites Teil, Übergabe an eine Börse“ – seit WW-0175 teils überholt; `APP.md` nennt weder `HauptwegeUITests` noch `-qaReset` noch die Vorauswahl in „Teile wählen“. Warum: Nr. 5 (Fassung und Code-Stand), Nr. 10, Nr. 33. Vorschlag: Kopf auf `0101aa9e` und diese Bewertung; Abschnitt 11 um drei Zeilen „Simulator, Beispiel-Ergebnis“; `APP.md:58` neu schreiben (vier Wege, Grenzen, was nicht belegt ist, `-qaReset` nur Debug und was es nicht löscht). **S**

Insgesamt: **6 offene Lücken ohne Niels-Bezug** (vorher 6), davon neu: Nr. 1 und Nr. 4 (ganz), Teile von Nr. 3 und Nr. 6. Alle in `Apps/Wiederwert` behebbar.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48220247923 (Code `0101aa9e`, Ablage `0e713a07`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein; besonders Foto 1 (Dienstname, eBay-Hinweis), 2b, 3 und 8. Damit Fall (b) (66,1). Jedes Einmischen in `Apps/Wiederwert` (z. B. WW-0176, nur `UITests/`, zählt als App-Ordner) macht die Fotos wieder älter als den Code.
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben; A17-Wortlaute; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Ablehnungsseite mit VoiceOver (jetzt einmal?); Qualitäts- und Fehlerseite; „App fehlt“ mit Rückkehr aus Safari; Sicherung einlesen unter iOS 17; Einrichtung beim dritten Teil; Häkchen-Tafel mit einem über „Ist online? Ja“ markierten Teil; Kamera bei größter Schrift; die vier Rundgänge mit echter Auswertung und Übergabe bis in die Börse.
- **Lauf/Geld:** Rundgang mit echtem Vermittler (A1 „echtes Ergebnis“, Zeit gegen KI-Chat Nr. 33), Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `0101aa9e` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft; P4/P11 Gerätetest offen) |
| kein offener Sperrpunkt | **nein:** A19 teilweise (Sicherung iOS 17, nichts am Gerät); A1 (echtes Ergebnis), A4 (Rundgang nach Schließen), A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise, besser als 02:15:** Unit- und UI-Tests grün an einem mit `0101aa9e` inhaltsgleichen Stand (Lauf 48218804912; Unit-Test-Anzahl nicht im Protokoll), vier Wege im Simulator mit Beispiel-Ergebnis; kein Rundgang am Gerät, keiner mit echter Auswertung, keiner bis in die Börse; Rundgänge nicht dauerhaft in der CI |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen; Zeit gegen KI-Chat nicht gemessen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich unverändert: Die erste einzureichende Fassung nach Masterplan Nr. 1 („Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster) ist am Code-Stand nicht gebaut; der Store-Entwurf setzt `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `0101aa9e` gelesen (eigener Worktree, `git show`); kein Bau, kein Simulator, kein Gerät. Läufe über die GitHub-Schnittstelle samt Protokoll nachgesehen (die Protokolle enthalten nur das Ende der Testausgabe); Inhaltsgleichheit der Nachweis-Stände per `git diff --stat` geprüft. Die Fotos und die Anhänge der Rundgänge sind verschlüsselt bzw. nicht abgelegt; was sie zeigen, ist aus Schaltern und Test-Code abgeleitet. Aus dem Quelltext abgeleitet und nicht ausgeführt: 5b Nr. 1 (Vorauswahl bei „Ist online? Ja“) und 5b Nr. 4 (was `-qaReset` nicht löscht; dass `DEBUG` in der Debug-Konfiguration gesetzt ist, folgt aus den XcodeGen-Voreinstellungen und daraus, dass `-qaShutter` im selben Bau wirkt). Der Lauf WW-0176 (`origin/claude/konto1-ww-0176`) ist nicht gewertet. Die Doku-Dateien unter `docs/wiederwert/` habe ich nicht erneut gegen den Code geprüft.
