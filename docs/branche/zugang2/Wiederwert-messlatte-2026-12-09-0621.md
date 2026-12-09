# Wiederwert gegen die Messlatte – Neubewertung 9.12.2026 (06:21 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, zuletzt geändert in `28be1a90`, seit 04:45 unverändert; Freigaberegel Nr. 11 aus Fassung 3.1 gilt weiter), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, `docs/SCHLEIFE.md` und `Apps/Wiederwert/SOLL.md` am Code-Stand. Geprüft wurde der Code-Stand **`b189c52c`** (PR 552, WW-0179) samt PR 549 (`d4843c49`, WW-0178), Ordner `Apps/Wiederwert` und `Packages/PhotoCore`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 04:45 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0445.md`, Stand `2607225c`).

Seitdem auf `e4wcma` eingemischt: `d4843c49` (PR 549, WW-0178), `b189c52c` (PR 552, WW-0179), `e89fddca` (Foto-Ablage), `465e4482` (PR 554, LIESMICH, nur Doku). `git diff --stat 2607225c b189c52c -- Apps/Wiederwert`: 12 Dateien (7 Quelldateien inkl. neuer `Sources/BoerseDirect.swift`, 2 Übersetzungsdateien, 2 neue Testdateien, 1 UI-Test, `SOLL.md`), **keine im Kern, keine im Vermittler**, `APP.md` **nicht** angefasst. `git log -1 -- Apps/Wiederwert` auf `e4wcma` = `b189c52c`. Ich habe nur gelesen (`git show`, eigener Worktree am Stand `b189c52c`, danach entfernt), nichts gebaut, nichts am Gerät gesehen. Läufe über die GitHub-Schnittstelle (`gh run view`, `--log`) nachgesehen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `b189c52c`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48238294760 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** WW-0178 schließt den Fehler „falsches ‚schon eingestellt‘“ von 04:45 (5b Nr. 1) im Kern; der Vorbehalt bei A15 („sonst im Code auf 1“) entfällt. WW-0179 bringt die Übergabe vom Ergebnis bis zur Einstell-Hilfe der Börse ab dem zweiten Teil auf **einen Tipp** (im Simulator belegt). Kein Punkt steigt: die betroffenen Punkte (A15, P4, V1) stehen im Code schon auf 2 bzw. hängen gezählt am Gerät (W-12), an echter Auswertung, an der Übergabe **in** die Börse und am Foto-Prüfvermerk. A19 bleibt im Code 1 (Sicherung iOS 17 unverändert offen).
- **Kein Punkt sinkt.** Zwei neue Mängel aus WW-0179 und ein fortbestehender Widerspruch aus WW-0178 (5b Nr. 1, 2, 6, 7) treffen keinen gezählten Punkt unmittelbar; Nr. 1 und Nr. 2 sind aber für Nutzer sichtbar (falsche Börse, widersprüchliche Anzeige) und sollten vor dem nächsten Freigabe-Rundgang behoben sein.
- **Belegfotos: gültig nach Zeit-Regel.** Fotolauf **48238294760** (Workflow „Bildschirmfotos“, Zweig `e4wcma`, Kopf `b189c52c`, gestartet 05:44:20 UTC, alle 7 Jobs `success`), abgelegt mit `e89fddca` (06:21:08 UTC) in `qa/privat/Wiederwert-1.enc`; LIESMICH nennt Lauf, Stand und Ablage (PR 554, laut Schnittstelle um 06:22:47 UTC in `e4wcma` eingemischt, `465e4482`). `b189c52c` ist der letzte App-Code-Stand. **Inhalt ungeprüft** (verschlüsselt, alle acht Zeilen „offen“). Fall (b) braucht nur den Prüfvermerk von Zugang 2.
- **Bau und Tests (selbst in den Protokollen gelesen):**
  - PR 549: Lauf **48231733904** (Versuch 1) auf `claude/konto1-ww-0178-lauf` @ `0de55b08`; `git diff --stat 0de55b08 d4843c49 -- Apps/Wiederwert Packages proxy` = nur `project.yml` (2 Zeilen: UI-Ziel im normalen Schema) → inhaltsgleich. „TEST SUCCEEDED“; QA-TIPPS Erststart 7/8, ZweitesTeil 3/4, Tafel 3/3, UebergabeBoerse 2/2.
  - PR 552: Lauf **48234473293 Versuch 2** auf `claude/konto1-ww-0179-lauf` @ `993ecc6b`; Unterschied zu `b189c52c` wieder nur diese 2 Zeilen → **inhaltsgleich mit dem letzten Stand**. „TEST SUCCEEDED“, „Executed 4 tests, with 0 failures“ (UI-Ziel); QA-TIPPS Erststart 7/8, ZweitesTeil 3/4, Tafel 3/3, **ErsteUebergabe 2/2, UebergabeBoerse 1/1, AndereBoerse 1/1**. Versuch 1 brach laut Auftrag am Simulator-Start ab; die UI-Laufzeit stieg von 202 s (PR 549) auf 371 s. Beides ist kein Codefehler, zeigt aber, dass der Nachweis-Lauf wackeln kann.
  - Unit-Test-Anzahl steht weiter nicht im Protokoll (nur das Ende des Laufs); grün ja, weil „TEST SUCCEEDED“ für das ganze Schema gilt.
  - Entscheidung der Steuerung (UI-Rundgänge im Nachweis-Lauf jedes Pakets, das App-Abläufe ändert): für WW-0178 und WW-0179 eingehalten.
- **Messlatte Nr. 33 „Übergabe mit einem Tipper“: im Simulator teilweise belegt** (Einzelheiten Abschnitt 1e). Belegt: ab dem zweiten Teil führt *ein* Tipp („Inserat weitergeben“) vom Ergebnis in die Einstell-Hilfe der zuletzt benutzten Börse; „Andere Börse wählen“ ist dort und führt mit einem Tipp zurück. Nicht belegt: Übergabe **an die Börse selbst** (der Hauptknopf „Titel kopieren und Kleinanzeigen öffnen“ ist ein zweiter Tipp und wird im Rundgang nicht gedrückt), erstes Teil weiter 2 Tipps, Gerät, echte Auswertung, Zeit gegen einen KI-Chat.
- **Von den 5 Lücken von 04:45 (5b): 1 geschlossen** (Nr. 1 falsches „schon da“, mit Restwiderspruch → neue 5b Nr. 2), **2 teilweise** (Nr. 3 UI-Rundgänge – „Fertig“-Prüfung geschlossen; Nr. 5 Doku), **2 offen** (Nr. 2 Sicherung iOS 17; Nr. 4 Wortsuch-Tests – Behebung liegt nur auf dem nicht eingemischten Zweig `claude/konto1-ww-0181`). Einzelheiten 5a.
- **Neu gefunden (eigene Prüfung der neuen Änderungen):**
  1. **Direktes Öffnen fragt nicht, ob das Teil bei dieser Börse schon eingestellt ist, und „zuletzt benutzt“ setzt jede Einstell-Hilfe, auch die Tafel.** `Sources/BoerseDirect.swift:12-17` entscheidet nur aus `chosen` und `last`; `Sources/Views/ItemResultView.swift:1103` gibt das Teil nicht mit. `BoerseDirect.remember` steht im `onAppear` **jeder** Einstell-Hilfe (`Sources/Views/BoerseAssistantView.swift:196`) – auch aus dem Stapel (`BoerseAssistantView.swift:37`, Karte im Teil) und aus jedem Schritt der Häkchen-Tafel (`Views/BoerseBoardSheet.swift:121-123`, `.id(queue[position])` erzeugt je Schritt eine neue Ansicht). Folgen: (a) Ergebnis, „Inserat weitergeben“ → Kleinanzeigen, dort abgehakt, zurück, noch einmal „Inserat weitergeben“, um Vinted zu machen → es öffnet **wieder Kleinanzeigen** (schon erledigt); man braucht „Andere Börse wählen“. (b) Nach einem Tafel-Durchgang ist „zuletzt benutzt“ die letzte Börse der festen Tafel-Reihenfolge, nicht die Wahl der Person; das nächste neue Teil öffnet dann diese Börse direkt. Beides aus dem Quelltext abgeleitet, nicht ausgeführt. → 5b Nr. 1.
  2. **„Ist online? Ja“ und das Häkchen „eingestellt“ sind zwei verschiedene Vermerke; Tafel und Karte widersprechen sich.** `markOnline(_:on:context:)` (`Sources/Views/StackView.swift:1216-1220`) schreibt nur die Anzeige (`recordListed`), nicht `listedBoersenRaw`. Die Tafel fragt `isAlreadyOn` (Anzeige zählt → „Vinted: schon eingestellt“), die Börsen-Karte im Ergebnis und im Stapel fragt `isListed(on:)` (`BoerseAssistantView.swift:54`, Zeile zeigt „offen“), ebenso der Schalter „Bei Vinted eingestellt“ (`:171`) und der Hauptknopf (`:125`, bietet weiter „Titel kopieren und Vinted öffnen“ an). Die App sagt damit an zwei Stellen Gegensätzliches über dasselbe Teil. Vorher (04:45) bestand derselbe Widerspruch über die `marketplace`-Regel; WW-0178 hat ihn nicht aufgelöst. Dazu ein Randfall Altbestand: ein vor WW-0178 über „Ist online? Ja“ als online markiertes Teil (nur `stage` + `marketplace`) verliert sein „schon da“, sobald es bei einer anderen Börse abgehakt wird (`Sources/BoerseBoard.swift:91-92`, `noRecord` wird falsch) → Tafel wählt es für die alte Plattform wieder vor. → 5b Nr. 2.
  3. **`@MainActor` und Doc-Kommentar verrutscht.** `Sources/Views/StackView.swift:1211-1222`: Der alte Kommentar „Teil als online markieren …“ und `@MainActor` stehen jetzt vor der **neuen** Funktion `markOnline(_:on:context:now:)`; die alte `markOnline(_:context:)` (`:1222`), die u. a. `Task { Reminders … }` startet und vom Assistenten aufgerufen wird (`BoerseAssistantView.swift:297`), ist dadurch nicht mehr an den Hauptstrang gebunden. Mit `SWIFT_VERSION 5.0` (`project.yml:17`) und `Haptics` ohne Akteur baut es; heute rufen nur Ansichten (Hauptstrang) sie auf, also keine sichtbare Wirkung. Klein, aber ein stiller Rückschritt. → 5b Nr. 7.
  4. **VoiceOver nach dem direkten Öffnen: Ansage doppelt zum Titel, Rückweg ohne Ansage.** `ItemResultView.swift:1105` sagt nach festen 0,8 s (`Views/SpokenHelp.swift:20-25`) „Einstell-Hilfe für Kleinanzeigen geöffnet.“; dieselbe Seite meldet VoiceOver beim Wechsel ohnehin mit Titel „Kleinanzeigen“ und der Überschrift „Bei Kleinanzeigen einstellen“ (`BoerseAssistantView.swift:128-131`). Die Ansage bringt keine neue Information (z. B. dass eine andere Börse mit „Andere Börse wählen“ geht) und kann das Vorlesen der Überschrift unterbrechen. „Andere Börse wählen“ (`ItemResultView.swift:220-223`) springt zurück und rollt nach 0,4 s zur Karte, ohne Ansage und ohne Fokus auf die Karte. Am Gerät nicht geprüft. → 5b Nr. 6.
  5. **Leere Seite bei `savedItem == nil`: kein Befund.** `directBoerse` wird nur gesetzt, wenn `savedItem != nil` (`ItemResultView.swift:1098-1099`); `savedItem = nil` setzt nur `undoHandover` (`:1207`), dessen Knopf im Ergebnis liegt und hinter der geöffneten Einstell-Hilfe nicht erreichbar ist. Das `if let savedItem` im Ziel (`:216`) würde schlimmstenfalls eine leere Seite mit Zurück-Knopf zeigen; ein Weg dahin ist im Code nicht zu sehen.
  6. **Rundgang „Andere Börse“ prüft weich.** `UITests/HauptwegeUITests.swift:138-139` wartet nur auf das **Vorhandensein** einer Zeile „Vinted … offen“ (`waitForExistence`); in einer `ScrollView` existiert die Zeile auch ohne Hinrollen. Belegt ist damit der Rücksprung ins Ergebnis, nicht dass die Karte sichtbar wird (`isHittable` würde das prüfen). Teil von 5b Nr. 4.
- **Sperrpunkte:** A21 im Code erfüllt, Wortlaut nur per Foto (ungeprüft). A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise (Sicherung iOS 17, nichts am Gerät). A1 im Code erfüllt, echte Auswertung fehlt. A4: Bezahlseite in keinem Rundgang, „Rundgang nach Schließen“ fehlt. A20 im Code erfüllt, Zwei-App-Fotovergleich fehlt. **Freigabe: nein.**
- **Wichtig, unverändert:** Alles Neue gilt nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`). `BoerseDirect.target` ist zusätzlich an `surfaceOn` gebunden (`BoerseDirect.swift:13`). Alle Rundgänge starten mit `-newSurface YES`.
- **Nicht eingemischt, nicht gewertet:** `origin/claude/konto1-ww-0181` (2 Commits über `e4wcma`: `fe0bf9fc` WW-0180 Wortsuch-Tests durch Verhaltens-Tests ersetzt, `0f0de18a` WW-0181 Bedienhilfen-Prüfung im Simulator mit `performAccessibilityAudit` hell/dunkel/größte Schrift und Beenden während der Auswertung; 10 Dateien, u. a. neues `UITests/BedienhilfenUITests.swift`). Lauf läuft. Erst nach Einmischen und grünem Nachweis-Lauf zu werten; es würde 5b Nr. 5 schließen und Teile von A19/Nr. 10 im Simulator belegen. Jedes Einmischen macht die Fotos von 48238294760 wieder älter als den Code.

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt` (unverändert), LIESMICH `465e4482`. Lauf **48238294760**, Code `b189c52c`, abgelegt `e89fddca` (`qa/privat/Wiederwert-1.enc`, 36,3 MB). Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung unverändert:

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

Kein Pflichtfoto zeigt WW-0178/0179. Die Rundgang-Bilder (`privat-boerse-hilfe-direkt`, `privat-tafel-einrichtung` u. a., Anhänge im Testergebnis) sind **nicht** abgelegt und zählen nicht als Belegfotos.

## 1b. Nachprüfung der eingemischten Pakete (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| WW-0178 `isAlreadyOn` nur bei echtem Vermerk | „schon da“ nicht mehr über `marketplace` | `Sources/BoerseBoard.swift:88-93`: `marketplace`-Regel nur noch, wenn weder Häkchen noch Anzeige vermerkt ist (`noRecord`, `:91`). Test `Tests/WW0178SchonDaTests.swift:13-23` deckt genau den Fall von 04:45 ab (Häkchen Kleinanzeigen, `marketplace = "vinted"` → Vinted nicht „da“, Tafel wählt Vinted vor) | **stimmt.** Altbestand-Randfall und Häkchen/Anzeige-Widerspruch bleiben (Befund 2) |
| WW-0178 `markOnline(_:on:context:)` hält Anzeige fest | „Ist online? Ja“ vermerkt die Plattform | `Sources/Views/StackView.swift:1216-1220` (Plattform setzen, `recordListed`, dann alte Funktion); Aufrufer `ItemResultView.swift:270`, `:578`, `StackView.swift:968`. Alle drei `ListingPlatform`-Werte haben eine gleichnamige `Boerse.ID` (`Selling.swift:205`, `Boerse.swift:101`) | **stimmt.** Der 04:45 befürchtete zweite Weg (Ergebnis-Plattform ≠ benutzte Börse) ist praktisch zu: „Ist online?“ fragt das Ergebnis nur nach dem Teilen-Menü (`handedOver` nur in `handOver()`, `:1171`), und dort ist `platform` die geteilte Plattform. Verrutschtes `@MainActor` (Befund 3); Test `:33-42` ruft die Funktion nicht auf, sondern stellt sie nach |
| WW-0178 Rundgang erkennt Einrichtung am Titel | statt beliebigem „Fertig“ | `UITests/HauptwegeUITests.swift:79-80` wartet auf „Wo stellst du ein?“ (= `boerse.setup.title`, `de.lproj:463`), erst dann „Fertig“ | **stimmt**, 04:45 Befund 3 geschlossen |
| WW-0179 Übergabe in einem Tipp | „Inserat weitergeben“ öffnet die Einstell-Hilfe direkt bei genau einer gewählten oder zuletzt benutzten Börse | `Sources/BoerseDirect.swift:12-17`, `ItemResultView.swift:1102-1107`, Ziel `:215-226`; Regel-Test `Tests/WW0179BoerseDirectTests.swift:6-15` | **stimmt** für die Regel; „zuletzt benutzt“ wird zu breit gesetzt und Teile-Stand nicht beachtet (Befund 1) |
| WW-0179 „Andere Börse wählen“ | ein Tipp zurück zur Karte | `BoerseAssistantView.swift:99`, `:137-140` (nur bei direktem Öffnen), `ItemResultView.swift:220-223` | **stimmt**; Rundgang-Prüfung weich (Befund 6), keine Ansage (Befund 4) |
| WW-0179 Ansage | VoiceOver hört, welche Hilfe offen ist | `ItemResultView.swift:1105`, Text `boerse.assist.opened` DE/EN | **vorhanden**, aber doppelt zum Titel (Befund 4) |
| WW-0179 Löschen | „Alle Daten löschen“ vergisst die Börse | `Sources/BoerseSetup.swift:100`, Test `WW0179BoerseDirectTests.swift:17-27` | **stimmt** |
| Doku | SOLL §11 | `SOLL.md:3-4` Kopf auf `2607225c`/04:45; `SOLL.md:270-271` Erststart 7 und Tafel 3 ergänzt | **teilweise:** Kopf zwei App-Commits zurück; Zeile `SOLL.md:269` steht weiter auf „2 (Messlatte: 1)“; `APP.md` gar nicht nachgezogen (5b Nr. 8) |

## 1d. Was die UI-Rundgänge belegen und was nicht

Gegenüber 04:45 neu belegt (Simulator, Debug-Bau, Lauf 48234473293 Versuch 2, inhaltsgleich mit `b189c52c`): **zweites Teil vom Ergebnis bis zur Einstell-Hilfe in 1 Tipp** (UebergabeBoerse 1/1, Grenze jetzt 1); **erstes Teil 2 Tipps** (ErsteUebergabe 2/2); **„Andere Börse wählen“ sichtbar und 1 Tipp zurück** (AndereBoerse 1/1, nur Vorhandensein geprüft); **Einrichtung beim dritten Teil am Seitentitel erkannt** (Lauf 48231733904 und 48234473293). Weiter nicht belegt: echte Auswertung (überall Beispiel-Ergebnis), Übergabe **in** die Börse (Hauptknopf der Einstell-Hilfe, Wechsel in Safari/Börsen-App), Bezahlseite, Gerät, VoiceOver, größte Schrift, iOS 17, Zeit gegen einen KI-Chat; Tafel-Schritt „Inserate erstellen“; Tafel mit einem schon bei einer Börse abgehakten Teil; zweites „Inserat weitergeben“ am selben Teil (Befund 1).

## 1e. Messlatte Nr. 33 „Übergabe mit einem Tipper“ – Stand

Nr. 33 verlangt: Ergebnis geht **mit einem Tipper dorthin, wo es gebraucht wird** (hier: die Börse); für Wiederwert ausdrücklich „ein Knopf erstellt den Anzeigentext, ein Knopf übergibt an die Plattform“; dazu Zeit gegen einen neuen KI-Chat, „klar schneller“.

| Teil von Nr. 33 | Stand | Beleg |
| --- | --- | --- |
| ein Tipp vom Ergebnis in Wiederwerts Einstell-Hilfe (zweites und jedes weitere Teil) | **im Simulator belegt** | QA-TIPPS UebergabeBoerse 1/1 (Lauf 48234473293/2), `HauptwegeUITests.swift:125-133` |
| erstes Teil | 2 Tipps (Börse auf der Karte wählen), gewollt so | ErsteUebergabe 2/2 |
| „ein Knopf übergibt an die Plattform“ | **im Code ja, nicht belegt:** Hauptknopf „Titel kopieren und Kleinanzeigen öffnen“ (`BoerseAssistant.swift:169-174`, `.copyAndOpen` bei erstem Feld) ist der zweite Tipp nach „Inserat weitergeben“; Beschreibung, Preis usw. folgen Feld für Feld mit Rückkehr in die App. Liest man „Inserat weitergeben“ als „Knopf erstellt den Anzeigentext“, entspricht der Ablauf dem Zielweg der Messlatte wörtlich – aber der Rundgang drückt den zweiten Knopf nicht und prüft keinen App-Wechsel | `HauptwegeUITests.swift:129-133` endet in der App |
| „Plattform vorausgewählt, nichts zweimal gefragt“ | im Code ja (`chosen`/`last`); Mangel: Teile-Stand nicht beachtet, „zuletzt“ auch aus Tafel/Stapel (5b Nr. 1) | `BoerseDirect.swift:12-17` |
| Zeit gegen KI-Chat | **nicht gemessen** | `SOLL.md` Abschnitt 11 |
| Gerät | **nicht geprüft** (W-12-Tabelle leer) | `APP.md:50` |

**Urteil:** Der Tipp-Teil der Übergabe ist im Simulator bis in die App-eigene Einstell-Hilfe belegt; **zur vollen Wertung fehlen** (1) der Rundgang bis in die Börse (Hauptknopf drücken, Wechsel nach Safari/zur Börsen-App prüfen, z. B. `XCUIApplication(bundleIdentifier: "com.apple.mobilesafari").wait(for: .runningForeground, timeout:)`), (2) die Behebung von 5b Nr. 1 (sonst öffnet der eine Tipp unter Umständen die falsche Börse), (3) Gerätetest W-12 mit echter Börsen-App (übernimmt sie Foto und Text?), (4) die Zeitmessung gegen einen neuen KI-Chat mit echter Auswertung. Punkte bewegt das nicht (Nr. 33 hat keine eigene Punktzeile; berührt A16/P4/V1, alle gerätegebunden).

## 1. Teil A, Punkt für Punkt

Schema wie 04:45. Keine Zahl geändert; geänderte Begründungen **fett**.

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert: Erststart im Simulator 7 Tipps ohne Kauf; Beispiel- statt echtes Ergebnis. | `Sources/Recipe.swift:47`, Lauf 48234473293/2 |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | Bezahlseite in keinem Rundgang; Preis in App Store Connect (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:49-50` |
| A6 | 2 | 1 | 2 | Foto 5. | Kern `CoreSettingsView.swift` |
| A7 | 2 | 1 | 2 | (b) nur, wenn Foto 3 die Zeile zeigt. | `Sources/PriceChoice.swift` |
| A8 | 2 | 1 | 1 | Unverändert. | `Sources/Selling.swift` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md` Abschnitt 3 |
| A10 | 2 | 1 | 1 | Testfoto-Lauf am Stand fehlt. | Kern `ScanFlow.swift` |
| A11 | 2 | 1 | 2 | Foto 4. | `Sources/FactPick.swift` |
| A12 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/ResultPreselect.swift` |
| A13 | 2 | 1 | 2 | (b) nur mit Foto 3. | `Sources/PriceChoice.swift` |
| A14 | 2 | 1 | 2 | Foto 3. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | **Fehler von 04:45 behoben (`BoerseBoard.swift:88-93`, Test `WW0178SchonDaTests.swift`); Vorbehalt entfällt. Restwiderspruch Tafel ↔ Karte nach „Ist online? Ja“ (5b Nr. 2) senkt nicht, ist aber vor dem Freigabe-Rundgang zu beheben.** | `Sources/BoerseBoard.swift:88-93` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | Datenschutzseite, App-Store-Angaben beim Inhaber. | Kern `CaptureView.swift` |
| A21 ⛔ | 2 | 1 | 2 | Reihenfolge im Erststart belegt; Wortlaut nur per Foto 1 (ungeprüft). | `core.consent.*`, Lauf 48234473293/2 |
| A18 | 2 | 1 | 1 | **Einrichtung beim dritten Teil jetzt am Seitentitel erkannt (`HauptwegeUITests.swift:79-80`).** Gezählt 1: „Ergebnis nutzt die Antworten“ unbelegt, Gerät unbelegt. | `Sources/BoerseSetup.swift` |
| A19 ⛔ | 1 | 1 | 1 | Sicherung iOS 17 offen (5b Nr. 3); nichts am Gerät; **neue Ansage nach direktem Öffnen ungeprüft (5b Nr. 6).** | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich (`git diff 2607225c b189c52c -- Apps/Wiederwert/SOLL.md`: nur Kopf und zwei Zeilen in Abschnitt 11). P4 („am iPhone ungeprüft“, `SOLL.md:165`) und V1 („Übergabe am iPhone ungeprüft“, `:185`) hängen am Gerätetest W-12; der Ein-Tipp-Weg im Simulator ändert daran nichts. F8 Code 2 / gezählt 1 (Sicherung iOS 17). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 04:45) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Häkchen-Tafel | „Schon eingestellt“ nur noch bei echtem Vermerk; VoiceOver liest keine falsche Börse mehr vor | nach „Ist online? Ja“ sagt die Tafel „schon eingestellt“, die Karte „offen“ (5b Nr. 2) |
| Einstell-Hilfe (direkt) | Ansage „Einstell-Hilfe für … geöffnet.“; „Andere Börse wählen“ als Textknopf mit Symbol | Ansage doppelt zum Titel, nennt den Weg zu anderen Börsen nicht; Rückweg ohne Ansage/Fokus; Gerät unbelegt (5b Nr. 6) |
| Börsen-Einrichtung | im Rundgang am Titel erkannt | Gerät, VoiceOver unbelegt |
| Stapel / Sicherung | – | iOS 17: neue Teile evtl. erst nach Neustart (5b Nr. 3) |
| Ganze App | Nachweis-Lauf bei jedem App-Paket eingehalten | Bedienhilfen-Prüfung im Simulator nur auf nicht eingemischtem Zweig (WW-0181) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 5 Lücken der Bewertung von 04:45 UTC

| Nr. 04:45 | Lücke | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Tafel meldet „schon eingestellt“ bei falscher Börse | **geschlossen** (Rest → 5b Nr. 2) | `Sources/BoerseBoard.swift:91-92` (`noRecord`), `Sources/Views/StackView.swift:1216-1220` (`markOnline(_:on:)` mit `recordListed`), Aufrufer `ItemResultView.swift:270`, `:578`, `StackView.swift:968`; Test `Tests/WW0178SchonDaTests.swift:13-23`. Zweiter Weg von 04:45 praktisch zu (siehe 1b). Offen: Häkchen ≠ Anzeige, Altbestand-Randfall |
| 2 | Sicherung einlesen, iOS 17 | **offen** | `git diff 2607225c b189c52c -- Sources/Views/BackupView.swift Sources/Views/RootView.swift` leer; `StackView.swift` nur `markOnline`-Zeilen; `@Query` weiter direkt in `StackView.swift:15` ohne `.id(listGeneration)` → 5b Nr. 3 |
| 3 | UI-Rundgänge: Übergabe endet in der App, Anhänge nicht abgelegt, „Fertig“ weich, Tafel ohne abgehaktes Teil | **teilweise** | (b) „Fertig“: **geschlossen** (`HauptwegeUITests.swift:79-80`). (a) Übergabe endet jetzt direkt in der Einstell-Hilfe (`:129-133`), aber weiter in der App: **offen**. (c) Tafel mit einem schon abgehakten Teil: nur Einzeltest (`WW0178SchonDaTests.swift:13-23`), kein Rundgang: **offen**. (d) Anhänge `privat-*` ablegen: **offen** (LIESMICH nennt nur Pflichtfotos) → 5b Nr. 4 |
| 4 | Tests teils Wortsuche | **offen auf `e4wcma`** | `git diff --stat 2607225c b189c52c -- Apps/Wiederwert/Tests` = nur zwei neue Dateien; die vier Wortsuchen unverändert (`Tests/WW0168BoardThresholdTests.swift:17-23`, `Tests/WW0123AnnounceOnlyNewTests.swift:12-18`, `Tests/WW0165FreigabeBefundeTests.swift:28-30`, `Tests/WW0166LueckenTests.swift:39-42`). Behebung WW-0180 liegt auf `claude/konto1-ww-0181`, nicht eingemischt → 5b Nr. 5 |
| 5 | Doku hinkt | **teilweise** | erledigt: `SOLL.md:270-271` (Erststart 7, Tafel 3). Offen bzw. neu veraltet: `SOLL.md:3-4`, `:269`, `APP.md:40`, `:54`, `:58`, `:59` → 5b Nr. 8 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar, ohne den Kern zu ändern, und alle ohne Mac (Bau und Tests in der CI), ohne Gerät und ohne Inhaber – außer der letzten Bestätigung am Gerät bei Nr. 3 und Nr. 6. „neu“ = durch die eingemischten Pakete entstanden.

1. **Direktes Öffnen: öffnet auch eine Börse, bei der das Teil schon eingestellt ist; „zuletzt benutzt“ wird von jeder Einstell-Hilfe gesetzt, auch von der Tafel (neu, WW-0179).** Fundstelle: `Sources/BoerseDirect.swift:12-17` (Regel ohne Teil), `Sources/Views/ItemResultView.swift:1103` (Aufruf ohne `savedItem`), `Sources/Views/BoerseAssistantView.swift:196` (`remember` im `onAppear` jeder Hilfe), Aufrufer `BoerseAssistantView.swift:37` (Karte, auch im Stapel) und `Sources/Views/BoerseBoardSheet.swift:121-123` (jeder Tafel-Schritt). Warum: Nr. 33 (der eine Tipp soll dorthin führen, wo das Ergebnis gebraucht wird; zweites „Inserat weitergeben“ am selben Teil landet wieder bei der erledigten Börse), Nr. 33 „nichts zweimal fragen“ (nach der Tafel bestimmt deren feste Reihenfolge die Börse, nicht die Person), Masterplan Kaskade. Vorschlag: `target(chosen:last:done:)` mit `done = chosen.filter { item.isAlreadyOn($0) }`; offene Börsen zuerst, bei genau einer offenen diese, bei keiner oder mehreren ohne passende `last` die Karte; `remember` nur bei bewusster Wahl (Zeile der Karte, Hauptknopf „… öffnen“), nicht im `onAppear` und nicht aus der Tafel (`BoerseAssistantView` z. B. Parameter `remembersChoice`). Tests: „Kleinanzeigen abgehakt, chosen [K, V], last K → V“; „Tafel-Durchgang ändert `last` nicht“. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
2. **„Ist online? Ja“ vermerkt nur die Anzeige, nicht das Häkchen: Tafel sagt „schon eingestellt“, Karte und Einstell-Hilfe sagen „offen“; Altbestand-Randfall (Rest von 04:45 Nr. 1).** Fundstelle: `Sources/Views/StackView.swift:1216-1220` (nur `recordListed`), `Sources/Views/BoerseAssistantView.swift:54` (Kartenzeile `isListed`), `:125` (Hauptknopf `listed: item.isListed`), `:171` (Schalter), gegen `Sources/BoerseBoard.swift:88-93` (`isAlreadyOn`); Randfall `BoerseBoard.swift:91-92` (`noRecord` kippt beim ersten Häkchen einer anderen Börse, altes „online“ über `marketplace` geht verloren). Warum: Nr. 40 Vertrauen (zwei gegensätzliche Aussagen zum selben Teil), A15, Doppel-Inserat-Einladung bleibt über die Karte. Vorschlag: eine Wahrheit – in `markOnline(_:on:)` zusätzlich `listedBoersenRaw = BoerseListed.setting(…, id, listed: true)` oder Karte/Schalter/Hauptknopf auf `isAlreadyOn` umstellen; Altbestand einmalig beim Start überführen (Teil mit `stage >= .listed`, `listings` leer → Anzeige bei `marketplace` vermerken). Test: nach `markOnline(on: .vinted)` gilt `isListed(on: .vinted) == isAlreadyOn(.vinted)`. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
3. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 19:16).** Fundstelle: `Sources/Views/BackupView.swift:88-105`, `Sources/Views/RootView.swift:31-36`, `Sources/Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19 ⛔, F8. Vorschlag wie zuvor: Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)`, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; Test für die Regel „wann neu laden“; kurzer UI-Weg „Sicherung einlesen → Stapel“ auf einem iOS-17-Simulator. **S–M** – Code ohne Mac/Gerät/Inhaber lösbar (CI); letzte Bestätigung am Gerät.
4. **UI-Rundgänge: Übergabe endet in der App, „Andere Börse“ nur auf Vorhandensein geprüft, Tafel ohne abgehaktes Teil, Anhänge nicht abgelegt (Rest von 04:45 Nr. 3).** Fundstelle: `UITests/HauptwegeUITests.swift:129-133` (Ziel ist die Einstell-Hilfe, Hauptknopf wird nicht gedrückt), `:138-139` (`waitForExistence` statt `isHittable`), Tafel-Weg `:60-100` ohne abgehaktes Teil; keine Ablage der `privat-*`-Anhänge. Warum: Nr. 11 (Technik-Rundgang am selben Stand), Nr. 33 (Übergabe an die Börse), A1 ⛔/A4 ⛔. Vorschlag: (a) im zweiten Teil den Hauptknopf „Titel kopieren und Kleinanzeigen öffnen“ drücken und den Wechsel nach Safari prüfen, danach Rückkehr; (b) `isHittable` für die Kartenzeile nach „Andere Börse wählen“; (c) Weg „zweites ‚Inserat weitergeben‘ nach Häkchen“ (deckt Nr. 1) und „Tafel mit einem bei Kleinanzeigen abgehakten Teil“ (deckt Nr. 2); (d) Anhänge verschlüsselt neben den Belegfotos ablegen. **M** – ohne Mac/Gerät/Inhaber lösbar (CI).
5. **Tests weiter teils Wortsuche (offen seit 03:47).** Fundstelle: `Tests/WW0168BoardThresholdTests.swift:17-23`, `Tests/WW0123AnnounceOnlyNewTests.swift:12-18`, `Tests/WW0165FreigabeBefundeTests.swift:28-30`, `Tests/WW0166LueckenTests.swift:39-42`. Warum: Nr. 10, Nr. 21. Vorschlag: liegt als WW-0180 auf `claude/konto1-ww-0181` vor; nach grünem Nachweis-Lauf einmischen und dann hier prüfen. **M** (Arbeit getan, nur Einmischen und Prüfen: S) – ohne Mac/Gerät/Inhaber lösbar.
6. **VoiceOver nach direktem Öffnen: Ansage wiederholt den Titel, Rückweg ohne Ansage (neu, WW-0179).** Fundstelle: `Sources/Views/ItemResultView.swift:1105`, `Sources/BoerseDirect.swift:27-28`, Verzögerung `Sources/Views/SpokenHelp.swift:20-25`; Titel/Überschrift `Sources/Views/BoerseAssistantView.swift:128-131`, `:187`; Rückweg `ItemResultView.swift:220-223`. Warum: A19 ⛔, Nr. 10 (Ansagen ohne neue Information stören). Vorschlag: Ansage nur, was neu ist – z. B. „Direkt zu Kleinanzeigen. Andere Börse: Knopf unter der Überschrift.“ – oder ganz weglassen und den Fokus auf die Überschrift legen; nach „Andere Börse wählen“ die Karte ansagen bzw. `AccessibilityFocusState` auf die Karte setzen. Test für den Ansagetext. **S** – Code ohne Mac/Gerät/Inhaber lösbar; Wirkung nur am Gerät mit VoiceOver bestätigbar.
7. **`@MainActor` und Doc-Kommentar vor die falsche Funktion gerutscht (neu, WW-0178).** Fundstelle: `Sources/Views/StackView.swift:1211-1222`. Warum: Nr. 21 (Codequalität); `markOnline(_:context:)` startet Erinnerungs-Aufgaben und ändert SwiftData-Objekte, ist jetzt nicht mehr an den Hauptstrang gebunden; keine heutige Wirkung (nur Aufrufe aus Ansichten). Vorschlag: neue Funktion mit eigenem `@MainActor` und Kommentar, alter Kommentar und `@MainActor` zurück vor `markOnline(_:context:)`. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
8. **Doku zwei Schritte zurück und für WW-0179 nicht nachgezogen (Rest von 04:45 Nr. 5).** Fundstelle: `SOLL.md:3-4` (Code `2607225c`, Verweis 04:45; letzter Stand `b189c52c`); `SOLL.md:269` („Inserat weitergeben, Börse wählen | 2 (Messlatte: 1)“, keine Zeile für 1 Tipp ab dem zweiten Teil, ErsteUebergabe 2 und AndereBoerse 1); `APP.md:40` und `:54` (sagen „führt zuerst zur Einstell-Hilfe der Börsen im Ergebnis“, nicht „öffnet die Hilfe einer Börse direkt“); `APP.md:58` („Ergebnis bis Einstell-Hilfe einer Börse (2, Grenze 2; Messlatte 1)“); `APP.md:59` (nennt die Altbestand-Regel von WW-0178 nicht). Warum: Nr. 5 (Fassung und Code-Stand), Nr. 33. Vorschlag: Kopf auf `b189c52c` und diese Bewertung; Abschnitt 11 um drei Zeilen; `APP.md:40/54/58/59` auf WW-0178/0179 bringen (Regel `BoerseDirect`, „Andere Börse wählen“, Grenzen der Rundgänge). **S** – ohne Mac/Gerät/Inhaber lösbar.

Insgesamt: **8 offene Lücken ohne Niels-Bezug** (vorher 5), davon neu: Nr. 1, Nr. 6, Nr. 7 (ganz) und Teile von Nr. 2 (Altbestand-Randfall), Nr. 4 (weiche „Andere Börse“-Prüfung) und Nr. 8 (WW-0179 nicht dokumentiert). Alle in `Apps/Wiederwert` behebbar.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48238294760 (Code `b189c52c`, Ablage `e89fddca`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein; besonders Foto 1, 2b, 3 und 8. Damit Fall (b) (66,1). Jedes Einmischen in `Apps/Wiederwert` (auch WW-0180/0181 oder die Behebung von 5b Nr. 1/2) macht die Fotos wieder älter als den Code.
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben; A17-Wortlaute; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Sicherung einlesen unter iOS 17; direktes Öffnen der Einstell-Hilfe mit VoiceOver (Ansage, „Andere Börse wählen“, Rückweg); Hauptknopf „kopieren und öffnen“ bis in die Börsen-App und zurück; Häkchen-Tafel mit einem schon eingestellten Teil; Kamera bei größter Schrift; die vier Rundgänge mit echter Auswertung.
- **Lauf/Geld:** Rundgang mit echtem Vermittler (A1, Zeit gegen KI-Chat Nr. 33), Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `b189c52c` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft; P4/P11 Gerätetest offen) |
| kein offener Sperrpunkt | **nein:** A19 teilweise; A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Unit- und UI-Tests grün an einem mit `b189c52c` inhaltsgleichen Stand (Lauf 48234473293 Versuch 2), Wege im Simulator mit Beispiel-Ergebnis; kein Rundgang am Gerät, keiner mit echter Auswertung, keiner bis in die Börse |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen; Zeit gegen KI-Chat nicht gemessen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich unverändert: Die erste einzureichende Fassung nach Masterplan Nr. 1 („Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster) ist am Code-Stand nicht gebaut; der Store-Entwurf setzt `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `b189c52c` gelesen (eigener Worktree, `git show`); kein Bau, kein Simulator, kein Gerät. Läufe 48231733904, 48234473293 (Versuch 2) und 48238294760 über die GitHub-Schnittstelle samt Protokoll nachgesehen (Protokolle enthalten nur das Ende der Testausgabe; Versuch 1 von 48234473293 nicht selbst gelesen, Abbruchgrund aus dem Auftrag); Inhaltsgleichheit der Nachweis-Stände per `git diff --stat` geprüft; PR 554 über die REST-Schnittstelle (eingemischt 06:22:47 UTC). Fotos und Rundgang-Anhänge sind verschlüsselt bzw. nicht abgelegt; was sie zeigen, ist aus Schaltern und Test-Code abgeleitet. Aus dem Quelltext abgeleitet und nicht ausgeführt: Befunde 1, 2 und 4 (Wege und VoiceOver-Verhalten), Befund 3 (Wirkung des fehlenden `@MainActor` hängt vom Swift-Sprachmodus ab, `SWIFT_VERSION 5.0`). Der Zweig `claude/konto1-ww-0181` wurde nur nach Commits und Dateiliste angesehen, nicht bewertet.
