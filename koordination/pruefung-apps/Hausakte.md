# Hausakte (Folenda) · claude/scanner-leitbild · 6bee7b846
Urteil: Scan, Texterkennung, PDF, Suche und Notfallmappe sind echt programmiert; Fristen und Erinnerungen können aber als „sicher erkannt“ falsch sein bzw. ausbleiben, und die Face-ID-Sperre verdeckt ein offenes Papier nicht.
Pfade: S = Apps/Hausakte/Sources. Nur Quelltext geprüft, keine Läufe. Kamera-Weg ist auch in der CI nie gelaufen (seedDemo bricht in S/Views/RootView.swift:147 ab).

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Kamera-Scan mehrseitig, Kanten, Filter | SOLL P3 | geht | RootView.swift:222-252 (Apples Dokumentkamera). Gerätetest offen |
| Kamera-Fehler/kein Zugriff | P3 | fehlt | RootView.swift:249-251: schließt stumm, kein Hinweis |
| Vorhandenes Foto/PDF einlesen | Leitbild (PDF-Werkzeuge) | fehlt | RootView.swift:148-152: Fotoauswahl nur ohne Dokumentkamera (Simulator); kein PDF-Import |
| PDF je Papier ohne Wasserzeichen, Teilen | P2, P9 | geht | Scanning.swift:60-73, DocumentView.swift:83 (PDF ohne Textebene) |
| Seiten nachträglich ergänzen/löschen/drehen | Leitbild | fehlt | DocumentView.swift hat keine Seitenfunktion |
| Texterkennung auf dem Gerät | P4 | geht | Scanning.swift:11-29 (VNRecognizeTextRequest); kein Test mit echtem Bild |
| Ablegen vor Ende der Erkennung | filing.recognizing „Ablegen ist schon möglich“ | halb | Scanning.swift:118-126 trägt nur Text+Frist nach; Art „Sonstiges“/Mappe „Wohnen“ bleiben, Art später nicht änderbar; App-Ende = Text für immer leer |
| Suche im Text | P4 | geht | DocStore.swift:76-85, Test testRoundTrip |
| Mappen-Vorschlag, änderbar | P5 | geht | Classifier.swift:100, FilingView.swift:242-272 |
| Fristen erkennen mit Textstelle | P6, „Folenda rät nie“ | halb | DeadlineFinder.swift:81-95,127-129, siehe P1 |
| Mehrere Fristen je Papier (Ende + Kündigung) | SOLL 3.2 | fehlt | Models.swift:190 ein Feld; findAll verwirft Rest |
| Erinnerung | P6 | halb | FilingView.swift:413-415, siehe P2 |
| Fristen abhaken/zurückholen | VORSTELLUNG | geht | DocStore.swift:64-70 + Test |
| Notfallmappe ein PDF mit Verzeichnis | P7 | geht | EmergencyBinder.swift:87-129, Test zählt Seiten |
| Vollständigkeit | V3 | geht | DocStore.swift:104-108 + Test |
| Face-ID-Sperre | P8 | halb | RootView.swift:50 (Überlagerung) gegen :69 (Blatt), siehe P3 |
| Unterschrift | Leitbild | fehlt | kein PencilKit/Signatur im Quelltext; nirgends versprochen |
| Schwärzen von Ausweisen | SOLL 10 | fehlt | kein Code |
| KI-Auslesen „nur auf Ihren Wunsch“ | SOLL 10, Text me.stamp.ai | Schein | de.lproj:167 nennt Funktion; kein Knopf, Recipe.swift:15 „spätere Runde“ |
| Sicherung/Gesamt-Export | SOLL 12 | fehlt | MeView.swift:114-118 „kommt später“ |
| Gratis-Grenze 15 | SOLL 11 | geht | DocStore.swift:48 + Test |

Tests: 20, prüfen Wirkung von Speicher, PDF, Fristen-Text. Nicht geprüft: Bild→Text, Ablauf Erlaubnis→Erinnerung, Sperre, Fristen in Wochen/Jahren.

## Aufgaben
- Hausakte-P1 Falsche Fristen mit Siegel „sicher erkannt“. monthOffset kennt nur Monate: „Kündigungsfrist 6 Wochen zum 31.12.2027“ → kündbar bis 31.12.2027 (6 Wochen zu spät); „Garantie 2 Jahre ab <heute>“ → Garantieende heute; „Vertragsbeginn 01.01.2024, Kündigungsfrist 3 Monate“ → 01.10.2023. „Zahlbar spätestens 15.01.2027“ gilt als Kündigungsfrist.
  Änderung: Logic/DeadlineFinder.swift: Wochen, Tage und Jahre rechnen; Datum VOR dem Schlüsselwort nie .sure; Kündigung nur mit Bezug (zum/vor Ablauf); vergangene oder unklare → keine Frist; „spatestens“ allein streichen.
  Abnahme: Tests mit genau diesen 4 Sätzen → 19.11.2027 / heute+2 Jahre / nil / nil. Inhaber: nein
- Hausakte-P2 Erste Erinnerung wird nicht geplant: Beim Ablegen läuft die Planung vor der Erlaubnis (RootView:82), nach dem Ja folgt keine neue (FilingView:414, DocumentView:125, DeadlinesView:173). Erst nächster App-Neustart oder nächste Änderung holt es nach. Außerdem: Frist in 60 Tagen bei 90 Tagen Vorlauf → keine Erinnerung, Anzeige nennt trotzdem ein vergangenes Datum.
  Änderung: nach requestPermission ReminderPlanner.refresh aufrufen und bei Rückkehr in den Vordergrund; vergangener Vorlauf → nächster Tag 9 Uhr.
  Abnahme: frische App, 1 Papier mit Frist, Ja → sofort 1 geplante Mitteilung (pendingNotificationRequests); Test Frist +60 Tage → Plan nicht leer. Inhaber: nein
- Hausakte-P3 Offenes Papier bleibt trotz Sperre sichtbar: Dokument-Blatt liegt über LockView.
  Änderung: RootView.swift: Sperre als eigenes oberstes Fenster (UIWindow) oder beim Hintergrund openDoc/scanned/Teilen-Blätter schließen.
  Abnahme: Sperre an, Papier öffnen, Hintergrund, zurück, Face ID abbrechen → nur Sperrbild. Inhaber: nein
- Hausakte-P4 Datenverlust möglich: Ist index.json unlesbar (Gerät gesperrt, Formatwechsel), startet die App leer und überschreibt beim nächsten Speichern alles (DocStore.swift:180-190). Bei Speicherfehler steht das Papier trotzdem im Verzeichnis (:119-120).
  Änderung: Lesefehler merken, dann nicht schreiben, Kopie index.bak, Meldung; add erst nach Erfolg anhängen.
  Abnahme: Test mit kaputter index.json: Datei bleibt erhalten, add wirft Fehler. Inhaber: nein
- Hausakte-P5 Ablegen vor Ende der Erkennung: recognizeLater soll auch unberührte Art/Mappe/Titel setzen; leere pageTexts beim Start nachholen; „Art ändern“ und „Text neu erkennen“ in DocumentView.
  Abnahme: Test: Papier mit leerem Text + Bild „REISEPASS“ → Art Reisepass, Mappe Ausweise. Inhaber: nein
- Hausakte-P6 Einlesen aus Fotos/Dateien (PDF) auf dem iPhone. Änderung: RootView.swift Menü am Scan-Knopf, fileImporter + photosPicker. Abnahme: PDF aus „Dateien“ landet als Papier mit Text. Inhaber: nein
- Hausakte-P7 Text „Die KI liest ein Papier nur auf Ihren Wunsch aus“ streichen (8 Sprachen, me.stamp.ai; APP.md), da es sie nicht gibt. Abnahme: Text weg. Inhaber: nein
- Hausakte-P8 Gesamt-Export aller PDFs (ZIP/Ordner) und Zeile „iCloud-Backup kommt später“ entfernen. Unterschrift (PencilKit auf PDF) nur, wenn gewünscht. Inhaber: ja (Unterschrift ja/nein)
