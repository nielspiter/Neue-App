# Wiederwert gegen die Messlatte – Neubewertung 8.12.2026 (17:30 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1` @ `65728d86`, Datei zuletzt geändert in `28be1a90`, also unverändert seit 13:17 und 16:03), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, und `Apps/Wiederwert/SOLL.md` am Code-Stand. Geprüft wurde der Code-Stand **`3a47a601`** (8.12.2026, 16:54 UTC; letzter Stand von `Apps/Wiederwert` auf `origin/claude/project-thread-e4wcma`, per `git log -1 --format=%h -- Apps/Wiederwert` geprüft), Ordner `Apps/Wiederwert`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Methode, Gliederung und Rechenweise wie die Bewertung von 16:03 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-1603.md`, Stand `f3ba1101`). Seitdem eingemischt (`git log --oneline f3ba1101..3a47a601 -- Apps/Wiederwert`): nur `3a47a601` (WW-0159, PR 487). Danach auf `e4wcma` nur Foto-Ablage `c2ab6688` und LIESMICH `88dfec6e` (PR 490 ist **eingemischt**), kein Code. Ich habe nur gelesen (über `git show`/`git archive`), nichts gebaut, nichts am Gerät gesehen; `scripts/check_strings.py` lief am ausgepackten Stand `3a47a601` („Übersetzungen OK“). Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `3a47a601`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle 8 Fotos des Laufs 48111854954 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** WW-0159 schließt Reste in Punkten, die schon auf 2 standen (A8, A13-Umfeld), oder bessert in Punkten, die aus anderen Gründen auf 1 bleiben (A17: Datenschutzseite beim Inhaber; A19: am Gerät unbelegt, neue Kleinigkeiten). Kein Punkt sinkt; der neue Fehler durch `.id(stackGeneration)` (Lücke 1 in 5b) trifft A19/Nr. 40, das ohnehin bei 1 steht.
- **Belegfotos: jetzt gültig nach Zeit-Regel.** Fotolauf 48111854954 lief auf `3a47a601` (über die GitHub-Schnittstelle geprüft: `headSha` 3a47a601, alle 7 Jobs `success`), abgelegt mit `c2ab6688` (17:25 UTC) in `qa/privat/Wiederwert-1.enc`; das ist neuer als der Code-Stand (16:54 UTC). `docs/qualitaet/Wiederwert/LIESMICH.md` nennt Lauf und Stand (PR 490, `88dfec6e`). **Inhalt ungeprüft** (verschlüsselt). Fall (b) braucht damit **nur noch den Prüfvermerk** von Zugang 2, keinen neuen Lauf.
- **Von den 7 Lücken der Bewertung 16:03 (5b):** **4 geschlossen** (2 Grund bei unbekanntem Material, 3 Neuladen nach dem Einlesen – im Kern, mit einem Rest bei Teilerfolg –, 5 Belege-Wert, 6 Währung am Feld), **2 teilweise** (1 Kamera-Satz: Wortlaut stimmt, aber länger und weiter kein Foto bei größter Schrift; 4 Börsen-Ansagen: keine Überschneidung mehr, dafür wird bei Foto-Karte der Öffnen-Fehler gar nicht angesagt und der Webseiten-Fall bleibt stumm), **1 offen** (7 Tests nur Quelltext-Suche; WW-0160 bearbeitet das, ist aber nicht eingemischt; WW-0159 fügt selbst einen weiteren Quelltext-Test hinzu). Einzelheiten 5a.
- **Bau und Tests:** Nachweis-Lauf **48110203435** auf `claude/konto1-ww-0159-lauf` @ `42321fc4`, Job „App bauen (Wiederwert)“, Schritt „Bauen und testen (Simulator)“ `success`; `git diff 42321fc4 3a47a601 -- Apps/Wiederwert Packages` ist leer. Der Lauf davor (48104643195 @ `9d9a25cc`) scheiterte im selben Schritt; behoben mit `73dc371e` (Test von WW-0153 an die zusammengefasste Ansage angepasst). Gewertet als gebaut und im Simulator getestet, nicht als Gerätebeleg.
- **Sperrpunkte:** A21 im Code erfüllt, Foto da, ungeprüft. A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise. A20 im Code erfüllt, Fotovergleich zweier Apps fehlt. **Freigabe: nein** (Abschnitt „Freigabe“ unten).
- **Neu gefunden:** 6 Lücken im Code (Liste 5b), davon 2 durch WW-0159 neu entstanden (1: Stapel-Neuaufbau verwirft offene Eingaben; 3: Öffnen-Fehler unter der Foto-Karte nicht angesagt) und 1 durch WW-0159 verschärft (2: Kamera-Satz 274 → 314 Zeichen, Testgrenze 280 → 320).
- **Wichtig, unverändert:** Außer dem Kamera-Satz, der Schonfrist, WW-0157 und – neu – dem Grund „Material nicht erkennbar“ und dem Neuaufbau nach dem Einlesen (beide ohne Schalter) gilt alles nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift`, `released = false`).

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt:168-177` (Schalter unverändert seit 13:17). Lauf **48111854954**, Code `3a47a601`, abgelegt `c2ab6688`, LIESMICH `88dfec6e`. Alle Fotos: **vorhanden, Inhalt ungeprüft**.

| Nr. | Pflichtfoto | Schalter | Stand | Hebt im Fall (b) |
| --- | --- | --- | --- | --- |
| 1 | Zustimmung | `privat-beleg-1-zustimmung` | vorhanden, ungeprüft | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera` | dto.; zeigt den Satz von WW-0159 (314 Zeichen de). Ob er unter dem Auslöser ganz lesbar ist, am Foto prüfen. Weiter kein Kamera-Foto bei größter Schrift (Lücke 2) | nichts (A17 im Code teilweise) |
| 3 | ganzes Ergebnis | `privat-beleg-3a/3b` | dto. Erwartet wie 16:03: „Spanne etwa 22–40 € · Mittel sicher: Spanne ist breit“ (Demo hat kein `material_basis`, der neue Grund greift nicht, `Resources/DemoItem.json`), darunter die Quellen-Zeile. Ob die Ausfüll-Liste den Preis aus 3a/3b schiebt, am Foto prüfen | A14, B4.1, B4.3, P1, P12, A7, A13, B4.2 (A7/A13/B4.2 nur, wenn die Preis-Zeilen sichtbar sind) |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | dto. | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | dto. | A6 |
| 6 | Bezahlseite | `privat-beleg-6-bezahlseite` | dto. | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | dto. | nichts (A19 teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | dto. | nichts (A19 teilweise) |

Regel für Fall (b) wie 16:03: Ein Punkt steigt nur, wenn sein Code-Urteil „erfüllt“ ist und eines der 8 Pflichtfotos genau sein Beleg ist. Nicht gehoben: A1, A2, A4, A5, A10, A12, A15, A18, A20, A8, B4.4, F8, F12 (Gründe wie 16:03).

## 1b. Nachprüfung von WW-0159 (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| Kamera-Satz | „zur Auswertung“, „Antworten zu Marktplätzen und Ziel“ | `Resources/de.lproj/Localizable.strings:62` („Fotos gehen zur Auswertung nur mit deiner Zustimmung … deine Antworten zu Marktplätzen und Ziel …“), `en.lproj:62` („for analysis“, „your answers on marketplaces and goal“); passt zum Datenblatt (`APP.md:153`: `preferred_markets`, `goal`) und zur Begrüßung (`de.lproj:12-13`). Test `Tests/WW0159LueckenTests.swift:18-24` (liest die Bündel-Texte) | **stimmt.** Länge jetzt de 314, en 295 Zeichen (vorher 274/256); Testgrenze dafür 280 → 320 angehoben (`Tests/WW0138CapturePrivacyTests.swift:40`). Weiter gesetzt ohne Schalter (`Sources/Recipe.swift:147`), Darstellung im Kern unter dem Auslöser in `caption2` mit `fixedSize`, ohne Scrollen (`Packages/PhotoCore/.../Capture/CaptureView.swift:266-273`, `:361`; Wiederwert nutzt den Standard `.belowShutter`, `Packages/PhotoCore/.../Design/Theme.swift:355`, `Sources/Recipe.swift:30-40`) – Lücke 2 |
| Grund „Material nicht erkennbar“ | Grund nennt die Senkung | `Sources/Selling.swift:161-163` (gleiche Bedingung wie die Senkung `:138`), Text `de.lproj:699`/`en.lproj:699`; Test mit echtem Aufruf `Tests/WW0159LueckenTests.swift:26-34` | **stimmt.** Rest: Die neue Zeile steht vor den Marken-Gründen; ist die Marke die eigentliche Ursache (leer oder „low“), sagt der Grund trotzdem „Material“ (Lücke 4) |
| Stapel nach Einlesen neu | Neuaufbau nach „Sicherung einlesen“ | `Sources/StackBackup.swift:228-230` (Name `:230`) (Benachrichtigung), `Views/BackupView.swift:97` (nur bei `.success` und `added > 0`, im `Task { @MainActor … }` `:90`), `Views/RootView.swift:24-25`, `:38-42` (`.id(stackGeneration)` an der ganzen `StackView`) | **stimmt, mit Nebenwirkung:** `.id` erneuert die ganze Stapel-Ansicht samt `NavigationStack` (`Views/StackView.swift:92`) – Lücke 1. Bei Teilerfolg (`Failure.partial`, `BackupView.swift:100-102`) wird nichts gesendet – Lücke 5. Ob der Neuaufbau unter iOS 17 wirklich hilft, ist ungeprüft (neue `@Query` holt aus dem Hauptkontext; sehr wahrscheinlich, aber nur am Gerät belegbar) |
| Börsen-Ansagen | ohne Überschneidung mit der Foto-Karte | `Views/BoerseAssistantView.swift:238-242`: Ansage nur, wenn `photoNotice == nil`, `UIApplication.shared.applicationState == .active` und `result != .app`; ein Satz je Fall | **teilweise:** Überschneidung beseitigt. Aber mit Foto-Karte wird der Öffnen-Fehler nie angesagt (die Karte sagt nur das Foto-Problem); bei `.web` hängt die Ansage davon ab, ob die App im Moment der Rückmeldung von `UIApplication.open` noch „aktiv“ ist (Wechsel zu Safari läuft gerade) – entweder geht sie in den Wechsel oder entfällt; bei der Rückkehr kommt nichts (Lücke 3). `applicationState` im `@MainActor`-Task ist technisch zulässig (Task läuft auf dem Haupt-Thread, `:231`) |
| Belege-Wert | Stand statt „Antippen“ | `Views/ListingCheckCard.swift:314-315` („alle bestätigt“/„noch offen“, `de.lproj:700-701`, `en.lproj:700-701`) | **stimmt.** „Antippen“ bleibt richtig an echten Umschaltern (`ListingCheckCard.swift:391`, `FactPickRows.swift:117`, `PlatformCategoryRow.swift:58`) |
| Währung am Feld | „€“ bleibt am Feld | `Views/PurchasePriceRow.swift:24-35`, `Views/StackView.swift:813-824` (Feld und Zeichen im inneren `HStack`, nur der Knopf wandert) | **stimmt.** Keine weitere `LargeTypeRow` mit Währungszeichen gefunden |

## 1. Teil A, Punkt für Punkt

Schema: 2 = erfüllt, 1 = teilweise, 0 = offen. „Code“ = Quelltext-Urteil, „(a)“ = gezählt mit vorhandenen, ungeprüften Fotos, „(b)“ = gezählt mit bestätigten Fotos. Geändert gegenüber 16:03: **fett** (nur Begründungen, keine Zahl).

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:47`, `APP.md` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | Preis in App Store Connect (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:49-50` |
| A6 | 2 | 1 | 2 | Foto 5. | Kern `CoreSettingsView.swift` |
| A7 | 2 | 1 | 2 | Unverändert; (b) nur, wenn Foto 3 die Zeile zeigt. | `Sources/PriceChoice.swift:75-80`, `Sources/Selling.swift:151-170` |
| A8 | 2 | 1 | 1 | **Restfall von 16:03 geschlossen: Senkt nur „Material unbekannt“ die Stufe, steht jetzt „Material nicht erkennbar“ (WW-0159).** Neuer kleiner Rest: Reihenfolge der Gründe (Lücke 4). (b) bleibt 1: Demo zeigt „Weil“ nur an der Marke. | `Sources/Selling.swift:161-163`, Test `Tests/WW0159LueckenTests.swift:26-34` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md:145` |
| A10 | 2 | 1 | 1 | Unverändert. | `Views/ItemResultView.swift` |
| A11 | 2 | 1 | 2 | Foto 4. | `Sources/FactPick.swift:119-135` |
| A12 ⛔ | 2 | 1 | 1 | Unverändert. | `Views/ItemResultView.swift`, `Sources/ResultPreselect.swift` |
| A13 | 2 | 1 | 2 | Unverändert; (b) nur mit Foto 3. | `Views/ItemResultView.swift`, `Sources/PriceChoice.swift:86-92` |
| A14 | 2 | 1 | 2 | Foto 3. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | Unverändert. | `Views/StackView.swift` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | **Kamera-Satz jetzt wortgleich im Kern („zur Auswertung“) und datenblatt-genau („Antworten zu Marktplätzen und Ziel“).** Bleibt teilweise wegen der Datenschutzseite (Inhaber). Neu: Satz länger (Lücke 2). | `Resources/de.lproj/Localizable.strings:12-13`, `:62`, `APP.md:153` |
| A21 ⛔ | 2 | 1 | 2 | Foto 1. | `core.consent.*` |
| A18 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:167-229` |
| A19 ⛔ | 1 | 1 | 1 | **Belege-Wert, Währung am Feld, Ansage-Überschneidung im Börsen-Assistenten behoben (WW-0159).** Am Gerät unbelegt; offen bzw. neu: Lücken 1, 2, 3, 5, 6 in 5b. | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert gegenüber 16:03.

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| B4.1 | 2 | 1 | 2 | Foto 3: Reiter, Euro. | `Sources/BoerseSetup.swift` |
| B4.2 | 2 | 1 | 2 | Quelle unter dem vorgewählten Preis (Foto 3). | `Views/ItemResultView.swift`, `Localizable.strings:691-698` |
| B4.3 | 2 | 1 | 2 | Foto 3: Inseratstext. | `Sources/BoerseAssistant.swift` |
| B4.4 | 2 | 1 | 1 | Unverändert. | `Views/BargainView.swift` |

Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich. F8 bleibt Code 2 / gezählt 1: Der Neuaufbau nach dem Einlesen bessert die Anzeige, Beleg bleibt eine echte Sicherung am Gerät; `APP.md:55` beschreibt den Gerätetest-Punkt noch mit „Falls nicht: Ansicht nach dem Einlesen neu laden lassen“, obwohl das jetzt gebaut ist (veraltet, Teil von Lücke 5). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 16:03) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Ergebnis/Formular | Grund am Preis auch bei unbekanntem Material richtig (`Selling.swift:161-163`) | Reihenfolge der Gründe (Lücke 4) |
| Inserat-Entwurf und Angaben | Belege-Zeile sagt „alle bestätigt“/„noch offen“ (`ListingCheckCard.swift:315`) | – |
| Kamera | Satz wortgleich mit Begrüßung und Datenblatt | Satz länger (314 Zeichen), unter dem Auslöser ohne Scrollen; bei größter Schrift ungeprüft und ohne Foto (Lücke 2, unsicher) |
| Stapel/Teil | „€“ bleibt am Preisfeld (`StackView.swift:813-824`) | Neuaufbau nach dem Einlesen verwirft offenes Teil, Eingaben, Suche, Filter (Lücke 1) |
| Kaufpreis-Zeile | „€“ am Feld (`PurchasePriceRow.swift:24-35`) | – |
| Börsen-Assistent | Keine Ansage mehr über der Foto-Karte | Öffnen-Fehler bei Foto-Karte stumm; Webseiten-Fall bei der Rückkehr stumm (Lücke 3) |
| Sicherung | Stapel wird nach erfolgreichem Einlesen neu aufgebaut | Nicht nach Teilerfolg (Lücke 5) |
| Ganze App | Gemeinsamer Bau- und Testlauf 48110203435 | Tests zu 0153–0155 und Teile von 0159 nur Quelltext-Suche (Lücke 6) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 7 Lücken der Bewertung von 16:03 UTC

| Nr. | Lücke | Stand | Fundstelle / Beleg |
| --- | --- | --- | --- |
| 1 | Kamera-Satz: Kernsatz fehlt, „deine Antworten“ pauschal, kein Foto bei größter Schrift | **teilweise** | Wortlaut geschlossen: `de.lproj:62`/`en.lproj:62` („zur Auswertung“/„for analysis“, „Antworten zu Marktplätzen und Ziel“), Test `Tests/WW0159LueckenTests.swift:18-24`. Offen: kein Kamera-Foto bei größter Schrift (`screenshots.txt:170` nur Normalgröße); neu: Satz 274 → 314 Zeichen, Testgrenze 280 → 320 (`Tests/WW0138CapturePrivacyTests.swift:40`) – neue Lücke 2 |
| 2 | Restfall „Mittel sicher: Marke am Etikett gut lesbar“ | **geschlossen** | `Sources/Selling.swift:161-163`, Text `de.lproj:699`, Test `WW0159LueckenTests.swift:26-34` (echter Aufruf von `priceConfidence`). Kleiner neuer Rest zur Reihenfolge – Lücke 4 |
| 3 | Eingelesene Teile unter iOS 17 evtl. erst nach Neustart | **geschlossen (im Code, mit Rest)** | `Views/BackupView.swift:97`, `Views/RootView.swift:38-42`, `Sources/StackBackup.swift:228-230` (Name `:230`). Rest: nicht bei Teilerfolg (Lücke 5); Nebenwirkung (Lücke 1); Wirkung unter iOS 17 am Gerät unbelegt |
| 4 | Börsen-Assistent: Ansagen kollidieren / gehen ins Leere | **teilweise** | Überschneidung behoben (`Views/BoerseAssistantView.swift:240`). Bei `.web` keine Ansage bei Rückkehr; mit Foto-Karte jetzt gar keine Öffnen-Ansage – Lücke 3 |
| 5 | Wert „Antippen“ an der Belege-Zeile | **geschlossen** | `Views/ListingCheckCard.swift:314-315`, `de.lproj:700-701`, `en.lproj:700-701`; Test nur als Quelltext-Suche (`WW0159LueckenTests.swift:39`) |
| 6 | „€“ allein in einer Zeile bei größter Schrift | **geschlossen** | `Views/PurchasePriceRow.swift:24-35`, `Views/StackView.swift:813-824`. Kein Foto der Stapel-Preiszeile bei größter Schrift (wie 16:03 vorgeschlagen) ergänzt; ohne Abzug |
| 7 | Neue Barrierefreiheits-Tests nur Quelltext-Suche | **offen** | `Tests/WW0153AnnouncementsTests.swift:19-24` (an WW-0159 angepasst, weiter Wortsuche), `WW0154LargeTypeRowsTests.swift`, `WW0155TapTargetsTests.swift`; dazu neu `WW0159LueckenTests.swift:36-41` (Wortsuche in drei Dateien). **WW-0160** bearbeitet das (Zweig `claude/konto1-ww-0160`, CI 48112091346 grün, Nachweis-Lauf 48118439302 lief noch), ist aber **nicht eingemischt** und hier nicht bewertet – Lücke 6 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle liegen in `Apps/Wiederwert`. 1 und 3 sind durch WW-0159 neu entstanden, 2 durch WW-0159 verschärft, 4 und 5 sind Reste von WW-0159, 6 ist Lücke 7 von 16:03.

1. **Neuaufbau nach dem Einlesen verwirft offene Arbeit im Stapel-Reiter.** Fundstelle: `Views/RootView.swift:38-42` (`.id(stackGeneration)` an der ganzen `StackView`), `Views/StackView.swift:92` (`NavigationStack` liegt innerhalb), `:22-41` (`search`, `seasonOnly`, `stageFilter`, Blätter), `:74-78` (`opened`, `openedPlan`, `soldPlan`), `StackItemView` `:549`, `:558-560` (`confirmed`, `edits`, `priceText` nur als `@State`). Ablauf: Ein Teil im Stapel-Reiter offen, Text des Inserats geändert oder Belege abgehakt, dann Profil › Sicherung › Einlesen → der Stapel-Reiter springt zur Liste zurück, Textänderungen, Häkchen, Preis-Eingabe, Suche, Filter und Scroll-Stelle sind weg, ohne Hinweis. Selten, aber stiller Verlust von Eingaben. Warum: Nr. 40 (sichtbares Ergebnis jeder Handlung, nichts geht still verloren), A19. Vorschlag: Die `.id` nur an die Liste innerhalb des `NavigationStack` hängen (eigene Unteransicht mit der `@Query`), nicht an die ganze `StackView`; oder den Zähler per Umgebung in `StackView` geben und dort nur die Liste neu aufbauen; Filter und Suche bleiben. Test: Benachrichtigung senden und prüfen, dass `opened` bzw. Filterwert erhalten bleiben (ViewInspector fehlt – mindestens als UI-Test im Simulator: Teil öffnen, Reiter wechseln, Einlesen mit Testdatei, zurück, Teil noch offen). **S–M**
2. **Kamera-Satz bei größter Schrift: 314 Zeichen unter dem Auslöser, ohne Scrollen, ohne Foto (App-Store-Stand; unsicher).** Fundstelle: `Resources/de.lproj/Localizable.strings:62` (314 Zeichen; en 295), gesetzt ohne Schalter `Sources/Recipe.swift:147`; Darstellung im Kern `caption2` + `fixedSize(vertical)` unter dem Auslöser in einem `VStack` mit `Spacer`, ohne `ScrollView` (`Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift:80-101`, `:266-273`, `:361`); Testgrenze angehoben `Tests/WW0138CapturePrivacyTests.swift:40`; `screenshots.txt:170` (nur Normalgröße). Grobe Schätzung: `caption2` bei der größten Bedienhilfen-Größe gut 40 pt, rund 300 pt Breite → etwa 20 Zeilen, höher als der Bildschirm; dann rutschen Auslöser oder obere Leiste aus dem Bild. Das galt mit 274 Zeichen schon fast genauso; nicht am Gerät gesehen. Warum: A19 ⛔ („sauber bei großer Schrift“), A17 (Satz muss lesbar sein), Nr. 40. Vorschlag (nur App): Satz an der Kamera kürzen auf das Nötigste (z. B. „Fotos gehen zur Auswertung nur mit deiner Zustimmung an %@, mit Sprache, Land, Marktplätzen, Ziel und deinem Text. Nicht gespeichert, nicht zum Training.“ – rund 160 Zeichen; Einzelheiten stehen in Begrüßung und Zustimmung), Testgrenze wieder senken (≤ 200); Zeile `privat-beleg-2b-kamera-groesste-schrift … -shotCameraPreview YES -UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL` in `screenshots.txt`. Ein `ScrollView` oder eine Zeilengrenze wäre Kern-Arbeit und gehört nicht hierher. **S**
3. **Börsen-Assistent: Öffnen-Fehler unter der Foto-Karte nie angesagt, Webseiten-Fall bei der Rückkehr stumm.** Fundstelle: `Views/BoerseAssistantView.swift:233-242` (Bedingung `photoNotice == nil` und `applicationState == .active`), Foto-Karte `:140-143`, Zeile `openingNotice` (sichtbar, `:347-366` laut 16:03), `Sources/PlatformOpening.swift:8-9`, `:26-31` (`.web` öffnet außerhalb der App). Sehende sehen Foto-Karte **und** „App nicht geöffnet“/„konnte nicht öffnen“; VoiceOver hört bei Foto-Problem nur das Foto-Problem. Bei `.web` entscheidet ein Wettlauf mit dem App-Wechsel, ob die Ansage kommt; nach der Rückkehr kommt sie nicht. Warum: A19, Nr. 40 (was Sehende sehen, hört VoiceOver). Vorschlag: Bei Foto-Karte beide Sätze in einer Ansage verbinden (Karte mit `announces: false` zeigen und selbst „Foto-Hinweis. App nicht geöffnet …“ ansagen); bei `.web` die Ansage merken und beim nächsten `scenePhase == .active` mit `sayAfterTransition` nachholen; Regel als reine Funktion (Eingabe: Ergebnis, Foto-Hinweis da?, App vorn?) mit Verhaltenstest. **S**
4. **Grund „Material nicht erkennbar“ verdrängt den Marken-Grund.** Fundstelle: `Sources/Selling.swift:161-163` steht vor `confidenceReason` (`:173-177`); `confidence(of:)` `:131-146`. Ist die Marke leer (Stufe schon dadurch höchstens „mittel“, `:133`) oder „low“ (Stufe „wenig“), und ist zugleich das Material unbekannt, steht „Wenig sicher: Material nicht erkennbar“ statt „Marke nicht sicher erkannt“/„Keine Marke erkannt“, obwohl die Marke die Stufe bestimmt. Warum: A8 (Grund muss die Stufe erklären), Nr. 38. Vorschlag: Material-Grund nur, wenn `Confidence(analysis.brandConfidence) == .high` und die Marke nicht leer ist (dann ist das Material wirklich die Ursache); Test mit `brandConfidence = "low"` + Material unbekannt → „brandunsure“. **S**
5. **Kein Neuaufbau nach Teilerfolg; Gerätetest-Punkt veraltet.** Fundstelle: `Views/BackupView.swift:97` (nur nach `.success`), `:100-102` (`Failure.partial(saved)` meldet gespeicherte Teile, sendet aber nichts); `APP.md:55` („Falls nicht: Ansicht nach dem Einlesen neu laden lassen“ – ist jetzt gebaut). Bei abgebrochenem Einlesen bleiben die schon gespeicherten Teile unter iOS 17 womöglich unsichtbar, obwohl die Meldung sie zählt. Warum: A19, Nr. 40; F8. Vorschlag: Benachrichtigung auch bei `partial(saved)` mit `saved > 0`; `APP.md:55` umschreiben auf „prüfen, ob die Teile ohne Neustart erscheinen (Neuaufbau seit WW-0159)“. **S**
6. **Barrierefreiheits-Tests weiter nur Quelltext-Suche** (Lücke 7 von 16:03, **offen**; WW-0160 nicht eingemischt). Fundstelle: `Tests/WW0153AnnouncementsTests.swift:19-24`, `Tests/WW0154LargeTypeRowsTests.swift:19-30`, `Tests/WW0155TapTargetsTests.swift:14-26`, neu `Tests/WW0159LueckenTests.swift:36-41`. Warum: A19 (Beleg „Stufe 1 ohne Befund hoch“), Regel gegen Scheinbelege. Vorschlag wie 16:03 (Ansage-Regeln als reine Funktionen, UI-Test bei AXXXL auf Überlappung); nach dem Einmischen von WW-0160 neu bewerten. **M**

Insgesamt: **6 offene Lücken ohne Niels-Bezug** (Eingaben/Anzeige: 1, 5; Darstellung und Datenschutz-Text im Store-Stand: 2; Ansagen: 3; Ehrlichkeit am Preis: 4; Testqualität: 6). Keine liegt nur im Kern, in der CI oder im Vermittler (für 2 gibt es einen Weg nur in der App).

**In Arbeit, hier nicht bewertet:** WW-0160 (Tests), Kern-Sitzung „Inserat baut sich beim Warten auf“ (`Sources/ListingBuildUp.swift`).

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48111854954 (Code `3a47a601`, Ablage `c2ab6688`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein. Besonders: Foto 2 (Satz ganz lesbar, Auslöser sichtbar?), Foto 3 (Spanne/Stufe und Quellen-Zeile unter dem vorgewählten Preis? Schiebt die Ausfüll-Liste den Preis aus 3a/3b?), Foto 8 (nichts abgeschnitten?). Damit wäre Fall (b) erreicht (66,1). Jede weitere Code-Änderung an `Apps/Wiederwert` (z. B. WW-0160) macht die Fotos wieder älter als den Code.
- **CI-Pause (außerhalb Apps/Wiederwert):** `scripts/aktive_apps.txt` lässt nur GainPlate bauen; Nachweis über Wegwerf-Zweig (48110203435) vorhanden.
- **Datenschutzseite:** `docs/wiederwert/privacy.html` wie 16:03; Wortlaut des Kamera-Satzes gehört zur selben Rechtsfrage.
- **Regel für den vorgewählten Preis** (Tipp auf „Weitergeben“ als Bestätigung).
- **Freigabe der neuen Oberfläche für alle (`NewSurface.released`).**
- **Gerätetest W-12, VoiceOver und größte Schrift durch Bedienen (Nr. 10),** dazu: Sicherung einlesen unter iOS 17 (erscheinen die Teile ohne Neustart? geht ein offenes Teil im Stapel verloren?), Kamera bei größter Schrift, Börsen-Assistent mit VoiceOver (mit und ohne Foto-Hinweis, mit und ohne Börsen-App), Tippflächen, Zeit bis zum Ergebnis (A5/F12).
- **Verdeckter Freigabe-Lauf (P10, V2, F5), Direktvergleich (A16), Dienst während der Apple-Prüfung (P14), Wiederholbarkeit neu messen (A9, F11), Zwei-App-Fotovergleich (A20), Rundgang mit echter Auswertung ohne Kauf (A1).**
- **eBay verbinden und veröffentlichen:** Schlüssel und Sandbox fehlen.
- **Abo-Preis in App Store Connect (A4), Wortlaut Datenschutz und Verantwortlicher, echte Menschen:** unverändert.

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `3a47a601` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg; ohne Belege der Stufe „Einreichbar“ wäre es ohnehin auf 85 gedeckelt |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft; „nicht geprüft“ ist nicht „bestanden“) |
| kein offener Sperrpunkt | **nein:** A19 teilweise; A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung bei lösbaren Fällen | **nicht geprüft** (kein verdeckter Freigabe-Lauf) |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Bau und Simulator-Tests am inhaltsgleichen Stand grün (48110203435, enthält den Abfang-Test `Tests/DataSheetTests.swift`, Ergebnis einzelner Tests nicht im Protokoll nachgesehen); kein Rundgang am Gerät |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen, keine Ausnahme in `docs/PORTFOLIO.md` geprüft) |
| Ja des Inhabers | liegt nicht vor |

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `3a47a601` gelesen (über `git show`/`git archive`, nicht aus dem Arbeitsverzeichnis); kein Bau, kein Simulator, kein Gerät. Läufe über die GitHub-Schnittstelle nachgesehen (Kopf-Stand, Job- und Schrittnamen, Ergebnis), nicht ihre Protokolle. Die Fotos sind verschlüsselt und für mich nicht lesbar; was sie zeigen, ist aus Schaltern und Demo-Daten abgeleitet. Unsicher und am Gerät zu bestätigen: ob der Neuaufbau das iOS-17-Problem löst (5a Nr. 3), wie hoch der Kamera-Satz bei größter Schrift wirklich wird (Lücke 2, nur geschätzt), ob `applicationState` bei `.web` noch „aktiv“ meldet (Lücke 3). Lücke 1 ist aus dem Code abgeleitet (Verhalten von `.id` in SwiftUI ist bekannt), der Ablauf ist selten. WW-0160 habe ich nicht gelesen.
