# Wiederwert gegen die Messlatte – Neubewertung 9.12.2026 (04:45 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, zuletzt geändert in `28be1a90`, seit 03:47 unverändert; Freigaberegel Nr. 11 aus Fassung 3.1 gilt weiter), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, `docs/SCHLEIFE.md` und `Apps/Wiederwert/SOLL.md` am Code-Stand. Geprüft wurde der Code-Stand **`2607225c`** (PR 546, WW-0177) samt PR 543 (`24f5f608`, WW-0176), Ordner `Apps/Wiederwert` und `Packages/PhotoCore`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 03:47 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0347.md`, Stand `0101aa9e`).

Seitdem auf `e4wcma` eingemischt: `24f5f608` (PR 543, WW-0176, nur `UITests/`), `2607225c` (PR 546, WW-0177), `e5a9846f` (Foto-Ablage), `481626ef` (PR 548, LIESMICH, nur Doku). `git diff --stat 0101aa9e 2607225c -- Apps/Wiederwert`: 8 Dateien (5 Quell-/Testdateien, 1 UI-Test, `APP.md`, `SOLL.md`), **keine im Kern, keine im Vermittler**. `git log -1 -- Apps/Wiederwert` auf `e4wcma` = `2607225c`. Ich habe nur gelesen (`git show`, eigener Worktree am Stand `2607225c`, danach entfernt), nichts gebaut, nichts am Gerät gesehen. Läufe über die GitHub-Schnittstelle (`gh run view`, `--log`) nachgesehen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `2607225c`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48227478504 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** WW-0176 schließt den Tafel-Weg mit drei Teilen (jetzt „Weiter (3)“ verlangt) und belegt nebenbei im Simulator die Börsen-Einrichtung beim dritten weitergegebenen Teil. WW-0177 schließt die `-qaReset`-Lücke von 03:47 vollständig und den direkten Fall der Tafel-Lücke („Ist online? Ja“ wird jetzt erkannt). Kein Punkt steigt voll: betroffene Punkte stehen im Code schon auf 2, gezählt fehlt weiter echte Auswertung, Gerät, Übergabe bis in die Börse, Foto-Prüfvermerk. A19 bleibt im Code 1 (Sicherung iOS 17 unverändert offen).
- **Kein Punkt sinkt, aber ein neuer Fehler mit Wirkung für Nutzer:** Die neue Regel `ClosetItem.isAlreadyOn` meldet „schon eingestellt“ auch dort, wo das Teil **nicht** ist (5b Nr. 1). Er trifft wie der Vorgänger-Fehler von 03:47 keinen gezählten Punkt unmittelbar (gleiche Behandlung wie 03:47); er ist aber der wichtigste offene Punkt, weil er eine falsche Aussage in der App erzeugt und die Tafel für diese Börse sperrt.
- **Belegfotos: gültig nach Zeit-Regel.** Fotolauf **48227478504** (Workflow „Bildschirmfotos“, Zweig `e4wcma`, Kopf `2607225c`, gestartet 04:18:29 UTC, alle 7 Jobs `success`), abgelegt mit `e5a9846f` in `qa/privat/Wiederwert-1.enc`; LIESMICH nennt Lauf, Stand und Ablage (PR 548, laut Schnittstelle eingemischt, `481626ef`). `2607225c` ist der letzte App-Code-Stand. **Inhalt ungeprüft** (verschlüsselt, alle acht Zeilen „offen“). Fall (b) braucht nur den Prüfvermerk von Zugang 2.
- **Bau und Tests (selbst in den Protokollen gelesen):**
  - PR 543: Lauf **48223680126** auf `claude/konto1-ww-0176-lauf` @ `a6e4a977`; `git diff --stat a6e4a977 24f5f608 -- Apps/Wiederwert Packages proxy` = nur `project.yml` (2 Zeilen: UI-Ziel im normalen Schema) → inhaltsgleich. „TEST SUCCEEDED“, `Executed 4 tests, with 0 failures`.
  - PR 546: Lauf **48225539007** auf `claude/konto1-ww-0177-lauf` @ `afe7b3f1`; Unterschied zu `2607225c` wieder nur diese 2 Zeilen in `project.yml` → **inhaltsgleich mit dem letzten Stand**. „TEST SUCCEEDED“; QA-TIPPS: Erststart 7/8, ZweitesTeil 3/4, **Tafel 3/3 über „Weiter (3)“**, UebergabeBoerse 2/2 (Messlatte will 1).
  - Unit-Test-Anzahl steht weiter nicht im Protokoll (nur das Ende des Laufs); grün ja, weil „TEST SUCCEEDED“ für das ganze Schema gilt.
  - Entscheidung der Steuerung (UI-Rundgänge nicht in jeder CI, aber im Nachweis-Lauf jedes Pakets, das App-Abläufe ändert): für WW-0176 und WW-0177 eingehalten.
- **Von den 6 Lücken von 03:47 (5b): 1 geschlossen** (4 `-qaReset`), **4 teilweise** (1 Tafel-Vorauswahl – direkter Fall zu, dafür neuer Fehler; 3 UI-Rundgänge; 5 Tests; 6 Doku), **1 offen** (2 Sicherung iOS 17). Einzelheiten 5a.
- **Neu gefunden (eigene Prüfung der neuen Änderungen):**
  1. **`isAlreadyOn` meldet „schon da“ auch bei einer Börse, bei der das Teil nicht ist.** `Sources/BoerseBoard.swift:87`: `return stage >= .listed && marketplace == id.rawValue`. Aber `stage = .listed` setzt nicht nur „Ist online? Ja“, sondern auch das erste Häkchen „eingestellt“ im Börsen-Assistenten **jeder** Börse (`Sources/Views/BoerseAssistantView.swift:281-289`: `setListed` → `markOnline`, `Sources/Views/StackView.swift:1215-1221`), und `marketplace` ist nie leer: ab Werk die Empfehlung der KI (`Sources/Models.swift:220`: `self.marketplace = analysis.bestMarket`, im Beispiel „vinted“), bei jeder Übergabe die im Ergebnis gewählte Plattform (`Views/ItemResultView.swift:1127`, `Views/StackView.swift:990`), im Verkaufsplan die angetippte Plattform (`Views/SellPlanView.swift:201`). Beispiel: Tafel mit Kleinanzeigen + Vinted, heute nur Kleinanzeigen erledigt und im Assistenten abgehakt → beim nächsten Öffnen steht bei diesem Teil „Vinted: schon eingestellt“ (`board.listed`, `Views/BoerseBoardSheet.swift:83-84`) ohne Kästchen, es ist nicht vorgewählt und fällt aus der Arbeitsliste (`BoerseBoard.queue`, `:69`). Die App sagt damit etwas Falsches und sperrt die Tafel für Vinted bei diesem Teil. Zweiter Weg (abgeleitet, nicht ausgeführt): Ergebnis mit vorgewählter Plattform Vinted → „Inserat weitergeben“ → Zeile „Kleinanzeigen, offen“ → Börse geöffnet, Rückkehr → „Ist online? Ja“ (`ItemResultView.swift:538-552`, `:564`) → Vinted gilt als „da“, Kleinanzeigen nicht (also doppelt: falsches „da“ und weiter Einladung zum Doppel-Inserat bei Kleinanzeigen). Der neue Test deckt genau diesen Fall nicht ab (`Tests/WW0177TafelSchonDaTests.swift:16-34` prüft nur Teile mit leerem `listedBoersen`). Die Doku `APP.md:59` („über ‚Ist online? Ja‘ auf genau dieser Plattform bestätigt“) verspricht mehr, als der Code hält (5b Nr. 1).
  2. **`-qaReset` / `SecItemDelete`: sicher nur in Debug – bestätigt.** `Sources/QAReset.swift:13-14` bricht ab, wenn `isRequested` falsch ist; `isRequested` liefert ohne `DEBUG` fest `false` (`:29-35`). `DEBUG` setzt nur XcodeGens Debug-Konfiguration; `Config/Base.xcconfig` (für Debug **und** Release, `project.yml:9-11`) und die von `testflight.yml:62-70` geschriebene `Secrets.xcconfig` setzen keine `SWIFT_ACTIVE_COMPILATION_CONDITIONS`; TestFlight baut `-configuration Release` (`testflight.yml:88`). Der Lösch-Code liegt im Release-Bau, ist dort aber nicht erreichbar. Gelöscht wird nur der eigene Bereich: keine `.entitlements`, keine Zugriffsgruppe, Kern-Schlüsselbund mit `kSecAttrService` = Bundle-ID (Kern `Access/Keychain.swift:36`), kein `kSecAttrSynchronizable` im Einsatz – also nichts in der iCloud. Abzeichen jetzt nach dem Zurücksetzen geladen (`Sources/WiederwertApp.swift:12-14`). Rest ohne Wirkung: App-Gruppe nicht geleert (Wiederwert hat keine App-Gruppe; im Kopf-Kommentar ehrlich genannt), kein Test für den Schlüsselbund-Teil (nur `Tests/WW0175QAResetTests.swift`, „ohne Argument bleibt alles“). **Keine Lücke mehr.**
  3. **Tafel-Weg: Prüfung der Einrichtung ist weich.** `UITests/HauptwegeUITests.swift:77-78` wartet auf irgendeinen Knopf „Fertig“; dieselbe Beschriftung tragen u. a. `common.done` (Tastatur-Leiste im Ergebnis, `ItemResultView.swift:170-174`), `board.finish`, `crop.done`. Heute gilt es (Tastatur ist im Weg zu), aber ein Rückschritt, bei dem die Einrichtung fehlt und ein anderes „Fertig“ erscheint, fiele nicht auf. Klein, Teil von 5b Nr. 3.
  4. Randnotiz ohne Punktwirkung: `isAlreadyOn` rechnet `listings` bei jedem Aufruf neu (JSON lesen und ableiten, `Sources/BoerseListings.swift:101-108`); die Tafel ruft es je Teil × Börse mehrfach je Zeichnung. Bei Dutzenden Teilen spürbar? Unbelegt; kein Befund, nur beobachten.
- **Sperrpunkte:** A21 im Code erfüllt, Wortlaut nur per Foto (ungeprüft). A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise (Sicherung iOS 17, nichts am Gerät). A1 im Code erfüllt, echte Auswertung fehlt. A4: Bezahlseite in keinem Rundgang, „Rundgang nach Schließen“ fehlt. A20 im Code erfüllt, Zwei-App-Fotovergleich fehlt. **Freigabe: nein.**
- **Wichtig, unverändert:** Alles Neue gilt nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`). Alle Rundgänge starten mit `-newSurface YES`.

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt` (unverändert seit 02:15), LIESMICH `481626ef`. Lauf **48227478504**, Code `2607225c`, abgelegt `e5a9846f` (`qa/privat/Wiederwert-1.enc`). Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung unverändert:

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

Kein Pflichtfoto zeigt WW-0176/0177. Die Bildschirmfotos der Rundgänge (`privat-tafel-*`, neu `privat-tafel-einrichtung`, Anhänge im Testergebnis) sind **nicht** abgelegt und zählen nicht als Belegfotos.

## 1b. Nachprüfung der eingemischten Pakete (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| WW-0176 Tafel mit drei Teilen | Teil 3 wird abgelegt, Tafel „Weiter (3)“ | `UITests/HauptwegeUITests.swift:72-85`: Teil 3 wird weitergegeben (nicht nur geschlossen), Einrichtung mit „Fertig“ übernommen, danach geschlossen; `:94` verlangt „Weiter (3)“. Log beider Läufe: „Tafel 3/3: Mehr → Bei mehreren Börsen einstellen → Weiter (3)“ | **stimmt.** Nebenwirkung: Einrichtung beim dritten Teil jetzt im Simulator belegt. Prüfung über „Fertig“ weich (neuer Befund 3) |
| WW-0177 Tafel ohne schon Online-Teile | `isAlreadyOn` auf der ganzen Tafel | `Sources/BoerseBoard.swift:33`, `:43`, `:56`, `:69` (`prepicked`, `preselected`, `toggledRow`, `queue`), `Views/BoerseBoardSheet.swift:83` (Anzeige), Regel `:80-89`. Tests `Tests/WW0177TafelSchonDaTests.swift` | **teilweise:** Fall „Ist online? Ja“ ohne Assistent-Häkchen ist zu. Aber die dritte Bedingung (`stage >= .listed && marketplace == id.rawValue`) ist zu breit → falsches „schon eingestellt“ (neuer Befund 1) |
| WW-0177 `-qaReset` | auch Schlüsselbund; Abzeichen danach | `Sources/QAReset.swift:23-26` (`SecItemDelete` für drei Klassen), Kopf `:5-9` ehrlich (App-Gruppe, Systemrechte nicht); `Sources/WiederwertApp.swift:8`, `:12-14` | **stimmt, sicher nur in Debug** (neuer Befund 2) |
| WW-0177 Doku | SOLL §11, APP.md | `SOLL.md:3-4` (Kopf auf `0101aa9e`/03:47), `SOLL.md:268-269` (zwei Simulator-Zeilen); `APP.md:58-59` neu (vier Wege, Grenzen, `-qaReset`, Tafel-Regel) | **stimmt weitgehend;** Kopf wieder einen Stand zurück (Code jetzt `2607225c`), `APP.md:59` verspricht für `isAlreadyOn` mehr als der Code hält, SOLL §11 ohne Erststart- und Tafel-Zahl |

## 1d. Was die UI-Rundgänge belegen und was nicht

Gegenüber 03:47 neu belegt (Simulator, Debug-Bau, Lauf 48225539007, inhaltsgleich mit `2607225c`): **Tafel mit drei Teilen** und Vorauswahl aller drei („Weiter (3)“); **Börsen-Einrichtung erscheint beim dritten weitergegebenen Teil** (WW-0163 im Simulator; Prüfung über „Fertig“, siehe Befund 3). Weiter nicht belegt: echte Auswertung (überall Beispiel-Ergebnis, zählt nicht als Gratis-Auswertung), Übergabe **in** die Börse, Bezahlseite, Gerät, VoiceOver, größte Schrift, iOS 17, Zeit gegen einen KI-Chat; Tafel-Schritt „Inserate erstellen“ (run) und der Fall „schon bei einer Börse eingestellt“ (gerade dort liegt Befund 1).

## 1. Teil A, Punkt für Punkt

Schema wie 03:47. Keine Zahl geändert; geänderte Begründungen **fett**.

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert: Erststart im Simulator 7 Tipps ohne Kauf; Beispiel- statt echtes Ergebnis. | `Sources/Recipe.swift:47`, `UITests/HauptwegeUITests.swift:44-52` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | Bezahlseite in keinem Rundgang; Preis in App Store Connect (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:49-50` |
| A6 | 2 | 1 | 2 | Foto 5. | Kern `CoreSettingsView.swift` |
| A7 | 2 | 1 | 2 | (b) nur, wenn Foto 3 die Zeile zeigt. | `Sources/PriceChoice.swift` |
| A8 | 2 | 1 | 1 | Unverändert. | `Sources/Selling.swift` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md` Abschnitt 3 |
| A10 | 2 | 1 | 1 | Testfoto-Lauf am Stand fehlt. | Kern `ScanFlow.swift:532-540`, `:832-838` |
| A11 | 2 | 1 | 2 | Foto 4. | `Sources/FactPick.swift` |
| A12 ⛔ | 2 | 1 | 1 | Unverändert. | `de/en:46`, `Sources/ResultPreselect.swift` |
| A13 | 2 | 1 | 2 | (b) nur mit Foto 3. | `Sources/PriceChoice.swift` |
| A14 | 2 | 1 | 2 | Foto 3. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | **Tafel im Rundgang jetzt mit drei Teilen. Neuer Fehler 5b Nr. 1 (falsches „schon eingestellt“) senkt den Punkt nicht, gleiche Behandlung wie der Gegenfehler von 03:47; wird er nicht vor dem nächsten Freigabe-Rundgang behoben, ist der Punkt im Code auf 1 zu setzen.** | `Sources/BoerseBoard.swift:80-89` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | Datenschutzseite, App-Store-Angaben beim Inhaber. | `de:956`; Kern `CaptureView.swift:268-308` |
| A21 ⛔ | 2 | 1 | 2 | Reihenfolge im Erststart belegt; Wortlaut nur per Foto 1 (ungeprüft). | `core.consent.*`, Lauf 48225539007 |
| A18 | 2 | 1 | 1 | **Einrichtung beim dritten Teil jetzt im Simulator gesehen (`HauptwegeUITests.swift:76-81`).** Gezählt 1: „Ergebnis nutzt die Antworten“ unbelegt, Gerät unbelegt. | `Sources/BoerseSetup.swift:61-70` |
| A19 ⛔ | 1 | 1 | 1 | Sicherung iOS 17 offen (5b Nr. 2); nichts am Gerät. | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich (`git diff 0101aa9e 2607225c -- Apps/Wiederwert/SOLL.md`: nur Kopf und zwei Zeilen in Abschnitt 11). P4/V1 bleiben ohne Übergabe bis in die Börse; F8 Code 2 / gezählt 1 (Sicherung iOS 17); F12 durch Rundgänge nicht berührt (Beispiel wartet absichtlich). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 03:47) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Häkchen-Tafel | Teil über „Ist online? Ja“ wird nicht mehr vorgewählt; Tafel mit 3 Teilen im Rundgang | Zeile „X: schon eingestellt“ kann falsch sein, VoiceOver liest dann die falsche Aussage vor (5b Nr. 1) |
| Börsen-Einrichtung | erscheint beim dritten Teil (Simulator) | Gerät, VoiceOver unbelegt |
| Ablehnungs-/Fehlerseite | unverändert (einmal angesagt) | „zählt nicht“ nicht mitgesprochen (Kern, klein); Gerät unbelegt |
| Stapel / Sicherung | – | iOS 17: neue Teile evtl. erst nach Neustart (5b Nr. 2) |
| Ganze App | Nachweis-Lauf bei jedem App-Paket eingehalten | Rundgänge nicht in jeder CI (Entscheidung der Steuerung), Übergabe endet in der App (5b Nr. 3) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 6 Lücken der Bewertung von 03:47 UTC

| Nr. 03:47 | Lücke | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Vorauswahl übersieht „Ist online? Ja“ | **teilweise** | Direkter Fall zu: `Sources/BoerseBoard.swift:80-89` an allen fünf Stellen (`:33`, `:43`, `:56`, `:69`, `Views/BoerseBoardSheet.swift:83`), Test `Tests/WW0177TafelSchonDaTests.swift:16-26`. Dafür neu: falsches „schon da“ über `stage >= .listed && marketplace == …` (`:87`), wenn `stage` von einer anderen Börse kommt → 5b Nr. 1 |
| 2 | Sicherung einlesen, iOS 17 | **offen** | `git diff 0101aa9e 2607225c -- Sources/Views/BackupView.swift Sources/Views/StackView.swift Sources/Views/RootView.swift` leer; nur Gerätetest-Punkt `APP.md:55` → 5b Nr. 2 |
| 3 | UI-Rundgänge: nicht in der CI, Tafel nur 2 Teile, Übergabe endet in der App, Anhänge nicht abgelegt | **teilweise** | (b) Tafel mit 3 Teilen und „Weiter (3)“: **erledigt** (`HauptwegeUITests.swift:72-94`, Läufe 48223680126 und 48225539007). (a) CI: von der Steuerung bewusst ersetzt durch „Nachweis-Lauf je Paket, das Abläufe ändert“ – für 0176/0177 eingehalten, also nicht mehr als Lücke gezählt; dauerhaft gesichert ist das aber nur durch Disziplin. (c) Übergabe endet weiter in der App (`:113`): **offen**. (d) Anhänge `privat-*` ablegen: **offen** → 5b Nr. 3 |
| 4 | `-qaReset` setzt nicht alles zurück | **geschlossen** | `Sources/QAReset.swift:23-26` (Schlüsselbund), `Sources/WiederwertApp.swift:12-14` (Abzeichen nach dem Zurücksetzen), Kopf `QAReset.swift:5-9` ehrlich; App-Gruppe ohne Bedeutung (keine Entitlements); nur Debug (Abschnitt 0, Befund 2) |
| 5 | Tests teils Wortsuche; Einrichtung beim dritten Teil nur Einzelregel | **teilweise** | Einrichtung beim dritten Teil jetzt im UI-Rundgang (`HauptwegeUITests.swift:76-81`). Die vier Wortsuchen unverändert: `Tests/WW0168BoardThresholdTests.swift:17-23`, `Tests/WW0123AnnounceOnlyNewTests.swift:12-18`, `Tests/WW0165FreigabeBefundeTests.swift:28-30`, `Tests/WW0166LueckenTests.swift:39-42` → 5b Nr. 4 |
| 6 | Doku hinkt | **teilweise** | erledigt: `APP.md:58-59` (vier Wege, Grenzen, `-qaReset`, Tafel-Regel), `SOLL.md:268-269` (zwei Simulator-Messungen), Kopf auf `0101aa9e`/03:47. Rest → 5b Nr. 5 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar, ohne den Kern zu ändern, und alle ohne Mac (Bau und Tests in der CI), ohne Gerät und ohne Inhaber – außer der Bestätigung von Nr. 2 am Gerät. „neu“ = durch die eingemischten Pakete entstanden.

1. **Tafel meldet „schon eingestellt“ bei einer Börse, bei der das Teil nicht ist (neu, WW-0177).** Fundstelle: `Sources/BoerseBoard.swift:87` (`stage >= .listed && marketplace == id.rawValue`); `stage = .listed` auch aus dem Assistenten jeder Börse: `Sources/Views/BoerseAssistantView.swift:281-289` → `Sources/Views/StackView.swift:1215-1221`; `marketplace` nie leer: `Sources/Models.swift:220` (KI-Empfehlung), `Views/ItemResultView.swift:1127`, `Views/StackView.swift:990`, `Views/SellPlanView.swift:201`; „Ist online? Ja“ im Ergebnis ohne Bezug zur tatsächlich genutzten Börse: `Views/ItemResultView.swift:538-552`, `:564`; Anzeige `Views/BoerseBoardSheet.swift:83-84`, Arbeitsliste `BoerseBoard.swift:69`; Doku `APP.md:59`. Warum: falsche Aussage in der App und Tafel für diese Börse gesperrt (Nr. 40 Vertrauen, Masterplan Kaskade „Häkchen-Tafel“, A15); im zweiten Weg zugleich weiter Doppel-Inserat möglich. Vorschlag: „Ist online? Ja“ mit bekannter Plattform als Anzeige festhalten (`recordListed(platform, listed: true)` bzw. `onlinePlatformsRaw`, das `listing(on:)` schon auswertet, `Sources/BoerseListings.swift:59`) und die `marketplace`-Bedingung streichen; nur für Altbestand als Rückfall, wenn **keine** Börse vermerkt ist (`listedBoersen.isEmpty && !listings.contains { $0.status == .listed }`). Im Ergebnis „Ist online?“ nach Rückkehr aus dem Assistenten auf die Börse des Assistenten beziehen. Test: `listedBoersen = [.kleinanzeigen]`, `stage = .listed`, `marketplace = "vinted"` → `isAlreadyOn(.vinted) == false`; `APP.md:59` anpassen. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
2. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 19:16).** Fundstelle: `Sources/Views/BackupView.swift:88-105`, `Sources/Views/RootView.swift:31-36`, `Sources/Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19 ⛔, F8. Vorschlag wie zuvor: Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)`, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; Test für die Regel „wann neu laden“. Prüfbar ohne Gerät, wenn die CI einen iOS-17-Simulator für einen kurzen UI-Weg „Sicherung einlesen → Stapel“ startet. **S–M** – Code ohne Mac/Gerät/Inhaber lösbar (CI); letzte Bestätigung am Gerät.
3. **UI-Rundgänge: Übergabe endet in der App, Anhänge nicht abgelegt, Prüfung der Einrichtung weich, Grenzen selbst gesetzt (Rest von 03:47 Nr. 3).** Fundstelle: `UITests/HauptwegeUITests.swift:113` (Ziel ist die Einstell-Hilfe, nicht die Börse), `:77-78` (beliebiges „Fertig“), `:3-11` (Grenzen = heutiger Stand, Übergabe 2 statt Messlatte 1); keine Ablage der `privat-*`-Anhänge. Warum: Nr. 11 (Technik-Rundgang am selben Stand), Nr. 33 (Übergabe mit einem Tipp), A1 ⛔/A4 ⛔. Vorschlag: (a) Übergabe-Weg bis „Kleinanzeigen öffnen“ verlängern und den Wechsel nach Safari prüfen (`XCUIApplication(bundleIdentifier: "com.apple.mobilesafari").wait(for: .runningForeground, timeout:)`); (b) statt „Fertig“ den Titel der Einrichtungsseite prüfen; (c) einen Weg „Tafel mit einem bei Kleinanzeigen abgehakten Teil“ (deckt 5b Nr. 1 ab); (d) Anhänge verschlüsselt neben den Belegfotos ablegen. **M** – ohne Mac/Gerät/Inhaber lösbar (CI).
4. **Tests weiter teils Wortsuche (Rest von 03:47 Nr. 5).** Fundstelle: `Tests/WW0168BoardThresholdTests.swift:17-23`, `Tests/WW0123AnnounceOnlyNewTests.swift:12-18`, `Tests/WW0165FreigabeBefundeTests.swift:28-30`, `Tests/WW0166LueckenTests.swift:39-42`. Warum: Nr. 10, Nr. 21; eine Wortsuche bestätigt nur, dass Text im Quelltext steht. Vorschlag: durch Verhaltensprüfungen ersetzen (WW0168: `StackDigest.boardEligibleCount` + `menuShown` mit echten Teilen reicht, der Quelltext-Test kann weg). **M** – ohne Mac/Gerät/Inhaber lösbar (CI).
5. **Doku einen Schritt zurück (Rest von 03:47 Nr. 6).** Fundstelle: `SOLL.md:3-4` (Code `0101aa9e`, letzter Stand `2607225c`; Verweis auf 03:47); `SOLL.md:259-269` (Abschnitt 11 ohne Erststart 7/8 und Tafel 3/3); `APP.md:59` (verspricht für „Ist online? Ja“ mehr, als `isAlreadyOn` hält, siehe Nr. 1). Warum: Nr. 5 (Fassung und Code-Stand), Nr. 33. Vorschlag: Kopf auf `2607225c` und diese Bewertung; Abschnitt 11 um zwei Zeilen; `APP.md:59` mit der Behebung von Nr. 1 neu fassen. **S** – ohne Mac/Gerät/Inhaber lösbar.

Insgesamt: **5 offene Lücken ohne Niels-Bezug** (vorher 6), davon neu: Nr. 1 (ganz) und Teile von Nr. 3 (weiche „Fertig“-Prüfung). Alle in `Apps/Wiederwert` behebbar.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48227478504 (Code `2607225c`, Ablage `e5a9846f`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein; besonders Foto 1, 2b, 3 und 8. Damit Fall (b) (66,1). Jedes Einmischen in `Apps/Wiederwert` (auch die Behebung von 5b Nr. 1) macht die Fotos wieder älter als den Code.
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben; A17-Wortlaute; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Sicherung einlesen unter iOS 17; Einrichtung beim dritten Teil mit VoiceOver; Häkchen-Tafel mit einem schon bei einer Börse eingestellten Teil (nach Behebung von 5b Nr. 1); „App fehlt“ mit Rückkehr aus Safari; Kamera bei größter Schrift; die vier Rundgänge mit echter Auswertung und Übergabe bis in die Börse.
- **Lauf/Geld:** Rundgang mit echtem Vermittler (A1, Zeit gegen KI-Chat Nr. 33), Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `2607225c` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft; P4/P11 Gerätetest offen) |
| kein offener Sperrpunkt | **nein:** A19 teilweise; A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Unit- und UI-Tests grün an einem mit `2607225c` inhaltsgleichen Stand (Lauf 48225539007), vier Wege im Simulator mit Beispiel-Ergebnis; kein Rundgang am Gerät, keiner mit echter Auswertung, keiner bis in die Börse |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen; Zeit gegen KI-Chat nicht gemessen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich unverändert: Die erste einzureichende Fassung nach Masterplan Nr. 1 („Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster) ist am Code-Stand nicht gebaut; der Store-Entwurf setzt `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `2607225c` gelesen (eigener Worktree, `git show`); kein Bau, kein Simulator, kein Gerät. Läufe 48223680126, 48225539007 und 48227478504 über die GitHub-Schnittstelle samt Protokoll nachgesehen (Protokolle enthalten nur das Ende der Testausgabe); Inhaltsgleichheit der Nachweis-Stände per `git diff --stat` geprüft. Fotos und Rundgang-Anhänge sind verschlüsselt bzw. nicht abgelegt; was sie zeigen, ist aus Schaltern und Test-Code abgeleitet. Aus dem Quelltext abgeleitet und nicht ausgeführt: 5b Nr. 1 (beide Wege; der erste folgt direkt aus `BoerseAssistantView.swift:281-289` und `Models.swift:220`, der zweite setzt voraus, dass die App beim Öffnen der Börse aus dem Assistenten in den Hintergrund geht und danach „Ist online?“ fragt) und Befund 2 (dass `DEBUG` nur in der Debug-Konfiguration gesetzt ist, folgt aus den XcodeGen-Voreinstellungen, `Base.xcconfig` und `testflight.yml`). Die Doku unter `docs/wiederwert/` habe ich nicht erneut gegen den Code geprüft.
