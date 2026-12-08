# Wiederwert gegen die Messlatte – Neubewertung 8.12.2026 (19:16 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1` @ `2b977fbc`, Datei zuletzt geändert in `28be1a90`, also unverändert seit 13:17, 16:03 und 17:30), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, und `Apps/Wiederwert/SOLL.md` am Code-Stand (neu mit Abschnitt 0, Prüfung in 1c). Geprüft wurde der Code-Stand **`203fbef4`** (8.12.2026, 18:24 UTC; letzter Stand von `Apps/Wiederwert` auf `origin/claude/project-thread-e4wcma`, per `git log -1 --format=%h -- Apps/Wiederwert` nach erneutem Abruf um 19:16 UTC geprüft), Ordner `Apps/Wiederwert`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 17:30 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-1730.md`, Stand `3a47a601`). Seitdem eingemischt (`git log --oneline 3a47a601..203fbef4 -- Apps/Wiederwert`): `b0028aa6` (WW-0160/0161, PR 494) und `203fbef4` (WW-0162, nur `SOLL.md`, PR 495). Danach auf `e4wcma` nur Foto-Ablage `6585e404` (19:13 UTC) und LIESMICH `22781d2d` (PR 499, **eingemischt** 19:16 UTC), kein Code. `git diff 3a47a601 203fbef4 -- Packages` ist leer (Kern unverändert). Ich habe nur gelesen (`git show`/`git archive`), nichts gebaut, nichts am Gerät gesehen; `scripts/check_strings.py` lief am ausgepackten Stand `203fbef4` („Übersetzungen OK“, zwei Hinweise auf unbenutzte Schlüssel `verdict.worthIt*`, wie bisher). Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `203fbef4`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48130532753 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** WW-0160/0161 bessern in Punkten, die schon auf 2 stehen (A8) oder aus anderen Gründen auf 1 bleiben (A19: am Gerät unbelegt, Kamera-Satz bei größter Schrift weiter wahrscheinlich zu lang, Anzeige nach dem Einlesen unter iOS 17 wieder ohne Absicherung; A17: Datenschutzseite beim Inhaber). WW-0162 ändert nur `SOLL.md` Abschnitt 0; die Pflicht-, Vorsprung- und Vermeiden-Zeilen (Abschnitte 5–7), nach denen gezählt wird, sind unverändert. Kein Punkt sinkt.
- **Belegfotos: gültig nach Zeit-Regel.** Fotolauf **48130532753** lief auf `203fbef4` (GitHub-Schnittstelle: `headSha` 203fbef4, Zweig `e4wcma`, alle 7 Jobs `success`, gestartet 18:28 UTC), abgelegt mit `6585e404` (19:13 UTC) in `qa/privat/Wiederwert-1.enc` (32,6 → 36,3 MB) – neuer als der Code (18:24 UTC). `docs/qualitaet/Wiederwert/LIESMICH.md` nennt Lauf, Stand und das neue Foto `privat-beleg-2b-kamera-groesste-schrift` (PR 499, `22781d2d`, eingemischt). **Inhalt ungeprüft** (verschlüsselt). Fall (b) braucht nur den Prüfvermerk von Zugang 2.
- **Von den 6 Lücken der Bewertung 17:30 (5b):** **3 geschlossen** (1 Stapel-Neuaufbau verwirft Eingaben – durch Rücknahme; 4 Marke vor Material; 5 Teilerfolg/Gerätetest-Punkt – in der Doku), **3 teilweise** (2 Kamera-Satz: 314 → 282 Zeichen, Foto 2b ergänzt, aber weiter weit über dem Vorschlag; 3 Börsen-Ansagen: Foto-Karten-Fall und Rückkehr gebaut, dafür neue Überlagerung und ein Rest-Wettlauf; 6 Tests: vier gemessene Layout-Tests, Ansage-Regeln weiter nur Wortsuche). Einzelheiten 5a.
- **Rückfall durch die Rücknahme:** Mit dem Wegfall des Neuaufbaus ist die Lücke 3 von 16:03 (eingelesene Teile unter iOS 17 evtl. erst nach Neustart sichtbar) im Code wieder **offen**; der in 17:30 vorgeschlagene Mittelweg (nur die Liste neu aufbauen) wurde nicht gebaut, sondern als Gerätetest-Punkt notiert (`APP.md:55`). Neue Lücke 1 in 5b.
- **Bau und Tests:** Nachweis-Lauf **48119783483** auf `claude/konto1-ww-0161-lauf` @ `f9fc6c48`, Job „App bauen (Wiederwert)“, Schritt „Bauen und testen (Simulator)“ `success`; `git diff f9fc6c48 203fbef4 -- Apps/Wiederwert Packages` betrifft nur `SOLL.md`. Damit liefen auch die neuen Tests `Tests/WW0160LayoutBehaviourTests.swift` (mit `UIHostingController`) und `WW0159LueckenTests.testMarkeVorMaterial` grün (einzelne Testergebnisse nicht im Protokoll nachgesehen). Gewertet als gebaut und im Simulator getestet, nicht als Gerätebeleg.
- **Sperrpunkte:** A21 im Code erfüllt, Foto da, ungeprüft. A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise. A20 im Code erfüllt, Fotovergleich zweier Apps fehlt. **Freigabe: nein** (Abschnitt „Freigabe“).
- **SOLL Abschnitt 0 (WW-0162):** in den Fundstellen weitgehend richtig; ein sachlicher Lesefehler („Teilen als Hauptknopf“ steht im Masterplan unter „Raus aus dem Hauptweg“) und Widersprüche zu Kopf, Abschnitt 1, P4 und Abschnitt 11/13, die Abschnitt 0 nur pauschal („gilt dieser Abschnitt“) auflöst. Einzelheiten 1c.
- **Neu gefunden:** 6 Lücken im Code bzw. in der App-Doku (Liste 5b), davon 1 durch WW-0161 neu (2: Öffnen-Ansage 0,8 s nach der Foto-Karte überlagert sie) und 1 durch die Rücknahme wieder offen (1).
- **Wichtig, unverändert:** Außer dem Kamera-Satz, der Schonfrist, WW-0157 und dem Grund am Preis gilt alles nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`).
- **Nicht bewertet:** WW-0163 (Börsen-Einrichtung erst beim 3. Weitergeben) ist nicht eingemischt; `SOLL.md` 0.3 (erster Punkt „ohne Inhaber machbar“) zeigt genau darauf. Am Code-Stand gilt weiter: Einrichtung beim ersten Weitergeben (`Views/ItemResultView.swift:1069-1071`).

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt:168-178` (neu Zeile 171). Lauf **48130532753**, Code `203fbef4`, abgelegt `6585e404`, LIESMICH `22781d2d`. Alle Fotos: **vorhanden, Inhalt ungeprüft**.

| Nr. | Pflichtfoto | Schalter | Stand | Hebt im Fall (b) |
| --- | --- | --- | --- | --- |
| 1 | Zustimmung | `privat-beleg-1-zustimmung` | vorhanden, ungeprüft | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera`, **neu** `privat-beleg-2b-kamera-groesste-schrift` (`-UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL`, `screenshots.txt:171`) | dto.; zeigt den Satz von WW-0161 (282 Zeichen de). **2b ist der Beleg, ob Satz, Auslöser und obere Leiste bei größter Schrift gleichzeitig ganz sichtbar sind** (Lücke 3) | nichts (A17 im Code teilweise; 2b kann A19 nur zusammen mit dem Gerät heben) |
| 3 | ganzes Ergebnis | `privat-beleg-3a/3b` | dto. Erwartet wie 17:30: Demo hat Marke mit hoher Sicherheit und kein `material_basis` (`Resources/DemoItem.json`), daher „Mittel sicher: Spanne ist breit“ bzw. der Marken-Grund; die neue Reihenfolge (Marke vor Material) greift im Demo-Fall nicht | A14, B4.1, B4.3, P1, P12, A7, A13, B4.2 (A7/A13/B4.2 nur, wenn die Preis-Zeilen sichtbar sind) |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | dto. | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | dto. | A6 |
| 6 | Bezahlseite | `privat-beleg-6-bezahlseite` | dto. | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | dto. | nichts (A19 teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | dto. | nichts (A19 teilweise) |

Regel für Fall (b) wie 17:30: Ein Punkt steigt nur, wenn sein Code-Urteil „erfüllt“ ist und eines der Pflichtfotos genau sein Beleg ist. Nicht gehoben: A1, A2, A4, A5, A10, A12, A15, A18, A20, A8, B4.4, F8, F12.

## 1b. Nachprüfung von WW-0160/0161 (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| WW-0160 gemessene Layout-Tests | Großschrift- und Tippflächen-Helfer über ihr Layout geprüft | `Tests/WW0160LayoutBehaviourTests.swift:12-15` (`UIHostingController.sizeThatFits` mit `.environment(\.dynamicTypeSize, …)`), vier Tests `:25-52` (Zeile stapelt bei `.accessibility5`, bei `.large` gleich hoch, Knopf-Text ohne Grenze bei `.accessibility3` höher, `tapTarget()` ≥ 44 × 44). Dafür `surfaceOn` als Parameter in `Views/LargeType.swift:75-76`, `:92`, `:105-106` (Vorgabe `NewSurface.isOn`, Verhalten der App unverändert) | **stimmt.** Echte Layout-Messung; im Simulator-Lauf 48119783483 grün. Grenze: prüft die Helfer, nicht die Bildschirme (ob jede Zeile sie nutzt, bleibt Wortsuche in `WW0154`/`WW0155`); Ansage-Regeln nicht erfasst |
| Neuaufbau zurückgenommen | ganze Stapel-Ansicht wird nicht mehr neu aufgebaut | `Views/RootView.swift:31-36` ohne `.id`/`onReceive`; `Sources/StackBackup.swift` ohne `importedNotification`; `Views/BackupView.swift:94-96` ohne Senden; Test `Tests/WW0159LueckenTests.swift:37-42` (prüft Fehlen von `.id(stackGeneration)` und einen Satz in `APP.md`) | **stimmt.** Kein stiller Verlust mehr. Nebenfolge: keinerlei Neuladen nach dem Einlesen; `StackView` holt die Teile weiter über `@Query` (`Views/StackView.swift:15`) – Lücke 1 |
| Kamera-Satz kürzer | kürzer, Diktat zählt als „dein Text“ | `Resources/de.lproj/Localizable.strings:62` (282 Zeichen, vorher 314), `en.lproj:62` (258, vorher 295); Inhalt deckt Datenblatt (Fotos, Sprache, Land, Antworten zu Marktplätzen und Ziel, eigener Text, ohne Orts-/Kameradaten, nicht gespeichert, nicht Training, kurz vorgehalten); Testgrenze 320 → 285 (`Tests/WW0138CapturePrivacyTests.swift:40`) | **stimmt, aber knapp:** Grenze liegt 3 Zeichen über dem Satz; der 17:30-Vorschlag (≈ 160 Zeichen, Grenze ≤ 200) ist nicht erreicht. Darstellung im Kern unverändert (`caption2`, `fixedSize`, ohne Scrollen) – Lücke 3 |
| Foto 2b | Kamera bei größter Schrift | `screenshots.txt:171`; im Lauf 48130532753 abgelegt (LIESMICH) | **stimmt**, Inhalt ungeprüft |
| Börsen-Ansage nach der Karte / bei Rückkehr | Ansage nach der Foto-Karte (Pause), sonst bei Rückkehr | `Views/BoerseAssistantView.swift:106-108` (`pendingOpenSay`, `@Environment(\.scenePhase)`), `:181-185` (`onChange(of: scenePhase)` → `sayAfterTransition`), `:247-251` (aktiv → `sayAfterTransition`, sonst gemerkt); Karte sagt sich sofort selbst an (`Views/Quiet.swift:99`, `Announce.say`), Pause 0,8 s (`Views/SpokenHelp.swift:19-25`) | **teilweise:** Fall „Foto-Karte + Öffnen-Fehler“ wird jetzt angesagt; Webseiten-Fall bei Rückkehr, wenn die App beim Rücksprung schon nicht mehr „aktiv“ ist. Neu: Die Öffnen-Ansage kommt 0,8 s nach der Karten-Ansage und fällt mitten in deren Satz (Titel + Text) – je nach VoiceOver wird die Karte abgeschnitten oder die zweite Ansage verworfen (unsicher). Rest: Meldet `applicationState` beim `.web`-Fall noch `.active`, läuft `sayAfterTransition` in den App-Wechsel und nichts wird gemerkt. `pendingOpenSay` ist `@State` der Ansicht: verlässt man den Assistenten vor der Rückkehr, entfällt die Ansage (vertretbar). `scenePhase` als `@Environment` in einer Unteransicht ist zulässig. Test nur Wortsuche (`Tests/WW0153AnnouncementsTests.swift:22`) – Lücke 2 |
| Marke vor Material | bestimmt die Marke die Stufe, nennt der Grund die Marke | `Sources/Selling.swift:161-163` (vor dem Material-Grund `:164-166`), `confidenceReason` `:173-177`; Test mit echtem Aufruf `Tests/WW0159LueckenTests.swift:45-55` (`brandConfidence = "low"`); bestehender Material-Test auf `brandConfidence = "high"` gestellt (`:31`) | **stimmt.** Deckt leere und „low“-Marke; bei „medium“ und unbekanntem Material steht „Material nicht erkennbar“ – beide senken dann auf „mittel“, Grund vertretbar |
| `APP.md` Gerätetest-Punkt | Teilerfolg und Rücknahme beschrieben | `APP.md:55` | **stimmt** |

## 1c. Prüfung von `SOLL.md` Abschnitt 0 (WW-0162)

Quelle Masterplan: `docs/masterplan/Wiederwert-Masterplan.html` auf `cznay1` (Commit `7b2c8d5c`, 7.12. 22:43 UTC; Seite selbst: „Nr. 1, 7.12.2026, 23:50 Uhr“, also Ortszeit; keine höhere Nummer vorhanden, `docs/masterplan/verlauf/` nur `-01-`).

**Sachlich richtig (Fundstellen geprüft):** Zielsatz wörtlich; E1–E8, E10 richtig wiedergegeben (E9, E11, E12 nur indirekt in 0.2/0.3 – vertretbar, Arbeitsregeln); sieben Börsen angelegt (`Sources/Boerse.swift:100-101`); Tagesgrenze 10, Ausschalter (`Sources/BoerseSafety.swift:6`, `:13`); Fotostapel bis 40 Artikel/120 Fotos (`Sources/PhotoStack.swift:89`, `:92`; die Tabelle nennt `Views/PhotoStackSheet.swift`, die Zahlen stehen in `PhotoStack.swift`); `BulkPrice.swift`, `SoldElsewhere.swift`, `Views/StackCountFilters.swift`, `ResultPreselect.swift`, `Views/BoerseBoardSheet.swift` vorhanden; Einrichtung beim ersten Weitergeben `Views/ItemResultView.swift:1069-1071` (auch `Views/StackView.swift:929`); `NewSurface.swift:9`; Kommentar „Umstellen entscheidet der Inhaber“ `proxy/src/recipes/resale.ts:474`; Beispielpreise 4,99/39,99, 7 Tage (`Sources/Recipe.swift:51-55`); Prüfliste Preismodell und Prüfplan Direktvergleich liegen auf `cznay1` (`docs/branche/zugang2/…`). E1 gegen CI („Vorrang GainPlate abwarten“, Job im Fotolauf 48130532753) ehrlich als „umgekehrt“ benannt. Meilensteine: nur die ersten drei übernommen, als Schätzung gekennzeichnet – richtig.

**Fehler bzw. Widersprüche:**

1. **Lesefehler „Teilen als Hauptknopf“** (`SOLL.md:49`). Im Masterplan steht unter „Raus aus dem Hauptweg“: „Kopier-Assistent (nur Notweg), Teilen als Hauptknopf, Einrichtungsfragen vor dem ersten Inserat, Pflicht ‚Preis ergänzen‘“ – also soll auch der Teilen-Knopf als Hauptknopf weg (Ersatz: Veröffentlichen im App-Fenster, E2). Abschnitt 0 führt „Teilen-Knopf ist Hauptknopf“ als Ist-Stand ohne Abweichung auf und bewertet die Zeile „teilweise“. Richtig wäre: Abweichung, hängt wie der Kopier-Assistent an E2/E6 (App-Fenster), also nicht ohne Zugang 2 lösbar.
2. **Kopf veraltet** (`SOLL.md:3-5`): „Code-Stand … @ `382c779e`“ und „Punktzahl zuletzt geprüft 86,5 (30.11.)“, während Abschnitt 0 sich auf `b0028aa6` stützt – zwei Code-Stände in einer Datei; Messlatte Nr. 5 (jede Punktzahl nennt Fassung und Code-Stand).
3. **Widerspruch zu Abschnitten darunter, nur pauschal gelöst** („Wo die Abschnitte 1 bis 17 dem widersprechen, gilt dieser Abschnitt“, `SOLL.md:31`): Anspruch (Abschnitt 1) ohne „ein Tipp auf mehrere Börsen“; **P4** (`SOLL.md:166`) und Abschnitt 11 (`:266-272`) setzen Kopieren und das Teilen-Menü als Übergabe-Weg, Abschnitt 13 ebenso. Nach E2 wären das Notwege; welche Pflichtzeile sich dadurch ändert (oder neu entsteht, z. B. „Veröffentlichen im App-Fenster“), sagt Abschnitt 0 nicht. Für die Zählung gilt daher weiter P4 wie bisher (keine Punktänderung); die Zeilen 5–7 sind gegen den Masterplan **nicht** nachgeführt.
4. **0.1 Zeile Kaskade** (`SOLL.md:47`): „Stapel ab 2“, „Häkchen-Tafel ab 2 Börsen“ – vorhanden ja, ob die Schwellen „ab 2“ im Code gelten, ist nicht belegt (nicht geprüft, unsicher).
5. 0.3 erster Punkt („Börsen-Einrichtung erst ab dem dritten Inserat“) = WW-0163, nicht eingemischt; am Code-Stand offen (Lücke 6).

## 1. Teil A, Punkt für Punkt

Schema wie 17:30. Geändert gegenüber 17:30: **fett** (nur Begründungen, keine Zahl).

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:47`, `APP.md` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | Preis in App Store Connect (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:49-50` |
| A6 | 2 | 1 | 2 | Foto 5. | Kern `CoreSettingsView.swift` |
| A7 | 2 | 1 | 2 | Unverändert; (b) nur, wenn Foto 3 die Zeile zeigt. | `Sources/PriceChoice.swift:75-80`, `Sources/Selling.swift:151-171` |
| A8 | 2 | 1 | 1 | **Rest von 17:30 (Reihenfolge der Gründe) geschlossen: Marke vor Material (WW-0161).** (b) bleibt 1: Demo zeigt „Weil“ nur an der Marke. | `Sources/Selling.swift:161-166`, Test `Tests/WW0159LueckenTests.swift:45-55` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md` Abschnitt 3 |
| A10 | 2 | 1 | 1 | Unverändert. | `Views/ItemResultView.swift` |
| A11 | 2 | 1 | 2 | Foto 4. | `Sources/FactPick.swift:119-135` |
| A12 ⛔ | 2 | 1 | 1 | Unverändert. | `Views/ItemResultView.swift`, `Sources/ResultPreselect.swift` |
| A13 | 2 | 1 | 2 | Unverändert; (b) nur mit Foto 3. | `Views/ItemResultView.swift`, `Sources/PriceChoice.swift:86-92` |
| A14 | 2 | 1 | 2 | Foto 3. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | Unverändert. | `Views/StackView.swift` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | **Kamera-Satz kürzer (282 Zeichen), Inhalt weiter datenblatt-genau („dein Text“ deckt Tippen und Diktat).** Bleibt teilweise wegen der Datenschutzseite (Inhaber) und der Lesbarkeit bei größter Schrift (Lücke 3). | `Resources/de.lproj/Localizable.strings:62`, `APP.md` Datenblatt |
| A21 ⛔ | 2 | 1 | 2 | Foto 1. | `core.consent.*` |
| A18 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:167-229` |
| A19 ⛔ | 1 | 1 | 1 | **Stiller Verlust beim Einlesen beseitigt, Börsen-Ansagen erweitert, Foto 2b, gemessene Layout-Tests (WW-0160/0161).** Am Gerät unbelegt; offen bzw. neu: Lücken 1–5 in 5b. | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert gegenüber 17:30.

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| B4.1 | 2 | 1 | 2 | Foto 3: Reiter, Euro. | `Sources/BoerseSetup.swift` |
| B4.2 | 2 | 1 | 2 | Quelle unter dem vorgewählten Preis (Foto 3). | `Views/ItemResultView.swift`, `Localizable.strings:691-698` |
| B4.3 | 2 | 1 | 2 | Foto 3: Inseratstext. | `Sources/BoerseAssistant.swift` |
| B4.4 | 2 | 1 | 1 | Unverändert. | `Views/BargainView.swift` |

Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich; Abschnitt 0 hat die Zeilen 5–7 nicht verändert (siehe 1c Nr. 3). F8 bleibt Code 2 / gezählt 1 (Sicherung gebaut; Anzeige nach dem Einlesen unter iOS 17 am Gerät unbelegt, jetzt ohne Absicherung im Code – Lücke 1). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 17:30) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Ergebnis/Formular | Grund am Preis nennt die Marke, wenn sie die Stufe bestimmt (`Selling.swift:161-163`) | – |
| Kamera | Satz 314 → 282 Zeichen; Foto bei größter Schrift (2b) | Satz bei größter Schrift vermutlich höher als der Bildschirm (Lücke 3, unsicher bis Foto 2b geprüft) |
| Stapel/Teil | Kein Neuaufbau mehr, offenes Teil und Eingaben bleiben | Nach dem Einlesen evtl. keine neuen Teile bis zum Neustart (iOS 17; Lücke 1) |
| Börsen-Assistent | Öffnen-Fehler auch mit Foto-Karte angesagt; Webseiten-Fall bei Rückkehr | Zweite Ansage überlagert die Karte nach 0,8 s; Rest-Wettlauf beim Webseiten-Fall (Lücke 2) |
| Sicherung | Gerätetest-Punkt nennt Teilerfolg (`APP.md:55`) | siehe Stapel |
| Ganze App | Vier gemessene Layout-Tests (WW-0160), Lauf 48119783483 grün | Ansage-Regeln und Bildschirm-Nutzung der Helfer weiter nur Wortsuche (Lücke 4) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 6 Lücken der Bewertung von 17:30 UTC

| Nr. | Lücke | Stand | Fundstelle / Beleg |
| --- | --- | --- | --- |
| 1 | Neuaufbau nach dem Einlesen verwirft offene Arbeit im Stapel-Reiter | **geschlossen (durch Rücknahme)** | `Views/RootView.swift:31-36` ohne `.id(stackGeneration)`; Test `Tests/WW0159LueckenTests.swift:39`. Folge: Grundproblem von 16:03 Nr. 3 wieder offen – neue Lücke 1 |
| 2 | Kamera-Satz 314 Zeichen, kein Foto bei größter Schrift | **teilweise** | 282/258 Zeichen (`de.lproj:62`, `en.lproj:62`), Grenze 285 (`Tests/WW0138CapturePrivacyTests.swift:40`), Foto 2b (`screenshots.txt:171`, Lauf 48130532753). Vorschlag ≈ 160 / ≤ 200 nicht erreicht – Lücke 3 |
| 3 | Börsen-Assistent: Öffnen-Fehler unter Foto-Karte stumm, Webseiten-Fall bei Rückkehr stumm | **teilweise** | `Views/BoerseAssistantView.swift:181-185`, `:247-251`. Beide Fälle jetzt angesagt; neu: Überlagerung mit der Karten-Ansage; Rest-Wettlauf bei `.web` – Lücke 2 |
| 4 | Grund „Material nicht erkennbar“ verdrängt den Marken-Grund | **geschlossen** | `Sources/Selling.swift:161-163`, Test `Tests/WW0159LueckenTests.swift:45-55` (echter Aufruf) |
| 5 | Kein Neuaufbau nach Teilerfolg; Gerätetest-Punkt veraltet | **geschlossen (Doku)** | `APP.md:55` (Rücknahme und Teilerfolg beschrieben). Das Senden nach Teilerfolg ist mit dem Wegfall des Neuaufbaus gegenstandslos; der Teilerfolg ist Teil der neuen Lücke 1 |
| 6 | Barrierefreiheits-Tests nur Quelltext-Suche | **teilweise** | Neu: `Tests/WW0160LayoutBehaviourTests.swift` (vier Messungen mit `UIHostingController`, grün in 48119783483). Weiter Wortsuche: `Tests/WW0153AnnouncementsTests.swift:19-24`, `WW0154LargeTypeRowsTests.swift`, `WW0155TapTargetsTests.swift`, `WW0159LueckenTests.swift:37-42` (prüft jetzt auch einen Satz in `APP.md`) – Lücke 4 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar.

1. **Nach „Sicherung einlesen“ keine Absicherung mehr, dass die Teile ohne Neustart erscheinen (iOS 17; wieder offen durch die Rücknahme).** Fundstelle: `Views/BackupView.swift:94-102` (Einlesen über `StackBackup.read(url, container:)` mit eigenem Datenkontext, danach nur Meldung), `Views/RootView.swift:31-36` (kein Neuaufbau), `Views/StackView.swift:15` (`@Query` im Hauptkontext), `APP.md:55` (nur Gerätetest-Punkt). Unter iOS 17 übernimmt `@Query` Speicherungen aus einem anderen `ModelContext` bekanntlich nicht immer sofort; dann zeigt die Meldung „n Teile eingelesen“, der Stapel aber nichts (unsicher, nur am Gerät belegbar; iOS 17 ist Mindestziel). Warum: Nr. 40 (sichtbares Ergebnis jeder Handlung), A19, F8. Vorschlag: Mittelweg aus 17:30 bauen – die Liste mit der `@Query` in eine eigene Unteransicht innerhalb des `NavigationStack` legen und nur ihr ein `.id(listGeneration)` geben; Zähler per Benachrichtigung nach `.success` (added > 0) **und** `.partial(saved > 0)` erhöhen; Suche, Filter, offenes Teil bleiben in `StackView`. Alternativ nach dem Einlesen im Hauptkontext einmal `fetch` + `processPendingChanges`. Test: reine Regel „wann neu laden“ (Ergebnis → Bool) mit Verhaltenstest. **S–M**
2. **Börsen-Assistent: Öffnen-Ansage überlagert die Foto-Karte; Webseiten-Fall kann weiter verloren gehen.** Fundstelle: `Views/BoerseAssistantView.swift:243-251` (erst `photoNotice` setzen → Karte erscheint und sagt sich sofort an, `Views/Quiet.swift:99`; dann bei aktiver App `Announce.sayAfterTransition` nach 0,8 s, `Views/SpokenHelp.swift:19-25`), `:181-185` (Nachholen nur, wenn vorher gemerkt). Die Karten-Ansage (Titel + Satz) dauert länger als 0,8 s; die zweite Ansage unterbricht sie oder wird von VoiceOver verworfen (unsicher, gerätabhängig). Bei `.web` wird nur gemerkt, wenn `applicationState` beim Rücksprung schon nicht `.active` ist; sonst geht die Ansage in den App-Wechsel. Warum: A19, Nr. 40 (was Sehende sehen, hört VoiceOver – vollständig). Vorschlag: Bei Foto-Karte die Karte mit `announces: false` zeigen und **eine** verbundene Ansage („Fotos nicht abgelegt … App nicht geöffnet …“) senden; bei `.web` die Ansage **immer** merken und nur bei `scenePhase == .active` sprechen (die Webseite öffnet immer außerhalb). Regel als reine Funktion (Ergebnis, Foto-Hinweis?, → Text und Zeitpunkt) mit Verhaltenstest statt Wortsuche (`Tests/WW0153AnnouncementsTests.swift:22`). **S**
3. **Kamera-Satz bei größter Schrift: 282 Zeichen unter dem Auslöser, ohne Scrollen (App-Store-Stand; unsicher bis Foto 2b geprüft).** Fundstelle: `Resources/de.lproj/Localizable.strings:62` (282; en 258), gesetzt ohne Schalter `Sources/Recipe.swift:147`; Kern-Darstellung `caption2` + `fixedSize` unter dem Auslöser ohne `ScrollView` (`Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift:266-273`, `:361`, unverändert); Grenze 285 (`Tests/WW0138CapturePrivacyTests.swift:40`). Schätzung wie 17:30: bei AX5 etwa 18–20 Zeilen, höher als der freie Platz. Warum: A19 ⛔, A17, Nr. 39.9 (größte Schrift gleichwertig). Vorschlag: Satz auf das Nötigste (≈ 160–180 Zeichen; Einzelheiten stehen in Begrüßung und Zustimmung), Testgrenze ≤ 200; Ergebnis an Foto 2b prüfen lassen. Scrollen oder Zeilengrenze wäre Kern-Arbeit, gehört nicht hierher. **S**
4. **Ansage-Regeln und Nutzung der Großschrift-Helfer weiter nur Wortsuche.** Fundstelle: `Tests/WW0153AnnouncementsTests.swift:19-24`, `Tests/WW0154LargeTypeRowsTests.swift`, `Tests/WW0155TapTargetsTests.swift`, `Tests/WW0123AnnounceOnlyNewTests.swift:29`, `Tests/WW0135AnnounceRestTests.swift:15`, `Tests/WW0159LueckenTests.swift:37-42` (prüft einen Doku-Satz in `APP.md`). WW-0160 misst die Helfer selbst, nicht ob die Bildschirme sie nutzen und nicht die Ansagen. Warum: Nr. 10 (was ein Beleg ist), Nr. 21 (Stufe „in diesem Stand geprüft“), A19. Vorschlag: Ansage-Entscheidungen als reine Funktionen herausziehen (Börsen-Assistent, Sicherung, Karten) und mit Eingabe/Ausgabe testen; zwei bis drei Bildschirm-Zeilen (Kaufpreis-Zeile, Preiszeile im Stapel) mit derselben `UIHostingController`-Messung bei `.accessibility5` prüfen. **M**
5. **`SOLL.md`: Lesefehler und nicht nachgeführte Pflichtzeilen nach Abschnitt 0.** Fundstelle: `SOLL.md:49` („Teilen-Knopf ist Hauptknopf“ ohne Abweichung, Masterplan: raus aus dem Hauptweg), `SOLL.md:3-5` (Kopf: Code-Stand `382c779e`, Punktzahl 86,5 vom 30.11.), `SOLL.md:31` (pauschaler Vorrang), `SOLL.md:166` (P4), Abschnitte 1, 11, 13. Warum: Nr. 5 (Maßstab einfrieren: Fassung und Code-Stand), Nr. 3 (enger, prüfbarer Anspruch), Nr. 41 (Kaskade). Vorschlag: Zeile 49 als Abweichung „hängt an E2/E6“ führen; Kopf auf `203fbef4` und letzte Bewertung (diese oder 17:30) setzen; in Abschnitt 0 eine kurze Liste „geänderte Pflichtzeilen“ (P4 → Notweg; neue Zeile Veröffentlichen im App-Fenster als „später, an E6“; Anspruch ergänzen), damit die Zählung dem Masterplan folgt. Nur Doku. **S**
6. **Börsen-Einrichtung beim ersten Weitergeben statt ab dem 3. Inserat** (Masterplan „Voreinstellungen ab dem 3. Inserat“, „Einrichtungsfragen raus aus dem Hauptweg“; `SOLL.md` 0.3). Fundstelle: `Views/ItemResultView.swift:1069-1071`, `Views/StackView.swift:929`, `Sources/BoerseSetup.swift:37`. Warum: Nr. 41 (Kaskade), Nr. 33 (wenig Tipper im Hauptweg). Vorschlag: liegt als **WW-0163** vor (nicht eingemischt, hier nicht bewertet); nach dem Einmischen prüfen. **S–M**

Insgesamt: **6 offene Lücken ohne Niels-Bezug** (Anzeige nach dem Einlesen: 1; Ansagen: 2; Datenschutz-Text bei größter Schrift im Store-Stand: 3; Testqualität: 4; Soll-Doku: 5; Kaskade: 6, in Arbeit). Keine liegt nur im Kern, in der CI oder im Vermittler.

**In Arbeit, hier nicht bewertet:** WW-0163 (Einrichtung ab dem 3. Weitergeben), Kern-Sitzung „Inserat baut sich beim Warten auf“.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48130532753 (Code `203fbef4`, Ablage `6585e404`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein. Besonders: **Foto 2b** (Satz, Auslöser und Leiste bei größter Schrift zugleich sichtbar?), Foto 3 (Spanne/Stufe und Quellen-Zeile), Foto 8. Damit Fall (b) (66,1). Jede weitere Code-Änderung an `Apps/Wiederwert` (z. B. WW-0163) macht die Fotos wieder älter als den Code.
- **CI-Pause (außerhalb Apps/Wiederwert):** Nachweis über Wegwerf-Zweig (48119783483) vorhanden; im Fotolauf wartet Wiederwert auf GainPlate („Vorrang GainPlate abwarten“) – entgegen Masterplan E1.
- **Datenschutzseite / Rechtstexte-Abo (E9), Regel für den vorgewählten Preis, Freigabe der neuen Oberfläche (`NewSurface.released`), Abo-Preis (F3, A4).**
- **Gerätetest W-12, VoiceOver und größte Schrift durch Bedienen (Nr. 10):** Sicherung einlesen unter iOS 17 (Teile ohne Neustart sichtbar? auch nach Teilerfolg), Kamera bei größter Schrift, Börsen-Assistent mit VoiceOver (mit/ohne Foto-Hinweis, mit/ohne Börsen-App, Rückkehr aus Safari), Tippflächen, Zeit bis zum Ergebnis (A5/F12).
- **Probe Kleinanzeigen im App-Fenster (E2/E6, WW-0083), Verdeckter Freigabe-Lauf (P10, V2, F5), Direktvergleich (A16), Dienst während der Apple-Prüfung (P14), Wiederholbarkeit (A9, F11), Zwei-App-Fotovergleich (A20), Rundgang mit echter Auswertung ohne Kauf (A1), eBay-Schlüssel.**

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `203fbef4` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft) |
| kein offener Sperrpunkt | **nein:** A19 teilweise; A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Bau und Simulator-Tests am inhaltsgleichen Stand grün (48119783483); kein Rundgang am Gerät |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich: Nach Masterplan Nr. 1 ist die erste einzureichende Fassung „Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster (Meilenstein 2.–6.1.); das ist am Code-Stand nicht gebaut.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `203fbef4` gelesen (über `git show`/`git archive`); kein Bau, kein Simulator, kein Gerät. Läufe über die GitHub-Schnittstelle nachgesehen (Kopf-Stand, Job- und Schrittnamen, Ergebnis), nicht ihre Protokolle. Die Fotos sind verschlüsselt; was sie zeigen, ist aus Schaltern und Demo-Daten abgeleitet. Unsicher und am Gerät zu bestätigen: ob unter iOS 17 die eingelesenen Teile ohne Neustart erscheinen (Lücke 1), wie VoiceOver zwei Ansagen im Abstand von 0,8 s behandelt und was `applicationState` beim Webseiten-Fall meldet (Lücke 2), wie hoch der Kamera-Satz bei größter Schrift wird (Lücke 3, geschätzt; Foto 2b klärt es). Die Schwellen „ab 2“ der Kaskade (1c Nr. 4) habe ich nicht geprüft. WW-0163 nicht gelesen.
