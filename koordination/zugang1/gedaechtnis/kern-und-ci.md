# Kern (PhotoCore + Proxy) und CI-Regeln (Notizen bis 4.12.)

## Wer ändert den Kern
- Früher nur der Kern-Strang auf Zweig vw10q6, Einmischen in hebc7k durch den Bau-Strang. Heute: Zugang 1 pflegt den Kern und führt zusammen (siehe koordination/zugang1/ALLGEMEIN.md).
- Kern-Typnamen dürfen in keiner App vorkommen (sonst „ambiguous“).
- proxy.yml veröffentlicht nur von hebc7k.
- Neue Bausteine als eigene Dateien ohne Wirkung auf bestehende Apps; Aussehens-Änderungen nur unter Theme .premium bzw. als Schalter, damit andere Apps gleich bleiben.

## CI-Regeln (aus Fehlern gelernt)
- 46 % der CI-Läufe wurden durch neue Pushes verdrängt. Pushes bündeln, reine Text-Commits mit [skip ci], kein neuer Push während eines eigenen laufenden Mac-Baus. Vor einer Runde scripts/ci_zeiten.py 1 ansehen.
- Vor jedem Push hebc7k einmischen und prüfen, dass an Kern-Dateien nichts zurückfällt: `git diff --stat HEAD^1 HEAD -- Packages/PhotoCore proxy/src scripts`.
- Bildschirmfotos nur bei workflow_dispatch oder „[fotos]“ / „[fotos:muster]“ in der Commit-Nachricht (zählt auch im Nachrichtentext). Alltag gezielte Fotos, volle Liste nur vor Prüfer-Runden.
- Vorrang-Job „Vorrang GainPlate abwarten“ (scripts/warte_auf_vorrang.sh); App-Zweige müssen hebc7k einmischen, sonst fehlt er.
- Höchstens 5 Macs gleichzeitig bei GitHub; GitHub-Budget 0 $ mit Stopp, Repo öffentlich (Mac-Minuten gratis) bis ein eigener Bau-Mac rund um die Uhr läuft.
- Leere Bildschirmfotos = meist ein Hänger (Lehre Habgut: minimumScaleFactor in ScrollView). `onAppear` an einer leeren Group löst nie aus. CSV mit \r\n ist in Swift EIN Zeichen.

## Bauen auf Niels' Mac (seit 4.12.)
- start_remote_control mit dem freigegebenen Ordner „Claude Xcode“ (iCloud), aber nie im iCloud-Ordner bauen. Arbeitskopie ~/Claude/neue-app (flach): `git fetch --depth 1 origin <zweig> && git checkout -f FETCH_HEAD`.
- Sperre über ~/Claude/bau-status.txt („belegt Z1 <UTC>“ / „frei <UTC>“, überschreiben statt löschen); jünger als 30 Min + xcodebuild läuft = warten.
- XcodeGen: ~/Claude/bin/xcodegen/bin/xcodegen. Bau: `xcodebuild -scheme <App> -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath ~/Claude/dd build CODE_SIGNING_ALLOWED=NO` (ca. 50 s), in `caffeinate -i`.
- Nichts installieren, keine Einstellungen ändern, vom Mac nichts pushen; danach stop_remote_control. Mac aus: über GitHub weiterbauen, nie warten.

## Kern-Bausteine (Auswahl)
- Für alle Apps: Zustimmungs-Bildschirm vor erster Auswertung (AppConfig.aiService passend zu PROVIDER), ohne Zustimmung kein Versand (AnalysisClient), Bezahlseite mit Preis auf dem Kauf-Knopf und Abbuchungsdatum, Kündigen im Profil, Foto-Prüfung dunkel/unscharf, Frontkamera.
- Vertrauens-Bausteine in Components/Trust.swift: EstimateRange, ConfidenceBadge, ReasonRow, SourceNote, NextStepCard, CorrectionSheet.
- Proxy: user_correction, gemeinsame Regeln für gleichbleibende Antworten, Not-Schalter DISABLED_APPS, Antwort mit meta (Modell, Rezept-Fassung), leeres Anbieter-Guthaben = 423 „paused“, Gemini-Denkgrenze (recipe.thinking).
- Bildschirmfoto-Schalter: -showPaywall, -qaPhoto, -qaDateOffset, -shotOutgoing, -shotLevel, -shotEmpty, -shotError, -shotOffline; Ergebnis-Fotos warten auf ShotMarker „shot-result-ready“.
- Fahrtenbuch-Bausteine W1–W3 (SealedChain/SealedBook, ReportPDF, DueReminders) sind fertig; W4–W8 erst, wenn der Fahrtenbuch-Bau startet.
- Offen: Familien-Bausteine (Dokument, Tagebuch), mehrere Gegenstände je Foto, Foto nachreichen, Rückmelde-Knopf in Test-Fassungen (vorgemerkt).

## KI-Kosten und Modelle
- Keine bezahlten Modell-Läufe ohne Anlass (nicht bestandene Prüfung oder KI-Kosten über 5 % des Monatspreises). Bezahlte Läufe nur mit Niels' Ja, vorher in docs/RUNDEN.md mit Zweck anmelden. GainPlate-Testkosten insgesamt höchstens 15 €.
- Jeder Modell-Test beginnt mit einem Probe-Aufruf und Hochrechnung; über 1 Cent je Foto Abbruch (QA_MAX_CENT_FOTO), Nachdenken begrenzt (QA_DENK_MAX 2000).
- Denk-Modelle können 5.000+ Token je Foto verbrauchen; leere Antworten über OpenRouter kosten trotzdem.
- Terra bleibt für GainPlate, Wiederwert beim heutigen Modell. Modellwahl je Aufgabentyp einmalig, geschlossen 12.12. Bei OpenAI für Bewertung/Konzept nur Astra, und nur an wichtigen Stellen. OpenAI höchstens 50 € im Monat.

## Übergabe Kern-Sitzung (11.12.2026, Sitzung session_01MbRKuBsM7g4vVwS5V1XmAt, Verlauf > 150.000 Tokens)

**Stand:** Alle Kern-Arbeiten dieser Sitzung sind eingemischt; es gibt keinen offenen Kern-PR.
- In e4wcma (Wiederwert): Strom/Teil-Ergebnisse (#368), Belege/Kamera-Satz (#406), XXL-Kamera-Satz (#524), QA-Auslöser `-qaShutter` (#526), Qualitätsseite VoiceOver + `onPhotoIssue` (#532), Bedienhilfen 1–4 (#555, #559, #564, #575), CI-Fotos zweiter Versuch (#581), Fehlerseite scrollt (#602), Profil-Reihenfolge `CoreSettingsLayout` (#604).
- In rszyxa (GainPlate): Belege (#409), `alternateEntries` (#488), XXL (#525), QA-Auslöser (#529), Qualitätsseite (#533), Bedienhilfen 1–4 (#557, #562, #565, #576), CI-Fotos (#582), Profil-Reihenfolge (über GP-PR 591, 700d324a), Geburtsjahr nicht vorbelegt (#607).
- Noch nicht nach hebc7k übernommen (macht der Koordinator beim Vereinen): alles oben seit der letzten Übernahme. Konfliktstelle ist meist der `ScanFlowConfig`-Init in `ScanFlow.swift` (e4wcma hat zusätzlich `analyzingContent`).
- Arbeitszweige (alle eingemischt, nur noch Verlauf): `claude/konto1-kern-fehlerseite` fe5c360c, `claude/konto1-kern-profil-e4wcma` 28604e75, `claude/konto1-kern-profil-reihenfolge` fd2130c1, `claude/konto1-kern-geburtsjahr` 9d06d92d, `claude/konto1-ci-fotos-zweitversuch` 8a17c6ac, `…-gp` 8dde28d9. Lauf-Zweige `claude/konto1-*-lauf` nie einmischen.

**Lauf-Regeln (aus Erfahrung):**
- Kern-Änderungen zuerst nach e4wcma, dann rszyxa; je eigener PR, gleicher Kern-Stand (Cherry-pick, `git diff` belegen).
- Nachweis-Lauf: Wegwerf-Zweig `…-lauf` = Arbeitszweig + ein Commit, der nur `scripts/aktive_apps.txt` auf die gewünschte App setzt (oder `NurKernTests` für nur Kern-Tests), Commit mit `[skip ci]`, dann **Handstart** (`gh api -X POST repos/nielspiter/Neue-App/actions/workflows/ci.yml/dispatches -f ref=<lauf-zweig>`). Grund: Bei `workflow_dispatch` liefert `scripts/changed_apps.sh` „alle“ (gefiltert durch `aktive_apps.txt`) und core=true → Kern-Tests laufen. Ein Push auf einen App-Zweig baut nur die geänderten Apps und ergibt core=false → keine Kern-Tests.
- `[skip ci]` im Kopf-Commit unterdrückt auch die PR-CI. Darum: e4wcma-Kern-Zweige mit `[skip ci]` (Nachweis per Handstart); rszyxa-Zweige ohne `[skip ci]`, weil die PR-CI dort GainPlate baut – den Push-Doppellauf sofort abbrechen (`gh api -X POST …/actions/runs/<id>/cancel`).
- Die PR-CI auf rszyxa überspringt meist „Kern-Tests“ (nur App-Bau). Kern-Tests dann aus dem e4wcma-Nachweis zitieren oder einen `NurKernTests`-Handstart machen.
- Mac-Jobs, die 15 Min. keinen Runner bekommen, bricht GitHub ab (keine Schritte, Ergebnis cancelled/abandoned) – kein Code-Fehler; nicht selbst wiederholen, wenn Fotoläufe laufen, sondern den Koordinator fragen.
- Ohne Mac: vor jedem Lauf einen unabhängigen Leseprüfer (Agent) auf Übersetzungsfallen ansetzen (Initialisierer, Zugriffsebenen, Aufrufer in allen Apps). `scripts/check_strings.py` und Vermittler-Tests (`cd proxy && npm test && npm run typecheck`) laufen lokal.

**Offene Punkte / Hinweise:**
- Bedienhilfen-Audit: Ob Kamera-Schilder, Menüleiste und Bezahlseite nach Runde 4 überall bestehen, zeigt nur ein neuer Audit-Lauf; „Text clipped“ unter festen Leisten ist vermutlich Messfehler (verdeckter Scrollinhalt).
- GainPlate hat eigene Geburtsjahr-Räder im Profil (`NewPersonalDataView`, `Z2Recalculate…`), nicht vom Kern – ob dort die Altersgrenze greift, prüft GainPlate.
- Wiederwert ordnet sein Profil über `CoreSettingsView(layout: CoreSettingsLayout(order:titles:))` selbst (Beispiel in der Meldung an den Koordinator, 10.12.).
- Vermittler-Streaming (`stream: true`) ist nur in e4wcma; der Vermittler wird erst mit Niels' Ja veröffentlicht (eBay-Routen).
