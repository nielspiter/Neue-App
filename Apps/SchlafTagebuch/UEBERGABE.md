# Übergabe Schlaf-Tagebuch (Bau-Chat Konto 2) · Stand 14.12.2026

Auftrag: Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md` auf `claude/project-thread-cznay1`, Tabelle Nr. 10, Rang 13).
Rahmen: Schlaf-Tagebuch, sanfter Wecker, Verlauf; keine Meditations-Inhalte, keine Diagnose (kein Medizinprodukt),
Daten bleiben auf dem Gerät. Zweig `claude/schlaf-leitbild` (vom Sammelzweig `claude/project-thread-hebc7k`), Commits nur `[skip ci]`.

## Stand (14.12.2026)
- Ruhepause der Steuerung beendet („Weiter“, ca. 00:54 UTC).
- Schritt 1–2: `LEITBILD.md` fertig (Leitbild **Sleep Cycle**; App Store/Hilfeseiten gesperrt → Teile „vermutet“).
- Schritt 3: `SOLL.md` (Arbeitsname **Nachtbuch**; Menü Nacht · Tagebuch · [Gute Nacht] · Verlauf · Ich; keine Messung,
  keine Diagnose, nichts verlässt das iPhone; Vorsprung: Schlafprotokoll als PDF für den Arzttermin; Preis 35,99 €/Jahr, 8,99 €/Monat).
- Schritt 4: Entwurfsseite **https://claude.ai/artifact/LzdMXvfUohh24rmtZTf4QZ** (Quelle `entwuerfe/auswahl.html`, Text `entwuerfe/README.md`;
  Satz A dieser Chat in `quellen/a/` (Generator lag im Scratchpad, Ergebnis-HTML im Repo), Satz B zweites Modell in `quellen/b/`).
  Platz 1: Start-B1, Ablauf-B1, Leiste-A1 (in den Farben von B1), Tagebuch-B1, Verlauf-B1, Profil-B1, Gesamtbild-B1
  (Creme #FBF3E8, Terrakotta #C4552B, Salbei #4F7F68, Nachtkarte #3A2630, Serifen-Überschriften). Wahl des Inhabers steht aus.
- FRAGE Mikrofon-Messung gemeldet (Empfehlung: nein, nur Tagebuch + Wecker) → so wird gebaut.
- Aufbau-Variante (Vorschlag, mind. 8 von 15 anders als jede vergebene Zeile): dock · segments · tiles · mittig · planThenMain ·
  calm · rings · none · stepper · outlined · rounded, solid · grouped · default/serif, heavy. Eintrag in VARIANTEN.md macht Zugang 1.

- Bau mit Platz 1 (14.12., noch nicht von der CI übersetzt): Ordner `Apps/SchlafTagebuch` (Xcode-Projekt/Schema `SchlafTagebuch`,
  Anzeigename „Nachtbuch“, Bundle `com.nielspiter.nachtbuch`), `docs/nachtbuch/privacy.html` + `support.html`.
  - `Sources/`: `Recipe.swift` (Theme premium, Variante, Abos 35,99/8,99 €, Fragebogen Ziel/Weckzeit/Schlafbedarf/Fenster),
    `Models.swift` (SwiftData `Night`, Abend-Notizen, Einschlafstufen), `SleepMath.swift` (Rechnungen, `AlarmPlan`-Rampe),
    `AlarmEngine.swift` (stiller Ton hält die App wach, Glockenton `Resources/morgenglocken.wav` selbst erzeugt, Sicherung über
    drei Mitteilungen zur Weckzeit), `SleepProtocol.swift` (PDF 14 Nächte), `Palette.swift` (Farben B1, Gesichter), `DemoNights.swift`.
  - `Views/`: `RootView` (Menü dock: Nacht · Tagebuch · [Gute Nacht] · Verlauf · Ich), `NightHomeView` (Start-B1),
    `NightFlowView` (Abend-Notizen → Nachtbildschirm mit Schlummern/Aufstehen), `MorningEntryView` (Ablauf-B1),
    `DiaryView` (Tagebuch-B1), `TrendView` (Verlauf-B1, Swift Charts), `ProfileScreen` (Profil-B1, eigene Liste statt
    `CoreSettingsView`, weil dessen Datenschutz-Teil eine KI-Übertragung beschreibt), `AlarmSettingsSheet`, `PlanView`.
  - Gratis: Wecker, Tagebuch, 7 Tage Verlauf. Plus: 30 Tage, Notizen-Vergleich, PDF.
  - Offline geprüft: `scripts/check_strings.py` OK (193 Schlüssel DE/EN). Swift nur gelesen (kein Mac), Gegenlesen durch Helfer.

## Nächster Schritt
1. Ein CI-Lauf (Bau + Tests + Bildschirmfotos) erst mit Ja der Steuerung/des Inhabers (Regel 10.12.); Fehler beheben.
   Beim Lauf: `scripts/aktive_apps.txt` nicht ändern; Push ohne [skip ci] löst den Bau dieser App aus.
2. Bildschirmfotos prüfen (Nacht, Morgen-Eintrag, Tagebuch, Verlauf, Ich, Nachtbildschirm), gegen Platz 1 vergleichen.
3. Wahl des Inhabers auf der Entwurfsseite abholen und einarbeiten.
4. Danach: Bewertungshinweis für Apple (Hintergrund-Audio nur in der Nacht), App Store Connect (Inhaber), Testversion.

## Offene Fragen / Gedanken
- Projektseite (Artefakt PY2xeB2Wor974HWYvf41ii) ist aus Konto 2 nicht erreichbar: die Steuerung muss die Zeile `schlaf` dort nachziehen.
- Mikrofon-Messung (FRAGE 14.12., Empfehlung nein).
- Menünamen und deutsche Preise von Sleep Cycle am echten iPhone prüfen.
- Sicherungs-Wecker: AlarmKit (iOS 26) wäre zuverlässiger als eine Mitteilung; API-Stand in der CI-Xcode-Fassung erst prüfen.
