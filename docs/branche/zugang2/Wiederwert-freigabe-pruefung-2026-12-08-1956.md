# Wiederwert: Freigabe-Prüfungen nach Messlatte Nr. 11, nur Code, Texte und Tests

- **Datum:** 8.12.2026, 19:56 UTC (`date -u`)
- **Code-Stand:** `origin/claude/project-thread-e4wcma`, letzter Stand von `Apps/Wiederwert` = **`389e52f9`** (8.12.2026 19:49 UTC, „WW-0163/0164: Börsen-Einrichtung ab dem 3. Weitergeben …“). Kern (`Packages/PhotoCore`) und Vermittler (`proxy/`) vom selben Zweigstand gelesen.
- **Maßstab:** `cznay1:docs/MESSLATTE.md` (Nr. 4, 11, 13–16, A17, A19, B4), `Apps/Wiederwert/SOLL.md` (Abschnitte 0, 3, 5, 7, 8), `Apps/Wiederwert/APP.md` (Datenblatt Z. 143–175, Gerätetest-Punkte Z. 50–55).
- **Bewertet:** die neue Oberfläche (`NewSurface.isOn`). Was auch im App-Store-Stand gilt (Schalter aus oder Text ohne Schalter), ist mit **[auch App Store]** markiert.
- **Methode:** nur gelesen (`git archive` des Zweigs), nichts gebaut, nichts geändert. Fundstellen ohne Pfad-Präfix liegen unter `Apps/Wiederwert/`. „Unsicher“ heißt: im Code so gelesen, Wirkung nur am Gerät belegbar.

## 0. Wo die Freigabe nach Nr. 11 steht (Überblick, nur aus den Unterlagen)

| Bedingung Nr. 11 | Stand | Fundstelle |
| --- | --- | --- |
| mindestens 85 Punkte | 87,8 (Code) / 48,7 (gezählt nach Belegregel); nach Nr. 10/11 zählt „nicht geprüft“ nicht als bestanden | `SOLL.md:4` |
| alle Pflichtpunkte | P10 (Freigabe-Protokoll) und P14 (Dienst während der Apple-Prüfung) **offen**; P4/P11 am iPhone ungeprüft | `SOLL.md:165,171,172,175` |
| kein Sperrfehler im Freigabetest, Mindestleistung | **kein gültiger Lauf am Einreich-Stand** | `SOLL.md:140` |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | Datenblatt-Abfang-Test zuletzt belegt für Stand `3b81dd04`, nicht für `389e52f9`; dazu Befunde unten | `APP.md:145` |
| Vergleich mit der stärksten Alternative | „Vorsprung ungeprüft“ | `SOLL.md:4` |

Ergebnis: Der Stand ist schon aus den Unterlagen **nicht einreichbar**. Die drei Prüfungen unten liefern die Teile, die ohne Inhaber, Geld und Gerät gehen.

---

## Prüfung 1: Datenblatt gegen Code

| Prüfpunkt | Ergebnis | Fundstelle |
| --- | --- | --- |
| Fotos 1 bis 4, erst nach Zustimmung, ohne Ortsangaben | bestanden (gelesen): Kern schneidet auf 4 (`prefix(4)`), Zustimmungs-Sperre vor dem Versand, JPEG aus `UIImage` neu erzeugt (keine EXIF-Ortsdaten); Fotostapel schickt die ersten 4 | `Packages/PhotoCore/…/AI/AnalysisClient.swift:119,128`; `Sources/PhotoStack.swift:64-66`; `Sources/PhotoStack.swift:70-75` |
| Sprache und Land | bestanden | `AnalysisClient.swift:181-187`; `proxy/src/index.ts:283-286` |
| Optionaler Text, Korrektur (`user_correction`) | bestanden | `ScanFlow.swift:649-655`; `proxy/src/index.ts:217-218,301` |
| Fragebogen: nur `preferred_markets`, `goal` (nicht Alter, Erfahrung, Geld-Ziel) | bestanden | `Sources/Recipe.swift:131-142`; Test `Tests/DataSheetTests.swift:106-114` |
| `mode = check_offer` „bleibt beim Vermittler“ | **Befund:** Der Vermittler gibt `mode` inzwischen an den KI-Dienst weiter (fester Wert, kein Freitext). Datenblatt-Zeile und Test sagen das Gegenteil | `proxy/src/recipes/resale.ts:567-568` gegen `APP.md:154` und `Tests/DataSheetTests.swift:131,147` (`reachesAI: false`) |
| `user_question` nie gesendet | bestanden (Code); aber Texte nennen eine „Rückfrage“, siehe Prüfung 2 | `Tests/DataSheetTests.swift:263-267,306-349` |
| Feld `stream` (neue Oberfläche) | **Befund:** Mit der neuen Oberfläche läuft die Auswertung als Strom (`analyzingContent` gesetzt), die Anfrage trägt dann zusätzlich `"stream": true`. Das Feld steht nicht im Datenblatt. Technisch, ohne Personenbezug | `Sources/Recipe.swift:144-146`; `ScanFlow.swift:671`; `StreamingAnalysis.swift:91`; `AnalysisClient.swift:186,209` |
| Abfang-Test „auch mit neuer Oberfläche“ | **Befund (Testlücke):** WW-0107 schaltet nur den Schalter um und ruft dann denselben `client.analyze(…)` ohne Strom auf. Der echte Weg der neuen Oberfläche (`analyzeStreaming`, Feld `stream`) wird nie abgefangen. Würde er abgefangen, schlüge `rowForField` fehl, weil `body.stream` fehlt | `Tests/WW0107DataSheetTests.swift:6-19`; `Tests/DataSheetTests.swift:199-226,137-150` |
| App-Schlüssel, `X-Device-Id`, `services`, `prompt_cache_key` | bestanden | `AnalysisClient.swift:179-185`; `proxy/src/index.ts:288-294,304` |
| eBay-Suche nur auf Tipp, nur belegte Angaben | bestanden (Code und Test) | `Tests/DataSheetTests.swift:117-126,272-276` |
| eBay-Verbindung: Tausch nur Code bzw. Erneuerungs-Zeichen + App-Schlüssel, ohne Gerätekennung | bestanden | `Sources/EbayProxyExchange.swift:23-31`; `Sources/EbayConnect.swift:111-112`; Test `Tests/WW0081EbayConnectTests.swift:81-85` |
| eBay-Veröffentlichung: nur Datenblatt-Felder, keine PLZ | bestanden (Test mit Attrappe); an eBay-Sandbox ungeprüft | `Tests/WW0122EbayDataSheetTests.swift:33-62` |
| eBay-Anzeige öffnen (`Link(T(…), destination:)`) | Hinweis: Der Öffnen-Test erkennt diese Form absichtlich nicht (Kommentar). Kein Datenabfluss (Adresse kommt von eBay), aber eine Lücke in der Prüfregel | `Sources/Views/EbayConnectCard.swift:39-40`; `Tests/DataSheetTests.swift:316` |
| PLZ nur lokal, nur Zwischenablage auf Tipp | bestanden | `Tests/WW0107DataSheetTests.swift:22-53`; `Sources/Views/OtherViews.swift:353-354` |
| Zwischenablage nur dieses Gerät, 10 Minuten, nur Text, ein einziger Zugriffsweg | bestanden | `Sources/BoerseAssistant.swift:322-369`; Test `Tests/WW0076ClipboardSourceTests.swift` |
| Fotos in die Mediathek beim Börsen-Assistenten (`BoersePhotoHook`) | **Befund (Datenblatt-Lücke):** Beim ersten großen Knopf legt die App Fotos des Teils **ohne eigenen Tipp auf „Foto sichern“** in die Mediathek. Das Datenblatt nennt nur „Foto sichern“. Bei eingeschalteten iCloud-Fotos lädt iOS sie in die iCloud (nicht durch Wiederwert, aber gegen den Satz „nur auf dem iPhone“ zu prüfen). Die Systemabfrage nennt es (InfoPlist) | `Sources/BoerseAssistant.swift:412-428`; `Sources/Views/BoerseAssistantView.swift:232-243`; `APP.md:172`; `Resources/de.lproj/InfoPlist.strings` |
| Sicherung (`StackBackup`) nur auf Tipp, Ziel wählt der Nutzer, Zwischendatei gelöscht | bestanden (gelesen) | `Sources/Views/BackupView.swift:55-60,71-86`; `Sources/StackBackup.swift:166,176` |
| Warteschlange „Fotos sortieren“ (`PhotoStackStore`) | **Befund (klein, Datenblatt-Lücke):** bis 120 verkleinerte Fotos dauerhaft in Application Support (vom Geräte-Backup ausgenommen), wird bei „Alle Daten löschen“ entfernt. Lokal und richtig, aber im Datenblatt und im Begriff „Bestand“ nicht genannt | `Sources/PhotoStackStore.swift:3-29,78-85`; `Sources/Views/OtherViews.swift:365` |
| Ergebnis-Zwischenspeicher des Kerns (`ResultCache`, 14 Tage, bis 80 Ergebnisse) | Hinweis: lokal, bei „Alle Daten löschen“ gelöscht; im Datenblatt nicht erwähnt | `Packages/PhotoCore/…/AI/ResultCache.swift:6-10`; `Packages/PhotoCore/…/Shell/CoreServices.swift:202-206` |
| Analytics, Logs | bestanden: keine Analyse-Bibliothek, kein `print`/`Logger` in App und Kern; Vermittler loggt nur „temperature abgelehnt“ ohne Nutzerdaten | grep über `Sources`; `proxy/src/providers/openai.ts:33` |
| Datenschutz-Manifest (`PrivacyInfo.xcprivacy`) | **Befund:** (a) Der Kern liest Datei-Zeitstempel (`modificationDate`) für den Ergebnis-Zwischenspeicher; dafür fehlt der Pflicht-Grund `NSPrivacyAccessedAPICategoryFileTimestamp`. (b) Gesammelte Daten nennen nur Fotos, nicht den eingetippten Text und die Gerätekennung. Ob Apple das beim Hochladen beanstandet, ist nur beim Hochladen prüfbar (unsicher) | `Resources/PrivacyInfo.xcprivacy`; `Packages/PhotoCore/…/AI/ResultCache.swift:41,62-65` |
| Kurzfassung SOLL 8 gegen APP.md | **Befund (Doku):** SOLL nennt „Fotos (1 bis 3)“ und eine gesendete „Rückfrage“; APP.md sagt 1 bis 4 und „nie gesendet“ | `SOLL.md:210` gegen `APP.md:149,155` |
| Vermittler am Netz = Code auf `e4wcma`? | nicht prüfbar ohne Zugang (welche Fassung veröffentlicht ist, steht nicht im Repo) | – |

## Prüfung 2: Texte gegen das Soll

Gelesen: 1098 Schlüssel je Sprache in `Resources/{de,en}.lproj/Localizable.strings`, dazu die über `texts:` ersetzten Kern-Texte (`Sources/Recipe.swift:67-91`) und Kern-Fehlertexte, die die App nicht ersetzt. Schlüssel und Platzhalter DE/EN sind deckungsgleich (Skript-Abgleich; Zahlenunterschiede nur bei Datumsschreibweise und 19 Uhr / 7 pm).

| Prüfpunkt | Ergebnis | Fundstelle |
| --- | --- | --- |
| Verbotene Wörter F9 („Scanner“, „Kleinanzeigen KI“, „Anzeige aufgeben“, „Top-Anzeige“, „Pur“) | bestanden (kein Treffer in Localizable/InfoPlist) | grep |
| „garantiert“, „verkauft sich“, „echt“ als Urteil | bestanden: „echt“ nur verneinend oder als „echte Verkäufe“ = eBay-Suche | `de…:286,578,635,673` |
| Unbelegtes Versprechen | **Befund [auch App Store]:** „Lieber etwas günstiger, dafür in wenigen Tagen verkauft“ / „sold within days“ verspricht eine Verkaufsdauer ohne Beleg | `de/en…:46` (`q.goal.quick.sub`) |
| „Fertiges Inserat“, „Fertiger Inseratstext“ | **Befund [nur App Store]:** alte Oberfläche verspricht ein fertiges Inserat; neue sagt „Entwurf“ (bestanden) | `de…:7,11,258` gegen `:8,253,259` |
| A17 Begrüßung | **Befund [nur App Store]:** `q.welcome.b3` sagt „Mit dem Foto gehen **nur** Sprache, Land und deine Antworten …“ – eingetippter Text und Korrektur gehen aber auch mit. Neue Fassung `q.welcome.b3.new` nennt den Text (bestanden). APP.md hält den alten Satz bewusst „wörtlich“ | `de/en…:12` gegen `:13`; `Sources/Recipe.swift:204`; `APP.md:145` |
| A17 Zusatz „nicht zum Training / kurz vorhalten“ bei jedem „nicht gespeichert“ | bestanden (Begrüßung, Kamera-Satz, Profil, Zustimmung) | `de…:12,13,62,944,954,955`; Test `Tests/WW0138CapturePrivacyTests.swift` |
| „bleibt auf dem iPhone“ pauschal | bestanden auf neuer Oberfläche (`bargain.disclaimer.new` nennt die Übertragung). **Befund [nur App Store]:** `bargain.disclaimer` „Nur auf diesem iPhone gespeichert.“ direkt nach einer Foto-Auswertung, ohne Hinweis auf die Übertragung | `de/en…:635` gegen `:636` |
| Profil-Datenschutz alte Fassung vollständig? | **Befund [nur App Store], klein:** nennt keine Korrektur, obwohl sie gesendet wird | `de/en…:954` |
| „Rückfrage“ in Zustimmung und Profil | **Befund (klein) [Zustimmungstext auch App Store]:** Texte sagen, eine eingetippte „Rückfrage“ gehe mit; Wiederwert bietet keine an und sendet nie `user_question` (Datenblatt „nie“). Mehr gesagt als gesendet, aber widersprüchlich zum Datenblatt | `de/en…:949,955`; `APP.md:155` |
| Name des eBay-Knopfs in Datenschutz-Texten | **Befund (klein):** Texte nennen „Verkaufte Artikel ansehen“; im Preis-Schritt der neuen Oberfläche heißt der Knopf „Verkäufe ansehen“ (EN beide „See sold items“, also nur DE) | `de…:951,955` gegen `de…:848` |
| Veraltet nach WW-0163 | **Befund:** Profil sagt „Wiederwert fragt einmal beim ersten Weitergeben“; Code fragt erst beim dritten | `de/en…:410` gegen `Sources/BoerseSetup.swift:40,50-54` |
| Unbelegte Angabe zu Maßen | Hinweis (unsicher): „…darunter die Beschreibung mit Zustand und Maßen“ – Maße stehen nur drin, wenn eingetragen | `de/en…:499` |
| Nicht mehr verwendete Texte | **Befund (Aufräumen):** rund 45 Schlüssel ohne Verwendung im App-Code (Suche nach Schlüssel und Präfix), u. a. `home.*` (darunter „KI-Schätzung: In deinen Teilen stecken etwa“), `next.*`, `items.*`, `stage.*`, `handover.price.*`, `bargain.verdict.*.body` (Preisurteile wie „Handeln lohnt sich“), `bargain.rule.short`, `afterShare.next.hint`. Nicht sichtbar, aber Gefahr, dass sie wieder eingebaut werden | `de…:115-143,343,641-644,745-748,842,1059` |
| Mehrzahl | **Befund A19 (klein):** „Sicherung erstellen (1 Teile)“, „Noch 1 Teile gratis“, „nachdem 1 Teile eingelesen waren“ (keine `.stringsdict`) | `de…:834,1137,1144` |
| Bedeutung DE/EN | bestanden in den geprüften Datenschutz-, Bezahl-, Fehler- und Leertexten (Stichprobe ca. 60 Schlüssel) | – |

## Prüfung 3: Rundgang nach Code – Fehlerwege und leere Zustände

| Zustand | Was der Nutzer sieht (Schlüssel) | Ausweg | VoiceOver | Ergebnis | Fundstelle |
| --- | --- | --- | --- | --- | --- |
| Kein Netz bei der Auswertung | Kern-Fehlerseite `failure.title` + `error.offline` + `core.failure.notCounted`; danach Karte im Stapel `quiet.offline.*` | „Noch einmal“, „Neues Foto machen“, „Zum Stapel“, „Schließen“ | **Fehlerseite des Kerns sagt nichts an; Karte im Stapel bewusst still** („die Fehlerseite hat es schon gesagt“ – stimmt laut Code nicht) | **Befund (unsicher, Gerät)** | `ScanFlow.swift:728-770` (kein `Announce`/`AccessibilityNotification` im Capture-Ordner); `Sources/Views/StackView.swift:96-97`; `Sources/Views/RootView.swift:207-221` |
| Vermittler-Fehler, Pause, Grenze des Dienstes | `error.server` / `error.paused` / `error.rateLimited`; Stapel-Karte `quiet.paused.*` | wie oben; Karte nur „Verstanden“ | wie oben | Befund wie oben; zusätzlich klein: 429 (Minuten-Grenze) heißt „macht gerade Pause“ | `Sources/QuietStates.swift:95-97` |
| Ablehnung „kein verkaufbares Teil“ | `result.none.title` + KI-Satz `note` (oder `result.none.body`) + `core.failure.notCounted` | „Neues Foto machen“, „Zum Stapel“, „Schließen“ | Kern sagt nichts an | bestanden bis auf Ansage; Hinweis: KI-Text `note` erscheint ungefiltert | `Sources/Views/RootView.swift:303-309`; `ScanFlow.swift:436-443,780-826` |
| Unvollständige Antwort | `scan.incomplete.*` | wie Ablehnung | wie Ablehnung | bestanden bis auf Ansage | `Sources/Views/RootView.swift:307` |
| Faire Obergrenze | Blatt `cap.title` + `cap.notice.*` | „Zum Stapel“, „Schließen“ | angesagt nach dem Übergang | bestanden | `Sources/Views/RootView.swift:225-234,252-276` |
| Keine Kamera-Erlaubnis | Kern `capture.denied` | „Einstellungen öffnen“, Mediathek | – | bestanden | `CaptureView.swift:170-185` |
| Fotozugriff (Hinzufügen) verweigert | `share.photoDenied.*` / `photoPrep.noAccess.*` | „Einstellungen öffnen“; Börse öffnet trotzdem | angesagt (Assistent: verbunden mit Öffnen-Ergebnis) | bestanden | `Sources/ShareFailure.swift:26-28`; `Sources/PhotoPrep.swift:30-41`; `Sources/Views/BoerseAssistantView.swift:243-251` |
| Teilen abgebrochen | `share.cancelled.*` | „Verstanden“, erneut teilen | angesagt | bestanden | `Sources/ShareFailure.swift:20-22,41-44` |
| Börsen-App fehlt | Übergabe: `share.appMissing.*`; Assistent: `boerse.assist.appNotOpened` + „App im App Store laden“ | Webseite geöffnet | angesagt | bestanden; **unsicher:** „App ist nicht auf diesem iPhone“ wird auch gesagt, wenn die App da ist, die Adresse aber kein universeller Link ist (Gerätetest W-12) | `Sources/PlatformOpening.swift:13-23` |
| Weder App noch Webseite öffnen | Übergabe/Nach-dem-Teilen/Stapel: **nichts** (`.failed` ergibt keinen Hinweis); nur der Assistent hat `boerse.assist.openFailed` | keiner | stumm | **Befund (stummer Fehler, selten)** | `Sources/PlatformOpening.swift:21-23`; `Sources/Views/ItemResultView.swift:1172-1173`; `Sources/Views/AfterSharePage.swift:162-163`; `Sources/Views/StackView.swift:1077-1078` |
| Assistent ohne Auswertung | `boerse.assist.noFacts.*` | „Zurück“ | **nicht angesagt** (`announces: false`), Schalter „eingestellt“ bleibt bedienbar | Befund (klein) | `Sources/Views/BoerseAssistantView.swift:152-155,163-170` |
| eBay ohne Schlüssel | Karte unsichtbar (`.notAvailable`) | – (keine Sackgasse) | – | bestanden | `Sources/Views/EbayConnectCard.swift:28` |
| eBay: Verbinden/Veröffentlichen scheitert | `ebay.connect.failed`, `ebay.publish.*` | erneut | angesagt | bestanden (an Sandbox ungeprüft) | `Sources/Views/EbayConnectCard.swift:20,73-89,109` |
| Leerer Stapel | `stack.empty.title` + `stack.empty.body.new` | „Erstes Teil fotografieren“ | still (Dauerkarte, gewollt) | bestanden | `Sources/Views/StackView.swift:132-134`; `Sources/QuietStates.swift:29-34` |
| Filter ohne Treffer | `stack.filter.empty(.again)` | Tipp auf „Alle“/Zahl | – | bestanden | `Sources/Views/StackView.swift:147` |
| Kein weiteres offenes Teil nach dem Teilen | `afterShare.noNext`, Knopf entfällt | „Weiter fotografieren“ | – | bestanden | `Sources/Views/AfterSharePage.swift:70-86` |
| Leere Einnahmen | `quiet.earn.*` **nur, wenn der Stapel ganz leer ist**. Mit Teilen, aber ohne Verkauf: Ring mit 0 €, Wochenzahlen, kein erklärender Satz | „Erstes Teil fotografieren“ (passt nur bei leerem Stapel) | still | **Befund (Leerzustand ohne Text)** | `Sources/Views/OtherViews.swift:136-139` |
| Fotos sortieren: Fotos nicht ladbar / Liste voll | `photoStack.failed`, `photoStack.full(Now)` | erneut wählen, entfernen | angesagt | bestanden | `Sources/Views/PhotoStackSheet.swift:41-51,186-214` |
| Fotos sortieren: Artikel-Fotos nicht lesbar | Blatt schließt, **nichts passiert** (`guard !images.isEmpty else { return }`) | keiner | stumm | **Befund (Sackgasse, selten)** | `Sources/Views/RootView.swift:137-149` |
| Fotos sortieren an der Grenze | Grenzen-Blatt, Artikel bleibt in der Liste | „Zum Stapel“ | angesagt | bestanden | `Sources/Views/RootView.swift:143-148` |
| Sicherung: kaputt / zu neu / Teilerfolg / Erstellen scheitert | `backup.failed`, `backup.tooNew`, `backup.partial`, `backup.makeFailed` | erneut versuchen; Teilerfolg ergänzt nur den Rest | angesagt | bestanden; ob neue Teile sofort im Stapel erscheinen: Gerätetest | `Sources/Views/BackupView.swift:61-107`; `APP.md:55` |
| Sicherung bei leerem Stapel | Knopf „Sicherung erstellen (0 Teile)“ ausgegraut, ohne Satz | – | – | Hinweis (klein) | `Sources/Views/BackupView.swift:26-31` |
| Angebot prüfen: Fehler | nur Kern-Fehlerseite (kein `onFailure`, kein „Zum Stapel“) | „Noch einmal“, „Neues Foto“, „Schließen“ | Kern sagt nichts an | bestanden bis auf Ansage | `Sources/Views/RootView.swift:110-122` |
| Angebot prüfen ohne Vergleichspreis | kein Urteil, `bargain.history.noCompare`, `bargain.compare.hint` | Vergleich eintragen | – | bestanden (P7) | `Sources/Views/BargainView.swift:103,128`; `de…:715` |
| Zustimmung fehlt / abgelehnt | Kern fragt vorher; `error.consentMissing`; Stapel-Karte entfällt | – | – | bestanden | `Sources/QuietStates.swift:87-88`; `AnalysisClient.swift:128` |
| Nebenbefund Freigabetest (SOLL 3, Nr. 14) | „Funktion nicht geprüft“ bei Elektrogeräten und Sicherheitshinweis (Kindersitz, Helm) stehen nur als Anweisung im Prompt, Ziel `condition.summary`/`note`; kein Nachschritt, kein Test, und der Inseratstext übernimmt `condition.summary` nicht | – | – | **Befund (unsicher, braucht Freigabelauf)** | `proxy/src/recipes/resale.ts:519,555`; kein Treffer in `proxy/test/resale.test.ts`, `Tests/export-faelle.json`; `Sources/Views/ItemResultView.swift:1770` |

---

## Befunde, im Code behebbar (nach Schwere)

1. **Datenblatt-Prüfung deckt den echten Weg der neuen Oberfläche nicht ab** (Prüfung 1). Abfang-Test mit eingeschalteter Oberfläche über `analyzeStreaming` laufen lassen; `body.stream` als technische Zeile ins Datenblatt (`APP.md`) und in `rowForField`. Größe **M**. Ohne das ist die „Datenblatt-Prüfung am selben Stand“ (Nr. 11) für die neue Oberfläche nicht belegt.
2. **Datenblatt-Zeile `mode` falsch** (geht laut `resale.ts:567-568` an den KI-Dienst). `APP.md:154` auf „Vermittler → KI-Dienst“, `DataSheetTests.swift:147` auf `reachesAI: true`, Kommentar Z. 131 anpassen. Größe **S**.
3. **Stumme Fehlerseite für VoiceOver** (Prüfung 3): Der Kern sagt Fehler und Ablehnung nicht an; die Karte im Stapel ist bewusst still. Ohne Kernänderung: im `failureHandler` (`RootView.swift:207-211`) einmal `Announce.sayAfterTransition(...)` mit dem Fehlertext; für den Kern als Wunsch melden. Größe **S**. Wirkung nur am Gerät belegbar.
4. **Datenschutz-Manifest unvollständig**: Grund für Datei-Zeitstempel (Kern-Zwischenspeicher) und gesammelte Datentypen (eingetippter Text, Gerätekennung) ergänzen; mit dem Inhaber abgleichen, was in App Store Connect steht. Größe **S** (unsicher, ob Apple es beanstandet).
5. **Fotos in die Mediathek ohne eigenen Tipp** fehlen im Datenblatt (`BoersePhotoHook`); Absatz in `APP.md:172` ergänzen, im Assistenten-Text `boerse.assist.lead` einen Halbsatz („legt die Fotos oben in deine Mediathek“). Größe **S**.
6. **[auch App Store] Unbelegtes Verkaufsversprechen** `q.goal.quick.sub` „in wenigen Tagen verkauft“ → z. B. „Lieber etwas günstiger, um schneller zu verkaufen“. Größe **S**.
7. **[nur App Store] A17-Texte der alten Oberfläche**: `q.welcome.b3` („nur …“ ohne Text/Korrektur), `bargain.disclaimer` („Nur auf diesem iPhone gespeichert“), `core.settings.privacy.body` (ohne Korrektur). Da APP.md den Begrüßungssatz „wörtlich“ festhält: Entscheidung des Inhabers nötig, ob die alte Fassung so eingereicht werden darf; sonst auf die `.new`-Wortlaute ziehen. Größe **S**.
8. **Veralteter Profiltext nach WW-0163**: `profile.boersen.none` „beim ersten Weitergeben“ → „beim dritten Weitergeben“ bzw. „wenn du zum dritten Mal weitergibst“ (DE/EN), Kommentare `OtherViews.swift:341`, `ItemResultView.swift:87`, `StackView.swift:552` und SOLL 0.1 (`SOLL.md:46`) mitziehen. Größe **S**.
9. **Stummer Fehler „Plattform ließ sich nicht öffnen“** an drei Stellen (`PlatformOpening.failure` liefert für `.failed` nichts). Eigenen Hinweis wie `boerse.assist.openFailed` ergänzen. Größe **S**.
10. **Leere Einnahmen bei vorhandenen Teilen ohne Verkauf** ohne erklärenden Satz: `quiet.earn.*` auch zeigen, wenn `summary.soldCount == 0`, Knopf dann „Zum Stapel“ statt „Erstes Teil fotografieren“. Größe **S**.
11. **Sackgasse Fotos sortieren**, wenn die gespeicherten Fotos eines Artikels nicht lesbar sind (`RootView.swift:142`): Hinweis und Blatt wieder öffnen, Artikel zum Entfernen anbieten. Größe **S**.
12. **Texte aufräumen**: „Rückfrage“ aus `core.consent.details.text`/`core.settings.privacy.body.new` streichen oder als „wird nicht angeboten“ führen; DE-Knopfname in den Datenschutz-Texten an „Verkäufe ansehen“ angleichen; rund 45 unbenutzte Schlüssel (darunter Preisurteile) löschen und einen Test gegen verwaiste Schlüssel ergänzen; Mehrzahl „1 Teil“ (`.stringsdict`); SOLL 8 Kurzfassung (1 bis 4 Fotos, keine Rückfrage). Größe **M** (viele kleine Stellen).

Außerhalb der zwölf, für den Freigabelauf vormerken: Elektro-„Funktion nicht geprüft“ und Sicherheitshinweise nur per Prompt, nicht im Inseratstext und ohne Test (SOLL 3, Nr. 14). Ob das ein Sperrfehler am fertigen Text ist, zeigt nur ein Lauf; ein Nachschritt im Vermittler wäre **M**.

## Nur am Gerät oder mit dem Inhaber prüfbar

- **Inhaber:** Ja zum Einreichen; Freigabe der neuen Oberfläche (`NewSurface.released`); ob die alte Oberfläche mit `q.welcome.b3` und `bargain.disclaimer` eingereicht werden darf (A17-Wortlaut ist Rechtsfrage, `cz:MESSLATTE.md:75`); Datenschutzseite und App-Store-Datenschutzangaben gegen Manifest; Abo-Preise in App Store Connect; Stand des veröffentlichten Vermittlers (ob `resale.ts` vom Zweig `e4wcma` am Netz ist).
- **Gerät:** Gerätetest W-12 (Übergabe an Vinted, Kleinanzeigen, eBay, ohne Reste); ob VoiceOver die Fehler- und Ablehnungsseite von selbst vorliest; ob „App fehlt“ fälschlich bei installierter App erscheint; Sicherung einlesen unter iOS 17 (erscheinen die Teile sofort, auch nach Teilerfolg, `APP.md:55`); Fotos in der Mediathek „oben“ und iCloud-Fotos-Verhalten; größte Schrift auf Fehler- und Leerkarten; Zeit bis zum Ergebnis.
- **Lauf/Geld:** Freigabetest am Einreich-Stand (P10, Nr. 13–15, darunter Elektro- und Sicherheitsfälle); Abfang-Test-Lauf für `389e52f9` in der CI; eBay-Sandbox (Schlüssel); P14 (Dienst während der Apple-Prüfung, Guthaben); Vergleich mit der stärksten Alternative (Nr. 12).
