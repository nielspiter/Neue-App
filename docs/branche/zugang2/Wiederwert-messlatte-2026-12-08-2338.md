# Wiederwert gegen die Messlatte – Neubewertung 8.12.2026 (23:38 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, Datei zuletzt geändert in `28be1a90` am 6.12., seit allen Bewertungen vom 8.12. unverändert; Freigaberegel Nr. 11 aus Fassung 3.1 gilt weiter), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, `docs/SCHLEIFE.md` und `Apps/Wiederwert/SOLL.md` am Code-Stand (Abschnitt 0 und Abschnitte 5–7). Geprüft wurde der Code-Stand **`b5489c06`** (PR 515, WW-0166, 8.12.2026, 23:06 UTC), Ordner `Apps/Wiederwert`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 22:24 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-2224.md`, Stand `28132e54`). Seitdem auf `e4wcma`: `b5489c06` (Code und Doku), `159e1b38` (Foto-Ablage, 23:38 UTC), `dcf2ddbc` (LIESMICH, PR 519, eingemischt 23:40 UTC, nur Doku). `git diff --stat 28132e54 b5489c06 -- Packages proxy` ist leer (Kern und Vermittler unverändert); `git diff --stat b5489c06 dcf2ddbc -- Apps Packages proxy` ebenfalls leer. Ich habe nur gelesen (`git show`, eigener Worktree), nichts gebaut, nichts am Gerät gesehen; `scripts/check_strings.py` lief im Worktree am Stand `b5489c06` („Übersetzungen OK“, Rückgabe 0; nur Hinweise auf unbenutzte Schlüssel). Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `b5489c06`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48183319006 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** WW-0166 schließt bzw. verkleinert Lücken an Punkten, die aus anderen Gründen auf 1 bleiben (A19: Ablehnungsseite weiter stumm, Sicherung unter iOS 17 offen, Kamera-Satz bei größter Schrift, „App fehlt“-Karten beim App-Wechsel; alles am Gerät unbelegt) oder schon auf 2 stehen (A18). `SOLL.md` Abschnitte 5–7 unverändert (Diff nur Abschnitt 0). Kein Punkt sinkt.
- **Belegfotos: gültig nach Zeit-Regel.** Fotolauf **48183319006** lief auf `b5489c06` (GitHub-Schnittstelle: `headSha` b5489c06, Zweig `e4wcma`, gestartet 23:06:18 UTC, alle 7 Jobs `success`), abgelegt mit `159e1b38` (23:38 UTC) in `qa/privat/Wiederwert-1.enc`; LIESMICH nennt Lauf, Stand und Ablage (PR 519, `dcf2ddbc`). Fotos neuer als der Code. **Inhalt ungeprüft** (verschlüsselt, alle acht Zeilen „offen“). Fall (b) braucht nur den Prüfvermerk von Zugang 2.
- **Bau und Tests:** `b5489c06` trägt `[skip ci]`; die CI-Läufe auf `claude/konto1-ww-0166` (48176843286, 48183257308) haben „App bauen“ **übersprungen**. Nachweis-Lauf ist **48176873977** auf `claude/konto1-ww-0166-lauf` @ `2cd7311c`: Job „App bauen (Wiederwert)“, Schritt „Bauen und testen (Simulator)“ `success`; `git diff --quiet 2cd7311c b5489c06 -- Apps/Wiederwert Packages` = gleich. Damit lief `WW0166LueckenTests` grün (Einzelergebnisse nicht im Protokoll nachgesehen). Der Fotolauf hat den Stand zusätzlich selbst gebaut („Für den Simulator bauen“ `success`, ohne Tests).
- **Von den 10 Lücken von 22:24 (5b):** **keine ganz geschlossen, 5 teilweise** (1 Fehlerseite: Analysefehler angesagt, Ablehnung weiter stumm; 5 Zähler je Teil: im Stapel richtig, im Hauptweg nach frischer Auswertung weiter doppelt; 6 Börsen-Assistent: geschlossen, die drei „App fehlt“-Karten nicht; 7 Doku: `APP.md:33`, `:54`, `SOLL.md:46/48/69` berichtigt, Rest offen; 10 Fotos sortieren: Hinweis beim Schließen gelöscht, Rest klein), **4 offen** (2 Sicherung iOS 17, 3 Datenblatt-Strom-Weg, 4 Kamera-Satz, 8 Texte), **1 verschärft** (9 Testqualität: drei der vier neuen Tests sind Wortsuche im Quelltext). Einzelheiten 5a.
- **Neu gefunden:** Der Einrichtungs-Zähler zählt beim ersten Weitergeben aus einer frischen Auswertung eine Wegwerf-Kennung (`handoverID`), danach die Kennung des abgelegten Teils – dasselbe Teil zählt im Hauptweg weiterhin doppelt (5b Nr. 2). Der Test prüft nur die reine Funktion mit gleicher Kennung.
- **Sperrpunkte:** A21 im Code erfüllt, Foto da, ungeprüft. A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise. A20 im Code erfüllt, Zwei-App-Fotovergleich fehlt. **Freigabe: nein.**
- **Wichtig, unverändert:** Außer Kamera-Satz, Ziel-Text `q.goal.quick.sub` und Datenschutz-Manifest gilt alles Neue nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`).
- **Nicht eingemischt, nicht gewertet:** Zweig `origin/claude/konto1-ww-0169` mit WW-0167 (Datenschutz-Texte ohne „Rückfrage“, mit Mediathek-Ablage; SOLL-Kurzfassung), WW-0168 (Häkchen-Tafel ab 2 Teilen und 2 Börsen, auch vor der Einrichtung), WW-0169 (Einzahl statt „1 Teile“, Mediathek-Hinweis im Börsen-Assistenten). Diff gegen `b5489c06` berührt u. a. `Localizable.strings` de/en, `BoerseBoard.swift`, `Views/BackupView.swift`, `Views/StackView.swift` und drei neue Tests; CI-Läufe 48183397595 (WW-0167), 48184782885 (WW-0168), 48185224861 (WW-0169) `success`, Lauf 48188766168 auf `…-0169-lauf` lief noch. Betrifft voraussichtlich 5b Nr. 8 (ganz oder teilweise).

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt` (Block „Belegfotos der Messlatte“, unverändert), LIESMICH `dcf2ddbc`. Lauf **48183319006**, Code `b5489c06`, abgelegt `159e1b38` (`qa/privat/Wiederwert-1.enc`, 36,5 MB). Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung unverändert:

| Nr. | Pflichtfoto | Schalter | Hebt im Fall (b) |
| --- | --- | --- | --- |
| 1 | Zustimmung | `privat-beleg-1-zustimmung` | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` (Satz unverändert 282 Zeichen) | nichts (A17 teilweise; 2b klärt Lücke 5) |
| 3 | ganzes Ergebnis | `privat-beleg-3a/3b` | A14, B4.1, B4.3, P1, P12, A7, A13, B4.2 (die letzten drei nur, wenn die Preis-Zeilen sichtbar sind) |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | A6 |
| 6 | Bezahlseite | `privat-beleg-6-bezahlseite` | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | nichts (A19 teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | nichts (A19 teilweise) |

Regel für Fall (b) unverändert: Ein Punkt steigt nur, wenn sein Code-Urteil „erfüllt“ ist und eines der Pflichtfotos genau sein Beleg ist. Kein Pflichtfoto zeigt WW-0166 (Fehlerseite, Zähler, Ansagen sind ohnehin nicht fotografierbar).

## 1b. Nachprüfung von WW-0166 (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| Fehlerseite angesagt | „Die Fehlerseite des Kerns sagt nichts an; die App sagt den Fehler einmal, wenn sie erscheint“ | `Sources/Views/RootView.swift:216-225`: bei `.analysis(error)` → `failureNotice = QuietNotice.failure(error)` und `Announce.sayAfterTransition(Announce.noticeText(notice))` (0,8 s, `Views/SpokenHelp.swift:19-25`). Wiederwert nutzt kein `handOff` (nur `onFailure:`/`fallback:` in `RootView.swift:91-93`), also erscheint die Kern-Fehlerseite (`Packages/…/Capture/ScanFlow.swift:522-526` `fail` → `phase = .failed`), und die Ansage fällt mit ihr zusammen. Kommentar `Views/StackView.swift:96-97` jetzt richtig | **stimmt für Analysefehler.** **Rest:** (1) Ablehnungen (`.rejected`, `ScanFlow.swift:608-611`, Seite `:436`) werden **nicht** angesagt – `failureHandler` reagiert nur auf `.analysis`; der Kern selbst sagt nichts an (grep `AccessibilityNotification`/`UIAccessibility.post` im Kern: kein Treffer). (2) Gesprochen wird der App-Text („Die Auswertung hat nicht geklappt. Dieser Versuch zählt nicht, und es wurde nichts abgelegt. Fotografiere das Teil noch einmal.“, `de:379-380`), sichtbar ist der Kern-Text („Das hat nicht geklappt“, Fehlerbeschreibung, „Dieser Versuch zählt nicht als Analyse.“) – inhaltlich gleich, im Wortlaut nicht (Nr. 40 „was Sehende sehen“). (3) Test `WW0166LueckenTests.testFehlerseiteWirdAngesagt` sucht nur die Quelltextzeile – 5b Nr. 1 |
| Zähler je Teil | „zweimal Weitergeben am selben Teil zählt nur einmal“ | `Sources/BoerseSetup.swift:44-56` (`handedItemsKey`, Menge der Kennungen, `reset` löscht sie `:92`); Stapel: `Views/StackView.swift:933` mit `item.id` (stabil); Ergebnis: `Views/ItemResultView.swift:1074` mit `savedItem?.id ?? handoverID` | **stimmt im Stapel, nicht im Hauptweg.** Bei einer frischen Auswertung ist `savedItem` beim ersten zählenden Tipp `nil` (abgelegt wird erst in `:1080` `saveOnly()`, `:1650-1660`); gezählt wird die Wegwerf-Kennung `handoverID` (`:20`, `@State UUID()`). Mit gewählten Börsen scrollt der Knopf nur zur Börsen-Karte und bleibt stehen (`:1081-1087`); der zweite Tipp zählt dann `savedItem.id` – eine andere Kennung, also **zweimal** für dasselbe Teil. Gleiches, wenn das Teil später aus dem Stapel weitergegeben wird. Der neue Test (`testZaehlerJeTeil`) prüft nur die reine Funktion mit derselben UUID – 5b Nr. 2 |
| Börsen-Ansage bei Rückkehr | „Ging App oder Webseite auf, Ansage bei der Rückkehr“ | `Views/BoerseAssistantView.swift:251` (`.failed` sofort, sonst `pendingOpenSay`), gesprochen bei `scenePhase == .active` (`:182-186`) | **stimmt für den Börsen-Assistenten.** Kosmetik bleibt: `BoerseAssistantAnnounce.text` verbindet mit `". "` (`:392`), der Foto-Hinweis endet schon mit Punkt → „…..“. Die drei „App fehlt“-Karten außerhalb des Assistenten (`ItemResultView.swift:1173`, `AfterSharePage.swift:163`, `StackView.swift:1079`; Ansage beim Erscheinen `Views/Quiet.swift:99`) sind **nicht** umgestellt – 5b Nr. 6 |
| Fotos sortieren | Hinweis zurückgesetzt | `Views/RootView.swift:138` (`onChange(of: showPhotoStack)` → beim Schließen `photoStackNotice = nil`) | **stimmt.** Rest: Bei offenem Blatt bleibt der Satz nach „Entfernen“ des betroffenen Artikels stehen (`Views/PhotoStackSheet.swift:13`, `:47-50`, `:168-173`) und nennt keinen Artikel – 5b Nr. 10 |
| Doku an Code | `APP.md:33` kein Schalter; Vorschau-Ausnahme; SOLL-Kaskade | `APP.md:33` berichtigt; `Sources/NewSurface.swift:13-15` Kommentar berichtigt; `APP.md:54` Ausnahme nachgetragen; `SOLL.md:46` „erfüllt im Code“, `:48` „eingemischt, PR 501“, `:69` erledigt; Test `testKeinZurueckwechselnBehauptet` | **teilweise.** Offen: `APP.md:40` (Tabelle „Vorschau vor dem Teilen“: „öffnet zuerst das Blatt“, ohne die Ausnahme aus `:54`); `SOLL.md:526` (N1: „zurückwechseln in TestFlight möglich“ – derselbe Fehler wie der berichtigte `APP.md:33`); `SOLL.md:3` Code-Stand weiter `203fbef4`, Punktzahl vom 19:16; Kommentare „vor dem ersten Weitergeben“ unverändert in `Views/ItemResultView.swift:87`, `Views/OtherViews.swift:345`, `Views/StackView.swift:553`, `Views/BoerseSetupView.swift:4`. Außerhalb `Apps/` geändert: `docs/wiederwert/store-texte-masterplan-1.md`, `testflight-block-2.md` (nicht bewertet) – 5b Nr. 7 |

## 1c. Befunde der Freigabe-Prüfung (19:56) am Stand `b5489c06`

Nur geänderte Zeilen gegenüber 22:24; alle anderen unverändert (2, 4, 6, 9, 10 geschlossen; 1, 5 teilweise; 7, 12 offen).

| Nr. | Befund | Stand 22:24 → jetzt | Fundstelle |
| --- | --- | --- | --- |
| 3 | Fehlerseite/Ablehnung für VoiceOver stumm | offen → **teilweise** (Analysefehler angesagt, Ablehnung nicht; falscher Vermerk berichtigt) | `Views/RootView.swift:219-222`, `Views/StackView.swift:96-97`; Ablehnung `ScanFlow.swift:608-611` |
| 8 | Profiltext nach WW-0163 | teilweise → **teilweise** (`SOLL.md:46` berichtigt; Kommentare nicht) | siehe 1b „Doku an Code“ |
| 11 | Sackgasse „Fotos sortieren“ | geschlossen, kleiner Rest → **geschlossen, kleinerer Rest** | `Views/RootView.swift:138` |

## 1. Teil A, Punkt für Punkt

Schema wie 22:24. Geändert gegenüber 22:24: **fett** (nur Begründungen, keine Zahl).

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:47`, `APP.md` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | Preis in App Store Connect (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:49-50` |
| A6 | 2 | 1 | 2 | Foto 5. | Kern `CoreSettingsView.swift` |
| A7 | 2 | 1 | 2 | Unverändert; (b) nur, wenn Foto 3 die Zeile zeigt. | `Sources/PriceChoice.swift`, `Sources/Selling.swift` |
| A8 | 2 | 1 | 1 | Unverändert. | `Sources/Selling.swift` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md` Abschnitt 3 |
| A10 | 2 | 1 | 1 | Unverändert. | `Views/ItemResultView.swift` |
| A11 | 2 | 1 | 2 | Foto 4. | `Sources/FactPick.swift` |
| A12 ⛔ | 2 | 1 | 1 | Unverändert. | `de/en:46`, `Sources/ResultPreselect.swift` |
| A13 | 2 | 1 | 2 | Unverändert; (b) nur mit Foto 3. | `Sources/PriceChoice.swift` |
| A14 | 2 | 1 | 2 | Foto 3. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | Unverändert. | `Views/StackView.swift` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | **`APP.md:33` (kein Schalter) berichtigt.** Bleibt teilweise: Datenschutzseite (Inhaber), Kamera-Satz bei größter Schrift (5b Nr. 5), „Rückfrage“ in Zustimmung/Profil gegen Datenblatt „nie“ (5b Nr. 8, Lösung WW-0167 nicht eingemischt), Strom-Weg ohne Abfang-Test (5b Nr. 4). | `APP.md:154`, `:161`, `:173`; `Resources/PrivacyInfo.xcprivacy` |
| A21 ⛔ | 2 | 1 | 2 | Foto 1. | `core.consent.*` |
| A18 | 2 | 1 | 1 | **Zählung je Teil im Stapel (WW-0166); im Hauptweg zählt ein frisches Teil weiter doppelt, die Einrichtung kann also schon beim zweiten Teil kommen (5b Nr. 2).** Bleibt 2: die Fragen sind aus dem ersten Weitergeben heraus, der Mangel verschiebt sie um höchstens ein Teil. | `Sources/BoerseSetup.swift:44-56`, `Views/ItemResultView.swift:1074` |
| A19 ⛔ | 1 | 1 | 1 | **Analysefehler auf der Fehlerseite angesagt; Börsen-Assistent sagt nach App- und Webseiten-Wechsel bei der Rückkehr an; Fotos-sortieren-Hinweis wird beim Schließen gelöscht (WW-0166).** Am Gerät unbelegt; offen: 5b Nr. 1, 3, 5, 6, 10. | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich (`git diff 28132e54 b5489c06 -- Apps/Wiederwert/SOLL.md` betrifft nur Abschnitt 0: Kaskade-Zeile `:46` jetzt „erfüllt im Code“, `:48`, `:69`). Die Kaskade-Zeile ist Teil von Abschnitt 0, nicht einer gezählten Zeile; „erfüllt im Code“ ist wegen 5b Nr. 2 zu stark (richtig wäre „erfüllt im Stapel; im Ergebnis zählt ein frisches Teil doppelt“). F8 bleibt Code 2 / gezählt 1 (Sicherung gebaut; Anzeige nach dem Einlesen unter iOS 17 ungesichert, 5b Nr. 3). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 22:24) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Kamera / Fehlerseite (Kern) | Analysefehler einmal angesagt, 0,8 s nach dem Wechsel (`RootView.swift:222`) | Ablehnung ohne Ansage; gesprochener und sichtbarer Wortlaut verschieden (5b Nr. 1); Kamera-Satz bei größter Schrift (5b Nr. 5) |
| Börsen-Assistent | Ansage nach App- **und** Webseiten-Wechsel erst bei der Rückkehr | doppelter Punkt beim Verbinden (5b Nr. 6) |
| Ergebnis / Übergabe / Stapel-Zeile | – | `.web`: „App fehlt“-Karte sagt sich beim Erscheinen an, während Safari nach vorn kommt (5b Nr. 6) |
| Stapel / Sicherung | Fehlerkarte im Stapel zu Recht still, Kommentar jetzt richtig | nach dem Einlesen unter iOS 17 evtl. keine neuen Teile ohne Neustart (5b Nr. 3) |
| Fotos sortieren | Hinweis verschwindet beim Schließen | bleibt nach „Entfernen“ bei offenem Blatt stehen (5b Nr. 10) |
| Ganze App | ein neuer Verhaltenstest (Zähler-Funktion) | drei von vier WW-0166-Tests Wortsuche (5b Nr. 9) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 10 Lücken der Bewertung von 22:24 UTC

| Nr. 22:24 | Lücke | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Fehler- und Ablehnungsseite stumm, falscher Prüfvermerk | **teilweise** | Analysefehler: `Views/RootView.swift:219-222`; Vermerk berichtigt `Views/StackView.swift:96-97`. Ablehnung: `failureHandler` nur `.analysis` (`RootView.swift:219`), Kern `ScanFlow.swift:608-611` ohne Ansage. Test nur Wortsuche (`WW0166LueckenTests.swift:37-40`) → neu 5b Nr. 1 |
| 2 | Sicherung einlesen, iOS 17 | **offen** | `Views/BackupView.swift`, `Views/StackView.swift:15` nicht im Diff von `b5489c06`; nur Gerätetest-Punkt `APP.md:55` (Änderung an `BackupView.swift` liegt auf dem nicht eingemischten Zweig `konto1-ww-0169`) → 5b Nr. 3 |
| 3 | Datenblatt-Prüfung ohne Strom-Weg, `stream`-Zeile ungeprüft | **offen** | `Tests/DataSheetTests.swift:253` (Muster `` `([a-z_]+)` ``), `:131` (Kommentar zu `mode` veraltet), `APP.md:161` unverändert; `Tests/WW0107DataSheetTests.swift` unverändert → 5b Nr. 4 |
| 4 | Kamera-Satz 282 Zeichen | **offen** | `Resources/de.lproj/Localizable.strings:62` (282 Zeichen, nachgezählt), Grenze 285 `Tests/WW0138CapturePrivacyTests.swift:40` → 5b Nr. 5 |
| 5 | Einrichtungs-Zähler zählt Tipper | **teilweise** | Stapel richtig (`StackView.swift:933`, `item.id`); Ergebnis zählt `handoverID` vor dem Ablegen und danach `savedItem.id` (`ItemResultView.swift:1074`, `:1080`, `:1660`) → 5b Nr. 2 |
| 6 | Ansage in den App-Wechsel | **teilweise** | Börsen-Assistent geschlossen (`BoerseAssistantView.swift:251`); drei „App fehlt“-Karten unverändert (`ItemResultView.swift:1173`, `AfterSharePage.swift:163`, `StackView.swift:1079`, `Quiet.swift:99`); doppelter Punkt `:392` → 5b Nr. 6 |
| 7 | App-Doku widerspricht dem Code | **teilweise** | berichtigt: `APP.md:33`, `:54`, `NewSurface.swift:13-15`, `SOLL.md:46`, `:48`, `:69`. Offen: `APP.md:40`, `SOLL.md:3`, `SOLL.md:526`, vier Kommentare → 5b Nr. 7 |
| 8 | Datenschutz- und Hinweistexte | **offen** (im eingemischten Stand) | „Rückfrage“ weiter `de:954`, `:960`; Mehrzahl `de:839` „Noch %d Teile gratis“ u. a.; kein Mediathek-Satz in `boerse.assist.lead`. Lösung auf `konto1-ww-0169` (WW-0167/0169), nicht gewertet → 5b Nr. 8 |
| 9 | Tests überwiegend Wortsuche | **verschärft** | `WW0166LueckenTests.swift:37-49`: drei von vier Tests prüfen Quelltext-/Doku-Zeilen wörtlich (`contains("if result == .failed { … }")`) → 5b Nr. 9 |
| 10 | Fotos sortieren: Hinweis bleibt stehen | **teilweise** (weitgehend) | `Views/RootView.swift:138`; Rest bei offenem Blatt → 5b Nr. 10 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar. „neu“ = durch WW-0166 entstanden oder erst jetzt gefunden.

1. **Ablehnung für VoiceOver weiter stumm; Fehler-Ansage nur per Wortsuche belegt (Rest von 22:24 Nr. 1).** Fundstelle: `Sources/Views/RootView.swift:219` (`if case .analysis` – `.rejected` fällt durch), Kern `Packages/PhotoCore/Sources/PhotoCore/Capture/ScanFlow.swift:608-611` (`phase = .rejected`, `onFailure(.rejected)`), Seite `:436`; Wortlaut gesprochen `Resources/de.lproj/Localizable.strings:379-380` gegen sichtbar Kern `failure.title`/`failure.notCounted`; Test `Tests/WW0166LueckenTests.swift:37-40` (nur `contains`). Warum: A19 ⛔, Nr. 40 (was Sehende sehen, hört auch VoiceOver), Nr. 10. Vorschlag: reine Regel `FailureAnnounce.text(reason:)` für `.analysis` **und** `.rejected` (Ablehnungsgrund aus dem Kern-Text), im `failureHandler` für beide Fälle `sayAfterTransition`; Verhaltenstest mit Ein-/Ausgabe; den gesprochenen Satz an den sichtbaren Titel angleichen oder bewusst begründen. **S**
2. **Einrichtungs-Zähler zählt im Hauptweg dasselbe Teil weiter doppelt (neu, WW-0166).** Fundstelle: `Sources/Views/ItemResultView.swift:1074` (`noteHandover(item: savedItem?.id ?? handoverID)` vor dem Ablegen in `:1080`), `:20` (`handoverID = UUID()`), `:1650-1660` (`saveOnly` vergibt die Kennung des Teils), `:1081-1087` (Knopf bleibt nach dem Scrollen zur Börsen-Karte stehen); Test `Tests/WW0166LueckenTests.swift:26-35` deckt das nicht. Warum: Nr. 41 (Kaskade „ab dem 3. Inserat“), Nr. 33, Nr. 10 (ein Test muss das Verhalten treffen, das er nennt); `SOLL.md:46` sagt „erfüllt im Code“. Vorschlag: `saveOnly()` vor `noteHandover` ziehen und nur `savedItem?.id` zählen (ohne Teil nicht zählen), oder `handoverID` beim Ablegen als Kennung des Teils verwenden; Test „erste Übergabe aus frischem Ergebnis, zweiter Tipp, Übergabe aus dem Stapel → zählt 1“. **S**
3. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 19:16).** Fundstelle: `Sources/Views/BackupView.swift`, `Sources/Views/RootView.swift:31-36`, `Sources/Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19, F8. Vorschlag wie 22:24: nur die Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)` legen, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; Test für die Regel „wann neu laden“. (Auf `konto1-ww-0169` ist `BackupView.swift` geändert; nicht gewertet.) **S–M**
4. **Datenblatt-Prüfung ohne Strom-Weg der neuen Oberfläche; `stream`-Zeile ungeprüft (offen seit 22:24 Nr. 3).** Fundstelle: `Tests/WW0107DataSheetTests.swift:6-19` (nur `client.analyze`), `Tests/DataSheetTests.swift:253` (Muster erkennt „`stream: true`“ in `APP.md:161` nicht), `:131` (Kommentar zu `mode` veraltet), `APP.md:161` „mit jeder Auswertung in der neuen Oberfläche“ (nicht bei „Angebot prüfen“, `Sources/Recipe.swift:145`). Warum: Nr. 11 (Datenblatt-Prüfung am selben Stand), Nr. 4, A17. Vorschlag: Abfang-Test über `analyzeStreaming` mit eingeschalteter Oberfläche; Zeile als „`stream` (Wert `true`)“ schreiben und in `rowForField` aufnehmen; Zeitraum ergänzen; Kommentar `:131` anpassen. **M**
5. **Kamera-Satz bei größter Schrift (offen seit 19:16; App-Store-Stand).** Fundstelle: `Resources/de.lproj/Localizable.strings:62` (282 Zeichen), Kern-Darstellung `CaptureView.swift` ohne Scrollen, Grenze `Tests/WW0138CapturePrivacyTests.swift:40` (≤ 285). Warum: A19 ⛔, A17, Nr. 39. Vorschlag: Satz auf ≈ 160–180 Zeichen, Testgrenze ≤ 200; Foto 2b prüfen lassen. **S**
6. **„App fehlt“-Karten sagen sich während des Wechsels nach Safari an; doppelter Punkt im Assistenten (Rest von 22:24 Nr. 6).** Fundstelle: `Sources/Views/ItemResultView.swift:1173`, `Sources/Views/AfterSharePage.swift:163`, `Sources/Views/StackView.swift:1079` (`opened.failure()` → Karte, Ansage beim Erscheinen `Sources/Views/Quiet.swift:99`); `Sources/Views/BoerseAssistantView.swift:392` (`joined(separator: ". ")` nach Text mit Schlusspunkt). Warum: A19 ⛔, Nr. 40. Vorschlag: das Muster aus dem Assistenten (`pendingOpenSay`, bei `scenePhase == .active` sprechen) für `.web` an allen drei Stellen, Karten dort mit `announces: false`; Schlusspunkte vor dem Verbinden abschneiden; reine Regel „wann sprechen“ testen. **S**
7. **App-Doku weiter teils gegen den Code (Rest von 22:24 Nr. 7).** Fundstelle: `APP.md:40` („öffnet zuerst das Blatt ‚So sieht dein Inserat aus‘“, ohne die Ausnahme aus `:54`); `SOLL.md:526` (N1 „zurückwechseln in TestFlight möglich“ – derselbe Fehler wie der berichtigte `APP.md:33`); `SOLL.md:3` (Code-Stand `203fbef4`, Punktzahl vom 19:16); `SOLL.md:46` „erfüllt im Code“ (zu stark wegen Nr. 2); Kommentare „vor dem ersten Weitergeben“ `Sources/Views/ItemResultView.swift:87`, `Sources/Views/OtherViews.swift:345`, `Sources/Views/StackView.swift:553`, `Sources/Views/BoerseSetupView.swift:4`. Warum: Nr. 5 (Fassung und Code-Stand), Nr. 10, Freigabe-Prüfung Nr. 8. Vorschlag: die Sätze angleichen, Kopf auf `b5489c06` und diese Bewertung, Kommentare auf „beim dritten Weitergeben“. **S**
8. **Datenschutz- und Hinweistexte nicht deckungsgleich (offen seit 22:24 Nr. 8; Lösung in Arbeit).** Fundstelle: „Rückfrage“ in `Resources/de.lproj/Localizable.strings:954` (`core.consent.details.text`) und `:960` (`core.settings.privacy.body.new`) gegen `APP.md:155` („nie gesendet“); Knopfname „Verkaufte Artikel ansehen“ gegen „Verkäufe ansehen“ (`de:853`); kein Mediathek-Satz in `boerse.assist.lead` (`de:503`); Mehrzahl bei 1 (`de:839` „Noch %d Teile gratis“, `de:1142`, `:1149`). Warum: A17, A19 (Deutsch vollständig), Nr. 4. Vorschlag: WW-0167/0169 (`konto1-ww-0169`) nach grünem Lauf einmischen und dann nachprüfen; Knopfnamen angleichen. **S–M**
9. **Neue Tests überwiegend Wortsuche (verschärft gegenüber 22:24 Nr. 9).** Fundstelle: `Tests/WW0166LueckenTests.swift:37-49` (drei von vier Tests prüfen wörtliche Quelltext- bzw. Doku-Zeilen; jede Umformatierung macht sie rot, ein falsches Verhalten mit gleicher Zeile bleibt grün), dazu `WW0165FreigabeBefundeTests.swift:20-43`, `WW0117PhotoStackQueueTests.swift:34`, `WW0153AnnouncementsTests.swift:22`. Warum: Nr. 10, Nr. 21 (Stufe „in diesem Stand geprüft“). Vorschlag: Fehler-Ansage (Nr. 1) und Ansage-Zeitpunkt (Nr. 6) als reine Funktionen mit Ein-/Ausgabe testen; Zähler über den echten Ablauf (Nr. 2). **M**
10. **„Fotos sortieren“: Hinweis bleibt bei offenem Blatt nach „Entfernen“ stehen (Rest von 22:24 Nr. 10).** Fundstelle: `Sources/Views/RootView.swift:138`, `:144`; `Sources/Views/PhotoStackSheet.swift:13`, `:47-50`, `:168-173`. Warum: Nr. 37 (ein Zustand nur, solange er gilt). Vorschlag: Hinweis an die Artikel-Kennung binden und beim Entfernen löschen; Artikel-Nummer im Satz nennen. **S**

Insgesamt: **10 offene Lücken ohne Niels-Bezug**, davon 1 neu (Nr. 2). Keine liegt nur im Kern, in der CI oder im Vermittler (Nr. 1 hätte eine bessere Lösung im Kern: Ansage auf Fehler- und Ablehnungsseite für alle Apps – Kern-Wunsch melden).

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48183319006 (Code `b5489c06`, Ablage `159e1b38`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein. Besonders Foto 2b, 3 und 8. Damit Fall (b) (66,1). Ein Einmischen von WW-0167–0169 macht die Fotos wieder älter als den Code.
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben gegen das Manifest; A17-Wortlaute der alten Oberfläche; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Fehler- **und** Ablehnungsseite mit VoiceOver (kommt die Ansage nach 0,8 s, doppelt mit dem Vorlesen der Seite?); Börsen-Assistent mit Rückkehr aus App und Safari; „App fehlt“-Karte im Ergebnis; Sicherung einlesen unter iOS 17; Einrichtung beim dritten Teil (zweimal tippen am frischen Ergebnis); Kamera bei größter Schrift; Mitschnitt der Strom-Anfrage.
- **Lauf/Geld:** Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `b5489c06` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft) |
| kein offener Sperrpunkt | **nein:** A19 teilweise; A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Bau und Simulator-Tests am inhaltsgleichen Stand grün (48176873977, `2cd7311c`); Datenblatt-Abfang ohne den Strom-Weg (5b Nr. 4); kein Rundgang am Gerät |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich unverändert: Die erste einzureichende Fassung nach Masterplan Nr. 1 („Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster) ist am Code-Stand nicht gebaut; der Store-Entwurf setzt `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `b5489c06` gelesen (eigener Worktree, `git show`); kein Bau, kein Simulator, kein Gerät. Läufe über die GitHub-Schnittstelle nachgesehen (Kopf-Stand, Job- und Schrittnamen, Ergebnis), nicht ihre Protokolle; Inhaltsgleichheit von `2cd7311c` mit `b5489c06` per `git diff --quiet` geprüft. Die Fotos sind verschlüsselt; was sie zeigen, ist aus Schaltern abgeleitet. Unsicher und am Gerät zu bestätigen: ob die verzögerte Fehler-Ansage mit dem Vorlesen der neuen Seite kollidiert (Nr. 1), ob VoiceOver eine Ansage während eines App-Wechsels verwirft (Nr. 6), ob unter iOS 17 eingelesene Teile ohne Neustart erscheinen (Nr. 3), wie hoch der Kamera-Satz bei größter Schrift wird (Nr. 5). Der Doppelzähler (Nr. 2) ist aus dem Ablauf im Quelltext abgeleitet (`savedItem` beim ersten zählenden Tipp `nil`), nicht ausgeführt. Die Doku-Dateien unter `docs/wiederwert/` habe ich nicht erneut gegen den Code geprüft.
