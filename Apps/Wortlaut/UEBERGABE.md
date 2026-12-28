# Übergabe Wortlaut (Gesprächs-Mitschrift) · Stand 14.12.2026 ~18:05 Wien

---
## Stand 28.12.2026, Funktion nach Messung (FM1–FM3)
- Neu: Tonaufnahmen übernehmen, Kurzbefehl „Aufnahme starten“, Widget „Aufnehmen“, Live-Anzeige mit Stopp, Einstieg auf einer Seite.
- Neues Ziel `WortlautWidget` (`com.nielspiter.wortlaut.widget`), braucht eine App-ID bei Apple; keine App-Gruppe, keine neue Berechtigung.
- Übersetzt und getestet wurde hier nichts (kein Xcode): erster Lauf in der CI. Am Gerät offen: siehe `APP.md`, Abschnitt „Offen“.

## Stand 22.12.2026, zweiter Durchgang (Zugang 2, nach der Nachprüfung) – ZUERST LESEN
- Grundregel im Quelltext: Ton und Text werden nie gelöscht oder ersetzt, bevor das Neue nachweislich lesbar gespeichert ist; jede Lücke
  steht sichtbar in Abschrift, Band und geteiltem Text (`Gaps.swift`, `Rescue.swift`, `FileTranscriber.swift`, Tests `SafetyTests.swift`).
- Löschen nur über `Removal` (Rescue.swift). Vorher kommt die Meldung `Removal.willDelete`, damit keine Ansicht ein gelöschtes Objekt liest.
- Bezahlseite `Views/PlusView.swift` und Einstieg `Views/WelcomeView.swift` gehören der App: Der Kern formatiert Datum und Texte immer in
  der iPhone-Sprache. Käufe, Preise und Zugang kommen weiter aus `core.purchases`. Geöffnet wird mit `openPlus` (Umgebung), nicht mit
  `core.isPaywallPresented`. Der Einstieg setzt `core.stage` selbst auf 2 (Schlüssel des Kerns).
- Wunsch an den Kern: Sprache für `L()` und Datumsangaben von außen setzbar; Bezahlseite mit Vorteilen oberhalb der Preise und eigener Schrift.
- UI-Tests (`UITests/`) laufen in der CI mit. Startargumente für Bilder und Tests stehen in `QASupport.swift`, `DemoData.swift`, `screenshots.txt`.
- Die reine Logik (Recorder, Lücken, Neuschreiben) lässt sich ohne Mac mit Swift für Linux und nachgebautem AVFoundation prüfen.

## Stand 22.12.2026 (Zugang 2, Umsetzung der Prüfung)
- Aufgaben: `koordination/pruefung-apps/Wortlaut.md` und `design/Wortlaut.md` auf `cznay1`. P1–P8 und D1–D6 sind gebaut,
  Tests in `Tests/AssemblerTests.swift` und `Tests/RecorderTests.swift` (Mikrofon und Erkennung nachgebaut).
- Offen: Gerätetest (Anruf, 60 Min., Kopfhörer), Live-Aktivität/Widget/Kurzbefehl, App-Eintrag bei Apple.

## Konto 1 = Besitzer (16.12. ~12:50 Wien, Auftrag 11:00) – ZUERST LESEN
- Aufnahme v4, Abschrift v2, Ordner v4 nach Hellzeile v10 gebaut (Commit 01eeefa5); Prüflauf grün: https://github.com/nielspiter/Neue-App/actions/runs/49786094338. Damit alle 7 Bildschirme auf Platz 1.
- Abweichungen: Aufnahme ohne Sprecherspur (Recorder trennt keine Stimmen) → Pegel + „n Stellen markiert“; „…“-Menü für Verwerfen; Ordner umbenennen neu.
- TestFlight 49784825109 erneut „Error Downloading App Information“ → App-Eintrag fehlt weiter (Frage mitschrift-appstore-eintrag).
- Astra-Läufe (gegenlesen.yml) zuletzt rot; frage-design-wortlaut-4 noch offen.
- 16.12. ~17:25: Store-Texte 8 Sprachen (`docs/store-texte.md`). Store-Fotos (`screenshots.txt`, store-<sprache>-1..5) nach Fix c4cc9895 (Beispieldaten je Sprache, Suche „Brandt“, keine Freigrenze-Zeile) neu: Lauf 49818416492 auf 1 Mac nach 75 min abgebrochen → neu mit 3 Macs: 49844786119 (`teile=3`). Fotos danach prüfen.
- 16.12. ~19:40: 40 Store-Fotos da und geprüft; 4 Fehler behoben (Commit 2177405b: Aufnahme zeigte immer „Deutsch“, fr-3 ohne Abschrift, „1 pasajes“, ES-Reiter getrennt → „Charlas“). Nach grüner CI Fotos neu: screenshots.yml mit auswahl=store-, teile=3, apps=Wortlaut (Eingaben als inputs[...]).
- 16.12. ~22:45: Alle 40 Store-Fotos neu und geprüft (4 Fehler weg). Rest: Datum im Gespräch war deutsch („Mi.“) → Commit c3bb84e8 (alle Datumsangaben in App-Sprache), Fotos danach in 3 Gruppen neu (Auswahl → immer nur 1 Mac; zwei Läufe auf demselben Zweig brechen sich gegenseitig ab).
- 17.12. ~00:05: Store-Fotos Fassung 2 fertig und geprüft (Datum je Sprache ok), auf Projektseite eingetragen.
- 17.12. ~01:40: Sichtbarer Name jetzt **Fonotinta** (Commit 6efa8276; Anzeigename, Texte 8 Sprachen, Bezahlseite, Export, Test). Vorprüfung in marke/namen-claude.md; amtliche Prüfung vor Einreichen. Store-Fotos zeigen den Namen kaum → nur bei Bedarf neu.
- 17.12. ~03:55: Beispiel-Gespräche mit festen Uhrzeiten (e868377b); Store-Fotos Fassung 3 (alle 40) fertig und geprüft.
- 17.12. ~04:25: Bezahlseite `.comparison` geprüft: Kern zeigt dort wieder den Abbuchungstag (trialNote) → ehrlich, kein Handlungsbedarf.
- 17.12. ~18:00 (Auftrag ENTSCHEIDUNGSWEG): BEGRUENDUNG.md + VORSTELLUNG.md fertig; Fragen mit Empfehlung entschieden (Preis 4,99/29,99 €, iCloud mitsichern); Datenschutz/Hilfe auf Fonotinta; Bezahlseite-Text korrigiert (3 Gespräche/Woche gratis), CI grün 50099865963. TestFlight 50087315854: gebaut, Upload scheitert (App-Eintrag fehlt → FUER_NIELS_AM_ENDE.md). Offen laut BEGRUENDUNG Teil C: Bezahl v5 nicht gebaut (Tabelle), keine Code-Schalter für Aufnahme/Suche.
- Nächstes: sobald App-Eintrag da → testflight.yml (app=Wortlaut) auf diesem Zweig; Name Fonotinta (Markenprüfung) in App einsetzen, sobald freigegeben.

## Teil 3 (Wecker, 15.12. ~02:45 Wien) – Nachtrag, weil Teil 4 im Nutzungslimit ist (kein eigener Wecker)
- Astra R3 + Logo R1 ausgewertet (`entwuerfe/abstimmung.md` unten): **Einigung für alle 7 Bildschirme**, **Suche jetzt v2** (statt v5); **Logo C „Tintentropfen“** gemeinsam.
- **Erledigt 15.12. ~03:45:** Suche in der App auf v2 umgebaut (SearchView: Feld oben, „N Stellen in M Gesprächen“, Gruppen je Gespräch, Zeitspalte + Sprecher, ganze Zeile tippbar, Text 17 pt; neuer Schlüssel search.places in 8 Sprachen), Prüflauf gestartet.
- **Erledigt 15.12. ~04:45:** Prüflauf 49447905478 grün (Suche v2). Logo C2 (ein Wellenzug → Schriftzeile, Dunkelfassung heller #B54BC4) als App-Symbol: `marke/logo/fonotinta-C2-*.svg`, `node marke/logo/icon.js` schreibt Resources/…/icon.png.
- **Erledigt 15.12. ~07:40:** Ich-Bildschirm: Vertrauenssatz „Ton und Abschrift bleiben auf diesem iPhone.“ (8 Sprachen), „Alle Gespräche löschen“ in eigenem Abschnitt in Rot (mit Rückfrage). Astra R4 `frage-design-wortlaut-4` (v10, Kopiertinte, Blindtest Standard) eingereiht.
- Nächster Schritt (Teil 4 oder wer den Wecker hat): Astra-Verbesserungen (Aufnahme/Suche/Ich/Ordner) einbauen, Logo C überarbeiten
  (ein Wellenzug → Schriftzeile; Dunkelfassung hell) und als App-Symbol übernehmen, Astra nach „Kopiertinte“ fragen (R3 sah noch Orange). Prüflauf.

## Teil 4 (session_017o49zCssnNF5CR4Dw8e2RP) · Stand 15.12. ~00:35 Wien – ZUERST LESEN
- **Design Platz 1 (Annahme): Hellzeile v10** (`entwuerfe/bilder-v10/`, themes.js `hell` ★, CSS-Blöcke „Hellzeile v8/v9/v10“ in build.js, Verlauf in `entwuerfe/abstimmung.md`).
  Grund #FAFAFB, Flächen weiß mit Haarlinie #E6E7EB (kein Schatten), Text #111827, Grau #5B6270, **Akzent „Kopiertinte“ #8C1C9A** (Tönung #F6E3F8), Löschen Rot #D92D20,
  Schrift **Gantari** (OFL, Google Fonts → als TTF in Resources/Fonts + UIAppFonts), Radius 18, Aufnahmeknopf Radius 14 mit Zeilen-Zeichen (Strich + Punkt).
  Markenzeichen: Zeitspalte mit Uhrzeiten, Sprecherspur je Gespräch, Datenkarte „Nirgendwohin. 0 Byte“.
  Orange aufgegeben: im Stilregister zuerst an Estimaro (Fundwert) vergeben. Stilregister (cznay1) nachgezogen.
- Bildschirme: Start v3 · Aufnahme v4 · Abschrift v2 · Ordner v4 · Suche v5 · Bezahl v5 · Ich v2 (screens.js `empf`).
- Astra: `frage-design-wortlaut-3` (Bilder auf v10 getauscht, Auftrag angepasst) und `frage-logo-wortlaut-1` (Claude-Logos A–D in Kopiertinte, `marke/logo/`)
  stehen in anfrage.txt (cznay1, Warteschlange ~90). Ergebnisse unter docs/qualitaet/gegenlesen/frage-design-wortlaut-3.md bzw. frage-logo-wortlaut-1.md abholen.
  Claude-Logo-Favorit: **C „Tintentropfen mit Welle“**.
- **Nächster Schritt: Bau** – Recipe.swift-Palette v10, Gantari einbinden, Bildschirme nach Platz 1, Beispieldaten wie in v10, ein Prüflauf (kein Push während Bau läuft).
- Wecker: Teil 3 hatte keinen neuen Wecker anlegen dürfen; Teil 4 legt keinen eigenen an (Regel 15:10). Die Steuerung hängt „Wecker › Mitschrift (Wortlaut)“ um.

---
## Für den Nachfolger (Teil 4) – Vorgänger Teil 3 = session_017o49zAKyqsurxhzGjjjWyj · Stand 15.12. ~00:15 Wien – ZUERST LESEN
- Auftrag unverändert: koordination/start-konto2/mitschrift.md (cznay1). **Wecker NICHT umgehängt** (Anlegen eines neuen Weckers wurde abgelehnt): trig_01DFBeNyKm854jvVRrFhAXbH weckt weiter Teil 3; Teil 3 bleibt dann still, solange Teil 4 arbeitet. Teil 4 bitte eigenen Wecker anlegen oder die Steuerung umhängen lassen.
- Nächster Schritt: Astra R3 abholen, dann Hellzeile v8 (To-do am Ende von entwuerfe/abstimmung.md), Blindtest Claude + Astra nach DESIGN_STANDARD §4; parallel Logo-Runde; dann Bau.
- **Inhaber-Projektstandard Design** (koordination/DESIGN_STANDARD.md, 14.12. 23:25/23:35) hat Vorrang: hell wie Cal AI, keine Grün-/Erdtöne als Grund, keine Serifen/Stempel,
  eine frische Akzentfarbe. Stenoblock (Salbeigrün) ist damit raus, obwohl Claude + Astra sich geeinigt hatten. Astra R2 gestrichen.
- Neuer Grundstil **Hellzeile** (themes.js `hell` ★, CSS-Block „Hellzeile (v7)“ in build.js, Bilder `entwuerfe/bilder-v7/`): #F6F7F9, weiße Karten 20 px, Inter/SF Pro,
  Pillen schwarz, Akzent Aufnahme-Orange #FF6B1A. Im Stilregister eingetragen.
- Claude-Blindtest: leicht ja, Otter-nah nein, aber **„eher KI-Standard“** → v8 nötig; To-do-Liste am Ende von `entwuerfe/abstimmung.md`.
- Astra R3 `frage-design-wortlaut-3` eingereiht (Zuordnung: Aufnahme A=v2/B=v4, Suche A=v5/B=v2, Ich A=v2/B=v5). Ergebnis abholen: docs/qualitaet/gegenlesen/frage-design-wortlaut-3.md.
- Bildschirme (Annahme): Start v3, Aufnahme v4, Abschrift v2, Ordner v4, Suche v5, Bezahl v5, Ich v2 (+Datenkarte).
- **Name:** gemeinsamer Platz 1 **Fonotinta** (Astra 1., Claude zugestimmt; Ersatz Silabro), Websuche ohne Treffer; Markenprüfung offen (HUERDEN.md). `marke/namen-runde1.md`,
  SOLL.md Abschnitt „Marke und Gestaltung“. Nächste Stufe: Logo/Symbol (Claude ≥ 3 + Astra ≥ 3, frage-logo-wortlaut-1 – Präfix frage-logo- läuft bevorzugt).
- **Danach Bau:** Recipe.swift-Palette Hellzeile (Systemschrift, keine eigenen Fonts nötig), Bildschirme nach Annahme, Beispieldaten stimmig, ein Prüflauf.
- Neue Pflichtlektüre jede Runde: koordination/WUENSCHE_INHABER.md (cznay1).

## Konto 2 Teil 3 (14.12. ~23:00 Wien, Wecker) – überholt
- **Astra R1 ausgewertet** (`entwuerfe/abstimmung.md`): Astra wählt Stenoblock „beruhigt“ als Grundstil. Umgesetzt als `steno` ★ (`bilder-v6/`), Claude-Blindprüfung:
  **„Agentur“ – bestanden** (Sprecherspur dagegen KI-Standard).
- **Einig (Claude + Astra):** Grundstil Stenoblock beruhigt · Start v3 · Abschrift v2 · Ordner v4 · Bezahl v5. **Offen bis Astra R2** (`frage-design-wortlaut-2`, cznay1 anfrage.txt,
  Zuordnung `entwuerfe/astra-zuordnung-2.json`): Aufnahme v4/v2, Suche v2/v5, Ich v2/v5. Annahme bis dahin: Aufnahme v4, Suche v2, Ich v2 (Claude R2).
- **Nächste Runde:** Astra R2 abholen (docs/qualitaet/gegenlesen/frage-design-wortlaut-2.md) → Platz 1 festschreiben → Bau: Recipe.swift-Palette Stenoblock beruhigt
  (bg #EAF0E8, Text #16223A, Hauptknopf #16223A, Aufnahme #C8322B, Randlinie #2D4E86, Commissioner/Gantari als TTF + UIAppFonts), Bildschirme nach Platz 1,
  Inhaltsfehler aus abstimmung.md beheben, ein Prüflauf. Parallel Name (Favorit Ipsis, Astra `frage-name-wortlaut-1`).

## Konto 2 Teil 3 (14.12. ~21:45 Wien, Wecker)
- App-Store-Prüfung der Namen (Websuche, itunes.apple.com gesperrt): `marke/namen-pruefung.md`. **Verba raus** (es gibt „Verba: AI Meeting Notes“ = fast gleiche App),
  Verbatim/Dicto/Parlo/Sermo/Dixa raus. Vorläufiger Favorit **Ipsis** („ipsis verbis“), Markenprüfung offen.
- Astra wieder da (auftraege 20:20): `frage-design-wortlaut-1` und `frage-name-wortlaut-1` stehen in anfrage.txt; Ergebnisse unter docs/qualitaet/gegenlesen/ abholen,
  dann gemeinsame Bewertung (Name, danach Design Runde 2 mit Sprecherspur-Bildern `bilder-v5/`).

## Konto 1 (14.12. ~21:20 Wien, Wecker)
- Namensvorschläge Claude: `marke/namen-claude.md` (Favorit Verba; App-Store-Prüfung offen, itunes.apple.com hier gesperrt).
- Astra-Namensauftrag eingereiht: `docs/qualitaet/gegenlesen/eingabe/name-wortlaut-auftrag.md`, Zeile `frage-name-wortlaut-1` in anfrage.txt (cznay1). Ergebnis später in docs/qualitaet/gegenlesen/frage-name-wortlaut-1*.md; dann gemeinsame Bewertung (bis 3 Runden).

## Teil 3 (session_017o49zAKyqsurxhzGjjjWyj) – Stand 14.12. ~18:05 Wien, zuerst lesen
- Runde 1 erledigt: Plenarprotokoll mit den 5 Verbesserungen (`bilder-v4/`) und neuer Grundstil „Sprecherspur“ (`bilder-v5/`, in themes.js/build.js
  als `spur`, ★) blind geprüft → beide noch „KI-Standard“ (Sprecherspur nur knapp). Alles in `entwuerfe/bewertung-runde2.md`.
- **Annahme:** vorläufiger Platz 1 = Sprecherspur mit Varianten Start v3 · Aufnahme v4 · Abschrift v2 · Ordner v3 · Suche v2 · Bezahl v4 · Ich v2.
  Endgültiger Stil erst aus der Markenidee (SOLL 19:50).
- **Nächster Schritt:** Name → Markenidee → Logo (Claude allein, Astra gesperrt; später nachholen). ≥ 8 internationale Namen, Prüfung App Store
  (iTunes-Suche), Domains, 8 Sprachen; Ergebnis in `Apps/Wortlaut/marke/` + Abschnitt „Marke und Gestaltung“ in SOLL.md; Hürde Name/Marke in HUERDEN.md.
  Danach Grundstil aus der Markenidee (Hinweise 1–3 in bewertung-runde2.md), erneute Blindprüfung, dann Bau in Recipe.swift.
- Inhaltsfehler aus der Prüfung (Zahlen, doppelte Ordnerfarben, „Unbegrenzte“) beim Bau beheben – Liste in bewertung-runde2.md.
- Erzeuger: `render.js` schreibt nach `$OUT` (Standard bilder-v3).


---
## Für den Nachfolger (Teil 3) – Stand 14.12. ~17:40 Wien, zuerst lesen
- Vorgänger: session_017o49zB6LaUvVJJuCV4XweS (Teil 2). Auftrag unverändert: koordination/start-konto2/mitschrift.md (cznay1), Abschnitt 3 Vorrang, 4 jede Runde.
- **Astra ist gesperrt:** OpenAI-Guthaben aufgebraucht (HTTP 429 „credit_balance_exhausted“, Gegenlesen-Läufe ab ~16:19 UTC rot). Schon als Hürde in
  koordination/HUERDEN.md (Zeile „alle Apps (Astra)“). `frage-design-wortlaut-1` steht in der Warteschlange und läuft, sobald Guthaben da ist – nicht neu einreihen.
- **Nächster Schritt (Annahme, nie warten):** Platz 1 ohne Astra aus den zwei Claude-Bewertungen festlegen und als „Annahme“ in
  koordination/entscheidungen/wortlaut.md (cznay1) eintragen. Grundstil: Stenoblock fällt beim blinden Zweitbewerter als „KI-Standard“ durch →
  **Plenarprotokoll** (Zweitbewerter Rang 1, „Agentur“) oder Tonband (Rang 2). Vor dem Bau die 5 Verbesserungen aus `entwuerfe/bewertung-zweit.md`
  umsetzen (größere Schrift ≥ 15 pt für Fließtext/kursive Zitate, Vertrauen belegen statt stempeln, weniger Großbuchstaben-Überzeilen/Stempel/Haarlinien,
  Zeitspalte als EIN durchgezogenes Markenzeichen, feste Regeln für Umbruch/Kürzung). Erzeuger: `entwuerfe/quellen/v3/*.js` (Node + Playwright;
  `node build.js` schreibt auswahl.html/stile.json/varianten.json, `node render.js` die Bilder; Pfade absolut auf /home/user/Neue-App).
  Danach Zweitbewerter (Unter-Agent, nur Bilder) erneut: „KI-Standard oder Agentur?“ – nur „Agentur“ besteht.
- **Dann bauen:** Schriften als TTF (Google Fonts, OFL) nach `Resources/Fonts/`, `UIAppFonts` in project.yml (info.properties), Lizenztext mitliefern;
  Farben/Schriften/Ecken nur in `Sources/Recipe.swift` (Palette + paperTitle/paperHeading/paperCard); Bildschirme in `Sources/Views/` nach den
  Platz-1-Varianten (varianten.json). Ein Prüflauf. Graphit-Stand ist grün (Lauf 49320196847).
- **Neue Aufträge seit 18:35 (koordination/auftraege.md):** 18:35 Astra entwirft mit (blockiert durch Guthaben → später); 19:15 Hürden merken;
  19:30 Recherche-Mindestumfang (≥15 Videos, ≥40 Bewertungen, Hilfeartikel, App Store DE/US; prüfen, was für Otter fehlt);
  19:40 + 19:50 **internationaler Name** („Wortlaut“ ist deutsch!) + Logo + Markenidee, Reihenfolge Name → Markenidee → Logo → Grundstile →
  Bildschirme; Abschnitt „Marke und Gestaltung“ in SOLL.md; Rest in `Apps/Wortlaut/marke/`; Hürde Name/Marke in HUERDEN.md eintragen.
  Wenn der Name wechselt, Stilwelt danach ausrichten – Stil-Werte bleiben zentral, Umbau billig.
- Push-Regeln: kein Push während ein Bau läuft; Merges immer mit `-m "… [skip ci]"`; auf cznay1 `[skip ci]` verhindert auch den Gegenlesen-Lauf
  (dann `gh api -X POST repos/nielspiter/Neue-App/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1`).

---
## Jetzt (Konto 2, 14.12. ~16:20 Wien) – zuerst lesen
- Konto 2 hat Mitschrift übernommen (Startauftrag koordination/start-konto2/mitschrift.md, Commit b47583b3, Meldung „ÜBERNOMMEN“). Der Konto-1-Chat (session_01MbRKuCSqkD3c3u94dyZgvL) soll still enden; vor jedem Push trotzdem fetch + merge.
- CI: Lauf 49295848071 (9304911b) grün (Bau + Tests). Lauf 49311641889 (40cc2c1c, Graphit-Design) **abgebrochen, nicht rot**: Übersetzungen/Proxy grün, „App bauen (Wortlaut)“ nach 36 Min. Warteschlange abgebrochen („job was not acquired by Runner … capacity constraints macOS arm64“) – Graphit-Stand ist also noch NICHT kompiliert. Nächster Prüflauf mit dem nächsten Bau-Commit. Kein Push auf diesen Zweig, solange ein Bau läuft oder wartet.
- TestFlight 49301220227 gescheitert: „exportArchive Error Downloading App Information“ = App-Eintrag bei Apple fehlt. Frage an den Inhaber steht schon (koordination/projektseite/fragen/mitschrift-appstore-eintrag.json). Erst danach TestFlight erneut.
- Nächste Schritte (koordination/auftraege.md neueste oben, SOLL.md Nachträge 16:30–18:25 Wien): (1) Grundstile/Stilregister, Mindestabstand ≥4/6 sichtbar und ≥3/6 im Aufbau zu Otter, feste Bewertung A–F mit zweitem Bewerter → entwuerfe/bewertung.md; kein KI-Look (Blindprüfung) → Punkt in SOLL.md. (2) Design-Abstimmung mit Astra (Rahmen 40 $ gesamt) → entwuerfe/abstimmung.md; Platz 1 gilt als freigegeben → bauen. (3) Mit Platz 1 fertig bauen (Stil-Werte zentral in Recipe.swift), ein Prüflauf, TestFlight sobald App-Eintrag da. (4) Nach jedem Schritt UEBERGABE.md, VERLAUF.md, koordination/projektseite/projekte/mitschrift.json (cznay1) nachziehen.
- Verboten: send_message, send_later, ArtifactData, Workflow. Rückmeldungen nur als Dateien.
- **Nachtrag ~17:10 Wien:** Prüflauf 49320196847 (Graphit-Stand) **grün** (Bau + Tests). Neue Entwürfe: `entwuerfe/auswahl.html` (5 Grundstile
  Stenoblock★/Tonband/Untertitel/Plenarprotokoll/Kassette, 7×5 Varianten), `stile.json`, `varianten.json`, Bilder `bilder-v3/`; alte Seite
  `auswahl-v2.html`. Bewertung `bewertung.md` (+ `bewertung-claude.md`, `bewertung-zweit.md`): Zweitbewerter hält Stenoblock für KI-Standard →
  Empfehlung wechselt nach Astra wohl zu Plenarprotokoll oder Tonband. Stilregister (cznay1) eingetragen (Stenoblock mit Commissioner/Gantari,
  weil Rot+Schibsted schon Zyklusbuch). Astra Runde 1 blind: `frage-design-wortlaut-1` in docs/qualitaet/gegenlesen/anfrage.txt (cznay1), Bilder
  gemischt – Zuordnung Bildnummer→Variante: `entwuerfe/astra-zuordnung.json`. Warteschlange ~28 Aufträge; Ergebnis kommt als
  docs/qualitaet/gegenlesen/frage-design-wortlaut-1.md. Danach: abstimmung.md, Runde 2, Platz 1 bauen (eigene Schriften als TTF in
  Resources/Fonts + UIAppFonts in project.yml, Werte zentral in Recipe.swift).
- Lehre: Bei `git merge` immer `-m "… [skip ci]"` angeben, sonst löst der Zusammenführungs-Commit einen Prüflauf aus.
- Ergänzung Konto 1: Entwurfsseite `entwuerfe/auswahl.html` erfüllt 14:50/15:00, noch nicht 15:40–18:15 („Graphit“ = Systemschrift + weiße runde Karten → nach 16:30/18:15 B wohl ersetzen). Bezahlseite jetzt Kern-Aufbau `.comparison`; dabei fehlt die Zeile „erste Abbuchung am …“ – für ehrliche Bezahlseite prüfen. App-Symbol in Graphit neu (icon_motif.py).
---

## Neu (Konto 1, Chat „1 App-Programmierung › Mitschrift (Wortlaut)“, Nachfolger, Startauftrag koordination/start/mitschrift.md)
- Grundregel „Alles auf Auto“ (SOLL.md Nachtrag 14:00): Prüfläufe ohne Rückfrage. Alte Zeilen unten („kein Lauf ohne Ja“) sind überholt.
- Sprachauswahl in der App: `Sources/L10n.swift` (`AppLanguageChoice`, `T()` liest die gewählte Sprache), Ich › „Sprache der App“
  (Wie das iPhone + 8 Sprachen im eigenen Namen), Wechsel sofort (`RootView().id(appLanguage)`, Reiter bleibt über `@SceneStorage`).
  Getrennt davon Ich › „Sprache der Erkennung“ (jetzt auch pt-PT, nl-NL, pl-PL). Kern-Texte folgen der Wahl erst, wenn der Kern das kann
  (zentrale Aufgabe 04:40); eigene Kern-Überschreibungen (`kern.paywall.*`) gelten nach Neustart.
- Texte FR, ES, IT, PT, NL, PL (`Resources/<sprache>.lproj`), `CFBundleLocalizations` mit 8 Sprachen.
- `scripts/aktive_apps.txt` NUR auf diesem Zweig = Wortlaut (damit der Prüflauf nur Wortlaut baut). Vor dem Einmischen in den Sammelzweig zurücksetzen!
- Projektseite über Dateien: `koordination/projektseite/projekte/mitschrift.json`, Fragen `fragen/mitschrift-*.json`, Annahmen in
  `koordination/entscheidungen/wortlaut.md` (alles auf cznay1).

Bau-Chat „1 App-Programmierung › Mitschrift (Konto 2)“, übernommen von Konto 1 (Zugang 1) am 14.12.2026 auf Anweisung des
Inhabers (docs/abstimmung/an-zweiten-zugang.md auf cznay1, Nachtrag „Konto 2 übernimmt die Hauptarbeit“).
Zweig `claude/mitschrift-leitbild` (abgezweigt vom Sammelzweig `claude/project-thread-hebc7k`), App-Ordner `Apps/Wortlaut`.
Verfahren: `docs/LEITBILD_VERFAHREN.md` (cznay1). Aufnahme und Abschrift nur auf dem iPhone, nichts verlässt das Gerät.
Commits nur `[skip ci]`; kein Mac-/CI-Lauf ohne Ja des Inhabers (Regel 10.12.); nichts unter `scripts/` ändern; kein Wochenabo.

## Erledigt
- Schritt 1–2 (Konto 1): `LEITBILD.md` – Leitbild **Otter**, Abgleich Whisper Notes und Apple Sprachmemos. 6 Video-Links in
  `docs/leitbild/videos/auftraege.md` (Block 14.12. „Gesprächs-Mitschrift“), Auswertung durch den Video-Chat steht aus.
- Schritt 3 (Konto 1): `SOLL.md` – Menü Gespräche · Ordner · [● Aufnehmen] · Suche · Ich; Abschrift mit Apples Spracherkennung
  auf dem Gerät; Zusammenfassung nur mit Apples Modell auf dem Gerät; kein Proxy-Rezept.
- Schritt 4, Satz A (Konto 1): `entwuerfe/quellen/a/satz-a.html` – 16 Entwürfe (je Bildschirm A1/A2: Start, Aufnahme, Abschrift,
  Leiste, Ordner/Suche, Bezahl, Ich, Gesamt).

- Schritt 4, Satz B (Konto 2, zweites Modell unabhängig): `entwuerfe/quellen/b/satz-b.html` (Welt 1 „Tinte & Papier“, Welt 2 „Nacht & Bernstein“).
- Auswahlseite: `entwuerfe/auswahl.html` + `entwuerfe/README.md` (Rangfolge mit Begründung), Bilder `entwuerfe/bilder/`
  (gerendert mit Playwright aus den beiden Quell-Dateien). **Veröffentlicht (privat): https://claude.ai/artifact/JCZWKYbUDB1g8kooBXbzPZ**
  Platz 1 überall Satz B Welt 1 („Tinte & Papier“, passt zum Soll): Start-B1, Aufnahme-B1, Abschrift-B1, Leiste-B1, Ordner-B1
  (Suche nach Ordner-B2 in Welt-1-Farben), Bezahl-B1, Ich-B1, Gesamt-B1. **Wahl des Inhabers steht aus; bis dahin Platz 1.**

## Bau (Konto 2) – Platz 1 als vorläufige Wahl · erste Fassung vollständig, **noch nie kompiliert**
Alle Dateien angelegt (kein Mac/Swift in der Umgebung; Code von Hand gegen die Kern-Schnittstellen geprüft):
- `project.yml`, `Config/`, `Resources/` (Texte DE/EN inkl. Kern-Überschreibungen `kern.paywall.*` in Sie-Form,
  PrivacyInfo ohne gesammelte Daten, Symbol aus `icon_motif.py`), `APP.md`, `screenshots.txt`, `docs/wortlaut/`.
- `Sources/`: `Models.swift` (SwiftData), `Transcript.swift` (reine Logik), `Recorder.swift` (AVAudioEngine + Erkennung
  nur auf dem Gerät, Neustart nach `isFinal`, Abbruch nach 3 Fehlern; `Recorder.demo()` für Bildschirmfotos),
  `Player.swift`, `Summary.swift` (FoundationModels, iOS 26), `Export.swift` (TXT/SRT/PDF über Kern `ReportPDF`/M4A),
  `DemoData.swift`, `Recipe.swift` (Welt „Tinte & Papier“, `.dock`, `straightToScan`, `premium`), `WortlautApp.swift`.
- `Sources/Views/`: `RootView` (Leiste, Gratis-Grenze, Speichern, Bezahlseite einmal nach erster Abschrift),
  `ConversationsView` (Start-B1), `RecordView` (Aufnahme-B1), `TranscriptView` (Abschrift-B1 mit Sprecher-Auswahl,
  Markieren, Korrigieren, Teilen, Zusammenfassung, Abspielleiste), `FoldersView` (Ordner-B1), `SearchView` (Suche nach
  Ordner-B2 in Welt-1-Farben), `ProfileView` (Ich-B1 + Datenblatt; eigene Seite statt `CoreSettingsView`).
- `Tests/WortlautTests.swift`: Absätze, Zeittexte, Suche, Gratis-Grenze, Export, Dateiname, Titel, Speicherung.
- Unabhängige Durchsicht (zweiter Agent, 14.12. ~04:00 UTC): kein sicherer Übersetzungs- oder Testfehler gefunden; drei mögliche
  Laufzeitfehler behoben (Test mit eigenem Speicher, Löschen erst nach dem Schließen der Ansicht, Aufnahme startet nicht mehr
  nach Stopp während der Berechtigungsfrage). Bekannte Warnung: `.allowBluetooth` im iOS-26-SDK veraltet.
- Geprüft: `python3 scripts/check_strings.py` OK (Wortlaut ohne Warnung; „unbenutzt“ = dynamische Schlüssel).
- Gratis/Abo: 3 Gespräche je Woche frei, beliebig lang, Text/Ton teilen; Abo: unbegrenzt, mehr als 2 Ordner, PDF/SRT,
  Zusammenfassung.

## Wichtig für den Prüflauf
- `scripts/aktive_apps.txt` lässt die CI nur GainPlate und Wiederwert bauen. Für einen Prüflauf von Wortlaut muss die Steuerung
  (nicht dieser Chat, nichts unter scripts/ ändern) Wortlaut dort eintragen oder den Lauf anders freigeben. Kein Lauf ohne Ja.

## Offen (Reihenfolge)
1. Prüflauf (nur mit Ja; vorher Wortlaut in `scripts/aktive_apps.txt` durch die Steuerung). Erwartung: erste Übersetzungsfehler beheben.
2. Live-Aktivität/Widget/Action-Button-Kurzbefehl (eigenes Erweiterungs-Ziel) erst nach der ersten Testversion.
3. Ab iOS 26 `SpeechAnalyzer` statt `SFSpeechRecognizer` (bessere lange Aufnahmen).
4. Videos auswerten lassen (Reiter-Namen, Bezahlseite des Leitbilds), Preise nach Handbuch Teil E.
5. Frage für später: Aufnahmen aus der iCloud-Sicherung des iPhones ausnehmen? (Zurzeit nicht ausgenommen; Wortlaut selbst überträgt nichts.)

## Projektseite (koordination/PROJEKTSEITEN.md)
- Von Konto 2 aus nicht erreichbar (ArtifactData: „no such artifact … or no access“, 14.12. ~03:45 UTC). Die Seite liegt in
  Konto 1. Stand wird deshalb über koordination/meldungen/an-steuerung.md gemeldet; die Steuerung trägt ihn ein oder teilt
  die Seite mit Konto 2.
