# Übergabe Hausaufgaben-Hilfe (Rotstift) · Projekt-id „hausaufgaben“


## Funktion (28.12.2026)
- FM1: Ein Foto führt direkt zur Schwärz-Vorschau (6 statt 7 Tipper beim Erststart, danach 3 statt 4; am Quelltext gezählt). „Mehrere Seiten oder Lösungsblatt“ steht
  unter dem Auslöser und schaltet auf bis zu vier Fotos um (`AppRecipe.scanConfig(morePages:)`); bei „Nächste Arbeit“ bleibt die Wahl.

## Nachprüfung 28.12., Lauf 2 (28.12.2026)
- P1: `Sources/SumReader.swift` rechnet mit genauen Brüchen, gemischten Zahlen, Klammern, Rest und Lücken. „6 : 1/2“: übliche Lesart gilt, offen (`Doubt.unclear`) nur, wenn eine Zahl nur zur anderen Lesart passt. Einfache Größen und Prozent: `Sources/QuantityReader.swift`. `TaskResult.settle` ersetzt keine Lösung mehr; `isSolutionDoubtful` nennt den Widerspruch.
- P2, P4: Lesarten auch als Teil der Antwort (`ReadingChoice`), sonst offen mit `chosenReading`; Vermerke `TaskResult.remarks`. P3: Fehlersammlung nutzt `TextReviewCard(onlyMistakes:)`. P5 gerundet, P6 `Doubt.differs`, P7 Satz aus dem berichtigten Text, P8 „¿“, P9 `decidePartly()`.
- S1 (Lauf 3): verdeckte Aufgaben bleiben offen (`covered` im Rezept, `Sources/CoveredTasks.swift`, `VerdeckteAufgabenTests`). Nach der Entscheidung heißt es „Verdeckt“ (`TaskResult.answerText`), weggelassene Aufgaben unter einem Balken nennt `CorrectionAnalysis.missed`. Vor dem Hochladen der App muss das Rezept mit `mark` und `covered` veröffentlicht sein.
- R1 bis R5 (nach Lauf 2): vergessener Rest wird immer gefragt, Spielraum beim Runden und Messen nur mit Anlass, mehr verlangte Formen. Schwärzen: neue Kern-Fassung, eigene Wörter für Schule und Anschrift in `AppRecipe.redactionKeywords`, Beispiele in `SchwaerzungTests`.
- Q1 bis Q6 (nach Lauf 2): verlangte Form `Sources/FormCheck.swift`, `Doubt.sameValue`, gerundete und gemessene Werte zulassen (`isRounded`, `isClose`), Ziffer in einer Zahl wählbar, Satz unter dem Lösungsweg.
- Feste Aufgabenliste: `Tests/RechenListe.swift` (277 + 80, nur ergänzen), Tests: `Tests/Nachpruefung2Tests.swift`.

## Nachprüfung 27.12., Lauf 1 (28.12.2026)
- N1: `CorrectionAnalysis.rechecked()` stellt neue Ergebnisse offen, deren Urteil nicht zur eigenen Rechnung passt (`TaskResult.doubt`). Schon gespeicherte Arbeiten bleiben, wie sie sind.
- N2: `decide(reading:)` und `decide(correct:)` setzen Antwort, Lösung, Urteil und Punkte zusammen; veraltete Erklärungen der KI fallen weg.
- N3: Beispiel-Ergebnis nur mit `-shotScan`. N4: `TextReview.fixedSentences()`, eine Übung je Satz. N5: `TextReviewCard(forChild:)`. N6: Antwort auf „Frag nach“ zuerst. N7: C617.1.
- K1 „.5“, K2 andere Schreibweise der Lesart, K3 zuletzt gewähltes Lernprofil, K4 Hinweis auf Gesichter und Namen. Tests: `Tests/NachpruefungTests.swift`.
- **Vor dem Hochladen der App:** das KI-Rezept mit den Stellen (`mark`, `proxy/src/recipes/correction.ts` von diesem Zweig) veröffentlichen. Auf dem Sammelzweig `870de4ef4` fehlt es, ohne bleiben die Blätter ohne Zeichen.

## Lauf 6 (24.12.2026): Nachprüfung am Code
- Noten je Land statt überall deutsche Noten; Aufsätze ohne Punkte und Prozent; „alles aus der Wertung genommen“ ergibt keine 6 mehr und keine Meldung „keine Schularbeit“.
- Wiederholen ab Tagesbeginn des 7. Tags (passt zur Erinnerung um 17 Uhr); ohne Übungen keine Erinnerung. „Geübt“ gilt nur bis zur nächsten Arbeit mit demselben Punkt.
- Löschen entfernt Zwischenergebnis der Auswertung, PDFs und Lernziel-Erinnerungen. PDFs sind echte A4-Seiten.
- Sprachwahl wirkt auf alle Texte des Kerns, Zahlen und Datum; Schwärzen sucht Namensfelder in acht Sprachen.
- Offen beim Inhaber: Kontaktangaben auf der Datenschutzseite, OpenAI-Regel zu Kindern unter 13 (STORE.md), „Frag nach“ aus der Mappe einschalten (`FolderAsk.enabled`).

## Prüfrunde 22.12. (koordination/pruefung-apps/ABLAUF.md, Nr. 34), Teil 2 (Konto 2)
- Funktionsbericht + Aufgaben: koordination/pruefung-apps/Rotstift.md (P1–P8), Design: design/Rotstift.md (D1–D6).
- Umgesetzt (Commit „Prüfung 22.12.“): P1, P2, P4–P8, D2–D5; P3 ohne neues gesendetes Feld; D1 ohne rote Zeichen (keine Positionsdaten); D6 nur `.calm` (heller Warteschirm nur über den Kern).
- Prüflauf 50935116498 grün; Knöpfe-Fix 16367f8 grün (50963788964). Nachprüfung Lauf 1 (koordination/pruefung-apps/nachpruefung/Rotstift.md): Funktion 5 bestanden, 3 teilweise; Design 7/6/4/8/4.
- „Frag nach“ in der Mappe aus (FolderAsk.enabled = false), Entscheidung Datenblatt in FUER_NIELS_AM_ENDE.md.
- Lauf 2 (Commit „Prüfung Lauf 2“): Akzent Koralle, Zeichen auf dem Foto (Proxy-Feld `mark`, Proxy muss neu veröffentlicht und nach hebc7k), große Schrift, Alert beim Schließen, Tests. CI 50980276144. Nächste Schritte: Kompilierfehler beheben, Bildschirmfotos (neu: 4p, 4q, 5e), frischer Nachprüfer (Funktion + Design-Noten, Ziel ≥ 9), Ergebnis nachpruefung/Rotstift.md, TestFlight.

## Prüfrunde 22.12., Lauf 4
- Geändert: D9-Rest (Stern-Farbe Graphit statt Bernstein; PDF-Bogen Haken richtig/teilweise Graphit, Kreuz und „?“ Koralle).
  D7: Proxy-Feld `mark.x_end` (rechter Rand der Antwort, Pflicht im strengen Schema, tolerant gelesen, fehlt → = x),
  App `TaskMark.xEnd`; Zeichen-Spalte rechts von max(x_end) + 8 pt, ohne Platz am äußeren rechten Rand, kein Zeichen
  fällt weg (in den Ausschnitt geklemmt), alle Paare ≥ 20 pt senkrecht. Demo-JSONs mit x_end.
  Leseprüfung zeigt die Seite der offenen Aufgabe; Blatt-Höhe je angezeigter Seite. Ehrliche Texte (`close.body` ohne
  Zähler-Aussage, `ask.none.unsaved` vor dem Speichern), Einzahl-Schlüssel `.one` (ask.left, result.practice.title,
  text.count), 8 Sprachen. Datenblatt: `services` aufgenommen, DataSheetTests mit consentService wie im Betrieb,
  neuer Test „ohne Zustimmung keine Anfrage“. ResultDraft sucht die gespeicherte Arbeit über die Kennung
  (Speichern → Löschen → Speichern ergibt genau 1 Arbeit, Test).
- Offen: Proxy neu veröffentlichen (x_end; ohne Neuveröffentlichung gilt x_end = x). `FolderAsk.perWork` bleibt 3
  (Kern-Wert `ScanLimits.reanalyses` ist `internal`). P5b Kamera-Bildschirmfoto mit 3 Fotos: nur per UI-Test
  (Auslöser 3× tippen), Rotstift hat kein UI-Test-Ziel → nicht gemacht. CI nicht angestoßen, Swift ungeprüft.

## Prüfrunde 22.12., Lauf 5 (Design)
- Geändert (D13–D30 ohne Kern): Leseprüfung-Chips mit eigener Anordnung `DecisionRowLayout` (natürliche Breite, sonst
  untereinander, kein „…“); Datumsmarken außen nach innen verankert. Kinder-Chips: Kreuz zuerst, dann halber Haken, dann
  Haken (`childChipOrder`). „Heute“: ein Offen-Zeichen je Zeile („?“ im Handkreis), neue Karte „Letzte Arbeit“ (48 pt im
  Handkreis 88 pt, Trend zur vorigen Arbeit im Fach). Ergebnis: Zählung nur einmal (Kopf-Zahl für Erwachsene nur solange
  offen oder ohne Note), Kopfleiste Kreuz 44 × 44 + Titel + „Für mich/Fürs Kind“, Korrekturbogen als Zeile im Inhalt.
  Fächer als Kapseln (`SubjectCapsules`, Reihenfolge `Subject.allCases`) in Lernstand und Fehler-Sammlung; genau ein
  schwarzer Knopf in der Fehler-Sammlung (`OutlineButtonStyle`). Ein Handstrich je Urteil auf Foto, Liste und Chips
  (`MarkGlyph`, Haken Graphit, Kreuz/„?“ Koralle, Strich 2,5 pt). Mappe-Zeile dichter, „offen“ kurz. „/“ mit Wortverbinder.
  Bezahlseite-Symbol `pencil.and.scribble`. Fenster mit `presentationBackground` weiß; Bogen-Vorschau volle Breite, A4,
  ohne Leerfläche. `-seedDemo` sät je Programmstart frisch (gleiche Daten in 3, 5, 9). Neue Tests `Tests/DesignTests.swift`.
- Offen im Kern (nicht angefasst): D23 Fragebogen-Zeilen (nur `.rows`/`.tiles`), D26 Paywall-X bei größter Schrift,
  D27 Vorteile über dem Knopf, Untergrund Profil (`CoreSettingsView`) und 2b „So geht es hinaus“ (Kern `Redaction`).
- CI nicht angestoßen, Swift ungeprüft (Layout-Protokoll, `AxisValueLabel(anchor:)`, `pencil.and.scribble` prüfen).

## Teil 2 (Konto 2, besitzer seit 20.12.), Stand 2026-12-20 ca. 14:45 Wien
- Auftrag Inhaber 20.12.: Zugang 2 übernimmt alle Apps. besitzer in projekte/hausaufgaben.json umgestellt.
- TestFlight: Steuerung hat Lauf 50629194011 (Zweigstand 17494682) gestartet, weil alle alten Builds abgelaufen waren. Ergebnis prüfen.
- Gebaut: Kinderansicht Stufe „Tipp“ zwischen Denkfrage und Erklärung (Astra 2-b vollständig): Feld `hint_child` im Proxy-Rezept correction.ts und in TaskResult,
  Knopf „Tipp zeigen“, Tipp wird ausgeblendet, wenn er die Lösung enthält (PracticeSheet.safeHint), Test testThinkQuestionAndHintDecode. Demo-Daten mit Tipps.
  Ohne neu veröffentlichten Proxy fehlt der Tipp einfach (Feld leer), sonst nichts.
- nl: „Lezing open“ → „Handschrift nog onduidelijk“.
- Prüflauf 50629752351 GRÜN (Bau, Kern-Tests, Übersetzungen, Proxy). Upload alter Stand 50629194011 erfolgreich; neue Fassung mit Tipp: TestFlight-Lauf 50630678306 erfolgreich.
- Bildschirmfoto Tipp-Stufe: docs/screenshots/Rotstift-4n-kind-tipp.jpg (Lauf 50635631835), sieht richtig aus.
- Offen: Proxy veröffentlichen (proxy.yml, Steuerung/Technik), damit echte Tipps kommen; Umbenennung des App-Eintrags „Rotstift“ → „Margino“ (FUER_NIELS_AM_ENDE.md).

## Konto 1 (besitzer), Stand 2026-12-18 ca. 11:00 Wien – ohne Wecker, durchgehend (ENTSCHEIDUNGSWEG.md)
- Kinderansicht nach Astra 2-b: „stimmt schon“ mit Haken je Aufgabe statt Sterne (Sterne als Schalter `-childStars YES`), Commit a7e97c52.
- Übersetzungen von zweitem Modell gegengelesen: 30 Korrekturen (docs/uebersetzung-pruefung-2026-12-18.md), nl „Wiskunde“.
- Recherche 68 Bewertungen + Rechtslage (docs/recherche-bewertungen-2026-12-18.md); Datenschutzseite auf Margino + Schwärzen.
- BEGRUENDUNG.md + VORSTELLUNG.md fertig. App-Eintrag in App Store Connect besteht („Rotstift: Hausaufgaben prüfen“ → Umbenennung bei Niels).
- TestFlight: hochgeladen am 18.12. (Lauf 50271870311, Stand 92ddd383, CI 50263260478 grün). Bildschirmfotos 50263345606 fertig (30 Bilder in docs/screenshots, inkl. 4m Denkfrage).
- Offen für die nächste Fassung: Leitfrage mit Tipp vor der Lösung (Astra 2-b ganz, altersabhängig), nl „Lezing open“ umformulieren.

## Teil 2 (Konto 2), Stand 2026-12-15 ca. 02:30 Wien
- Name festgelegt: **Margino** (Claude + Astra Runde 2 einig), in App und 8 Sprachen eingebaut (marke/abstimmung.md).
- Design v2 abgestimmt (entwuerfe/abstimmung.md): Graphit + Marker einig; Ergebnis/Lernstand als Mischung mit Astras 2-a/3-a. Prüflauf 49438611182 GRÜN (Name, Zeichen, Notenschlüssel-Link, Strichliste mit Bezugsgröße; Kern-Tests grün).
- 15.12. früh: App-Symbol v2 (Graphit + Marker, marke/symbole/margino-v2-graphit-marker.png) eingebaut, Astra-Prüfung frage-symbol-hausaufgaben-2 eingereiht;
  Filter „Nur offene Stellen“ (ab 5 Aufgaben) und Beispielprüfung auf dem Start vor dem ersten Foto gebaut. Prüfläufe 49452888363 (Filter) und 49477063444 (Beispielprüfung) GRÜN. Store-Paket STORE.md (8 Sprachen), Astra liest gegen (frage-store-hausaufgaben-1).
- Nächste Schritte: (1) Prüflauf-Ergebnisse prüfen, Astra-Urteil Symbol abholen; (2) Kinderansicht nach Astra 2-b prüfen; (3) Symbol in Graphit + Gelb neu
  (marke/symbole), App-Store-Untertitel je Sprache; (4) Übersetzungen gegenlesen; (5) Recherche ≥ 40 Bewertungen; (6) TestFlight.

### Stand 2026-12-14 ca. 23:45 Wien
- Design-Standard 23:25 umgesetzt: alte Entwürfe → `entwuerfe/alt/`; neu `entwuerfe/auswahl.html` (3 Grundstile Lila Stift / Leuchtorange / Graphit + Marker,
  je Bildschirm Gauth + 4 eigene), Bilder `entwuerfe/bilder/`, Bewertung `entwuerfe/bewertung.md`. Platz 1: Graphit + Marker, A/A/A (Claude + blinder Zweitprüfer).
- App umgestellt: Recipe.swift (Graphit, im Dunkelmodus fast Weiß; Marker-Gelb `AppRecipe.marker`), Serifen raus, Notenstempel → feiner Ring, Zeichen ✕/½ auf Gelb.
- Frage `fragen/hausaufgaben-entwuerfe-v2.json`, Stilregister, Meldung, Entscheidung auf cznay1 gepusht.
- Astra: `frage-prio-design-hausaufgaben-entwurf-2` eingereiht (ersetzt den veralteten entwurf-1), Name Runde 2 `frage-name-hausaufgaben-2` weiter offen.
- Nächste Schritte: (1) Prüflauf-Ergebnis prüfen; (2) Astra-Ergebnisse abholen (Name 2, Design v2) und abstimmen; (3) Bildschirme nach Platz 1 umbauen
  (Fehler nach oben, Foto-Ausschnitt je Aufgabe, Fehler-Strichliste im Lernstand, Start „Heute in einem Blick“); (4) Name übernehmen; dann alte Liste unten (4)–(6).


Stand 2026-12-14 ca. 18:20 Wien (Konto 2, Runde 1; Konto 1 hatte die erste Runde). Zweig `claude/hausaufgaben-leitbild` (von hebc7k, settings.json übernommen).
- Erledigt: Branchenführer **Gauth** → `LEITBILD.md`; direkte Nachbarn RedMarker, SnapGrade, Click&Correct ergänzt.
- Erledigt: `SOLL.md` Abschnitte „Marke und Gestaltung“ und „Kein KI-Look“.
- Name: „Rotstift“ fällt durch (deutsch). Claude-Vorschläge `marke/namen-claude.md` (Platz 1 Margino), 3 Symbole `marke/symbole/`.
  Astra-Auftrag `name-hausaufgaben` in docs/qualitaet/gegenlesen/anfrage.txt (cznay1) – Ergebnis abholen: docs/qualitaet/gegenlesen/frage-name-hausaufgaben-1.md.
- Erledigt: 15 Videos eingearbeitet (LEITBILD 2c Bedienwege, 2d Funktionsliste).
- Erledigt: Entwürfe Runde 1 `entwuerfe/auswahl.html` (5 Grundstile, Start/Ergebnis/Lernstand je 5 Varianten inkl. Gauth-Nachzeichnung), Bilder `entwuerfe/bilder/`, Bewertung `entwuerfe/bewertung.md` (Platz 1 je Bildschirm „A“, Stil Heftrand). Astra-Entwurfsauftrag eingereiht.
- Erledigt: 8 Sprachen (DE EN FR ES IT PT NL PL, je 387 Texte, check_strings grün) + Sprachauswahl Profil → Sprache (`L10n.swift` AppSprache); zentrale Stil-Werte auf Grundstil Heftrand (`Recipe.swift`). Prüflauf 49394562015 (nur Rotstift, `scripts/aktive_apps.txt` nur auf diesem Zweig – beim Einmischen in hebc7k NICHT übernehmen).
- Offen beim Einbau: Schriften Gelasio/Mukta/Kalam als Dateien einbinden (Lizenz OFL), Bildschirme Start/Ergebnis/Lernstand nach Variante A umbauen; Übersetzungen von Astra gegenlesen lassen.
- Prüflauf 49394562015: Bau Rotstift GRÜN (8 Sprachen, Stil Heftrand).
- Name: Runde 1 ohne Einigung (Claude Margino 18, Astra Rivisto 17; US-Marke REVISTO klingt fast gleich) → `marke/abstimmung.md`; Runde 2 eingereiht
  (Ergebnis: docs/qualitaet/gegenlesen/frage-name-hausaufgaben-2.md auf cznay1). Astra-Symbole stehen in frage-name-hausaufgaben-1.md (SVG) – noch nicht in marke/ übernommen.
  Astra empfiehlt für Rivisto Tintenblau #17344D + Mint, Heftrand nicht dominant – bei der Entwurfs-Abstimmung berücksichtigen.
- Astra-Entwürfe: frage-design-hausaufgaben-entwurf-1 in der Schlange (Ergebnis-Datei gleichen Namens).
- Nächste Schritte (Teil 2): (1) Name Runde 2 auswerten, ggf. Runde 3, Ergebnis übernehmen (ohne Rückfrage), Symbol wählen, Name in App (displayName, T-Texte „Rotstift“) und App-Store-Untertitel je Sprache;
  (2) Astra-Entwürfe rendern (entwuerfe/astra/), gemeinsame Bewertung bis 3 Runden; (3) Platz 1 einbauen: Start „Heftseite Heute“, Ergebnis „korrigierte Heftseite“, Lernstand „Fehler-Strichliste“,
  Schriften Gelasio/Mukta/Kalam (OFL) einbinden; (4) Übersetzungen von Astra gegenlesen; (5) Rest-Recherche ≥ 40 Einzelbewertungen; (6) TestFlight.
  (3) Grundstile ≥ 5 aus der Markenidee + Gauth-Nachzeichnung + Varianten je Bildschirm, Astra-Entwurfsauftrag; (4) Platz 1 einbauen, 8 Sprachen prüfen, Testversion.
- Hürden (koordination/HUERDEN.md): Recht Jugendschutz/Schulrecht/Kinderfotos an KI-Dienst; Marke und Name.

## Meilensteine (Schätzung)
| Meilenstein | Datum |
|---|---|
| Name + Symbol festgelegt (Claude + Astra) | 2026-12-15 |
| Recherche-Mindestumfang erfüllt | 2026-12-16 |
| Entwürfe + Abstimmung, Platz 1 gewählt | 2026-12-17 |
| Platz 1 eingebaut, 8 Sprachen, Testversion (TestFlight) | 2026-12-20 |
| Hürden geklärt (Recht, Marke) | 2027-01-10 |
| Veröffentlichung im App Store (nach Ja des Inhabers) | 2027-01-20 |
