# Übergabe Schlaf-Tagebuch (Bau-Chat Konto 2) · Stand 14.12.2026

Auftrag: Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md` auf `claude/project-thread-cznay1`, Tabelle Nr. 10, Rang 13).
Rahmen: Schlaf-Tagebuch, sanfter Wecker, Verlauf; keine Meditations-Inhalte, keine Diagnose (kein Medizinprodukt),
Daten bleiben auf dem Gerät. Zweig `claude/schlaf-leitbild` (vom Sammelzweig `claude/project-thread-hebc7k`), Commits nur `[skip ci]`.

## Stand 27.12.2026, Lauf 2: Mängel M1–M6
- Schläfchen oder Hauptschlaf nach den anderen Einträgen des Tages (`SleepDays`, immer mit allen Einträgen aufrufen: `[Night].counted`, `napIDs`).
- Sichern und Löschen außerhalb des Eintrags nur über `DiaryStore`; es meldet, wenn es misslingt.

## Stand 27.12.2026: Funktion nach der Nachprüfung (N1–N4, K1–K11)
- Schläfchen als eigene Art, offene Aufstehzeit, Zeitzone je Nacht (`Models.swift`), Frage nach beiden Zeiten (`TimeQuestion`), Überschneidungen und
  Speicherfehler werden gemeldet (`MorningDraft.problem`, `store`). Tests: `Tests/FunktionTests.swift`.

## Stand 25.12.2026: Meisterentwurf gebaut (gilt vor allem Älteren unten)
- Sonne auf der Startseite stellt den Wecker (`NightStart`, `AlarmDraft`), Weckzeit-Seite `AlarmPage` mit Rad (`TimeWheel`) und Griff (`LouderEditor`),
  „Ändern“ nach dem Stellen. Schlummern endet nie vor der Weckzeit (`AlarmPlan.snoozeEnd`), der Ersatzwecker zieht mit um (`AlarmBackup`).
- Abends von selbst dunkel (`EveningLook`). Ein Zeichen: Sonne auf dem Horizont (`Drawings.swift`); Weckrampe aus Strichen und `RampViews.swift` sind weg.
- Tests: `Tests/WeckerTests.swift`.

## Stand 22.12.2026: Umbau „Funktion und Aussehen“ (gilt vor allem Älteren unten)
- Wecker: `AlarmEngine` (eine Instanz `shared`, stiller Ton hält wach, erholt sich nach Anruf/Siri/Kopfhörer-Wechsel, Fenster kürzt sich
  bei naher Weckzeit), `SystemAlarm.swift` (iOS 26: System-Wecker 1 Min nach der Weckzeit mit Aufstehen/Schlummern), sechs Mitteilungen.
  `NightState` merkt die laufende Nacht, `NightRecovery` setzt sie nach einem Neustart fort oder schließt sie ab.
- Ehrlichkeit: `SafetyLevel` (Zeile auf der Startseite) und „So klingelt der Wecker“ (`AlarmFactsSheet`, mit Probe) sagen nur, was erlaubt ist.
- Aussehen: Weckrampe aus 20 Strichen (`RampViews.swift`) nur für die Planung des Wecktons; beim Klingeln steigt die Sonne (`ToneSun`); Nächte als Linie mit Sonne (`Drawings.swift`); weißer/schwarzer Grund; eigener Einstieg `IntroView`.
- Neu: Tabelle (CSV) gratis (`SleepExport.swift`), drei Töne, Verlauf „Alle“ nach Monaten, Eintrag als Entwurf (`MorningDraft`).
- Tests der Wirkung: `Tests/WakeTests.swift`. Nur am echten iPhone prüfbar: Liste in `APP.md`, Offene Punkte.

## Übernahme aller Apps durch Konto 2 (14.12.2026 15:15 UTC, Anweisung des Inhabers direkt in diesem Chat)
Dieser Chat hat auf Anweisung des Inhabers (an-zweiten-zugang.md 17:55/18:25) 10 neue App-Chats angelegt und allen 21 Konto-2-Chats
(20 Apps + Videos) je einen stündlichen Wecker gegeben; die Wecker schaltet eine einmalige Runde Mi 16.12. 9:00 Wien ab
(trig_015u4GiZSb4dS7XEFEA2juuL). Liste: koordination/konto2-chats.md, Startaufträge: koordination/start-konto2/ (cznay1).
Eigener Wecker: „Wecker › Schlaf-Tagebuch (stündlich)“ trig_01TcUjzdmS4ePJtwkvJozYyH (Teil 3, session_017o49zEm2LaZqobS6UDsEWN). Startauftrag: koordination/start-konto2/schlaf.md.

## Übergabe von Konto 1 an Konto 2 (14.12.2026 ca. 17:25 Wien)
Konto 1 hört nach Regel 18:05 hier auf; folgendes ist fertig oder läuft:
- **Astra Runde 1 da** (`entwuerfe/astra/runde1-astra.md`, Kosten 1,19 $; Quelle docs/qualitaet/gegenlesen/frage-design-nachtbuch-1.md).
  Astras Platz 1 (Buchstaben = Nr. 2–5 in `entwuerfe/bilder/v2/<Bildschirm>-n.jpg`, A=2 … D=5): Start A, Morgen C, Menü C,
  Tagebuch A, Verlauf D, Ich A, Gesamtbild B. Grundstil-Rang: 5 Mondlicht (4,2) vor 3 Schwarz/Leuchtfarbe, 2 Befund, 1 Morgenröte (2,8, „pastellig/KI“), 4 Lavendel.
  Astras Hauptkritik: „Schlafdauer“ vs. „Zeit im Bett“ sauber trennen; nur EIN „Gute Nacht“-Knopf je Bildschirm; Gestaltung fürs dunkle Schlafzimmer.
- **Astra-Entwürfe** (Regel 18:35) gerendert: `entwuerfe/astra/Astra-<Bildschirm>-<1|2>.html/.jpg` (Start, Morgen, Tagebuch, Verlauf) und
  eigener Grundstil „Nachtdruck“ (#211D27/#F5E9D5/#FFB476/#8FDED1, Literata + Source Sans 3, 0–8 px). Astras Favoriten: 1-1, 2-2, 4-1, 5-1.
- **Blinde Claude-Bewertung** aller Entwürfe (ohne Vorwissen) wird nach `entwuerfe/abstimmung-claude-1.md` geschrieben (fertig): Platz 1 Start Astra-1-1 (4,60), Morgen Astra-2-2 (4,70), Leiste Astra-Textreiter mit 4 Reitern + großem
  „Gute Nacht“ auf der Nacht-Seite (4,10), Tagebuch Astra-4-1 (+4-2 als Detail), Verlauf Astra-5-1 (+5-2 als Vergleich), Profil: keiner besteht
  (Profil-3 im Stil Nachtdruck neu zeichnen, dann neu abstimmen), Grundstil 6 „Nachtdruck“ (Kontrast Grau auf #211D27 prüfen). Unsere A–D fallen
  durch (zu nah am pastelligen Look, 2–5 KI-Muster). Urteil zum Sieger-Satz: „Design-Agentur“. Astra (Runde 1) und Claude sind sich damit NICHT
  einig (Astra wählte bei unseren A–D und Stil Mondlicht, hatte aber seine eigenen Entwürfe nicht mitbewertet). Nächster Schritt: Runde 2 mit Astra über ALLE Entwürfe inkl. Astra-*.jpg und dieser Bewertung (bis zu 3 Runden), Ergebnis in `entwuerfe/abstimmung.md`, Platz 1 ohne Rückfrage einbauen (Vorab-Zusage 18:15 A);
  die Frage `schlaf-entwuerfe` dann als „erledigt – vorab freigegeben“ schließen.
- Die App steht derzeit im Grunddesign „Morgenröte“ (Prüflauf 49310522061 grün). Bildschirmfotos-Wiederholung 49329900421 und TestFlight 49317541093 warten auf Macs.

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

- 14.12. 18:25 Wien (Konto 2, Teil 2): TestFlight 49317541093 und Bildschirmfotos 49329900421 wurden OHNE Rechner abgebrochen
  (Mac-Warteschlange von GitHub überlastet, ~23 Läufe). Neuer Prüflauf (CI, workflow_dispatch) mit den Änderungen von heute eingereiht;
  danach TestFlight + Bildschirmfotos erneut. Design: Runde 2 mit Astra angefragt (`frage-design-nachtbuch-2` auf cznay1, Auftrag
  `docs/qualitaet/gegenlesen/eingabe/design-nachtbuch-2-auftrag.md`): Astra bewertet alle Nachtdruck-Entwürfe inkl. eigener, dazu
  Claude-6-1 „Ich“ und Claude-7-1 Nachtbildschirm (`entwuerfe/claude-x/`, HTML + Bild). Zwischenstand Claude: Stil 6 „Nachtdruck“,
  Start Astra-1-1, Morgen Astra-2-2, Tagebuch Astra-4-1, Verlauf Astra-5-1, Menü 4 Text-Reiter + „Gute Nacht“.

- 14.12. 22:00 Wien (Konto 2, Teil 2): Prüflauf 49341816305 wieder OHNE Rechner abgebrochen (Mac-Warteschlange), neu eingereiht (workflow_dispatch).
  Runde 2 Design (frage-design-nachtbuch-2) steht noch in der Astra-Warteschlange (≈ 94 offene Zeilen). NEU: Name „Nachtbuch“ fällt durch
  Nachtrag 19:50 (deutsch) → Namenssuche: Claude `marke/namen-claude-1.md` (Favorit Aubade), Astra `frage-name-nachtbuch-1` angefragt;
  SOLL.md Abschnitt 13 „Marke und Gestaltung“; Hürde „Name prüfen“ in HUERDEN.md.

- 14.12. 23:30 Wien (Konto 2, Teil 2): **Design-Abstimmung abgeschlossen (Runde 2, einig)** → Stil 6 „Nachtdruck“ eingebaut
  (`entwuerfe/abstimmung.md`): Palette.swift (Farben + `Typo` mit Literata/Source Sans 3 in `Resources/Fonts`, OFL; Info.plist UIAppFonts,
  immer dunkel), eigene Menüleiste `NachtShell` in RootView (4 Text-Reiter, kein Kern-TabShell mehr), Start/Tagebuch/Morgen/Verlauf/
  Nachtbildschirm/Ich nach Platz 1 umgebaut, 30 neue Textschlüssel in 8 Sprachen. Noch NICHT übersetzt (CI-Mac-Warteschlange).
  Name: Astra Runde 1 Favorit „Tintono“ (Claude: „Aubade“) → Runde 2 blind angefragt (`frage-name-nachtbuch-2`).

- 15.12. 03:15 Wien (Konto 2, Teil 2): NEUER PROJEKTSTANDARD DESIGN (koordination/DESIGN_STANDARD.md, Inhaber 14.12. 23:25/23:35, Vorrang):
  „Nachtdruck“ verletzt ihn (Serifen-Titel, Aubergine-Grund, Großbuchstaben-Etiketten) → Grundlage umgestellt: Palette hell #F6F7F9/weiße Karten
  (dunkel #0B0B0F), Akzent **Lavendelblau #4F5BD5** (Tönung #EEF0FD, dunkel #9AA4FF), Systemschrift (Zahlen SF Pro Rounded), Pillenknöpfe,
  Karten Radius 20 mit leichtem Schatten; Schriften Literata/Source Sans entfernt; Nachtbildschirm immer #0B0B0F. Aufbau der Bildschirme
  (Platz 1 der Abstimmung) bleibt. Prüfläufe 49341816305/49405485451 beide OHNE Mac-Rechner abgebrochen (nie gebaut).
  Nächster Schritt: Astra-Entwürfe nach Standard (design-nachtbuch-3) + Blindtest, Bildschirmfotos, sobald CI baut.

- 15.12. 04:05 Wien (Konto 2, Teil 2 → Übergabe an Teil 3): **CI 49443169159 GRÜN** (Bau + Tests mit Design-Standard, Name Tintono).
  TestFlight (app=SchlafTagebuch) und Bildschirmfotos (apps=SchlafTagebuch, teile=1) per workflow_dispatch gestartet (Ids per
  `gh api "repos/nielspiter/neue-app/actions/runs?branch=claude/schlaf-leitbild"`). Astra-Ergebnis `frage-design-tintono-3.md` (cznay1) liegt vor,
  NOCH NICHT GELESEN. Teil 3 übernimmt mit gleichem Wecker.

- 15.12. 04:35 Wien (Konto 2, Teil 3): Astra frage-design-tintono-3 gelesen und gerendert (`entwuerfe/astra-v3/`). Aufbau einig (entspricht der App).
  Akzent: Lavendelblau verworfen (Astra: zu nah an Indigo; blinder Claude-Prüfer: „KI-Standard-Indigo“), Astras Tannengrün wäre 5. Grün →
  **Nachtlicht-Bernstein #DE9226** (nur Fläche; Schrift Grafit über `Palette.accentInk`; dunkel #D99A3E; Nachtbildschirm `Palette.nightAccent` #C98A2E).
  App-Symbol: Astra A „klingendes Buch“ in Bernstein/Grafit eingebaut. `entwuerfe/abstimmung-v3.md`, Stilregister + Meldung (cznay1).
  NOCH NICHT ÜBERSETZT: Prüflauf mit Bernstein nötig, sobald TestFlight 49451570834 / Fotos 49451573489 (alte Lavendel-Fassung) durch sind.

## Nächster Schritt
00000. (16.12. 15:30 Wien, Konto 1) Stand: CI 49815488412 grün (Achsen-Fix), Bildschirmfotos Bernstein geprüft (docs/screenshots, Verlauf neu),
    STORE.md 8 Sprachen fertig, Datenschutz-/Hilfeseite auf Tintono. EINZIGE Sperre bis TestFlight: App-Eintrag bei Apple (Frage schlaf-appstore-eintrag).
    Sobald Antwort „Erledigt“: TestFlight per workflow_dispatch (app=SchlafTagebuch). Erledigt 16.12.: Abo-Zustände in „Ich“ (StoreKit), System-Wecker AlarmKit (Sources/SystemAlarm.swift, CI 49858649522 grün auf macOS 26). Offen: Fotos je Sprache für den Store; AlarmKit am echten iPhone testen.
0000. (16.12. 12:35 Wien, Konto 1 wieder Besitzer, Auftrag 11:00) TestFlight 49451570834 scheiterte an „Error Downloading App Information“ =
    kein App-Eintrag bei Apple für com.nielspiter.nachtbuch → Frage schlaf-appstore-eintrag (prio 1, Name Tintono) beim Inhaber; erst danach TestFlight
    erneut. Bildschirmfotos der Bernstein-Fassung per workflow_dispatch gestartet (teile=1) → in docs/screenshots/ prüfen.
000. (Teil 3, ab 04:35) CI 49452340201 (Bernstein, e2caeba7) läuft – Ergebnis prüfen; Fotos 49451573489 (Lavendel) abgebrochen, danach TestFlight + Fotos neu;
    Fotos gegen Standard prüfen (Bernstein nur Fläche, Schrift lesbar; Kern-Knöpfe/Toolbar-Tönung prüfen); Entwurfs-Frage
    koordination/projektseite/fragen/schlaf-entwuerfe-v2.json mit Bildern aus entwuerfe/astra-v3/ (vorab freigegeben); Tagebuch-Feinschliff (linksbündig).
00. (Teil 3, erledigt bis auf Fotos) Zuerst: Läufe TestFlight/Bildschirmfotos prüfen (bei „cancelled ohne Rechner“: erneut per workflow_dispatch). Fotos in
    docs/screenshots/ ansehen und gegen DESIGN_STANDARD prüfen (hell, Lavendelblau, keine Serifen). Dann frage-design-tintono-3.md lesen:
    Akzent-Urteil, Astra-Entwürfe (HTML rendern → entwuerfe/astra-v3/), Blindtest mit Claude-Unter-Agent nach Standard §4, Platz 1 einbauen,
    Symbol (Lavendelblau) wählen und AppIcon ersetzen (icon_motif.py), Entwurfs-Frage fragen/schlaf-entwuerfe-v2.json (vorab freigegeben).
    Offen außerdem: Abo-Zustände (Preis/Verlängerung) in „Ich“, docs/nachtbuch/ → Tintono (privacy/support), Store-Texte 8 Sprachen.
0a. NAME GEWÄHLT: **Tintono** (marke/ergebnis.md), Anzeigename + Texte umgestellt; App-Symbol (Lavendelblau) mit Astra-Ergebnis frage-design-tintono-3 abstimmen.
    Astra-Entwürfe nach Design-Standard + Blindtest abholen (frage-design-tintono-3.md auf cznay1), vergleichen, Platz 1 einbauen.
0. Astra-Ergebnisse frage-name-nachtbuch-1.md und frage-design-nachtbuch-2.md (cznay1) abholen. Name: Runde 2 = beide Listen blind
   gemeinsam bewerten (Auftrag mit beiden Listen ohne Herkunft), dann Name übernehmen, Symbol (Claude ≥ 3 SVG + Astra), danach Stil prüfen.
   Prüflauf/TestFlight: sobald CI grün, TestFlight + Bildschirmfotos per workflow_dispatch (app=SchlafTagebuch).
1. Ergebnis docs/qualitaet/gegenlesen/frage-design-nachtbuch-2.md (cznay1) lesen; bei Einigung Platz 1 (voraussichtlich Stil 6
   „Nachtdruck“) sofort in Palette.swift + Views einbauen, abstimmung.md schreiben; sonst Runde 3. Prüflauf/TestFlight im Blick behalten.
   (Alt:) Astra-Ergebnis frage-design-nachtbuch-1.md (cznay1) lesen, Astra-HTML zu Bildern (entwuerfe/astra/), alle Entwürfe bewerten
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
