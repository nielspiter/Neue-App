# Übergabe Fangbuch (Bau-Chat) · Stand 14.12.2026

Zuständig seit 14.12.2026 ca. 16:20 Wien: **Konto 2** (ab ~16:20 Chat „Fangbuch (Teil 2)“, ab 14.12. ~21:30 Wien „Fangbuch (Teil 3)“) (koordination/start-konto2/fangbuch.md, bis Mi 16.12. 9:00 Wien), davor ab ca. 14:00 Konto 1; davor Konto 2 (Chat „1 App-Programmierung › Fangbuch (Konto 2)“), übernommen von Konto 1
(Anweisung des Inhabers 14.12. 01:50, `koordination/SOLL.md` auf cznay1). Konto 1 hatte kein „ÜBERGEBEN“ gemeldet.

Auftrag: Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md` auf `claude/project-thread-cznay1`). Arbeitszweig `claude/fangbuch-leitbild`,
abgezweigt vom Sammelzweig `claude/project-thread-hebc7k`. Commits nur mit `[skip ci]`; ein Prüflauf erst für die fertige Testversion.

## STAND 28.12. (Zweig `claude/funktion-fangbuch`)
- Auswertung startet nach dem ersten Foto (3 Tipper bis gespeichert); „Von Hand eintragen“ auf der Fehlerseite mit demselben Foto
  (`ManualStart`, Tests in `Tests/AblaufTests.swift`). Nicht übersetzt (kein Swift in der Sitzung), kein Prüflauf, am Gerät ungeprüft.

## STAND 22.12. (Zugang 2) – hier anfangen
- Funktionen P1–P6, P8 und Design D1–D5 umgesetzt (Tests: `Tests/LeitbildTests.swift`). P7 (Karte der eigenen Fangplätze) wartet auf den Inhaber.
- **Kein Tabellenwert ist belegt** (nur Auszüge aus Suchtreffern gelesen): `proofs` ist überall leer, darum kein Grün, kein Prüfdatum, keine
  Erinnerung und kein Schalter dafür (`Tests/LieferstandTests.swift`). Der Grün-Weg läuft in Tests über `Tests/ProvenTables.swift`.
- Regel-Tabellen: welche Zeilen am Original noch zu bestätigen sind, steht in `APP.md`, „Stand der Prüfung“.
- Am Gerät ungeprüft: Kamera, Ausfahren und Tippen des Maßbands, Mitteilungen, Dateifenster, Wetter.

## STAND 16.12. (Konto 1, Besitzer seit 11:00 Wien)
- Faire Obergrenze `Sources/FairCap.swift` (Abo 25/Tag, 150/Monat; Testwoche 10/Tag, 30 gesamt; Hinweis ab 20/8), Bezahlseite ehrlich
  („bis 25/Tag“, Ampel „✓“ / „ohne Grenze“), Grenze erreicht → ruhiges Blatt mit „Ohne Foto eintragen“. Tests `Tests/FairCapTests.swift`.
  Prüflauf grün 49784187674; Testversion 6 TestFlight-Lauf 49790099241.
- Fotolauf 49799332116 (16.12., Testversion 6): Bezahlseite zeigt die Grenze richtig („bis zu 25 Fänge am Tag und 150 im Monat“). `1-begruessung` zeigt nur den Home-Bildschirm (erstes Foto des Laufs, Kaltstart des Simulators; im Lauf davor und bei `1-fragebogen-region` mit gleichem Start in Ordnung) → beim nächsten Fotolauf nur prüfen.
- Nächste Schritte: Messlatte-Prüfung (docs/MESSLATTE.md auf cznay1, Freigaberegel Nr. 11) als Liste in `FREIGABE.md`; Store-Bilder je Sprache
  aus dem nächsten Fotolauf; Prüfhinweise für Apple um die Grenze ergänzen (STORE.md). Offen beim Inhaber: Name Finmetra (Markenprüfung HUERDEN.md), Preis.

## STAND TEIL 5 (15.12. ~03:50 Wien, Teil 5 läuft) – hier anfangen
- Feinschliff 1–5 GEBAUT (nicht kompiliert bis Prüflauf): `LengthBar` (FangComponents) in jeder Fangzeile; `DayLine` auf Heute (WaterView);
  caption/caption2 → footnote, label(10/11) → 12/13; `CatchResultView.asksForMeasure` (measure/borderline → Hauptknopf „Messwert eintragen“,
  neuer Text `result.measure.primary`), Schicksal (Zurückgesetzt/Entnommen) in der Zeile unter dem Knopf. Rekord-Karte gab es auf Heute schon nicht mehr.
- Prüflauf 49479258146 **grün** (2b7d161b). Testversion 5 (Gewässer-Seite, Knopf-Abstand): TestFlight-Lauf 49480218198; danach startet automatisch ein Fotolauf (Ergebnis ansehen: Heute-Knopf frei? Gewässer-Satz neu?).
- Fotos 15.12. (Lauf 49453804941, Stand b1218aa6) angesehen: Längenbalken, Tageslinie, „Messwert eintragen“ + „Ammersee · Zurückgesetzt“ wirken wie geplant. Fehler (auch alt): runder Fang-Knopf der Menüleiste verdeckte „Fang eintragen“ auf Heute → `FangStyle.dockOverhang` (30 pt) als Abstand. Nächste Fotos nach diesem Prüflauf.
- Katalog-Abgleich (BILDSCHIRME.md, cznay1, 40 Bildschirme/10 Wege): fehlend und passend waren W7 BiteGuide und W5 Route → gebaut in `WatersView` (`WaterGuide`: bester Köder je Art am Gewässer, Route in Apple Karten aus gerundeten Fangorten), Test `testWaterGuide`. Falschen Text „fragt nie nach deinem Standort“ (waters.footer) ehrlich ersetzt. Rest des Katalogs (Feed, Gruppen, Karte mit fremden Fängen, Shop) bewusst nicht: keine Gemeinschaft, nur lokal.
- Prüflauf 49446935196 **grün** (d2bef469). Testversion 4 (Finmetra, Messbrett + Feinschliff): TestFlight-Lauf 49451000524 **erfolgreich**. Fotolauf 49453804941 (Fotos landen in docs/screenshots/ auf diesem Zweig) → danach Fotos ansehen und gegen Feinschliff prüfen.

## STAND FÜR TEIL 5 (15.12. ~03:40 Wien, von Teil 4) – hier anfangen
- Name **Finmetra** + Symbol (Fisch im Messbrett, Petrol) eingebaut (marke/NAME.md). Hürde Markenprüfung in koordination/HUERDEN.md.
- Design-Standard 23:25 ERLEDIGT: Platz 1 „Messbrett mit Tusche-Ruhe“ (entwuerfe/v4/abstimmung.md: blind Claude + Astra, Tusche 80, Messbrett 79, Peilmaß 69, Seenebel 66).
  Eingebaut in `Sources/Style/FangStyle.swift` + `FangComponents.swift` (Namen paper/ink/chartreuse bleiben als Aliase), Prüflauf **49438114857 grün** (75411756; auch Befund 2c erledigt).
  Entwurfs-Frage cznay1 `koordination/projektseite/fragen/fangbuch-entwuerfe-v2.json` (status offen, vorab freigegeben).
- NÄCHSTER SCHRITT Feinschliff (beide Prüfer):
  1. Fangliste (LogView/CatchTableRow) ohne Karten, nur Haarlinien; Artfilter als unterstrichene Wörter statt Pillen; Längenbalken je Zeile mit Mindestmaß-Strich.
  2. Heute (WaterView): große Rekord-/Längste-Fang-Karte weg, kompakte Tageslinie (Fangzeitpunkte + Beißfenster als Petrol-Strich, 24 h).
  3. Kleine Nebentexte kräftiger (mind. footnote, `sub` #6B7280 hat 4,8:1 – Größe prüfen).
  4. Fang-Ergebnis: bei „measure/borderline“ Hauptknopf „Messwert eintragen“ (prüfen, ob schon so), Messintervall mit beschrifteter Mindestmaß-Linie (MeasureBoard).
  5. „Zurückgesetzt / Entnommen“ vor dem Speichern sichtbar (prüfen).
  Danach Prüflauf ohne [skip ci], dann Testversion (testflight.yml, Lauf ist durch Startauftrag gedeckt) und neue Fotos.
- Einwand Astra „Fangbuch in die Menüleiste“: Menü kommt aus Leitbild (Heute · Gewässer · Fang · Beißzeit · Ich); als Frage/Annahme notieren, nicht ohne Abwägung ändern.
- Videos: Bremse 250 $; BILDSCHIRME.md aus vorhandenen 21 Videos + Internet selbst schreiben (noch offen).

## STAND TEIL 4 (14.12. ~23:45 Wien, Teil 4 läuft) – hier anfangen
- Name FERTIG: **Finmetra** (marke/NAME.md „Ergebnis Runde 2“), Symbol S4 umgefärbt `marke/logo/finmetra-symbol.svg` → `AppIcon/icon.png`.
  Eingebaut: project.yml, InfoPlist.strings 8 Sprachen, Recipe `displayName`, App-Texte (DE: nur wo die App spricht), STORE.md. Kauf-Kennungen bleiben.
  Hürde Markenprüfung in koordination/HUERDEN.md (cznay1).
- Grundstil Messbrett (v4 A) VORLÄUFIG eingebaut (3b11a001, **nicht kompiliert**): `FangStyle` weiß/Petrol/SF Pro (alte Namen paper/ink/chartreuse
  bleiben als Aliase: chartreuse = Petrol-Fläche #0A7F8A, neu `petrol`, `petrolSoft`), Ecken 10/16/20, Linien 1 pt; Knöpfe als Pille;
  `VerdictStamp` = Pille mit Ampelpunkt (keine Drehung); Großbuchstaben/Sperrung überall entfernt; Schonzeit-Band als leise Fläche;
  Schriften (Sofia/Atkinson) und `UIAppFonts` entfernt. Kern-Theme: Akzent Petrol, capsule, semibold.
- Design: Astra-Entwürfe da (`entwuerfe/v4/astra/`, 14 Bilder). Claude blind: S3 Tusche 40, S4 Messbrett 38, S1 33, Astra 33 (`entwuerfe/v4/abstimmung.md`). Astra blind angefragt (`frage-prio-design-fangbuch-blind-3`). Danach Summe bilden, Platz 1 (vermutlich „Tusche + Petrol“ mit Elementen aus Messbrett/Peilmaß) bauen, Frage fangbuch-entwuerfe-v2.json.
  HTML nach `entwuerfe/v4/astra/` rendern (werkzeug/shot.js), Blindtest Claude-Unter-Agent + Astra (DESIGN_STANDARD §4), Platz 1 bauen,
  Frage `koordination/projektseite/fragen/fangbuch-entwuerfe-v2.json`. Dann EIN Prüflauf ohne [skip ci] (bricht 49385033035 ab und testet alles zusammen).
- Prüflauf 49385033035 (Befund 2c): Bau ok, 1 Test rot (testUncertainCatchNeverLooksSureDownstream erwartete den gespeicherten Namen statt `speciesName`) → Test korrigiert, neuer Prüflauf mit dem neuen Grundstil.

## STAND FÜR TEIL 4 (14.12. ~23:45 Wien, von Teil 3) – hier anfangen
- NEU und vorrangig: Projektstandard Design (cznay1 koordination/DESIGN_STANDARD.md, auftraege 23:05/23:25): ALLES leicht/hell wie Cal AI neu,
  „Chartreuse und Tusche“ (Stempel, Papier, dunkle Bänder) ist jetzt VERBOTEN. Akzent Fangbuch = Petrol-Türkis #0E9AA7 (STILREGISTER reserviert).
  - Claude FERTIG: `entwuerfe/v4/` (index.html, bilder/{a,b,c}-{1..5}.jpg, README.md, werkzeug/): A Messbrett (Weiß, Petrol #0E9AA7, Manrope, Längenskala + 24-h-Streifen) = Claude-Empfehlung, B Seenebel (Beißzeit-Ring, Schonzeit-Band), C Tusche (Schwarz + Petrol-Spur, Sätze statt Kästen). Alte Entwürfe in `entwuerfe/alt/`.
  - Astra: `frage-prio-design-fangbuch-entwurf-2` (cznay1, Auftrag eingabe/design-fangbuch-entwurf-2-auftrag.md); alte Zeilen 1a/1b/1c/entwurf-1 zurückgezogen.
  - Danach: Astra-HTML nach `entwuerfe/v4/astra/` rendern, Blindtest (Claude-Unter-Agent + Astra, Fragen DESIGN_STANDARD §4), Rangliste, Platz 1 bauen
    (`Sources/Style/FangStyle.swift` + `FangComponents.swift` umstellen: SF Pro, weiß, Petrol, feine Karten; Stempel/Messbrett-Leiste/Strichliste entschärfen),
    Entwurfs-Frage `koordination/projektseite/fragen/fangbuch-entwuerfe-v2.json` (Format: LIESMICH.md „Fragen mit Entwürfen“).
- Name: Astra R1 Pescala; Claude blind R2 Pescanota 25 / Finmetra 24 / Pescala 24, Symbol S4 = a4-pescala-anschlag (Farben dann auf Petrol umstellen).
  Astra R2 `frage-name-fangbuch-2` läuft vorrangig → Ergebnis `docs/qualitaet/gegenlesen/frage-name-fangbuch-2.md`; dann Namen festlegen
  (CFBundleDisplayName in project.yml, Store-Texte STORE.md 8 Sprachen, Symbol über scripts/make_icon.py), Markenprüfung als Hürde in koordination/HUERDEN.md.
- Prüflauf 49385033035 (Befund 2c, 7492cbbe): Mac-Job zweimal ohne freien Mac abgebrochen (GitHub-Kapazität, betrifft alle Apps), 22:10 UTC erneut angestoßen.
  Prüfen: `gh api repos/nielspiter/Neue-App/actions/runs/49385033035/jobs`. Grün → Befund 2c in VERLAUF als erledigt.
- Videos: Bremse 250 $ (auftraege 23:10): keine neuen Videos; Fangbuch hat 21 → Lücke kostenlos per Internet-Recherche + Bildschirm-Katalog aus vorhandenen
  21 Videos selbst schreiben (docs/leitbild/videos/Fangbuch/BILDSCHIRME.md auf cznay1 bzw. Apps/Fangbuch/BILDSCHIRME.md), dann Nachbesserung.
- Neue Grundregeln: koordination/WUENSCHE_INHABER.md jede Runde lesen; qa/frei_llm.py als kostenlose Hilfe.

## STAND FÜR TEIL 3 (14.12. ~21:30 Wien, von Teil 2) – hier anfangen
- Gebaut und grün: Aussehen Platz 1 v3 „Chartreuse und Tusche“ (8a940da6, Prüflauf 49329268587, 44 Tests). Testversion 3 auf TestFlight
  (Lauf 49334042822 erfolgreich). Fotolauf 49334047186 abgebrochen; Konto 1 hat danach Fotos `docs/screenshots/Fangbuch-11-*.jpg` gemacht (Befund 2c unten).
- Astra: 5 Fangbuch-Zeilen in docs/qualitaet/gegenlesen/anfrage.txt (cznay1) warten: `frage-design-fangbuch-1a/1b/1c` (Bewertung v3, blind),
  `frage-design-fangbuch-entwurf-1` (Astras eigene Entwürfe), `frage-name-fangbuch-1` (Name + Symbol). Ergebnisse kommen als
  docs/qualitaet/gegenlesen/<zeile>.md. Läufe nie parallel; nur wenn kein „Konzept-Gegenlesen“-Lauf läuft, per
  `gh api -X POST repos/nielspiter/Neue-App/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1` starten (auftraege.md 20:20).
  Nach Ergebnis: Zeile mit „# erledigt:“ auskommentieren, Astra-HTML nach `entwuerfe/astra/` rendern, Runde 2 (alle Entwürfe blind, Claude-Unter-Agent + Astra),
  `entwuerfe/abstimmung.md`, Platz 1 sofort bauen.
- Name: Fangbuch fällt durch (19:50). Claude: Catchmark / Piscato / Mesura (`marke/NAME.md`), Symbole `marke/logo/` (c1 Empfehlung; c3 Widerhaken falsch herum).
- NEU (auftraege 19:50 „Vollgas“ + SOLL 23:40): Videos Variante C (45+15+15) in docs/leitbild/videos/Fangbuch/ (cznay1) lesen, Bildschirm-Katalog,
  danach Nachbesserung Funktionen/Bedienwege/Design/Name/Logo mit Astra; Freigabe-Sperre bis Variante C + Katalog + Astra-Abstimmung.
- Teil 3 (14.12. ~21:45 Wien): Befund 2c gebaut (7492cbbe): `Catch.speciesName` (bekannte Art immer über die Kennung in der App-Sprache,
  sonst gespeicherter Text), Gruppen/Rekorde/Köder/Gewässer/Detail nutzen ihn; Einzahl/Mehrzahl über `schlüssel.one`/`.few` in `Localizable.strings` (`Plural`, keine `.stringsdict`)
  (8 Sprachen, Polnisch mit few/many; Grundtexte bleiben in .strings), Test `testPluralsAndSpeciesLanguage`. Prüflauf 49385033035 (Ergebnis siehe VERLAUF).
  Offen dazu: KI-Antwort (Merkmale, Messhinweis) kommt in der iPhone-Sprache des Kerns, `DemoCatch.json` nur deutsch – Kern nicht änderbar, bleibt Hinweis.
- Videos: 21 ausgewertet; Nr. 2/3 (Fishangler/FishVerify) und Aufstockung auf 45 sucht der Video-Chat selbst (docs/leitbild/videos/UEBERGABE.md Z. 33/85).
  BILDSCHIRME.md für Fangbuch entsteht dort bei 45 Videos; bis dahin keine Nachbesserungsrunde.
- Astra: Name Runde 1 da (Pescala, `marke/NAME.md`); Runde 2 blind angefragt (`frage-name-fangbuch-2`, läuft automatisch vorrangig). Claude blind: Pescanota 25, Finmetra 24, Pescala 24; Symbol S4 = a4-pescala-anschlag (Schlüssel `runde2/schluessel.json`). Danach Namen festlegen und einbauen (Anzeigename, Store-Texte, Symbol). Design-Zeilen 1a–1c und Entwurf-1 noch offen.
- Prüflauf 49385033035: Mac-Job wegen GitHub-Kapazität abgebrochen, neu angestoßen (rerun-failed-jobs), wartet in der Schlange.
- Zwei Wecker zeigten auf Teil 2 (trig_016HAURp5UuJibz51EWR84VB, trig_01TW9iX6ysQE4ouGd4iQcXJb) – beide abgeschaltet; neuer Wecker „Wecker › Fangbuch (Teil 3)“.

## Erledigt
- Schritt 1–2: `LEITBILD.md` (Fishbrain, Abgleich ALLE ANGELN; App Store und Hilfe-Seiten waren in der Sitzung gesperrt → Teile „vermutet“).
- Schritt 3–4: Entwürfe `entwuerfe/` (Satz A eigener Chat, Satz B zweites Modell, Platz 1–4 je Bildschirm). Die Steuerung hat die
  Seite als Artefakt veröffentlicht: https://claude.ai/artifact/CoWm8N6rVBrknyTmrjRSYR. Wahl des Inhabers steht aus.
- Steuerung 14.12.: bis zur Wahl mit Platz 1 weiterbauen. Gebaut (offline geprüft: kernimport 0, check_strings OK; quellwaechter meldet
  2 Treffer, die auch auf dem Sammelzweig kommen: das Werkzeug erwartet „.reanalyze“ aus Wiederwert, Fangbuch hat diesen Wächter nicht):
  - Menü Heute · Gewässer · [Fang] · Beißzeit · Ich über die Kern-Leiste `.dock` (`Recipe.swift`, `RootView.swift`).
  - Neu `Views/WatersView.swift` (Gewässer-Liste, `CatchInsights.waterStats`, getestet) und `Views/BiteView.swift` (Beißzeit + Kalender;
    `BiteSection` aus den Rekorden herausgelöst, dort weiter benutzt).
  - `LogView`/`RecordsView` mit `embedded`, geöffnet aus „Ich“ (`ProfileScreen`, Navigationspfad). Bildschirmfoto-Kennungen
    `log|records|profile` → „Ich“ (`ScreenshotSupport.tabID`, `startLink`); neue Bilder `3-gewaesser`, `3-beisszeit`.

- 14.12. (Konto 2) Aussehen nach Platz 1 gebaut, offline geprüft (kernimport 0, check_strings OK, quellwaechter wie bisher 2 bekannte
  Treffer), **nicht kompiliert, kein Prüflauf**:
  - Start-A1 (`WaterView`): Datum, Knopf „Fang eintragen“ ganz oben (+ „ohne Foto“ und Gratis-Zähler), Am-Wasser-Zeile mit „Ändern“
    (Gewässer + Köder), Karte „Schonzeit heute · <Land>“ aus der geprüften Tabelle (`SeasonToday`, getestet; führt zum Kalender),
    letzte Fänge mit Ampel-Wort (`CatchRow(showsDecision:)`), darunter heutige Bilanz, Saisonziele, Tipp.
  - Fang-B2 (`CatchResultView`): Urteil oben, dann „1 · Art“, „2 · Länge“ (Messbrett + Selbst messen), „3 · Eintrag“; Foto flacher.
  - Fangbuch-A1 (`LogView`): Suche (`CatchInsights.search`, getestet), Filterreihe „Alle 41 · Hecht 9 …“ statt Menü,
    Tageszeile „Sonntag, 13. Dezember · Ammersee“. Tage ohne Fang fehlen (die App speichert keine Angeltage ohne Fang).
  - Statistik-B1 (`RecordsView`, Titel „Statistik“): drei Zahlen oben, Rekorde je Art mit Längenbalken (Schätzungen blass),
    Köder, Beißzeit mit Monaten.
  - Profil-A1 (`ProfileScreen`): Kopf „Dein Fangbuch · 41 Fänge · 9 Arten · seit Mai 2026“ (getestet), Gruppen Regeln (Region,
    Kalender, Erinnerung, Vereinsregeln), Fangbuch (Fangbuch, Statistik, Fangliste teilen, Abzeichen x von y), dann Zielfische,
    Köder und der Konto-Block des Kerns (`appSectionFirst: true`).
  - Leiste-A1 nicht umgesetzt: die Leiste kommt aus dem Kern (`.dock`); Goldrand am Plus hieße Kern ändern (für App-Zweige verboten).
- 14.12. Aussehen „Platz 1 v3“ (Grundstil „Chartreuse und Tusche“, `entwuerfe/alt/auswahl-v3.html`, Bilder `bilder/v3/*-2.jpg`):
  - Stil-Werte zentral in `Sources/Style/FangStyle.swift` (Farben hell/dunkel, Ampel, Schriften, Linien, Ecken 2–4 pt);
    Bausteine in `Sources/Style/FangComponents.swift`: Messbrett-Leiste `FangRuler`, `FangTitle`, `FangLabel`, Chartreuse-Knopf
    `FangPrimaryButtonStyle`, `VerdictStamp` (Stempel-Urteil), `SeasonBand` + `SeasonBandMath` (Schonzeit-Band, getestet),
    `TallyMarks` (Strichliste, getestet), Fangliste `CatchTableHeader`/`CatchTableRow` (getestet: `CatchTable`).
  - Schriften in `Resources/Fonts` (SIL OFL, Lizenztexte daneben): Sofia Sans Condensed 700/800 (feste Schnitte, mit fontTools
    aus der variablen Datei von google/fonts erzeugt, PostScript `SofiaSansCondensed-Bold`/`-ExtraBold`) und Atkinson Hyperlegible
    Regular/Bold; `UIAppFonts` in `project.yml`. Fehlt eine Schrift, nimmt `FangStyle` die Systemschrift. Der Kern-`Theme` kennt nur
    `Font.Design`, deshalb eigene Schriften nur in den App-Ansichten; Kern-Akzent = Tusche (Chartreuse als Schrift wäre unlesbar).
  - Heute (Datum groß, Gewässer/Köder, Schonzeit-Band, heutige Fangliste als Tabelle, Chartreuse-Knopf unten), Fang (Foto mit
    Stempel, Art groß, Spanne + Messbrett 30–70, Nachmessen/Art ändern), Gewässer, Fangbuch (Tabelle nach Monat/Tag, Wischen löscht),
    Statistik (Satz mit großen Zahlen, Balken, Strichliste, 24-h-Bild), Beißzeit (24-h-Bild, beste Fenster `bestWindows`,
    Schonzeit-Tabelle), Ich (Kopf „41 Fänge“). Neue Texte in allen 8 Sprachen.
- Projektseite (`koordination/PROJEKTSEITEN.md`): Konto 2 kann die Datenablage von Konto 1 nicht lesen („no such artifact or no
  access“). Antworten des Inhabers zum Fangbuch daher nur über die Meldungsdatei bzw. die Steuerung von Konto 1.

- 14.12. (Konto 1, Chat „1 App-Programmierung › Fangbuch“, Startauftrag koordination/start/fangbuch.md):
  - Sprachauswahl im Profil („Wie das iPhone“ + DE, EN, FR, ES, IT, PT, NL, PL), sofort wirksam (`Sources/L10n.swift`, Typ
    `FangLanguage` – der Kern hat selbst ein `AppLanguage`, gleicher Name gibt Kompilierfehler). Texte in allen 8 Sprachen.
  - `scripts/aktive_apps.txt` auf diesem Zweig um Fangbuch ergänzt, sonst baut die CI die App nicht.
  - Prüflauf grün (4. Lauf): https://github.com/nielspiter/Neue-App/actions/runs/49302502616 (Fehler davor: Namensgleichheit,
    ein Test erwartete Zander in Bayern am 1.3. offen – Tabelle sagt 15.2.–30.4. geschont, Test korrigiert).
  - TestFlight-Upload gestartet: https://github.com/nielspiter/Neue-App/actions/runs/49306274429
  - Testversion 1 auf TestFlight (Platz-1-Aussehen, Oliv): https://github.com/nielspiter/Neue-App/actions/runs/49306274429
  - Neue Entwurfsseite `entwuerfe/auswahl.html` (Auftrag 15:00): 5 Grunddesigns, 7 Bildschirme × 5 Varianten (Variante 1 =
    Nachzeichnung Fishbrain). Empfehlung je Bildschirm = bereits gebaute Variante; Grunddesign-Empfehlung „Seeblau und Signalorange“.
  - Grunddesign gebaut (`Recipe.swift` Theme, `AccentColor`, App-Symbol über `icon_motif.py` + `scripts/make_icon.py`
    „#2A63F0“ „#1238A8“). Prüflauf grün: https://github.com/nielspiter/Neue-App/actions/runs/49308088129
  - Testversion 2 (neues Grunddesign) zu TestFlight: https://github.com/nielspiter/Neue-App/actions/runs/49309863113
  - Frage an den Inhaber: koordination/projektseite/fragen/fangbuch-grunddesign.json (bis dahin Empfehlung).
  - Abweichung der Seite vom Bau: Fangbuch-Liste zeigt „Tage ohne Fang“ – die App speichert keine Angeltage ohne Fang (offen).

- 14.12. ca. 16:15 Wien: Store-Texte 8 Sprachen (`STORE.md`), Datenschutz-/Hilfeseite 8 Sprachen (Wetter/Standort über WeatherKit jetzt
  ehrlich genannt – vorher fehlte es), Bildschirmfotos je Sprache in `screenshots.txt`, Fotolauf gestartet
  (https://github.com/nielspiter/Neue-App/actions/runs/49311404075), Testversion 2 lädt noch (…/49309863113).
  Lastverteilung 18:05: Konto 1 sparsam, ein Schritt je Wecker; Konto 2 darf jederzeit übernehmen (dann hier „ÜBERNOMMEN“ eintragen).

## Offen (nächste Schritte, in dieser Reihenfolge)
1. Testversion 2 ist auf TestFlight (Lauf 49309863113 erfolgreich, 15:12 UTC). Fotolauf 49311404075 wartet seit 14:52 UTC in der
   Warteschlange (vermutlich kein freier Mac-Läufer/Budget) – Ergebnis prüfen, wenn er läuft (Fotos in docs/screenshots/, Sprachen sichtbar?).
2. Design-Abstimmung mit Astra (SOLL.md 17:45, 18:15). Stand 14.12. ~16:45 Wien (Konto 2, Teil 2):
   - Selbstprüfung: v2 (`auswahl.html`) fiel bei „Kein KI-Look“ durch (Karten, Symbol-Quadrate, Kacheln, Systemschrift, Blau ≈ Fishbrain;
     sichtbarer Abstand nur 2/6). Neu: **`entwuerfe/alt/auswahl-v3.html`**, Bilder `entwuerfe/bilder/v3/`, Render `node entwuerfe/shot-v3.js <html> <ordner>`,
     Erzeuger-Skripte `Apps/Fangbuch/werkzeug/gen_v3*.py` (Pfade darin ggf. anpassen). v2 bleibt erhalten.
   - Platz 1 (Claude): Grundstil „Chartreuse und Tusche“ (#F1F2EF, Tusche #121416, Chartreuse #C9E22C; Sofia Sans Condensed / Atkinson Hyperlegible;
     Linien statt Schatten), auf allen 7 Bildschirmen Variante 2. Markenzeichen: Messbrett-Leiste, Fangliste als Tabelle, Stempel-Urteil,
     Schonzeit-Band. Punkte und Abstand: `entwuerfe/bewertung.md`. Stilregister (cznay1) eingetragen.
   - Astra Runde 1 angefragt (cznay1 76a9cb08): Zeilen `frage-design-fangbuch-1a/1b/1c` in docs/qualitaet/gegenlesen/anfrage.txt,
     Aufträge `eingabe/design-fangbuch-auftrag-{a,b,c}.md`, Bilder `eingabe/fangbuch/`. Vor uns ca. 20 Zeilen anderer Apps, je Lauf nur 8 →
     kann Stunden dauern. Ergebnis: docs/qualitaet/gegenlesen/frage-design-fangbuch-1{a,b,c}.md. Danach: Zeilen mit „# erledigt:“ auskommentieren,
     `entwuerfe/abstimmung.md` schreiben, bei Abweichung Stellungnahme (Runde 2, bis 3).
   - Astra-Entwürfe (SOLL.md 18:35) angefragt: Zeile `frage-design-fangbuch-entwurf-1` (Auftrag `eingabe/design-fangbuch-entwurf-auftrag.md`, Soll,
     Fishbrain-Graustufen `eingabe/design-fangbuch/m-1..7`). Ergebnis-HTML rendern → `entwuerfe/astra/`, dann Runde 2: alle Entwürfe (v3 + Astra) blind
     von Claude-Unter-Agent und Astra bewerten lassen, bis 3 Runden, Platz 1 sofort bauen. Kostenrahmen jetzt 60 $ gesamt.
   - Parallel (Vorab-Zusage 18:15 A): Platz 1 v3 bauen – eigene Schriften (OFL, ins App-Bundle, Info.plist UIAppFonts über project.yml),
     Theme-Werte in `Recipe.swift`, Start als Fangliste-Tabelle, Messbrett-Leiste, Stempel, Schonzeit-Band. Kern nicht ändern (Leiste = `.dock`, nur Farben).
2b. Marke (SOLL.md 19:40/19:50): „Fangbuch“ fällt als deutscher Name durch. Claude-Vorschläge in `marke/NAME.md` (Platz 1 Catchmark, 2 Piscato, 3 Mesura;
   Prüfung App Store/Marken aus der Sitzung gesperrt → vor Veröffentlichung HUERDEN.md). Astra angefragt: `frage-name-fangbuch-1` (cznay1). Danach: blind
   gemeinsam bewerten (bis 3 Runden), Name übernehmen (Anzeigename, Store-Texte, Symbol), Logo-Entwürfe nach `marke/logo/`, Grundstil auf Markenidee prüfen.
   Platz 1 v3 ist gebaut (8a940da6, Prüflauf grün 49329268587); Testversion 3 TestFlight-Lauf 49334042822, Fotolauf 49334047186.
2c. Befund Konto 1 (14.12. 21:15 Wien, Fotos `docs/screenshots/Fangbuch-11-*.jpg` vom Fotolauf 19:13 UTC): Sprachauswahl wirkt, aber
   (a) Artnamen bleiben deutsch („Flussbarsch“, „HECHT“), weil `Catch.species` den Text speichert, der beim Eintragen galt, und die KI-Antwort
   in der Sprache des Kerns (`PhotoCore.AppLanguage.current` = iPhone-Sprache, nicht die App-Wahl) kommt. Vorschlag: Anzeige über
   `FishSpecies(rawValue: speciesID)?.title` wenn bekannt (sonst gespeicherter Text), Rekorde/Gruppen nach `speciesID` statt Text;
   Merkmale und Messhinweis der Demo-Antwort (`DemoCatch.json`) sind ebenfalls nur deutsch. (b) Französisch „1 prises · 0 gardées“:
   Einzahl/Mehrzahl fehlt (auch in den anderen Sprachen prüfen; Plural über .stringsdict oder Form „Prises : %d“).
3. (erledigt 16.12.) Bezahlseite: faire Obergrenze `FairCap` statt „∞“ (Abo 25/Tag, 150/Monat; Test 10/Tag, 30 gesamt). Offen: Name/Marke, Preis (Inhaber).
4. Freigabe nach Messlatte, Einreichen nur mit Ja des Inhabers.
