# Übergabe Pulsbuch (Bau-Chat „1 App-Programmierung › Blutdruck-Tagebuch (Konto 2, Teil 2)“) · Stand 14.12.2026 ~16:45 Wien

Auftrag (Steuerung Konto 2, 14.12.2026, gilt als Anweisung des Inhabers): Blutdruck- und Werte-Tagebuch (Rang 2 der
Rangliste ohne Kapital) nach `docs/LEITBILD_VERFAHREN.md` führen. Übernommen von Konto 1 (Nachtrag „Konto 2 übernimmt die
Hauptarbeit“, `koordination/SOLL.md` 14.12. 01:50). Konto 1 hatte „ÜBERGEBEN“ nicht gemeldet; Konto 1 schreibt hier nicht mehr.
Grenze (fest): nur Tagebuch und Verlauf, keine Diagnose, keine Kamera-Messung, keine Therapie-Empfehlung (kein Medizinprodukt).
Daten bleiben auf dem Gerät.

Arbeitszweig `claude/blutdruck-leitbild` (von `claude/project-thread-hebc7k`, zuletzt eingemischt 14.12.). Commits nur
`[skip ci]`; kein Prüflauf/CI ohne Ja des Inhabers (Regel 10.12.); nichts unter `scripts/` ändern; kein Wochenabo.
Regeln nur lesen: `git show origin/claude/project-thread-cznay1:<Pfad>`.

## Stand
- 14.12. (Konto 1): `LEITBILD.md` fertig. Leitbild SmartBP, DE-Abgleich „Blutdruck App“ (Folkerts). Video-Auftrag (5 Links) in
  `docs/leitbild/videos/auftraege.md` (cznay1); Auswertung liegt noch nicht vor (`docs/leitbild/videos/Blutdruck/` hat nur `suche.md`).
- 14.12. (Konto 2): übernommen, Regeln gelesen, `hebc7k` eingemischt, Meldung „ÜBERNOMMEN von Konto 1“ geschrieben.
- 14.12.: `SOLL.md` und `APP.md` (Variante mit Abstand 8, Preis 39,99 €/Jahr · 6,99 €/Monat, Datenblatt: nichts verlässt das Handy).
- 14.12.: Entwürfe fertig: `entwuerfe/` (Satz A `gen_a.py`, Satz B `quellen/b/` von einem zweiten Modell, Rangliste `rank.py` →
  `README.md`, `auswahl.html`). **Entwurfsseite (privates Artifact): https://claude.ai/artifact/NACe3TAUFGK8u1pUQYCSrN**
  Platz 1 je Bildschirm: Start-A1, Eintragen-A1, Leiste-A1, Verlauf-A1, Bericht-A1, Profil-A1, Gesamtbild-A1 (Petrol #2F6F68 +
  Aprikose #E58B4E). Übernommene Einzelideen aus B: Plus beschriftet „Eintragen“ (Leiste-B1), Morgen/Abend-Spalten als
  Ansicht im Verlauf (Verlauf-B2) für später. Wahl des Inhabers steht aus → bis dahin Platz 1.
- 14.12.: **Erste Fassung gebaut (Platz 1, nur offline geprüft, nie übersetzt – kein Mac, kein CI-Lauf ohne Ja):**
  - `Sources/Models.swift` (SwiftData `Reading`, Stichworte, Tageszeit), `Insights.swift` (Mittel, Filter, Morgen/Abend,
    Zielbereich, Plausibilität, CSV), `Report.swift` (PDF über Kern-`ReportPDF`), `ReminderPlan.swift` (lokale Erinnerungen),
    `Recipe.swift` (Variante, Farben, Abos, Fragebogen: Begrüßung · Messzeiten · Zielbereich), `PulsbuchApp.swift`.
  - Ansichten: `RootView` (Leiste Heute · Verlauf · [+ Eintragen] · Bericht · Ich, Demo-Daten für Bildschirmfotos),
    `TodayView`, `EntryView` (springt selbst weiter, Stichwort-Gruppen, „Bitte prüfen“), `HistoryView`, `ReportView`
    (Swift Charts, Zielband, PDF/CSV teilen; 90-Tage-Diagramm = Premium), `MeView` (eigene Ansicht statt `CoreSettingsView`,
    weil deren Datenschutz-Block von Fotos/KI spricht), `PlanView` (Fahrplan Punkte-Leiste), `Components` (Aprikosen-Knopf,
    Ziel-Kennzeichen, Hinweis bei sehr hohen Werten, „misst nicht“-Zeile).
  - Texte DE/EN (`check_strings.py`: „Übersetzungen OK“; Hinweise „unbenutzt“ nur für dynamisch gebildete Schlüssel
    `tag.*`, `period.*`, `daypart.*`). Tests `Tests/PulsbuchTests.swift` (12 Fälle). `project.yml`, Symbol (`icon_motif.py`),
    `PrivacyInfo.xcprivacy` (keine erhobenen Daten), `screenshots.txt`.
  - Pulsbuch steht nicht in `scripts/aktive_apps.txt` → die CI baut es nicht von selbst (gewollt, nichts unter `scripts/` ändern).

- 14.12. ~14:15 Wien (Konto 1, Nachfolger-Chat): **Prüflauf gestartet** (CI-Lauf 49290794979; auf diesem Zweig steht nur
  `Pulsbuch` in `scripts/aktive_apps.txt` – vor dem Einmischen in den Sammelzweig auf dessen Stand zurücksetzen).
  **Sprachauswahl** (SOLL-Nachtrag 04:40): `L10n.swift` mit `LanguageChoice` (Wie das iPhone + DE, EN, FR, ES, IT, PT, NL, PL,
  gespeichert unter `pb.language`), Wurzel mit `.id(language)` und `.environment(\.locale)`, Zeile „Sprache“ in `MeView`,
  Datum/Uhrzeit über `Date.shown(date:time:)` in der gewählten Sprache. **Texte in 8 Sprachen**, von einem zweiten Modell
  gegengelesen (5 Korrekturen: es 1, pt 1, nl 2, pl 1). check_strings: OK. Annahmen in `koordination/entscheidungen/blutdruck.md`.
- 14.12. ~15:30 Wien (Konto 1): Prüflauf 49290794979 **grün** (Stand vor der Sprachauswahl). Zweiter Lauf 49306666074 (von Hand
  gestartet, Stand 0cdbd1aa mit Sprachauswahl und 8 Sprachen) wartet auf einen Mac. **Neue Entwurfsseite** nach SOLL-Nachträgen
  14:50/15:00: `entwuerfe/auswahl.html`, veröffentlicht https://claude.ai/artifact/RbjmzETh5vV4jhbRGyWHDr (5 Grunddesigns zum
  Umfärben, je Bildschirm 5 Varianten inkl. „Wie beim Marktführer (SmartBP)“ und „Empfehlung“). Empfehlungen umgesetzt:
  Grunddesign **Pflaume & Honig** (Akzent #5B2A6E / dunkel #C9A3D9, Honig #F2A93B, Knopftext dunkel), Symbol neu
  (`icon_motif.py`, Verlauf #6E3585→#3E1A4D). Bildschirm-Varianten: Empfehlung = bisherige A1 je Bildschirm (kein Umbau nötig).

- 14.12. ~16:20 Wien (Konto 2): **Konto 2 übernimmt** (Startauftrag `koordination/start-konto2/blutdruck.md` auf cznay1,
  Hauptarbeit bis Mi 16.12. 9:00 Wien; stündlicher Wecker „Wecker › Blutdruck-Tagebuch (stündlich)“). Lauf 49306666074 ist
  **abgebrochen** (wartete auf Mac). Verboten: send_message, send_later, ArtifactData, Workflow – Rückmeldungen nur als Dateien.
- 14.12. ~16:20 Wien (Konto 1, Übergabe an Konto 2 nach Lastverteilung 18:05): CI-Lauf 49307426179 (Stand c6b35fea, 8 Sprachen +
  Pflaume & Honig) baut noch – Ergebnis prüfen. App-ID bei Apple angelegt; App-Eintrag in App Store Connect fehlt (Frage
  `koordination/projektseite/fragen/blutdruck-appstore-eintrag.json`). STORE.md in 8 Sprachen (Entwurf). SOLL.md um „Kein KI-Look“
  ergänzt (Umbau der Bildschirme steht aus, Astra-Abstimmung Nachtrag 17:45). Konto 1 ruht.

- 14.12. ~16:20 Wien: Nachfolger **„1 App-Programmierung › Blutdruck-Tagebuch (Teil 2)“** gestartet
  (session_017o49zAi2eb2ncJkEEmj4eR). Der Wecker trig_01Gb11jPumiwLsJoQtkTMVHj (stündlich :38) zeigt noch auf Teil 1
  (session_017o49zASTGWJtfXX42Syp3v); das Umhängen auf Teil 2 wurde von der Freigabe-Prüfung abgelehnt und wartet auf die
  Erlaubnis des Inhabers. Bis dahin arbeitet Teil 2 ohne Wecker; Teil 1 tut bei Weckrufen nichts mehr am Code.
- 14.12. ~16:45 Wien (Konto 2, Teil 2): CI-Lauf 49307426179 (8 Sprachen + Pflaume & Honig) **grün**. **Entwurfssatz C** nach SOLL
  15:40–18:15 fertig: `entwuerfe/gen_c.py` → `entwuerfe/c/entwuerfe.json` (5 eigene Grundstile, 6 Bildschirme × 5 Varianten inkl.
  SmartBP-Nachzeichnung), Bilder `c/bilder` (Endung -E = Platz 1), Blätter für Prüfer `c/blatt`, Astra-Blätter `c/astra`.
  Bewertung A–F mit blindem zweitem Bewerter: `entwuerfe/bewertung.md` (`bewertung_c.py`), Abstand + Gegenproben bestanden.
  Grundstil-Empfehlung **Quecksilbersäule** (Pflaume + Honig auf Hellgrau, Sofia Sans Extra Condensed / Schibsted Grotesk /
  Azeret Mono). Stilregister (cznay1) eingetragen. **Astra Runde 1** eingereicht (`frage-design-pulsbuch-1`), siehe `entwuerfe/abstimmung.md`.
- 14.12. ~17:55 Wien (Teil 2, Wecker trig_01TG63BAQy1x7b3AQ7Jhsxwm weckt jetzt diesen Chat): Astra Runde 1 ausgewertet
  (`entwuerfe/abstimmung.md`): einig bei 4 von 6 Bildschirmen; übernommen: Start Säule, Bericht Spannen-Diagramm, Grundstil
  **Praxisblatt** (+ Azeret-Mono-Ziffern). Fehler behoben, verbesserte Fassung `gen_c2.py` → `c2/`; **Runde 2** an Astra eingereicht.

- 14.12. ~20:20 Wien (Konto 1, ein Schritt): CI-Lauf 49307426179 (c6b35fea: Sprachauswahl, 8 Sprachen, Pflaume & Honig) **grün** – Bau und Tests bestanden. Bereit für TestFlight, sobald der App-Eintrag in App Store Connect existiert.
- 14.12. ~21:45 Wien (Teil 2): Astra war ohne Guthaben (Runde 2 noch in der Warteschlange, Zeile `frage-design-pulsbuch-2` offen).
  Umbau begonnen: `Sources/Views/Style.swift` (Stil-Werte Praxisblatt, Schriften Public Sans / Courier Prime / Azeret Mono in
  `Resources/Fonts`, `UIAppFonts` in project.yml, OFL-Lizenzen beigelegt), eigene Menüleiste mit 4 Wortreitern in `RootView`
  (statt Kern-`TabShell`, die immer einen Plus-Knopf hat), neue Startseite `TodayView` (Messsäule, Oben/Unten/Puls, Morgens/Abends,
  ein Knopf „Wert eintragen“), 9 neue Texte in 8 Sprachen. CI-Lauf 49387738971 von Hand gestartet (Ergebnis prüfen!).
  Noch im alten Aussehen: Eintragen, Verlauf, Bericht, Ich, Fragebogen/Bezahlseite (Kern-Theme Pflaume).
- 14.12. ~22:45 Wien (Teil 2): CI 49387738971 **grün** (Startseite + Menüleiste neu). Eintragen (Praxis-Felder, Etiketten,
  Senf-Knopf) und Verlauf (Tage mit allen Messungen untereinander, „Durchschnitt · N Messungen“, keine Warn-Markierung, Knopf
  „Wert eintragen“) umgebaut; CI 49399496634 gestartet. Offen im Umbau: Bericht (Spannen-Diagramm mit zwei Ziellinien), Ich
  („Ihre Messvorgaben“), Fragebogen/Bezahlseite-Farben. Besitzer laut Wecker-Ordnung 22:40: dieser Chat (in blutdruck.json).
- 14.12. ~23:55 Wien (Teil 2): CI 49399496634 grün (Eintragen + Verlauf). **Astra Runde 2 ausgewertet: Design-Abstimmung
  abgeschlossen** (`entwuerfe/abstimmung.md`); Astras 6 Schlussänderungen umgesetzt (3 Reiter + „Einstellungen“ oben rechts →
  `MeView` als Blatt, Einheiten, Verlauf-Details, Bericht neu mit Spannen-Balken, 2 Ziellinien, Anzahl, PDF-Vorschau über PDFKit,
  „Von Ihnen selbst eingetragen“), 9 neue Texte × 8 Sprachen. CI 49411139945 gestartet.
  Offen: Entwurfs-Frage `fragen/blutdruck-entwuerfe.json` („erledigt – vorab freigegeben“, mit Bildern) schreiben; Fragebogen,
  Bezahlseite und `MeView`-Form noch im Kern-Theme (Pflaume) → `AppRecipe.theme` auf Praxis-Farben umstellen; Symbol/Icon an
  Praxisblatt anpassen; danach Name + Logo mit Astra (SOLL 19:40/19:50), Recherche-Mindestumfang (19:30/23:40), TestFlight.
- 15.12. ~02:45 Wien (Teil 2): CI 49411139945 grün (Astra-Runde-2-Stand). **Neuer Projektstandard Design 23:25**
  (`koordination/DESIGN_STANDARD.md`, Vorrang): Praxisblatt abgelöst. `Style.swift` umgestellt (Grund #F6F7F9, Karten weiß r20,
  SF Pro/Rounded, Pillen-Knopf schwarz, Akzent Himbeere sparsam – vorläufig), Schriftdateien entfernt. Entwürfe `entwuerfe/c3/`,
  Blindtest + Astra Runde 3 (`frage-design-pulsbuch-3`) laufen → `entwuerfe/abstimmung.md`. CI 49440493822 gestartet.
  Danach: Akzent endgültig, Stilregister-Zeile (Pulsbuch · Standard 23:25) eintragen, Frage `fragen/blutdruck-entwuerfe-v2.json`.
- 15.12. ~03:55 Wien (Teil 2): CI 49440493822 grün. **Astra Runde 3: Himbeere, einig** → Farbregel (Himbeere nur Bedienung,
  Messdaten neutral `Praxis.data`), Ziel-Zeile, größere Nebentexte, Einstellungen-Seite umgesetzt; CI 49448521244. Stilregister-Zeile
  eingetragen. Offen: Entwurfs-Frage `fragen/blutdruck-entwuerfe-v2.json` (vorab freigegeben, Bilder aus `c3/himbeere`); Fragebogen/
  Bezahlseite (Kern-Theme `AppRecipe.theme` noch Pflaume → auf Himbeere/kühles Grau umstellen); Symbol; Name + Logo mit Astra;
  Bildschirmfotos aus der App (Workflow screenshots.yml) statt HTML; TestFlight.
- 15.12. ~04:50 Wien (Teil 2): CI 49448521244 grün (Astra-Runde-3-Stand). Kern-Theme in `Recipe.swift` auf Himbeere/Standard
  (Fragebogen, Bezahlseite, Abzeichen: Kapsel-Knöpfe einfarbig, Karten mit Linie, Systemschrift), Aprikosen-Knopf → Himbeer-Pille,
  Hinweise neutral; CI 49456697189. App-Symbol noch Pflaume (`icon_motif.py`) → kommt mit Name + Logo (Astra, SOLL 19:40/19:50).
- 15.12. ~07:55 Wien (Teil 2): CI 49456697189 grün (Fragebogen/Bezahlseite Himbeere). **Name + Logo gestartet** (SOLL 19:40/19:50):
  Astra Runde 1 unabhängig (`frage-name-pulsbuch-1`, Auftrag `eingabe/name-pulsbuch-auftrag.md`); Claude-Vorschläge `marke/namen-claude.md`
  (Platz 1 Tenly, 2 Pulsnote, 3 Rivalog) und 3 Symbole `marke/symbole/claude-*.svg` (+ PNG, `vorschau-claude.png`). App-Store-/Domain-/
  Markenprüfung aus der Umgebung gesperrt → Hürde in HUERDEN.md. Nächster Schritt: Astra-Antwort holen, alle Namen + Symbole blind gemeinsam
  bewerten (Claude-Unter-Agent + Astra Runde 2), dann Name/Markenidee/Symbol übernehmen, `SOLL.md` Abschnitt „Marke und Gestaltung“, App-Name
  (`CFBundleDisplayName`, Texte, STORE.md) und App-Symbol (`icon_motif.py`/AppIcon) umstellen.

- 16.12. ~12:45 Wien (Konto 1, wieder **Besitzer**, Auftrag 16.12. 11:00): Besitz in `blutdruck.json` gesetzt; Entwurfs-Frage
  `fragen/blutdruck-entwuerfe-v2.json` (vorab freigegeben, Bilder `c3/himbeere`) angelegt. **Astra gesperrt**: alle Gegenlese-Läufe
  15.12./16.12. scheitern an `insufficient_quota` (HTTP 429) – `frage-name-pulsbuch-1` steht weiter in `anfrage.txt`; Steuerung gemeldet.
  Annahme: Arbeitsname „Pulsbuch“ bleibt, bis Astra wieder läuft; Claude-Blindbewertung der Namen/Symbole → `marke/blind-claude-1.md`.
  „Apple einrichten“ erneut: App-Eintrag in App Store Connect fehlt weiter (Frage `blutdruck-appstore-eintrag` offen).
  Bildschirmfotos aus der App gestartet (screenshots.yml, Lauf 49784194206, 1 Mac).

- 16.12. ~14:15 Wien (Konto 1): Bildschirmfotos aus der App in `docs/screenshots/Pulsbuch-*.jpg` (Lauf 49784194206). Daraus behoben:
  Ziellinien-Beschriftung lag über den Balken → jetzt unter dem Diagramm; Begrüßungstitel DE/NL ohne Silbentrennung. CI 49788247939 **grün**.
- 23.12. (Konto 1): Antworten des Inhabers vom 20.12. (über Chat „Leitstand“) eingetragen: Platz 1 überall, Preis ok, kein Foto-Ablesen,
  eigener Zielbereich ab Werk, Astra-Guthaben aufgeladen, App-Eintrag „Später“ (nicht erneut fragen). Astra läuft wieder.
  **Name + Symbol abgestimmt:** TensiNote (Summe 39) vor Pulsario (36); Anzeigename, Texte in 8 Sprachen, STORE.md und Symbol
  umgestellt (zwei Messpunkte auf Zeitlinie, Dunkelgrau). Interne Namen bleiben Pulsbuch. Markenprüfung = Hürde vor Veröffentlichung.
  CI 51368049361 (Stand 09825ee0, Umbenennung) zweimal ohne Mac abgebrochen (Job wartete ~40 Min, kein Runner; viele Läufe anderer
  Zweige in der Warteschlange, evtl. Actions-Rahmen erschöpft). Änderung betrifft nur Texte/Name/Symbol; beim nächsten Wecken einmal neu starten.

- 28.12. (Zugang 1, Bau nach der Nachprüfung vom 27.12.): N1 bis N3 und K1 bis K11 umgesetzt, neue Tests in `Tests/SicherheitTests.swift`.
  Neu: `EmergencyCall`, `VeryHighNotes`, `ReadingStore`. Bericht: `koordination/pruefung-apps/ergebnis/Pulsbuch-1.md` (cznay1).
- 28.12. (Nachbesserung): N4 (Schwangerschaft 135/85 zu Hause) und R1 bis R6 umgesetzt, Tests in derselben Datei.
- 28.12. (zweite Nachbesserung): N5 (bestätigtes Ziel höchstens 145/85) und R7 (Satz bei sehr hoher Einzelmessung) umgesetzt.
- 28.12. (Zweig `claude/funktion-pulsbuch`, noch nicht übersetzt): Medikamentenliste je Person (Einstellungen → Medikamente), oben im PDF,
  nicht in der CSV; Datenschutz-Texte und „Alle Daten löschen“ nennen sie. Beispielliste für Bilder: `-shotMeds YES`.

## Nächster Schritt (Stand 23.12.)
0. Jede Runde: fetch, `koordination/auftraege.md` (cznay1, neueste oben) lesen, Antworten in `koordination/projektseite/antworten/`
   abholen, dann UEBERGABE.md, VERLAUF.md und `koordination/projektseite/projekte/blutdruck.json` (cznay1) nachziehen und pushen.
1. **TestFlight** (Inhaber: „Später“, nicht erneut fragen), sobald der App-Eintrag in App Store Connect besteht (Frage `blutdruck-appstore-eintrag`; prüfen mit Lauf
   „Apple einrichten“ auf diesem Zweig, Zeile „fehlt Pulsbuch“ muss verschwinden). Dann `testflight.yml` mit `app=Pulsbuch`.
2. Name + Symbol: erledigt (TensiNote). Offen: Markenprüfung (Hürde) und neue Bildschirmfotos mit neuem Namen.
3. Store-Bildschirmfotos je Sprache (screenshots.yml kann nur die Gerätesprache; prüfen, ob `-AppleLanguages` in `screenshots.txt`
   reicht), Datenschutzangaben in App Store Connect (Datenblatt: nichts wird erhoben).
4. Runde 2 der Funktionen: Apple Health (HealthKit an der App-ID), mehrere Personen (Abo), Zeitraum-Vergleich.
5. Vor dem Einmischen in den Sammelzweig: `scripts/aktive_apps.txt` auf dessen Stand zurücksetzen (hier steht nur Pulsbuch).

## Offene Fragen an den Inhaber (bis zur Antwort gilt die Empfehlung)
- Leitlinien-Farben (ESH 2023) ja/nein – Empfehlung: ab Werk nur eigener Zielbereich, Farben nach Leitlinie auf Wunsch.
- Foto des Messgeräts ablesen (Foto verlässt das Handy zur Auswertung) – Empfehlung: zunächst nicht bauen; Daten bleiben auf dem Gerät.
