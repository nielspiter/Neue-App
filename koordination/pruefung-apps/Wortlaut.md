# Wortlaut (Fonotinta) · claude/mitschrift-leitbild · 3a207f7ef
Urteil: Schreibt wirklich nur auf dem Gerät mit und ist für den gesperrten Bildschirm eingerichtet; für lange Gespräche ist es nicht verlässlich: Ein Anruf beendet die Aufnahme unbemerkt, ein Absturz vernichtet alles, längere Stille schaltet die Abschrift dauerhaft ab.
Pfade: S = Apps/Wortlaut/Sources. Nur Quelltext geprüft; echte Aufnahme ist nie gelaufen (CI nutzt Recorder.demo()).

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Aufnahme m4a, Pause, Markieren | SOLL Aufnahme | geht | Recorder.swift:74-141 |
| Live-Abschrift nur auf dem Gerät | SOLL Technik | geht | Recorder:87,173 requiresOnDeviceRecognition = true; sonst nur Ton mit Hinweis |
| Lange Gespräche („beliebig lang“) | Store, Bezahlseite | halb | Recorder:196-207, siehe P2, P3 |
| Gesperrtes iPhone | Store „läuft weiter“ | geht | project.yml UIBackgroundModes audio, Models.swift:85-94; am Gerät 60 Min. zu prüfen |
| Anruf, Siri, Kopfhörer-Wechsel | – | fehlt | keine Behandlung von interruption/routeChange/ConfigurationChange im ganzen Quelltext |
| Rettung nach Absturz/leerem Akku | – | fehlt | Gespräch erst bei Stopp gespeichert (RootView.swift:81-90); offene m4a ohne Abschluss unlesbar; Datei bleibt verwaist |
| Letzter Satz nach Stopp | – | halb | Recorder:144-159: Endergebnis der Erkennung wird nicht abgewartet |
| Abschrift nachholen aus Ton | – | fehlt | kein SFSpeechURLRecognitionRequest |
| Zeitmarken, Sprung zur Stelle | SOLL Abschrift | geht | TranscriptView.swift:195-203; Genauigkeit der Zwischenergebnisse unsicher |
| Wort-Markierung beim Abspielen | SOLL Abschrift | halb | nur Absatz (TranscriptView:189); Store sagt es ehrlich |
| Sprecher von Hand, für alle | SOLL | halb | „für alle“ nur bei bereits benannten (TranscriptView:381,455): Namen erst Absatz für Absatz |
| Text korrigieren, Titel, Löschen | SOLL | geht | TranscriptView:368-423 |
| Suche mit Sprung | SOLL | geht | Transcript.swift:80, SearchView + Test |
| Ordner | SOLL | geht | FoldersView, TranscriptView:339 |
| Export TXT, PDF, Ton | SOLL Teilen | geht | Export.swift:45-100, Kern ReportPDF; Fehler beim Erstellen bleibt stumm (:396) |
| Export SRT | SOLL | halb | Export:56-62: ein Untertitel = Absatz bis 70 Wörter |
| Zusammenfassung (iOS 26) | SOLL | halb | Summary.swift:19,25,31; TranscriptView:399-408, siehe P5 |
| Hinweis Einwilligung vor jeder Aufnahme | VORSTELLUNG „vor jeder Aufnahme (abschaltbar)“ | halb | RootView:72: Vorgabe aus; feste Zeile im Bildschirm vorhanden |
| Live-Aktivität, Widget, Kurzbefehl | SOLL Technik | fehlt | kein Ziel; im Store nicht behauptet |
| Gratis 3/Woche | SOLL | geht | Transcript.swift:115-129 + Test |

Tests: 11, nur Textlogik (Absätze, Suche, Export). Recorder ganz ohne Test.

## Aufgaben
- Wortlaut-P1 Unterbrechung: Nach Anruf/Siri/Kopfhörer-Wechsel stoppt der Ton, Anzeige bleibt „Läuft“, der Rest fehlt.
  Änderung: Recorder.swift: interruptionNotification, routeChangeNotification, AVAudioEngineConfigurationChange beobachten; Phase „unterbrochen“, automatisch weiter (Format neu), Mitteilung falls nicht möglich.
  Abnahme: Test mit simulierter interruptionNotification: phase wechselt, nach Ende wieder recording; am iPhone: Anruf bei Min. 2, Datei enthält Ton danach. Inhaber: ja (1 Gerätetest)
- Wortlaut-P2 Stille beendet die Abschrift: 3 Fehler ohne Wörter in Folge setzen transcribes = false für den Rest (Recorder:200-201), angezeigt wird fälschlich „kann diese Sprache nicht“. Pausen können mitzählen.
  Änderung: „keine Sprache erkannt“ nicht zählen, mit wachsender Wartezeit neu starten, in Pause gar nicht starten.
  Abnahme: Test: 5 leere Fehler, dann Wörter → Wörter erscheinen. Inhaber: nein
- Wortlaut-P3 Textverlust bei langen Aufnahmen (unsicher, am Gerät prüfen): pending wird durch jedes Zwischenergebnis ersetzt (Recorder:197). Beginnt die Erkennung nach einer Pause neu ohne Endergebnis, ist der vorige Text weg; Stopp wartet nicht auf das Endergebnis.
  Änderung: Rücksprung (deutlich weniger/neue Wörter) erkennen und vorher sichern; stop() bis 3 s auf isFinal warten; ab iOS 26 SpeechAnalyzer; verspätete Rückrufe alter Aufgaben per Kennung verwerfen.
  Abnahme: Test mit Folge „10 Wörter → 2 neue Wörter ohne Ende“ → 12 Wörter; 60-Min.-Tondatei: Wortzahl ≥ 90 % der Referenz. Inhaber: nein
- Wortlaut-P4 Absturzschutz: Gespräch bei Start anlegen, Absätze alle 10 s sichern, Ton absturzfest schreiben (CAF oder Teilstücke), beim Start verwaiste Dateien anbieten.
  Änderung: Recorder.swift, RootView.swift, Models.swift. Abnahme: App nach 2 Min. beenden → Gespräch mit Ton und Text nach Neustart da. Inhaber: nein
- Wortlaut-P5 Zusammenfassung liest nur die ersten 12.000 Zeichen (rund 13 Min.), ohne es zu sagen; Fehler → Knopf springt stumm zurück; Anweisung nur Deutsch/Englisch.
  Änderung: Summary.swift abschnittsweise + Gesamtfassung, Fehlertext, Sprache des Gesprächs. Abnahme: Punkt aus Minute 50 taucht auf; Fehler sichtbar. Inhaber: nein
- Wortlaut-P6 „Abschrift neu erstellen“ aus der Tondatei auf dem Gerät (TranscriptView-Menü); carryOver liegt ungenutzt bereit (Transcript.swift:36). Abnahme: Gespräch mit leerem Text bekommt Text. Inhaber: nein
- Wortlaut-P7 Leistung: handle() baut bei jedem Zwischenergebnis alle Absätze neu auf dem Haupt-Thread (Recorder:205). Änderung: nur neue anhängen. Schreibfehler/voller Speicher (:263 try?) melden. Abnahme: 20.000 Wörter, < 5 ms je Aufruf. Inhaber: nein
- Wortlaut-P8 SRT in Stücke ≤ 84 Zeichen/7 s teilen; Sprecher auf „alle unbenannten danach“ anwenden; Knopf „Einstellungen öffnen“ bei fehlendem Mikrofon. Inhaber: nein
