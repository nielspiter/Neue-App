# Wiederwert gegen die Messlatte – Neubewertung 9.12.2026 (01:11 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, Datei zuletzt geändert in `28be1a90`, seit der Bewertung von 23:38 unverändert; Freigaberegel Nr. 11 aus Fassung 3.1 gilt weiter), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, `docs/SCHLEIFE.md` und `Apps/Wiederwert/SOLL.md` am Code-Stand. Geprüft wurde der Code-Stand **`6d940d64`** (PR 528, WW-0170/0171) samt Kern bis **`6a79c78a`** (Kern-PR 526, QA-Auslöser `-qaShutter`, nur Debug), Ordner `Apps/Wiederwert` und `Packages/PhotoCore`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 23:38 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-2338.md`, Stand `b5489c06`).

Seitdem auf `e4wcma` eingemischt: `f0c1020d` (PR 521: WW-0167 Datenschutz-Texte ohne „Rückfrage“, WW-0168 Häkchen-Tafel ab 2+2, WW-0169 Einzahl und Mediathek-Hinweis), `b2d1c64c` (Kern-PR 524: Kamera-Satz bei sehr großer Schrift begrenzt und scrollbar), `6d940d64` (PR 528: WW-0170 Ansagen, Zähler, Hinweis, Doku; WW-0171 Strom-Weg im Datenblatt-Test), `e411677b` (Foto-Ablage), `6a79c78a` (Kern-PR 526), `63eea292` (LIESMICH, PR 530, nur Doku). `git diff --stat b5489c06 6a79c78a -- Apps/Wiederwert Packages proxy`: 32 Dateien, davon 4 im Kern, keine im Vermittler. Ich habe nur gelesen (`git show`, eigener Worktree am Stand `6a79c78a`), nichts gebaut, nichts am Gerät gesehen; `scripts/check_strings.py` lief im Worktree („Übersetzungen OK“, Rückgabe 0; für Wiederwert nur Hinweise auf unbenutzte Schlüssel). Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `6d940d64` (für `Apps/` gleich `6a79c78a`).

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48197847354 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** Die neuen Pakete schließen echte Lücken, aber an Punkten, die aus anderen Gründen auf 1 bleiben (A17: Datenschutzseite beim Inhaber, ein Knopfname im Zustimmungstext; A19: Sicherung unter iOS 17, Foto-Qualitätsseite stumm, Ansage-Zeitpunkt „App fehlt“ unbelegt, alles am Gerät unbelegt) oder schon auf 2 stehen (A18). `SOLL.md` Abschnitte 5–7 unverändert (Diff nur Abschnitt 0, 8 und Nachtrag N1). Kein Punkt sinkt.
- **Belegfotos: gültig nach Zeit-Regel.** Fotolauf **48197847354** lief auf `6d940d64` (GitHub-Schnittstelle: `headSha` 6d940d64, Zweig `e4wcma`, gestartet 00:38:38 UTC, alle 7 Jobs `success`), abgelegt mit `e411677b` in `qa/privat/Wiederwert-1.enc`; LIESMICH nennt Lauf, Stand und Ablage (PR 530, `63eea292`, eingemischt 01:12:56 UTC). `6d940d64` ist der letzte App-Code-Stand; der spätere Kern-Commit `6a79c78a` ändert nur Debug-Wege (`QA.simulatedShutter` ist in Release `false`, `Packages/PhotoCore/Sources/PhotoCore/Config/QA.swift:47-54`), die Fotos zeigen also den Release-Inhalt. **Inhalt ungeprüft** (verschlüsselt, alle acht Zeilen „offen“). Fall (b) braucht nur den Prüfvermerk von Zugang 2.
- **Bau und Tests:** PR 521: Lauf **48188766168** auf `claude/konto1-ww-0169-lauf` @ `32123269`, Schritt „Bauen und testen (Simulator)“ `success`; `git diff --quiet 32123269 f0c1020d -- Apps/Wiederwert Packages` = gleich. PR 528: Lauf **48196914447** auf `claude/konto1-ww-0171-lauf` @ `a7823bbe`, Schritt „Bauen und testen (Simulator)“ `success`; `git diff --quiet a7823bbe 6d940d64 -- Apps/Wiederwert Packages` = gleich (Testzahlen 846 bzw. 853 laut Auftrag, Protokolle nicht selbst gelesen). **Kern-Tests** (`CapturePrivacyLineTests`, `SimulatedShutterTests`) liefen in keinem Lauf, den ich gesehen habe: Job „Kern-Tests“ in 48192834545 (PR 524), 48195088850 und 48197837887 (PR 526) sowie 48196914447 jeweils `skipped`. Kern-PR 526 ist auf `e4wcma` nur über den Zweig `konto1-ww-0172` (nicht eingemischt) mitgebaut.
- **Von den 10 Lücken von 23:38 (5b): 3 geschlossen** (4 Datenblatt-Strom-Weg, 5 Kamera-Satz im Code, 10 Fotos sortieren), **6 teilweise** (1 Fehler-/Ablehnungsseite, 2 Zähler, 6 „App fehlt“, 7 Doku, 8 Texte, 9 Testqualität), **1 offen** (3 Sicherung iOS 17). Einzelheiten 5a.
- **Neu gefunden (eigene Prüfung der neuen Änderungen):**
  1. Der Doppelzähler ist behoben, das **sichtbare Symptom aber nicht**: `BoerseSetup.needsSetup` prüft vor dem Zählen nur die Summe, nicht ob das aktuelle Teil schon gezählt ist. Nach zwei Teilen löst der **zweite Tipp am zweiten Teil** (Knopf scrollt beim ersten Tipp nur zur Börsen-Karte und bleibt stehen) die Einrichtung aus – also beim zweiten statt beim dritten Inserat (5b Nr. 1).
  2. `ReturnSpeech.hold` hängt am `onAppear` der Hinweiskarte. Die Karte entsteht erst nach `await UIApplication.shared.open` – wenn Safari schon vorn ist. Ob `onAppear` vor oder nach dem `scenePhase == .active` der Rückkehr läuft, ist nicht gesichert; im ungünstigen Fall wird die Ansage verpasst und bis zu 15 Minuten später bei einer **anderen** Rückkehr gesprochen (5b Nr. 2).
  3. Die **Foto-Qualitätsseite des Kerns** (`.quality`: zu dunkel, unscharf; bei Wiederwert ab Werk an) ist für VoiceOver weiter stumm; der Kern meldet sie der App nicht (`onFailure` nur bei Fehler und Ablehnung). Gleiche Lücke wie die frühere Ablehnungsseite (5b Nr. 4, Kern-Wunsch).
  4. Kleinigkeiten: Häkchen-Tafel-Menü zählt nicht verkaufte Teile statt tafelfähiger (Menü kann mit 0–1 tafelfähigen Teilen erscheinen); Zustimmungshinweis nennt noch „Verkaufte Artikel ansehen“, der Knopf der neuen Oberfläche heißt „Verkäufe ansehen“; `Announce.sentences` macht aus einem Fragezeichen im Titel einen Punkt (5b Nr. 6).
- **Sperrpunkte:** A21 im Code erfüllt, Foto da, ungeprüft. A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise. A20 im Code erfüllt, Zwei-App-Fotovergleich fehlt. **Freigabe: nein.**
- **Wichtig, unverändert:** Außer Kamera-Satz (jetzt auch Kern-Darstellung), Ziel-Text und Datenschutz-Manifest gilt alles Neue nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`).
- **Nicht eingemischt, nicht gewertet:** Zweig `origin/claude/konto1-ww-0172` @ `98bdbe44` (WW-0172: UI-Rundgang Foto bis Inserat mit `-qaShutter`, eigenes Ziel `WiederwertUITests`, eigenes Schema). CI-Läufe 48198224121 und 48202713046 auf dem Zweig `success`; Nachweis-Lauf 48202720389 auf `claude/konto1-ww-0172-lauf` @ `9b937122` lief bei Abschluss noch. Betrifft voraussichtlich 5b Nr. 5 (Testqualität) und den Technik-Rundgang der Freigabe.

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt` (Block „Belegfotos der Messlatte“, unverändert), LIESMICH `63eea292`. Lauf **48197847354**, Code `6d940d64`, abgelegt `e411677b` (`qa/privat/Wiederwert-1.enc`, 36,3 MB). Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung unverändert:

| Nr. | Pflichtfoto | Schalter | Hebt im Fall (b) |
| --- | --- | --- | --- |
| 1 | Zustimmung | `privat-beleg-1-zustimmung` | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` (jetzt mit Kern-PR 524: Fläche ab Bedienungshilfe-Größen höchstens 96 pt, scrollbar) | nichts (A17 teilweise; 2b belegt Lücke 5 von 23:38 am Bild) |
| 3 | ganzes Ergebnis | `privat-beleg-3a/3b` | A14, B4.1, B4.3, P1, P12, A7, A13, B4.2 (die letzten drei nur, wenn die Preis-Zeilen sichtbar sind) |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | A6 |
| 6 | Bezahlseite | `privat-beleg-6-bezahlseite` | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | nichts (A19 teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | nichts (A19 teilweise) |

Regel für Fall (b) unverändert: Ein Punkt steigt nur, wenn sein Code-Urteil „erfüllt“ ist und eines der Pflichtfotos genau sein Beleg ist. Kein Pflichtfoto zeigt WW-0167–0171 außer Foto 2b (Kamera-Satz) und mittelbar Foto 5 (Profil-Datenschutztext, falls sichtbar). Ansagen, Zähler und Tafel-Schwelle sind nicht fotografierbar.

## 1b. Nachprüfung der eingemischten Pakete (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| WW-0167 Datenschutz-Texte | ohne „Rückfrage“, mit Mediathek | `Resources/de.lproj/Localizable.strings:954` (`core.consent.details.text`) und `:960` (`core.settings.privacy.body.new`): „Rückfrage“ entfernt; `:960` nennt die Ablage in der Mediathek und beide Knopfnamen („Verkäufe ansehen“, bei „Angebot prüfen“ „Verkaufte Artikel ansehen“). EN gleich. `SOLL.md:210` Kurzfassung angeglichen (Fotos 1 bis 4, keine Rückfrage). Test `Tests/WW0167TexteTests.swift` liest die echten Texte aus dem Bündel | **stimmt.** Rest: `consent.note.ebay` (`de:956`, im Zustimmungsbildschirm über `Sources/Recipe.swift:128`) nennt nur „Verkaufte Artikel ansehen“ – in der neuen Oberfläche heißt der Knopf im Preis-Schritt „Verkäufe ansehen“ (`de:853`) → 5b Nr. 6 |
| WW-0168 Häkchen-Tafel ab 2+2 | Menüpunkt ab 2 Teilen und 2 Börsen, auch vor der Einrichtung | `Sources/BoerseBoard.swift:17-22` (`menuShown`), `Sources/Views/StackView.swift:217-221`; vor der Einrichtung liefert `BoerseSetup.load()` die Vorauswahl des Landes (`Sources/BoerseSetup.swift:72-74`); Tafel hat einen Leer-Zustand (`Views/BoerseBoardSheet.swift:53`, `board.empty`) | **stimmt im Wesentlichen.** Rest: gezählt werden nicht verkaufte Teile (`items.filter { !$0.stage.isSold }`), nicht die tafelfähigen (`BoerseBoard.eligible`: zusätzlich brauchbare Auswertung). Mit zwei Entwürfen ohne brauchbare Auswertung erscheint der Menüpunkt und die Tafel ist leer oder hat ein Teil – gegen die Kaskade „ab 2“. Begründung im Kommentar (`:219`, „ohne Entschlüsseln“) ist nachvollziehbar, der Effekt bleibt → 5b Nr. 6. Test `testStapelNutztDieRegel` ist Wortsuche |
| WW-0169 Einzahl, Mediathek im Assistenten | keine „1 Teile“; Assistent sagt vorab „Mediathek“ | `Sources/Views/BackupView.swift:128-137` (`makeLabel`, `partialNote` mit `.one`-Schlüsseln, `de:1143`, `:1151`); `core.capture.freeLeft` „Gratis: noch %d“, `core.settings.freeLeft.banner` „Gratis erfassen: noch %d“ (`de:838-839`); `boerse.assist.lead` (`de:503`) nennt die Mediathek. Tests rufen die Funktionen auf bzw. lesen das Bündel | **stimmt.** Übrige `%d Teile`-Texte sind `.many`-Schlüssel oder feste Zahlen (Prüfung `grep "%d Teile"`) |
| Kern-PR 524 Kamera-Satz | bei sehr großer Schrift begrenzt und scrollbar | `Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift:268-308`: ab `isAccessibilitySize` `ViewThatFits` mit `ScrollView` in höchstens 96 pt, Text ungekürzt, `.accessibilityElement(children: .combine)`; normale Größen unverändert | **stimmt im Code.** Der Test prüft nur die Regel-Funktion und den Text, nicht die Darstellung; Kern-Tests in keinem gesehenen Lauf ausgeführt (Jobs `skipped`). Der Satz selbst bleibt 282 Zeichen; Bildbeleg ist Foto 2b (ungeprüft) |
| WW-0170 Fehler- und Ablehnungsseite | beide angesagt, mit dem sichtbaren Titel | `Sources/FailureAnnounce.swift:8-17`; `Sources/Views/RootView.swift:224-231` ruft es für jeden `info.reason` und spricht nach 0,8 s (`sayAfterTransition`). Ablehnung: Titel `rejection.title ?? "Dieses Foto passt nicht"` und Tipp = genau, was `PhotoProblemView` zeigt (`Packages/…/ScanFlow.swift:436-443`); Kern ruft `onFailure` bei Ablehnung (`:610-611`). Ohne Zustimmung still (`QuietStates.swift:90-91`). Test `testAblehnungWirdAngesagt` mit Ein-/Ausgabe | **stimmt für Ablehnung; für Analysefehler nur der Titel.** Gesprochen: „Das hat nicht geklappt. “ + App-Satz (z. B. offline: „Für die Auswertung braucht Wiederwert Internet. … Fotografiere das Teil noch einmal, wenn du wieder Verbindung hast.“, `de:378`); sichtbar: Kern-Fehlerbeschreibung („Keine Internetverbindung. Prüfe WLAN … versuche es erneut.“, Kern `de:34`), „Dieser Versuch zählt nicht als Analyse.“ und der Knopf „Noch einmal versuchen“ mit **denselben** Fotos (`ScanFlow.swift:752-764`). Gesprochen wird „fotografiere noch einmal“, sichtbar ist „erneut versuchen“ – Nr. 40 nur teilweise. Die Foto-Qualitätsseite (`ScanFlow.swift:405-412`) bleibt stumm (neu, 5b Nr. 4) |
| WW-0170 Zähler je abgelegtem Teil | zählt erst nach dem Ablegen, mit der Kennung des Teils | `Sources/Views/ItemResultView.swift:1079` `saveOnly()`, dann `:1082` `if newSurface, let id = savedItem?.id { noteHandover(item: id) }`; `saveOnly` setzt `savedItem` synchron (`:1652-1662`); Wegwerf-Kennung nicht mehr gezählt | **Doppelzählung behoben, Symptom bleibt.** `needsSetup` (`Sources/BoerseSetup.swift:60-62`: `handovers >= 2`) läuft in `:1070` **vor** dem Zählen und fragt nicht, ob das aktuelle Teil schon gezählt ist. Ablauf: Teil 1 weitergeben (1), Teil 2 erster Tipp (2; Knopf scrollt bei gewählten/vorgewählten Börsen nur zur Börsen-Karte, `:1084-1089`), Teil 2 zweiter Tipp → `needsSetup` = wahr → Einrichtung am **zweiten** Teil. Gleich im Stapel (`Views/StackView.swift:933-936`). Der Test `testZaehlerJeAbgelegtemTeil` prüft nur die reine Funktion; den Fall „schon gezählt, Summe 2“ prüft er nicht → 5b Nr. 1 |
| WW-0170 „App fehlt“ bei Rückkehr | Hinweis entsteht beim Verlassen; Ansage erst bei Rückkehr | `Sources/ShareFailure.swift:25-27` (`speaksOnReturn: true` nur bei `.appMissing`); `Sources/Views/Quiet.swift:99-103` (`onAppear` → `ReturnSpeech.hold`); `Sources/Views/RootView.swift:183-187` (`scenePhase == .active` → `take` → `sayAfterTransition`); `Sources/Views/SpokenHelp.swift:77-94` (einmal, verfällt nach 15 min). Gilt für alle drei Karten (`ItemResultView.swift:628`, `AfterSharePage.swift:91`, `StackView.swift:627/1089`) | **im Code umgesetzt, Zeitpunkt nicht gesichert.** Die Karte wird erst nach `await PlatformOpening.openOnDevice` gesetzt (`ItemResultView.swift:1174-1175`, `AfterSharePage.swift:163`, `StackView.swift:1082`), also wenn Safari schon vorn ist. Ob SwiftUI `onAppear` im Hintergrund oder erst nach der Rückkehr ausführt – und ob vor oder nach dem `.active`-Wechsel in `RootView` –, ist nicht festgelegt. Fällt `hold` hinter `take`, geht die Ansage jetzt verloren und kommt bei der **nächsten** Rückkehr (bis 15 min, z. B. aus der Vinted-App) unpassend. Erscheint dieselbe Karte ein zweites Mal ohne Neuaufbau, wird nichts gehalten. Der Börsen-Assistent setzt seine Ansage dagegen direkt im Ablauf (`BoerseAssistantView.swift:251`), ohne Umweg über die Ansicht → 5b Nr. 2 |
| WW-0170 kein doppelter Punkt | `Announce.sentences` | `Sources/Views/SpokenHelp.swift:35-41`: schneidet `.!?:;` und Leerraum am Ende aller Teile außer dem letzten ab, verbindet mit „. “; `noticeText` und `BoerseAssistantAnnounce.text` (`BoerseAssistantView.swift:394-395`) nutzen es | **stimmt.** Nebenwirkung: Ein Titel mit „?“ oder „!“ wird zu „.“ (Satzmelodie einer Frage geht verloren). Klein → 5b Nr. 6 |
| WW-0170 Fotos sortieren | Hinweis an Artikel gebunden, mit Nummer | `Sources/PhotoStackNotice.swift:6-9`; `Views/PhotoStackSheet.swift:12-14`, `:48`; `Views/RootView.swift:139-147`; `de:393` mit `%d`. Hinweis verschwindet, sobald der Artikel nicht mehr in der Liste steht, Nummer folgt der Reihenfolge; Test mit `removingWithUndo` | **stimmt (geschlossen).** |
| WW-0170 Doku | Kommentare, `APP.md:40`, `SOLL.md:3/526` | Vier Kommentare auf „beim dritten Weitergeben“; `APP.md:40` mit Ausnahme WW-0079; `SOLL.md:526` „kein Schalter zum Zurückwechseln“; `SOLL.md:3` auf `b5489c06`/23:38; `SOLL.md:46` „im Code; am Gerät unbelegt“ | **weitgehend.** Rest: `SOLL.md:3` nennt `b5489c06`, der Code ist jetzt `6d940d64`; `SOLL.md:46` erwähnt das verbleibende frühe Auslösen nicht; `APP.md` hat keine Zeile zu WW-0168 (Tafel-Schwelle) und WW-0170 (Ansagen) in der Tabelle „Was sich geändert hat“ → 5b Nr. 7 |
| WW-0171 Strom-Weg im Datenblatt-Test | Abfang-Test über `analyzeStreaming` | `Tests/DataSheetTests.swift:275-318`: fängt die Strom-Anfrage ab, Schlüssel genau `app, locale, region, context, images, services, stream`, `context` gleich wie am Stück, `stream` fehlt am Stück; Datenblatt-Zeile `stream` (`APP.md:161`) jetzt erkannt (`:156`, `:264`), Spalte „Vermittler“, Zeitraum „nicht bei Angebot prüfen“; Kommentar zu `mode` berichtigt (`:131-132`) | **stimmt (geschlossen).** Rest klein: Der Test ruft den Kern-Client direkt mit dem App-Zusammenhang auf, nicht den Weg über `ScanFlow` mit eingeschalteter Oberfläche; da beide `AppRecipe.scanConfig(...).context()` nutzen, genügt das nach meiner Lesart für Nr. 11 |
| Kern-PR 526 `-qaShutter` | nur Debug | `QA.swift:47-56` (`#if DEBUG`), `Camera.swift:86-90`, `:209-214`, `CaptureView.swift:141-142` | **stimmt;** Release-Verhalten unverändert. Für die Bewertung ohne Punktwirkung |

## 1c. Befunde der Freigabe-Prüfung (19:56) am Stand `6d940d64`

Nur geänderte Zeilen gegenüber 23:38; alle anderen unverändert (2, 4, 6, 9, 10 geschlossen; 1, 5 teilweise; 7, 12 offen).

| Nr. | Befund | Stand 23:38 → jetzt | Fundstelle |
| --- | --- | --- | --- |
| 3 | Fehlerseite/Ablehnung für VoiceOver stumm | teilweise → **teilweise (weitgehend)**: Ablehnung angesagt, Fehlertitel wie sichtbar; Fehler-Satz weicht ab; Qualitätsseite stumm | `Sources/FailureAnnounce.swift`, `Views/RootView.swift:224-231`; Kern `ScanFlow.swift:405-412` |
| 8 | Profiltext nach WW-0163 | teilweise → **geschlossen** (Kommentare berichtigt) | `Views/OtherViews.swift:345`, `Views/ItemResultView.swift:87`, `Views/StackView.swift:556`, `Views/BoerseSetupView.swift:4` |
| 11 | Sackgasse „Fotos sortieren“ | geschlossen, kleinerer Rest → **geschlossen** | `Sources/PhotoStackNotice.swift` |

## 1. Teil A, Punkt für Punkt

Schema wie 23:38. Geändert gegenüber 23:38: **fett** (nur Begründungen, keine Zahl).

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
| A17 | 1 | 1 | 1 | **„Rückfrage“ aus Zustimmung und Profil entfernt, Mediathek genannt (WW-0167); Strom-Weg im Abfang-Test (WW-0171); Kamera-Satz bei größter Schrift scrollbar (Kern-PR 524).** Bleibt teilweise: Datenschutzseite und App-Store-Angaben (Inhaber, Rechtsfrage laut A17 vorgemerkt); Zustimmungshinweis `consent.note.ebay` nennt einen Knopfnamen, den die neue Oberfläche nicht zeigt (5b Nr. 6); Kamera-Darstellung nur über Foto 2b belegbar (ungeprüft). | `de:954`, `:956`, `:960`; `Tests/DataSheetTests.swift:275-318`; Kern `CaptureView.swift:268-308` |
| A21 ⛔ | 2 | 1 | 2 | Foto 1. | `core.consent.*` |
| A18 | 2 | 1 | 1 | **Doppelzählung behoben (WW-0170); die Einrichtung kann trotzdem beim zweiten Teil kommen, weil `needsSetup` ein schon gezähltes Teil nicht ausnimmt (5b Nr. 1).** Bleibt 2: Die Fragen sind aus dem ersten Weitergeben heraus; der Mangel verschiebt sie um höchstens ein Teil. | `Sources/BoerseSetup.swift:60-62`, `Views/ItemResultView.swift:1070-1082` |
| A19 ⛔ | 1 | 1 | 1 | **Ablehnung angesagt, Fehlertitel wie sichtbar (WW-0170); „App fehlt“ wartet auf die Rückkehr; kein doppelter Punkt; Fotos-sortieren-Hinweis an den Artikel gebunden; Einzahl (WW-0169); Kamera-Satz scrollbar (Kern).** Offen: Sicherung iOS 17 (5b Nr. 3), Qualitätsseite stumm und Fehler-Satz abweichend (5b Nr. 4), Ansage-Zeitpunkt „App fehlt“ ungesichert (5b Nr. 2); nichts davon am Gerät belegt (Stufe 1 ohne Befund „hoch“ nicht geprüft). | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich: `git diff b5489c06 6d940d64 -- Apps/Wiederwert/SOLL.md` betrifft nur Kopf (`:3-4`), Abschnitt 0 (Kaskade-Zeile `:46`), Abschnitt 8 (Kurzfassung `:210`) und Nachtrag N1 (`:526`). Die Kaskade-Zeile steht jetzt auf „im Code; am Gerät unbelegt“ – vertretbar, aber sie verschweigt das verbleibende frühe Auslösen (5b Nr. 1). F8 bleibt Code 2 / gezählt 1 (Sicherung gebaut; Anzeige nach dem Einlesen unter iOS 17 ungesichert, 5b Nr. 3). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 23:38) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Kamera (Kern) | Datenschutz-Satz ab Bedienungshilfe-Größen in begrenzter, scrollbarer Fläche, Text ungekürzt | Darstellung nur per Foto 2b belegbar (ungeprüft) |
| Fehlerseite (Kern) | Titel wie sichtbar gesprochen | Satz danach ist der App-Satz, nicht der sichtbare Kern-Text; sagt „fotografiere noch einmal“, sichtbar ist „Noch einmal versuchen“ mit denselben Fotos (5b Nr. 4) |
| Ablehnungsseite (Kern) | angesagt: sichtbarer Titel und Tipp | – |
| Foto-Qualitätsseite (Kern) | – | **stumm** (nur Vibration); der Kern meldet sie der App nicht (5b Nr. 4) |
| Ergebnis / Übergabe / Stapel-Zeile | „App fehlt“ wird bei der Rückkehr gesprochen | Zeitpunkt hängt am Erscheinen der Karte (5b Nr. 2) |
| Börsen-Assistent | kein doppelter Punkt mehr | – |
| Stapel / Sicherung | Einzahl „1 Teil“ | nach dem Einlesen unter iOS 17 evtl. keine neuen Teile ohne Neustart (5b Nr. 3) |
| Fotos sortieren | Hinweis nennt die Artikel-Nummer und verschwindet mit dem Artikel | – |
| Ganze App | sechs neue Verhaltenstests (WW-0170), zwei Wortsuche-Tests ersetzt | weitere Wortsuche-Tests neu bzw. geblieben (5b Nr. 5) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 10 Lücken der Bewertung von 23:38 UTC

| Nr. 23:38 | Lücke | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Ablehnung stumm; Fehler-Ansage nur per Wortsuche belegt | **teilweise (weitgehend)** | Ablehnung angesagt mit sichtbarem Titel und Tipp (`Sources/FailureAnnounce.swift:14-16`, `Views/RootView.swift:230`); Fehlertitel wie sichtbar (`:11-12`); Verhaltenstests `WW0170LueckenTests.swift:27-42`, Wortsuche `testFehlerseiteWirdAngesagt` entfernt. Rest: Fehler-Satz ≠ sichtbarer Text → neu 5b Nr. 4 |
| 2 | Zähler zählt frisches Teil doppelt | **teilweise** | Zählung nach `saveOnly()` mit `savedItem.id` (`Views/ItemResultView.swift:1079-1082`). Rest: `needsSetup` vor dem Zählen nimmt ein schon gezähltes Teil nicht aus (`BoerseSetup.swift:60-62`, `ItemResultView.swift:1070`, `StackView.swift:933`) → 5b Nr. 1 |
| 3 | Sicherung einlesen, iOS 17 | **offen** | `Views/BackupView.swift` nur Einzahl-Texte geändert (`:29`, `:101`, `:128-137`); `Views/StackView.swift:15` `@Query` ohne Neuaufbau nach dem Einlesen; nur Gerätetest-Punkt `APP.md:55` → 5b Nr. 3 |
| 4 | Datenblatt ohne Strom-Weg, `stream`-Zeile ungeprüft | **geschlossen** | `Tests/DataSheetTests.swift:156`, `:264`, `:275-318`; `APP.md:161`; Nachweis-Lauf 48196914447 |
| 5 | Kamera-Satz bei größter Schrift | **geschlossen im Code** (Kern-PR 524) | `Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift:268-308`; Test `CapturePrivacyLineTests` (in keinem gesehenen Lauf ausgeführt); Bild: Foto 2b ungeprüft |
| 6 | „App fehlt“-Karten sprechen in den App-Wechsel; doppelter Punkt | **teilweise** | doppelter Punkt behoben (`Views/SpokenHelp.swift:35-41`, `BoerseAssistantView.swift:394`); Ansage bei Rückkehr über `ReturnSpeech` (`Quiet.swift:99-103`, `RootView.swift:183-187`), aber an `onAppear` gebunden → 5b Nr. 2 |
| 7 | App-Doku gegen Code | **teilweise (weitgehend)** | berichtigt: `APP.md:40`, `SOLL.md:526`, `SOLL.md:3` (auf 23:38), vier Kommentare. Rest → 5b Nr. 7 |
| 8 | Datenschutz- und Hinweistexte | **teilweise (weitgehend)** | „Rückfrage“ raus (`de:954`, `:960`), Mediathek (`de:503`, `:960`), Einzahl (`de:838-839`, `:1143`, `:1151`), Knopfnamen im Profiltext erklärt. Rest: `consent.note.ebay` `de:956` → 5b Nr. 6 |
| 9 | Tests überwiegend Wortsuche | **teilweise (verbessert)** | WW-0170: sechs Tests mit Ein-/Ausgabe (`WW0170LueckenTests.swift`); zwei Wortsuche-Tests entfernt (`WW0166LueckenTests.swift:37`, `WW0165FreigabeBefundeTests.swift:39`). Neu bzw. geblieben als Wortsuche: `WW0168BoardThresholdTests.swift:17-23`, `WW0123AnnounceOnlyNewTests.swift:16-17`, `WW0165FreigabeBefundeTests.swift:30`, `WW0166LueckenTests.swift:39` (`testBoersenAnsageBeiRueckkehr`). Reihenfolge Ablegen/Zählen/Auslösen im Ergebnis ungetestet → 5b Nr. 5 |
| 10 | Fotos sortieren: Hinweis bleibt nach „Entfernen“ | **geschlossen** | `Sources/PhotoStackNotice.swift:6-9`, `Views/PhotoStackSheet.swift:48`, Test `testHinweisNurSolangeArtikelDa` |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar, außer dem Kern-Teil von Nr. 4. „neu“ = durch die eingemischten Pakete entstanden oder erst jetzt gefunden.

1. **Einrichtung kann weiter beim zweiten Teil kommen (Rest von 23:38 Nr. 2, Ursache neu benannt).** Fundstelle: `Sources/BoerseSetup.swift:60-62` (`needsSetup`: nur `handovers >= asksAtHandover - 1`), Aufruf vor dem Zählen in `Sources/Views/ItemResultView.swift:1070` und `Sources/Views/StackView.swift:933`; Knopf bleibt nach dem Scrollen zur Börsen-Karte stehen (`ItemResultView.swift:1084-1089`); Test `Tests/WW0170LueckenTests.swift:46-53` prüft nur Summe 1. Warum: Kaskade „Voreinstellungen ab dem 3. Inserat“ (`SOLL.md:46`), Nr. 41, Nr. 10 (Test trifft das genannte Verhalten nicht ganz). Vorschlag: `needsSetup(item:)` – fragen nur, wenn das aktuelle Teil noch **nicht** in `handedItemsKey` steht und die Summe ≥ 2 ist; im Ergebnis die Kennung erst nach `saveOnly()` prüfen (Reihenfolge: ablegen, prüfen, zählen). Test: „Teil A, Teil B, Teil B noch einmal → keine Einrichtung; Teil C → Einrichtung“. **S**
2. **„App fehlt“-Ansage hängt am Erscheinen der Karte (neu, WW-0170).** Fundstelle: `Sources/Views/Quiet.swift:99-103` (`onAppear` → `ReturnSpeech.hold`), `Sources/Views/RootView.swift:183-187` (`take` bei `.active`), Karte gesetzt erst nach `await` in `Sources/Views/ItemResultView.swift:1174-1175`, `Sources/Views/AfterSharePage.swift:163`, `Sources/Views/StackView.swift:1082`; Verfall `Sources/Views/SpokenHelp.swift:80` (15 min). Warum: A19 ⛔, Nr. 40 (Ansage zur richtigen Zeit); im ungünstigen Fall verpasst und später unpassend gesprochen. Vorschlag: wie im Börsen-Assistenten die Ansage im Ablauf festhalten – direkt nach `opened == .web` an den drei Stellen `ReturnSpeech.hold(...)` aufrufen, die Karte dort mit `announces: false`; `maxAge` auf wenige Minuten senken; reine Regel „halten, wenn `.web`“ testen. **S**
3. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 19:16).** Fundstelle: `Sources/Views/BackupView.swift:88-105`, `Sources/Views/RootView.swift:31-36`, `Sources/Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19, F8. Vorschlag wie 23:38: Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)`, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; Test für die Regel „wann neu laden“. **S–M**
4. **Fehler-Ansage spricht einen anderen Satz als sichtbar; Foto-Qualitätsseite stumm (Rest von 23:38 Nr. 1, Qualitätsseite neu).** Fundstelle: `Sources/FailureAnnounce.swift:10-13` (Titel + `QuietNotice.failure(error).body`, z. B. `de:378`, `:380`) gegen sichtbar Kern `ScanFlow.swift:752-764` (`errorDescription`, `failure.notCounted`, Knopf „Noch einmal versuchen“); Qualitätsseite `Packages/PhotoCore/Sources/PhotoCore/Capture/ScanFlow.swift:405-412`, ausgelöst `:532-534` ohne `onFailure`. Warum: A19 ⛔, Nr. 40 („was Sehende sehen, hört auch VoiceOver“). Vorschlag: App-Teil – für `.analysis` Titel + `error.errorDescription` + `CoreText.current("failure.notCounted")` sprechen (S). Kern-Teil – Ansage auf Fehler-, Ablehnungs- und Qualitätsseite im Kern für alle Apps (`AccessibilityNotification.Announcement` beim Phasenwechsel), als Kern-Wunsch an den Strang melden. **S** (App) / **S–M** (Kern)
5. **Tests weiter teils Wortsuche; Ablauf im Ergebnis ungetestet (Rest von 23:38 Nr. 9).** Fundstelle: `Tests/WW0168BoardThresholdTests.swift:17-23`, `Tests/WW0123AnnounceOnlyNewTests.swift:16-17`, `Tests/WW0165FreigabeBefundeTests.swift:30`, `Tests/WW0166LueckenTests.swift` (`testBoersenAnsageBeiRueckkehr`); keine Prüfung der Reihenfolge `needsSetup` → `saveOnly` → `noteHandover` (`ItemResultView.swift:1070-1082`). Warum: Nr. 10, Nr. 21. Vorschlag: Ablauf-Regel als reine Funktion herausziehen (`HandoverStep.next(state)`) und mit Ein-/Ausgabe testen; der UI-Rundgang WW-0172 (nicht eingemischt) kann einen Teil abdecken. **M**
6. **Kleinreste Texte und Schwelle (Rest von 23:38 Nr. 8, Teile neu).** Fundstelle: `Resources/de.lproj/Localizable.strings:956` (`consent.note.ebay`: „Verkaufte Artikel ansehen“, neue Oberfläche zeigt „Verkäufe ansehen“, `de:853`; EN entsprechend); `Sources/Views/StackView.swift:219-220` (Menü zählt nicht verkaufte statt tafelfähige Teile, `BoerseBoard.eligible` in `Sources/BoerseBoard.swift:25`); `Sources/Views/SpokenHelp.swift:36` (Fragezeichen am Titelende wird zu Punkt). Warum: A17 („überall gleich“), Kaskade „ab 2“, Nr. 40. Vorschlag: Zustimmungshinweis wie den Profiltext mit beiden Knopfnamen; für das Menü eine billige Zählung „nicht verkauft und `analysisData != nil`“ oder die Tafel-Regel ohne Entschlüsseln; `?`/`!` beim Verbinden behalten (nur `.`, `:`, `;` abschneiden). **S**
7. **Doku hinkt wieder einen Schritt (Rest von 23:38 Nr. 7).** Fundstelle: `SOLL.md:3` (Code-Stand `b5489c06`, Code ist `6d940d64`), `SOLL.md:46` (nennt das frühe Auslösen aus Nr. 1 nicht), `APP.md` Tabelle „Was sich mit der nahen Fassung geändert hat“ (`:36-53`) ohne Zeile zu WW-0168 (Tafel ab 2+2, auch vor der Einrichtung) und WW-0170 (Ansagen bei Fehler/Ablehnung, „App fehlt“ bei Rückkehr). Warum: Nr. 5 (Fassung und Code-Stand), Nr. 10. Vorschlag: Kopf auf `6d940d64` und diese Bewertung; zwei Tabellenzeilen ergänzen; `SOLL.md:46` auf „im Code bis auf Nr. 1“. **S**

Insgesamt: **7 offene Lücken ohne Niels-Bezug** (vorher 10), davon neu: Nr. 2 (ganz), Teile von Nr. 1 (Ursache), Nr. 4 (Qualitätsseite) und Nr. 6 (Schwelle, Fragezeichen). Nur der Kern-Teil von Nr. 4 liegt außerhalb von `Apps/Wiederwert`.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48197847354 (Code `6d940d64`, Ablage `e411677b`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein. Besonders Foto 2b (Kamera-Satz scrollbar, Auslöser sichtbar?), 3 und 8. Damit Fall (b) (66,1). Jedes weitere Einmischen in `Apps/Wiederwert` (z. B. WW-0172) macht die Fotos wieder älter als den Code.
- **Kern-Tests:** `CapturePrivacyLineTests` und `SimulatedShutterTests` einmal in einem Lauf mit Job „Kern-Tests“ ausführen lassen (bisher überall `skipped`).
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben gegen Manifest und neuen Profiltext (Mediathek-Satz); A17-Wortlaute; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Fehler-, Ablehnungs- und Qualitätsseite mit VoiceOver (kommt die Ansage nach 0,8 s, doppelt mit dem Vorlesen der Seite?); „App fehlt“ aus Ergebnis, Übergabe-Seite und Stapel mit Rückkehr aus Safari (kommt die Ansage genau einmal und gleich?); Sicherung einlesen unter iOS 17; Einrichtung beim dritten Teil (zweimal tippen am zweiten Teil); Kamera bei größter Schrift (Satz scrollt, Auslöser sichtbar); Mitschnitt der Strom-Anfrage.
- **Lauf/Geld:** Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `6d940d64` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft) |
| kein offener Sperrpunkt | **nein:** A19 teilweise; A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Bau und Simulator-Tests am inhaltsgleichen Stand grün (48196914447, `a7823bbe`); Datenblatt-Abfang jetzt mit Strom-Weg; Kern-Tests nicht gelaufen; kein Rundgang am Gerät (UI-Rundgang WW-0172 nicht eingemischt) |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich unverändert: Die erste einzureichende Fassung nach Masterplan Nr. 1 („Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster) ist am Code-Stand nicht gebaut; der Store-Entwurf setzt `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `6a79c78a` gelesen (eigener Worktree, `git show`); kein Bau, kein Simulator, kein Gerät. Läufe über die GitHub-Schnittstelle nachgesehen (Kopf-Stand, Job- und Schrittnamen, Ergebnis), nicht ihre Protokolle; Testzahlen 846/853 aus dem Auftrag übernommen. Inhaltsgleichheit der Nachweis-Stände per `git diff --quiet` geprüft. Die Fotos sind verschlüsselt; was sie zeigen, ist aus Schaltern abgeleitet. Aus dem Quelltext abgeleitet und nicht ausgeführt: das frühe Auslösen der Einrichtung (Nr. 1; setzt voraus, dass der Nutzer nach dem Scrollen zur Börsen-Karte den Hauptknopf erneut tippt), die Reihenfolge `onAppear`/`scenePhase` bei „App fehlt“ (Nr. 2; kann am Gerät auch gutmütig ausfallen), ob die Qualitätsseite von VoiceOver beim Erscheinen ohnehin vorgelesen wird (Nr. 4), ob `ViewThatFits` mit `frame(maxHeight: 96)` in der Kamera-Anordnung wie gedacht greift (Lücke 5 von 23:38). Die Doku-Dateien unter `docs/wiederwert/` habe ich nicht erneut gegen den Code geprüft. Zweig `konto1-ww-0172` nur genannt, nicht gelesen.

## Nachtrag 9.12.2026 (Konto 1 Dauerlauf Wiederwert, nach Hinweis der Steuerung, selbst nachgeprüft)

Die Aussage „Kern-Tests liefen in keinem gesehenen Lauf“ ist überholt. Die Kern-Tests liefen auf Nachweis-Zweigen:

- Kern-PR 524 (Kamera-Satz bei sehr großer Schrift): Lauf 48192849148, Zweig `claude/konto1-kern-xxl-lauf` @ `a621577d`, Job „Kern-Tests“ grün (89 Tests, 0 Fehler). Der Stand enthält `Packages/PhotoCore/Tests/PhotoCoreTests/CapturePrivacyLineTests.swift` (3 Tests); einzeln im Log nicht sichtbar, weil die CI nur die letzten 80 Zeilen der Ausgabe behält.
- Kern-PR 526 (QA-Auslöser): Lauf 48195085328, Zweig `claude/konto1-kern-qa-ausloeser-lauf` @ `b0d944f5`, „Kern-Tests“ und „App bauen (Wiederwert)“ grün; `SimulatedShutterTests` beide Tests im Log „passed“.

Damit sind 524 und 526 nachgewiesen. An den Punktzahlen ändert das nichts (sie hingen nicht daran).
