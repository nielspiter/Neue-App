# Übergabe Wortlaut (Gesprächs-Mitschrift) · Stand 14.12.2026

Bau-Chat „1 App-Programmierung › Mitschrift (Konto 2)“, übernommen von Konto 1 (Zugang 1) am 14.12.2026 auf Anweisung des
Inhabers (docs/abstimmung/an-zweiten-zugang.md auf cznay1, Nachtrag „Konto 2 übernimmt die Hauptarbeit“).
Zweig `claude/mitschrift-leitbild` (abgezweigt vom Sammelzweig `claude/project-thread-hebc7k`), App-Ordner `Apps/Wortlaut`.
Verfahren: `docs/LEITBILD_VERFAHREN.md` (cznay1). Aufnahme und Abschrift nur auf dem iPhone, nichts verlässt das Gerät.
Commits nur `[skip ci]`; kein Mac-/CI-Lauf ohne Ja des Inhabers (Regel 10.12.); nichts unter `scripts/` ändern; kein Wochenabo.

## Erledigt
- Schritt 1–2 (Konto 1): `LEITBILD.md` – Leitbild **Otter**, Abgleich Whisper Notes und Apple Sprachmemos. 6 Video-Links in
  `docs/leitbild/videos/auftraege.md` (Block 14.12. „Gesprächs-Mitschrift“), Auswertung durch den Video-Chat steht aus.
- Schritt 3 (Konto 1): `SOLL.md` – Menü Gespräche · Ordner · [● Aufnehmen] · Suche · Ich; Abschrift mit Apples Spracherkennung
  auf dem Gerät; Zusammenfassung nur mit Apples Modell auf dem Gerät; kein Proxy-Rezept.
- Schritt 4, Satz A (Konto 1): `entwuerfe/quellen/a/satz-a.html` – 16 Entwürfe (je Bildschirm A1/A2: Start, Aufnahme, Abschrift,
  Leiste, Ordner/Suche, Bezahl, Ich, Gesamt).

- Schritt 4, Satz B (Konto 2, zweites Modell unabhängig): `entwuerfe/quellen/b/satz-b.html` (Welt 1 „Tinte & Papier“, Welt 2 „Nacht & Bernstein“).
- Auswahlseite: `entwuerfe/auswahl.html` + `entwuerfe/README.md` (Rangfolge mit Begründung), Bilder `entwuerfe/bilder/`
  (gerendert mit Playwright aus den beiden Quell-Dateien). **Veröffentlicht (privat): https://claude.ai/artifact/JCZWKYbUDB1g8kooBXbzPZ**
  Platz 1 überall Satz B Welt 1 („Tinte & Papier“, passt zum Soll): Start-B1, Aufnahme-B1, Abschrift-B1, Leiste-B1, Ordner-B1
  (Suche nach Ordner-B2 in Welt-1-Farben), Bezahl-B1, Ich-B1, Gesamt-B1. **Wahl des Inhabers steht aus; bis dahin Platz 1.**

## Bau (läuft, Konto 2) – Platz 1 als vorläufige Wahl
Angelegt (noch nicht kompiliert, kein Mac in der Umgebung):
- `project.yml` (Mikrofon, Spracherkennung, Hintergrund-Ton; kein Proxy nötig), `Config/`, `Resources/` (InfoPlist DE/EN,
  PrivacyInfo ohne gesammelte Daten), `Sources/L10n.swift`.
- `Sources/Models.swift`: SwiftData `Conversation` (Absätze als JSON), `Folder`; `Storage` (Tondateien in Documents/Recordings,
  Dateischutz `completeUnlessOpen`, damit bei gesperrtem Bildschirm weiter aufgenommen wird).
- `Sources/Transcript.swift`: reine Logik (Absätze nach Pause, Zeittexte, Suche, Gratis-Grenze 3 Gespräche/Woche, Titelvorschlag).

Plan der restlichen Dateien: `Recorder.swift` (AVAudioEngine → m4a + `SFSpeechAudioBufferRecognitionRequest` mit
`requiresOnDeviceRecognition`, Aufgabe wird nach `isFinal` neu gestartet, Zeit-Versatz je Aufgabe), `Player.swift`
(AVAudioPlayer), `Summary.swift` (FoundationModels nur iOS 26 + `#if canImport`), `Export.swift` (TXT, SRT, PDF über Kern
`ReportPDF`, M4A), `Recipe.swift` (Theme Welt 1, `.dock`, `scanSymbol: mic.fill`), Ansichten je Platz 1, eigene Ich-Seite
(statt `CoreSettingsView`, weil deren Datenschutz-Block von Fotos und KI-Dienst spricht → Wunsch an den Kern in APP.md),
Texte DE/EN, Tests, `APP.md`, `screenshots.txt`, Symbol, `docs/wortlaut/privacy.html`.

## Wichtig für den Prüflauf
- `scripts/aktive_apps.txt` lässt die CI nur GainPlate und Wiederwert bauen. Für einen Prüflauf von Wortlaut muss die Steuerung
  (nicht dieser Chat, nichts unter scripts/ ändern) Wortlaut dort eintragen oder den Lauf anders freigeben. Kein Lauf ohne Ja.

## Offen (Reihenfolge)
1. Restliche Dateien (s. o.), offline prüfen (check_strings).
2. Live-Aktivität/Widget/Action-Button-Kurzbefehl (eigenes Erweiterungs-Ziel) erst nach der ersten Testversion.
3. Ab iOS 26 `SpeechAnalyzer` statt `SFSpeechRecognizer` (bessere lange Aufnahmen).
4. Videos auswerten lassen (Reiter-Namen, Bezahlseite des Leitbilds), Preise nach Handbuch Teil E.
5. Frage für später: Aufnahmen aus der iCloud-Sicherung des iPhones ausnehmen? (Zurzeit nicht ausgenommen; Wortlaut selbst überträgt nichts.)
