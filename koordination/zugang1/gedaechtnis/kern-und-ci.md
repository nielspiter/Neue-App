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
