# Wiederwert gegen die Messlatte – Neubewertung 9.12.2026 (11:07 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, zuletzt geändert in `28be1a90` am 6.12., seit 09:18 unverändert; Freigaberegel Nr. 11 aus Fassung 3.1 gilt weiter), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, `docs/SCHLEIFE.md` und `Apps/Wiederwert/SOLL.md` am Code-Stand. Geprüft wurde der Code-Stand **`bc677e77`** (PR 571, WW-0185) mit dem Kern nach PR 555, 559 und **564** (`05ce9e65`, Kamera-Schilder), Ordner `Apps/Wiederwert` und `Packages/PhotoCore`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 09:18 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0918.md`, Stand `ce23bad0`).

Seitdem auf `e4wcma` eingemischt: `05ce9e65` (Kern PR 564, schon 09:18 als Vorbehalt genannt), **`bc677e77` (PR 571, App)**, `df27905e` (Foto-Ablage), `ec37f332` (PR 572, LIESMICH, nur Doku). `git diff --stat ce23bad0 bc677e77 -- Apps/Wiederwert`: 8 Dateien – Quellcode 3 (`Sources/BoerseDirect.swift` 1 Zeile, `Sources/Views/Tone.swift` 5, `Sources/Views/ListingCheckCard.swift` 2), Tests 1 (`Tests/WW0182LueckenTests.swift`, neue Klasse `WW0185DirectTests`), UI-Test 1 (`UITests/PruefBedienhilfenUITests.swift`), Doku 3 (`APP.md`, `SOLL.md`, `docs/ui-rundgaenge.md`). Kern dazwischen nur `CaptureView.swift` (PR 564), Vermittler 0. `git log -1 -- Apps/Wiederwert` auf `e4wcma` = `bc677e77`. Ich habe nur gelesen (`git show`, eigener Worktree am Stand `bc677e77`, danach entfernt), nichts gebaut, nichts am Gerät gesehen. Läufe über `gh run view` und die Job-Protokolle der Läufe 48279570347, 48273662891 und 48269663713 gelesen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `bc677e77`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48282910745 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** PR 571 schließt zwei Lücken von 09:18 ganz (Nr. 2 Regel „eine offene Börse“, Nr. 7 Kontrast-Teil) und drei teilweise (Nr. 1, Nr. 7 Rest, Nr. 8); Nr. 3, Nr. 4, Nr. 5, Nr. 6 sind im Code unverändert offen. Kein gezählter Punkt steigt: A19 ⛔ bleibt im Code 1 (Begründung 1c), alles andere hängt gezählt am Gerät (W-12), an echter Auswertung und am Foto-Prüfvermerk.
- **Kein Punkt sinkt.** Keine Verschlechterung im Verhalten gefunden. Eine Verschlechterung in der Prüf-Ausgabe (neuer Befund 1) senkt keinen Punkt, macht aber die Ergebnisseite in der Bedienhilfen-Prüfung teilweise unsichtbar.
- **Bedienhilfen-Prüfung – Korrektur meiner Lesart von 09:18:** Ich hatte die 44 „Contrast failed“ als „die glaubwürdigsten“ Befunde eingestuft. Die neuen Läufe zeigen, dass der weitaus größte Teil davon **Messfehler** war: Die Prüfung lief, während die Seite noch einblendete. Belege (selbst gelesen):
  - 48269663713 (Kopf `41dc8d85`, WW-0185 Teil 1 = Zweittext deckend, auf Kern 564, **ohne** Wartezeit): 91 Befunde, **55 Contrast failed**, darunter Kamera-Schilder trotz undurchsichtiger Fläche (Kern 564) und fast jeder Text der Ergebnisseite in allen drei Aussehen.
  - 48273662891 (`6af0ef61`, Teil 3 = 2 s Wartezeit): 38 Befunde, **4 Contrast failed**, alle „Kopieren“ (hell und dunkel, je zweimal). Lauf rot nur wegen eines Unit-Tests (`WW0182LueckenTests.swift:17`, alte Erwartung zur neuen Börsen-Regel), nicht wegen der UI-Tests.
  - **48279570347** (`27348a4e`, Teil 4 = „Kopieren“ in `Color.quietText`; inhaltsgleich mit `bc677e77`, `git diff --stat 27348a4e bc677e77 -- Apps/Wiederwert Packages proxy` = nur `project.yml` 2 Zeilen; Kern 564 enthalten): `success`, „Executed 8 tests, with 0 failures“, „** TEST SUCCEEDED **“; **34 Befunde, 0 Contrast failed** (Text clipped 25, Contrast nearly passed 4, Dynamic Type teilweise 3, Hit area too small 2).
  - Folge: Die Teil-1-Änderung (deckendes Zweitgrau) hat **messbar nichts gesenkt** (82 → 91); die Senkung kam aus der Wartezeit plus „Kopieren“. Die deckende Farbe ist trotzdem richtig (rechnerisch ≥ 4,5:1 in `Tests/WW0105ToneContrastTests.swift:35-47`), aber ihr Nutzen ist durch die Prüfung nicht belegt. **Die 25 „Text clipped“ sind in allen vier Läufen genau gleich** (82, 91, 38, 34) – also keine Einblend-Artefakte, sondern stabile Befunde (echt oder Fehlalarm) und **unbearbeitet**.
- **Belegfotos: gültig nach Zeit-Regel, Vorbehalt von 09:18 erledigt.** Fotolauf **48282910745** (Workflow „Bildschirmfotos“, Kopf `bc677e77247f…`, gestartet 10:36:43 UTC, 8 s nach dem Commit; alle 7 Jobs `success`), abgelegt mit `df27905e` (11:07:56 UTC) in `qa/privat/Wiederwert-1.enc` (29,98 MB); LIESMICH (`ec37f332`, PR 572) nennt Lauf, Stand `bc677e77` und Kern 564. Die Kamera-Fotos 2/2b zeigen jetzt den Kern **nach** PR 564. **Inhalt aller Fotos ungeprüft** (alle acht Zeilen „offen“, `docs/qualitaet/Wiederwert/LIESMICH.md:21-28`).
- **Bau und Tests:** Lauf 48279570347 grün (Unit- und UI-Tests im selben Job; der rote Vorlauf 48273662891 zeigt, dass Unit-Tests dort mitlaufen). Job „Kern-Tests“ in diesem Lauf `skipped` – Kern 564 ist hier nur mitgebaut, nicht durch Kern-Tests geprüft. Die `QA-TIPPS`-Zeilen der Hauptwege stehen weiter nicht im behaltenen Protokoll-Ende; das ist jetzt in `docs/ui-rundgaenge.md:15` offen benannt (Wege gelten über die bestandenen Zusicherungen).
- **Von den 8 Lücken von 09:18 (5b): 2 geschlossen** (Nr. 2; Nr. 7 Kontrast-Teil), **3 teilweise** (Nr. 1, Nr. 7 Rest, Nr. 8), **4 offen** (Nr. 3, Nr. 4, Nr. 5, Nr. 6). Einzelheiten 5a.
- **Neu gefunden (eigene Prüfung):**
  1. **Befunde der Ergebnisseite außer Kontrast verschwinden aus der Ausgabe.** `UITests/PruefBedienhilfenUITests.swift:39` filtert jede Zeile mit „(Ergebnis)“ aus `QA-A11Y-BEFUND`; `QA-A11Y-KONTRAST` (`:108-110`) nimmt nur `auditType == .contrast`. „Text clipped“, „Dynamic Type teilweise“ (3, keiner davon im Protokoll zu sehen – 09:18 war es „Schließen“) und „Hit area“ auf der wichtigsten Seite sind damit nur noch in der Summe enthalten, nicht mehr benannt. → 5b Nr. 1.
  2. **Die zwei verbliebenen Kontrast-Hinweise der Ergebnisseite haben kein Element** („hell/dunkel ohne Element: Contrast is not high enough for SwiftUI.AccessibilityNode unless font size is larger“) – so nicht behebbar und nicht als Fehlalarm einzuordnen. Klein. → 5b Nr. 1.
  3. **Wartezeit ist eine feste Pause** (`PruefBedienhilfenUITests.swift:97-100`, `Thread.sleep(2.0)`), keine Prüfung, dass die Einblendung vorbei ist. Wirkung im Lauf belegt (55 → 0), aber bei langsamerem Rechner kann sie wieder zu kurz sein; ein Rückfall würde wieder als Kontrastfehler erscheinen statt als Messproblem. Klein. → 5b Nr. 1.
  4. **Doku zur Übergabe-Regel veraltet durch PR 571 selbst.** `APP.md:60` beschreibt noch „Ist genau eine Börse gewählt oder die zuletzt selbst gewählte noch gewählt …“; die neue Regel „nur noch eine offene Börse öffnet direkt“ (`Sources/BoerseDirect.swift:18-19`) fehlt. Dazu `SOLL.md:3` (Code-Stand `ce23bad0`), `SOLL.md:585` („meldet weiter Kontrast-Befunde … Lauf 48258616740“ – jetzt 0 Contrast failed), `docs/ui-rundgaenge.md:36-41` (Lauf 48279570347 mit 34 Befunden fehlt, obwohl er im Aufgabenblatt `koordination/aufgaben/in-arbeit/WW-0185-bedienhilfen-kontrast.md` steht), `Sources/Views/Tone.swift:46` (Kommentar „dunkel macht es das System selbst“ stimmt nicht mehr). → 5b Nr. 7.
  5. **„Erhöhter Kontrast“ dunkel jetzt fest verdrahtet, aber ungetestet.** `Sources/Views/Tone.swift:44-45` (0xD1D1D6) ersetzt das Systemgrau; `Tests/WW0112HighContrastTests.swift:57-66` prüft ≥ 7:1 nur hell. Rechnerisch auf dunklem Grund weit über 7:1, also kein Fehler, nur ohne Absicherung. Klein. → 5b Nr. 1.
- **Sperrpunkte:** A21 im Code erfüllt, Wortlaut nur per Foto (ungeprüft). A12 im Code erfüllt (Regelfrage beim Inhaber). **A19 teilweise** (Kontrast im Simulator jetzt ohne harten Befund; 25 „Text clipped“, 3 Dynamic Type, 2 Tippflächen unbearbeitet; Prüfung ohne Abbruch; Sicherung iOS 17 offen; nichts am Gerät). A1 im Code erfüllt, echte Auswertung fehlt. A4: Bezahlseite in keinem Rundgang und nicht in der Bedienhilfen-Prüfung. A20 im Code erfüllt, Zwei-App-Fotovergleich fehlt. **Freigabe: nein.**
- **Wichtig, unverändert:** Alles Neue gilt nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`). Rundgänge und Bedienhilfen-Prüfung starten mit `-newSurface YES`.
- **Nicht eingemischt, nicht gewertet:** `origin/claude/konto1-ww-0186` (1 Commit `07a931a7` über `e4wcma`, `Sources/Views/BoerseAssistantView.swift` +7, `Sources/Views/ItemResultView.swift` +5: VoiceOver-Fokus auf die Börsen-Karte nach „Andere Börse wählen“; Karte nutzt dieselbe „schon da“-Regel wie die Tafel). Zielt auf 5b Nr. 3 und Nr. 5; Lauf läuft. Erst nach Einmischen und grünem Nachweis zu werten; jedes Einmischen macht die Fotos von 48282910745 wieder älter als den Code.

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: LIESMICH `ec37f332`. Lauf **48282910745**, Code `bc677e77` (mit Kern 564), abgelegt `df27905e` (`qa/privat/Wiederwert-1.enc`). Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung unverändert:

| Nr. | Pflichtfoto | Schalter | Hebt im Fall (b) |
| --- | --- | --- | --- |
| 1 | Zustimmung | `privat-beleg-1-zustimmung` | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` | nichts (A17 teilweise); zeigt jetzt die Kamera **nach** Kern PR 564 |
| 3 | ganzes Ergebnis | `privat-beleg-3a/3b` | A14, B4.1, B4.3, P1, P12, A7, A13, B4.2 (die letzten drei nur, wenn die Preis-Zeilen sichtbar sind) |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | A6 |
| 6 | Bezahlseite | `privat-beleg-6-bezahlseite` | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | nichts (A19 teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | nichts (A19 teilweise) |

Für Zugang 2 bei Foto 7 und 8: auf Zweittexte (jetzt deckendes Grau), das gesperrte „Kopieren“ und abgeschnittene Texte achten – genau dort sagt die Prüfung nichts mehr Benanntes (neuer Befund 1). Rundgang-Anhänge (`privat-boerse-*`, `privat-tipps-*`) liegen weiter nur im nicht hochgeladenen xcresult (`docs/ui-rundgaenge.md:16`) und zählen nicht.

## 1b. Nachprüfung von PR 571 (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| Teil 1 | Zweittext dunkel deckend | `Sources/Views/Tone.swift:39-49`: dunkel 0xA1A1A6, bei „Erhöhter Kontrast“ 0xD1D1D6 (wie `SurfaceStyle.secondaryText`); hell unverändert. Rechen-Test `Tests/WW0105ToneContrastTests.swift:35-47` (≥ 4,5:1 auf Grund, Karte, Tönung, hell und dunkel) | **stimmt.** Messbarer Effekt in der Prüfung nicht isolierbar (91 statt 82 Befunde im Lauf nur mit Teil 1); dunkel „Erhöhter Kontrast“ ohne ≥ 7:1-Test (neuer Befund 5) |
| Teil 1 | Kontrast der Ergebnisseite mit Aussehen und Beschreibung | `UITests/PruefBedienhilfenUITests.swift:19-20`, `:37-38`, `:108-110` (`QA-A11Y-KONTRAST <Aussehen> <Element>: <Beschreibung>`) | **stimmt** für Kontrast; gleichzeitig fallen alle anderen Befunde der Ergebnisseite aus der Ausgabe (`:39`, neuer Befund 1) |
| Teil 2 | eine offene Börse öffnet direkt | `Sources/BoerseDirect.swift:17-21`: `open.count == 1 → open[0]` vor der `last`-Regel; Tests `Tests/WW0182LueckenTests.swift:15-25` (Vinted schon da → Kleinanzeigen; drei gewählt, eine schon da → Karte), `:47-54` `WW0185DirectTests` (drei gewählt, nur eBay offen → eBay; zwei offen ohne `last` → Karte) | **stimmt**, Lauf grün. Genau der 09:18 beschriebene Fall ist getestet. Tafel-Regel `remembersChoice: false` (`Sources/Views/BoerseBoardSheet.swift:123`) weiter ohne Test |
| Teil 2 | Doku an Messung | `SOLL.md:269` (bis Safari, 2 Tipps), `:585`; `APP.md:58`; `docs/ui-rundgaenge.md:15`, `:39-40`, `:46` | **teilweise:** 09:18-Punkte zu `SOLL.md:269`, `APP.md:58`, `ui-rundgaenge.md:15` erledigt; neu veraltet `APP.md:60`, `SOLL.md:3`, `:585`, `ui-rundgaenge.md:36-41` (neuer Befund 4) |
| Teil 3 | Prüfung misst erst, wenn die Seite steht | `PruefBedienhilfenUITests.swift:97-100` (`wait(for: .runningForeground)`, dann `Thread.sleep(2.0)`) | **stimmt**, Wirkung belegt (55 → 4 → 0 Contrast failed; „Potentially inaccessible text“ 2 → 0). Feste Pause statt Bedingung (neuer Befund 3) |
| Teil 4 | „Kopieren“ gesperrt lesbar | `Sources/Views/ListingCheckCard.swift:210-217`: `.foregroundStyle(allConfirmed ? theme.accent : Color.quietText)`, `.disabled(!allConfirmed)` bleibt; VoiceOver hört weiter „gedimmt“ | **stimmt**; Lauf 48279570347 ohne „Kopieren“-Befund. Gesperrt bleibt von frei (Akzentfarbe) unterscheidbar |
| Teil 4 | Test WW-0182 an neue Regel | `WW0182LueckenTests.swift:17-21` | **stimmt** (Grund für den roten Vorlauf 48273662891) |
| Abnahme | „nur `Apps/Wiederwert`, Kern und CI unverändert“ | `git diff --stat 05ce9e65 bc677e77 -- Packages .github` leer | **stimmt** |

## 1c. Was die Bedienhilfen-Prüfung (Lauf 48279570347) für A19 belegt und was nicht

**Zahlen (aus `QA-A11Y-*`):** 34 Befunde – Text clipped 25, Contrast nearly passed 4, Dynamic Type teilweise 3, Hit area too small 2. Benannt im Protokoll: Stapel leer (Begrüßungssatz, „Teil fotografieren“, Suchfeld abgeschnitten), Kamera (ein „Text clipped“ ohne Bezeichnung „“), Einstell-Hilfe (fünf abgeschnitten: Überschrift „Bei Kleinanzeigen einstellen“, Hauptknopf „Preis kopieren und Kleinanzeigen öffnen“, Beschreibung, zwei Hilfe-Absätze), Profil („Nicht angeben“ abgeschnitten, „Verkaufen“ knapp, eine Tippfläche ohne Element), Ergebnis (zwei Kontrast-„knapp“ ohne Element). Nicht benannt: alle übrigen Ergebnis-Befunde (neuer Befund 1).

**Belegt:**
- Bei ruhender Seite meldet Apples Prüfung im Simulator auf den fünf geprüften Seiten in hell, dunkel und größter Schrift **keinen harten Kontrastfehler** mehr (Kern 564 eingeschlossen). Damit ist der Kontrast-Teil von A19 („dunkler Modus“) im Simulator erstmals gemessen gestützt; die 09:18 dafür verlangte Bedingung („Kontrast-Befunde behoben oder einzeln als Fehlalarm belegt“) ist erfüllt.
- Der Vergleich 48269663713 → 48273662891 (gleiche Farben, nur Wartezeit) belegt, dass die früheren Kontrast-Zahlen (44 bzw. 55) überwiegend Einblend-Artefakte waren. Die Aussage im Aufgabenblatt „Kontrastfehler sogar bei Schwarz auf Weiß“ ist mit den Einzelzeilen von 48269663713 vereinbar (z. B. „hell ‚Schließen‘“, „hell ‚Du bestätigst …‘“); ein Bild dazu habe ich nicht gesehen.
- Beenden-Test weiter grün mit sauberem Neustart.

**Nicht belegt bzw. offen:**
- **25 „Text clipped“ unverändert** über alle Läufe – Anteil echt/Fehlalarm nicht entschieden. „Teil fotografieren“ und Begrüßung im leeren Stapel, „Nicht angeben“ im Profil und Überschrift/Hauptknopf der Einstell-Hilfe bei größter Schrift sind wahrscheinlich echt; lange Beschreibungen in Rollansichten vermutlich Fehlalarm. Das Kriterium A19 nennt „nichts abgeschnitten“ ausdrücklich.
- **3 Dynamic Type, 2 Tippflächen** – ohne Ort im Protokoll (Ergebnis gefiltert) bzw. ohne Element (Profil).
- **Kein Prüfschritt:** `return true` (`PruefBedienhilfenUITests.swift:111`); ein grüner Lauf sagt über Bedienhilfen weiter nichts aus. Jetzt, da der Kontrast auf 0 steht, wäre der Zeitpunkt, wenigstens „Contrast failed“ scharf zu schalten.
- **Nicht geprüft:** Fragebogen, Zustimmung, Bezahlseite (A3/A4 ⛔), Häkchen-Tafel, Einnahmen, „Angebot prüfen“; VoiceOver-Reihenfolge; iOS 17 (Sicherung); Gerät.

**Urteil A19 ⛔:** bleibt **1 / 1 / 1**. Fortschritt ja (Kontrast), aber „nichts abgeschnitten, große Schrift“ ist mit 25 unbearbeiteten Befunden nicht erfüllt, die Sicherung unter iOS 17 ist offen, und nichts ist am Gerät bestätigt. Für 2 braucht es: „Text clipped“ sortiert und die echten behoben, Prüfung scharf mit begründeter Ausnahmeliste, Ergebnisseite wieder vollständig ausgegeben, Sicherung iOS 17, Bestätigung am Gerät.

## 1d. Was die UI-Rundgänge belegen und was nicht

Unverändert gegenüber 09:18 (`UITests/HauptwegeUITests.swift` in PR 571 nicht geändert): Erststart, zweites Teil, Tafel, erste Übergabe, Übergabe bis Kleinanzeigen-Webseite in Safari (≤ 2 Tipps), Rückkehr, „Andere Börse wählen“; alle 8 UI-Tests grün in 48279570347. Der neue Fall „nur eine Börse offen → direkt“ ist **nur als Unit-Test** belegt, nicht als Rundgang. Beenden-Test: Auslöser 11,70 s, Beenden 12,09 s (0,39 s) – weiter ohne Nachweis, dass die Auswertung lief (`PruefBedienhilfenUITests.swift:118-124`). Weiter **nicht** belegt: echte Auswertung, installierte Börsen-App, Bezahlseite, Gerät, VoiceOver, iOS 17, Tafel mit abgehaktem Teil, zweites „Inserat weitergeben“ am selben Teil, „Andere Börse“ mit `isHittable` (`HauptwegeUITests.swift:133` weiter `waitForExistence`).

## 1e. Messlatte Nr. 33 „Übergabe mit einem Tipper“ – Stand

| Teil von Nr. 33 | Stand | Beleg |
| --- | --- | --- |
| ein Tipp vom Ergebnis in die Einstell-Hilfe (ab dem zweiten Teil) | im Simulator belegt | `HauptwegeUITests.swift` (unverändert) |
| „ein Knopf übergibt an die Plattform“ | im Simulator belegt (Webseite) | Lauf 48279570347 grün |
| „Plattform vorausgewählt, nichts zweimal gefragt“ | **jetzt auch bei genau einer übrig gebliebenen Börse direkt** (09:18 Nr. 2 erledigt); falsche Börse ausgeschlossen | `Sources/BoerseDirect.swift:17-21`, `Tests/WW0182LueckenTests.swift:47-54` |
| Installierte Börsen-App | nicht geprüft | W-12 |
| Zeit gegen KI-Chat | nicht gemessen | `SOLL.md` Abschnitt 11 |

Punkte bewegt das nicht (Nr. 33 ohne eigene Punktzeile; A16/P4/V1 gerätegebunden).

## 1. Teil A, Punkt für Punkt

Schema wie 09:18. Keine Zahl geändert; geänderte Begründungen **fett**.

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert: Weg ohne Kauf im Simulator; Beispiel- statt echtes Ergebnis. | `Sources/Recipe.swift:47` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110`, Kern `PaywallView.swift` |
| A4 ⛔ | 2 | 1 | 1 | Bezahlseite in keinem Rundgang und nicht in der Bedienhilfen-Prüfung; Preis beim Inhaber. | `Sources/Recipe.swift:51-55` |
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
| A15 | 2 | 1 | 1 | **Ein Tipp öffnet die einzige noch offene Börse direkt (`BoerseDirect.swift:18-19`, getestet); Altbestand-Rest offen (5b Nr. 5).** | `Sources/BoerseBoard.swift:91-96` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | Datenschutzseite, App-Store-Angaben beim Inhaber. Kamera-Schilder nach Kern 564 ohne Kontrastbefund. | Kern `CaptureView.swift` |
| A21 ⛔ | 2 | 1 | 2 | Reihenfolge im Erststart belegt; Wortlaut nur per Foto 1 (ungeprüft). | `core.consent.*` |
| A18 | 2 | 1 | 1 | Unverändert. | `Sources/BoerseSetup.swift` |
| A19 ⛔ | 1 | 1 | 1 | **Kontrast im Simulator jetzt ohne harten Befund (0 statt 44; Messfehler behoben, „Kopieren“ lesbar). Offen: 25 „Text clipped“, 3 Dynamic Type, 2 Tippflächen, Prüfung ohne Abbruch, Ergebnisseite in der Ausgabe teils gefiltert, Sicherung iOS 17, Gerät (1c).** | 1c, 5b Nr. 1 und 2 |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich (`git diff ce23bad0 bc677e77 -- Apps/Wiederwert/SOLL.md`: nur Kopf, Zeile 269 in Abschnitt 11, Zeile 585 im Anhang). P4 und V1 hängen weiter am Gerätetest W-12. F8 Code 2 / gezählt 1 (Sicherung iOS 17). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 09:18) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Ergebnis | kein harter Kontrastbefund in hell/dunkel/größter Schrift; „Kopieren“ gesperrt lesbar; Zweitgrau dunkel deckend | zwei „knapp“ ohne Element; übrige Befunde (u. a. 3 Dynamic Type, vermutlich „Schließen“) in der Ausgabe nicht mehr benannt (5b Nr. 1, 6) |
| Einstell-Hilfe (direkt) | öffnet jetzt auch bei einer übrig gebliebenen Börse direkt | fünf „Text clipped“ unverändert; Fokus nach Rückweg nicht auf der Karte (5b Nr. 3; WW-0186 nicht eingemischt) |
| Häkchen-Tafel | – | nicht in der Prüfung; Altbestand-Rest (5b Nr. 5) |
| Kamera (Kern) | Kern 564: kein Kontrastbefund mehr | ein „Text clipped“ ohne Bezeichnung |
| Stapel leer / Profil | – | „Teil fotografieren“, Suchfeld, Begrüßung, „Nicht angeben“ abgeschnitten; Tippfläche ohne Element; „Verkaufen“ knapp |
| Stapel / Sicherung | – | iOS 17: neue Teile evtl. erst nach Neustart (5b Nr. 2) |
| Ganze App | Prüfung misst ohne Einblend-Fehler | nur sammelnd; Bezahlseite, Fragebogen, Zustimmung, Tafel, Einnahmen nicht geprüft |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 8 Lücken der Bewertung von 09:18 UTC

| Nr. 09:18 | Lücke | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Bedienhilfen-Befunde unbearbeitet, Prüfung ohne Schärfe | **teilweise.** (a) WW-0185 eingemischt und gemessen: **erledigt**; Kontrast 0. (b) Aussehen je Befund: nur für Kontrast der Ergebnisseite (`PruefBedienhilfenUITests.swift:108-110`), übrige ohne Aussehen, Ergebnis-Rest jetzt ausgefiltert (`:39`). (c) „Text clipped“ sortieren: **offen** (25 unverändert). (d) scharf schalten: **offen** (`:111` `return true`). (e) weitere Seiten: **offen** (`:62-92` unverändert fünf Seiten). (f) `SOLL.md:585`: angepasst, aber schon wieder überholt | Läufe 48269663713, 48273662891, 48279570347 → 5b Nr. 1 |
| 2 | Bei genau einer offenen Börse nicht direkt; Tafel-Regel ohne Test | **geschlossen** (Hauptteil); Rest: `remembersChoice: false` weiter ohne Test | `Sources/BoerseDirect.swift:18-19`; `Tests/WW0182LueckenTests.swift:17-21`, `:47-54`; `Sources/Views/BoerseBoardSheet.swift:123` → Rest in 5b Nr. 4 |
| 3 | Sicherung einlesen, iOS 17 | **offen** | `git diff ce23bad0 bc677e77 -- Sources/Views/BackupView.swift Sources/Views/RootView.swift` leer; `@Query` weiter `Sources/Views/StackView.swift:15`; `docs/ui-rundgaenge.md:46` nennt es selbst → 5b Nr. 2 |
| 4 | UI-Rundgänge: `isHittable`, zweites „Inserat weitergeben“/Tafel mit abgehaktem Teil, Anhänge, Zählzeilen, Beenden-Nachweis, Quelltext-Tests | **offen**, nur (d) Zählzeilen jetzt dokumentiert statt behoben (`docs/ui-rundgaenge.md:15`) | `HauptwegeUITests.swift` unverändert (`:133` `waitForExistence`); Beenden 0,39 s nach Auslöser (Lauf 48279570347, `PruefBedienhilfenUITests.swift:118-124`) → 5b Nr. 4 |
| 5 | Altbestand Tafel ↔ Karte | **offen** | `Sources/BoerseBoard.swift:91-96` unverändert (`noRecord`); WW-0186 zielt darauf, nicht eingemischt → 5b Nr. 5 |
| 6 | VoiceOver-Fokus nach Rückweg | **offen** | `Sources/Views/ItemResultView.swift:220-229` unverändert (Ansage ja, kein `AccessibilityFocusState`); WW-0186 nicht eingemischt → 5b Nr. 3 |
| 7 | „Schließen“: Large Content Viewer ohne Wirkung; Kontrast | **teilweise:** Kontrast-Teil **geschlossen** (Befund war Einblend-Artefakt, in 48279570347 kein Kontrastbefund mehr); Dynamic-Type-Befund (3) besteht vermutlich weiter, ist aber nicht mehr benannt und nicht als Fehlalarm vermerkt | `Sources/Views/ItemResultView.swift:171-173`; `PruefBedienhilfenUITests.swift:39` → 5b Nr. 6 |
| 8 | Doku hinkt | **teilweise:** erledigt `SOLL.md:269`, `APP.md:58`, `docs/ui-rundgaenge.md:15`, `:39-40`; neu veraltet `APP.md:60`, `SOLL.md:3`, `:585`, `ui-rundgaenge.md:36-41`, `Tone.swift:46` | → 5b Nr. 7 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar, ohne den Kern zu ändern (Ausnahme: der Kamera-Befund „Text clipped“ ohne Bezeichnung ist Kern-Sache), alle ohne Mac (Bau und Tests in der CI), ohne Gerät und ohne Inhaber – außer der letzten Bestätigung am Gerät bei Nr. 1, Nr. 2 und Nr. 3. „neu“ = durch diese Prüfung oder PR 571 entstanden.

1. **Bedienhilfen: 25 „Text clipped“ unsortiert, Prüfung ohne Schärfe, Ergebnisseite in der Ausgabe teils unsichtbar (Rest von 09:18 Nr. 1, dazu neu).** Fundstelle: `UITests/PruefBedienhilfenUITests.swift:111` (`return true`), `:39` (filtert jeden Ergebnis-Befund außer Kontrast aus der Ausgabe – neu), `:108-110` (Kontrast-Zeilen ohne Element bei „SwiftUI.AccessibilityNode“), `:97-100` (feste 2-s-Pause), `:35` (Zählzeilen je Seite und Aussehen weiter nicht gedruckt), `:62-92` (fünf Seiten); `Tests/WW0112HighContrastTests.swift:57-66` (≥ 7:1 nur hell, neu dunkel fest 0xD1D1D6 in `Sources/Views/Tone.swift:44-45`). Warum: A19 ⛔ nennt „nichts abgeschnitten, große Schrift“ ausdrücklich; die Befunde liegen im Hauptweg (Stapel leer, Einstell-Hilfe mit Hauptknopf). Vorschlag: (a) Ausgabe: jeden Befund mit Seite, Aussehen, Art und Element-Rahmen ausgeben, Ergebnisseite nicht filtern – die Zeilen als Datei hochladen statt ins gekürzte Protokoll; (b) die 25 „Text clipped“ einzeln einordnen, echte beheben (zuerst „Teil fotografieren“ und Begrüßung im leeren Stapel, „Nicht angeben“, Überschrift und Hauptknopf der Einstell-Hilfe bei größter Schrift); (c) „Contrast failed“ sofort scharf schalten (Stand 0), danach alle Arten mit begründeter Ausnahmeliste; (d) statt fester Pause auf ein Ende der Einblendung warten oder Animationen im Prüflauf abschalten (Startschalter); (e) Bezahlseite, Zustimmung, Fragebogen, Tafel aufnehmen; (f) dunkel-„Erhöhter Kontrast“ in den ≥ 7:1-Test. **M** – ohne Mac/Gerät/Inhaber lösbar (CI); letzte Bestätigung am Gerät.
2. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 8.12. 19:16).** Fundstelle: `Sources/Views/BackupView.swift:88-105`, `Sources/Views/RootView.swift:31-36`, `Sources/Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19 ⛔, F8. Vorschlag: Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)`, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; Test für die Regel „wann neu laden“; UI-Weg „Sicherung einlesen → Stapel“ auf einem iOS-17-Simulator. **S–M** – Code ohne Mac/Gerät/Inhaber lösbar (CI); letzte Bestätigung am Gerät.
3. **VoiceOver nach Rückweg „Andere Börse wählen“: Ansage ja, Fokus nein (Rest von 09:18 Nr. 6).** Fundstelle: `Sources/Views/ItemResultView.swift:220-229` (Rücksprung, Rollen nach 0,4 s, Ansage), `:1109-1112` (Ansage nach fester Verzögerung, `Sources/Views/SpokenHelp.swift:23-26`); Test `Tests/WW0182LueckenTests.swift:40-44` prüft nur den Text. Warum: A19 ⛔, Nr. 10. Vorschlag: `AccessibilityFocusState` auf die Börsen-Karte (liegt als WW-0186 auf `konto1-ww-0186`, einmischen nach grünem Lauf); Ansage beim direkten Öffnen an `.screenChanged` statt fester Verzögerung. **S** – Code ohne Mac/Gerät/Inhaber lösbar; Wirkung nur am Gerät mit VoiceOver bestätigbar.
4. **UI-Rundgänge und Tests: Lücken unverändert (Rest von 09:18 Nr. 4 und Nr. 2).** Fundstelle: `UITests/HauptwegeUITests.swift:133` (`waitForExistence` statt `isHittable`); kein Rundgang für „eine offene Börse direkt“, zweites „Inserat weitergeben“ nach dem Häkchen und Tafel mit abgehaktem Teil; `UITests/PruefBedienhilfenUITests.swift:118-124` (Beenden 0,39 s nach Auslöser ohne Warte-Bildschirm-Prüfung); `docs/ui-rundgaenge.md:16` (xcresult nicht hochgeladen), `:15` (QA-TIPPS fehlen im Protokoll, jetzt nur dokumentiert); `Sources/Views/BoerseBoardSheet.swift:123` (`remembersChoice: false` ungetestet); Quelltext-Prüfungen in weiteren Tests (z. B. `Tests/WW0104VoiceOverTests.swift`, `Tests/WW0105ToneContrastTests.swift` `testStellenImQuelltext`). Warum: Nr. 11, Nr. 33, Nr. 10/21. Vorschlag: (a) `isHittable`; (b) Weg „Häkchen bei Kleinanzeigen → zweites ‚Inserat weitergeben‘ → Vinted direkt“ (deckt auch die neue Regel) und „Tafel mit abgehaktem Teil“; (c) Anhänge `privat-*` verschlüsselt ablegen oder xcresult hochladen; (d) `QA-*`-Zeilen als Datei hochladen; (e) vor dem Beenden auf den Warte-Bildschirm warten; (f) Regel „merkt sich Wahl“ als reine Funktion mit Test. **M** – ohne Mac/Gerät/Inhaber lösbar (CI).
5. **Altbestand: Tafel „schon da“ über `marketplace`, Karte „offen“ (Rest von 09:18 Nr. 5).** Fundstelle: `Sources/BoerseBoard.swift:91-96` (`noRecord`), Karte `Sources/Views/BoerseAssistantView.swift` (`isListed`). Warum: A15, Nr. 40. Vorschlag: WW-0186 (Karte nutzt dieselbe Regel) nach grünem Lauf einmischen oder einmalige Überführung beim Start; Test mit einem Alt-Teil. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
6. **„Schließen“: Dynamic-Type-Befund weder behoben noch als Fehlalarm vermerkt, jetzt auch nicht mehr benannt (Rest von 09:18 Nr. 7).** Fundstelle: `Sources/Views/ItemResultView.swift:171-173`; `UITests/PruefBedienhilfenUITests.swift:39` (Ergebnis-Befunde gefiltert); Lauf 48279570347 „Dynamic Type … partially unsupported: 3“ ohne Ort. Warum: A19 ⛔. Vorschlag: Ort wieder ausgeben (Nr. 1a); bestätigt sich „Schließen“, als begründeten Fehlalarm (Large Content Viewer, Apples Weg für Leisten) in die Ausnahmeliste. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
7. **Doku hinkt (Rest von 09:18 Nr. 8, durch PR 571 teils neu).** Fundstelle: `APP.md:60` (Übergabe-Regel ohne „eine offene Börse“); `SOLL.md:3` (Code-Stand `ce23bad0`, letzter `bc677e77`); `SOLL.md:585` („meldet weiter Kontrast-Befunde“, Lauf 48258616740 – jetzt 0 harte); `docs/ui-rundgaenge.md:36-41` (Lauf 48279570347 mit 34 Befunden und die zwei Vergleichsläufe fehlen; Zeile 48243201571 nennt WW0104 „behoben“, der Test liest weiter Quelltext); `docs/ui-rundgaenge.md:31` („Befunde je Seite hell/dunkel/größte Schrift“ – so nicht ausgegeben); `Sources/Views/Tone.swift:46` (Kommentar „dunkel macht es das System selbst“ überholt). Warum: Nr. 5 (Fassung und Code-Stand), Nr. 11. Vorschlag: Kopf auf `bc677e77` und diese Bewertung; `APP.md:60` um die Regel aus `BoerseDirect.swift:18-19`; `SOLL.md:585` auf „Kontrast im Simulator ohne harten Befund (Lauf 48279570347); 25 abgeschnitten offen“; Lauf-Tabelle ergänzen mit dem Hinweis, dass 44/55 Kontrastfehler Messfehler waren. **S** – ohne Mac/Gerät/Inhaber lösbar.

Insgesamt: **7 offene Lücken ohne Niels-Bezug** (vorher 8): 09:18 Nr. 2 entfällt als eigene Lücke (Rest in Nr. 4). Neu sind die gefilterte Ergebnis-Ausgabe, die Kontrast-Zeilen ohne Element, die feste Pause und der fehlende dunkel-„Erhöhter Kontrast“-Test (alle in Nr. 1) sowie die durch PR 571 veraltete Doku (Nr. 7). Nr. 3 und Nr. 5 hätten mit WW-0186 eine fertige Lösung auf einem Zweig.

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48282910745 (Code `bc677e77`, Ablage `df27905e`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein; besonders Foto 1, 2b, 3, 7 und 8. Damit Fall (b) (66,1). Jedes Einmischen in `Apps/Wiederwert` (auch WW-0186) macht die Fotos wieder älter als den Code.
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben; A17-Wortlaute; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Sicherung einlesen unter iOS 17; direktes Öffnen (auch „eine offene Börse“) und Rückweg mit VoiceOver; Übergabe bis in die **installierte** Börsen-App; Häkchen-Tafel mit eingestelltem Teil; die Seiten mit „Text clipped“ (Stapel leer, Einstell-Hilfe, Profil) bei größter Schrift ansehen, um echte von Fehlalarmen zu trennen.
- **Lauf/Geld:** Rundgang mit echtem Vermittler (A1, Zeit gegen KI-Chat Nr. 33), Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `bc677e77` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft; P4/P11 Gerätetest offen) |
| kein offener Sperrpunkt | **nein:** A19 teilweise (Kontrast gelöst, 25 abgeschnittene Texte, iOS 17, Gerät offen); A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Unit- und UI-Tests grün an einem mit `bc677e77` inhaltsgleichen Stand (Lauf 48279570347); kein Rundgang am Gerät, keiner mit echter Auswertung |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen; Zeit gegen KI-Chat nicht gemessen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich unverändert: Die erste einzureichende Fassung nach Masterplan Nr. 1 („Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster) ist am Code-Stand nicht gebaut; der Store-Entwurf setzt `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `bc677e77` gelesen (eigener Worktree, `git show`); kein Bau, kein Simulator, kein Gerät. Läufe 48279570347, 48273662891, 48269663713 über die Job-Protokolle (CI behält nur das Ende; `QA-TIPPS`-Zeilen fehlen darin) und `gh run view`; Inhaltsgleichheit von `27348a4e` mit `bc677e77` per `git diff --stat` geprüft. Fotolauf 48282910745 nur über `gh run view` (Kopf `bc677e77`, 7 Jobs `success`) und die LIESMICH; Fotos verschlüsselt, Inhalt nicht gesehen. Die Bedienhilfen-Befunde sind Apples automatische Meldungen im Simulator ohne Bild; welche „Text clipped“ Fehlalarme sind, ist nur nach Art und Ort eingeschätzt. Dass die früheren Kontrastfehler Einblend-Artefakte waren, folgt aus dem Vergleich der drei Läufe (gleiche Farben, nur Wartezeit verschieden), nicht aus eigener Anschauung. `konto1-ww-0186` nur nach Commit und Dateiliste angesehen, nicht bewertet; Kern 564 nur gelesen, Kern-Tests in 48279570347 übersprungen.
