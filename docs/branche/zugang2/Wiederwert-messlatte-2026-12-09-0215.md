# Wiederwert gegen die Messlatte – Neubewertung 9.12.2026 (02:15 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, Datei zuletzt geändert in `28be1a90`, seit 01:11 unverändert; Freigaberegel Nr. 11 aus Fassung 3.1 gilt weiter), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, `docs/SCHLEIFE.md` und `Apps/Wiederwert/SOLL.md` am Code-Stand. Geprüft wurde der Code-Stand **`c33cfcf1`** (PR 536, WW-0172) samt PR 535 (`64973125`, WW-0173) und Kern-PR 532 (`75075d90`), Ordner `Apps/Wiederwert` und `Packages/PhotoCore`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 01:11 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0111.md`, Stand `6d940d64`, mit Nachtrag).

Seitdem auf `e4wcma` eingemischt: `75075d90` (Kern-PR 532: Qualitätsseite sagt VoiceOver an, `onPhotoIssue`), `64973125` (PR 535: WW-0173), `c33cfcf1` (PR 536: WW-0172, UI-Test-Ziel), `0b95e8c1` (Foto-Ablage), `66ad783c` (PR 538, LIESMICH, nur Doku). `git diff --stat 6a79c78a c33cfcf1 -- Apps/Wiederwert Packages proxy`: 14 Dateien, davon 2 im Kern, keine im Vermittler. Ich habe nur gelesen (`git show`, eigener Worktree am Stand `c33cfcf1`, danach entfernt), nichts gebaut, nichts am Gerät gesehen. Läufe über die GitHub-Schnittstelle und ihre Protokolle (`gh run view --log`) nachgesehen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `c33cfcf1`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48207402311 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** WW-0173 schließt im Code vier der sieben Lücken von 01:11 ganz oder fast ganz, Kern-PR 532 den Kern-Teil von Nr. 4. Die betroffenen Punkte stehen aber schon auf 2 (A18) oder bleiben aus anderen Gründen auf 1 (A19: Sicherung iOS 17 offen, neue doppelte Ansage, nichts am Gerät; A17: Datenschutzseite beim Inhaber). Der UI-Rundgang (WW-0172) ist ein echter neuer Beleg, hebt aber keinen Punkt voll (Begründung 1d). `SOLL.md` Abschnitte 5–7 unverändert (Diff nur Kopf `:3-4` und Kaskade-Zeile `:46`). Kein Punkt sinkt.
- **Belegfotos: gültig nach Zeit-Regel.** Fotolauf **48207402311** lief auf `c33cfcf1` (Workflow „Bildschirmfotos“, Zweig `e4wcma`, gestartet 01:44:42 UTC, alle 7 Jobs `success`), abgelegt mit `0b95e8c1` in `qa/privat/Wiederwert-1.enc`; LIESMICH nennt Lauf, Stand und Ablage (PR 538, `66ad783c`). `c33cfcf1` ist der letzte App-Code-Stand. **Inhalt ungeprüft** (verschlüsselt, alle acht Zeilen „offen“). Fall (b) braucht nur den Prüfvermerk von Zugang 2.
- **Bau und Tests (selbst in den Protokollen gelesen):**
  - PR 535: Lauf **48205165052** auf `claude/konto1-ww-0173-lauf` @ `5890f631`; `git diff --stat 5890f631 64973125 -- Apps/Wiederwert Packages` leer = inhaltsgleich. Job „App bauen (Wiederwert)“ grün, Protokoll: „Executed 858 tests, with 1 test skipped and 0 failures“, „TEST SUCCEEDED“. Job „Kern-Tests“ in diesem Lauf `skipped`.
  - Kern-PR 532: Lauf **48204376386** auf `claude/konto1-kern-qualitaet-vo-lauf` @ `04889a1c`, `Packages` inhaltsgleich mit `75075d90`; Job „Kern-Tests“ grün, „Executed 93 tests, with 0 failures“, „TEST SUCCEEDED“. Damit ist `PhotoProblemAnnouncementTests` gelaufen.
  - PR 536: Lauf **48205473612** auf `claude/konto1-ww-0172-lauf` @ `1a093622`. **Nicht inhaltsgleich** mit `c33cfcf1`: Dem Lauf-Stand fehlt ganz WW-0173 (11 Dateien Unterschied: `BoerseSetup.swift`, `FailureAnnounce.swift`, `SpokenHelp.swift`, `Quiet.swift`, Texte, Tests), und sein `project.yml` hängt das UI-Ziel zusätzlich in das normale Schema `Wiederwert` (Wegwerf-Commit „[nur Nachweis]“). Protokoll: „QA-TIPPS 4: Teil fotografieren → Einverstanden, weiter zur Kamera → Foto aufnehmen → Inserat weitergeben“, „Executed 1 test, with 0 failures“, „Test Suite 'All tests' passed“, „TEST SUCCEEDED“. Die Unit-Test-Zahl dieses Laufs steht nicht im Log (nur 80 Zeilen).
  - Der gemeinsame Stand `c33cfcf1` (WW-0173 **und** UI-Ziel) wurde in keinem Lauf getestet; gebaut wurde die App an genau diesem Stand im Fotolauf 48207402311 („App für Fotos bauen“ grün, ohne Tests, ohne UI-Ziel). Weil WW-0173 den ersten Weitergeben-Tipp nicht ändert (`needsSetup` ist beim ersten Teil in beiden Fassungen falsch), halte ich das Rundgang-Ergebnis für übertragbar; „am selben Stand“ im Sinne von Nr. 11 ist es nicht.
- **Von den 7 Lücken von 01:11 (5b): 3 geschlossen** (1 Einrichtung beim zweiten Teil, 2 „App fehlt“-Ansage, 4 Fehler-Ansage und Qualitätsseite), **3 teilweise** (5 Tests, 6 Kleinreste, 7 Doku), **1 offen** (3 Sicherung iOS 17). Einzelheiten 5a.
- **Neu gefunden (eigene Prüfung der neuen Änderungen):**
  1. **Doppelte VoiceOver-Ansage auf der Ablehnungsseite.** Kern-PR 532 hängt die neue Ansage an `PhotoProblemView` – diese Ansicht zeigt nicht nur die Qualitätsseite, sondern auch die **Ablehnungsseite** (Kern `ScanFlow.swift:410-416` und `:441-448`). Der Kern sagt dort nach 0,4 s Titel und Tipp an (`:832-838`, `.screenChanged` mit Text), die App sagt über `onFailure` nach 0,8 s **denselben** Titel und Tipp noch einmal an (`Sources/FailureAnnounce.swift:15-17`, `Sources/Views/RootView.swift:228-230`). Der Kommentar in `RootView.swift:228` („Fehler- und Ablehnungsseite des Kerns sagen nichts an“) und `FailureAnnounce.swift:5` sind seit 532 falsch. Das Zusammenspiel Kern + App ist in keinem Test geprüft (5b Nr. 1).
  2. **UI-Rundgang deckt weniger ab, als der Titel sagt:** startet mit `-shotStage 2` hinter Fragebogen und Bezahlseite, wertet mit dem Beispiel-Ergebnis aus (`DemoItem.json`, kein Vermittler), läuft im Debug-Bau (`-qaShutter` nur Debug) und ist absichtlich **nicht** Teil der CI-Prüfung (eigenes Schema, `project.yml:66-68`, Kopf der Testdatei `UITests/FotoBisInseratUITests.swift:5`). „Inserat“ heißt dort: die Einstell-Hilfe der Börsen in der App erscheint – nicht die Übergabe an eine Börse (5b Nr. 4).
  3. **Doku hinkt wieder:** `SOLL.md:3` nennt `6d940d64` (Code ist `c33cfcf1`); `SOLL.md` Abschnitt 11 (Tipper, `:259-279`) kennt die jetzt erstmals gemessene Zahl (4 Tipps im Simulator) nicht; `APP.md` hat weder Zeilen zu WW-0168/0170/0173 noch einen Hinweis, wie der UI-Rundgang gestartet wird (5b Nr. 6).
- **Sperrpunkte:** A21 im Code erfüllt, Reihenfolge im Rundgang belegt, Wortlaut nur per Foto (ungeprüft). A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise. A1 im Code erfüllt, Rundgang ohne Fragebogen/Bezahlseite. A20 im Code erfüllt, Zwei-App-Fotovergleich fehlt. **Freigabe: nein.**
- **Wichtig, unverändert:** Alles Neue der App gilt nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`). Die Kern-Ansage der Qualitäts- und Ablehnungsseite (PR 532) gilt dagegen immer, auch in der alten Oberfläche.

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt` (Block „Belegfotos der Messlatte“, unverändert), LIESMICH `66ad783c`. Lauf **48207402311**, Code `c33cfcf1`, abgelegt `0b95e8c1` (`qa/privat/Wiederwert-1.enc`). Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung unverändert gegenüber 01:11:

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

Kein Pflichtfoto zeigt WW-0173 (Ansagen, Zähler, Satzzeichen sind nicht fotografierbar; der geänderte eBay-Satz steht auf der Zustimmungsseite und ist mittelbar in Foto 1 sichtbar, falls der Hinweis im Bild ist). Die Bildschirmfotos des UI-Rundgangs (`privat-ablauf-*`, als Anhang im Testergebnis) sind **nicht** abgelegt und nicht geprüft; sie zählen nicht als Belegfotos.

## 1b. Nachprüfung der eingemischten Pakete (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| WW-0173 Nr. 1 Einrichtung | nicht beim zweiten Teil, via `needsSetup(item:)` | `Sources/BoerseSetup.swift:61-70`: zuerst Oberfläche und „nicht erledigt“, dann `if let item, counted(item) → false`, sonst `handovers >= 2`; `counted` liest dieselbe Liste wie `noteHandover` (`:48-55`, `handedItemsKey`). Aufrufe: `Views/ItemResultView.swift:1070` mit `savedItem?.id`, `Views/StackView.swift:933` mit `item.id`. Abläufe nachgerechnet: Teil 2, erster Tipp: `savedItem` nil → Summe 1 → nein → ablegen, zählen (2), Scrollen zur Börsen-Karte; zweiter Tipp: Teil 2 gezählt → nein. Teil 3, erster Tipp: `nil`, Summe 2 → Einrichtung. Im Hintergrund abgelegtes, nie weitergegebenes Teil (`:542-547`): nicht gezählt → zählt korrekt als neues Teil. Test `Tests/WW0173LueckenTests.swift:25-37` deckt genau diese Fälle mit Ein-/Ausgabe | **stimmt (geschlossen im Code).** Am Gerät unbelegt; der UI-Rundgang prüft nur das erste Teil |
| WW-0173 Nr. 2 Rückkehr-Ansage | `ReturnSpeech.sayIfStillHere` | `Sources/Views/Quiet.swift:101-107`: `hold`, dann `sayIfStillHere`; `Sources/Views/SpokenHelp.swift:94-115`: nach 1,5 s, wenn die App `.active` ist, `take` und sprechen, sonst liegen lassen für `RootView.swift:184-187`. Fälle: Karte erscheint, solange Safari vorn ist → nach 1,5 s nicht aktiv → bleibt liegen → bei Rückkehr gesprochen. Karte erscheint erst nach der Rückkehr (`take` dort fand nichts) → nach 1,5 s selbst gesprochen. Rückkehr binnen 1,5 s → `RootView` spricht, die verzögerte Prüfung findet nichts mehr (`take` leert). Doppelt kann es nicht kommen, weil beide Wege `take` nutzen. Die Karten liegen in nicht-faulen `ScrollView`/`VStack` (`StackView.swift:610`, `ItemResultView.swift:310`), `onAppear` feuert also nicht bei jedem Scrollen. Test `testAnsageNichtVerloren` prüft die reine Regel `speakNow` | **stimmt (geschlossen im Code).** Rest klein: `maxAge` weiter 15 min (`SpokenHelp.swift:86`), die 1,5 s sind geschätzt, Gerät unbelegt |
| WW-0173 Nr. 4 Fehlerseite wörtlich | gesprochen = sichtbar | `Sources/FailureAnnounce.swift:13-14`: Titel `failure.title`, `error.errorDescription`, `failure.notCounted`; sichtbar im Kern `ScanFlow.swift:758-765`: genau `L("failure.title")`, `error.errorDescription ?? ""`, `L("failure.notCounted")`. `CoreText.current` ist dieselbe Quelle wie `L` (`Packages/…/Config/L10n.swift:10`, `:19`). Ohne Zustimmung still (`:13`). Tests `WW0170LueckenTests.swift:27-33` (angepasst) und `WW0173LueckenTests.swift:48-53` | **stimmt (geschlossen).** |
| Kern-PR 532 Qualitätsseite | sagt VoiceOver an, `onPhotoIssue` | `ScanFlow.swift:832-838`: bei laufendem VoiceOver nach 0,4 s `.screenChanged` mit Titel und Tipp; `announcement` (`:842-848`) mit Satzzeichen-Regel; `onPhotoIssue` (`:76-78`, `:540`) wird gerufen, Wiederwert nutzt es nicht (`grep` ohne Treffer in `Apps/Wiederwert`). Kern-Tests grün (48204376386) | **stimmt für die Qualitätsseite.** **Neuer Fehler:** dieselbe `PhotoProblemView` ist die Ablehnungsseite (`:441-448`); dort spricht jetzt der Kern **und** die App (`FailureAnnounce.swift:15-17`) → doppelt (5b Nr. 1). Die sichtbare Zeile „zählt nicht“ (`:820`) spricht der Kern nicht mit – anders als die App auf der Fehlerseite; klein |
| WW-0173 Nr. 6 Satzzeichen | `?`/`!` bleiben | `Sources/Views/SpokenHelp.swift:38-47`: Teile mit `?`/`!` am Ende bleiben, sonst `.:;` und Leerraum abschneiden und „. “ anhängen. Test `testSatzzeichenBleiben` | **stimmt.** Randfall ohne Wirkung auf heutige Texte: ein Teil, das mit `?“` oder `…` endet, bekommt noch „. “ dahinter |
| WW-0173 Nr. 6 eBay-Hinweis | nennt beide Knöpfe | `Resources/de.lproj/Localizable.strings:956`: „Verkäufe ansehen“ (bei „Angebot prüfen“: „Verkaufte Artikel ansehen“); EN `:956` unverändert, dort heißen beide Knöpfe „See sold items“ (`en:658`, `en:853`) – also richtig. Test `testEbayHinweisNenntBeideKnoepfe` liest die echten Texte | **stimmt (geschlossen).** |
| WW-0173 SOLL-Kopf | Kopf und Kaskade-Zeile | `SOLL.md:3-4` auf `6d940d64` und 01:11; `SOLL.md:46` nennt „ohne schon gezählte Teile“ und WW-0173 | **stimmt für 01:11,** ist mit `c33cfcf1` aber wieder einen Schritt alt (5b Nr. 6) |
| WW-0172 UI-Rundgang | Foto bis Inserat im Simulator, Tipps gezählt, eigenes Ziel | `UITests/FotoBisInseratUITests.swift`: Start mit `-newSurface YES -shotStage 2 -qaShutter YES`, Deutsch; tippt nach fester Vorrang-Liste (`:13-26`), zählt Tipps, Ziel „Vorschau deines Inserats“ oder „Bei den Börsen einstellen“ (`:30`), höchstens 8 Tipps (`:32`). `-shotStage 2` setzt den Kern-Startzustand hinter Fragebogen und Bezahlseite (`Packages/…/Shell/CoreServices.swift:27-30`). Ohne Vermittler-Adresse nimmt der Kern das Beispiel-Ergebnis (`Packages/…/AI/AnalysisClient.swift:48`), die Gratis-Sperre gilt trotzdem (`ScanFlow.swift:346`). Das Ziel „Bei den Börsen einstellen“ kann erst nach dem Tipp erscheinen, weil die Börsen-Karte ein abgelegtes Teil braucht (`ItemResultView.swift:317-318`) – die Ziel-Erkennung ist also nicht vorab erfüllt. `project.yml:66-80`, `:90-97`: eigenes Ziel und Schema, normales Schema unverändert | **stimmt, mit Grenzen** (siehe 1d und 5b Nr. 4) |

## 1c. Befunde der Freigabe-Prüfung (19:56) am Stand `c33cfcf1`

Nur geänderte Zeilen gegenüber 01:11; alle anderen unverändert (2, 4, 6, 8, 9, 10, 11 geschlossen; 1, 5 teilweise; 7, 12 offen).

| Nr. | Befund | Stand 01:11 → jetzt | Fundstelle |
| --- | --- | --- | --- |
| 3 | Fehlerseite/Ablehnung für VoiceOver stumm | teilweise (weitgehend) → **geschlossen im Code, mit neuem Mangel**: Fehlerseite wörtlich, Qualitätsseite angesagt (Kern); Ablehnungsseite jetzt doppelt | `Sources/FailureAnnounce.swift`; Kern `ScanFlow.swift:832-838` |

## 1d. Was der UI-Rundgang belegt und was nicht

| Belegt (Simulator, Debug-Bau, Lauf 48205473612, Stand ≈ `c33cfcf1` ohne WW-0173) | Nicht belegt |
| --- | --- |
| Der Hauptweg der neuen Oberfläche läuft ohne Absturz und ohne Sackgasse vom Stapel bis zur Einstell-Hilfe der Börsen: **4 Tipps** beim ersten Teil, davon einer die Zustimmung | Echte Auswertung: Ergebnis ist das feste Beispiel (`DemoItem.json`), weder Vermittler noch KI noch Wartezeit sind dabei |
| Zustimmung erscheint **vor** dem ersten Foto und vor der ersten Auswertung (Reihenfolge der Tipps im Log) – genau das Prüfmerkmal von A21 | Wortlaut der Zustimmung mit Namen des Dienstes (prüft nur den Knopfanfang „Einverstanden“; Bildschirmfotos nicht abgelegt) |
| Vom Foto zum Ergebnis ohne Kauf, mit der echten Gratis-Sperre (`core.gate.canScan`) | Erster Start mit Fragebogen und Bezahlseite: übersprungen (`-shotStage 2`); ob die Bezahlseite schließbar ist und danach nichts mehr verlangt (A1, A4 „Rundgang nach Schließen“), ist nicht abgedeckt |
| Kein „Preis ergänzen“-Zwangsschritt und keine Einrichtung beim ersten Teil (sonst mehr Tipps) | Tipper „beim zweiten und jedem weiteren Mal“ (Nr. 33) und die Einrichtung beim dritten Teil (WW-0173): nur ein Teil |
| | Übergabe an eine Börse (Kopieren, Öffnen, Teilen-Menü), also P4, V1, F4, W-12 |
| | Gerät, VoiceOver, größte Schrift, dunkle Darstellung (A19) |
| | Dauerhafte Wirkung: Der Rundgang ist nicht in der CI-Prüfung und schützt nicht vor Rückschritten |

Punktwirkung: keine volle Hebung. A21 und A1 bleiben gezählt 1, weil ihr Beleg je zwei Teile hat und der Rundgang nur einen trägt (A21: Reihenfolge ja, Wortlaut nein; A1: ohne Kauf ja, mit Bezahlseite und echtem Ergebnis nein). Für die Freigabe (Nr. 11, „Technik-Rundgang“) ist er ein Teilbeleg im Simulator, nicht am Gerät.

## 1. Teil A, Punkt für Punkt

Schema wie 01:11. Geändert gegenüber 01:11: **fett** (nur Begründungen, keine Zahl).

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | **UI-Rundgang zeigt Foto → Ergebnis ohne Kauf mit echter Gratis-Sperre; aber Fragebogen und Bezahlseite übersprungen und Beispiel- statt echtes Ergebnis (1d).** | `Sources/Recipe.swift:47`, `UITests/FotoBisInseratUITests.swift:40-43` (Startargumente `:41`) |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | Preis in App Store Connect (Inhaber); „Rundgang nach Schließen“ fehlt weiter. | `Sources/Recipe.swift:51-55` |
| A5 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:49-50` |
| A6 | 2 | 1 | 2 | Foto 5. | Kern `CoreSettingsView.swift` |
| A7 | 2 | 1 | 2 | Unverändert; (b) nur, wenn Foto 3 die Zeile zeigt. | `Sources/PriceChoice.swift` |
| A8 | 2 | 1 | 1 | Unverändert. | `Sources/Selling.swift` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md` Abschnitt 3 |
| A10 | 2 | 1 | 1 | **Qualitätsseite jetzt auch für VoiceOver (Kern-PR 532).** Gezählt bleibt 1: Testfoto-Lauf am Stand fehlt. | Kern `ScanFlow.swift:532-540`, `:832-838` |
| A11 | 2 | 1 | 2 | Foto 4. | `Sources/FactPick.swift` |
| A12 ⛔ | 2 | 1 | 1 | Unverändert. | `de/en:46`, `Sources/ResultPreselect.swift` |
| A13 | 2 | 1 | 2 | Unverändert; (b) nur mit Foto 3. | `Sources/PriceChoice.swift` |
| A14 | 2 | 1 | 2 | Foto 3. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | Unverändert. | `Views/StackView.swift` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | **Zustimmungshinweis nennt jetzt beide eBay-Knopfnamen (WW-0173).** Bleibt teilweise: Datenschutzseite und App-Store-Angaben (Inhaber); Kamera-Darstellung nur über Foto 2b (ungeprüft). | `de:956`; Kern `CaptureView.swift:268-308` |
| A21 ⛔ | 2 | 1 | 2 | **Reihenfolge „Zustimmung vor der ersten Auswertung“ im UI-Rundgang belegt (Simulator); Wortlaut mit Dienstnamen nur per Foto 1 (ungeprüft), darum (a) weiter 1.** | `core.consent.*`, Lauf 48205473612 |
| A18 | 2 | 1 | 1 | **Einrichtung nicht mehr beim zweiten Teil (WW-0173, `needsSetup(item:)`).** Gezählt 1: am Gerät unbelegt, Rundgang deckt nur das erste Teil. | `Sources/BoerseSetup.swift:61-70` |
| A19 ⛔ | 1 | 1 | 1 | **Fehlerseite wörtlich, Qualitätsseite angesagt (Kern), Rückkehr-Ansage gesichert, `?`/`!` bleiben; Hauptweg im Simulator ohne Absturz (UI-Rundgang).** Offen: Sicherung iOS 17 (5b Nr. 2), **doppelte Ansage auf der Ablehnungsseite (5b Nr. 1, neu)**; nichts davon am Gerät belegt (Stufe 1 ohne Befund „hoch“ nicht geprüft). | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich: `git diff 6d940d64 c33cfcf1 -- Apps/Wiederwert/SOLL.md` betrifft nur Kopf (`:3-4`) und Abschnitt 0 (Kaskade-Zeile `:46`). P4 (Übergabe je Plattform, „Rundgang; Gerätetest W-12“) hebt der UI-Rundgang nicht, weil er vor der Übergabe an die Börse endet. F8 bleibt Code 2 / gezählt 1 (Sicherung iOS 17, 5b Nr. 2). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 01:11) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Fehlerseite (Kern) | gesprochen wird genau, was sichtbar ist: Titel, Grund, „zählt nicht“ | – |
| Ablehnungsseite (Kern) | – | **doppelt angesagt**: Kern (0,4 s, `.screenChanged`) und App (0,8 s, Ansage), gleicher Text (5b Nr. 1) |
| Foto-Qualitätsseite (Kern) | angesagt (Titel und Tipp), für alle Apps | „zählt nicht“ wird nicht mitgesprochen (klein) |
| Ergebnis / Übergabe / Stapel-Zeile | „App fehlt“ geht nicht mehr verloren, wenn die Karte erst nach der Rückkehr erscheint | Wartezeit 1,5 s geschätzt, Verfall 15 min; Gerät unbelegt |
| Börsen-Assistent, Hinweise | Frage- und Ausrufezeichen bleiben | – |
| Stapel / Sicherung | – | nach dem Einlesen unter iOS 17 evtl. keine neuen Teile ohne Neustart (5b Nr. 2) |
| Ganze App | fünf neue Verhaltenstests (WW-0173); UI-Rundgang Hauptweg | Wortsuche-Tests geblieben; Rundgang nicht in der CI (5b Nr. 3, Nr. 4) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 7 Lücken der Bewertung von 01:11 UTC

| Nr. 01:11 | Lücke | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Einrichtung kann beim zweiten Teil kommen | **geschlossen (im Code)** | `Sources/BoerseSetup.swift:61-70` (`needsSetup(item:)`, `counted`), Aufrufe `Views/ItemResultView.swift:1070`, `Views/StackView.swift:933`; Test `Tests/WW0173LueckenTests.swift:25-37` (Teil 1, Teil 2 zweimal, Teil 1 erneut, Teil 3, frisches Teil, alte Oberfläche); `SOLL.md:46` nachgeführt. Gerät unbelegt |
| 2 | „App fehlt“-Ansage hängt am Erscheinen der Karte | **geschlossen (im Code), kleiner Rest** | `Sources/Views/Quiet.swift:101-107`, `Sources/Views/SpokenHelp.swift:94-115`; beide Reihenfolgen (Karte vor/nach Rückkehr) abgedeckt, doppeltes Sprechen durch gemeinsames `take` ausgeschlossen; Test `testAnsageNichtVerloren`. Rest: anderer Weg als vorgeschlagen (Halten im Ablauf), `maxAge` 15 min unverändert (`SpokenHelp.swift:86`) |
| 3 | Sicherung einlesen, iOS 17 | **offen** | keine Änderung an `Views/BackupView.swift`, `Views/StackView.swift:15`, `Views/RootView.swift`; nur Gerätetest-Punkt `APP.md:55` → 5b Nr. 2 |
| 4 | Fehler-Satz ≠ sichtbar; Qualitätsseite stumm | **geschlossen**, aber neuer Fehler | App: `Sources/FailureAnnounce.swift:13-14` gleich Kern `ScanFlow.swift:758-765`; Kern: `ScanFlow.swift:832-838` (PR 532, Kern-Tests grün in 48204376386). Neu: doppelte Ansage auf der Ablehnungsseite → 5b Nr. 1 |
| 5 | Tests teils Wortsuche; Ablauf ungetestet | **teilweise** | neu mit Ein-/Ausgabe: `WW0173LueckenTests.swift` (5 Tests); UI-Rundgang deckt Ablegen → Zählen → Weiter beim ersten Teil. Geblieben als Wortsuche: `Tests/WW0168BoardThresholdTests.swift:17-23`, `Tests/WW0123AnnounceOnlyNewTests.swift:12-18`, `Tests/WW0165FreigabeBefundeTests.swift:28-30`, `Tests/WW0166LueckenTests.swift:39-42`. Ablauf über drei Teile ungetestet; Rundgang nicht in der CI → 5b Nr. 3, Nr. 4 |
| 6 | Kleinreste Texte und Schwelle | **teilweise** | geschlossen: `consent.note.ebay` (`de:956`), `?`/`!` (`SpokenHelp.swift:38-47`). Offen: Menü der Häkchen-Tafel zählt nicht verkaufte statt tafelfähige Teile (`Views/StackView.swift:217-220` gegen `Sources/BoerseBoard.swift:25-27`) → 5b Nr. 5 |
| 7 | Doku hinkt | **teilweise** | `SOLL.md:3-4`, `:46` nachgeführt. Offen: `APP.md` Tabelle (`:36-46`) ohne WW-0168/0170/0173; Kopf schon wieder alt; Abschnitt 11 ohne Messung → 5b Nr. 6 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar. „neu“ = durch die eingemischten Pakete entstanden oder erst jetzt gefunden.

1. **Ablehnungsseite wird doppelt angesagt (neu, Kern-PR 532 trifft WW-0170).** Fundstelle: Kern `Packages/PhotoCore/Sources/PhotoCore/Capture/ScanFlow.swift:441-448` (Ablehnung nutzt `PhotoProblemView`) und `:832-838` (Ansage nach 0,4 s); App `Sources/FailureAnnounce.swift:15-17` und `Sources/Views/RootView.swift:228-230` (Ansage nach 0,8 s, gleicher Text); veraltete Kommentare `FailureAnnounce.swift:5`, `RootView.swift:228`; Test `Tests/WW0170LueckenTests.swift:35-40` verlangt die App-Ansage weiter. Warum: A19 ⛔, Nr. 40 (einmal, nicht doppelt; die zweite Ansage unterbricht die erste). Vorschlag: In der App für `.rejected` `nil` liefern (der Kern spricht jetzt), Kommentare berichtigen, Test umdrehen („Ablehnung: App schweigt, Kern-Text = Titel + Tipp“). Kern unverändert lassen (gilt für alle Apps). **S**
2. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 19:16).** Fundstelle: `Sources/Views/BackupView.swift:88-105`, `Sources/Views/RootView.swift:31-36`, `Sources/Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19 ⛔, F8. Vorschlag wie 01:11: Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)`, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; Test für die Regel „wann neu laden“. **S–M**
3. **Tests weiter teils Wortsuche; Ablauf über mehrere Teile ungetestet (Rest von 01:11 Nr. 5).** Fundstelle: `Tests/WW0168BoardThresholdTests.swift:17-23`, `Tests/WW0123AnnounceOnlyNewTests.swift:12-18`, `Tests/WW0165FreigabeBefundeTests.swift:28-30`, `Tests/WW0166LueckenTests.swift:39-42`; Reihenfolge `needsSetup` → `saveOnly` → `noteHandover` (`Views/ItemResultView.swift:1070-1082`) nur als Einzelregel geprüft. Warum: Nr. 10, Nr. 21. Vorschlag: die vier Wortsuchen durch Verhaltensprüfungen ersetzen (z. B. Menü-Regel mit Teilen statt Quelltext); den UI-Rundgang um ein zweites und drittes Teil verlängern (Erwartung: 3 Tipps beim zweiten Teil, Einrichtung genau beim dritten). **M**
4. **UI-Rundgang: nicht in der CI, ohne ersten Start, ohne Übergabe (neu, WW-0172).** Fundstelle: `project.yml:66-80`, `:90-97` (eigenes Schema), `UITests/FotoBisInseratUITests.swift:5` („läuft nicht … in der CI-Prüfung“), `:41` (`-shotStage 2`), `:30` (Ziel = Einstell-Hilfe, nicht Börse); Bildschirmfotos `privat-ablauf-*` nur im Testergebnis, nicht abgelegt. Warum: Nr. 11 (Technik-Rundgang am selben Stand), A1 ⛔/A4 ⛔ („Rundgang nach Schließen“), A21 ⛔, Nr. 33 (zweites Mal). Vorschlag: (a) den Rundgang als eigenen Job bei jeder Wiederwert-Änderung laufen lassen, Zeile „QA-TIPPS“ als Ergebnis behalten; (b) zweiten Testfall ab `-shotStage 0`: Fragebogen, Bezahlseite schließen, dann Foto bis Ergebnis – belegt A1 und den Schließen-Teil von A4 im Simulator; (c) die Anhänge verschlüsselt neben den Belegfotos ablegen, damit Zugang 2 sie prüfen kann (dann „im Rundgang gesehen“). **M**
5. **Menü der Häkchen-Tafel zählt nicht verkaufte statt tafelfähige Teile (Rest von 01:11 Nr. 6).** Fundstelle: `Sources/Views/StackView.swift:217-220` gegen `Sources/BoerseBoard.swift:25-27`. Warum: Kaskade „Häkchen-Tafel ab 2“ (`SOLL.md:46`); mit zwei Entwürfen ohne brauchbare Auswertung erscheint der Menüpunkt, die Tafel ist leer oder hat ein Teil. Vorschlag: billige Zählung „nicht verkauft und `analysisData != nil`“ oder Merker beim Ablegen; Test mit zwei Teilen ohne Auswertung. **S**
6. **Doku hinkt einen Schritt (Rest von 01:11 Nr. 7, Teile neu).** Fundstelle: `SOLL.md:3` (`6d940d64`, Code ist `c33cfcf1`); `SOLL.md:259-279` (Abschnitt 11: „Gemessen? nein“, jetzt gibt es eine Simulator-Messung: 4 Tipps bis zur Börsen-Hilfe beim ersten Teil, Lauf 48205473612); `APP.md:36-46` ohne Zeilen zu WW-0168 (Tafel ab 2+2), WW-0170/0173 (Ansagen Fehler/Ablehnung/Qualität, „App fehlt“, Einrichtung beim dritten Teil) und ohne Hinweis auf den UI-Rundgang (Schema `WiederwertUITests`, Startargumente, was er nicht prüft). Warum: Nr. 5 (Fassung und Code-Stand), Nr. 10, Nr. 33. Vorschlag: Kopf auf `c33cfcf1` und diese Bewertung; Abschnitt 11 um die Zeile „Simulator, erstes Teil, Beispiel-Ergebnis: 4 bis zur Börsen-Hilfe“; drei Tabellenzeilen in `APP.md`. **S**

Insgesamt: **6 offene Lücken ohne Niels-Bezug** (vorher 7), davon neu: Nr. 1 (ganz), Nr. 4 (ganz), Teile von Nr. 6. Alle in `Apps/Wiederwert` behebbar.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48207402311 (Code `c33cfcf1`, Ablage `0b95e8c1`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein. Besonders Foto 1 (Dienstname, eBay-Hinweis), 2b, 3 und 8. Damit Fall (b) (66,1). Jedes weitere Einmischen in `Apps/Wiederwert` (z. B. die Lücken oben) macht die Fotos wieder älter als den Code.
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben; A17-Wortlaute; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Ablehnungsseite mit VoiceOver (doppelt? – nach Behebung von 5b Nr. 1 einmal); Qualitäts- und Fehlerseite; „App fehlt“ aus Ergebnis, Übergabe-Seite und Stapel mit Rückkehr aus Safari (genau einmal, gleich?); Sicherung einlesen unter iOS 17; Einrichtung beim dritten Teil (zweimal tippen am zweiten Teil); Kamera bei größter Schrift; Mitschnitt der Strom-Anfrage; der Hauptweg des UI-Rundgangs mit echter Auswertung.
- **Lauf/Geld:** Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `c33cfcf1` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft) |
| kein offener Sperrpunkt | **nein:** A19 teilweise (neu: doppelte Ansage); A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto (A21-Reihenfolge jetzt im Rundgang) |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Unit-Tests 858 grün an `64973125` (inhaltsgleich 5890f631), Kern-Tests 93 grün (PR 532); UI-Rundgang im Simulator grün, aber an einem Stand ohne WW-0173, mit Beispiel-Ergebnis und ohne ersten Start; `c33cfcf1` selbst nur gebaut (Fotolauf), nicht getestet; kein Rundgang am Gerät |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich unverändert: Die erste einzureichende Fassung nach Masterplan Nr. 1 („Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster) ist am Code-Stand nicht gebaut; der Store-Entwurf setzt `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `c33cfcf1` gelesen (eigener Worktree, `git show`); kein Bau, kein Simulator, kein Gerät. Läufe über die GitHub-Schnittstelle samt Protokoll nachgesehen; Inhaltsgleichheit der Nachweis-Stände per `git diff --stat` geprüft. Die Fotos sind verschlüsselt; was sie zeigen, ist aus Schaltern abgeleitet. Aus dem Quelltext abgeleitet und nicht ausgeführt: die doppelte Ansage auf der Ablehnungsseite (Nr. 1; ob VoiceOver die zweite Ansage hinten anstellt oder die erste abbricht, zeigt nur das Gerät – doppelt ist sie in beiden Fällen), das Verhalten von `sayIfStillHere`, wenn die App mitten in der Wartezeit in den Hintergrund geht, und ob `UIApplication.open` vor oder nach dem Wechsel zurückkehrt. Die Doku-Dateien unter `docs/wiederwert/` habe ich nicht erneut gegen den Code geprüft.
