# Übergabe: Trainings-Tagebuch (App-Ordner Haltungscheck)

## Aktueller Stand (Konto 2, Chat „1 App-Programmierung › Trainings-Tagebuch“, Sitzung session_017o49zAdo9xXS5TzYwEozpc)
- 14.12. 00:51 UTC: ÜBERNOMMEN von Konto 1 gemeldet (cznay1, koordination/meldungen/an-steuerung.md). Sammelzweig hebc7k eingemischt.
- Freigabeliste `.claude/settings.json` vom Sammelzweig zu übernehmen wurde in dieser Sitzung von der Sicherheitsprüfung abgelehnt → nicht übernommen (INFO an Steuerung).
- Fertig: `leitbild-recherche.md` (Belege), `LEITBILD.md` (Leitbild Hevy, Abgleich Strong; Abschnitt 3 = Soll: Menü Verlauf · Training · Ich,
  Technik-Prüfung als Reiter „Technik“ der Übungs-Seite, Bezahlseite erst nach dem ersten Training, Verlauf immer gratis).
- Fertig: Entwurfsseite https://claude.ai/artifact/CbAohDaUwkWM67G826LVea (privat), Quelle `entwuerfe/` (README mit Platz 1–4).
  Platz 1: Start-A1, Training-B1, Leiste-A1, Uebung-B1, Statistik-B1, Ich-B1, Gesamtbild-A2. Wahl des Inhabers steht aus.
- FRAGEN an die Steuerung (14.12. 01:25 UTC): Name (Empfehlung „Satzbuch“), Preis (Empfehlung 24,99 €/Jahr, 3,99 €/Monat). Bis zur Antwort: Arbeitsname, Preise aus APP.md.
- Video-Ergebnisse unter `docs/leitbild/videos/Haltungscheck/` (cznay1): noch keine (nur suche.md).

- 14.12. 01:04 UTC: Bau geht weiter in „Teil 2“ (session_017o49zBpwuTe2Ru4Rvs7JdW); Teil 1 ruht.
- 14.12. 01:20 UTC (Teil 2): Meldung „Teil 2 übernimmt“ gesendet. Schritt 1 erledigt: `SOLL.md` neu (Tagebuch zuerst, alter Inhalt als Anhang „Baustein Technik“). Antworten zu Name/Preis/Plätzen: noch keine (geprüft in an-zweiten-zugang.md).

## Bau-Stand (Teil 2, 14.12. ca. 02:30 UTC) – gebaut mit Platz 1, NICHT kompiliert (kein Mac, Prüflauf braucht Ja des Inhabers)
- `SOLL.md` neu (Tagebuch zuerst; altes Soll = Anhang „Baustein Technik“).
- Übungs-Bibliothek: `Sources/Training/ExerciseLibrary.swift` (Konto 1, 61 Übungen, Namen DE/EN in der Datei). Teil 2 legt dort nichts an.
- Tagebuch (Teil 2), Ordner `Sources/Log/`:
  - `Lifts.swift` (Übersetzer Bibliothek + eigene Übungen → `Lift`, `Measure`), `LogModels.swift` (SwiftData: `Workout` mit Übungen als JSON,
    `Routine`, `CustomLift`, `BodyMeasure`; `StarterPlan` = 6 Einsteiger-Pläne), `LogMath.swift` (Volumen, Rekorde, 1-Wdh.-Schätzung,
    Steigern-Hinweis, Wochen-Serie, Statistik), `WorkoutSession.swift` (laufendes Training, übersteht Neustart; Pausen-Uhr mit Endzeit + Mitteilung),
    `DemoLog.swift` (Beispiel-Trainings für Bildschirmfotos).
  - Ansichten `Sources/Log/Views/`: `HistoryScreen` (Verlauf, Start-A1), `TrainingScreen` (Leiste-A1, Routinen-Editor, Plan-Blatt, Gratis-Grenzen
    3 Routinen / 7 eigene Übungen), `ActiveWorkoutView` (Training-B1: Satz-Zeilen, Vorwert, Satz-Art, Pausen-Leiste, Steigern-Hinweis),
    `LiftPickerSheet` (Suche, Muskel-Filter, eigene Übung), `FinishViews` (Speichern + Zusammenfassung), `LiftDetailView` (Übersicht · Verlauf ·
    Technik · Rekorde; `TechniqueLauncher` öffnet den alten Haltungscheck-Ablauf), `MeScreen` (Ich-B1, Statistik-B1, Übungen, Kalender, Körpergewicht;
    Technik-Korrekturen/-Verlauf und Einstellungen als Blätter).
  - `RootView`: Menü Verlauf · Training · Ich; Bezahlseite einmal nach dem ersten gespeicherten Training (`satzbuch.paywallAfterFirst`).
  - Bezahlseite und Begrüßung auf Tagebuch umgeschrieben (Texte DE+EN, `check_strings.py` OK). Tests: `Tests/TrainingLogTests.swift`.
- Unabhängige Durchsicht auf Übersetzungsfehler lief (Ergebnis siehe VERLAUF.md).

## Nächste Schritte
1. Ergebnis der Durchsicht einarbeiten; danach FRAGE an den Inhaber: Mac-Prüflauf für Haltungscheck (Bau + Tests) – Empfehlung ja.
2. Fragebogen an das Tagebuch anpassen (heute noch Technik-Fragen; `PlanRevealView` zeigt Technikplan) – Vorschlag: Ziel, Erfahrung, Tage/Woche, Schmerzen; Plan-Seite schlägt einen Einsteiger-Plan vor.
3. Name (Empfehlung „Satzbuch“) und Preis (Empfehlung 24,99 €/3,99 €) nach Antwort in `APP.md`, `Recipe.swift` (displayName), `project.yml` (CFBundleDisplayName) eintragen.
4. `screenshots.txt` auf die neuen Reiter (`history`, `training`, `me`) umstellen; App-Symbol prüfen (Kniebeuge-Figur passt).
5. Danach Schleife: Messlatte-Selbstprüfung, Soll-Punkte P1–P13 mit Fotos belegen.

---
(Ältere Übergabe von Konto 1:)

Stand 14.12.2026 ~00:50 UTC · von Chat „Trainings-Tagebuch · Leitbild“ (Konto 1) · Zweig `claude/training-leitbild`
(abgezweigt von `claude/project-thread-hebc7k`). Grund: `koordination/SOLL.md` Nachtrag 14.12. ca. 01:50 Wien (Konto 2 baut).

## Auftrag (aus der Steuerung, 13.12.)
App „Trainings-Tagebuch ohne Trainer“, Rang 5 der Rangliste ohne Kapital (Eintrag `kraft` in
`koordination/projektordner/branchenreport/rangliste-ohne-kapital.json` auf cznay1: Markt „Krafttraining & Fitnesspläne“,
DE-Apps MCI, Hevy, Pushing Limits Club; US-Führer LADDER; Abdeckung 0,3; ohne Videos/Trainer). Die bestehende App
**Haltungscheck wird ein Baustein darin** (Technik-Prüfung per Foto/Video). Verfahren: `docs/LEITBILD_VERFAHREN.md` (cznay1).
Kern nicht ändern; gebaut wird erst nach der Wahl des Inhabers (Vorbild Fangbuch: vorläufig mit Platz 1 bauen ist üblich geworden).

## Entscheidungen dieses Chats
- **Ordner bleibt `Apps/Haltungscheck`** (Bundle `com.nielspiter.haltungscheck`, Aufbau-Zeile „Haltungscheck“ in
  `docs/VARIANTEN.md`: Menü classic, segments, tiles, links, planThenMain, spotlight, rings, corners, timeline, elevated,
  capsule/solid, grouped, default/bold; Farben Fuchsia `#C026D3`, Violett `#6D28D9`). Eigener neuer Name: noch offen.
- Leitbild vermutlich **Hevy** (DE-Liste und Videos), Abgleich **Strong**; noch nicht belegt (siehe unten).
- Soziale Funktionen des Leitbilds (Strom, Folgen) nicht übernehmen: Daten bleiben auf dem iPhone.

## Erledigt
1. Videosuche (Werkzeug „Video lesen“, Eingabe `suche`): `docs/leitbild/videos/Haltungscheck/suche.md` (cznay1), 48 Treffer.
2. Video-Auftrag mit 6 Links: `docs/leitbild/videos/auftraege.md` (cznay1), Block „2026-12-14 | Trainings-Tagebuch“.
   Der Video-Chat wurde **nicht** benachrichtigt (send_message abgelehnt); bitte über die Steuerung anstoßen oder Datei lesen lassen.
3. Untertitel: YouTube sperrt GitHub-Rechner („Sign in to confirm you’re not a bot“, auch im Lauf 49181918635 eines anderen
   Chats) → Weg „kostenlose Abschrift“ geht derzeit nicht.
4. Recherche Branchenführer (Hevy, Strong, Fitbod, JEFIT, LADDER): falls fertig, Ergebnis in `Apps/Haltungscheck/leitbild-recherche.md`.

## Offen (Reihenfolge)
1. `Apps/Haltungscheck/LEITBILD.md` schreiben (Vorlage: `Apps/Fangbuch/LEITBILD.md` auf `claude/fangbuch-leitbild`):
   Branchenführer mit Zahlen und Quellen, Menüleiste, Startseite, Kernablauf „Training starten → Übung → Satz → Pause →
   Beenden → Zusammenfassung“ mit Tipps, Routinen, Übungsseite, Verlauf, Statistik, Profil, Bezahlseite.
2. Soll (Abschnitt 3 im LEITBILD + `SOLL.md` nachziehen): Funktionen und Menü des Leitbilds, eigenes Aussehen und Name;
   Haltungscheck-Prüfung als Baustein (z. B. auf der Übungsseite „Technik prüfen“).
3. Entwurfsseite Platz 1–4 je Bildschirm (Start, Training eintragen, Menüleiste, Verlauf, Fortschritt, Profil, Gesamtbild),
   Satz A + unabhängiger Satz B; selbst als Artifact veröffentlichen, sonst Dateien unter `Apps/Haltungscheck/entwuerfe/`.
4. Meldung in `koordination/meldungen/an-steuerung.md` (cznay1); nicht per send_message.
