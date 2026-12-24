# Übergabe: Wegbuch (Projekt „fahrtenbuch“)

Chat: „1 App-Programmierung › Fahrtenbuch“ (seit 14.12.2026 Konto 2, Startauftrag `koordination/start-konto2/fahrtenbuch.md`; vorher Konto 1) · Zweig `claude/fahrtenbuch-leitbild` (von `claude/project-thread-hebc7k`)
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-fahrtenbuch · Entscheidungen: `koordination/entscheidungen/fahrtenbuch.md` (cznay1)

## Stand (neueste oben)
- 24.12.2026 (Prüfrunde vor der Fremdprüfung, **nicht kompiliert**): Tacho-Zählwerk als Markenzeichen (`Views/Zaehlwerk.swift`), Fahrten/Mehr/Einordnen neu,
  Änderungsprotokoll mit altem und neuem Wert (`ChangeLog.swift`), Tachostände berichtigen, Fahrzeug stilllegen, Sicherung einlesen, unvollständige Fahrten nachtragen,
  Frist bis Mitternacht des 7. Kalendertags, Gratis-Grenze an allen Wegen. Kern: `SealedBook` erkennt gesperrte und beschädigte Dateien und kann eine Sicherung einlesen.
  Steuerregeln an Quellen geprüft (`ANNAHMEN.md`). 87 App-Tests, 3 neue Kern-Tests. Nächster Schritt: Bau und Fotos auf dem Mac.
- 17.12.2026 ~20:00 Wien (Konto 1): Bildschirmfotos nach Prüflauf 4 da (Lauf 50131152512): Eingang ohne angeschnittene Karte, Ersteinrichtung mit festem Knopf „Fahrtenbuch anlegen“, ruhige Platzhalter. `entwuerfe/bilder/final/` ersetzt. Offen nur: TestFlight (App in App Store Connect fehlt).
- 17.12.2026 ~17:30 Wien (Konto 1): BEGRUENDUNG.md, VORSTELLUNG.md, ANNAHMEN.md (nachgetragen, 12 Annahmen), Entscheidungsweg 17.12. und FUER_NIELS_AM_ENDE (cznay1) fertig. TestFlight blockiert: App fehlt in App Store Connect (Lauf „Apple einrichten“ 17.12.). Bildschirmfotos des Stands nach Prüflauf 4 fehlen noch: 3 Läufe (50082731939, 50093825189, 50096799679) ohne Mac-Rechner abgebrochen – bei freier Warteschlange erneut `screenshots.yml` (apps=Wegbuch, teile=1, ref=claude/fahrtenbuch-leitbild-lauf), dann `entwuerfe/bilder/final/` ersetzen.
- 16.12.2026 ~19:10 Wien (Konto 1): Design 3 Blindtest-Runden (`entwuerfe/blindtest-2026-12-16.md`), **Runde 3 = Platz 1** eingebaut + Korrekturen; **Prüflauf 4 grün** (Lauf 49853111516, Versuch 3, 62 Tests). Mac-Rechner knapp (Jobs ohne Runner abgebrochen → `rerun-failed-jobs`). Astra ohne Guthaben (`frage-design-wegbuch-blind-1` wartet). Nächster Schritt: TestFlight (`testflight.yml`, app=Wegbuch, ref=`claude/fahrtenbuch-leitbild-lauf`), sobald der Inhaber die App in App Store Connect angelegt hat (Antwort `koordination/projektseite/antworten/fahrtenbuch-appstoreconnect.json`).
- 16.12.2026 ~14:00 Wien (Konto 1): **Prüflauf 1 grün** (Lauf 49790245482: Bau + 61/61 Tests). **Bildschirmfotos** (Lauf 49792177934) auf `claude/fahrtenbuch-leitbild-lauf` unter `docs/screenshots/Wegbuch-*` – leicht, Kobalt, besteht optisch. Behoben: voreingestellter Fahrzeugname folgt der Sprache (Fotos zeigten „My car“), 1 Test. **Apple einrichten** gelaufen (Bundle-ID). Aufgabe an den Inhaber: App in App Store Connect anlegen (fragen/fahrtenbuch-appstoreconnect.json); danach TestFlight-Workflow mit `Wegbuch` von `claude/fahrtenbuch-leitbild-lauf`. Korrekturen immer auf diesem Zweig machen und in den Lauf-Zweig einmischen.
- 16.12.2026 ~13:00 Wien (**Konto 1 ist wieder Besitzer**, auftraege 11:00): Design nach DESIGN_STANDARD war schon fertig (A1 Buchfalz, Kobalt). Erster **Prüflauf** gestartet auf Wegwerf-Zweig `claude/fahrtenbuch-leitbild-lauf` (= dieser Zweig + hebc7k + eigene `scripts/aktive_apps.txt` nur „Wegbuch“; nie einmischen), Lauf 49790245482. Korrekturen kommen auf diesen Zweig und werden dorthin übernommen.
- 15.12.2026 ~08:00 Wien (Konto 2, Teil 7): **Kompilier-Durchsicht aller Quellen** (Hilfs-Agent, ohne Compiler, gegen PhotoCore-Deklarationen): keine sicheren oder
  wahrscheinlichen Fehler; alle gelisteten Risikostellen geprüft und für gültig befunden (Swift 5, Xcode 26; Concurrency nur Warnungen). Vorsorglich: eigener
  `init(onContinue:)` für `FirstSetupView` (privates `Field` im `@FocusState`). Restrisiko gering: `Report.swift:49–68` großes Literal („reasonable time“) →
  falls der Bau das meldet, Paare vorher als `let` bauen. Weiter blockiert: Prüflauf (aktive_apps.txt nur GainPlate), Astra (Guthaben).
- 15.12.2026 ~05:25 Wien (Konto 2, Teil 7): **Bezahlseite gegen DESIGN_STANDARD geprüft – besteht** (ohne Änderung): Kern-`PaywallView` mit `.timeline`,
  im Stil `.leicht` Pillen-Knopf (`buttonShape .capsule`), schlichter weißer Hintergrund (`backdrop .plain`), feine Ränder (`surface .outlined`), Titel semibold;
  6 Vorteilszeilen ehrlich (Export/Lesen gratis, Gratis-Grenze genannt). Kern nicht ändern → keine weiteren Stilwünsche möglich. Tacho-Foto, Siri und Erinnerungen sind
  gratis und bewusst nicht als Abo-Vorteil gelistet. Bau-Liste zum 4. Mal erbeten (an-steuerung.md).
  **Nächste Schritte:** 1) Prüflauf, sobald `Wegbuch` gebaut werden darf → Fehler beheben (Risiken je Eintrag), Bildschirmfotos (`screenshots.txt`), TestFlight;
  2) Astra `frage-store-wegbuch-1`, sobald OpenAI-Guthaben da ist (anfrage.txt-Zeile noch offen); 3) Blindtest „leicht/menschlich“ der Buchfalz-Bildschirme mit
  echten Bildschirmfotos (DESIGN_STANDARD 4) nach dem ersten Prüflauf.
- 15.12.2026 ~05:20 Wien (Konto 2, Teil 7): **Datenschutz-/Hilfeseite** (`docs/wegbuch/privacy.html`, `support.html`): Name Kilovia statt Wegbuch, Stand 15.12.,
  „Kurz gesagt“ ehrlich (Start/Ziel an Apples Kartendienst statt „nichts an andere“), Erinnerungen (Frist, Tacho, Monatsbericht, abschaltbar), neuer Abschnitt
  „Siri und Kurzbefehle“ (DE + EN). Pfad/URL bleiben `wegbuch/` (Recipe.swift). Offen: Verantwortlicher (Name/Anschrift) – Hürde, trägt der Inhaber ein.
  **Nächste Schritte:** 1) Prüflauf, sobald `Wegbuch` gebaut werden darf; 2) Astra `frage-store-wegbuch-1`, sobald Guthaben; 3) Bezahlseite/Abo-Texte gegen DESIGN_STANDARD.
- 15.12.2026 ~05:15 Wien (Konto 2, Teil 7): **`OdometerField` angeglichen**: Einheit über `T("unit.km")` (wie `KmField`), VoiceOver liest den Feldtitel.
  **Annahme:** In Formularen (Fahrt-Blatt, Aufteilen, Fahrzeug) bleibt die kompakte Zeile; die große `KmField`-Zahl (46 pt) gehört auf Anzeigen und
  eigene Blätter (Tachostand, Ersteinrichtung) – sonst sprengt sie die Formularzeilen. Erst nach den Bildschirmfotos des ersten Prüflaufs neu prüfen.
- 15.12.2026 ~05:10 Wien (Konto 2, Teil 7): **Berichts-Mitteilung öffnet den Bericht** (nicht kompiliert): `NotificationRelay` reicht jetzt auch die Kennung der
  Mitteilung weiter; beginnt sie mit `wegbuch.report`, setzt `TripNotifier.openReport`; RootView schließt offene Blätter, wählt den Vormonat
  (`ReportView.previousMonthIndex` = 2) und springt in den Bericht. `ReportView.choice` ist dafür ein `@Binding` (aus RootView `reportChoice`).
  **Nächste Schritte:** 1) Prüflauf, sobald `Wegbuch` gebaut werden darf; 2) Astra `frage-store-wegbuch-1`, sobald Guthaben; 3) `OdometerField` ganz auf `KmField`;
  4) Bezahlseite/Abo-Texte gegen DESIGN_STANDARD, Datum Datenschutzseite.
- 15.12.2026 ~05:00 Wien (Konto 2, Teil 7): **Siri-Sätze in 8 Sprachen**: `Resources/<sprache>.lproj/AppShortcuts.strings` (12 Schlüssel = die Sätze aus
  `Shortcuts.swift`, je Sprache 4 Formulierungen pro Kurzbefehl, alle mit `${applicationName}`); Siri-Satz in allen 8 Store-Beschreibungen.
  Bau-Risiko: Xcode prüft AppShortcuts.strings beim Bauen (jeder Wert braucht `${applicationName}`, keine doppelten Sätze – geprüft).
  **Nächste Schritte:** 1) Prüflauf, sobald `Wegbuch` gebaut werden darf → Fehler beheben, Bildschirmfotos; 2) Astra `frage-store-wegbuch-1`, sobald Guthaben;
  3) Tipp auf Berichts-Mitteilung öffnet Bericht; 4) `OdometerField` ganz auf `KmField`; 5) Bezahlseite/Abo-Texte gegen DESIGN_STANDARD, Datum Datenschutzseite.
- 15.12.2026 ~04:45 Wien (Konto 2, Teil 7): **Store-Texte selbst gegengelesen** – Astra-Lauf 49455287330 scheiterte (OpenAI ohne Guthaben, HTTP 429, von anderen
  Chats schon gemeldet), freie Modelle hier gesperrt. STORE.md: Tacho-Foto + Monatsbericht-Erinnerung in allen 8 Beschreibungen (Siri nur DE/EN), Namen
  ES „Kilometraje“, PT „Quilometragem“, PL „Ewidencja przebiegu“, Stichwörter ohne Namenswörter (DE 100, EN 94 Zeichen). Kopie für Astra
  (`docs/qualitaet/gegenlesen/eingabe/store-wegbuch.md`, cznay1) aktualisiert; Zeile `frage-store-wegbuch-1` bleibt offen und läuft mit, sobald Guthaben da ist.
- 15.12.2026 ~04:30 Wien (Konto 2, **Teil 7**): **Berichts-Erinnerung gebaut** (RECHERCHE Nr. 29, nicht kompiliert): `Rules.reportReminderDates`
  (erster Werktag Mo–Fr der nächsten 3 Monate, 9:00), `Rules.reportMonthName` (Vormonat, „November 2026“), `ReportReminders` in LogbookStore.swift
  (Gruppe `wegbuch.report`, Schlüssel `wb.reportReminderOn`, Standard an; bei jedem Schreiben neu geplant, beim Löschen entfernt), Schalter in Mehr › Erinnerungen.
  4 Texte × 8 Sprachen, 1 Test. Feiertage zählen nicht (nur Wochenende). Projektseite (cznay1) L2 + Verlauf nachgezogen.
  **Nächste Schritte:** 1) Prüflauf, sobald `Wegbuch` gebaut werden darf (aktive_apps.txt enthält weiter nur GainPlate/Wiederwert) → Fehler beheben, Bildschirmfotos;
  2) Astra-Ergebnis `frage-store-wegbuch-1` (Lauf 49455287330) abholen → STORE.md korrigieren, Zeile „# erledigt:“; 3) Siri-Sätze weiterer Sprachen (AppShortcuts.strings);
  4) Tipp auf die Berichts-Mitteilung öffnet den Bericht (noch offen: öffnet nur die App).
- 15.12.2026 ~04:30 Wien (Konto 2, **Teil 6 endet**): Store-Texte zum Gegenlesen an Astra: Zeile `frage-store-wegbuch-1` in anfrage.txt (cznay1),
  Auftrag `docs/qualitaet/gegenlesen/eingabe/store-wegbuch-auftrag.md` + Kopie `store-wegbuch.md`; Lauf „Konzept-Gegenlesen“ 49455287330 per Dispatch gestartet
  (Push mit [skip ci] startet keinen Lauf!). Gebaut in Teil 6 (alle nicht kompiliert): A1 Buchfalz in allen 7 Bildschirmen, Tacho-Foto (auf dem Gerät), Kurzbefehle.
  **Nächste Schritte Teil 7:**
  1) Ergebnis `docs/qualitaet/gegenlesen/frage-store-wegbuch-1.md` (cznay1) abholen → Korrekturen in `Apps/Wegbuch/STORE.md` (und Texte in `werkzeuge/texte.py`, falls
     dieselben Begriffe), Zeile in anfrage.txt auf „# erledigt:“ setzen.
  2) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt` (an-steuerung.md 15.12. 03:00 UTC, 3. Bitte, Vorschlag Wegwerf-Zweig `claude/fahrtenbuch-leitbild-lauf`) →
     Fehler beheben (Risiken je Eintrag oben), Bildschirmfotos (`screenshots.txt`), dann TestFlight.
  3) Berichts-Erinnerung prüfen (RECHERCHE.md); Siri-Sätze für FR/ES/IT/PT/NL/PL (AppShortcuts.strings); `OdometerField` ggf. ganz auf `KmField`.
  4) Danach: Bezahlseite/Abo-Texte gegen DESIGN_STANDARD prüfen, Datenschutzseite-Datum aktualisieren.
  Nachfolger Teil 7: session_017o49zALmiJVgjaWk74SZAN. Wecker: siehe VERLAUF.md.
- 15.12.2026 ~05:05 Wien (Konto 2, Teil 6): **Kurzbefehle gebaut** (letzte Lücke aus RECHERCHE.md, nicht kompiliert): `Sources/Shortcuts.swift` –
  `StartTripIntent`, `StopTripIntent`, `OpenInboxIntent` (alle öffnen die App), `KiloviaShortcuts` (Sätze DE/EN mit App-Namen), `ShortcutRouter`
  (`@MainActor @Observable`, schwacher Verweis auf den einen Speicher aus `WegbuchApp.init`); RootView führt die Anfrage über den gleichen Weg wie Plus aus
  (Gratis-Grenze/Bezahlseite gelten). 9 Texte × 8 Sprachen, 2 Tests. Risiken: `.result(dialog: "\(text)")`, statische Titel unter Swift 5.
  **Nächste Schritte:** 1) Prüflauf, sobald `Wegbuch` gebaut werden darf → Fehler beheben, Bildschirmfotos (`screenshots.txt`); 2) Store-Texte gegenlesen
  (Astra-Zeile `frage-…`, nur wenn kein „Konzept-Gegenlesen“-Lauf läuft); 3) Berichts-Erinnerung prüfen (RECHERCHE.md); 4) Siri-Sätze in weiteren Sprachen (AppShortcuts.strings).
- 15.12.2026 ~04:45 Wien (Konto 2, Teil 6): **Tacho-Foto gebaut** (Prio 3, nicht kompiliert, Hilfs-Agent): `Sources/OdoScan.swift` – Regel `OdoRead.pick`
  (3–7 Ziffern, „48.215“ = Tausenderpunkt, Nachkomma/Tageskilometer ignoriert, mit Hinweis nächster Wert ≥ letzter Stand bis +5.000 km, sonst nil),
  `OdoScanner.read` (Vision `.accurate`, **nur auf dem Gerät**, Foto nie gespeichert/gesendet), `CameraPicker` (Kamera, sonst Fotos), `OdoScanButton`/`OdoScanRow`
  („Gelesen: … – bitte prüfen“ / „Keine Zahl erkannt“; setzt nur den Wert, Speichern bleibt beim Nutzer). Eingebaut: Fahrt-Blatt (Start/Ende, Hinweis aus
  `Rules.odoBefore`), `OdometerSheet`, `RecordSheet`, `FirstSetupView`. `OdometerField(scannable:scanHint:)` (alte Aufrufe gültig). NSCameraUsageDescription
  8 Sprachen + project.yml, 4 Texte neu, `odo.photoLater` entfernt, 5 Tests, Datenschutzseite Abschnitt „Tacho-Foto“. Auch: Tacho-Eingabezeilen mit „km“.
  Risiken: Vision in `Task.detached` mit `CGImage` (Sendable-Warnung), `.fullScreenCover` in Form-Zeile.
  **Nächste Schritte:** 1) Prüflauf, sobald `Wegbuch` gebaut werden darf → Fehler beheben, Bildschirmfotos; 2) Store-Texte gegenlesen (Astra-Zeile);
  3) Kurzbefehle/Siri (RECHERCHE-Lücke, offen); 4) Berichts-Erinnerung prüfen.
- 15.12.2026 ~04:20 Wien (Konto 2, Teil 6): **A1 Buchfalz in allen 7 Bildschirmen eingebaut** (nicht kompiliert, 2 Hilfs-Agenten).
  Astra-HTML gespeichert + gerendert: `entwuerfe/v2/astra/a1-*.html/.png`. Teil A: `.leicht` = Weiß/#101116, #626B79, keine Kartenschatten,
  Titel 34 semibold, Zahlen 46 tabellarisch, schwarzer Hauptknopf (`primaryFill/onPrimary`, gilt für `.block` und `.sign`), Rand 24/16 (`.wegMargin()`);
  neu in Components: `DoubleFold` (+ Kappen, waagerecht für Reiter), `FoldKind`, `FoldColumn`, `MarginRow` (80 pt, gestapelt ab accessibility1);
  Fahrten (Randspalte Tacho, Monat + große km, Lücke als gelbe Karte), Eingang (Fristzeile, „N Fahrten prüfen“ schwarz, Monatsleiste entfernt),
  WegDock (aktiv Kobalt + Doppelfalz, Plus getönt rechts). Teil B: `KmField` (Anzeige + Eingabe) ersetzt `KmRoll` (gelöscht, ebenso `WegToggleStyle`),
  Einordnen: Hauptknopf **gesperrt**, bis `Rules.missing` leer (Wischen mit Lücken springt ins erste fehlende Feld statt zu speichern; auch Privat
  braucht Tacho → GPS-Vorschlag „Übernehmen“), Plus (Karten + Randzeilen), Ersteinrichtung, Bericht (Randspalte km/Prozent), Mehr (Kennzeichen als Text).
  Neue Texte: inbox.next/review(.one)/ask, due.word.*, trips.summary, plus.card.*; check_strings OK. Stilregister (cznay1) Zeile „A1 Buchfalz“.
  Kompilier-Risiken: `Path.addRoundedRect(in:cornerSize:)`, `MarginRow {…} content: {…}`, `let` in ViewBuilder-Zweigen, `.onChange(of:){_,new in}`,
  `KmField` mit optionalem `FocusState<Bool>.Binding`, `@Environment` in `WegButtonStyle`, `.percent.precision(...)`, Symbol `gauge.with.dots.needle.33percent`.
  Am Gerät prüfen: „km“ im Eingabefeld ganz rechts; `OdometerField` noch in Fahrt-Blatt/Aufteilen/Fahrzeugformular.
  Bau-Liste: 3. Bitte an Steuerung (an-steuerung.md 03:00 UTC) mit Vorschlag Wegwerf-Zweig `claude/fahrtenbuch-leitbild-lauf` (dorthin darf ich nicht pushen).
  **Nächste Schritte Teil 6/7:** 1) Prüflauf, sobald möglich → Fehler beheben; 2) `OdometerField` auf `KmField`-Stil angleichen; 3) Tacho-Foto (Prio 3);
  4) Store-Texte gegenlesen (Astra-Zeile `frage-…`); 5) Entwurfsfrage v2 auf der Projektseite auf „erledigt“ mit Buchfalz-Bildern.
- 15.12.2026 ~03:30 Wien (Konto 2, **Teil 5 endet**): **Astra v2 ist da → gemeinsamer Platz 1 „A1 Buchfalz“** (Astras eigener Stil, 92 Pkt.;
  alle drei Claude-Stile im Blindtest durchgefallen). Entscheidung + verbindliche Umbau-Vorgaben in `entwuerfe/v2/abstimmung-v2.md`;
  Astra-Zeile auf „# erledigt:“ gesetzt. Gebaut in Teil 5 (alle nicht kompiliert): Statuszeile Automatik, Tacho-Vorschlag aus GPS, Zuhause/Büro
  im Einstieg, Tacho-Erinnerung Monatsende, Ziel als Ort merken, freier Berichtszeitraum, Store-Beschreibung 8 Sprachen.
  **Nächste Schritte Teil 6:**
  1) A1-HTML (Astra-Datei Abschnitt „A1 – Buchfalz: sieben Bildschirme“) nach `entwuerfe/v2/astra/` speichern und mit Playwright als Bilder rendern.
  2) **A1 Buchfalz in die App einbauen** nach `abstimmung-v2.md` (Vorgaben 1–5 + Werte): `WegStyle.swift` (.leicht: Grund Weiß, Karten ohne Schatten,
     Linie #ECEDF0, schwarzer Hauptknopf), neues Shape Doppelfalz + Kilometerpfosten (Fahrten/`ChainAxis`), Kilometer-Randspalte (adaptiv,
     bei großer Schrift gestapelt), Eingang-Fristzeile, Einordnen-Hauptknopf deaktiviert bis Pflichtangaben vollständig, eine Kilometer-Komponente
     statt `KmRoll` (Plus + Ersteinrichtung), Menüleiste aktiv = Symbol + Kobalt, Plus nur getönt. Stilregister (cznay1) nachziehen. Große Arbeit →
     in Schritten je Bildschirm, gern Hilfs-Agenten.
  3) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt` (an-steuerung.md 15.12. 02:20 UTC erneut gebeten).
  4) Tacho-Foto (Prio 3); Store-Texte gegenlesen (freie Modelle hier gesperrt → Astra-Zeile `frage-…`).
  Nachfolger Teil 6: session_017o49zCMvEJv1Wp2Mh4Ktun. Wecker: siehe VERLAUF.md (umgehängt).
- 15.12.2026 ~03:40 Wien (Konto 2, Teil 5): **STORE.md Beschreibung FR/ES/IT/PT/NL/PL** ergänzt (Hilfs-Agent; 1565–1808 Zeichen, Fachwörter wie
  in `texte.py`, keine Finanzamt-Zusagen). Gegenlesen durch freie Modelle **nicht möglich** (groq/cerebras/mistral/nvidia hier gesperrt, HTTP 403) →
  offen: Astra/Muttersprachler; PL „ewidencja przebiegu“ prüfen. Bitte an Steuerung (Bau-Liste) in an-steuerung.md erneuert.
  **Nächste Schritte:** 1) Astra v2 abholen/einbauen; 2) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt`; 3) Tacho-Foto (Prio 3, Proxy-Rezept,
  Kern nicht ändern); 4) Store-Gegenlesen über Astra-Zeile (`frage-…`), wenn Astra frei.
- 15.12.2026 ~03:30 Wien (Konto 2, Teil 5): **Freier Berichtszeitraum** (Prio 3, nicht kompiliert): „…“-Knopf am Ende der Monatsleiste im Bericht
  öffnet `PeriodPicker` (ReportView.swift): „Ganzes Jahr <Vorjahr>“ mit einem Tipp oder „Von – bis“; erscheint dann als Pille „Frei“
  (Index 5; Jahr bleibt Index 4). `ReportBuilder.custom(from:to:)` (ganze Tage, Reihenfolge egal), Dateiname ohne „/“. 7 Texte × 8 Sprachen, 1 Test.
  Risiken: `.presentationDetents` am NavigationStack im Sheet, Tupel-Array mit optionalem Anhang in `periods`.
- 15.12.2026 ~03:15 Wien (Konto 2, Teil 5): **„Ziel als Ort merken“** im Fahrt-Blatt (Prio 3, nicht kompiliert): Knopf erscheint, wenn das Ziel zu
  keinem gespeicherten Ort passt (`Rules.placeDraft`: Name = Geschäftspartner, Zweck/Partner aus der Fahrt), öffnet `PlaceForm` vorbefüllt.
  1 Text × 8 Sprachen, 1 Test. Store-Beschreibung FR/ES/IT/PT/NL/PL läuft bei einem Hilfs-Agenten (STORE.md).
- 15.12.2026 ~03:05 Wien (Konto 2, Teil 5): **Prio 2 aus VIDEO_AUSWERTUNG fertig** (nicht kompiliert): (a) **Zuhause/Büro im Einstieg**
  (`FirstSetupView.placesBlock`, freiwillig; `Place.role` neu (`PlaceRole` home/work, optional → alte Daten lesbar), `Rules.setupPlaces`,
  `Rules.isHomeWork` → Vorschlag **Arbeitsweg** mit Begründung `SuggestionBasis.homeWork` „die Fahrt verbindet Zuhause und Büro“);
  (b) **Tacho-Erinnerung am Monatsende** 18 Uhr (`OdoReminders` in LogbookStore.swift, Gruppe `wegbuch.odo`, nach jedem Schreiben neu geplant,
  entfällt, wenn in den letzten 3 Tagen des Monats schon abgelesen; Regel `Rules.odoReminderDates`; Schalter in Mehr › Erinnerungen `wb.odoReminderOn`).
  11 Texte × 8 Sprachen, 4 Tests. Risiken: `.textContentType(.fullStreetAddress)`, Tupel-Schleife in `setupPlaces`.
  **Nächste Schritte:** 1) Astra v2 abholen/einbauen; 2) STORE.md Beschreibung FR/ES/IT/PT/NL/PL + Gegenlesen (`qa/frei_llm.py`);
  3) Prio 3: freier Berichtszeitraum mit Vorjahr, „Ziel als Ort merken“ aus einer Fahrt; 4) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt`.
- 15.12.2026 ~02:45 Wien (Konto 2, Teil 5): **Prio 2 aus VIDEO_AUSWERTUNG teilweise gebaut** (nicht kompiliert): Statuszeile „Automatik an · zuletzt 08:41“
  / „aus · einschalten“ / „Standort fehlt · prüfen“ oben im Eingang (`InboxView.autoStatus`, Tippen → Reiter Mehr; `InboxView(openMore:)` in RootView),
  Tacho-Abgleich aus GPS im Einordnen („Laut Standort 12,4 km · Tacho Ende etwa 84.542“ + „Übernehmen“, `ClassifyView.gpsRow`).
  Regeln `Rules.odoBefore/odoProposal/lastAutomatic/autoLine` + Typen `OdoProposal`, `AutoLine` (Ende Logbook.swift), 7 Texte × 8 Sprachen, 3 Tests.
  Risiken: `@Environment(AutoTracker.self)` in InboxView (wird in RootView schon genutzt), `Color`-Zuweisung aus `W.line/W.ac2` im switch.
  Astra `frage-design-wegbuch-v2`: weiter ohne Antwort (Lauf „Konzept-Gegenlesen“ läuft, 105 offene Zeilen) → nicht neu gestartet.
  **Nächste Schritte:** 1) Astra v2 abholen/einbauen (wie unten); 2) Zuhause/Büro im Einstieg (`FirstSetupView`) + Tacho-Erinnerung Monatsende;
  3) STORE.md Beschreibung FR/ES/IT/PT/NL/PL + Gegenlesen; 4) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt`.
- 15.12.2026 ~03:40 Wien (Konto 2, **Teil 4 endet**): gebaut in Teil 4 (alle nicht kompiliert): Video-Lücken 3, 4, 5 (Anlass/Partner zum Antippen,
  Routen-km, Zusammenführen) → alle 5 Video-Lücken fertig; Store-Entwurf `STORE.md`. Astra `frage-design-wegbuch-v2` noch ohne Antwort
  (es lief jeweils ein „Konzept-Gegenlesen“-Lauf). **Nächste Schritte Teil 5:**
  1) `docs/qualitaet/gegenlesen/frage-design-wegbuch-v2.md` (cznay1) abholen; falls weiter fehlend und kein Lauf läuft: Lauf per
     `gh api -X POST repos/nielspiter/neue-app/actions/workflows/<Konzept-Gegenlesen>/dispatches` starten. Danach gemeinsam bewerten, Platz 1
     in `WegStyle.swift` (.leicht) einbauen (u. a. schwarze Hauptknöpfe statt Kobalt-Pillen, falls Kobalt leicht gewinnt), Zeile auf „# erledigt:“.
  2) VIDEO_AUSWERTUNG Prio 2: Statuszeile „Automatik an · zuletzt 08:41“ oben im Eingang; Zuhause/Büro im Einstieg; GPS-Tacho-Abgleich im
     Einordnen („Tachostand Ende vorschlagen“); Tacho-Erinnerung Monatsende.
  3) STORE.md: Beschreibung FR/ES/IT/PT/NL/PL, Gegenlesen (`qa/frei_llm.py`).
  4) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt` (fehlt weiter; Steuerung gebeten, nichts unter scripts/ ändern).
  Nachfolger Teil 5: session_017o49zATbVHTyg7KUfR1EzF, Wecker trig_017ETKz5avnLudBX5E6hmdF5. Alte Wecker trig_01SUmgMhYxdPpWnQBa2sUBvT (Teil 4)
  und trig_01Gzs9qrN9VRrcXwLPAjQvd7 (Teil 3) ließen sich nicht löschen (Freigabe fehlt) – doppelt, aber harmlos; Steuerung/Inhaber bitte löschen.
- 15.12.2026 ~03:30 Wien (Konto 2, Teil 4): **Store-Paket Entwurf** `STORE.md` (neu): Regeln (kein „finanzamtsicher“, ehrlicher Datenschutz,
  keine Konkurrenten), Name/Untertitel = Markenzeile „Jede Fahrt. Ein Fahrtenbuch.“/Werbetext in 8 Sprachen (Längen nachgezählt),
  Stichwörter DE/EN, Beschreibung DE/EN. Offen: Beschreibung in 6 weiteren Sprachen, Gegenlesen, Store-Bilder nach Prüflauf.
- 15.12.2026 ~03:15 Wien (Konto 2, Teil 4): **Video-Lücke 4 gebaut** (nicht kompiliert): Routen-km bei Fahrt von Hand. `Sources/RouteKm.swift`
  (neu: CLGeocoder für Start/Ziel – gespeicherte Orte mit ihrer Adresse –, `MKDirections` Auto mit Alternativen), Regeln `Rules.routeChoices`
  (≤ 3, gerundet, kürzeste zuerst) und `Rules.applyingRoute` (mit Tacho Beginn → Vorschlag Tacho Ende, sonst neues Feld `Trip.routeKm`;
  `distance` = Tacho → GPS → Route). Abschnitt „Kilometer aus Route berechnen“ im Fahrt-Blatt (nur auf Knopfdruck, Routen als Pillen).
  5 Texte × 8 Sprachen, 2 Tests, Datenschutzseite (DE/EN) ergänzt. Risiken: `MKPlacemark(placemark:)` evtl. veraltet-Warnung, `Section{…} footer:`,
  `catch RouteKm.Failure.address`. Damit sind alle 5 Video-Lücken gebaut. **Nächste Schritte:** Astra v2 abholen/einbauen;
  Store-Markenzeile „Jede Fahrt. Ein Fahrtenbuch.“; Statuszeile Automatik im Eingang + Orte im Einstieg (VIDEO_AUSWERTUNG Prio 2); Prüflauf.
- 15.12.2026 ~02:50 Wien (Konto 2, Teil 4): **Video-Lücke 5 gebaut** (nicht kompiliert): Fahrten zusammenführen. Regeln
  `Rules.mergeCandidate` (nächste Fahrt desselben Fahrzeugs, Pause ≤ 30 Min.) und `Rules.merge` (Start der ersten, Ende/Ziel/Tacho-Ende der
  zweiten, fehlende Angaben ergänzt, Standort-km addiert); `LogbookStore.merge` schreibt Korrekturzeile „Zusammengeführt“ und löscht die zweite
  mit demselben Vermerk (beides im Protokoll). Knopf „Mit nächster Fahrt zusammenführen (bis …)“ im Fahrt-Blatt mit Rückfrage
  (`confirmationDialog(…presenting:)`). 5 Texte × 8 Sprachen, 3 Tests. **Nächste Schritte:** Astra v2 abholen; Video-Lücke 4 Routen-km (MapKit);
  Store-Markenzeile; Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt`.
- 15.12.2026 ~02:30 Wien (Konto 2, Teil 4): **Video-Lücke 3 gebaut** (nicht kompiliert): Anlass zum Antippen + Partner-Vorschläge.
  Regeln `Rules.reasonChips` (bis 3 zuletzt benutzte Anlässe geschäftlicher Fahrten + 5 feste: Kundentermin, Besprechung, Material holen,
  Baustelle, Bank/Steuerbüro; höchstens 6, ohne Doppelte) und `Rules.partnerSuggestions` (aus Fahrten und Orten, enthält Eingabe, häufigste zuerst, 3).
  Neue Pillenreihe `SuggestionChips` (Components.swift) unter Anlass/Partner in `ClassifyView` und im Fahrt-Blatt (`TripEditorView`).
  6 Texte × 8 Sprachen, 3 Tests. Risiken: `Rules.reasonChips(... localize: { T($0) })` (T ist überladen), Knöpfe in Listenzeile im Editor (plain-Stil gesetzt).
  Astra `frage-design-wegbuch-v2`: noch keine Antwort (Lauf „Konzept-Gegenlesen“ lief), nicht neu gestartet.
  **Nächste Schritte:** 1) Astra-Ergebnis v2 abholen/bewerten/einbauen (siehe unten), 2) Video-Lücke 5 Fahrten zusammenführen (`Rules.merge`),
  3) Video-Lücke 4 Routen-km (MapKit), 4) Store-Markenzeile, 5) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt`.
- 15.12.2026 ~01:30 Wien (Konto 2, Teil 3 endet): **Entwürfe v2** fertig (`entwuerfe/v2/`: 3 Stile Kobalt leicht [Empfehlung] / Mittelstreifen /
  Gelbe Kappe, je 7 Bildschirme, `theme.md`, `bewertung.md`). Blindtest: Driversnote-Ähnlichkeit behoben, „hochwertig“/„menschlich“ noch
  nicht bestanden (6/10) – Hinweise in `theme.md` Abschnitt 9. Achtung: Entwurf „Kobalt leicht“ nutzt **schwarze** Hauptknöpfe und Kobalt nur
  für Kette/dienstlich; die App hat derzeit Kobalt-Pillenknöpfe → nach Astra angleichen. Astra-Auftrag `frage-design-wegbuch-v2` in anfrage.txt
  (cznay1; S1 = Gelbe Kappe, S2 = Kobalt leicht, S3 = Mittelstreifen), Projektseiten-Frage `fahrtenbuch-entwuerfe-v2.json`.
  **Nächste Schritte Teil 4:** 1) Ergebnis `docs/qualitaet/gegenlesen/frage-design-wegbuch-v2.md` abholen (Lauf nur starten, wenn kein
  „Konzept-Gegenlesen“ läuft), gemeinsam bewerten, bis 3 Runden, Platz 1 in `WegStyle.swift` (.leicht) einbauen, Zeile auf „# erledigt:“;
  2) Video-Lücken 3–5 (Anlass zum Antippen + Partner-Vorschläge, Routen-km bei Fahrt von Hand, Fahrten zusammenführen);
  3) Store-Markenzeile „Jede Fahrt. Ein Fahrtenbuch.“; 4) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt` steht.
  Nachfolger Teil 4: session_017o49zCi6gFuHaoppVonU7B; Wecker trig_01SUmgMhYxdPpWnQBa2sUBvT (stündlich :27) weckt Teil 4.
  Alte Wecker trig_017YNBZFpGT1BsxRWRYfxhLr (Teil 2) und trig_01Gzs9qrN9VRrcXwLPAjQvd7 (Teil 3) ließen sich nicht löschen – beide Chats arbeiten nicht mehr.
- 15.12.2026 ~01:15 Wien (Konto 2, Teil 3): **Design-Standard 23:25 (Cal-AI-leicht) eingebaut** (nicht kompiliert): neuer Stil `.leicht` in
  `WegStyle.swift` = Standard für alle (alte Stile nur per Startargument `-wb.stil …`), Kobalt #1F4FD8 (dunkel #5B82F0, Tönung #EAF0FD),
  Grund #F6F7F9/#0B0B0F, Karten weiß mit feiner Linie + leichtem Schatten, SF Pro (Zahlen gerundet, `.display` 48 pt leicht), Pillenknöpfe,
  Gelb #FFC72C nur als kleiner Punkt/Pille für Frist/offen. Alle Views entschlackt (keine Versalien, Stempel, dunklen Bänder, gestrichelten Rahmen);
  Kern-Theme in `Recipe.swift` angepasst, AccentColor Kobalt. Akzent im Stilregister reserviert (cznay1).
  Risiken: `volatileDomain(forName:)`, `.display` mit UIFontMetrics, `background(alignment:content:)`, Theme-Werte `.outlined/.capsule/.plain`, `theme.layout.profile = .card`.
  Astra: Name Runde 2 erledigt (Kilovia bleibt, `marke/abstimmung-name.md`); `frage-design-wegbuch-2` als überholt markiert;
  neue Entwürfe v2 (3 Claude-Stile nach Standard, Blindtest, Astra-Auftrag `frage-design-wegbuch-v2`) entstehen in `entwuerfe/v2/`.
- 15.12.2026 ~00:45 Wien (Konto 2, Teil 3): **Video-Lücken 1+2 gebaut** (nicht kompiliert): Mitteilung nach erkannter Fahrt mit Knöpfen
  Geschäftlich/Privat (`Sources/TripNotifier.swift` neu, Aufruf in `AutoTracker.save`, Tippen öffnet Einordnen; Schalter in Mehr › Aufzeichnung,
  Erlaubnis über Kern `Reminders.requestPermission()`); **Rückgängig 5 s** nach Wisch/„bestätigen“: Einordnung wird erst nach 5 s ins Buch
  geschrieben (`PendingSorts` in Logbook.swift, `stageClassify/stageConfirmAll/undoPending/commitPending` in LogbookStore, `UndoBar` in
  Components) – so entsteht keine Hin-und-zurück-Zeile im Protokoll. 9 Texte × 8 Sprachen, 4 Tests. Risiken: `@Sendable`-Warnungen im
  NotificationRelay, `case .none` bei `Reminders.Promise`, `.onChange(of:initial:)`, `@Environment(TripNotifier.self)` in RootView.
  **Nächste Schritte:** Video-Lücken 3–5 (Anlass zum Antippen + Partner-Vorschläge, Routen-km bei Fahrt von Hand, Fahrten zusammenführen).
- 15.12.2026 ~00:15 Wien (Konto 2, Teil 3): **App-Symbol „Straßenbuch“ eingesetzt** (Commit da4866ff; `render_appicon.js` zeigt auf
  `logo-platz1-strassenbuch*.svg`), Reiter-Symbol Eingang = offenes Buch mit Mittelstreifen (`WegGlyphs.swift`), Markenidee in `marke/` nachgezogen.
  **Einordnen C5 + Mehr Betriebsblatt gebaut** (nicht kompiliert): `ClassifyView` mit Tacho-Zeile, Pflichtangaben-Häkchen, gelber Fehlstelle,
  Zähler „x von y“, Knopf „Als dienstlich übernehmen“ (bleibt aktiv, Hinweis „Noch offen …“); neue Regel `Rules.missing(_:as:)` + 2 Tests;
  `MoreView` als Betriebsblatt (Fahrzeugtafel, Gruppen Vorschläge/Aufzeichnung/Erinnerungen/Verwaltung, echte Schalter, Datensicherung als Zeile).
  15 neue Texte × 8 Sprachen, 3 alte entfernt. Kompilier-Risiken: großer VStack in `ClassifyView.proposal` (ggf. zerlegen), `Field.from` vs.
  `MissingField.from`, `Rectangle().strokeBorder(_:style:)`, Toggle neben NavigationLink in Listenzeile. `WegToggleStyle` ungenutzt.
  Astra: Lauf „Konzept-Gegenlesen“ läuft (+1 wartet), Runde 2 Wegbuch noch ohne Antwort → nicht neu starten.
  **Nächste Schritte:** 1) Video-Lücken (Mitteilung nach Fahrt, Rückgängig 5 s, Anlass-Auswahl, Routen-km, Zusammenführen),
  2) nach Astra Runde 2: Grundstil Straßenatlas in `WegStyle.swift` (Gelb `W.ac2` dort noch rot), 3) Prüflauf, sobald `Wegbuch` in der Bau-Liste.
- 14.12.2026 ~23:00 Wien (Konto 2, Teil 2 endet): **Gebaut** (nicht kompiliert, Commit 18e8881c): „N vollständige bestätigen“ (`Rules.confirmable`),
  Datensicherung als JSON in Mehr (`ReportBuilder.backup`, `wb.lastBackup`), Fahrten als Tachokette (`ChainAxis`, `GapRow` „Lücke prüfen“),
  Ersteinrichtung nach Astra; 26 neue Texte × 8 Sprachen (über `werkzeuge/texte.py`), 3 neue Tests. Kompilier-Risiken: TextField-Initialisierer in
  FirstSetupView, `ISO8601DateFormatter.timeZone`, `markBackedUp()` im ShareSheet-Abschluss.
  **Astra Runde 1b** (Blindbewertung, `entwuerfe/abstimmung.md`): Platz 1 Einordnen jetzt C5, Mehr Astras „Betriebsblatt“ (+ Fahrzeugtafel aus C2),
  Eingang Gleichstand (C2 vorläufig), Grundstil Straßenatlas klar vorn. **Name bleibt Kilovia**; **Symbol neu: Astras „Straßenbuch“**
  (`marke/abstimmung-name.md`, `marke/logo-platz1-strassenbuch*.svg`) → App-Symbol tauschen (`marke/render_appicon.js`, Schritte in abstimmung-name.md).
  Astra Runde 2: Design `frage-design-wegbuch-2` (gestellt), Name `entwuerfe/astra-runde2-name.md` (als `frage-name-wegbuch-2` gestellt).
  Nachfolger Teil 3: session_017o49zExH1Jrrb13Z4HjRQk; neuer Wecker trig_01Gzs9qrN9VRrcXwLPAjQvd7 (stündlich :27) weckt Teil 3.
  Der alte Wecker trig_017YNBZFpGT1BsxRWRYfxhLr (weckt Teil 2) ließ sich nicht löschen (Freigabe fehlt) – Teil 2 arbeitet nicht mehr.
  **Nächste Schritte Teil 3:** 1) App-Symbol Straßenbuch einsetzen, 2) Einordnen C5 / Mehr Betriebsblatt prüfen und angleichen,
  3) nach Astra Runde 2: Grundstil Straßenatlas in `WegStyle.swift` (Standard, Gelb nur offen/Frist, `bizHex`, Schriften Commissioner + Fjalla One),
  4) Video-Lücken (VIDEO_AUSWERTUNG.md): Mitteilung nach Fahrt, Rückgängig 5 s, Anlass-Auswahl, Routen-km, Fahrten zusammenführen.
- 14.12.2026 ~21:30 Wien (Konto 2, Teil 2): **Astra-Entwürfe Runde 1 ausgewertet** (`entwuerfe/abstimmung.md`, Astra-HTML + Bilder in `entwuerfe/astra/`):
  Platz 1 Claude bei Eingang, Einordnen (neu C2 statt C5), Plus, Bericht, Mehr; **Astra** bei Fahrten („Tachokette“) und Ersteinrichtung;
  Grundstil neu Claude „Straßenatlas“ (vor Wegweiser und Astras „Kilometersatz“). Runde 2 an Astra gestellt (`frage-design-wegbuch-2`, cznay1).
  Stilwechsel erst nach Astras Antwort; vorher bauen (stil-unabhängig): „N vollständige bestätigen“, Datensicherung in Mehr, Fahrten als Tachokette.
  **Video-Auswertung** fertig (`VIDEO_AUSWERTUNG.md`, 28 Videos): nächste Bauaufgaben 1) Mitteilung nach erkannter Fahrt mit Geschäftlich/Privat,
  2) Rückgängig 5 s nach Wisch/Alle bestätigen, 3) Anlass zum Antippen + Partner-Vorschläge, 4) Fahrt von Hand mit Adress-/Routen-km, 5) Fahrten zusammenführen.
  Offen: App-Symbol an neuen Stil anpassen (`marke/`). Fahrzeug nachträglich wechseln hat ein anderer Chat gebaut (Commit 90d507b2).
- 14.12.2026 ~21:00 Wien (Konto 1, ein Schritt nach Regel 18:05, Konto 2 seit 3 h ohne Commit): **Fahrzeug wechseln** – Fahrzeugwahl im Fahrt-Blatt jetzt auch beim Ändern/Einordnen (vorher nur bei neuer Fahrt); Änderung wird wie jede andere mit Grund protokolliert. Offen aus RECHERCHE.md: Berichts-Erinnerung, Kurzbefehle.
- 14.12.2026 (Konto 2, Teil 2): **Rückfahrt und Fahrt aufteilen gebaut** (nicht kompiliert): Regeln `Rules.returnTrip` / `Rules.split` (Logbook.swift),
  `LogbookStore.split` (erster Teil Korrekturzeile „Aufgeteilt“, zweiter Teil offen im Eingang), Knöpfe im Fahrt-Blatt (Ändern + Einordnen),
  Blatt `SplitTripView` (TripEditorView.swift), 8 neue Texte in 8 Sprachen, 4 neue Tests. Astra: Lauf „Konzept-Gegenlesen“ läuft gerade (anderer Chat),
  Wegbuch-Zeilen noch offen → nächste Runde abholen bzw. Lauf starten, wenn keiner läuft. Offen aus RECHERCHE.md: Fahrzeug wechseln, Berichts-Erinnerung, Kurzbefehle.
- 14.12.2026 spät (Konto 2, Teil 1 endet): App-Symbol „Kilometerstein“ eingesetzt (`Resources/Assets.xcassets/AppIcon.appiconset`, hell/dunkel/getönt,
  Quelle `marke/logo-claude-1*.svg`, Skript `marke/render_appicon.js`, `icon_motif.py` angepasst). Nachfolger „1 App-Programmierung › Fahrtenbuch (Teil 2)“
  übernimmt mit dem stündlichen Wecker. Arbeitsweise Teil 1: große Schritte an Hilfs-Agenten (Agent-Werkzeug) geben, eigene Arbeit = Repo-Pflege;
  Koordinations-Zweig in eigenem Worktree (`git worktree add <scratchpad>/cz origin/claude/project-thread-cznay1`), Projektdatei per kleinem Skript ändern.
- 14.12.2026 17:49 Wien (Konto 2): **Astra gesperrt** (OpenAI-Guthaben leer, HTTP 429 credit_balance_exhausted, gemeldet). Bis zum Aufladen gelten
  Claudes Ergebnisse als Annahme: Design Platz 1 (gebaut), Name **Kilovia** (Anzeigename, Texte, Rezept umgestellt; Ordner/Targets heißen weiter Wegbuch).
  Automatische Fahrterkennung gebaut (`AutoTrip.swift`, `AutoTracker.swift`, `Views/AutoExplainView.swift`, 9 Tests), Datenschutzseite ergänzt.
  Astra-Zeilen (cznay1 anfrage.txt): `frage-design-wegbuch-entwurf-1`, `frage-design-wegbuch-1`, `frage-name-wegbuch-1` – laufen, sobald Guthaben da ist.
  Schon beantwortete Zeilen in anfrage.txt auf „# erledigt:“ setzen (sonst wiederholt jeder Lauf sie).
- 14.12.2026 spät (Konto 2): **Automatische Fahrterkennung gebaut** (nicht kompiliert, nicht committet): Regeln `Sources/AutoTrip.swift`
  (Start im Auto ab 15 km/h, Ende nach 3 min Stillstand/nicht im Auto, Genauigkeitsfilter ≤ 65 m, Ausreißer > 250 km/h, < 500 m verworfen),
  Dienst `Sources/AutoTracker.swift` (Ruhe: wesentliche Ortswechsel + Besuche; genauer Standort nur beim Aufwachen 4 min und während der Fahrt;
  Adresse per CLGeocoder; Fahrt offen im Eingang, Herkunft „automatisch“, km laut Standort in `Trip.gpsKm`, Tacho bleibt leer),
  Erklärschritt `Views/AutoExplainView.swift`, Schalter in Mehr (Abo, Standard aus), 8 Sprachen + InfoPlist.strings, 9 neue Tests.
- 14.12.2026 abends (Konto 2): **Marke + Recherche.** Name „Wegbuch“ fällt durch (deutsch, SOLL 19:50). Claude-Seite fertig (`marke/`): Platz 1 **Kilovia**,
  2 Etapo, 3 Balizo; Markenidee Kilometerstein mit gelber Kappe; 3 Symbole (Empfehlung Kilometerstein). App Store/Domains/Marken hier gesperrt → Hürde.
  Astra-Auftrag `frage-name-wegbuch-1` in der Warteschlange. Danach blinde gemeinsame Bewertung (Namen + Symbole), Ergebnis ohne Rückfrage übernehmen,
  dann Grundstil/Texte/Symbol in der App anpassen (Anzeigename in project.yml, L10n „app.name“).
  Recherche (`RECHERCHE.md`, `video-liste.md`): 48 Quellen, 46 Bewertungen, 62 Hilfeartikel, 22 Videos (an Video-Chat, cznay1 docs/leitbild/videos/auftraege.md).
  Größte Lücke laut Funktionsvergleich: automatische Fahrterkennung; kleiner: Fahrt aufteilen, Fahrzeug wechseln, Rückfahrt, Berichts-Erinnerung, Kurzbefehle.
  Hürden in `koordination/HUERDEN.md` (Steuerberater, Marke, Werbetexte/Österreich).
- 14.12.2026 (Konto 2): **App auf Platz 1 umgebaut** (nicht kompiliert): `Sources/Views/WegStyle.swift` (5 Stile als Enum `WegStil`, Standard Wegweiser,
  Schlüssel `wb.stil`), `WegGlyphs.swift` (eigene Strich-Symbole), `ClassifyView.swift` (Einordnen mit „weil: …“, Regel `Rules.suggestionBasis`),
  eigene Menüleiste statt Kern-`TabShell`, Schrift Sofia Sans in `Resources/Fonts` (OFL), 91 neue Texte in 8 Sprachen, check_strings OK.
  Bau-Risiken: eigene TabView mit ausgeblendeter Leiste, mehrere Knöpfe in Listenzeilen (Mehr), ShareLink-Stil, Wisch im Einordnen-Blatt, SE + große Schrift, Dunkelmodus.
  Astra-Warteschlange (cznay1 anfrage.txt): `frage-design-wegbuch-entwurf-1` Platz 9, `frage-design-wegbuch-1` Platz 21 – Ergebnis in
  `docs/qualitaet/gegenlesen/<name>.md`, danach Zeile auf „# erledigt:“ setzen, Astra-HTML rendern nach `entwuerfe/astra/`, Runde 2.
- 14.12.2026 16:41 (Konto 2): **Neue Entwürfe fertig** (`entwuerfe/index.html`, `entwuerfe.json`, `bewertung.md`, `theme-platz1.md`): Stil „Wegweiser“
  (#1450A0 / Fristen-Gelb #F6C200, Sofia Sans + Extra Condensed); Platz 1: Eingang 2, Einordnen 5, Plus 2, Fahrten 2, Bericht 2, Mehr 2, Gesamt 2.
  Gegenprobe (frischer Prüfer ohne Vorwissen): alle 7 „klar andere App“, „Agentur“. Restrisiko: Blau evtl. nah am Marktführer („Corporate-Blau“) → Astra fragen.
  Astra: Entwürfe `frage-design-wegbuch-entwurf-1` und Abstimmung Runde 1 `frage-design-wegbuch-1` (cznay1, docs/qualitaet/gegenlesen/). Umbau der Views auf Platz 1 läuft.
- 14.12.2026 (Konto 2): **Übernahme durch Konto 2.** Vorrang jetzt: Entwürfe nach SOLL.md-Nachträgen 15:40–18:15 neu
  (5 eigene Grundstile + Stilregister, je Bildschirm 5 Varianten mit Driversnote-Nachzeichnung, Bewertung A–F mit zweitem Bewerter,
  Abstand ≥ 4/6 sichtbar und ≥ 3/6 Aufbau, 2 Markenzeichen, kein KI-Look) → Astra-Abstimmung → App auf Platz 1 umbauen.
  Ergebnisse unter `entwuerfe/` (entwuerfe.json, bewertung.md, theme-platz1.md, bilder/), alte Entwürfe in `entwuerfe/alt/`. SOLL.md Punkt 9 ergänzt.
- 14.12.2026: **Bau erster Stand mit Platz 1** (nicht kompiliert, kein Prüflauf): Eingang mit Frist und Wischen, „Alle bestätigen“,
  Fahrten nach Monat mit Lücken und Änderungsverlauf, ＋ (Fahrt von Hand, Kilometerstand, Fahrt starten/beenden), Bericht PDF + CSV
  mit Änderungsprotokoll und Prüfsumme (Kern `ReportPDF`, `SealedBook`), Mehr (Fahrzeuge, Orte, Arbeitszeiten, Erinnerung, Sprache,
  Buch prüfen, Kern-Profil), Ersteinrichtung Fahrzeug, Bezahlseite (15 Fahrten/Monat gratis), 8 Sprachen (179 Schlüssel, check_strings OK),
  13 Tests der Regeln, Datenschutz-/Hilfeseite `docs/wegbuch/`. Für den Prüflauf fehlt `Wegbuch` in `scripts/aktive_apps.txt` (Steuerung).
- 14.12.2026: Entwurfsseite fertig: `entwuerfe/index.html` (7 Bildschirme × 4 Entwürfe, Satz A Claude, Satz B zweites Modell, Rangliste mit Begründung). Veröffentlichung durch die Steuerung erbeten (Artifact aus Projekt-Chats löst Fenster aus). Gebaut wird mit Platz 1.
- 14.12.2026: Leitbild Driversnote (`LEITBILD.md`), Annahmen zum Finanzamt (`ANNAHMEN.md`), Soll (`SOLL.md`), Video-Auftrag
  (9 Links, `docs/leitbild/videos/auftraege.md` auf cznay1). Bau erlaubt mit Annahmen (Inhaber 14.12. 04:00).

## Nächste Schritte
- (Konto 2, nächste Runden) a) Astra-Ergebnisse prüfen, sobald da: Astra-HTML rendern nach `entwuerfe/astra/`, gemeinsame Bewertung, Runde 2–3, Änderungen einbauen;
  Name/Symbol abstimmen, Ergebnis übernehmen. b) App-Symbol „Kilometerstein“ (`marke/logo-claude-1.svg`) als AppIcon einsetzen (Asset-Katalog prüfen, `icon_motif.py`).
  c) Grundstile in `entwuerfe/` auf Markenidee Kilovia (Kilometerstein, gelbe Kappe) prüfen. d) Prüflauf, sobald `Wegbuch` in `scripts/aktive_apps.txt` steht (Steuerung gebeten).
  e) Kleinere Lücken aus RECHERCHE.md: Fahrt aufteilen, Fahrzeug wechseln, Rückfahrt, Berichts-Erinnerung, Kurzbefehle.
0. (Konto 2, jetzt) Neue Entwürfe fertig → Frage `fahrtenbuch-entwuerfe` im neuen Format (cznay1) → Astra-Abstimmung
   (`docs/qualitaet/gegenlesen/anfrage.txt`, Auftrag `eingabe/design-wegbuch-auftrag.md`, Bilder auf cznay1) → `entwuerfe/abstimmung.md` →
   Theme und Views auf Platz 1 umbauen.
1. Steuerung: `Wegbuch` in `scripts/aktive_apps.txt`, Zeile in `docs/VARIANTEN.md`, Entwurfsseite veröffentlichen.
2. Ein Prüflauf (CI) → Fehler beheben → Testversion (TestFlight-Workflow mit Ordner `Wegbuch`).
3. Zweiter Schritt: automatische Fahrterkennung (CoreLocation + CoreMotion, Erklärschritt vor „Standort: immer“), dann Tacho-Foto.
4. Video-Auswertung einarbeiten, sobald `docs/leitbild/videos/Wegbuch/` gefüllt ist.

## Meilensteine bis zum App Store (Schätzungen)
| Meilenstein | Datum | Status |
| --- | --- | --- |
| Leitbild, Annahmen, Soll | 14.12.2026 | erledigt |
| Entwurfsseite Platz 1–4 | 14.12.2026 | erledigt (Datei), Veröffentlichung Steuerung |
| Video-Auswertung eingearbeitet | ca. 17.12.2026 | wartet auf Video-Chat |
| Bau erster Stand (offline geprüft) | 14.12.2026 | Code fertig, Prüflauf offen |
| Erste Testversion (TestFlight) | ca. 23.12.2026 | offen |
| Rückmeldung Inhaber eingearbeitet | ca. 8.1.2027 | offen |
| Steuerberater-Prüfung der Annahmen | ca. 15.1.2027 | offen (Inhaber) |
| Store-Texte, Fotos, Datenschutz | ca. 20.1.2027 | offen |
| Freigabe + Ja des Inhabers, Einreichen | ca. 27.1.2027 | offen |
| Veröffentlichung im App Store | ca. 3.2.2027 | offen |

## Offene Fragen (Projektseite)
- `fahrtenbuch-steuerberater`: Wer prüft die Annahmen vor der Veröffentlichung? (Empfehlung: ein Steuerberater, ca. 1 Stunde)

## Hinweis von Konto 1 (14.12.2026 ~17:00 Wien, Übergabe nach Regel 18:05)
- Konto 1 endet hier; Konto 2 führt. Ein paralleler Konto-1-Entwurf (5 Stile, nicht hochgeladen) wurde verworfen, um den Umbau nicht zu stören.
- Eigene Schriften lassen sich hier laden: `curl -A "curl/8" "https://fonts.googleapis.com/css2?family=<Name>:wght@…"` liefert `.ttf`-Adressen auf
  fonts.gstatic.com (erreichbar); Dateien nach `Resources/Fonts/`, in `project.yml` unter `UIAppFonts` eintragen, Lizenz (OFL) beilegen,
  im Code `.custom("<PostScript-Name>", size:, relativeTo:)`.
- Code-Gegenlesen (14.12.): kein sicherer Kompilierfehler; `AppLanguage` hieß wie ein Kern-Typ → in `WegLanguage` umbenannt.
- Für den Prüflauf fehlt weiter `Wegbuch` in `scripts/aktive_apps.txt` (Bitte an die Steuerung steht in an-steuerung.md).
