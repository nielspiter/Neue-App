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
  Fragebogen `counter` + `tiles` · Einstieg `straightToScan` (3 kurze Seiten, dann sofort Aufnahme) · Bezahlseite `calm` ·
  Fahrplan `stepper` · Karten `outlined` · Knöpfe `capsule, solid` · Hintergrund `plain` · Schrift `serif, semibold` ·
  System `premium`. Farbwelt „Tinte & Papier“ (Papier #F6F0E4, Tinte #1F2A26, Ziegel #B8452A, Tanne #2F5D50).
- Technik: `AVAudioEngine` → m4a; `SFSpeechAudioBufferRecognitionRequest` mit `requiresOnDeviceRecognition = true`;
  Zusammenfassung über `FoundationModels` (iOS 26). Hintergrund-Ton (`UIBackgroundModes: audio`), Dateischutz
  `completeUnlessOpen` (Aufnahme läuft bei gesperrtem Bildschirm weiter).
- Schutz: Einwilligungs-Seite im Einstieg, feste Zeile im Aufnahme-Bildschirm, wahlweise Hinweis vor jeder Aufnahme (Ich).
- Datenblatt (in der App unter Ich): gespeichert Ton, Text, Ordner, Einstellungen; übertragen: nichts.
- Datenschutz/Hilfe: `docs/wortlaut/privacy.html`, `docs/wortlaut/support.html` (Name/Anschrift/E-Mail fehlen noch).
- Bildschirmfotos: `screenshots.txt` (`-seedDemo YES`, `-startTab folders|search|me`, `-openFirst YES`, `-shotRecord YES`).

## Offen
- Live-Aktivität (Pause/Stopp auf dem Sperrbildschirm), Widget, Kurzbefehl für den Action-Button (eigenes Ziel).
- Ab iOS 26 `SpeechAnalyzer` (bessere lange Aufnahmen).
- Entscheidung: Aufnahmen aus der iPhone-Sicherung ausnehmen? (zurzeit nicht).
- CI baut Wortlaut erst, wenn die Steuerung es in `scripts/aktive_apps.txt` einträgt.

## Wünsche an den Kern
1. `CoreSettingsView` ohne Block „Fotos und KI-Dienst“ für Apps, die nichts übertragen (Wortlaut hat deshalb eine
   eigene Ich-Seite mit Abo, Wiederherstellen, Rechtlichem und Löschen).
2. `offerPaywallAfterFirstResult()` öffentlich machen, damit Apps ohne `ScanFlowView` die gleiche Regel nutzen
   (Wortlaut bildet sie in `RootView.offerPaywallOnce()` nach).
3. `textRole` mit Schriftart der App (Serif), damit Überschriften nicht von Hand gesetzt werden müssen.
