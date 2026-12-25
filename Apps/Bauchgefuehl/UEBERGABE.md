# Übergabe Schwangerschaft (Trinota, Ordner Bauchgefuehl) · Stand 16.12.2026 12:55 Wien (Konto 1, wieder Besitzer)

## Stand 25.12. · Fassung 4 „Bauchlinie“ (Meisterentwurf)
- Überblick in `APP.md` (oberster Kasten). Neu: `BellyLine`, `DemoCheck`, `Views/FoodView`, `Views/WelcomePage`, `Views/TrinotaPaywall`. Entfallen: `FruitDrawing`, `FruitPaths`.
- Neue Startargumente: `-startTab food`, `-shotPage week|urgent`, `-shotSheet notice`; `-shotProfileEnd` gibt es nicht mehr.

## Stand 22.12. · Fassung 3 (Funktionsprüfung P1 bis P8, Design D1 bis D5)
- Überblick in `APP.md` (oberster Kasten) und `VERLAUF.md`. Neue Dateien: `Warning`, `Tools`, `OwnReminders`, `LexiconWords`, `FruitDrawing`, `FruitPaths`,
  `Views/ClosingView`, `Views/UrgentView`, `Views/DueDateView`.
- Startargumente für Fotos: `-shotWeek 37`, `-shotTool contractions`, `-shotSheet urgent|end|due`, `-shotDueWay lastPeriod`, `-shotProfileEnd YES`,
  `-shotDeleteAsk YES`, `-bauch.phase born|loss`.
- Offen (Inhaber): Name, Anschrift und E-Mail auf der Datenschutz- und Hilfeseite. Proxy neu veröffentlichen (Antwortsprache, kurze Fragen).

## Stand 16.12. · Konto 1 wieder Besitzer (auftraege.md 16.12. 11:00)
- Design nach DESIGN_STANDARD.md ist gebaut („Trinota leicht“, Malve #B43E7C) und auf TestFlight. Offen: Astra-Blindtest `frage-design-trinota-v2-1`
  (eingereicht, scheitert an insufficient_quota → gemeldet). Sobald Astra Guthaben hat: Ergebnis aus docs/qualitaet/gegenlesen/ abholen, Einwände einbauen.
- Danach: Bildschirmfotos je Sprache über `screenshots.txt` mit `-app.language <code>` (scripts/ nicht ändern; Kern-Bildschirme bleiben de), neue Testversion.

## Stand 15.12. ca. 04:15 Wien · DESIGN NEU nach Projektstandard 23:25 (koordination/DESIGN_STANDARD.md, Vorrang)
- „Trinota leicht“: Weiß/#F6F7F9, feine Karten, SF Pro (Zahlen Rounded leicht), Akzent Malve #B43E7C; Mutterpass (Stempel/Papier) abgelöst.
  Zentral in `Sources/Style.swift` (Namen Pass.* blieben). Eigene Schriften entfernt. Logo umgefärbt. Entwurf `entwuerfe/trinota-v2.html`, Bilder `bilder-v2/`.
- Claude-Blindtest umgesetzt (77/100 → Symbole statt Nummern, Drittel-Linie, kein Lineal). Astra `frage-design-trinota-v2-1` offen → Einwände einbauen,
  bis (a) ja / (b) menschlich. TestFlight „Trinota leicht“ schon hochgeladen (Lauf 49449393678); nach Astra-Einwänden erneut. Entwurfs-Frage `fragen/schwangerschaft-entwuerfe-v2.json` geschrieben.

## Stand 15.12. ca. 02:30 Wien
- NAME jetzt **Trinota** (Einigung Claude + Astra Runde 2), Symbol Trimesterheft mit T-Stempel eingebaut; Design-Einigung Runde 2 (Mutterpass + Sicherheits-Aufbau).
- Erledigt: Prüflauf grün, TestFlight „Trinota“ mit Fahrplan hochgeladen (Lauf 49440131860). Nächste Schritte: Rest aus abstimmung.md Runde 2 (kleine Schrift prüfen, Käufe
  wiederherstellen sichtbar), Wochen-Aufgaben (Katalog, mittel), weitere Videos (Video-Chat).

## Stand 14.12. ca. 21:45 Wien
- CI grün auf 4a432cf3 (Bau + Tests Bauchgefuehl). Astra wieder aktiv: Runde 1 = EINIGUNG auf Mutterpass (alle 6 Bildschirme, „Agentur“).
- Astra-Entwürfe „Nachtmaß“ gerendert (`entwuerfe/astra/`); gemeinsame Wahl Runde 2: Unter-Agent punktet Astra höher, aber „nah am KI-Standard“ → Mutterpass bleibt;
  Astra Runde 2 (`frage-design-schwangerschaft-2`) eingereicht → Ergebnis abholen, in abstimmung.md eintragen, ggf. Runde 3.
- Astra Name+Logo Runde 1 eingereicht (`frage-name-schwangerschaft-1`). Vorsorge-Fahrplan gebaut (CarePlanView). TestFlight-Lauf 49390601843 grün: Mamora (ohne Fahrplan) ist auf TestFlight; nach grünem Prüflauf des Fahrplans erneut hochladen.
- Offen aus Aufträgen 19:50/23:40: Videos bis 45+15+15 (docs/leitbild/videos/Bauchgefuehl/), Bildschirm-Katalog lesen, Nachbesserung; Name/Logo-Runde mit Astra;
  Symbol-„M“ in Epilogue neu erzeugen; TestFlight nach grünem Lauf.

## Marke (14.12. ca. 17:30 UTC): Name jetzt **Mamora** (Annahme nach 19:40/19:50, `marke/README.md`), Symbol Stempel-„M“ eingebaut. Astra gesperrt: OpenAI-Guthaben leer (gemeldet von Instrument lernen); Astra-Runden für Design, Name und Logo nachholen, sobald es wieder Guthaben gibt.

## NEU 14.12. abends · Konto 2 hat übernommen (Startauftrag koordination/start-konto2/schwangerschaft.md)
- Design nach SOLL.md (cznay1) 16:30–18:15: neuer Platz 1 **„Mutterpass“** (Tinte-Blau #17324F, Stempelrot #D9533A, Epilogue / Atkinson Hyperlegible,
  Formularlinien, Stempel, Gravidogramm-Streifen, Maßband). Entwürfe `entwuerfe/platz1-neu.html`, 5 Grundstile `entwuerfe/stile-neu.json`, Bilder `entwuerfe/bilder-neu/`,
  Bewertung `entwuerfe/bewertung.md`, Abstimmung `entwuerfe/abstimmung.md`. Blinde Gegenprobe (Claude-Unter-Agent): „Agentur“, klar andere App; alter Rosé-Platz-1 = „KI-Standard“.
- Astra Runde 1: Auftrag `docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-auftrag.md` + Bilder auf cznay1 vorbereitet; Zeile in anfrage.txt erst nach Ende
  des laufenden Wandklar-Laufs eintragen (sonst läuft Wandklar doppelt). Commit OHNE [skip ci], sonst startet der Lauf nicht.
- Bau: `Sources/Style.swift` (Pass: Farben, Schriften, Stempel, Feld, Gravidogramm, Maßband, Zeile), Schriften in `Resources/Fonts` (UIAppFonts in project.yml),
  HomeView neu (Kopf, Streifen, Maßband, Termin-Stempel, nummerierte Schnellwege), Theme in Recipe.swift auf Mutterpass. 7 neue Textschlüssel in 8 Sprachen.
- Gebaut im Mutterpass-Stil (noch ohne CI-Ergebnis, Lauf auf 5091f840): Heute, Wehen-Timer (Notfall-Band, Feldleiste, Tabelle, Knopf unten), Woche (Registerleiste,
  Schlagzeile „So groß wie …“, Text-Reiter, Messzeile), Werkzeuge (Register in 3 Gruppen), Ich (Hintergrund/Tönung; Liste bleibt Apple-Standard aus dem Kern),
  Essens-Ergebnis (Stempel-Urteil, Warnsatz „Schätzung aus dem Foto …“, eckige Marken). Titelschrift Epilogue (Bricolage war im Register mit Blau+Rot belegt).
- Als Nächstes: CI prüfen und Fehler beheben; Astra-Entwürfe (frage-design-schwangerschaft-entwurf-1) rendern nach entwuerfe/astra/ und gemeinsam bewerten (SOLL 18:35); Astra-Urteil (frage-design-schwangerschaft-1) abholen → abstimmung.md, ggf. Runde 2; übrige Bildschirme (Tritte, Werte,
  Termine, Listen, Verlauf, Lexikon) im Stil nachziehen; Bildschirmfotos; TestFlight 1.0.1.


Chat „1 App-Programmierung › Schwangerschaft“ (Konto 1). Zweig `claude/schwangerschaft-leitbild` (von `claude/project-thread-hebc7k`), Commits `[skip ci]`.
Projekt-id „schwangerschaft“. Entscheidungen: `koordination/entscheidungen/schwangerschaft.md` (cznay1). Projektseite nur über
`koordination/projektseite/projekte/schwangerschaft.json` (cznay1) – nie ArtifactData, nie send_message.

## Stand
- **Leitbild** (`LEITBILD.md`): Nara geprüft → führt nur beim Baby-Tracking. Hauptleitbild **Pregnancy+ / Schwangerschaft+**, dazu Nara;
  Abgleich What to Expect, BabyCenter. App Store/Hilfeseiten gesperrt → Teile „vermutet“. 11 Videos beim Video-Chat bestellt (Ablage `docs/leitbild/videos/Bauchgefuehl/`).
- **Soll** (`SOLL.md`, oberer Teil): Menü Heute · Woche · [Essen prüfen] · Werkzeuge · Ich; Essens-Prüfung bleibt; alles auf dem iPhone; Preis wie APP.md.
- **Entwürfe**: https://claude.ai/artifact/AmDNGsvJdWDQBwopJXKRbx (Quelle `entwuerfe/auswahl.html`, Text `entwuerfe/README.md`). Platz 1 überall Satz A
  (Rosé/Apricot); Satz B (Terrakotta) gleicht dem Nachtbuch. Frage `schwangerschaft-entwurf` auf der Projektseite (Empfehlung Platz 1).
- **Bau (Fassung 2, noch nicht von der CI übersetzt):**
  - `Sources/L10n.swift` Sprachwahl (Wie das iPhone + 8), `Weeks.swift` (Wochen 4–42, Größen, Meilensteine), `Tracking.swift` (SwiftData: KickSession,
    Contraction, HealthValue, SymptomLog, Appointment, ListItem, BumpPhoto; ContractionMath 5-1-1), `Report.swift` (PDF).
  - `Views/`: HomeView (Start-A1), WeekView (Woche-A1), ToolsView (Werkzeuge), TimerTools (Tritte, Wehen), EntryTools (Werte, Beschwerden, Termine mit
    Erinnerung, Listen, Bauchfotos), RootView (neues Menü), ProfileScreen (Sprache, Schwangerschaft beenden). Lexikon/Verlauf jetzt unter Werkzeuge.
  - Plus: Bericht, Geburtsplan, Namen, Bauchfotos, unbegrenzte Prüfungen. Gratis: Woche, Tritte, Wehen, Werte, Termine, Kliniktasche, Liste, Koffein.
  - Texte: 801 Schlüssel in de, en, fr, es, it, pt, nl, pl; `check_strings.py` grün. Tests: `Tests/SchwangerschaftTests.swift`.
  - `screenshots.txt`: 5-woche, 6-werkzeuge statt Liste/Verlauf.

## Nächste Schritte
1. Erledigt: Code und Übersetzungen gegengelesen; Prüflauf 49295106530 grün (Bau + Tests).
2. Erledigt: Prüflauf grün; Testversion 1.0.0 auf TestFlight (Lauf 49304390930). Externer TestFlight-Link nur mit Ja des Inhabers.
3. Testversion TestFlight; Antwort auf die Entwurfs-Frage abholen (`koordination/projektseite/antworten/`).
4. Variante: Steuerung soll Einstieg planThenMain in VARIANTEN.md nachziehen (gemeldet).

## Stand 14.12. ca. 16:45 Wien
- Videos ausgewertet (LEITBILD.md Abschnitt 6). Entwurfsseite neu nach SOLL 15:40: `entwuerfe/auswahl.html` (5 Grundstile `stile.json`, Varianten `varianten.json`),
  Frage `schwangerschaft-entwuerfe` (alte `schwangerschaft-entwurf` erledigt). Gebaut ist die Empfehlung (Rosé & Apricot, Varianten A1).
- App-Store-Texte `store/<sprache>.md` in 8 Sprachen; Datenschutzseite ergänzt.
- Nächste offene Aufgaben: Antwort zur Entwurfs-Frage und Rückmeldung zur Testversion einarbeiten (wählt der Inhaber einen anderen Stil: Theme in
  `Recipe.swift` + Farbwerte aus `entwuerfe/stile.json`); Bildschirmfotos je Sprache erst nach der Rückmeldung (ein Foto-Lauf); Ideen aus den Videos
  (Wochen-To-dos, Geburtsplan nach Kategorien, Namen nach Mädchen/Jungen).
- Wecker: die Steuerung weckt stündlich (kein send_later!).

## Offen / Gedanken
- Menü des Leitbilds am Gerät bzw. per Video bestätigen. Fachliches Gegenlesen der Wochentexte durch eine Hebamme (Kosten → Inhaber).
- Kern-Bildschirme (Abo, Einstellungen) bleiben bis zur Kern-Übersetzung in de/en.
