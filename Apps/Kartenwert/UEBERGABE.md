# Kartenwert – Übergabe (Stand 14.12.2026 ca. 17:50 Wien, Konto 2 Teil 3, Übernahme bis Mi 16.12. 9:00 Wien)

> **Stand 28.12.2026 (Zweig `claude/funktion-kartenwert`):** Nach „Los geht’s“ kommt ohne Fragen die Kamera; „Marktpreis nachsehen“ findet
> Pokémon-Karten auch mit dem Namen in der App-Sprache, zeigt mehrere Treffer zur Auswahl und legt die Karte ohne Foto in die Sammlung
> (Zustand „nicht angegeben“). Nicht übersetzt, kein Prüflauf; die Suche bei TCGdex ist nur mit nachgestellten Antworten getestet.
> Offen: sofort nach dem ersten Foto auswerten. Dafür muss `faceControls` in `CaptureView.swift` (Kern) „Weitere Fotos“ und das Textfeld schon vor dem ersten Foto zeigen.

> **Stand 24.12.2026 (gilt vor allem Älteren in dieser Datei):** App vollständig überarbeitet (Ablauf, Preise, Aussehen, Texte in 8 Sprachen, Tests); noch nicht gebaut, weil hier kein Mac ist.
> Preise gibt es nur noch als Marktpreis mit Quelle, Datum und Link oder als eigene Eingabe mit Datum, sonst „Preis unbekannt“.
> KI-Spannen, Urteil-Stempel, Neubewertung nach Korrektur und Zustands-Faktoren sind entfernt. Verbindlich sind `APP.md` (Preisregel,
> Abstand zu Wiederwert, Fundwert, Habgut, Datenblatt) und `STORE.md`.

**Konto 1 = Besitzer ab 16.12. 11:00 Wien (Auftrag „PAUSE BEENDET“), Stand 16.12. ca. 13:00 Wien – START HIER:**
- TestFlight 49783483259 grün (Stand 92ee1eb1, noch rot).
- **Akzent Kobaltblau #2F5BEA** statt Rot (Design-Standard; Annahme in entscheidungen/kartenwert.md, Stilregister), App-Symbol blau
  (`marke/astra/logo-a-valtago-kobalt.svg` → `AppIcon/icon.png`), Commit 54e2bdf7. Prüflauf 49783708498: App-Bau bekam 33 min keinen Mac-Rechner
  und wurde abgebrochen → neu gestartet (rerun). Bei Grün: TestFlight.
- Astra weiter **ohne Guthaben** (HTTP 429, Lauf 49783731176, 16.12.). Astra-Runde für Design/Akzent nachholen, sobald Guthaben da ist.
- Erledigt: Nachbau `entwuerfe/v2/ist3/` (Kobalt), Claude-Blindtest Runde 3 (`blindtest-claude-3.md`, 61/100, 0/8). Verbesserungen eingebaut
  (Commit 914451be: ein Vorbehalt je Bildschirm `KWCaveat`, Urteil nur einmal `VerdictLine`, Preis 44 pt unter dem Namen, runder schwarzer Kamera-Knopf
  56 pt in `KWShell`, Hauptknöpfe #111317, Akzent **#3B4CF5** sparsam, Wertband-Balken weg, Diagramm-Achse ab 0, Gewinne grün #12A150).
  Prüflauf 49793040008 **grün** (nach zwei Abbrüchen mangels Mac-Rechner). TestFlight gestartet.
- **23.12. Wien:** Antworten des Inhabers (20.12., über Leitstand): Entwürfe v2 „Passt, weiter so“, Kartensprache „Nein, so lassen“, Astra-Guthaben
  aufgeladen. Astra läuft wieder (Bericht `frage-design-kartenwert-3.md` auf cznay1, Stand 15.12., meist überholt). Neue Zeile `frage-design-kartenwert-4`
  (echte Bildschirmfotos 16.12.) in `docs/qualitaet/gegenlesen/anfrage.txt` eingereiht, liegt hinter ca. 60 Zeilen anderer Apps. Nächste Runde: Bericht abholen,
  Abgleich mit Claude-Blindtest 6, Verbesserungen bauen.
- **16.12. ca. 23:30 Wien:** Store-Bildschirmfotos 1290×2796 in 8 Sprachen (`store/<sprache>/1–4.jpg`, Texte `store/TEXTE.md`) – **Entwurf**:
  aus den verkleinerten Fotos in `docs/screenshots/` hochgerechnet, weil der Download der Original-Artefakte (Host
  `productionresultssa14.blob.core.windows.net`) in dieser Umgebung gesperrt ist. Vor dem Einreichen aus Originalen neu bauen
  (Skript lag im Scratch: Rahmen #F6F7F9, Inter Display Bold 102–108 px, ein Wort #4F5BFF, Foto 985 px breit, Radius 60) und Bild 2 mit einer Karte
  mit belegtem Preis. Fix „Kein belegter Preis“ doppelt gebaut (Prüflauf 49929276860 grün), Fotos neu.
- **16.12. ca. 22:00 Wien – neuester Stand:** Blindtests R5 (73) und R6 (74) eingearbeitet (Commits 7c63ac03, c4854776: Foto als Held, Abzeichen,
  Linien-Verlauf „Karten mit Marktpreis“, Akzent **#4F5BFF**, Schriftstufen). Prüfläufe grün, **TestFlight 49896527713 grün**. Echte App-Bildschirmfotos
  in 8 Sprachen (`screenshots.txt` Zeilen `L-<sprache>-…`, Ergebnis `docs/screenshots/Kartenwert-L-*.jpg`). Münz-Beispielfoto `DemoPhotos/demo-coin.png`
  (`-qaPhoto demo-coin`), Sicherheits-Stufen des Kerns per `AppConfig(texts:)` in 8 Sprachen (Commit 73e4afeb). Offen: „Kein belegter Preis“ steht im
  Ergebnis doppelt (kleiner Kopf + großer Titel), Store-Bildschirmfotos mit Rahmen/Überschrift (STORE.md), Astra-Runde, Frage Einreichen.
- 16.12. abends: TestFlight 49819951905 grün (Stand 914451be). Nachbau `ist4`, Blindtest Runde 4 (`blindtest-claude-4.md`, 69/100, 1/8: Münze besteht).
  Verbesserungen Runde 4 eingebaut (Commit d884da70: Links schwarz/Zeilen mit ›, Vorschaubilder, Zahlen einheitlich + Beschriftung Karten/Münzen,
  Kamera auf jedem Reiter, Diagramm grau + aktueller Balken Akzent, Start-Aktionskarte). **Prüflauf 49832644764 viermal ohne Start abgebrochen**
  (macOS-Aufträge werden repo-weit nach 20–80 min abgebrochen, gemeldet). Nächste Runde: erneut `rerun-failed-jobs`, bei Grün TestFlight.
  Entwurfs-Frage `kartenwert-entwuerfe-v2.json` (Bilder ist4) liegt auf cznay1. Offen: Ausgabe-Frage neu (Blindtest 4 Nr. 2), Astra.
- 16.12. ca. 20:00 Wien: Prüflauf 49832644764 (Runde 4) im 5. Versuch **grün**. Ausgabe-Frage neu (Commit e9e019bb: Foto zuerst, eine Frage mit
  Ja/Nein/Weiß nicht, `EditionQuiz`, Rest erst nach Bestätigung; unbestätigte Stücke nicht mehr direkt in die Sammlung), Prüflauf 49871751424 **grün**
  (2. Versuch). TestFlight für diesen Stand gestartet. Nächste Schritte: Nachbau `ist5` + Blindtest Runde 5, Entwurfs-Frage-Bilder auf ist5,
  Bildschirmfotos in 8 Sprachen, Astra nachholen.
- Frühere nächste Schritte: (1) Nachbau `ist4` + Blindtest Runde 4 (offen aus Runde 3: echte Kartenbilder in Listen, Ausgabe-Frage, Profil, Ordner-Kacheln),
  (2) Entwurfs-Frage `koordination/projektseite/fragen/kartenwert-entwuerfe-v2.json`, (3) Astra nachholen, sobald Guthaben da ist.

**Konto 1, 14.12. ca. 20:15 Wien (Wecker, Konto 2 seit > 2 h ohne Commit):** Prüflauf 49327906086 (neues Aussehen Grading-Etikett) ist **grün**;
TestFlight-Lauf 49369943594 **grün** (neue Testversion hochgeladen). Sonst nichts geändert.

**Teil 7 – 15.12. ca. 07:50 Wien (neueste):** Nachbau `entwuerfe/v2/ist2/` (Stand nach 28d4dbeb). Claude-Blindtest Runde 2
(`entwuerfe/v2/blindtest-claude-2.md`): Schnitt 76, 0/8 bestanden. Verbesserungen eingebaut (Commit 92ee1eb1: Balken 4 pt hell/Akzent statt dunkel,
Diagramm Akzent 18 %/aktuell voll mit Achse ab ~90 %, Spanne nicht doppelt, eigene `KWConfidenceDots` neutral, Schriftstufen Titel 34/Kartentitel 22/
Abschnitt 17/Zahl 44 Light, Scan-Knopf `kwScan` 50 pt mit Verlauf, Ja/Nein `kwSoft`, Filter in Akzent-Tönung, eigenes Suchfeld `binder.search.clear`,
Profil-Grund über `.scrollContentBackground(.hidden)`). Der vorgeschlagene „40 %-Hauptknopf“ wurde bewusst NICHT übernommen (sähe gesperrt aus, ist aber bedienbar).
**Akzentfarbe nicht geändert:** Claude R1 #F2463A, R2 Blau #2F5BEA – uneinig, App-Symbol rot → Entscheidung in der Astra-Runde.
Astra-Bilder in `eingabe/design-kartenwert-3/` (cznay1) sind schon durch ist2 ersetzt (Zeile unverändert); Astra weiter ohne Guthaben.
**Prüflauf CI 49482885938** läuft → bei Rot Log lesen (unsichere Stellen: `ValueHistoryCard` Charts-Achsen in PriceParts.swift, `KWButtonPair(spacing:)`,
BinderView-Maske/TextField), bei Grün TestFlight. Danach: Entwurfs-Frage v2 (Bilder ggf. ist3 nach Neu-Nachbau).

**Teil 7 – START HIER (Übergabe von Teil 6, 15.12.2026 ca. 07:40 Wien):**
Stand: Testversion mit leichtem Design nach Claude-Blindtest bei TestFlight (Prüflauf CI 49444705375 grün, TestFlight 49448072696 grün).
Danach nur noch [skip ci]: doppelte Zählzeile in der Ausgabe-Frage weg (StepBar nur Linie, LeitbildParts.swift) – beim nächsten Prüflauf mitprüfen.
**Astra hat kein Guthaben** (HTTP 429 insufficient_quota, Lauf 49479263314; gemeldet in meldungen/an-steuerung.md, Hürde wie HUERDEN.md Zeile 138).
Zeile `frage-design-kartenwert-3` (cznay1, anfrage.txt ~434) liegt; ihre Bilder zeigen den Stand VOR dem Blindtest-Umbau.
Nächste Schritte:
1. Bildschirme des neuen Stands nachbauen (Vorlage `entwuerfe/v2/ist/` + README; Erzeuger-Skripte lagen nur im Scratch – per Unter-Agent neu aus dem
   Swift-Code) nach `entwuerfe/v2/ist2/`, dann **Claude-Blindtest Runde 2** (frischer Unter-Agent, nur Bilder + Fragen a–c, Ergebnis
   `entwuerfe/v2/blindtest-claude-2.md`), Verbesserungen einbauen, Prüflauf, bei Grün TestFlight.
2. Sobald Astra wieder Guthaben hat: Bilder in `docs/qualitaet/gegenlesen/eingabe/design-kartenwert-3/` durch `ist2` ersetzen (Zeile unverändert),
   Lauf nur starten, wenn kein „Konzept-Gegenlesen“ läuft. Bericht → Abgleich, Platz 1 einbauen, Akzentfrage (Claude: #F2463A statt #D7263D), Stilregister.
3. Entwurfs-Frage `koordination/projektseite/fragen/kartenwert-entwuerfe-v2.json` (Format wie training-entwuerfe-v2.json, `bild_repo` auf
   `Apps/Kartenwert/entwuerfe/v2/ist2/*.jpg`, Zweig claude/kartenwert-leitbild), status offen, vorab freigegeben.
4. Videos/Bildschirm-Katalog (SOLL 23:40) → Nachbesserung; Hürde Markenprüfung Valtago (HUERDEN.md).
Neuer Wecker trig_01M4Tj3SYLasoR1emynsbkCQ (:35) weckt Teil 7 = session_017o49zCJfXFgBzk8E2eYHvB. Den alten Wecker trig_01XJayArMCFW9r9nMYUG4msB (auf Teil 6) durfte Teil 6 nicht löschen (Freigabe nötig); weckt er Teil 6, macht Teil 6 nichts mehr.

**Teil 6 – 15.12. ca. 03:40 Wien (neueste):** Prüflauf 49442572652 (Store-Texte + Schriften weg) **grün**. Claude-Blindtest Runde 1
(`entwuerfe/v2/blindtest-claude-1.md`): kein Bildschirm bestand (Schnitt 76/100; Stempel, dicke Balken, rosa Scan-Kachel, rote Diagramm-Balken,
abgeschnittene Kennzahlen, bunte Abzeichen, Großbuchstaben im Profil). Alle 8 Verbesserungen eingebaut (Commit 28d4dbeb: VerdictBand als graue Kapsel,
4-pt-Leisten, StepBar als Text, Start-Karte weiß mit Kamera-Kreis, „NR“ weg, Abzeichen grau, Wert-Karte 40 pt statt Kacheln, Diagramm grau,
`KWOutlineButtonStyle` weiß mit Haarlinie (überall!), Profil ohne Großbuchstaben/Strichellinie/roten Knopf, Münze „Erkennung der Münze“, Schlüssel
`result.idConfidence.coin`, `binder.hero.how` in 8 Sprachen). Prüflauf CI 49444705375 **grün**; **TestFlight 49448072696 grün** (Testversion mit leichtem Design oben). 04:35: Astra-Lauf `gegenlesen.yml` angestoßen (kein Lauf lief, 27 Zeilen offen); doppelte Zählzeile behoben (StepBar nur Linie, [skip ci], beim nächsten Prüflauf mitprüfen).
Offen: Astra-Bericht `frage-design-kartenwert-3` (cznay1) abholen → Abgleich mit Claude (Runde 2, auch Akzent: Claude schlägt #F2463A statt #D7263D vor),
Astra-HTML nach `entwuerfe/v2/astra/` rendern, Platz 1 einbauen, `koordination/projektseite/fragen/kartenwert-entwuerfe-v2.json` schreiben.

**Teil 6 – START HIER (Übergabe von Teil 5, 15.12.2026 ca. 03:40 Wien):**
Stand: App heißt jetzt **Valtago** (Ordner/Kennungen bleiben „Kartenwert“). Prüflauf CI 49439670999 grün, **TestFlight 49441023534 grün** (enthält
Astra-Runde-1-Ergebnis, Name, App-Symbol Astra A, leichtes Design nach `koordination/DESIGN_STANDARD.md`). Nächste Schritte in dieser Reihenfolge:
1. **Blindtest leichtes Design (Standard Abschnitt 4, Pflicht):** Bildschirme der jetzigen App als HTML nachbauen (oder Fotos aus der CI, falls
   `-startTab`-Bildschirmfotos verfügbar) → Claude-Unter-Agent + Astra (`frage-design-kartenwert-3`, Zeile in `docs/qualitaet/gegenlesen/anfrage.txt`
   auf cznay1, Auftrag mit Cal-AI-Fragen a–c; Astra entwirft ≥ 2 Varianten je Bildschirm + Grundstil mit). Bis 3 Runden, Platz 1 einbauen (vorab freigegeben).
   Ergebnis als `koordination/projektseite/fragen/kartenwert-entwuerfe-v2.json`. Gegenlesen-Läufe nie parallel starten.
2. STORE.md: Namenszeilen FR–PL auf „Valtago: …“ (≤ 30 Zeichen), Untertitel nach `marke/ergebnis.md`; Fließtext „Kartenwert“ → „Valtago“.
3. Encode-Schriften + `UIAppFonts` (project.yml) entfernen (unbenutzt), `Tests/StyleTests.swift` prüfen.
4. Astra Runde 2 (`frage-design-kartenwert-2`, Fundstück vs. Etikett) ist überholt; Bericht nur als Anregung.
5. Videos/Bildschirm-Katalog (SOLL 23:40) → Nachbesserung; Hürde Markenprüfung Valtago (HUERDEN.md Zeile ~137).
Wecker: neuer „Wecker › Kartenwert (stündlich)“ trig_01XJayArMCFW9r9nMYUG4msB weckt Teil 6 (session_017o49zCddJ6TAE4px3iAPma). Der alte trig_01Me4hGotiu77pz2btc1TzJV ließ sich nicht löschen (Freigabe nötig) und weckt weiter Teil 5; Teil 5 macht dann nichts. Arbeitskopie cznay1 als Worktree (`git worktree add /home/user/czn origin/claude/project-thread-cznay1`).

**Teil 5 – 15.12. 03:10 Wien (neueste):** Prüflauf CI 49439670999 **grün**. TestFlight-Lauf **49441023534** gestartet → Ergebnis prüfen. Nächster Schritt danach: Blindtest leichtes Design (Claude-Unter-Agent + Astra, `frage-design-kartenwert-3`), Bildschirmfotos dafür aus Entwurfs-HTML oder CI.

**Teil 5 – 15.12. 02:40 Wien:** Prüflauf 49410590692 rot (nur `KWButtonPair` ohne `second:` in LeitbildParts.swift), behoben in 6e7240bf; **neuer Prüflauf CI 49439670999** → bei Grün TestFlight, sonst Log: `gh api repos/nielspiter/neue-app/actions/runs/<id>/jobs`, dann `.../actions/jobs/<job>/logs | grep error:`.

**Teil 5 – Stand 14.12. ca. 23:45 Wien:** Auftrag 23:25 **Projektstandard Design** (`koordination/DESIGN_STANDARD.md`, Vorrang vor allen älteren
Stilregeln) → „Grading-Etikett“ ist verboten (Etiketten, Stempel, Großbuchstaben-Köpfe, dicke Rahmen). Umgestellt (Commit 13ba4c63): `Style.swift` Farben
Weiß/#F6F7F9 (dunkel #0B0B0F), Systemschrift (SF Pro, Zahlen/Titel Rounded, über `UIFontMetrics` mitwachsend), Radius 20, Linien #ECEDF0 1 pt, Schatten 5 %,
Pillenknöpfe, Umschalter als Pille, Sucher-Feld hell rot getönt (`acTint`), Urteil als helle Pille, Wertband feine Pille, `BarcodeEdge` leer, Beleg ohne
Zickzack, alle `.uppercased` entfernt; Recipe theme `.elevated`/`.capsule`/`.semibold`. Akzent Signalrot #D7263D im Stilregister (cznay1) eingetragen.
Encode-Schriften liegen noch in Resources/Fonts (unbenutzt; bei Gelegenheit samt `UIAppFonts` entfernen). **Prüflauf CI 49410590692** läuft →
Fehler beheben / bei Grün TestFlight. **Danach Pflicht (Standard Abschnitt 4/5):** Bildschirmfotos aus der CI holen, Blindtest Claude-Unter-Agent + Astra
(Cal-AI-Fragen a–c, Auftrag als `frage-design-kartenwert-3` mit Bildern), Astra entwirft mit, bis 3 Runden; Ergebnis als
`koordination/projektseite/fragen/kartenwert-entwuerfe-v2.json`. Astra Runde 2 (Fundstück vs. Etikett) ist damit überholt – Bericht nur noch als Anregung.
App-Symbol (rotes Preisschild auf Grau) passt zum Akzent; bei Astra-Runde mitprüfen.

**Teil 5 – Stand 14.12. ca. 22:50 Wien:** **Name + Symbol entschieden: „Valtago“** (Astra 19, Claude 19 → Einigung Runde 1; `marke/ergebnis.md`),
App-Symbol = Astra-Symbol A (`marke/astra/logo-a-valtago.svg`, Bild in `Resources/Assets.xcassets/AppIcon.appiconset/icon.png`). Geändert: Anzeigename
(project.yml, Recipe `displayName`), „Kartenwert“ in allen 8 Sprachen. Bundle-/Abo-Kennungen und Ordnername bleiben. STORE.md: DE/EN-Name neu, FR–PL noch
nachziehen. Serienmodus („Nächste Karte/Münze“) war schon da. **Prüflauf CI 49398886035** (Commit 45d24a43) läuft → bei Grün TestFlight; bei Rot beheben.
Danach: Astra Runde 2 (Grundstil, Zeile 274) abholen; Hürde Markenprüfung Valtago in `koordination/HUERDEN.md`.

**Teil 5 – Stand 14.12. ca. 22:35 Wien:** Runde-1-Ergebnis **eingebaut** (Commit a04c7242, nicht lokal kompiliert): `KWShell` in RootView.swift
(eigene Leiste: breiter roter Knopf `shell.identify` + 4 Reiter; Kern-`TabShell` unverändert), `EditionPicker` (LeitbildParts.swift) „Frage für Frage“,
Texte `choose.ask*`, `choose.yes/no/showAll`, `value.aiNote` (`AINote` in Style.swift), `start.empty.title`, `stamp.bulk`/`tier.bulk*`/`receipt.cancel`
neu in 8 Sprachen; Wertband ohne Skalen-Enden; Strichcode nur Start; Sammlung/Profil ohne zweiten roten Knopf. check_strings OK.
**Prüflauf CI 49394069791** läuft → bei Rot Log lesen und beheben, bei Grün TestFlight (`testflight.yml`, app=Kartenwert). Noch offen aus der Liste:
Serienmodus „Nächstes Stück bestimmen“ im Ergebnis. Astra Runde 2 und Name (Zeilen 182/274 in anfrage.txt) noch ohne Bericht; Gegenlesen-Lauf
49391820947 lief um 22:35 – keinen zweiten starten.

**Teil 5 – START HIER (Übergabe von Teil 4, 14.12.2026 ca. 21:15 UTC):**
1. **Astra Runde 1 ist da und ausgewertet** → `entwuerfe/abstimmung.md` Abschnitt „Bewerter 3“. Einig bei 5 von 7 Bildschirmen; nach Stellungnahme
   auch bei 2 (Ausgabe „Frage für Frage“) und 3 (Menü „Breiter Knopf über vier Reitern“). Astras eigene Entwürfe (Stil „Fundstück“) gerendert:
   `entwuerfe/astra/1-a..7-b.png`, `uebersicht.png`.
2. **JETZT BAUEN (ohne Rückfrage, vorab freigegeben)** – Liste „Einbauen“ in abstimmung.md: (a) Menü: breiter roter Knopf „Karte oder Münze
   bestimmen“ über vier Reitern Start · Sammlung · Wert · Profil (RootView.swift; Kern-`TabShell` nicht ändern – falls nötig eigene Leiste in der App,
   Vorlage Bild `entwuerfe/` Variante „Breiter Knopf“); (b) Ausgabe „Frage für Frage“ (PriceParts.swift `IdentityConfirmCard`: eine Frage zum
   Erkennungsmerkmal mit Ja/Nein gleich gewichtet, „Ich weiß nicht – alle Ausgaben zeigen“ = bisherige `EditionRow`-Liste ohne Vorauswahl);
   (c) Entschärfen in Style.swift/Views: Strichcode nur Start-Etikett, „Kleinkram“ → „Geringer Marktwert“ (8 Sprachen), Satz „KI-Schätzung, kein
   Händlerpreis“ am Wert, Wertband ohne festen Höchstwert, Profil „Abo im App Store verwalten“, leerer Start „Erstes Stück bestimmen“, eine rote
   Hauptaktion je Ansicht. Danach Prüflauf (ci.yml dispatch auf diesen Zweig, erst wenn kein Kartenwert-Lauf wartet) und TestFlight (`testflight.yml`, app=Kartenwert).
3. **Astra Runde 2** eingereiht (`frage-design-kartenwert-2`, cznay1, Zeile ~274): Stellungnahme + Grundstil X „Fundstück“ (Astra) gegen Y
   „Grading-Etikett“ (Claude) blind. Bericht `docs/qualitaet/gegenlesen/frage-design-kartenwert-2.md` abholen; höhere Durchschnitts-Summe gewinnt
   (Claude: Fundstück 92, Grading-Etikett 91). Gewinnt Fundstück: `Sources/Style.swift` auf Fundstück umstellen (Farben/Schrift Bitter + Noto Sans, OFL,
   in Resources/Fonts), Abläufe bleiben. Dauerregel verlangt ≥ 3 Grundstile je Seite – Astra hat erst 1; bei Runde 3 um 2 weitere bitten.
4. **Name + Logo:** Astra `frage-name-kartenwert-1` (Zeile ~182) noch offen. Dann blind gemeinsam bewerten (Claude: `marke/claude-vorschlaege.md`,
   Platz 1 Rarivo), übernehmen: App-Anzeigename (project.yml `CFBundleDisplayName`, Store-Texte STORE.md 8 Sprachen), App-Symbol.
5. Videos 39 (Bildschirm-Katalog ab 45 vom Video-Chat) → dann Nachbesserung nach SOLL 23:40.
Gegenlesen-Läufe nie parallel starten (nur dispatch, wenn kein „Konzept-Gegenlesen“ läuft/wartet). Teil 5 = session_017o49zB99kCPZUfqDgWPnWD, neuer
Wecker trig_01Me4hGotiu77pz2btc1TzJV (stündlich :35). Die alten Wecker trig_016id9Au1kGwkNFPT3X6JLLD und trig_01UqAQjupdtxXxAni5UeZoNe (auf Teil 4)
ließen sich nicht löschen (Freigabe nötig); weckt einer Teil 4, macht Teil 4 nichts mehr.

**Teil 4 (Konto 2, ab 14.12. ca. 17:00 UTC), Stand jetzt:**
- Prüflauf CI 49327906086 **grün**, TestFlight 49369943594 **grün** (Konto 1 hat das abgeholt). Neues Aussehen ist als Testversion oben.
- 20:40 UTC: Astra hat wieder Guthaben (SOLL 20:20); unsere Zeilen stehen jetzt an Platz 3–6 der Schlange, Lauf 49381566512 läuft. Danach: Berichte
  `frage-design-kartenwert-1a/1b/1c.md`, `-entwurf-1.md` abholen, Astra-HTML rendern nach `entwuerfe/astra/`, gemeinsam bewerten, Platz 1 einbauen.
- Videos: 39 ausgewertet (`docs/leitbild/videos/Kartenwert/`, cznay1); Bildschirm-Katalog `BILDSCHIRME.md` macht der Video-Chat ab 45 Videos. Dann
  Nachbesserung nach SOLL 23:40 (Funktionen, Bedienwege, Designvorlagen ≥ 3 Claude + ≥ 3 Astra, Name, Logo gegen den Katalog).
- Zwei Wecker wecken diesen Chat (trig_016id9Au1kGwkNFPT3X6JLLD und trig_01UqAQjupdtxXxAni5UeZoNe, beide :35) – doppelte Weckrufe einfach zusammenfassen.
- Astra Design (`frage-design-kartenwert-1a/1b/1c`, `-entwurf-1`): noch kein Bericht, Zeilen stehen in der Schlange (ca. Platz 17–20); nicht vorgezogen.
- **Name + Logo (SOLL 19:40/19:50) begonnen:** „Kartenwert“ fällt durch (deutsch). Claude-Vorschläge unabhängig: `marke/claude-vorschlaege.md` (9 Namen, Websuche,
  Platz 1 **Rarivo**, 2 Valoro, 3 Etiqo; Mintora belegt), 3 Symbole `marke/claude/logo-*.svg` + `probe.png` (Empfehlung Etikett mit „R“). Astra-Anfrage
  `frage-name-kartenwert-1` (cznay1, `docs/qualitaet/gegenlesen/eingabe/name-kartenwert-auftrag.md`) eingereiht. SOLL.md Abschnitt 10 „Marke und Gestaltung“.
  Nächste Runde: Astra-Bericht `docs/qualitaet/gegenlesen/frage-name-kartenwert-1.md` abwarten → blind gemeinsam bewerten (bis 3 Runden) → Name + Symbol
  übernehmen (App-Name in project.yml/Store-Texten, App-Symbol), Grundstil gegen Markenidee prüfen.
- Chat „1 App-Programmierung › Kartenwert (Teil 4)“; Arbeitskopie cznay1 als Worktree `/home/user/czn`.

**Teil 3 (Konto 2), Stand jetzt:**
- TestFlight-Lauf 49312954999 **grün** (Testversion hochgeladen).
- SOLL-Nachträge 16:30–18:15 umgesetzt im Entwurf: `entwuerfe/kartenwert-entwuerfe.json` (5 eigene Grundstile, 7 Bildschirme × 5 Varianten inkl.
  Marktführer-Nachzeichnung), Erzeuger `entwuerfe/gen_stile.py`, Bilder `entwuerfe/bilder/` (Platz 1 + Marktführer, farbig + grau),
  `bewertung.md`, `abstimmung.md`, `theme-empfehlung.md`, `stilregister-zeilen.md`. **Empfehlung: Grading-Etikett** (Signalrot #C8102E auf Acrylgrau
  #E6E9ED, **Encode Sans / Encode Sans Condensed** – Sofia Sans war inzwischen von Satzbuch belegt, deshalb gewechselt). Stilregister + Frage
  `koordination/projektseite/fragen/kartenwert-entwuerfe.json` auf cznay1 eingetragen. `SOLL.md` Punkt 9 „Kein KI-Look“.
- Blinde Gegenprobe (Claude-Unter-Agent): Platz 1 je Bildschirm bestätigt, „klar andere App“, „Agentur statt KI-Standard“ (abstimmung.md).
- **Astra Runde 1** beantragt: Zeilen `frage-design-kartenwert-1a/1b/1c` (Bewertung, blind) und `frage-design-kartenwert-entwurf-1` (Astra entwirft
  selbst, Nachtrag 18:35) in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1). Die Warteschlange hat > 8 aktive Zeilen; das Skript nimmt je Lauf die
  ersten 8 und markiert nichts selbst. Ich habe Zeilen mit vorhandenem Bericht als „# erledigt“ markiert. **Nächste Runde:** prüfen, ob
  `docs/qualitaet/gegenlesen/frage-design-kartenwert-*.md` da sind; sonst erledigte Zeilen davor markieren und Lauf per
  `gh api -X POST repos/nielspiter/neue-app/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1` starten (nur wenn kein Lauf
  wartet/läuft). Danach: Astra-HTML rendern nach `entwuerfe/astra/`, alle Entwürfe blind gemeinsam bewerten (bis 3 Runden), Ergebnis in abstimmung.md.
- **Umbau der App auf Grading-Etikett erledigt** (Commit ce92b49c, nicht kompiliert): neu `Sources/Style.swift` (`KWStyle`: Farben hell/dunkel,
  Schriften mit Dynamic Type, Etikett mit Strichcode-Kante, Wertband, Urteil-Stempel Fläche/Rahmen/gestrichelt, Sucher-Feld, Knopfpaar mit ViewThatFits,
  Fächer-Streifen, Münz-Symbol, Beleg-Form), `Resources/Fonts/` (Encode Sans 400/500/700, Encode Sans Condensed 700/800, OFL), `UIAppFonts` in
  project.yml, `Tests/StyleTests.swift`; Start, Ausgabe-Auswahl, Ergebnis (Karte + Münze), Sammlung, Wert (Säulen je Monat), Profil (Abo als Beleg)
  nach Platz 1; Texte in 8 Sprachen; check_strings OK, kernimport 0 auffällig.
  Abweichungen: Ausgabe-Auswahl: Antippen wählt, Knopf „Diese Ausgabe nehmen“ übernimmt (andere Ausgabe = 2 Tipper); „Erkennst du an:“ zeigt nur
  vorhandenen Varianten-Text. Menüleiste/Profil-Titel/Kern-Karten bleiben Kern-Aussehen (Kern nicht ändern). `offerType` gibt ab iOS 17.2 nur Warnung.
- **Prüflauf CI 49327906086** (Commit ce92b49c) gestartet, davor wartet noch 49323270750. **Nächste Runde:** Ergebnis prüfen
  (`gh api repos/nielspiter/neue-app/actions/runs/49327906086/jobs`), Kompilierfehler beheben (Log: `.../jobs/<id>/logs`), bei Grün TestFlight
  (`testflight.yml`, app=Kartenwert, per workflow dispatch) und Bildschirmfotos.
- Kosten Astra: 4 Aufrufe, geschätzt 1–2 $ (Rahmen 60 $ gesamt, `docs/qualitaet/kosten.md`).

**Konto 2 (ab 14.12. 16:20 Wien, Startauftrag `koordination/start-konto2/kartenwert.md` auf cznay1):** Übernahme gemeldet. Nächste Arbeit in
dieser Reihenfolge (aus `koordination/auftraege.md` 15:40–18:25 und Startauftrag Nr. 3): (a) SOLL.md-Nachträge 16:30–18:15 umsetzen –
eigener Grundstil (eigenes Schriftpaar, Formensprache, kein KI-Look), Mindestabstand zum Marktführer (≥ 4/6 sichtbare, ≥ 3/6 Aufbau-Punkte)
in `SOLL.md`/`entwuerfe/abstimmung.md` prüfen und belegen, Design-Abstimmung mit Astra (Ergebnis Platz 1 gilt als freigegeben, Vorab-Zusage
18:15), Kostenrahmen 40 $ gesamt; Stil-Werte zentral in `Recipe.swift` (`theme`). (b) Mit dem abgestimmten Platz 1 fertig bauen. (c) Übrige
Aufgaben bis zur Testversion (TestFlight-Lauf 49312954999 prüfen). Bau/Test über GitHub Actions erlaubt (Nachtrag 18:25), nie vom Mac abhängig.
Chat: **„1 App-Programmierung › Kartenwert (Teil 3)“** (session_017o49zACc5dG9ggESQmvfRD), Wecker `trig_011TmxVkQPgfie8rA9p8YTSR` (stündlich :35). Der alte Wecker `trig_01BJPrBzrz2C5kcgP9B5rSoS` auf Teil 2 ließ sich nicht löschen (Freigabe nötig); weckt er Teil 2, macht Teil 2 nichts.
Jede Runde: `koordination/auftraege.md`, dann UEBERGABE.md, VERLAUF.md, `koordination/projektseite/projekte/kartenwert.json` (cznay1) nachziehen.


**Neu (Konto 1, Chat „1 App-Programmierung › Kartenwert“, Startauftrag `koordination/start/kartenwert.md` auf cznay1):**
- Sprachauswahl im Profil (`Sources/L10n.swift` `AppLang`, `ValueView.swift` `ProfileScreen`): Wie das iPhone + DE, EN, FR, ES, IT, PT, NL, PL;
  eigene Texte sofort (`.id(languageRaw)` an der Wurzel, `.environment(\.locale)`), Kern-Texte und Sprache der Auswertung ab dem nächsten Start
  (`AppleLanguages`). Eigener Typname `AppLang`, damit `PhotoCore.AppLanguage` nicht verdeckt wird. Tests `Tests/LanguageTests.swift`.
- Texte in 8 Sprachen (`Resources/<sprache>.lproj`), zweites Modell liest gegen; `project.yml` `CFBundleLocalizations` mit allen 8.
- `scripts/aktive_apps.txt` **nur auf diesem Zweig** = Kartenwert (sonst baut die CI Kartenwert nicht). Nie in den Sammelzweig übernehmen.
- Annahmen (Grundregel „Alles auf Auto“): Entwürfe Platz 1; keine Einstellung „Sprache der Karten“ (Frage `kartenwert-kartensprache`). Siehe `koordination/entscheidungen/kartenwert.md`.
- Gesprächsbuch: `VERLAUF.md`. Projektseite: `koordination/projektseite/projekte/kartenwert.json` (cznay1).
- **Prüflauf grün** (14.12., Lauf 49307337960, Bau + Tests). Store-Texte 8 Sprachen: `STORE.md`. Vorführ-Münze: `Resources/DemoCoin.json`.
- Nächste Schritte: TestFlight (Lauf 49312954999 gestartet) (`testflight.yml`, app=Kartenwert) → Vorführ-Ergebnis Münzen → Store-Texte + Bildschirmfotos in 8 Sprachen → Frage „Einreichen“ als Datei.

**Offen aus koordination/auftraege.md (14.12. 17:15–18:25, noch nicht begonnen; Konto 1 > 85 %, sparsam):** Mindestabstand zum
Marktführer prüfen (≥ 4 von 6 sichtbaren Punkten, ≥ 3 von 6 Aufbau-Punkten), Design-Abstimmung mit Astra (`entwuerfe/abstimmung.md`),
„kein KI-Look“ als Punkt in `SOLL.md`. Bis dahin gilt der gebaute Stand (Platz 1). TestFlight: hochgeladen (Lauf 49312954999, 14.12.).

(Ab hier Stand Konto 2:)

Zweig: `claude/kartenwert-leitbild` (von `claude/project-thread-hebc7k`). Chat: „1 App-Programmierung › Kartenwert (Konto 2)“.
Startsatz für einen Nachfolger: „Lies Apps/Kartenwert/UEBERGABE.md auf deinem Zweig claude/kartenwert-leitbild und mach weiter.“
Rangliste Platz 1 („Sammelkarten & Münzen bewerten“, `docs/LEITBILD_VERFAHREN.md`). Vorher erledigt: Wandklar (`Apps/Wandklar/UEBERGABE.md`
auf `claude/wandklar-leitbild`, Entwurfsseite https://claude.ai/artifact/8VE8YvKPJKwNScyCvBhSwM).

## Stand je Schritt des Leitbild-Verfahrens

| Schritt | Stand |
|---|---|
| 1 Branchenführer | erledigt: **CoinSnap** (Münzen, ca. 310–344 Tsd. Bewertungen, Schätzung 200–550 Tsd. $/Monat); Abgleich **Collectr** (Karten) |
| 2 Leitbild | erledigt, aus Suchausschnitten (Store-Seiten aus der Umgebung gesperrt): `LEITBILD.md` Abschnitt 1–2 |
| 3 Soll | erledigt: `LEITBILD.md` Abschnitt 3 (Menü Start · Sammlung · [Kamera] · Wert · Profil; Karte + Münze) |
| 4 Entwurfsseite | **erledigt, veröffentlicht (privat):** https://claude.ai/artifact/ATicxdbEdMzGWui9aa7A2c – 42 Entwürfe (Satz A eigenes Modell, Satz B zweites Modell), Auswahl Platz 1–4 je Bildschirm (`entwuerfe/rank.json`) |
| 5 Bau | **erledigt (offline geprüft, nicht kompiliert, kein Prüflauf)** mit Platz 1 je Bildschirm (Teil 2, siehe „Gebaut“ unten) |

Videos: 6 Links im Block „2026-12-14 | Kartenwert“ in `docs/leitbild/videos/auftraege.md` (auf `cznay1`) für den Video-Chat.

## Nächste Schritte

**Auftrag der Steuerung Konto 2 (14.12.2026 00:44 UTC, gilt als Anweisung des Inhabers):** „Kartenwert bitte NICHT warten lassen: wie bei
Fangbuch und Mitschrift jetzt mit Platz 1 je Bildschirm als vorläufiger Wahl bauen (eigene Dateien, offline prüfen, kein Prüflauf ohne Ja
des Inhabers), UEBERGABE.md nachführen. Die Wahl des Inhabers wird später eingearbeitet. Die Projektseite pflegt Konto 1; Stand nur in
UEBERGABE.md und Meldungsdatei.“

Bau mit Platz 1 je Bildschirm (Vorlage = die jeweilige Datei in `entwuerfe/setA.html` bzw. `setB.html`, Bild in der Entwurfsseite):

| Bildschirm | Platz 1 | Was gebaut wird |
|---|---|---|
| 1 Startseite | A1 | Umschalter Karte · Münze, großer Kamera-Kreis, darunter „Bestimmen“ und „Zustand schätzen“, Sammlungs-Kurzblick (Wert, Stücke, Ordner), „Heute noch N von 3 gratis“ |
| 2 Kernablauf | B3 | nach dem Foto bei Unsicherheit „Welche Ausgabe ist es?“: Zeilen mit Bild, Sprache + Variante, Set/Nummer, Preisspanne; „Keine passt? Selbst eintragen“; Münze: Vorderseite, dann Rückseite (Pflicht) |
| 3 Menüleiste | A1 | Kern-`TabShell` mit 5 Plätzen Start · Sammlung · [Kamera, erhöht] · Wert · Profil, Wörter unter allen Symbolen (nur Kern-Optionen nutzen, Kern nicht ändern) |
| 4 Sammlung | A1 | Gesamtwert-Kasten oben, Ordner-Karten mit Anzahl, Wert, Füllstand; Umschalter Liste/Raster (Raster = vorhandene Ordnerseite zu neun) |
| 5 Ergebnis | A1 | oben Urteil-Band (Wertvoll/Ein paar Euro/Kleinkram + ein Satz), Name, Set/Nummer/Variante, „Deutsch · ändern“, Seltenheits-Regler, Wert als Spanne mit Quelle/Abrufzeit, Hinweis englische Fassung, „Echte Verkäufe ansehen“ (öffnet Suche im Browser, App sendet nichts), „In die Sammlung“ |
| 6 Profil | A3 | Abo-Karte oben (Plan, nächste Abbuchung als Datum, Kündigen ein Tipper), Einstellungen (Sprache der Karten, Währung, Herkunft der Preise, Erinnerungen), Datenschutz-Satz, Hinweis „unabhängig“ |
| 7 Gesamtbild | A2 | Startseite mit Petrol-Kopf (Sammlungswert) und überlappender weißer Karte; als Stimmung für Start übernehmen |

Reihenfolge: (1) Code lesen (`Sources/Views/RootView.swift`, `CardResultView.swift`, `BinderView.swift`, `ValueView.swift`, `Recipe.swift`,
`Models.swift`, `proxy/src/recipes/cards.ts`) und Kern-Schnittstellen (`Packages/PhotoCore`, `TabShell`, `CoreSettingsView`, Theme/LayoutVariants),
(2) Menü, (3) Start, (4) Ergebnis + Urteil, (5) Ausgabe-Auswahl, (6) Sammlung, (7) Profil, (8) Münzen (Modell-Feld Art Karte/Münze,
Rezept um Münzen erweitern, eigene Proxy-Rezeptdatei, Datenblatt in `APP.md` nachführen), (9) Texte DE+EN (`T()`, `scripts/check_strings.py`),
Tests anpassen. Offline prüfen (kernimport, Quelltext-Wächter wie bei GainPlate/Fangbuch, `check_strings`), alles [skip ci], **kein CI-/Mac-Lauf
ohne Ja des Inhabers**. Nach jedem Schritt diese Datei und eine Zeile in der Meldungsdatei nachführen.

**Weiter (Teil 3 oder nach Antwort):** (a) Prüflauf nur mit Ja des Inhabers (Regel 10.12.), dann Kompilierfehler beheben und Bildschirmfotos prüfen (`-startTab start|binder|value|profile`). (b) Antwort auf die FRAGE „Sprache der Karten“ einarbeiten. (c) Wahl des Inhabers einarbeiten (Auswahl auf der Entwurfsseite).

Später: Wahl des Inhabers einarbeiten; Videos (Block in `docs/leitbild/videos/auftraege.md`) in `LEITBILD.md` nachtragen.

## Gebaut (Teil 2, 14.12.2026) – offline geprüft, **nicht kompiliert, kein Prüflauf**

Prüfung: `kernimport.py HEAD Kartenwert` 0 auffällig; `scripts/check_strings.py` „Übersetzungen OK“ (nur Hinweise „unbenutzt“ für
zusammengesetzte Schlüssel wie `coin.grade.*`); Proxy `npm test` 94/94 grün, `npm run typecheck` sauber. `quellwaechter.py` meldet 2 Treffer
(vorher 1): er spielt einen Wiederwert-Wächter nach (`testNoOtherSendPathInSources`), den Kartenwert nicht hat – wie bei Fangbuch kein Fehler.
Werkzeuge: `git show origin/claude/project-thread-cznay1:koordination/zugang1/{kernimport,quellwaechter}.py`.

| Bildschirm | Platz 1 | Umsetzung (Dateien) |
|---|---|---|
| Menüleiste | A1 | `Recipe.swift` `shell: .dock` (statt `.floating`; Entwurf verlangt die erhöhte Kamera in der Mitte), `RootView.swift`: Start · Sammlung · [Kamera mit Wort] · Wert · Profil, Wörter unter allen Zeichen. Kennungen: `start`, `binder`, `value`, `profile` (Start ist neu Standard) |
| Startseite + Gesamtbild | A1 + A2 | neu `Views/StartView.swift`: Petrol-Kopf mit Sammlungswert (Spanne Karten + Münzen), überlappende weiße Karte mit Umschalter Karte · Münze (`KindToggle`, gespeichert), großer Kamera-Kreis, „Bestimmen“ und „Zustand schätzen“, Kurzblick Wert · Stücke · Ordner, Gratis-Zähler |
| Kernablauf | B3 | `PriceParts.swift` `IdentityConfirmCard`: „Welche Ausgabe ist es?“, Zeilen (Sprache + Variante, Set, Nummer) per `EditionRow`, „Keine passt? Selbst eintragen“; Münze gleich in `CoinResultView` |
| Ergebnis | A1 | `CardResultView.swift`: Urteil-Band oben (`VerdictBand`, ersetzt `TierCard` unter dem Preis), Zeile „Deutsch · ändern“ (öffnet Korrektur), Seltenheits-Regler (`RarityMeter`, aus gedruckter Seltenheit), „Echte Verkäufe ansehen“ (`SoldItemsButton`, eBay verkaufte Artikel im Browser); Hinweis englische Fassung kam schon über `live.caveat.english` |
| Sammlung | A1 | `BinderView.swift`: Umschalter Liste/Raster (`kartenwert.binderLayout`), Liste = `FolderGrid` (je Kartenart Ordner mit Anzahl, Wert, Füllstand der letzten Seite; Münz-Ordner → `CoinListView`), Raster = bisherige Ordnerseiten zu neun |
| Profil | A3 | `ValueView.swift` `ProfileScreen`: `CoreSettingsLayout(order: [.subscription, .app, .privacy, .help, .legal])` → Abo-Karte oben, Datenschutz und „unabhängig“ wie bisher |
| Münzen | Soll | neu `Coins.swift` (`CoinAnalysis`, `CollectedCoin` in SwiftData, `CoinValuation`), `Views/CoinResultView.swift` (Urteil, Land/Jahr/Prägezeichen, Seltenheit, Wert je Erhaltungsgrad als Spanne, Zustand in Worten „nach Foto geschätzt“, Metall + Gewicht ohne Euro-Schmelzwert, echte Verkäufe, In die Sammlung), `Recipe.coinScanConfig` (Rezept `coins`, Rückseite als erstes Zusatzfoto), Proxy `proxy/src/recipes/coins.ts` + `proxy/test/coins.test.ts`, Datenblatt-Zeile in `APP.md` |

Texte: DE + EN in `Resources/*/Localizable.strings` (Block „Leitbild-Bau 14.12.2026“); „Ordner“ → „Sammlung“, „In meinen Ordner“ → „In die Sammlung“.
Tests: neu `Tests/LeitbildTests.swift` (Münze lesen, offene Münzen nicht in der Summe nach Messlatte Nr. 37, Seltenheit, Füllstand, Datenblatt Münzen).

**Bewusste Abweichungen von den Entwürfen (bis die Steuerung anders entscheidet):**
- Ausgabe-Auswahl B3 zeigt **keine Preisspanne je Zeile**, solange die Ausgabe offen ist (Messlatte Nr. 37); der Preis kommt nach dem Antippen.
- „Heute noch N von 3 gratis“: der Kern zählt Gratis-Auswertungen **insgesamt** (5), nicht je Tag; die Startseite sagt ehrlich „Noch N von 5“. Tägliche Gratis-Zählung bräuchte eine Kern-Änderung.
- Münze „Rückseite Pflicht“: der Kern kennt keine Pflicht-Zusatzfotos; die Rückseite wird als erstes Zusatzfoto verlangt (Text „Wichtig“), und das Rezept gibt ohne Rückseite nie „sicher“. Echte Pflicht bräuchte eine Kern-Änderung.
- Profil A3 „Sprache der Karten“, „Währung“, „Erinnerungen“: **nicht gebaut**. Sprache der Karten wäre eine neue Angabe, die das Handy verlässt (braucht Ja des Inhabers, FRAGE in der Meldungsdatei); Währung folgt dem Land des iPhones; Erinnerungen gibt es in der App nicht.
- „Zustand schätzen“ bietet zuerst die Nahaufnahme der Ecken an, sendet aber keinen Zusatz-Hinweis an die Auswertung (gleiches Datenblatt).
- Vorführ-Ergebnis (`DemoCard.json`) gibt es nur für Karten; eine Münz-Auswertung im Vorführmodus schlägt fehl. Für Bildschirmfotos später `DemoCoin.json` + Kern-Weg nötig.
- Gesamtwert-Kasten der Sammlung (`valueHero`) zählt nur Karten; Münzen stehen im Münz-Ordner und im Startkopf.

## Entwurfsseite ändern

Dateien: `entwuerfe/setA.html`, `setB.html` (Entwürfe, je 21), `rank.json` (Rangliste), `build.py` (baut `entwuerfe/project/`),
`gen_a.py`/`gen_b.py` (Erzeuger der Sätze, Pfade evtl. anpassen). Ändern: Satz/Rangliste anpassen, `python3 entwuerfe/build.py`,
dann mit dem Artifact-Werkzeug an dieselbe `url` veröffentlichen (`root` = `Apps/Kartenwert/entwuerfe`, nur geänderte Dateien unter `project/`).

## Offene Punkte / Vorschläge (gelten bis zur Antwort)

- Münzen in derselben App (Rangliste sagt „Sammelkarten & Münzen“). Empfehlung: ja, Umschalter Karte · Münze.
- Schmelzwert in Euro erst mit geprüfter freier Edelmetall-Quelle; bis dahin nur Metall und Gewicht.
- Projektseite (Datenablage der Steuerungs-Seite): aus Konto 2 nicht erreichbar („kein Zugriff“); Stand deshalb nur hier und in der Meldungsdatei.

## Verlauf

- 2026-12-14 Konto 2: Zweig angelegt, Leitbild und Soll geschrieben, Entwurfs-Auftrag, Video-Links bestellt.
- 2026-12-14 Konto 2: 42 Entwürfe (A/B), Rangliste, Entwurfsseite veröffentlicht und gemeldet. Wartet auf die Wahl des Inhabers.
- 2026-12-14 Konto 2: Auftrag „mit Platz 1 bauen“; Bauplan oben; Nachfolger-Chat „1 App-Programmierung › Kartenwert (Teil 2)“ gestartet (Teil 1 voll).
- 2026-12-14 Konto 2 (Teil 2): Bau nach Platz 1 je Bildschirm erledigt (Menü, Start, Ergebnis, Auswahl, Sammlung, Profil, Münzen), offline geprüft, nicht kompiliert. Meldung + FRAGE „Sprache der Karten“ in der Meldungsdatei.
