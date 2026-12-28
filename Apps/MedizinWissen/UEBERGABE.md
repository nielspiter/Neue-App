# Übergabe Medizin-Wissen / „TintaTempo“ (für Nachfolger-Chat)

Stand 18.12.2026 ~11:00 Wien · **Konto 1 ist `besitzer`.** Kein Wecker (verboten), keine send_message/send_later/ArtifactData/Workflow/create_trigger/add_repo.
Zweig: claude/medizinwissen-leitbild (hebc7k am 18.12. eingemischt). Projektseite: koordination/projektseite/projekte/medizinwissen.json (cznay1).

## Stand 28.12. (Funktion F1–F4, Zweig `claude/funktion-medizinwissen`, noch nicht übersetzt)
- FM1 PDF aus „Dateien“: Zeile in der Kamera (`alternateEntry`) → Dateiauswahl → bis zu 4 Seiten (`PdfPagesView`, `PdfPages`) → als `presetImages` in denselben
  `ScanFlowView` (Zustimmung, Schwärzen, Auswertung, Gratis-Zähler unverändert). Bild: `-shotPdf YES`.

## Stand 18.12. (Konto 1)
- Erledigt: eigene Aufbau-Variante (Recipe.swift), Blindtest Runde 3 eingebaut (`InkButtonStyle`/`.ink` in Palette.swift, Gezielt üben als Textlink),
  screenshots.txt (+ `-shotLearn YES` in StartView), docs/medizinwissen/privacy.html + support.html, marke/APPSTORE_TEXTE.md (8 Sprachen + Datenblatt),
  BEGRUENDUNG.md, VORSTELLUNG.md; Entscheidungsweg, FUER_NIELS_AM_ENDE.md, Projektseite auf cznay1.
- Apple: App-ID und App-Eintrag vorhanden. Prüflauf CI 50254702455 GRÜN. **Testversion hochgeladen** (TestFlight-Lauf 50271662920, „Upload succeeded“).
- Bildschirmfotos-Lauf 50271659118 gestartet → Bilder in docs/screenshots/MedizinWissen-*.jpg (BEGRUENDUNG.md verweist darauf).
- Offen nur noch für Niels: Preise, Markenprüfung, Anbieterangaben, Medizinprodukt-Abgrenzung (FUER_NIELS_AM_ENDE.md). Apple-Warnung: ab April 2027 Bau mit iOS-27-SDK nötig.

## Kurzstand früher (15.12.)
- **Teil 5 (15.12. ~04:10 Wien):** Astra-Elemente Runde 1 EINGEBAUT (Commit 25b3bc7f): ResultView Umschalter Karten/Fallfragen + Fundklammer + Bearbeiten/Verwerfen,
  Start „Gezielt üben“, Ich „Fehlerspur“ (StudyCard.lastAnswer neu, Repetition.errorTrail/focusSubject, Test testErrorTrailAndFocus), 173 Texte.
  Prüflauf **49451440276** GRÜN (Bau + Tests). App-Store-Texte Entwurf 1 DE/EN: marke/APPSTORE_TEXTE.md. HTML-Nachbau entwuerfe/v2/v22.html + v22.png (render22.js).
  Astra-Auftrag Runde 2 liegt fertig in entwuerfe/v2/design-medizinwissen-leicht-2-auftrag.md – NOCH NICHT auf cznay1 (Push auf fremde Zweige braucht in dieser
  Sitzung die ausdrückliche Erlaubnis des Inhabers; ist sie da: Datei nach docs/qualitaet/gegenlesen/eingabe/ kopieren, Zeile
  `frage-design-medizinwissen-leicht-2: docs/qualitaet/gegenlesen/eingabe/design-medizinwissen-leicht-2-auftrag.md` in anfrage.txt, kein paralleler Lauf).
  App-Store-Eintrag: noch keine Antwort in koordination/projektseite/antworten/ → TestFlight noch nicht neu gestartet.
- **Teil 4 (15.12. ~04:45 Wien): DESIGN JETZT „Leicht · Klee“ v2.1** (#12A150; Himmelblau war seit 14.12. für Murento reserviert → Doppelung). Blindtest §4 mit 2 Claude-Prüfern
  in 2 Runden bestanden (entwuerfe/v2/BLINDTEST.md, v21.html/png, bilder/). Eingebaut: Palette (accentText neu), AccentColor, App-Symbol marke/logo/tintatempo-klee.svg,
  StartView (LearnPulse ersetzt StackEdge/ExamRuler), LearnView (LetterDot, Befund-Feld, Quelle mit Markierung), ResultView (Prüfen-Zeichen), keine Versal-Etiketten.
  Neue Texte start.pulse*, start.exam.in (161 Schlüssel). Prüflauf **49443708771** (Commit e8082443) GRÜN (Bau + Tests). Stilregister, Entscheidungen, Frage fragen/medizinwissen-entwuerfe-v2.json, Projekt-json auf cznay1 aktualisiert.
- Name **TintaTempo** (Claude + Astra Runde 1; Recallo belegt durch „Recallio“). App-Symbol Astra B, jetzt Himmelblau auf Weiß (marke/logo/tintatempo-himmelblau.svg).
- App vollständig gebaut: Lernen·Skripte·Ich + Foto, Ergebnis, Lernen (Fallfrage mit zweiter Chance, Durchstreichen), Skripte-Regal + Stapel (Fachbegriffe, Anki-Export),
  Ich (Prüfung, Tagesziel, Sprache), PlanView, 153 Texte × 8 Sprachen aus texte_gen.py (Texte NUR dort ändern, dann `python3 texte_gen.py Resources`), Tests (8).
- Prüflauf GRÜN: CI 49382158936 (Commit 3cfe3fe2). DANACH geändert (noch ungeprüft): Fachbegriffe, Name, Design „leicht“ → Prüflauf läuft/neu nötig (letzter Code-Push 15.12. ~02:50 ohne [skip ci]).
- Mac-Rechner sind knapp: Läufe brechen „cancelled“ ohne Schritte ab → `gh api -X POST repos/nielspiter/neue-app/actions/runs/<id>/rerun-failed-jobs`.
- TestFlight 49403485895 ohne Mac abgebrochen. Braucht App-Eintrag bei Apple: Frage fragen/medizinwissen-appstore-eintrag.json (Antwort in koordination/projektseite/antworten/).
  Start: `gh api -X POST repos/nielspiter/neue-app/actions/workflows/testflight.yml/dispatches -f ref=claude/medizinwissen-leitbild -f inputs[app]=MedizinWissen`.
- Proxy-Rezept medizinwissen.ts wird erst nach Einmischen in hebc7k veröffentlicht (Meldung an Steuerung gemacht); bis dahin Demo-Ergebnis.
- Design: DESIGN_STANDARD.md (cznay1, Vorrang!) umgesetzt als „Leicht · Himmelblau“ (Palette.swift, Recipe theme). Stilregister eingetragen. Astra-Auftrag
  frage-design-medizinwissen-leicht-1 (anfrage.txt) gestellt; Ergebnis → docs/qualitaet/gegenlesen/frage-design-medizinwissen-leicht-1.md.

## Erledigt
- Leitbild AMBOSS bestimmt (LEITBILD.md, Quellen mit Datum), Funktionsliste F1–F10.
- Soll Fassung 1 (SOLL.md): Nische „aus dem eigenen Skript werden Prüfungsfragen“, Grenzen (keine Diagnose, Quellen), Kein KI-Look, Abstand, Markenzeichen.
- Video-Auftrag gestellt (docs/leitbild/videos/auftraege.md auf cznay1).
- Entwürfe v1: entwuerfe/v1.json, quellen/, bilder/ (gen_v1.py, render_v1.js); Bewertung zweier Bewerter in entwuerfe/bewertung.md.
  Platz 1 vorläufig: Grundstil 4 „Antwortbogen“; Start 2, Ablauf 2, Lernen 2, Menü 3 (Lernen·Skripte·Ich), Analyse 2, Profil 2.
- Stilregister eingetragen; Astra-Entwurfsauftrag: docs/qualitaet/gegenlesen/eingabe/design-medizinwissen-entwurf-auftrag.md, Zeile in anfrage.txt (Lauf startet per Push).
- Entwurfs-Frage koordination/projektseite/fragen/medizinwissen-entwuerfe.json (nur zum Ansehen, vorab freigegeben).
- Proxy-Rezept proxy/src/recipes/medizinwissen.ts + test/medizinwissen.test.ts (5 grün, tsc sauber).

- Name: „Lernvisite“ fällt nach Nachtrag 19:50 durch (deutsch). 8 Vorschläge in marke/namen.md, vorläufig „Recallo“; Astra-Namensauftrag
  docs/qualitaet/gegenlesen/eingabe/name-medizinwissen-auftrag.md (Zeile frage-name-medizinwissen-1 in anfrage.txt). SOLL.md Abschnitt 9 „Marke und Gestaltung“.
- Läufe „Konzept-Gegenlesen“ nie parallel: nur per gh api dispatch starten, wenn keiner läuft und offene Zeilen da sind (Nachtrag 20:20, Guthaben ca. 215 $).

- Teil 2: 4 Claude-Logos für „Recallo“ (marke/logo/, A–D hell/dunkel, uebersicht.png, Probebilder start-*.png, IDEEN.md mit Rangliste C > A > B > D;
  gen_logos.py, render_logos.js). Astra-Symbole kommen mit frage-name-medizinwissen-1.
- Teil 2: Bau begonnen (Platz 1 vorab freigegeben): project.yml (Ziel MedizinWissen, Anzeigename Recallo, Bundle com.nielspiter.medizinwissen), Config/Base.xcconfig,
  Resources (Assets mit AccentColor Kreuz-Blau, PrivacyInfo von Briefklar, DemoStudy.json erfundenes Diabetes-Skript), Sources/L10n.swift (Sprachauswahl, von Schlaf),
  Models.swift (StudyAnalysis passend zu medizinwissen.ts, SwiftData Deck/StudyCard, makeDeck), Repetition.swift (Kästchen-System 0/1/3/7/14/30/60 Tage,
  Prüfungsdatum begrenzt Abstand), Recipe.swift (Theme Antwortbogen, Paywall, ScanFlowConfig mit Schwärzen von Patientenfeldern, Fragebogen level/exam/minutes),
  Palette.swift (Farben, bogenFeld, Kaestchen), Tests/MedizinWissenTests.swift (6 Tests). Noch NICHT kompiliert (kein Mac; CI erst, wenn Views + Texte da sind).
- Astra-Läufe: Stand 16:55 UTC lief/wartete „Konzept-Gegenlesen“ (Warteschlange ~60 Zeilen, 8 je Lauf); unsere Zeilen noch offen. Nicht parallel starten.

- Teil 3 (14.12. ~18:15 Wien): BAU ERSTE FASSUNG: Sources/MedizinWissenApp.swift (CoreRoot, Demo aus DemoStudy.json, Sprache, Subjects, PhotoStore),
  Views/RootView (Lernen·Skripte·Ich + Foto, ScanFlowView mit Ablehnung über refusalKey, ScreenshotSupport -seedDemo/-startTab), StartView (Zahl fällig, Minuten,
  StackEdge, ExamRuler), LearnView (+SourceSheet), ResultView, DecksView (+DeckDetailView), ProfileScreen, PlanView. Texte 147 Schlüssel × 8 Sprachen + InfoPlist.strings
  aus texte_gen.py (Texte dort ändern, dann `python3 texte_gen.py Resources`). check_strings grün. AppIcon = Logo C hell (1024, ohne Alpha).
  Tests: ModelContainer im Speicher (setUp). scripts/aktive_apps.txt um MedizinWissen ergänzt (wie Schlaf auf seinem Zweig, nicht einmischen).
  Prüflauf: CI-Lauf 49343632171 (Commit edd83bca). Wecker heißt trig_016PagcRJrdLKY1GK48oKped und zeigt auf Teil 3 (die id trig_011gJ6… gibt es nicht).
- Teil 3 (14.12. ~21:15 Wien): Prüflauf 1 bekam keinen Mac (90 Min Warteschlange, abgebrochen, kein Code-Fehler). Übersetzungen gegengelesen (Unter-Agent) und verbessert
  (PL Zahlformen, einheitliche Begriffe IT/NL/FR) – Korrekturen stehen als fix(...) in texte_gen.py. Video-Auswertung (45 Videos, docs/leitbild/videos/MedizinWissen/ auf cznay1)
  gelesen; übernommen: Fallfrage zweistufig (falsch → rot + Begründung, Lösung verdeckt, zweiter Versuch; Wertung sicher/unsicher/nochmal), Antworten durchstreichen,
  Export „Für Anki“ (Tab-Textdatei, AnkiExport in DecksView.swift). Neuer Prüflauf 49382158936 (Commit 3cfe3fe2). Astra: Lauf 49381566512 läuft, unsere Zeilen noch offen.

- Teil 3 (14.12. ~21:55 Wien): Prüflauf 49382158936 erneut ohne Mac abgebrochen → rerun-failed-jobs gestartet. Fachbegriffe (key_terms) werden im Stapel gespeichert
  (Deck.termNames/termShorts) und in der Stapel-Ansicht aufklappbar gezeigt. Entscheidungen in koordination/entscheidungen/medizinwissen.md nachgetragen.

- Teil 3 (14.12. ~23:00 Wien): Astra-Namensergebnis da. Recallo belegt (Recallio). Abstimmung Runde 1: beide Platz 1 TintaTempo + Symbol Astra B → eingebaut
  (project.yml, Recipe, Texte, AppIcon). marke/ABSTIMMUNG.md, marke/logo/astra/, vergleich-blind*.png. Astra-Entwurfsergebnis (frage-design-medizinwissen-entwurf-1) noch offen.
  Prüflauf 49382158936 (Rerun) wartet weiter auf Mac.

- Teil 3 (14.12. ~23:10 Wien): PRÜFLAUF GRÜN (49382158936, Commit 3cfe3fe2, Bau + Tests). TestFlight-Lauf 49403485895 gestartet (gh api …/workflows/testflight.yml/dispatches
  -f ref=claude/medizinwissen-leitbild -f inputs[app]=MedizinWissen). Braucht App-Eintrag bei Apple → Frage fragen/medizinwissen-appstore-eintrag.json, Hürde eingetragen.
  Proxy wird nur von hebc7k veröffentlicht → Rezept erst nach Einmischen live (Meldung an Steuerung); bis dahin Demo-Ergebnis.

## Nächste Schritte – Teil 5 (Stand 15.12. ~04:10 Wien = 03:10 UTC)
0. Astra-Ergebnis leicht-1 ist DA und abgestimmt (entwuerfe/v2/ABSTIMMUNG.md): Platz 1 bleibt v2.1 Klee. JETZT bauen: Astra-Elemente 1–3 aus ABSTIMMUNG.md
   (ResultView: Umschalter Karten/Fallfragen + Fundklammer-Ausschnitt je Karte aus sourceQuote; Start: „Gezielt üben“; Ich: Fehlerspur), dann Prüflauf (Push ohne [skip ci]),
   dann HTML-Nachbau v2.2 rendern und Astra-Runde 2 als neue Zeile frage-design-medizinwissen-leicht-2 in docs/qualitaet/gegenlesen/anfrage.txt (cznay1) eintragen.

## Nächste Schritte – Teil 4/5 (Stand 15.12. ~04:45)
1. (ERLEDIGT, grün) Prüflauf 49443708771.
2. Astra frage-design-medizinwissen-leicht-1 abholen (wurde noch für Himmelblau gestellt!): mit v2.1 Klee vergleichen, bis 3 Runden, Platz 1 einbauen. Läufe nie parallel.
3. Antwort fragen/medizinwissen-appstore-eintrag prüfen → TestFlight neu starten.
4. Später: Befund-Chips (Einzelwerte aus der Fallfrage, Proxy-Schema medizinwissen.ts erweitern), dann wie Punkt 5 unten.

## Nächste Schritte (alt) – Teil 4
1. Prüflauf für den letzten Code-Stand prüfen (gh api …/actions/runs?branch=claude/medizinwissen-leitbild), bei „cancelled ohne Schritte“ rerun, bei Fehlern beheben.
2. Blindtest Design (DESIGN_STANDARD §4): HTML-Nachbau Start + Lernen + Ergebnis im Stil „Leicht · Himmelblau“ rendern (Playwright), Unter-Agent ohne Vorwissen fragt
   (a) leicht/modern? (b) menschlich oder KI-Standard? (c) ähnelt anderer App? → entwuerfe/v2/, Entwurfs-Frage fragen/medizinwissen-entwuerfe-v2.json (vorab freigegeben).
3. Astra-Ergebnis frage-design-medizinwissen-leicht-1 abholen, gemeinsam bewerten (bis 3 Runden), Platz 1 einbauen (Palette.swift/Views).
4. Antwort zur Frage App-Eintrag prüfen → TestFlight neu starten.
5. Später: App-Store-Texte (Untertitel „Medizin lernen mit Lernkarten“), Datenblatt, Datenschutz-/Support-Seiten, Markenprüfung TintaTempo (Hürde), Abo-Produkte.

## Ältere Schritte (Teil 1–3, größtenteils erledigt)
A. (ERLEDIGT, grün) Prüflauf 49382158936 ansehen. A2. TestFlight 49403485895 prüfen; scheitert es am fehlenden App-Eintrag, Antwort in koordination/projektseite/antworten/ abwarten und neu starten. Nach Namenswechsel (TintaTempo) beim nächsten Code-Push einen Prüflauf ohne [skip ci]. (bei „cancelled“ ohne Schritte = kein Mac frei: rerun-failed-jobs) (gh api repos/nielspiter/neue-app/actions/runs?branch=claude/medizinwissen-leitbild); Fehler beheben, bis grün; dann TestFlight (testflight.yml, wie andere Apps).

B. (ERLEDIGT bis auf Prüflauf, siehe oben) BAU fortsetzen (parallel zu Astra): MedizinWissenApp.swift (Vorlage Briefklar/BriefklarApp.swift + Schlaf NachtbuchApp: CoreRoot, demoResult aus DemoStudy.json,
   .environment(\.locale), .id(language), .modelContainer(for: [Deck.self, StudyCard.self])); Views: RootView (Menü 3: Lernen·Skripte·Ich, TabShell + ScanFlowView<StudyAnalysis, AnyView>
   wie Briefklar RootView), StartView (große Zahl fällig + Minuten-Tagesplan + Prüfungs-Countdown, Stapel-Kante), ResultView (Karten-Vorschau, Quelle, Speichern → makeDeck),
   LearnView (Karte mit Quellen-Kante; Fallfrage mit 5 Kästchen ohne Kastenrahmen, Quelle antippbar mit Foto-Ausschnitt; Knöpfe nochmal/unsicher/sicher),
   DecksView (Fächer-Regal), ProfileScreen (Sprache, Prüfungsdatum, Tagesziel; CoreSettingsView), PlanView für entry .planThenMain (Vorlage Schlaf PlanView).
   Texte: Resources/<8 Sprachen>.lproj/Localizable.strings + InfoPlist.strings (Kamera/Fotos-Text), alle Schlüssel aus Recipe.swift (paywall.*, scan.*, q.*, refusal.*, tab.*);
   python3 scripts/check_strings.py grün. AppIcon aus dem gewählten Logo (1024 PNG). APP.md Aufbau-Zeile. Dann ein Prüflauf (Push ohne [skip ci]).

0. (Name ERLEDIGT: TintaTempo) Astra-Entwurfsergebnis abholen: frage-design-medizinwissen-entwurf-1 (docs/qualitaet/gegenlesen/ auf cznay1). Name abstimmen (bis 3 Runden)
   → marke/ (Name, Markenidee, Logo-SVG Claude ≥ 3 + Astra), Grundstile aus der Markenidee ableiten (Antwortbogen passt zu „Recallo“).
1. Astra-Ergebnis abholen (docs/qualitaet/gegenlesen/ auf cznay1, frage-design-medizinwissen-entwurf-1*), HTML nach entwuerfe/astra/ rendern (Astra-Variablen --ink/--sub auf --fg/--mute abbilden).
2. Umsetzpunkte aus bewertung.md (v2: Blister-Stil ersetzen, Lernen-Bildschirm weiter weg vom Marktführer).
3. Bewertung A–F, Abstand, KI-Look-Prüfung (Unter-Agent), Abstimmung bis 3 Runden → entwuerfe/bewertung.md, abstimmung.md; Entwurfs-Frage fragen/medizinwissen-entwuerfe.json.
4. Aufbau-Zeile vorschlagen (docs/VARIANTEN.md, ≥ 7/15 anders) → Meldung an Konto 1.
5. Bau nach Vorlage Apps/SchlafTagebuch (Zweig claude/schlaf-leitbild): project.yml, Recipe.swift, L10n.swift (8 Sprachen + Sprachauswahl), Palette, Views; Proxy-Rezept medizinwissen.ts.
6. Prüfungen ohne Mac, ein Prüflauf, TestFlight.

## Meilensteine (Schätzungen)
| Meilenstein | Datum | Schätzung |
|---|---|---|
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Astra-Abstimmung, Platz 1 | 16.12.2026 | ja |
| Bau erste Fassung (8 Sprachen) | 20.12.2026 | ja |
| Testversion auf TestFlight | 22.12.2026 | ja |
| Rückmeldung eingearbeitet | 05.01.2027 | ja |
| App-Store-Texte, Bilder, Datenblatt | 09.01.2027 | ja |
| Hürden erledigt (Medizinprodukt/Haftung, Name, Preise) | 12.01.2027 | ja |
| Veröffentlichung im App Store (Endziel) | 19.01.2027 | ja |
