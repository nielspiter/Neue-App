# Übergabe Schlaf-Tagebuch (Bau-Chat Konto 2) · Stand 14.12.2026

Auftrag: Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md` auf `claude/project-thread-cznay1`, Tabelle Nr. 10, Rang 13).
Rahmen: Schlaf-Tagebuch, sanfter Wecker, Verlauf; keine Meditations-Inhalte, keine Diagnose (kein Medizinprodukt),
Daten bleiben auf dem Gerät. Zweig `claude/schlaf-leitbild` (vom Sammelzweig `claude/project-thread-hebc7k`), Commits nur `[skip ci]`.

## Übernahme aller Apps durch Konto 2 (14.12.2026 15:15 UTC, Anweisung des Inhabers direkt in diesem Chat)
Dieser Chat hat auf Anweisung des Inhabers (an-zweiten-zugang.md 17:55/18:25) 10 neue App-Chats angelegt und allen 21 Konto-2-Chats
(20 Apps + Videos) je einen stündlichen Wecker gegeben; die Wecker schaltet eine einmalige Runde Mi 16.12. 9:00 Wien ab
(trig_015u4GiZSb4dS7XEFEA2juuL). Liste: koordination/konto2-chats.md, Startaufträge: koordination/start-konto2/ (cznay1).
Eigener Wecker: „Wecker › Schlaf-Tagebuch (stündlich)“ trig_01HmzwBgiRyrpH6b7fd7f3o3 (Teil 2; alter Wecker trig_01UeFxyf9ZyB5jGqjuo5Huu1 gehörte Teil 1). Startauftrag: koordination/start-konto2/schlaf.md.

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

- 14.12. 13:55 Wien (Konto 1, Startauftrag koordination/start/schlaf.md): Sprachauswahl in `Sources/L10n.swift` (`AppSprache`,
  Name bewusst nicht `AppLanguage`, das gibt es im Kern), Profil „Ich“ → Sprache (Wie das iPhone + DE, EN, FR, ES, IT, PT, NL, PL),
  Wurzel mit `.id(sprache)` + `.environment(\.locale)`; Datum/Zahlen über `Date.local(...)`, `Double.oneDecimal`.
  Übersetzungen FR/ES/IT/PT/NL/PL (196 Schlüssel), vom zweiten Modell gegengelesen. `SchlafTagebuch` steht auf diesem Zweig in
  `scripts/aktive_apps.txt` (nur hier; beim Einmischen in den Sammelzweig NICHT übernehmen). Erster Prüflauf: Run 49290833236.
- Projektseite: `koordination/projektseite/projekte/schlaf.json`, Fragen `schlaf-entwuerfe`, `schlaf-mikrofon`, `schlaf-appstore-eintrag`
  (auf cznay1); Entscheidungen in `koordination/entscheidungen/schlaf.md`; Gesprächsbuch `VERLAUF.md`.

- 14.12. 17:20 Wien (Konto 2, Teil 2): Video-Abgleich Sleep Cycle in `LEITBILD.md` Abschnitt 5 (Abläufe bestätigt, Preis 39,99 €/Jahr
  belegt, keine Lücke). Fehler behoben: „Ohne Wecker“ startete trotzdem den stillen Hintergrund-Ton (`AlarmEngine.start` endet jetzt
  ohne Wecker vor dem Ton). Prüfer-Hinweis für Apple in `APPREVIEW.md`. Hürden (3 Zeilen „schlaf“) in koordination/HUERDEN.md und
  als Aufgaben in projekte/schlaf.json. Astra-Runde `frage-design-nachtbuch-1` (Bewertung blind + Astra-Entwürfe für 4 Bildschirme,
  Punkt 7 des Auftrags) steht in anfrage.txt auf cznay1 und wartet auf den Lauf „Konzept-Gegenlesen“; Ergebnis kommt als
  docs/qualitaet/gegenlesen/frage-design-nachtbuch-1.md. Bildschirmfotos 49315387289 und TestFlight 49317541093 warten auf einen Mac-Rechner.

## Nächster Schritt
1. Astra-Ergebnis frage-design-nachtbuch-1.md (cznay1) lesen, Astra-HTML zu Bildern (entwuerfe/astra/), alle Entwürfe bewerten
   (Claude + Unter-Agent blind), Runde 2 falls keine Einigung, Ergebnis in entwuerfe/abstimmung.md, Platz 1 sofort einbauen.
   (Erledigt 17:30: Kopf des Morgen-Eintrags „Guten Morgen!“ → „Vergangene Nacht“, 8 Sprachen, KI-Muster vermieden.)
2. Bildschirmfotos prüfen (Nacht, Morgen-Eintrag, Tagebuch, Verlauf, Ich, Nachtbildschirm), gegen Platz 1 vergleichen.
3. Wahl des Inhabers auf der Entwurfsseite abholen und einarbeiten.
4. Danach: Bewertungshinweis für Apple (Hintergrund-Audio nur in der Nacht), App Store Connect (Inhaber), Testversion.

## Offene Fragen / Gedanken
- Projektseite: über Dateien in koordination/projektseite/ (Steuerung überträgt).
- Mikrofon-Messung (Frage schlaf-mikrofon, Annahme nein).
- Videos zu Sleep Cycle (Aufgaben 5/6) noch nicht ausgewertet.
- Menünamen und deutsche Preise von Sleep Cycle am echten iPhone prüfen.
- Sicherungs-Wecker: AlarmKit (iOS 26) wäre zuverlässiger als eine Mitteilung; API-Stand in der CI-Xcode-Fassung erst prüfen.
