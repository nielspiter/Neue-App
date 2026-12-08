# Wiederwert gegen die Messlatte – Neubewertung 8.12.2026 (22:24 UTC)

Maßstab: `docs/MESSLATTE.md` Fassung 3.2 (Regelzweig `cznay1`, Datei zuletzt geändert in `28be1a90` am 6.12., also unverändert seit allen Bewertungen vom 8.12.), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“, und `Apps/Wiederwert/SOLL.md` am Code-Stand (Abschnitt 0 und Abschnitte 5–7). Geprüft wurde der Code-Stand **`28132e54`** (8.12.2026, 21:43 UTC; nach erneutem Abruf um 22:20 UTC per `git log -1 --format=%h origin/claude/project-thread-e4wcma -- Apps/Wiederwert` bestätigt), Ordner `Apps/Wiederwert`, **mit eingeschalteter neuer Oberfläche** (`NewSurface.isOn`). Gleiche Gliederung und Rechenweise wie die Bewertung von 19:16 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-1916.md`, Stand `203fbef4`). Seitdem eingemischt (`git log --oneline 203fbef4..28132e54 -- Apps/Wiederwert`): `389e52f9` (WW-0163/0164, PR 501) und `28132e54` (WW-0165, PR 511). Danach auf `e4wcma` nur Doku `fcec0267` (PR 512, `docs/wiederwert/`), Foto-Ablage `d4d05553` (22:19 UTC) und LIESMICH `941c9c26` (PR 513, eingemischt 22:20 UTC), kein Code. `git diff 203fbef4 28132e54 -- Packages proxy` ist leer (Kern und Vermittler unverändert). Zusätzlich gelesen: Freigabe-Prüfung `docs/branche/zugang2/Wiederwert-freigabe-pruefung-2026-12-08-1956.md` (Stand `389e52f9`), `docs/wiederwert/store-texte-masterplan-1.md` und `docs/wiederwert/testflight-block-2.md` (nur auf Widersprüche zum Code, nicht bewertet). Ich habe nur gelesen (`git show`/`git archive`), nichts gebaut, nichts am Gerät gesehen; `scripts/check_strings.py` lief am ausgepackten Stand `28132e54` („Übersetzungen OK“, vier Hinweise auf unbenutzte `verdict.*`-Schlüssel). Fundstellen ohne Pfad beziehen sich auf `Apps/Wiederwert/` am Stand `28132e54`.

## 0. Ergebnis in Kürze

| | Code-Urteil vorher → jetzt | Gezählt nach Belegregel vorher → jetzt, **(a)** Fotos vorhanden, Inhalt ungeprüft (maßgeblich bis zum Prüfvermerk) | **(b)** wenn Zugang 2 alle Pflichtfotos des Laufs 48168484194 bestätigt |
| --- | --- | --- | --- |
| Teil A (40) | 36,2 → **36,2** (38 von 42) | 20,0 → **20,0** (21 von 42) | 26,7 → **26,7** (28 von 42) |
| Teil B4 (20) | 20,0 → **20,0** (8 von 8) | 10,0 → **10,0** (4 von 8) | 17,5 → **17,5** (7 von 8) |
| Eigenes Soll (40) | 31,6 → **31,6** (49 von 62) | 18,7 → **18,7** (29 von 62) | 21,9 → **21,9** (34 von 62) |
| **Summe (100)** | 87,8 → **87,8** | 48,7 → **48,7** | 66,1 → **66,1** |

- **Keine Punktänderung.** WW-0163–0165 bessern Punkte, die schon auf 2 stehen (A18, F-Zeilen zur Ehrlichkeit), oder die aus anderen Gründen auf 1 bleiben (A17: Datenschutzseite beim Inhaber, Kamera-Satz bei größter Schrift; A19: am Gerät unbelegt, Fehlerseite weiter stumm, Sicherung unter iOS 17 ungesichert). `SOLL.md` Abschnitte 5–7 sind unverändert (Diff nur Kopf und Abschnitt 0). Kein Punkt sinkt.
- **Belegfotos: gültig nach Zeit-Regel.** Fotolauf **48168484194** lief auf `28132e54` (GitHub-Schnittstelle: `headSha` 28132e54, Zweig `e4wcma`, alle 7 Jobs `success`, gestartet 21:43:52 UTC), abgelegt mit `d4d05553` (22:19 UTC) in `qa/privat/Wiederwert-1.enc` (36 293 509 → 36 297 421 Byte) – neuer als der Code (21:43 UTC). `docs/qualitaet/Wiederwert/LIESMICH.md` nennt Lauf, Stand und Ablage (PR 513, `941c9c26`, eingemischt). **Inhalt ungeprüft** (verschlüsselt). Fall (b) braucht nur den Prüfvermerk von Zugang 2.
- **Bau und Tests:** Beide Einmisch-Commits tragen `[skip ci]`. Nachweis-Lauf **48155101041** auf `claude/konto1-ww-0165-lauf` @ `1e8e7359`, Job „App bauen (Wiederwert)“, Schritt „Bauen und testen (Simulator)“ `success`; `git diff --quiet 1e8e7359 28132e54 -- Apps/Wiederwert Packages` = gleich. Damit liefen `WW0163SetupLaterTests`, `WW0164AssistantAnnounceTests`, `WW0165FreigabeBefundeTests` und der geänderte `DataSheetTests` grün (einzelne Testergebnisse nicht im Protokoll nachgesehen). Zusätzlich hat der Fotolauf die App am Stand selbst gebaut („Für den Simulator bauen“ `success`, ohne Tests).
- **Von den 6 Lücken von 19:16 (5b):** **1 geschlossen** (6: Einrichtung erst beim 3. Weitergeben, WW-0163), **3 teilweise** (2: Börsen-Ansagen – Überlagerung und Webseiten-Wettlauf behoben, Rest beim App-Fall mit Foto-Hinweis; 4: Tests – zwei neue Verhaltenstests, WW-0165 wieder Wortsuche; 5: `SOLL.md` – Lesefehler und Kopf berichtigt, Abschnitt 0 sonst veraltet), **2 offen** (1: Sicherung unter iOS 17; 3: Kamera-Satz). Einzelheiten 5a.
- **Von den 12 Befunden der Freigabe-Prüfung (19:56):** **5 geschlossen** (Nr. 2 `mode`, 4 Manifest, 6 Verkaufsversprechen, 9 `openFailed`, 11 Sackgasse), **5 teilweise** (1 Strom-Weg nur dokumentiert, 5 Mediathek nur im Datenblatt, 8 Profiltext ja, Kommentare/SOLL nein, 10 leere Einnahmen ohne Knopf, 12 Texte kaum), **2 offen** (3 stumme Fehlerseite – dazu ein falscher Prüfvermerk im Code; 7 alte Oberfläche, Inhaber). Tabelle 1c.
- **Neu gefunden durch die Änderungen:** Der Einrichtungs-Zähler zählt Tipper auf den Hauptknopf, nicht Inserate (5b Nr. 5); im Börsen-Assistenten geht die verbundene Ansage beim Fall „App geöffnet + Foto-Hinweis“ in den App-Wechsel (5b Nr. 6); der Kommentar `Views/StackView.swift:97` behauptet eine Ansage, die es nicht gibt (5b Nr. 1); der Datenblatt-Test erkennt die neue `stream`-Zeile nicht (5b Nr. 3); der Hinweis in „Fotos sortieren“ bleibt stehen (5b Nr. 10). Preis-Vorliebe und PLZ gehen bei den ersten zwei Weitergaben **nicht verloren** (1b).
- **`APP.md:33` „In TestFlight lässt sich zurückwechseln“: bestätigt falsch.** Es gibt im Code keinen Schalter (Einzelheiten 1b).
- **Sperrpunkte:** A21 im Code erfüllt, Foto da, ungeprüft. A12 im Code erfüllt (Regelfrage beim Inhaber). A19 teilweise. A20 im Code erfüllt, Fotovergleich zweier Apps fehlt. **Freigabe: nein** (Abschnitt „Freigabe“).
- **Wichtig, unverändert:** Außer dem Kamera-Satz, dem Ziel-Text `q.goal.quick.sub` und dem Datenschutz-Manifest gilt alles Neue nur mit der neuen Oberfläche; im App Store ist sie ab Werk aus (`Sources/NewSurface.swift:9`, `released = false`).

## 1a. Belegfotos (Messlatte „Belegfotos“, Nr. 1–8)

Quelle: `screenshots.txt` (Block „Belegfotos der Messlatte“, unverändert seit 19:16), LIESMICH `941c9c26`. Lauf **48168484194**, Code `28132e54`, abgelegt `d4d05553`. Alle Fotos: **vorhanden, Inhalt ungeprüft**. Zuordnung wie 19:16:

| Nr. | Pflichtfoto | Schalter | Hebt im Fall (b) |
| --- | --- | --- | --- |
| 1 | Zustimmung | `privat-beleg-1-zustimmung` | A21 |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` (Satz unverändert 282 Zeichen) | nichts (A17 teilweise; 2b klärt Lücke 4) |
| 3 | ganzes Ergebnis | `privat-beleg-3a/3b` | A14, B4.1, B4.3, P1, P12, A7, A13, B4.2 (die letzten drei nur, wenn die Preis-Zeilen sichtbar sind) |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | A11 |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | A6 |
| 6 | Bezahlseite | `privat-beleg-6-bezahlseite` | A3, P8, F2, F7 |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | nichts (A19 teilweise) |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | nichts (A19 teilweise) |

Regel für Fall (b) unverändert: Ein Punkt steigt nur, wenn sein Code-Urteil „erfüllt“ ist und eines der Pflichtfotos genau sein Beleg ist. Kein Pflichtfoto zeigt WW-0163–0165 (Einrichtung, Öffnen-Hinweis, Einnahmen-Satz, Fotos sortieren).

## 1b. Nachprüfung von WW-0163/0164/0165 (Commit-Titel gegen Code)

| Teil | Behauptung | Befund im Code | Urteil |
| --- | --- | --- | --- |
| WW-0163 Einrichtung ab dem 3. Weitergeben | Die ersten zwei Male ohne Fragen mit Landes-Vorauswahl, beim dritten gefragt | `Sources/BoerseSetup.swift:39-54` (`handoversKey`, `asksAtHandover = 3`, `noteHandover` zählt nur bis zur Einrichtung, `needsSetup` ab Zähler ≥ 2); gezählt in `Views/ItemResultView.swift:1074` und `Views/StackView.swift:933`, jeweils nur mit neuer Oberfläche; `reset` löscht den Zähler (`:84`); Tests `Tests/WW0163SetupLaterTests.swift` (5 Verhaltenstests), `WW0070BoerseSetupTests.swift:79-81` | **stimmt, mit Zählmangel.** Gezählt wird jeder Tipp auf den Hauptknopf, der nicht in die Einrichtung führt – nicht je Teil. Mit vorgewählten Börsen speichert der Knopf und scrollt nur zur Börsen-Karte (`ItemResultView.swift:1082-1087`, `handedOver` bleibt falsch, der Knopf bleibt stehen); zweimal tippen am selben Teil zählt zweimal, der dritte Tipp am ersten Teil öffnet die Einrichtung. Masterplan sagt „ab dem 3. Inserat“ – 5b Nr. 5 |
| WW-0163: gehen Preis-Vorliebe/PLZ verloren? | – | Vor der Einrichtung liefert `BoerseSetup.load` die Landes-Vorauswahl (`:57-59`): Börsen vorausgewählt, PLZ leer, VB offen, Versand aus dem Profil. Leere Felder entfallen im Assistenten (`Sources/BoerseAssistant.swift:93-101`, PLZ `:140-141`), VB nur, wenn beantwortet (`:252`). Preis-Vorliebe gilt bis dahin `.same` (`Sources/PricePreference.swift:24-25`); nach der Einrichtung wird sie auf den noch vorgewählten Preis angewandt (`ItemResultView.swift:576-590`, WW-0134) | **nichts geht verloren**, es wird nur später gefragt. Folge: Bei den ersten zwei Inseraten fehlt bei Kleinanzeigen die PLZ-Zeile (Nutzer tippt sie dort selbst), und „Bei mehreren Börsen einstellen“ erscheint erst nach der Einrichtung (`Views/StackView.swift:217`, `BoerseSetup.isDone()`). Beides gewollt (Kaskade) |
| WW-0164 eine verbundene Ansage | Foto-Hinweis und Öffnen-Ergebnis als eine Ansage; Webseiten-Fall bei Rückkehr | `Views/BoerseAssistantView.swift:144-145` (Karte `announces: false`), `:247-251` (Text aus `BoerseAssistantAnnounce.text`; `.web` → immer gemerkt, sonst sofort `Announce.say`), `:181-185` (bei `scenePhase == .active` gesprochen), reine Regel `:384-395`, Verhaltenstest `Tests/WW0164AssistantAnnounceTests.swift` | **stimmt für `.web` und `.failed`.** Überlagerung und Wettlauf von 19:16 sind weg. **Rest:** Bei `.app` mit Foto-Hinweis (Fotos nicht abgelegt, Börsen-App öffnet trotzdem) wird `Announce.say` nach dem Öffnen gesendet, also während die Börsen-App nach vorn kommt; die Karte selbst sagt nichts mehr. VoiceOver hört den Foto-Hinweis dann vermutlich nie (unsicher, Gerät) – 5b Nr. 6. Kosmetik: `noticeText` endet mit Punkt, `joined(separator: ". ")` ergibt „…aus.. Vinted …“ |
| WW-0164 SOLL-Kopf und Lesefehler | Kopf nachgeführt, „Teilen als Hauptknopf“ berichtigt | `SOLL.md:3-4` (Code-Stand `203fbef4`, Punktzahl 87,8/48,7 vom 19:16), `SOLL.md:48` (alle vier „weg aus dem Hauptweg“, P4/11/13 gelten ausdrücklich bis zum App-Fenster) | **stimmt.** Aber: `SOLL.md:46` (Kaskade: „Börsen-Einrichtung schon beim ersten Weitergeben … Abweichung“), `:48` („WW-0163 … nicht eingemischt“) und `:69` (0.3 nennt WW-0163 als offen) sind seit `389e52f9` veraltet; der Kopf nennt `203fbef4`, nicht den Stand mit WW-0163 |
| WW-0165 `ShareFailure.openFailed` | Öffnen gescheitert nicht mehr still | `Sources/PlatformOpening.swift:21-28` (`.failed` → `.openFailed`), `Sources/ShareFailure.swift:15-16`, `:31-33` (Titel, Text, „Verstanden“); greift an allen drei Stellen: `Views/ItemResultView.swift:1173`, `Views/AfterSharePage.swift:163`, `Views/StackView.swift:1079`; Texte de/en `:390-391`; Tests `WW0059ShareFailureTests.swift:106-107`, `WW0165FreigabeBefundeTests.swift:12-18` | **stimmt.** **Keine Doppel-Ansage:** An den drei Stellen sagt nur die Karte an (`Views/Quiet.swift:99`, `announces` Vorgabe true); der Börsen-Assistent nutzt `failure()` nicht, sondern seinen eigenen Text (`boerse.assist.openFailed`). Bei `.failed` bleibt die App vorn, die Ansage kommt an |
| WW-0165 Datenblatt `mode`, `stream` | `mode` geht an die KI; `stream` nachgetragen; Einschränkung des Abfang-Tests genannt | `APP.md:154` („Vermittler → KI-Dienst“, deckt `proxy/src/recipes/resale.ts:567-568`), `APP.md:161` (`stream: true`, „Vermittler“), `APP.md:33` (Einschränkung genannt); `Tests/DataSheetTests.swift:147` (`reachesAI: true`) | **`mode` stimmt** und besteht die Spalten-Prüfung (`DataSheetTests.swift:237-242`: Präfix „Vermittler“ und „→ KI-Dienst“; 4 Spalten; Wortlaut wie in `WW0165FreigabeBefundeTests.swift:30`). **`stream` nur Doku:** Die Rückwärts-Prüfung sucht Feldnamen mit `` `([a-z_]+)` `` (`DataSheetTests.swift:253`); „`stream: true`“ passt nicht (Doppelpunkt, Leerzeichen), die Zeile wird also nie geprüft; der Strom-Weg wird weiter nicht abgefangen. Kommentar `DataSheetTests.swift:131` („`mode` … bleiben beim Vermittler“) veraltet. „mit jeder Auswertung in der neuen Oberfläche“ (`APP.md:161`) ist ungenau: nicht bei „Angebot prüfen“ (`Sources/Recipe.swift:145`) – 5b Nr. 3 |
| WW-0165 Datenschutz-Manifest | Datei-Zeitstempel, eingetippter Text, Gerätekennung | `Resources/PrivacyInfo.xcprivacy:23-46` (`OtherUserContent`, `DeviceID`, je nicht verknüpft, kein Tracking, App-Funktion), `:57-64` (`FileTimestamp`, `C617.1`) | **stimmt.** `C617.1` (Dateien im eigenen Container) passt zum Kern-Zwischenspeicher in Application Support (`Packages/PhotoCore/…/AI/ResultCache.swift:12-13`, `:40-41`, `:62-65`); andere Zeitstempel-, Laufzeit- oder Speicherplatz-Zugriffe fand ich in App und Kern nicht (grep). Das Manifest liegt unter `Resources` und ist damit im Bau (`project.yml:26`). Abgleich mit den Angaben in App Store Connect: Inhaber |
| WW-0165 Mediathek im Datenblatt | Fotos ohne eigenen „Foto sichern“-Tipp genannt | `APP.md:173` | **stimmt (Doku).** Im Assistenten steht vorab weiter kein Satz dazu (`de:503` `boerse.assist.lead`); erst die Systemabfrage bzw. bei Ablehnung `photoPrep.noAccess.body` (`de:398`) |
| WW-0165 Texte | Ziel-Satz ohne Versprechen; Profiltext nach WW-0163 | `de/en:46` „…dafür eher schnell verkauft“ / „aiming for a quicker sale“; `de/en:415` „…beim dritten Weitergeben; bis dahin gelten die üblichen Börsen deines Landes“ | **stimmt.** Kommentare noch „erstes Weitergeben“: `Views/ItemResultView.swift:87`, `Views/OtherViews.swift:345`, `Views/StackView.swift:553`, `Views/BoerseSetupView.swift:4` |
| WW-0165 leere Einnahmen | Satz, wenn Teile da, aber kein Verkauf | `Views/OtherViews.swift:139-142` (`earn.noSalesYet`, nur neue Oberfläche) | **stimmt.** Ohne Knopf (Vorschlag 19:56 „Zum Stapel“) – vertretbar, der Satz nennt den Weg |
| WW-0165 Fotos sortieren ohne Sackgasse | Blatt bleibt offen, Satz sagt warum | `Views/RootView.swift:139-148` (Prüfung vor dem Schließen, `photoStackNotice`, `Announce.say`), Anzeige `Views/PhotoStackSheet.swift:47-50` | **stimmt.** Rest: `photoStackNotice` wird nur beim nächsten gelungenen Start gelöscht (`RootView.swift:147`); nach „Entfernen“ des Artikels, beim Schließen und Wiederöffnen steht der alte Satz weiter da – 5b Nr. 10 |
| WW-0165 Prüfvermerk zur Fehlerseite | „die App-eigene Fehlerseite sagt sich an, `RootView.swift`, `sayAfterTransition`“ | `Views/StackView.swift:97` (nur Kommentar). In `RootView.swift` steht `sayAfterTransition` nur im Grenzen-Blatt (`:276`, `CapReachedSheet`); `failureHandler` (`:215-220`) merkt nur die Karte. Die Fehlerseite gehört dem Kern (`Packages/PhotoCore/…/Capture/ScanFlow.swift:752`), dort keine Ansage (grep `AccessibilityNotification`/`UIAccessibility.post`: kein Treffer im Kern) | **falsch.** Befund 3 der Freigabe-Prüfung bleibt offen, der Kommentar verdeckt ihn – 5b Nr. 1 |
| `APP.md:33` „In TestFlight lässt sich zurückwechseln“ | – | `Sources/NewSurface.swift:7` (`defaultsKey`), gelesen nur in `:30`; kein `Toggle`, kein `@AppStorage("newSurface")`, kein `Settings.bundle` in `Apps/Wiederwert` (grep, find). Einschalten nur per Startargument `-newSurface YES` (`:5`), das ein TestFlight-Nutzer nicht setzen kann. Auch der Kommentar `NewSurface.swift:14` („dient in TestFlight nur zum Zurückwechseln“) suggeriert einen Schalter | **Doku-Fehler bestätigt.** Ebenso `docs/wiederwert/testflight-block-2.md` Abschnitt 5 – 5b Nr. 7 |

## 1c. Befunde der Freigabe-Prüfung (19:56) am Stand `28132e54`

| Nr. | Befund | Stand | Fundstelle |
| --- | --- | --- | --- |
| 1 | Datenblatt-Prüfung deckt den Strom-Weg nicht ab | **teilweise** (nur Doku) | `APP.md:33`, `:161`; Test unverändert `Tests/WW0107DataSheetTests.swift:6-19`; neue Zeile vom Test nicht erkannt `DataSheetTests.swift:253` |
| 2 | Zeile `mode` falsch | **geschlossen** | `APP.md:154`, `DataSheetTests.swift:147` (Kommentar `:131` veraltet) |
| 3 | Fehlerseite/Ablehnung für VoiceOver stumm | **offen**, dazu falscher Prüfvermerk | `Views/RootView.swift:215-220`, `Views/StackView.swift:97-98` |
| 4 | Datenschutz-Manifest unvollständig | **geschlossen** (Code); App Store Connect: Inhaber | `Resources/PrivacyInfo.xcprivacy:23-64` |
| 5 | Fotos in die Mediathek ohne eigenen Tipp | **teilweise** (Datenblatt ja, Hinweis im Assistenten nein) | `APP.md:173`; `de:503` |
| 6 | „in wenigen Tagen verkauft“ | **geschlossen** [auch App Store] | `de/en:46`; Test `WW0165FreigabeBefundeTests.swift:21` |
| 7 | A17-Texte der alten Oberfläche | **offen** (Inhaber) | `de:12` `q.welcome.b3`, `de:640` `bargain.disclaimer`, `de:959` `core.settings.privacy.body` |
| 8 | Profiltext nach WW-0163 | **teilweise** (Text ja; Kommentare und `SOLL.md:46` nein) | `de/en:415`; Kommentare siehe 1b |
| 9 | Plattform ließ sich nicht öffnen: stumm | **geschlossen** | `Sources/PlatformOpening.swift:21-28`, `Sources/ShareFailure.swift:31-33` |
| 10 | Leere Einnahmen ohne Satz | **geschlossen** (Satz, ohne Knopf) | `Views/OtherViews.swift:139-142` |
| 11 | Sackgasse „Fotos sortieren“ | **geschlossen**, kleiner Rest | `Views/RootView.swift:139-148` |
| 12 | Texte aufräumen | **offen** bis auf Einzelnes | „Rückfrage“ weiter in `de:954` (`core.consent.details.text`) und `de:960` (`core.settings.privacy.body.new`) gegen `APP.md:155` „nie“; Knopfname „Verkaufte Artikel ansehen“ in den Datenschutz-Texten gegen „Verkäufe ansehen“ (`de:853`); Mehrzahl „(1 Teile)“ `de:1142`, `:1149`, `:839`; unbenutzte Schlüssel (u. a. `home.*` `de:120-122`, `verdict.*` laut `check_strings.py`); SOLL 8 Kurzfassung nicht geprüft |

Außerhalb der zwölf (Elektro-„Funktion nicht geprüft“ nur per Prompt, `proxy/src/recipes/resale.ts:519`): unverändert, gehört zum Freigabelauf.

## 1d. Neue Doku-Dateien auf `e4wcma` gegen den Code (nur Widersprüche, nicht bewertet)

| Datei, Stelle | Aussage | Code | Urteil |
| --- | --- | --- | --- |
| `store-texte-masterplan-1.md`, Beschreibung „Erst die Vorschau, dann die Einstell-Hilfe je Börse“; Beleg Nr. 12 | Vorschau vor dem Weitergeben | Mit neuer Oberfläche, brauchbarer Auswertung und gewählten Börsen führt der Hauptknopf zur Börsen-Karte und kehrt **vor** der Vorschau zurück (`Views/ItemResultView.swift:1082-1087`, `Sources/ResultPreselect.swift:70-72`). Die Landes-Vorauswahl ist nie leer (DE: `Sources/Boerse.swift:131-133`), und „Fertig“ verlangt mindestens eine Börse (`Sources/BoerseSetup.swift:90`). Die Vorschau öffnet damit nur bei unbrauchbarer Auswertung (dann gibt es keine Börsen-Karte) oder im Bildschirmfoto-Schalter | **Widerspruch.** `testflight-block-2.md` Abschnitt 3 Nr. 1 sagt es richtig („führt der feste Knopf heute zur Einstell-Hilfe“). Gleicher Fehler in `APP.md:40` und `:54` (Gerätetest „Vorschau“) |
| `store-texte-masterplan-1.md`, „legt auf deinen Tipp die Fotos in deiner Mediathek ab“ | | Fotos gehen beim ersten Tipp auf den großen Knopf je Börse mit (`Views/BoerseAssistantView.swift:240-243`), kein eigener Tipp | **ungenau**, nicht falsch (es ist ein Tipp, aber nicht auf „Fotos sichern“); `APP.md:173` sagt es genauer |
| `store-texte-masterplan-1.md`, „Nur bei ‚Verkaufte Artikel ansehen‘ geht ein Suchbegriff an eBay“ | | Im Preis-Schritt der neuen Oberfläche heißt der Knopf „Verkäufe ansehen“ (`de:853`); „Verkaufte Artikel ansehen“ ist der alte bzw. Angebot-prüfen-Knopf (`de:658`) | **Widerspruch im Namen** (wie 1c Nr. 12; EN „See sold items“ stimmt) |
| `testflight-block-2.md` Text Nr. 4 „Beim dritten Mal fragt die App einmal nach deinen Börsen“ | | gezählt werden Tipper auf den Hauptknopf (1b) | **stimmt nur, wenn man je Teil einmal tippt**; zweimal am selben Teil zählt doppelt |
| `testflight-block-2.md` Text Nr. 5 „Im Stapel unter ‚Mehr‘ findest du ‚Bei mehreren Börsen einstellen‘“ | | erscheint erst nach abgeschlossener Einrichtung (`Views/StackView.swift:217`), seit WW-0163 also frühestens nach dem dritten Weitergeben; „Mehr“ nur mit mindestens einem Teil (`:212`) | **Widerspruch für die ersten Tage des Tests** (Niels sucht den Eintrag vergeblich) |
| `testflight-block-2.md` „Wenn du magst, trag es als verkauft ein: Dann zeigt die App ‚Noch online? Dort löschen‘“ | | Die Karte zeigt nur **andere** Börsen als die des Verkaufs (`Sources/SoldElsewhere.swift:25-26`, `Views/SellPlanView.swift:567-569`); bei nur einer Börse erscheint sie nicht | **Widerspruch zum Ablauf des Blocks 2** (die eigene Belegtabelle der Datei nennt die Bedingung, der Text für Niels nicht) |
| `testflight-block-2.md` Abschnitt 5 „Schalter zum Zurückwechseln“ | kein Schalter in der App | wie 1b | **stimmt** |

## 1. Teil A, Punkt für Punkt

Schema wie 19:16. Geändert gegenüber 19:16: **fett** (nur Begründungen, keine Zahl).

| Nr. | Code | (a) | (b) | Begründung | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| A1 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:47`, `APP.md` |
| A2 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:51-55` |
| A3 ⛔ | 2 | 1 | 2 | Foto 6. | `Sources/Recipe.swift:95-110` |
| A4 ⛔ | 2 | 1 | 1 | Preis in App Store Connect (Inhaber). | `Sources/Recipe.swift:51-55` |
| A5 | 2 | 1 | 1 | Unverändert. | `Sources/Recipe.swift:49-50` |
| A6 | 2 | 1 | 2 | Foto 5. | Kern `CoreSettingsView.swift` |
| A7 | 2 | 1 | 2 | Unverändert; (b) nur, wenn Foto 3 die Zeile zeigt. | `Sources/PriceChoice.swift:75-80`, `Sources/Selling.swift:151-171` |
| A8 | 2 | 1 | 1 | Unverändert. | `Sources/Selling.swift:161-166` |
| A9 | 1 | 1 | 1 | Messung älter als der Stand. | `SOLL.md` Abschnitt 3 |
| A10 | 2 | 1 | 1 | Unverändert. | `Views/ItemResultView.swift` |
| A11 | 2 | 1 | 2 | Foto 4. | `Sources/FactPick.swift:119-135` |
| A12 ⛔ | 2 | 1 | 1 | **Ziel-Satz ohne Verkaufsdauer-Versprechen (WW-0165).** Sonst unverändert. | `de/en:46`, `Sources/ResultPreselect.swift` |
| A13 | 2 | 1 | 2 | Unverändert; (b) nur mit Foto 3. | `Sources/PriceChoice.swift:86-92` |
| A14 | 2 | 1 | 2 | Foto 3. | `Views/AfterSharePage.swift` |
| A15 | 2 | 1 | 1 | Unverändert. | `Views/StackView.swift` |
| A16 | 1 | 1 | 1 | Direktvergleich fehlt. | – |
| A17 | 1 | 1 | 1 | **Datenblatt um `mode` (berichtigt), `stream` und Mediathek ergänzt; Manifest vollständiger (WW-0165).** Bleibt teilweise: Datenschutzseite (Inhaber), Kamera-Satz bei größter Schrift (5b Nr. 4), „Rückfrage“ in Zustimmung/Profil gegen Datenblatt „nie“ (5b Nr. 8). | `APP.md:154`, `:161`, `:173`; `Resources/PrivacyInfo.xcprivacy` |
| A21 ⛔ | 2 | 1 | 2 | Foto 1. | `core.consent.*` |
| A18 | 2 | 1 | 1 | **Einrichtungsfragen erst beim 3. Weitergeben (WW-0163).** | `Sources/BoerseSetup.swift:39-54` |
| A19 ⛔ | 1 | 1 | 1 | **Öffnen-Fehler überall mit Hinweis, Börsen-Ansage verbunden, leere Einnahmen und Fotos-sortieren-Fehler erklärt (WW-0164/0165).** Am Gerät unbelegt; offen: 5b Nr. 1, 2, 4, 6, 10. | Abschnitt 5b |
| A20 ⛔ | 2 | 1 | 1 | Unverändert. | `Sources/Design/SurfaceStyle.swift` |

Code 38/42 → 36,2. (a) 21/42 → 20,0. (b) 28/42 → 26,7.

## 2. Teil B, Gruppe B4 (Verkaufen)

Unverändert gegenüber 19:16 (B4.1–B4.3 Code 2, (a) 1, (b) 2; B4.4 Code 2, (a) 1, (b) 1). Code 8/8 → 20,0. (a) 4/8 → 10,0. (b) 7/8 → 17,5.

## 3. Eigenes Soll (`SOLL.md` Abschnitte 5 bis 7)

Keine Zeile ändert sich (`git diff 203fbef4 28132e54 -- Apps/Wiederwert/SOLL.md` betrifft nur Kopf und Abschnitt 0). F8 bleibt Code 2 / gezählt 1 (Sicherung gebaut; Anzeige nach dem Einlesen unter iOS 17 ungesichert, 5b Nr. 2). Die Kaskade (WW-0163) ist Teil von Abschnitt 0, nicht einer gezählten Zeile. Durch Fotos (nur Fall b) steigen weiter P1, P8, P12, F2, F7.

Code 49/62 → 31,6. (a) 29/62 → 18,7. (b) 34/62 → 21,9.

## 4. Barrierefreiheit der neuen Oberfläche, Bildschirm für Bildschirm

| Bildschirm | Gut (neu seit 19:16) | Lücke (Stand jetzt) |
| --- | --- | --- |
| Ergebnis / Übergabe | „ließ sich nicht öffnen“ als Karte mit Ansage (`ShareFailure.swift:31-33`) | `.web`: Karte „App fehlt“ sagt sich beim Erscheinen an, während Safari nach vorn kommt (`ItemResultView.swift:1173`, `AfterSharePage.swift:163`, `StackView.swift:1079`) – 5b Nr. 6 |
| Börsen-Assistent | eine verbundene Ansage; Webseiten-Fall bei Rückkehr | `.app` + Foto-Hinweis: Ansage in den App-Wechsel (5b Nr. 6) |
| Kamera / Fehlerseite (Kern) | – | Fehler und Ablehnung ohne Ansage; Stapel-Karte bewusst still (5b Nr. 1); Kamera-Satz bei größter Schrift (5b Nr. 4) |
| Stapel / Sicherung | – | nach dem Einlesen unter iOS 17 evtl. keine neuen Teile ohne Neustart (5b Nr. 2) |
| Einnahmen | Satz bei Teilen ohne Verkauf | – |
| Fotos sortieren | Fehler „nicht lesbar“ angesagt, Blatt bleibt offen | Hinweis bleibt stehen (5b Nr. 10) |
| Ganze App | zwei neue Verhaltenstests (WW-0163, WW-0164) | WW-0165-Tests wieder Wortsuche (5b Nr. 9) |

## 5. Lücken, die ohne Niels, Gerät, Schlüssel oder Geld im Code behebbar sind

### 5a. Stand der 6 Lücken der Bewertung von 19:16 UTC

| Nr. | Lücke | Stand | Fundstelle / Beleg |
| --- | --- | --- | --- |
| 1 | Nach „Sicherung einlesen“ keine Absicherung gegen fehlende Anzeige (iOS 17) | **offen** | `Views/BackupView.swift`, `Views/RootView.swift`, `Views/StackView.swift:15` unverändert seit `203fbef4`; nur Gerätetest-Punkt `APP.md:55` |
| 2 | Börsen-Assistent: Ansage überlagert die Karte; Webseiten-Fall kann verloren gehen | **teilweise** | `Views/BoerseAssistantView.swift:144-145`, `:247-251`, `:384-395`; Test `WW0164AssistantAnnounceTests.swift`. Rest: Fall `.app` + Foto-Hinweis (5b Nr. 6) |
| 3 | Kamera-Satz 282 Zeichen bei größter Schrift | **offen** | `Resources/de.lproj/Localizable.strings:62` unverändert, Grenze 285 `Tests/WW0138CapturePrivacyTests.swift:40` |
| 4 | Ansage-Regeln und Großschrift-Nutzung nur Wortsuche | **teilweise** | neu Verhaltenstests `WW0163SetupLaterTests`, `WW0164AssistantAnnounceTests`; aber `WW0165FreigabeBefundeTests.swift:27-43` prüft Quelltext- und Doku-Wortlaute; `WW0153AnnouncementsTests.swift:22` weiter Wortsuche |
| 5 | `SOLL.md` Lesefehler, Kopf, Pflichtzeilen | **teilweise** | `SOLL.md:3-4`, `:48` berichtigt; P4/11/13 ausdrücklich „bis zum App-Fenster“. Veraltet seit `389e52f9`: `:46`, `:48` („nicht eingemischt“), `:69` |
| 6 | Börsen-Einrichtung beim ersten Weitergeben | **geschlossen** (WW-0163) | `Sources/BoerseSetup.swift:39-54`; neuer Zählmangel 5b Nr. 5 |

### 5b. Offene Lücken jetzt, nach Wirkung sortiert

Größe: S bis 1 Stunde, M halber Tag, L mehr. Alle in `Apps/Wiederwert` behebbar. „neu“ = durch WW-0163–0165 entstanden oder erst jetzt gefunden.

1. **Fehler- und Ablehnungsseite für VoiceOver stumm, dazu ein falscher Prüfvermerk (Freigabe-Prüfung Nr. 3; Vermerk neu).** Fundstelle: `Views/RootView.swift:215-220` (`failureHandler` merkt nur die Karte), `Views/StackView.swift:97-98` (Karte `announces: false`; Kommentar „WW-0165 nachgeprüft: die App-eigene Fehlerseite sagt sich an, `RootView.swift`, `sayAfterTransition`“ – `sayAfterTransition` steht dort nur in `CapReachedSheet`, `:276`); Kern-Fehlerseite `ScanFlow.swift:752` ohne Ansage. Ob VoiceOver den Bildschirmwechsel von selbst vorliest, ist unsicher (Gerät). Warum: A19 ⛔, Nr. 40, Nr. 10 (ein Vermerk ist kein Beleg). Vorschlag: im `failureHandler` einmal `Announce.sayAfterTransition(Announce.noticeText(notice))`; für Ablehnungen an der Stelle, die `ScanFailure.rejection` liefert, dasselbe; Kommentar `StackView.swift:97` berichtigen; reine Regel „Fehler → Ansagetext“ mit Verhaltenstest. Kern-Wunsch melden. **S**
2. **Nach „Sicherung einlesen“ keine Absicherung, dass die Teile ohne Neustart erscheinen (iOS 17; offen seit 19:16 Nr. 1).** Fundstelle: `Views/BackupView.swift:94-102`, `Views/RootView.swift:31-36`, `Views/StackView.swift:15`, `APP.md:55`. Warum: Nr. 40, A19, F8. Vorschlag wie 19:16: nur die Liste mit der `@Query` in eine Unteransicht mit `.id(listGeneration)` legen, Zähler nach `.success`/`.partial(saved > 0)` erhöhen; alternativ einmal `fetch` im Hauptkontext. Test für die Regel „wann neu laden“. **S–M**
3. **Datenblatt-Prüfung am Stand für die neue Oberfläche unvollständig (Freigabe-Prüfung Nr. 1; Erkennungslücke neu).** Fundstelle: `Tests/WW0107DataSheetTests.swift:6-19` (nur `client.analyze`, kein Strom-Weg), `Tests/DataSheetTests.swift:253` (Muster `` `([a-z_]+)` `` erkennt „`stream: true`“ in `APP.md:161` nicht, die Zeile ist ungeprüft), `:131` (Kommentar zu `mode` veraltet); `APP.md:161` „mit jeder Auswertung in der neuen Oberfläche“ gilt nicht bei „Angebot prüfen“ (`Sources/Recipe.swift:145`). Warum: Nr. 11 (Datenblatt-Prüfung am selben Stand), Nr. 4, Nr. 17. Vorschlag: Abfang-Test über `analyzeStreaming` mit eingeschalteter Oberfläche, `body.stream` in `rowForField` (`reachesAI: false`); Zeile als „`stream` (Wert `true`)“ schreiben, damit das Muster greift; Zeitraum „nicht bei Angebot prüfen“ ergänzen; Kommentar `:131` anpassen. **M**
4. **Kamera-Satz bei größter Schrift (offen seit 19:16 Nr. 3; App-Store-Stand).** Fundstelle: `Resources/de.lproj/Localizable.strings:62` (282 Zeichen, en 258), Kern-Darstellung `CaptureView.swift:266-273` ohne Scrollen, Grenze `Tests/WW0138CapturePrivacyTests.swift:40`. Warum: A19 ⛔, A17, Nr. 39. Vorschlag: Satz auf ≈ 160–180 Zeichen, Testgrenze ≤ 200; Foto 2b prüfen lassen. **S**
5. **Einrichtungs-Zähler zählt Tipper, nicht Inserate (neu, WW-0163).** Fundstelle: `Views/ItemResultView.swift:1069-1087` (jeder Tipp ohne Einrichtung zählt; mit vorgewählten Börsen bleibt der Knopf nach dem Scrollen stehen), `Views/StackView.swift:930-934`, `Sources/BoerseSetup.swift:45-48`. Zweimal tippen am selben Teil zählt doppelt, der dritte Tipp am ersten Teil fragt schon. Warum: Nr. 41 (Kaskade „ab dem 3. Inserat“), Nr. 33 (wenig Fragen im Hauptweg). Vorschlag: gezählte Teil-Kennungen (`savedItem.id`/`item.id`) als Menge speichern und `needsSetup` an `Set.count ≥ 2` hängen; Test „zweimal dasselbe Teil zählt einmal“. **S**
6. **Ansage geht in den App-Wechsel (Rest von 19:16 Nr. 2; Fall `.app` neu durch WW-0164).** Fundstelle: `Views/BoerseAssistantView.swift:250` (`.app` mit Foto-Hinweis → `Announce.say` nach dem Öffnen der Börsen-App; Karte `announces: false`, `:145`); gleiches Muster bei `.web` → Karte „App fehlt“ mit Ansage beim Erscheinen (`Views/Quiet.swift:99`) in `ItemResultView.swift:1173`, `AfterSharePage.swift:163`, `StackView.swift:1079`. Warum: A19 ⛔, Nr. 40. Vorschlag: Regel „App-Wechsel fand statt (`.app` oder `.web`) → merken, bei `scenePhase == .active` sprechen“ für alle vier Stellen, Karten dort mit `announces: false`; in `BoerseAssistantAnnounce` gleich den Zeitpunkt mit zurückgeben und testen; doppelten Punkt beim Verbinden vermeiden. **S**
7. **App-Doku widerspricht dem Code (neu bzw. bestätigt).** Fundstelle: `APP.md:33` „In TestFlight lässt sich zurückwechseln“ (kein Schalter, `Sources/NewSurface.swift:7`, `:30`; Kommentar `:14` ebenso); `APP.md:40` und `:54` „Knopf öffnet zuerst die Vorschau“ (mit gewählten Börsen nicht, `ItemResultView.swift:1082-1087`); `SOLL.md:46`, `:48`, `:69` (WW-0163 als offen/nicht eingemischt), `SOLL.md:3` Code-Stand `203fbef4`; Kommentare „erstes Weitergeben“ `ItemResultView.swift:87`, `OtherViews.swift:345`, `StackView.swift:553`, `BoerseSetupView.swift:4`. Warum: Nr. 5 (Fassung und Code-Stand), Nr. 10, Freigabe-Prüfung Nr. 8. Vorschlag: Sätze berichtigen („Zurückwechseln nur per Startargument in Entwicklungs-Läufen“; „mit gewählten Börsen führt der Knopf zur Einstell-Hilfe, die Vorschau nur ohne Börsen-Karte“); Kaskade-Zeile auf „erfüllt (WW-0163), Zählung je Tipp“; Kopf auf `28132e54` und diese Bewertung. Außerhalb `Apps/Wiederwert` mitziehen: Store-Entwurf und TestFlight-Text (1d). **S**
8. **Datenschutz- und Hinweistexte nicht deckungsgleich (Freigabe-Prüfung Nr. 5, 12).** Fundstelle: „Rückfrage“ in `de/en:954` und `:960` gegen `APP.md:155` („nie gesendet“); Knopfname „Verkaufte Artikel ansehen“ in den Datenschutz-Texten gegen „Verkäufe ansehen“ (`de:853`); vorab kein Satz, dass der Assistent Fotos in die Mediathek legt (`de:503`); Mehrzahl `de:839`, `:1142`, `:1149`. Warum: A17 (überall gleich), A19 (Deutsch vollständig), Nr. 4. Vorschlag: „Rückfrage“ streichen; Knopfnamen angleichen; Halbsatz in `boerse.assist.lead` („…und legt die Fotos oben in deine Mediathek“); `.stringsdict` für „Teil/Teile“. **S–M**
9. **Neue Tests wieder überwiegend Wortsuche (Rest von 19:16 Nr. 4).** Fundstelle: `Tests/WW0165FreigabeBefundeTests.swift:20-43` (Schlüssel vorhanden, Doku- und Quelltext-Wortlaute), `WW0117PhotoStackQueueTests.swift:34`, `WW0153AnnouncementsTests.swift:22`. Warum: Nr. 10, Nr. 21 (Stufe „in diesem Stand geprüft“). Vorschlag: Leere-Einnahmen-Regel und „Fotos nicht lesbar → Hinweis statt Schließen“ als reine Funktionen mit Ein-/Ausgabe testen; Ansage-Zeitpunkt (Nr. 6) ebenso. **M**
10. **„Fotos sortieren“: Hinweis bleibt stehen (neu, WW-0165).** Fundstelle: `Views/RootView.swift:139-148` (`photoStackNotice` nur bei gelungenem Start auf `nil`), Anzeige `Views/PhotoStackSheet.swift:47-50`. Nach „Entfernen“ des betroffenen Artikels, nach Schließen und Wiederöffnen steht „Die Fotos dieses Artikels…“ weiter, ohne zu sagen, welcher Artikel. Warum: Nr. 37 (ein Zustand nur, solange er gilt), Nr. 40. Vorschlag: Hinweis an die Artikel-Kennung binden und beim Entfernen bzw. `onDisappear` löschen; im Satz die Nummer des Artikels nennen. **S**

Insgesamt: **10 offene Lücken ohne Niels-Bezug** (VoiceOver bei Fehlern: 1, 6; Anzeige nach dem Einlesen: 2; Datenblatt-Prüfung: 3; Datenschutz-Text bei größter Schrift: 4; Kaskade-Zählung: 5; Doku: 7; Texte: 8; Testqualität: 9; Kleinigkeit: 10). Keine liegt nur im Kern, in der CI oder im Vermittler (Nr. 1 hätte eine bessere Lösung im Kern).

**In Arbeit, hier nicht bewertet:** Zweig `claude/konto1-ww-0166` (CI-Lauf 48175295919, 22:20 UTC, nicht eingemischt).

## 6. Lücken, die Niels, ein Gerät, Schlüssel oder Geld brauchen

- **Prüfvermerk zu Fotolauf 48168484194 (Code `28132e54`, Ablage `d4d05553`):** Zugang 2 öffnet `qa/privat/Wiederwert-1.enc` und trägt je Foto „geprüft“ in `docs/qualitaet/Wiederwert/LIESMICH.md` ein. Besonders Foto 2b (Satz, Auslöser und Leiste bei größter Schrift zugleich sichtbar?), Foto 3, Foto 8. Damit Fall (b) (66,1). Jede weitere Code-Änderung (z. B. WW-0166) macht die Fotos wieder älter als den Code.
- **Inhaber:** Datenschutzseite und App-Store-Datenschutzangaben gegen das neue Manifest (`OtherUserContent`, `DeviceID`); A17-Wortlaute der alten Oberfläche; Regel für den vorgewählten Preis; Freigabe der neuen Oberfläche (`NewSurface.released`); Abo-Preis (F3, A4).
- **Gerät (W-12, VoiceOver, größte Schrift, Nr. 10):** Sicherung einlesen unter iOS 17 (auch Teilerfolg); Fehler- und Ablehnungsseite mit VoiceOver; Börsen-Assistent mit/ohne Foto-Hinweis, mit/ohne Börsen-App, Rückkehr aus Safari; Einrichtung beim dritten Weitergeben; Kamera bei größter Schrift; Mitschnitt der Strom-Anfrage als Datenblatt-Beleg.
- **Lauf/Geld:** Freigabetest am Einreich-Stand (P10, Nr. 13–15), P14, Direktvergleich (A16), Wiederholbarkeit (A9), Zwei-App-Fotovergleich (A20), eBay-Sandbox, Probe App-Fenster (E2/E6).

## Freigabe (Messlatte Fassung 3.1 Nr. 11, gilt in 3.2 weiter)

**Nicht einreichbar.** Nr. 11 verlangt alles zugleich; am Stand `28132e54` fehlt:

| Bedingung (Nr. 11) | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein.** Maßgeblich gezählt 48,7 (Fall a); selbst mit Prüfvermerk 66,1 (Fall b). Das Code-Urteil 87,8 ist kein Beleg |
| alle Pflichtpunkte des eigenen Solls bestanden | **nein** (u. a. P10 Freigabe-Lauf, P14 nicht geprüft) |
| kein offener Sperrpunkt | **nein:** A19 teilweise; A1, A4, A12, A20 ohne vollen Beleg; A3, A21 nur mit ungeprüftem Foto |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft** |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise:** Bau und Simulator-Tests am inhaltsgleichen Stand grün (48155101041); Datenblatt-Abfang ohne den Strom-Weg der neuen Oberfläche (5b Nr. 3); kein Rundgang am Gerät |
| Vergleich mit der stärksten Alternative (oder Ausnahme Nr. 12) | **nein** (A16 offen) |
| Ja des Inhabers | liegt nicht vor |

Zusätzlich: Nach Masterplan Nr. 1 ist die erste einzureichende Fassung „Kleinanzeigen und eBay“ mit Veröffentlichen im App-Fenster; das ist am Code-Stand nicht gebaut. Der Store-Entwurf setzt selbst `NewSurface.released = true` voraus.

## 7. Grenzen dieser Prüfung

Nur Quelltext am Stand `28132e54` gelesen (`git show`/`git archive`); kein Bau, kein Simulator, kein Gerät. Läufe über die GitHub-Schnittstelle nachgesehen (Kopf-Stand, Job- und Schrittnamen, Ergebnis), nicht ihre Protokolle; die Inhaltsgleichheit von `1e8e7359` mit `28132e54` per `git diff --quiet` geprüft. Die Fotos sind verschlüsselt; was sie zeigen, ist aus Schaltern und Demo-Daten abgeleitet. Unsicher und am Gerät zu bestätigen: ob VoiceOver eine Ansage verwirft, die während eines App-Wechsels gesendet wird (5b Nr. 6), ob die Kern-Fehlerseite beim Erscheinen von selbst vorgelesen wird (Nr. 1), ob unter iOS 17 eingelesene Teile ohne Neustart erscheinen (Nr. 2), wie hoch der Kamera-Satz bei größter Schrift wird (Nr. 4). Die Bewertung der neuen Doku-Dateien beschränkt sich auf Widersprüche zum Code (1d); ihre Zeichenzählungen und Belegtabellen habe ich nicht nachgerechnet.
