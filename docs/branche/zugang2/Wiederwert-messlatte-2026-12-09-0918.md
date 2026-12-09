# Wiederwert gegen die Messlatte – Neubewertung 9.12.2026 (09:18 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, zuletzt geändert in `28be1a90` am 6.12., seit 06:21 unverändert; Freigaberegel Nr. 11 aus Fassung 3.1 gilt weiter), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, `docs/SCHLEIFE.md` und `Apps/Wiederwert/SOLL.md` am Code-Stand. Geprüft wurde der Code-Stand **`ce23bad0`** (PR 563, WW-0180 bis WW-0184) mit dem Kern nach PR 555 (`244ca0af`) und PR 559 (`9a83713b`, Bedienhilfen), Ordner `Apps/Wiederwert` und `Packages/PhotoCore`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 06:21 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0621.md`, Stand `b189c52c`).

Seitdem auf `e4wcma` eingemischt: `6fd9699e` (Merge `hebc7k`, CI: Wiederwert wieder aktive App), `244ca0af` (Kern PR 555), `9a83713b` (Kern PR 559), `ce23bad0` (PR 563, App), `c36fb477` (Foto-Ablage), `b728121b` (PR 568, LIESMICH, nur Doku), **`05ce9e65` (Kern PR 564, Kamera-Schilder, nach dem Fotolauf; siehe 1a)**. `git diff --stat b189c52c ce23bad0 -- Apps/Wiederwert Packages proxy`: 29 Dateien – App 21 (8 Quelldateien, 2 Übersetzungsdateien, 6 Testdateien davon 1 neu, 2 UI-Tests davon 1 neu, `APP.md`, `SOLL.md`, neu `docs/ui-rundgaenge.md`), Kern 8 (`CaptureView`, `ScanFlow`, `Theme`, `PaywallView`, `AIConsent`, `TabShell`, 2 Kern-Tests), Vermittler 0. `git log -1 -- Apps/Wiederwert` auf `e4wcma` = `ce23bad0`. Ich habe nur gelesen (`git show`, eigener Worktree am Stand `ce23bad0`, danach entfernt), nichts gebaut, nichts am Gerät gesehen. Läufe über die GitHub-Schnittstelle (`gh run view`) und das Protokoll-Ende von Lauf 48258616740 (Datei `a11y-48258616740.txt`) gelesen. Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `ce23bad0`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48262106514 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** PR 563 schließt vier der acht Lücken von 06:21 ganz (Nr. 1 im Kern, Nr. 5, Nr. 7, Teil (a) von Nr. 4) und drei teilweise (Nr. 2, Nr. 6, Nr. 8); Nr. 3 (Sicherung iOS 17) ist unverändert offen. Kein gezählter Punkt steigt: Die betroffenen Punkte (A15, A19, P4, V1) hängen gezählt am Gerät (W-12), an echter Auswertung und am Foto-Prüfvermerk; A19 bleibt im Code 1, jetzt zusätzlich **durch eine Messung gestützt** (Apple-Bedienhilfen-Prüfung mit 82 Befunden, Abschnitt 1c).
- **Kein Punkt sinkt.** Die neue Bedienhilfen-Prüfung zeigt Mängel, die A19 ⛔ ohnehin nur auf „teilweise“ (1) stehen ließen; sie senken nicht unter 1, verhindern aber jede Anhebung, solange sie nicht behoben oder als Fehlalarm belegt sind.
- **Belegfotos: gültig nach Zeit-Regel, mit einem Vorbehalt.** Fotolauf **48262106514** (Workflow „Bildschirmfotos“, Zweig `e4wcma`, Kopf `ce23bad0e598…`, gestartet 08:34:21 UTC, alle 7 Jobs `success`), abgelegt mit `c36fb477` (09:18:37 UTC) in `qa/privat/Wiederwert-1.enc` (30,3 MB, 50 Fotos); LIESMICH nennt Lauf, Stand und Ablage (`b728121b`, PR 568). Messlatte: „Fotos neuer als der letzte Code-Stand der App“ – erfüllt (`ce23bad0` ist der letzte App-Stand). **Vorbehalt:** Kern PR 564 (`05ce9e65`, 10:19 +0100 = 09:19 UTC) ändert danach die Kamera-Schilder (`CaptureView.swift`, weiße Schrift, undurchsichtige Ausweich-Reihe). Die Fotos 2 und 2b zeigen damit die Kamera **vor** dieser Kern-Änderung. Nach dem Wortlaut (Code-Stand *der App*) bleiben sie gültig; für den Prüfvermerk zu Foto 2/2b sollte Zugang 2 das wissen. **Inhalt aller Fotos ungeprüft** (alle acht Zeilen „offen“).
- **Bau und Tests (selbst gelesen):** Lauf **48258616740** auf `claude/konto1-ww-0184-lauf` @ `78536d76` (gestartet 08:11:59 UTC, `success`). `git diff --stat 78536d76 ce23bad0 -- Apps/Wiederwert Packages proxy` = nur `Apps/Wiederwert/project.yml` (2 Zeilen: UI-Ziel im Test-Schema) → **inhaltsgleich mit `ce23bad0`**, Kern 559 enthalten (`git merge-base --is-ancestor 9a83713b 78536d76`). Protokoll-Ende: „Executed 8 tests, with 0 failures“ (UI-Ziel), „** TEST SUCCEEDED **“. Die `QA-TIPPS`-Zeilen der Hauptwege (u. a. neu „BisInDieBoerse“) stehen **nicht** im behaltenen Protokoll-Ende (die CI behält 120 Zeilen, die Klasse `PruefBedienhilfenUITests` druckt zuletzt). Belegt ist der Weg bis in die Börse daher nur über die bestandenen Prüfungen (`XCTAssertLessThanOrEqual(taps.count, 2)`, Safari im Vordergrund, Kleinanzeigen sichtbar), nicht über eine gelesene Zählzeile. Unit-Test-Anzahl steht weiter nicht im Protokoll.
- **Messlatte Nr. 33 „Übergabe mit einem Tipper“: Teil „ein Knopf übergibt an die Plattform“ jetzt im Simulator belegt** (Webseite in Safari, 2 Tipps vom Ergebnis ab dem zweiten Teil; Rückkehr in die Einstell-Hilfe geprüft). Offen: installierte Börsen-App (Gerät, W-12), echte Auswertung, Zeit gegen einen KI-Chat. Einzelheiten 1e.
- **Von den 8 Lücken von 06:21 (5b): 4 geschlossen** (Nr. 1, Nr. 5, Nr. 7; bei Nr. 4 Teil (a)), **3 teilweise** (Nr. 2 Altbestand-Rest; Nr. 6 ohne Fokus; Nr. 8 Doku), **Nr. 4 Rest und Nr. 3 offen.** Einzelheiten 5a.
- **Neu gefunden (eigene Prüfung):**
  1. **Apple-Bedienhilfen-Prüfung: 82 Befunde, darunter 44 „Contrast failed“ und 25 „Text clipped“, auf App-eigenen Texten der Ergebnisseite** („Inserat weitergeben“, „Schließen“, „Titel“, „Beschreibung“, „Ändern“, „Kopieren“, „Größe fehlt“, „Dein Inserat“). Die Prüfung sammelt nur (`UITests/PruefBedienhilfenUITests.swift:99` `return true`), bricht nie ab und gibt keine Aufteilung nach hell/dunkel/größter Schrift aus (`:32` druckt nur die „Beenden“-Zeile; die Zählzeilen je Seite und Aussehen aus `:101` erscheinen nie). `SOLL.md:585` meldet Kontrast weiter als „drin“. → 5b Nr. 1.
  2. **Ein Tipp führt bei genau einer noch offenen Börse trotzdem zur Karte.** `Sources/BoerseDirect.swift:17-20`: Bei zwei gewählten Börsen, einer davon erledigt, öffnet die offene nur, wenn sie auch „zuletzt benutzt“ ist. Fall: Kleinanzeigen und Vinted gewählt, Teil bei Kleinanzeigen abgehakt, zuletzt benutzt = Kleinanzeigen → `nil` → Karte (2 Tipps), obwohl nur Vinted übrig ist. Kein Fehler (keine falsche Börse mehr), aber der Vorschlag von 06:21 („bei genau einer offenen diese“) ist nicht umgesetzt; der Test `Tests/WW0182LueckenTests.swift:15-23` prüft genau diesen Fall nicht. Dass die Tafel „zuletzt“ nicht setzt, ist nur verdrahtet (`Views/BoerseBoardSheet.swift:123`, `remembersChoice: false`), ohne Test. → 5b Nr. 2.
  3. **„Beenden während der Auswertung“ prüft nicht, ob die Auswertung lief.** `UITests/PruefBedienhilfenUITests.swift:110-112`: beendet 0,56 s nach dem Auslöser (Protokoll: Tap 15,85 s, Terminate 16,41 s), ohne vorher den Warte-Bildschirm zu erkennen. Wahrscheinlich mitten in der Auswertung (Beispiel braucht etwa 2,6 s), aber nicht belegt. Klein. → Teil von 5b Nr. 4.
  4. **WW-0184 „Schließen“ mit Large Content Viewer räumt den Prüf-Befund nicht.** `Sources/Views/ItemResultView.swift:173`; der Lauf (inhaltsgleich, also mit WW-0184) meldet weiter „Dynamic Type font sizes are partially unsupported – Schließen“ und „Contrast failed – Schließen“. Der Large Content Viewer ist Apples Weg für Leisten-Knöpfe, die Prüfung erkennt ihn nicht – der Dynamic-Type-Befund ist damit wahrscheinlich ein Fehlalarm, der Kontrast-Befund nicht. Am Gerät nicht geprüft. Teil von 5b Nr. 1.
  5. **Doku der Rundgänge widerspricht dem Code.** `docs/ui-rundgaenge.md:15` nennt `QA-A11Y-ZUSAMMEN`, der Code druckt `QA-A11Y-SUMME` (`UITests/PruefBedienhilfenUITests.swift:32`); „Letzte Ergebnisse“ (`docs/ui-rundgaenge.md:36-39`) endet bei Lauf 48243201571 und nennt 48258616740 nicht; `APP.md:58` und `SOLL.md:269` sagen weiter „Übergabe in die Börse selbst nicht belegt/gemessen“. → 5b Nr. 8.
- **Sperrpunkte:** A21 im Code erfüllt, Wortlaut nur per Foto (ungeprüft). A12 im Code erfüllt (Regelfrage beim Inhaber). **A19 teilweise** (Sicherung iOS 17 offen; 44 Kontrast- und 25 Abschneide-Befunde der Apple-Prüfung unbearbeitet; nichts am Gerät). A1 im Code erfüllt, echte Auswertung fehlt. A4: Bezahlseite in keinem Rundgang und nicht in der Bedienhilfen-Prüfung. A20 im Code erfüllt, Zwei-App-Fotovergleich fehlt. **Freigabe: nein.**
- **Wichtig, unverändert:** Alles Neue gilt nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`). Alle Rundgänge und die Bedienhilfen-Prüfung starten mit `-newSurface YES`.
- **Nicht eingemischt, nicht gewertet:** `origin/claude/konto1-ww-0185` (1 Commit `7592d8e1` über `e4wcma`: WW-0185 Teil 1, Zweittext dunkel deckend statt halbdurchsichtig in `Sources/Views/Tone.swift`, ausführlichere Kontrast-Ausgabe in `UITests/PruefBedienhilfenUITests.swift`). Lauf läuft. Zielt auf 5b Nr. 1; erst nach Einmischen und grünem Nachweis-Lauf zu werten. Jedes Einmischen macht die Fotos von 48262106514 wieder älter als den Code.

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt` (unverändert), LIESMICH `b728121b`. Lauf **48262106514**, Code `ce23bad0`, abgelegt `c36fb477` (`qa/privat/Wiederwert-1.enc`, 30,3 MB, 50 Fotos aus zwei Lauf-Teilen). Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung unverändert:

| Nr. | Pflichtfoto | Schalter | Hebt im Fall (b) |
| --- | --- | --- | --- |
| 1 | Zustimmung | `privat-beleg-1-zustimmung` | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` | nichts (A17 teilweise); **zeigt die Kamera vor Kern PR 564** |
| 3 | ganzes Ergebnis | `privat-beleg-3a/3b` | A14, B4.1, B4.3, P1, P12, A7, A13, B4.2 (die letzten drei nur, wenn die Preis-Zeilen sichtbar sind) |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | A6 |
| 6 | Bezahlseite | `privat-beleg-6-bezahlseite` | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | nichts (A19 teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | nichts (A19 teilweise) |

Die Rundgang-Anhänge (`privat-boerse-safari`, `privat-boerse-hilfe-direkt`, `privat-tipps-*` u. a.) liegen nur im Testergebnis (xcresult), das die CI nicht hochlädt (`docs/ui-rundgaenge.md:16`); sie zählen nicht als Belegfotos. Für Zugang 2 bei Foto 7 und 8 lohnt der Blick auf genau die Stellen, die die Bedienhilfen-Prüfung meldet (Zweittexte, „Inserat weitergeben“, abgeschnittene Texte).

## 1b. Nachprüfung der eingemischten Pakete (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| WW-0180 Wortsuch-Tests | durch Verhaltens-Tests ersetzt | Die vier 06:21 genannten Stellen: `Tests/WW0168BoardThresholdTests.swift:17-19` (Quelltext-Test entfernt, Verweis auf Überblick-Test und UI-Rundgang), `Tests/WW0123AnnounceOnlyNewTests.swift:8-26` (`NoticeSpeech.decide` mit Ein-/Ausgabe, `BoerseBoard.progressText`), `Tests/WW0165FreigabeBefundeTests.swift:32-42` (Manifest als Eigenschaftsliste), `Tests/WW0166LueckenTests.swift:39-44` (`BoerseAssistantAnnounce.speaksNow`). Dazu Regeln aus Ansichten gezogen: `Sources/Views/SpokenHelp.swift:120-134`, `Sources/Views/Quiet.swift:99-108`, `Sources/BoerseBoard.swift:36-37`, `Sources/Views/BoerseAssistantView.swift:397-399` | **stimmt** für die vier Stellen. `WW0123…:31-43` behält bewusst eine Quelltext-Prüfung der Verdrahtung (begründet). Insgesamt lesen weiter viele Tests Quelltext (`#filePath` 65-mal in `Tests/`, z. B. `WW0104VoiceOverTests` 12, `WW0153AnnouncementsTests` 10 Quelltext-Lesungen; `WW0104…:41-45` wurde nur auf die neuen Namen umgestellt) – nicht Gegenstand von 06:21 Nr. 5, Hinweis in 5b Nr. 4 |
| WW-0181 Bedienhilfen-Prüfung | Apple-Audit hell/dunkel/XXL, Beenden während der Auswertung | `UITests/PruefBedienhilfenUITests.swift:58-102`: fünf Seiten (Stapel leer, Kamera, Ergebnis, Einstell-Hilfe, Profil) × drei Aussehen, `performAccessibilityAudit(for: .all)`, Befunde nur gesammelt (`:99`). `:106-127` Beenden und Neustart | **stimmt.** Grenzen: keine Aufteilung je Aussehen im Protokoll, nicht geprüft: Fragebogen, Zustimmung, Bezahlseite, Häkchen-Tafel, Einnahmen, Angebot prüfen; Beenden ohne Nachweis, dass die Auswertung lief (Befund 3) |
| WW-0182 Nr. 1 | direkter Tipp nie zu schon eingestellter Börse | `Sources/BoerseDirect.swift:14-20` (`alreadyOn`, `open`), Aufruf mit `saved.isAlreadyOn` `Sources/Views/ItemResultView.swift:1108-1110`; Test `Tests/WW0182LueckenTests.swift:15-23` | **stimmt.** Rest: bei genau einer offenen Börse nur mit passendem „zuletzt“ direkt (Befund 2) |
| WW-0182 Nr. 1b | Tafel merkt keine „zuletzt benutzte“ | `Sources/Views/BoerseAssistantView.swift:101-102`, `:198`; Tafel `Sources/Views/BoerseBoardSheet.swift:123` `remembersChoice: false` | **stimmt** im Code; kein Test |
| WW-0182 Nr. 2 | „Ist online? Ja“ setzt Häkchen und Anzeige | `Sources/BoerseDirect.swift:37-44` (`BoerseOnline.mark`: `listedBoersenRaw` und `recordListed`), `Sources/Views/StackView.swift:1213-1217`; Test `Tests/WW0182LueckenTests.swift:26-34` ruft die echte Funktion (nicht mehr nachgestellt wie 06:21) | **stimmt.** Altbestand-Randfall nicht angefasst (`Sources/BoerseBoard.swift:91-96` unverändert, keine Überführung) |
| WW-0182 Nr. 6 | Ansagen | `Resources/de.lproj/Localizable.strings:513-514` („… Eine andere Börse wählst du direkt darunter.“, „Zurück bei allen Börsen dieses Teils.“), Rückweg `ItemResultView.swift:227-228` | **teilweise:** Ansage bringt jetzt Neues, Rückweg wird angesagt; kein Fokus auf die Karte; feste Verzögerung (`SpokenHelp.swift:23-26`) unverändert; Test `WW0182LueckenTests.swift:37-41` prüft nur „nicht gleich dem Titel“ |
| WW-0182 Nr. 7 | `@MainActor` | `Sources/Views/StackView.swift:1211-1221`: beide Funktionen mit eigenem `@MainActor` und passendem Kommentar | **stimmt** |
| WW-0183 Rundgang bis in die Börse | großer Knopf, Safari, Rückkehr | `UITests/HauptwegeUITests.swift:137-166`: Hauptknopf „… und Kleinanzeigen öffnen“, Safari im Vordergrund (bis 30 s), Element mit „kleinanzeigen“, Grenze 2 (`report`, `:280-289` mit `XCTAssertLessThanOrEqual`), `app.activate()`, Einstell-Hilfe wieder da | **stimmt**, Lauf grün. Zählzeile nicht im Protokoll-Ende |
| WW-0184 „Schließen“ | Large Content Viewer | `Sources/Views/ItemResultView.swift:171-173` | **stimmt** im Code; Prüf-Befund bleibt (Befund 4) |
| Doku | `APP.md`, `SOLL.md`, neu `docs/ui-rundgaenge.md` | `APP.md:40`, `:59-60` (Tafel, `BoerseOnline`, Übergabe in einem Tipp) nachgezogen; `SOLL.md:3-4` auf `b189c52c`/06:21, `:269` um „2, dann 1“ ergänzt | **teilweise** (Befund 5; 5b Nr. 8) |
| Kern PR 555/559 | Kontrast, Tippflächen, Textgröße, Menüleiste, Kamera-Schilder | z. B. `PaywallView.swift`: Schließen-Kreuz 44 pt, Fußzeilen-Verweise 44 pt, `Color.readableSecondary` statt `.secondary` (`Theme.swift`, neu, mit `ReadabilityTests`) | **stimmt** nach Durchsicht; keine Verschlechterung für A3/A4 gefunden. Bezahlseite in der Prüfung nicht enthalten |

## 1c. Was die Bedienhilfen-Prüfung (Lauf 48258616740) für A19 belegt und was nicht

**Zahlen (aus `QA-A11Y-*`):** 82 Befunde – Contrast failed 44, Text clipped 25, Contrast nearly passed 6, Dynamic Type teilweise 3, Hit area too small 2, Potentially inaccessible text 2. Einzelbefunde (dedupliziert, Reiter der Menüleiste herausgefiltert) u. a.: Kamera („Gratis: noch 3“, „Teil fotografieren“, „Weitere Fotos“, Tipp-Satz – Kern), Ergebnis („Inserat weitergeben“, „Schließen“, „Titel“, „Beschreibung“, „Ändern“, „Kopieren“, „Größe fehlt“, „Dein Inserat“, „Dein Entwurf: prüfen, Preis wählen, teilen“, „Mit dem Tipp bestätigst du den Preis 30 €.“ – App), Einstell-Hilfe (fünf „Text clipped“, u. a. Überschrift „Bei Kleinanzeigen einstellen“ und Hauptknopf „Preis kopieren und Kleinanzeigen öffnen“), Stapel leer („Teil fotografieren“, Suchfeld, Begrüßungssatz abgeschnitten), Profil („Nicht angeben“ abgeschnitten, eine zu kleine Tippfläche ohne Element).

**Belegt:**
- Die automatische Prüfung von Apple lief am mit `ce23bad0` inhaltsgleichen Stand (mit Kern 559) auf fünf Hauptseiten in hell, dunkel und größter Schrift, ohne Absturz; der Test „Beenden während der Auswertung“ startet sauber im Stapel neu und kommt danach normal zum Ergebnis (Protokoll: „Neustart sauber, danach Ergebnis über Teil fotografieren → Foto aufnehmen“). Das ist der erste gemessene Beleg zu A19 im Simulator – **zu „keine Abstürze“ teilweise positiv, zu „nichts abgeschnitten, dunkler Modus, große Schrift“ negativ.**
- Es gibt messbare, offene Befunde auf App-eigenen Texten der Ergebnisseite, also im Hauptweg. Die Kontrast-Befunde sind die glaubwürdigsten: `Color.quietText` ist dunkel `UIColor.secondaryLabel` (`Sources/Views/Tone.swift:40-41`), ein **halbdurchsichtiges** Grau, das auf getönten Flächen an Kontrast verliert – genau das, was WW-0185 (nicht eingemischt) behebt. Die eigenen Kontrast-Rechnungen (`WW-0105`, Kern `ReadabilityTests`) rechnen deckende Farben auf festen Gründen und erfassen diesen Fall nicht.

**Nicht belegt bzw. mit Vorsicht:**
- **Welche Befunde zu welchem Aussehen gehören:** nicht ausgegeben (`PruefBedienhilfenUITests.swift:32` druckt nur die „Beenden“-Zeile; Einzelbefunde ohne Aussehen, dedupliziert und auf 45 gekürzt). Ob „Inserat weitergeben“ hell oder nur dunkel scheitert, ist offen.
- **Fehlalarme:** Apples Prüfung meldet „Text clipped“ auch für Text, der in einer Rollansicht nur außerhalb des sichtbaren Bereichs liegt, und „Contrast“ bei Material-/Verlaufsflächen oder Text über Bildern ungenau; „Dynamic Type teilweise“ bei Leisten-Knöpfen trotz Large Content Viewer (Befund 4). Ein Teil der 25 „Text clipped“ (lange Beschreibung, Hilfe-Absätze in der Einstell-Hilfe) ist daher vermutlich Fehlalarm; „Teil fotografieren“ im leeren Stapel und „Nicht angeben“ im Profil bei größter Schrift sind dagegen wahrscheinlich echt. Ohne Bild je Befund nicht entscheidbar.
- **Nicht geprüft:** Fragebogen, Zustimmung, Bezahlseite (A3/A4 ⛔), Häkchen-Tafel, Einnahmen, „Angebot prüfen“; VoiceOver-Reihenfolge und Ansagen (prüft das Audit nicht); „Erhöhter Kontrast“; iOS 17 (Sicherung, 5b Nr. 3); Gerät.
- **Kein Prüfschritt:** Die Prüfung schlägt nie fehl (`return true`), ein „grüner“ Lauf sagt über Bedienhilfen nichts.

**Urteil A19 ⛔:** bleibt **1 / 1 / 1**. Für 2 braucht es: Kontrast-Befunde behoben oder einzeln als Fehlalarm belegt, „Text clipped“ nach echt/Fehlalarm sortiert, die Prüfung danach scharf (neue Befunde = Fehler, bekannte Fehlalarme in einer begründeten Ausnahmeliste), dazu Sicherung iOS 17 und die Bestätigung am Gerät.

## 1d. Was die UI-Rundgänge belegen und was nicht

Gegenüber 06:21 neu belegt (Simulator, Debug-Bau, Lauf 48258616740, inhaltsgleich mit `ce23bad0`): **vom Ergebnis bis in die Börse selbst** (ab dem zweiten Teil: „Inserat weitergeben“, „Titel kopieren und Kleinanzeigen öffnen“; Safari öffnet die Kleinanzeigen-Webseite; ≤ 2 Tipps); **Rückkehr** in die Einstell-Hilfe; **Beenden während der Auswertung** ohne hängenden Zustand (mit Vorbehalt Befund 3); Bedienhilfen-Prüfung (1c). Weiter belegt aus 06:21: Erststart, zweites Teil, Tafel, erste Übergabe, „Andere Börse wählen“ (nur Vorhandensein). Weiter **nicht** belegt: echte Auswertung (überall Beispiel-Ergebnis), installierte Börsen-App (Foto- und Textübernahme), Bezahlseite, Gerät, VoiceOver, iOS 17; Tafel mit einem schon abgehakten Teil; zweites „Inserat weitergeben“ am selben Teil nach dem Häkchen; „Andere Börse“ mit `isHittable`.

## 1e. Messlatte Nr. 33 „Übergabe mit einem Tipper“ – Stand

| Teil von Nr. 33 | Stand | Beleg |
| --- | --- | --- |
| ein Tipp vom Ergebnis in Wiederwerts Einstell-Hilfe (zweites und jedes weitere Teil) | im Simulator belegt (06:21) | `HauptwegeUITests.swift:125-135` |
| „ein Knopf übergibt an die Plattform“ | **neu im Simulator belegt (Webseite)**: zweiter Tipp, Safari im Vordergrund, Kleinanzeigen sichtbar, Grenze 2 bestanden | `HauptwegeUITests.swift:137-166`, Lauf 48258616740 grün |
| „Plattform vorausgewählt, nichts zweimal gefragt“ | im Code ja; falsche Börse ausgeschlossen (WW-0182); bei einer übrig gebliebenen Börse ggf. Karte statt direkt (5b Nr. 2) | `BoerseDirect.swift:14-20` |
| Installierte Börsen-App | **nicht geprüft** (App fehlt im Simulator) | W-12 |
| Zeit gegen KI-Chat | **nicht gemessen** | `SOLL.md` Abschnitt 11 |

**Urteil:** Der Tipp-Weg ist im Simulator jetzt bis in die Börse (Webseite) belegt. Zur vollen Wertung fehlen Gerätetest W-12 mit echter Börsen-App, echte Auswertung und die Zeitmessung gegen einen neuen KI-Chat. Punkte bewegt das nicht (Nr. 33 hat keine eigene Punktzeile; A16/P4/V1 gerätegebunden).

## 1. Teil A, Punkt für Punkt

Schema wie 06:21. Keine Zahl geändert; geänderte Begründungen **fett**.

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert: Weg ohne Kauf im Simulator; Beispiel- statt echtes Ergebnis. | `Sources/Recipe.swift:47` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. **Kern 555: Schließen-Kreuz und Fußzeilen-Verweise 44 pt, lesbares Grau.** | `Sources/Recipe.swift:95-110`, Kern `PaywallView.swift` |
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
| A15 | 2 | 1 | 1 | **Widerspruch Tafel ↔ Karte nach „Ist online? Ja“ behoben (`BoerseDirect.swift:37-44`, Test `WW0182LueckenTests.swift:26-34`); Altbestand-Rest offen (5b Nr. 5).** | `Sources/BoerseBoard.swift:91-96` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | Datenschutzseite, App-Store-Angaben beim Inhaber. | Kern `CaptureView.swift` |
| A21 ⛔ | 2 | 1 | 2 | Reihenfolge im Erststart belegt; Wortlaut nur per Foto 1 (ungeprüft). | `core.consent.*` |
| A18 | 2 | 1 | 1 | Unverändert. | `Sources/BoerseSetup.swift` |
| A19 ⛔ | 1 | 1 | 1 | **Apple-Prüfung im Simulator: 82 Befunde (44 Kontrast, 25 abgeschnitten) unbearbeitet, Prüfung ohne Abbruch (1c); Beenden während der Auswertung sauber; Sicherung iOS 17 offen; nichts am Gerät.** | 1c, 5b Nr. 1 und 3 |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich (`git diff b189c52c ce23bad0 -- Apps/Wiederwert/SOLL.md`: nur Kopf und Zeile 269 in Abschnitt 11). P4 („am iPhone ungeprüft“, `SOLL.md:165`) und V1 („Übergabe am iPhone ungeprüft“, `:185`) hängen weiter am Gerätetest W-12; der Rundgang bis zur Kleinanzeigen-Webseite im Simulator ändert daran nichts (Kern von W-12 ist, ob die Börsen-App Foto und Text übernimmt). F8 Code 2 / gezählt 1 (Sicherung iOS 17). Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 06:21) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Ergebnis | „Schließen“ mit Large Content Viewer | Apple-Prüfung: Kontrast u. a. „Inserat weitergeben“, „Schließen“, Feldnamen „Titel“, „Beschreibung“, „Ändern“, „Kopieren“, „Größe fehlt“; Titel abgeschnitten (5b Nr. 1) |
| Einstell-Hilfe (direkt) | Ansage nennt Rückweg; Rückweg „Zurück bei allen Börsen dieses Teils.“ | fünf „Text clipped“ (Überschrift, Hauptknopf, Hilfe-Absätze; teils vermutlich Fehlalarm); Fokus nach Rückweg nicht auf der Karte (5b Nr. 6) |
| Häkchen-Tafel | Tafel und Karte sagen nach „Ist online? Ja“ dasselbe; Fortschritt sichtbar und angesagt aus einer Regel | nicht in der Bedienhilfen-Prüfung; Altbestand-Rest (5b Nr. 5) |
| Kamera (Kern) | Kern 559: Schilder auf undurchsichtiger Fläche | Prüfung meldete Kontrast bei „Gratis: noch 3“, „Teil fotografieren“, „Weitere Fotos“, Tipp-Satz; Kern PR 564 behebt das danach (ungemessen) |
| Stapel leer / Profil | – | „Teil fotografieren“, Suchfeld, Begrüßung, „Nicht angeben“ abgeschnitten (größte Schrift vermutlich); eine zu kleine Tippfläche im Profil |
| Stapel / Sicherung | – | iOS 17: neue Teile evtl. erst nach Neustart (5b Nr. 3) |
| Ganze App | erste Apple-Prüfung, Beenden-Test | Prüfung nur sammelnd, ohne Aussehen je Befund; Bezahlseite, Fragebogen, Zustimmung, Tafel, Einnahmen nicht geprüft |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 8 Lücken der Bewertung von 06:21 UTC

| Nr. 06:21 | Lücke | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Direktes Öffnen zu schon eingestellter Börse; „zuletzt“ aus jeder Hilfe | **geschlossen** (Rest → neue 5b Nr. 2) | `Sources/BoerseDirect.swift:14-20` (`alreadyOn`), `Sources/Views/ItemResultView.swift:1108-1110` (mit `saved.isAlreadyOn`), `Sources/Views/BoerseAssistantView.swift:102`, `:198`, `Sources/Views/BoerseBoardSheet.swift:123` (`remembersChoice: false`); Test `Tests/WW0182LueckenTests.swift:15-23`. Nicht umgesetzt: „bei genau einer offenen diese“; Tafel-Regel ohne Test |
| 2 | „Ist online? Ja“ nur Anzeige, nicht Häkchen; Altbestand | **teilweise:** Hauptteil geschlossen, Altbestand offen | `Sources/BoerseDirect.swift:37-44`, `Sources/Views/StackView.swift:1213-1217`, Test `WW0182LueckenTests.swift:26-34` (Häkchen, Anzeige, Tafel gleich). Altbestand: `Sources/BoerseBoard.swift:91-96` unverändert, keine Überführung → neue 5b Nr. 5 |
| 3 | Sicherung einlesen, iOS 17 | **offen** | `git diff b189c52c ce23bad0 -- Sources/Views/BackupView.swift Sources/Views/RootView.swift` leer; `@Query` weiter direkt in `Sources/Views/StackView.swift:15`; `docs/ui-rundgaenge.md:45` nennt es selbst als nicht belegt → 5b Nr. 3 |
| 4 | UI-Rundgänge: (a) bis in die Börse, (b) `isHittable`, (c) zweites „Inserat weitergeben“ und Tafel mit abgehaktem Teil, (d) Anhänge ablegen | **teilweise:** (a) **geschlossen** (`UITests/HauptwegeUITests.swift:137-166`, Lauf grün); (b) offen (`:170-172` weiter `waitForExistence`); (c) offen (kein solcher Weg); (d) offen (`docs/ui-rundgaenge.md:16`: „die CI lädt es nicht hoch“) → 5b Nr. 4 |
| 5 | Tests teils Wortsuche (vier Stellen) | **geschlossen** | `Tests/WW0168BoardThresholdTests.swift:17-19`, `Tests/WW0123AnnounceOnlyNewTests.swift:8-26`, `Tests/WW0165FreigabeBefundeTests.swift:32-42`, `Tests/WW0166LueckenTests.swift:39-44`. Weitere Quelltext-Prüfungen in anderen Dateien bestehen (Hinweis in 5b Nr. 4) |
| 6 | VoiceOver nach direktem Öffnen | **teilweise** | Ansagetext mit neuer Information (`de.lproj:513`), Rückweg-Ansage (`ItemResultView.swift:227-228`, `de.lproj:514`); kein `AccessibilityFocusState` auf die Karte, Zusammenstoß mit dem Vorlesen des Titels nach festen 0,8 s unverändert; am Gerät ungeprüft → 5b Nr. 6 |
| 7 | `@MainActor` verrutscht | **geschlossen** | `Sources/Views/StackView.swift:1211-1221` |
| 8 | Doku hinkt | **teilweise** | erledigt: `APP.md:40`, `:59-60`; `SOLL.md:3-4` (auf `b189c52c`), `:269`. Offen bzw. neu veraltet: `SOLL.md:3` (eins zurück), `:269` („bis in die Börse … nicht gemessen“), `APP.md:58`, `docs/ui-rundgaenge.md:15`, `:36-39`, `SOLL.md:585` → 5b Nr. 8 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar, ohne den Kern zu ändern (Ausnahme: Kamera-Befunde der Prüfung sind Kern-Sache und laufen über den Kern-Strang), alle ohne Mac (Bau und Tests in der CI), ohne Gerät und ohne Inhaber – außer der letzten Bestätigung am Gerät bei Nr. 1, Nr. 3 und Nr. 6. „neu“ = durch diese Prüfung oder die eingemischten Pakete entstanden.

1. **Bedienhilfen-Befunde der Apple-Prüfung unbearbeitet, Prüfung ohne Schärfe (neu).** Fundstelle: `UITests/PruefBedienhilfenUITests.swift:99` (`return true`, nie Fehler), `:32` (Summe ohne Zählzeilen je Seite und Aussehen; `:101` füllt `lines`, gedruckt wird nur „Beenden…“), `:34-36` (dedupliziert, ohne Aussehen, auf 45 gekürzt), `:62-88` (fünf Seiten; Fragebogen, Zustimmung, Bezahlseite, Tafel, Einnahmen fehlen); Ursache vieler Kontrast-Befunde dunkel: `Sources/Views/Tone.swift:40-41` (`UIColor.secondaryLabel`, halbdurchsichtig); `SOLL.md:585` („Kontrast … drin“) widerspricht der Messung. Warum: A19 ⛔ („nichts abgeschnitten, dunkler Modus, große Schrift“), Nr. 10, Nr. 40; die Befunde liegen im Hauptweg (Ergebnis, „Inserat weitergeben“). Vorschlag: (a) WW-0185 nach grünem Lauf einmischen (deckendes Zweitgrau dunkel, ausführliche Kontrast-Ausgabe) und erneut messen; (b) Ausgabe je Befund mit Seite **und** Aussehen und Element-Rahmen; (c) jeden „Text clipped“ als echt oder Fehlalarm (außerhalb des sichtbaren Bereichs) einordnen, echte beheben (Stapel-leer „Teil fotografieren“, Profil „Nicht angeben“ zuerst); (d) danach scharf schalten: neue Befunde = Fehler, bekannte Fehlalarme in einer begründeten Ausnahmeliste im Test; (e) Bezahlseite, Zustimmung, Fragebogen und Tafel aufnehmen; (f) `SOLL.md:585` auf den gemessenen Stand bringen. **M–L** – ohne Mac/Gerät/Inhaber lösbar (CI); Kamera-Teil im Kern (PR 564 schon da, ungemessen); letzte Bestätigung am Gerät.
2. **Ein Tipp öffnet bei genau einer offenen Börse nicht direkt; Tafel-Regel ohne Test (neu, Rest von 06:21 Nr. 1).** Fundstelle: `Sources/BoerseDirect.swift:17-20` (offene Börse nur über passendes `last`), Test `Tests/WW0182LueckenTests.swift:15-23` (Fall „zwei gewählt, eine erledigt, last = erledigte“ fehlt); `Sources/Views/BoerseBoardSheet.swift:123` (`remembersChoice: false` ungetestet). Warum: Nr. 33 (der eine Tipp soll dorthin, wo das Ergebnis gebraucht wird – hier ist nur noch Vinted offen, trotzdem 2 Tipps). Vorschlag: `if open.count == 1 { return open[0] }` vor der `last`-Regel; Test „chosen [K, V], K erledigt, last K → V“; Regel „merkt sich Wahl“ als reine Funktion (`BoerseDirect.remembers(fromBoard:)`) mit Test. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
3. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 8.12. 19:16).** Fundstelle: `Sources/Views/BackupView.swift:88-105`, `Sources/Views/RootView.swift:31-36`, `Sources/Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19 ⛔, F8. Vorschlag wie zuvor: Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)`, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; Test für die Regel „wann neu laden“; UI-Weg „Sicherung einlesen → Stapel“ auf einem iOS-17-Simulator. **S–M** – Code ohne Mac/Gerät/Inhaber lösbar (CI); letzte Bestätigung am Gerät.
4. **UI-Rundgänge und Tests: „Andere Börse“ nur auf Vorhandensein, kein Weg für das zweite „Inserat weitergeben“ und die Tafel mit abgehaktem Teil, Anhänge nicht abgelegt, Zählzeilen fehlen im Protokoll, Beenden-Test ohne Nachweis der laufenden Auswertung (Rest von 06:21 Nr. 4, dazu neu).** Fundstelle: `UITests/HauptwegeUITests.swift:170-172` (`waitForExistence` statt `isHittable`); kein Weg zu 5b Nr. 2/5; `docs/ui-rundgaenge.md:16` (xcresult nicht hochgeladen); `QA-TIPPS` der Hauptwege nicht im behaltenen Protokoll-Ende (die Bedienhilfen-Klasse druckt danach); `UITests/PruefBedienhilfenUITests.swift:110-112` (Beenden 0,56 s nach Auslöser, ohne Warte-Bildschirm zu prüfen). Nebenbei: Quelltext-Prüfungen in weiteren Tests (`#filePath` 65-mal in `Tests/`, z. B. `Tests/WW0104VoiceOverTests.swift:38-50`). Warum: Nr. 11 (Technik-Rundgang am selben Stand, nachlesbar), Nr. 33, Nr. 10/21. Vorschlag: (a) `isHittable` für die Kartenzeile; (b) Weg „Häkchen bei Kleinanzeigen → zweites ‚Inserat weitergeben‘ → Vinted direkt“ und „Tafel mit einem abgehakten Teil“; (c) `xcresult`-Anhänge `privat-*` verschlüsselt neben den Belegfotos ablegen oder das Ergebnis als Artefakt hochladen; (d) alle `QA-TIPPS`/`QA-A11Y`-Zeilen gemeinsam am Ende drucken oder als Datei hochladen; (e) vor dem Beenden auf den Warte-Bildschirm warten; (f) weitere Quelltext-Tests schrittweise auf Regeln umstellen, wo es eine gibt. **M** – ohne Mac/Gerät/Inhaber lösbar (CI).
5. **Altbestand: Tafel „schon da“ über `marketplace`, Karte „offen“; erstes Häkchen anderswo löscht das alte „online“ (Rest von 06:21 Nr. 2).** Fundstelle: `Sources/BoerseBoard.swift:91-96` (`noRecord`), Karte `Sources/Views/BoerseAssistantView.swift:56`, `:127`, `:173` (`isListed`). Warum: A15, Nr. 40 (zwei gegensätzliche Aussagen zum selben Teil, nur bei Teilen aus der Zeit vor WW-0178). Vorschlag: einmalige Überführung beim Start (Teil mit `stage >= .listed`, `listedBoersen` und `listings` leer → `BoerseOnline.mark` bei `marketplace`), danach `noRecord`-Zweig entfernen; Test mit einem Alt-Teil. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
6. **VoiceOver nach Rückweg „Andere Börse wählen“: Ansage ja, Fokus nein; Zusammenstoß mit dem Vorlesen des Titels ungeprüft (Rest von 06:21 Nr. 6).** Fundstelle: `Sources/Views/ItemResultView.swift:224-228` (Rücksprung, Rollen nach 0,4 s, Ansage), `:1112` (Ansage nach 0,8 s, `Sources/Views/SpokenHelp.swift:23-26`); Test `Tests/WW0182LueckenTests.swift:37-41` prüft nur, dass der Text nicht der Titel ist. Warum: A19 ⛔, Nr. 10. Vorschlag: `AccessibilityFocusState` auf die Börsen-Karte nach dem Rückweg; Ansage beim direkten Öffnen erst nach dem Titel (z. B. `UIAccessibility.post(notification: .screenChanged, argument: Überschrift)` statt fester Verzögerung). **S** – Code ohne Mac/Gerät/Inhaber lösbar; Wirkung nur am Gerät mit VoiceOver bestätigbar.
7. **WW-0184 Large Content Viewer ohne Wirkung auf den Prüf-Befund; „Schließen“ auch mit Kontrast-Befund (neu).** Fundstelle: `Sources/Views/ItemResultView.swift:171-173`; Befunde „Dynamic Type … partially unsupported – Schließen“, „Contrast failed – Schließen“ (Lauf 48258616740). Warum: A19 ⛔. Vorschlag: Dynamic-Type-Befund als bekannten Fehlalarm in die Ausnahmeliste aus Nr. 1 (Large Content Viewer ist Apples Weg für Leisten), Kontrast des Leisten-Knopfs (Farbe der Leiste in der neuen Oberfläche) prüfen und beheben. **S** – ohne Mac/Gerät/Inhaber lösbar (CI).
8. **Doku hinkt dem Stand nach (Rest von 06:21 Nr. 8, dazu neu).** Fundstelle: `SOLL.md:3` (Code-Stand `b189c52c`, letzter `ce23bad0`); `SOLL.md:269` („bis in die Börse selbst … nicht gemessen“ – seit WW-0183 im Simulator gemessen); `SOLL.md:585` (Kontrast „drin“, Messung sagt anders); `APP.md:58` („Ergebnis bis Einstell-Hilfe einer Börse (2, Grenze 2; Messlatte 1)“, „Belegt nicht: … Übergabe in die Börse selbst“; Bedienhilfen-Prüfung nicht erwähnt); `docs/ui-rundgaenge.md:15` (`QA-A11Y-ZUSAMMEN` statt `QA-A11Y-SUMME`), `:36-39` (Lauf 48258616740 fehlt; Zeile 48243201571 nennt WW0104 „behoben“, obwohl der Test weiter Quelltext liest). Warum: Nr. 5 (Fassung und Code-Stand), Nr. 11. Vorschlag: Kopf auf `ce23bad0` und diese Bewertung; Abschnitt 11 um „bis in die Börse (Webseite): 2, Simulator“; `APP.md:58` auf WW-0181/0183/0184; `ui-rundgaenge.md` um Lauf 48258616740 mit den 82 Befunden. **S** – ohne Mac/Gerät/Inhaber lösbar.

Insgesamt: **8 offene Lücken ohne Niels-Bezug** (vorher 8), davon neu: Nr. 1, Nr. 7 (ganz) und Teile von Nr. 2 (genau eine offene Börse), Nr. 4 (Zählzeilen, Beenden-Test) und Nr. 8 (WW-0183/0181 nicht in `APP.md`/`SOLL.md`). Alle in `Apps/Wiederwert` behebbar (Kamera-Befunde im Kern).

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48262106514 (Code `ce23bad0`, Ablage `c36fb477`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein; besonders Foto 1, 2b, 3, 7 und 8 (bei 7/8 auf die Prüf-Befunde achten; bei 2/2b bedenken, dass Kern PR 564 die Kamera danach geändert hat). Damit Fall (b) (66,1). Jedes Einmischen in `Apps/Wiederwert` (auch WW-0185 oder die Behebung von 5b) macht die Fotos wieder älter als den Code.
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben; A17-Wortlaute; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Sicherung einlesen unter iOS 17; direktes Öffnen und Rückweg mit VoiceOver; Hauptknopf „kopieren und öffnen“ bis in die **installierte** Börsen-App (Foto und Text übernommen?) und zurück; Häkchen-Tafel mit einem schon eingestellten Teil; Kamera bei größter Schrift nach Kern PR 564; die Seiten mit Prüf-Befunden (Ergebnis, Einstell-Hilfe, Stapel leer, Profil) bei größter Schrift und dunkel ansehen, um Fehlalarme von echten Mängeln zu trennen.
- **Lauf/Geld:** Rundgang mit echtem Vermittler (A1, Zeit gegen KI-Chat Nr. 33), Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `ce23bad0` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft; P4/P11 Gerätetest offen) |
| kein offener Sperrpunkt | **nein:** A19 teilweise (jetzt mit 82 gemessenen, unbearbeiteten Befunden); A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Unit- und UI-Tests grün an einem mit `ce23bad0` inhaltsgleichen Stand (Lauf 48258616740), Wege im Simulator mit Beispiel-Ergebnis jetzt bis zur Börsen-Webseite; kein Rundgang am Gerät, keiner mit echter Auswertung |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen; Zeit gegen KI-Chat nicht gemessen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich unverändert: Die erste einzureichende Fassung nach Masterplan Nr. 1 („Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster) ist am Code-Stand nicht gebaut; der Store-Entwurf setzt `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `ce23bad0` gelesen (eigener Worktree, `git show`); kein Bau, kein Simulator, kein Gerät. Lauf 48258616740 nur über sein Protokoll-Ende (die CI behält 120 Zeilen: `QA-A11Y-*`, Test-Summen; die `QA-TIPPS`-Zeilen der Hauptwege fehlen darin) und `gh run view` (Zweig `claude/konto1-ww-0184-lauf`, Kopf `78536d76`, `success`); Inhaltsgleichheit mit `ce23bad0` per `git diff --stat` geprüft. Fotolauf 48262106514 über `gh run view` (Kopf `ce23bad0`, 7 Jobs `success`). Fotos und Rundgang-Anhänge sind verschlüsselt bzw. nicht abgelegt; was sie zeigen, ist aus Schaltern und Test-Code abgeleitet. Die Bedienhilfen-Befunde sind Apples automatische Meldungen im Simulator ohne Bild und ohne Aussehen je Befund; welche davon Fehlalarme sind, ist hier nur nach Art und Ort eingeschätzt, nicht entschieden. Aus dem Quelltext abgeleitet und nicht ausgeführt: Befunde 2 und 3 und 5b Nr. 5/6. Der Zweig `claude/konto1-ww-0185` wurde nur nach Commit und Dateiliste angesehen, nicht bewertet; Kern PR 564 (`05ce9e65`) nur gelesen, nicht gemessen.
