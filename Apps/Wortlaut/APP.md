# Wortlaut (Gesprächs-Mitschrift auf dem Gerät)

**In einem Satz:** Gespräch mit einem Tipp aufnehmen, sofort mitlesen, später durchsuchen und als Dokument teilen –
Ton und Text werden von der App nie übertragen.

- Zielgruppe: Menschen mit Gesprächen, die sie nicht mitschreiben wollen oder können (Arzttermin, Elterngespräch,
  Behörde, Kundentermin, Vorlesung). Leitbild Otter (`LEITBILD.md`), Soll `SOLL.md`, Entwürfe `entwuerfe/`.
- Art **N** (kein Foto, keine KI über das Netz). Rang 4 der „Rangliste ohne Kapital“.
- Bundle-ID `com.nielspiter.wortlaut` · App-ID im Rezept `wortlaut` · **kein Proxy-Rezept** (nichts wird gesendet).
- Abos: `wortlaut.premium.yearly`, `wortlaut.premium.monthly`, 7 Tage gratis testen. Kein Wochenabo.
  Preise: offen, nach Handbuch Teil E (Preis-Regel); in der App nur Platzhalter aus dem Kern.
- Gratis: 3 neue Gespräche je Woche, beliebig lang, Lesen, Suche, Teilen als Text und Ton. Abo: unbegrenzt, eigene
  Ordner (über die 2 Start-Ordner hinaus), Teilen als PDF und Untertitel, Zusammenfassung (nur wo das iPhone sie kann).
  Bezahlseite erscheint von selbst genau einmal: nach der ersten fertigen Abschrift.
- Aufbau-Variante (vorläufig, Platz 1 der Entwurfsseite): Menü `dock` (Mittelknopf Aufnehmen, Symbol `mic.fill`) ·
  Fragebogen `counter` + `tiles` · Einstieg `straightToScan` (3 kurze eigene Seiten `WelcomeView`, dann sofort Aufnahme) · eigene Bezahlseite `PlusView` ·
  Fahrplan `stepper` · Karten `outlined` · Knöpfe `capsule, solid` · Hintergrund `plain` · Schrift `serif, semibold` ·
  System `premium`. Farbwelt „Tinte & Papier“ (Papier #F6F0E4, Tinte #1F2A26, Ziegel #B8452A, Tanne #2F5D50).
- Technik: `AVAudioEngine` → m4a (mono, 44,1 kHz, 64 kbit/s, bleibt bei Kopfhörer-Wechsel gleich); Abschrift nur auf dem Gerät:
  ab iOS 26 `SpeechAnalyzer`, wenn das Sprachpaket geladen ist, sonst `SFSpeechRecognizer` mit
  `requiresOnDeviceRecognition = true`. Zusammenfassung über `FoundationModels` (iOS 26), Abschnitt für Abschnitt.
  Hintergrund-Ton (`UIBackgroundModes: audio`), Dateischutz `completeUnlessOpen`.
- Verlässlichkeit (22.12.): Anruf/Siri/Kopfhörer halten an und setzen von selbst fort (`Recorder`), sonst Mitteilung.
  Absturzschutz: Zwischenstand und 10-s-Teilstücke in `Application Support/Rescue`, Rettung beim nächsten Start (`Rescue`).
  „Abschrift neu erstellen“ aus der Tondatei (`FileTranscriber`).
- Markenzeichen: **Gesprächsband** (`Band`, `ConversationBand`): Länge maßstäblich zur Dauer, Stücke zur Redezeit, Fähnchen
  für Markierungen; in der Abschrift zugleich Abspielleiste mit Zeiger. Start, Abschrift, Ordner.
- Schutz: Einwilligungs-Seite im Einstieg, Hinweis vor jeder Aufnahme (ab Werk an, unter Ich abschaltbar), feste Zeile
  im Aufnahme-Bildschirm.
- Datenblatt (in der App unter Ich): gespeichert Ton, Text, Ordner, Einstellungen; übertragen: nichts.
- Datenschutz/Hilfe: `docs/wortlaut/privacy.html`, `docs/wortlaut/support.html` (Name/Anschrift/E-Mail fehlen noch).
- Bildschirmfotos: `screenshots.txt` (`-seedDemo YES`, `-startTab folders|search|me`, `-openFirst YES`, `-shotRecord YES`).

## Offen
- Live-Aktivität (Pause/Stopp auf dem Sperrbildschirm), Widget, Kurzbefehl für den Action-Button (eigenes Ziel).
- Am Gerät ungeprüft: echtes Mikrofon und echte Erkennung (60 Min.), Anruf, Kopfhörer, gesperrter Bildschirm, `SpeechAnalyzer`,
  Zusammenfassung mit Apple Intelligence. Im Simulator laufen dafür Nachbauten (`Tests/RecorderTests.swift`).
- Entscheidung: Aufnahmen aus der iPhone-Sicherung ausnehmen? (zurzeit nicht).
- CI baut Wortlaut erst, wenn die Steuerung es in `scripts/aktive_apps.txt` einträgt.

## Wünsche an den Kern
1. `CoreSettingsView` ohne Block „Fotos und KI-Dienst“ für Apps, die nichts übertragen (Wortlaut hat deshalb eine
   eigene Ich-Seite mit Abo, Wiederherstellen, Rechtlichem und Löschen).
2. `offerPaywallAfterFirstResult()` öffentlich machen, damit Apps ohne `ScanFlowView` die gleiche Regel nutzen
   (Wortlaut bildet sie in `RootView.offerPaywallOnce()` nach).
3. `textRole` mit Schriftart der App (Serif), damit Überschriften nicht von Hand gesetzt werden müssen.
