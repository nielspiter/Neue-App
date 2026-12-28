# Übergabe Jagd-Karte (Bau-Chat „1 App-Programmierung › Jagd-Karte (Konto 2)“) · Stand 14.12.2026

Auftrag (Steuerung Konto 2, 14.12.2026, gilt als Anweisung des Inhabers): App „Jagd-Karte (neu, Apple-Karten, ohne Flurstücke)“
nach `docs/LEITBILD_VERFAHREN.md` (Tabelle Nr. 6) führen: Branchenführer bestimmen und erforschen, `LEITBILD.md`, Soll mit
Kernfunktionen und Menüführung des Branchenführers, eigenes Aussehen, Entwurfsseite (Platz 1–4 je Bildschirm), dann mit Platz 1
als vorläufiger Wahl bauen (wie Fangbuch). Rahmen: Karte mit Apple-Karten (MapKit), Reviergrenzen, Hochsitze, Abschüsse/Strecke,
Wild-Sichtungen; keine Flurstücke/Katasterdaten. Daten bleiben auf dem Gerät.

Arbeitszweig `claude/jagdkarte-leitbild` (von `claude/project-thread-hebc7k`). Commits nur `[skip ci]`; kein Prüflauf ohne Ja.
Regeln nur lesen: `git show origin/claude/project-thread-cznay1:<Pfad>`.

## 28.12.2026: Funktion
- Grenze aus KML oder GPX (`Sources/BorderFile.swift`): im Zeichnen-Feld „Aus Datei“, Vorschau auf der Karte, gesichert erst mit dem Knopf.
  Beim Neuzeichnen heißt er „Bisherige Grenze ersetzen“. KMZ und Dateien mit unlesbaren Punkten werden abgelehnt; Löcher in Flächen gibt es nicht.
- Ansitz: Temperatur und Regen für bis zu vier Stunden aus derselben Antwort von Apple Wetter (`WindStore.weather`), ohne weitere Anfrage.
- Am Gerät ungeprüft: Dateiauswahl (ob KML/GPX aus jeder Quelle wählbar sind) und echte Wetterwerte.
- Nicht gebaut: Weitergabe an Mitjäger (braucht den Inhaber).

## Aktuell (27.12.2026, Nachprüfung „Funktion nach Umbau“)
- N1 bis N13 umgesetzt, dazu: kein Eintrag in der Zukunft, Wischen in der Strecke fragt vor dem Löschen. Tests im Abschnitt „Nachprüfung 27.12.“.
- Offen: Name, Anschrift und Support-Adresse (Inhaber), Jagdzeiten (erst mit geprüfter Tabelle), Löschen einer Einrichtung und Apple Wetter am Gerät.

- M1 bis M3 (alter Wind, Alter der Vorhersage, laufender Ansitz in der Sicherung) und O1 bis O5 (gemeinsame Uhr, Wind im Abschuss wählbar, kleine Windpunkte) gebaut.

## Stand (22.12.2026, Prüfauftrag „ALLE APPS PRÜFEN“ Nr. 9 – fertig)
- Umgesetzt: P1–P4, P6, P7 (Funktion) und D1–D17 (drei Design-Blindprüfungen), drei Nachprüfungen durch frische Prüfer;
  Berichte auf cznay1 `koordination/pruefung-apps/JagdKarte*.md` und `design/JagdKarte*.md`. CI 50958651921 grün (15 Tests), Fotos aktuell.
- Kern 22.12. (8 Sprachen) übernommen. Kern-Befunde Bezahlseite/Begrüßung an Steuerung gemeldet.
- Offen nur durch Niels: P5 Jagdzeiten (Netzfreigabe Gesetzestexte), App-Eintrag bei Apple → dann `testflight.yml` app=JagdKarte
  (Berechtigungs-Schritt für Apple Wetter ist eingebaut). Jede Runde `apple-setup.yml` prüfen.
- Am Gerät zu prüfen (TestFlight): Ortswahl, Apple-Wetter-Berechtigung, Namen-Ausblenden auf der Karte.

## Stand 21.12.2026 (Zugang 2 = Besitzer seit Auftrag 20.12. „Zugang 1 Sparmodus“)
- App fertig gebaut, Prüflauf grün (CI 50567630297), Design-Blindtest bestanden, BEGRUENDUNG.md und VORSTELLUNG.md fertig.
- **TestFlight blockiert:** App-Eintrag bei Apple fehlt (apple-setup Lauf 50746188343: „fehlt JagdKarte (com.nielspiter.jagdkarte)“);
  steht in `koordination/FUER_NIELS_AM_ENDE.md`. Jede Runde erneut prüfen (`apple-setup.yml` per dispatch, ubuntu, billig); sobald da: `testflight.yml` app=JagdKarte.
- Jagdzeiten (31) blockiert: gesetze-im-internet.de vom Netz abgewiesen (403), Netzfreigabe steht bei Niels.
- 21.12.: Bildschirmfotos je Sprache (26): `screenshots.txt` Zeilen `L-<sprache>-…` (7 Sprachen × 5, Sprache über `-jk.language`);
  fertig (Lauf 50748767756, mit `-AppleLanguages`), Fotos in `docs/screenshots/JagdKarte-L-*`. Bezahlseite nur DE/EN (Kern) → gemeldet;
  Bezahlseiten-Fotos nur DE/EN im Store verwenden.
- 21.12.: Video-Abgleich (6) erledigt; neu Fadenkreuz in der Kartenmitte beim Zeichnen/Verschieben (baute im Fotolauf fehlerfrei; Tests vor TestFlight im CI).

## Stand
- 14.12.: Zweig angelegt, Regeln gelesen, Recherche Branchenführer läuft (Kandidaten: onX Hunt US, Jagdgefährte und Waidly DACH;
  Branchenreport 4.12.: DE-Apps „Jagdgefährte: Offline Karten“, ERFAHRUNG: „Waidly deckt fast alles gratis ab“).
- Meldung „übernommen“ in `koordination/meldungen/an-steuerung.md` (cznay1) eingetragen.
- Projektseite (Artifact PY2xeB2Wor974HWYvf41ii) ist aus Konto 2 nicht erreichbar („no such artifact or no access“):
  Stände deshalb nur über die Meldungsdatei; die Steuerung von Konto 1 überträgt sie.
- Vorschlag Aufbau-Variante (Abstand 8 von 15 zu jeder vergebenen Zeile, gerechnet aus `docs/VARIANTEN.md` auf cznay1):
  dock · segments · tiles · mittig · planThenMain · timeline · calm · none · cards · outlined · block, gradient · grouped · default, bold.

- 14.12.: `LEITBILD.md` (Leitbild Jagdgefährte, Abgleich onX Hunt, Gegner Waidly) und `SOLL.md` (Menü Karte · Strecke · [+] · Ansitz · Ich,
  Preis 22,99 €/Jahr, 2,99 €/Monat nach Preis-Regel). Video-Auftrag (6 Links) in `docs/leitbild/videos/auftraege.md` (cznay1).
- 14.12.: Entwürfe fertig (`entwuerfe/`, Satz A dieser Chat, Satz B zweites Modell Sonnet), Rangliste in `entwuerfe/README.md`.
  **Entwurfsseite: https://claude.ai/artifact/EC5T4SgGJZWNZYGr4n7igT** (privat in Konto 2; der Inhaber muss sie ggf. über „Teilen“ freigeben).
  Platz 1: Karte-B1, Abschuss-B1, Leiste-A1, Strecke-B1, Ansitz-B1, Ich-B1, Gesamtbild-A1 (Farben Rost/Dämmerblau). Wahl des Inhabers steht aus.

- 14.12.: **Erste Fassung gebaut** nach Platz 1 (offline geprüft: check_strings OK, kernimport 0 auffällig; quellwaechter
  2 Treffer wie bei Fangbuch, das Werkzeug erwartet Wiederwert-Regeln). Noch **nie kompiliert** (kein Mac, kein CI-Lauf ohne Ja).
  - `Sources/`: Game (Wildarten, Altersklassen, weidmännische Namen, Einrichtungen, Wind, Jagdjahr, Geo), Astro (Sonne NOAA,
    bürgerliche Dämmerung = Büchsenlicht-Richtwert, Nachtzeit § 19 BJagdG, Mond), Models (SwiftData: Revier, Facility, Harvest,
    Sighting; Tally/CSV), Recipe (Theme `.premium`, Variante, Abos, Bezahlseite, Fragebogen), WindStore (Wind von Hand, bis
    Mitternacht), LocationProvider.
  - `Views/`: RootView (Menü Karte · Strecke · [+] · Ansitz · Ich, Gratis-Grenzen 1 Revier/8 Einrichtungen), MapScreen (Karte-B1:
    Sitz-Karte mit Wind, Ringen, „Abschuss hier“; langer Druck = Eintrag; Revier zeichnen), Forms (Abschuss-B1, Sichtung,
    Einrichtung mit guten Windrichtungen), LogView (Strecke-B1), SitView (Ansitz-B1, Sonnenbogen, Strecke je Sitz = Premium),
    ProfileScreen (Ich-B1, eigene Seite statt CoreSettingsView wegen KI-Texten), PlanView, Support (Bildschirmfotos, Beispiel-Revier).
  - Texte aus `strings_gen.py` (eine Quelle, DE+EN; nach Änderung `python3 strings_gen.py` im App-Ordner).
  - Symbol (`icon_motif.py`), Tests (Sonne, Mond, Wind, Jagdjahr, Fläche, Streckenliste), `screenshots.txt`, `APP.md`,
    `docs/jagdkarte/privacy.html`, `support.html`.

- 14.12. (Konto 1, Chat „1 App-Programmierung › Jagd-Karte“): **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit **Sprachauswahl**
  im Profil (`L10n.swift`: `LanguageChoice`, `LanguagePicker`; Wurzel `.id(sprache)` + `.environment(\.locale)`). Texte: DE/EN in
  `strings_gen.py`, übrige in `i18n/<sprache>.json` (Quelle `i18n/quelle.json`), von Sonnet gegengelesen (17 Korrekturen); check_strings grün.
  Soll um Sprachen (9a) und 2. Schritt Web + Apple-ID + iCloud (9b) ergänzt. Gesprächsbuch `VERLAUF.md`. Projektseite:
  `koordination/projektseite/projekte/jagdkarte.json` (cznay1). **Ein Prüflauf gestartet:** https://github.com/nielspiter/Neue-App/actions/runs/49290014740

- 14.12. (Konto 1): **Entwürfe v3** nach SOLL 15:40/16:30 (`entwuerfe/v3/`: `stile.json` 5 Grundstile, `screens-1/2.json` 6 Bildschirme × 5
  Varianten mit Marktführer-Vergleich, `render.js` Vorschau, `bilder/`). Gegenprobe Sonnet: Gelb-Nacht ersetzt durch „Rotlicht“.
  Frage `koordination/projektseite/fragen/jagdkarte-entwuerfe.json`, Stilregister eingetragen. **Empfehlung „Drückjagd-Signal“** in der App
  (Farben `signal`/`ink`, Ecken 4, Symbol orange). Abschuss bearbeiten, Sicherung einlesen (Test), Datum in gewählter Sprache.

- 14.12. ~16:45 Wien (Konto 1, letzte Runde vor Übergabe): Einrichtung auf der Karte verschieben (Sitz-Karte → Pfeil-Knopf → Tipp
  auf neue Stelle), Store-Texte `STORE.md` in 8 Sprachen (gegengelesen). **Prüflauf 49315861589 läuft** (Stand ccbc9b29: Sprachauswahl,
  Abschuss bearbeiten, Sicherung einlesen + Test, Verschieben, Farbwelt Drückjagd-Signal) – Ergebnis bitte prüfen:
  https://github.com/nielspiter/Neue-App/actions/runs/49315861589 – **ohne Ergebnis abgebrochen**: GitHub fand 47 Min. lang keinen macOS-Rechner („not acquired by Runner … capacity constraints“), kein Fehler der App. Übersetzungen und Kern-Tests grün. Bitte neu starten (`gh api -X POST repos/nielspiter/neue-app/actions/workflows/ci.yml/dispatches -f ref=claude/jagdkarte-leitbild`). Konto 1 endet bis Mi 16.12. 9:00 still (Lastverteilung 18:05).
- 14.12. ~16:15 Wien (Konto 2, Wecker): **Konto 2 übernimmt Jagd-Karte bis Mi 16.12. 9:00 Wien** (Startauftrag
  `koordination/start-konto2/jagdkarte.md` auf cznay1). Meldung ÜBERNOMMEN gepusht; Projektdatei `koordination/projektseite/projekte/jagdkarte.json`:
  Aufgabe 32 erledigt, neue Aufgaben 37–40 (Design-Vorgaben 16:30–18:15). Vorgänger-Chat (session_017o49zAaicZh8vWFHXsVNs2) war über 150.000
  Tokens → Nachfolger „1 App-Programmierung › Jagd-Karte (Teil 2)“ session_017o49zBNvUh2GMPoUM8JjRV gestartet; neuer Wecker
  trig_01VDeWK6xs7bdxAj1nFctsAy weckt ihn stündlich. Der alte Wecker trig_01AYhwPVcZ7AZwfJxFg1VD7g (an den Vorgänger gebunden) ließ sich
  nicht löschen (Erlaubnis verweigert) – **Steuerung bitte löschen**; der Vorgänger endet bei jedem Wecken still, Teil 2 arbeitet.

- 14.12. ~16:45 Wien (Konto 2, Teil 2): **Aufgabe 37 erledigt** – `entwuerfe/bewertung.md`. Zwei Bewerter (dieser Chat + Unter-Agent ohne Vorwissen)
  nennen auf allen 6 Bildschirmen dieselbe beste Variante = bisherige Empfehlung (Mittel: Karte 86,5 · Abschuss 88 · Plus 86 · Strecke 86,5 · Ansitz 91 · Ich 78).
  Sichtbar 6/6 anders, Aufbau 3–5/6 anders (Ich knapp 3/6), Graustufen-Gegenprobe (`v3/pruefung/graustufen_x_y.jpg`): „klar andere App“, Eindruck „Agentur“.
  Markenzeichen: Wind-Kopf „SW 2 · 1 Sitz passt“ mit Büchsenlicht-Countdown; Sitz-Ampel mit Witterungsfahnen. Schwächste: Ich (6), Strecke (4) → in Aufgabe 39.
- 14.12. ~17:00 Wien (Konto 2, Teil 2): Neuer Auftrag 18:35 („Astra entwirft immer mit“): **Astra-Entwurfsauftrag gestartet**
  (`docs/qualitaet/gegenlesen/eingabe/design-jagdkarte-entwurf-auftrag.md` + `design-jagdkarte-entwurf/m-1..6.jpg`, Zeile `frage-design-jagdkarte-entwurf-1` in anfrage.txt,
  Lauf https://github.com/nielspiter/Neue-App/actions/runs/49326955105). Ergebnis kommt als `docs/qualitaet/gegenlesen/frage-design-jagdkarte-entwurf-1.md` (cznay1).
  SOLL.md Punkt 6a „Kein KI-Look“ mit Befund; Stilregister Jagd-Karte um Startaufbau/Diagrammart ergänzt.
- 14.12. ~17:45 Wien (Konto 2, Teil 2): **Astra blockiert** – OpenAI-Guthaben leer (`credit_balance_exhausted`, Läufe seit ~17:27 Wien gescheitert; unser Lauf
  49326955105 wurde vorher abgebrochen). Gemeldet in `koordination/meldungen/an-steuerung.md`. Aufträge bleiben offen in anfrage.txt (Entwurf + neu
  `frage-design-jagdkarte-name-1`, Commit mit [skip ci], läuft beim nächsten Lauf mit). Auftrag 19:50 (internationaler Name): SOLL 6b, `marke/NAME.md`
  („Jagd-Karte“ fällt durch; Claude-Empfehlung **Revira**, 2. Ventora; 8 Vorschläge mit App-Store-Suche). Projektdatei: Aufgaben 41 (Name), 42 (Markenidee/Symbol).
- 14.12. ~18:00 Wien (Konto 2, Teil 2): Astra wieder da (Auftrag 20:20); Lauf 49337277988 läuft, unsere offenen Zeilen (Entwurf, Name) laufen mit – Ergebnisse
  `docs/qualitaet/gegenlesen/frage-design-jagdkarte-entwurf-1.md` und `…-name-1.md` (cznay1) beim nächsten Wecken abholen. **Aufgabe 36 gebaut (nicht kompiliert):**
  `Resources/Fonts/` (Anton-Regular, Public Sans 400/600/800 als feste Schnitte aus der variablen Schrift, OFL-Texte, `LIZENZEN.md`), `UIAppFonts` in project.yml,
  `Sources/Fonts.swift` (`JKFont`, `.jkRole(...)` ersetzt in der App alle `.textRole(...)`; Kern-Bildschirme bleiben Systemschrift), Grundschrift `.font(JKFont.body)` an der Wurzel.
  Letzter grüner CI-Lauf: 49290279717 (12:50 UTC); 49315861589 wurde abgebrochen (kein Fehler). Nächster Prüflauf mit Aufgabe 40 gebündelt.

- 14.12. ~21:00 Wien (Konto 1, Wecker, Konto 2 seit 3 h ohne Commit): Prüflauf 49375734932 auf 5db41e5f gestartet – **wieder ohne Ergebnis**:
  „Kern-Tests“ und „App bauen“ bekamen 15 Min. lang keinen macOS-Rechner (GitHub „capacity constraints“), kein Fehler der App. Letzter grüner Bau
  bleibt 54a4932b (49290279717). Neu starten, sobald GitHub wieder Mac-Rechner hat (oder Mac-Bauer „[mac]“, wenn der Mac des Inhabers an ist).
- 14.12. ~21:45 Wien (Konto 2, Teil 2, nach Neustart des Arbeitsrechners): Astra-Warteschlange: `qa/gegenlesen.py` nimmt nur die ersten 8 nicht
  auskommentierten Zeilen von anfrage.txt und überspringt erledigte NICHT → 7 Zeilen mit vorhandenem Bericht als „# erledigt:“ markiert (cznay1 89aed6ff,
  Lauf 49385352801). Unsere Zeile `frage-design-jagdkarte-entwurf-1` steht jetzt an Platz 12 (zweiter Lauf), `…-name-1` weiter hinten.
  **Aufgabe 40 begonnen (nicht kompiliert, GitHub hat zurzeit keine macOS-Rechner):** `Views/Hint.swift` (`JKHint` mit Absperrband-Kante ersetzt beide
  `StateNotice`-Leer-Zustände), Plus-Menü neu nach Platz 1 „Daumen-Raster“ (Abschuss als großer Signal-Block unten, übrige als große Zeilen ohne Untertitel,
  3-px-Linien), `AppRecipe.onSignal` (Schrift auf Signal-Flächen, Kontrast geprüft). Offen in 40: Karte (Wind-Kopf + Sitz-Ampel-Reihe + 2 große Knöpfe),
  Abschuss-Daumen-Seite, Strecke große Zahlen/Striche, Ansitz Ampel groß, Ich mit Revierkarte.
- 14.12. ~22:15 Wien (Konto 2): Aufgabe 40 Teil 2 – **Ansitz nach Platz 1 „Ampel groß“** (nicht kompiliert): Kopf mit zwei großen Zahlen (Wind jetzt / Büchsenlicht bis
  + Restzeit, 3-px-Rahmen), Sitze als breite Felder mit Farbkante, Ampel-Wort als Etikett, Begründung; Sonnenbogen und Mond klein darunter, Ecken hart.
  Neue Texte `sit.windNow`, `sit.lightUntil`, `sit.remaining` in 8 Sprachen (i18n ergänzt, strings_gen gelaufen). Astra-Lauf 49385352801 läuft, unser Entwurf im nächsten.
- 14.12. ~22:45 Wien (Konto 2): **Name entschieden: VentoMap** (Astra-Bericht `frage-design-jagdkarte-name-1.md` auf cznay1; Claude schließt sich an, Einigung
  Runde 2, `marke/NAME.md`). Astra-Symbole A/B/C in `marke/astra/` (Vorschau). Hürde Marke in `koordination/HUERDEN.md`. App heißt im Code noch „Jagd-Karte“
  (Umbenennen: `CFBundleDisplayName`, Texte mit „Jagd-Karte“, Store-Texte, privacy/support – eigener Schritt nach dem Symbol).
- 14.12. ~23:00 Wien (Konto 2): **Symbol Stufe c**: 3 Claude-Symbole (`marke/claude/`), blinder Prüfer über alle 6 → Platz 1 Claude 3 „Hochsitz-Signal“ (19/25),
  Astras A fällt als Apple-Standard-Windsymbol durch (11). Verbessert zu 3b „Hochsitz mit Witterungskeil“. Astra-Runde 2 eingereiht (`frage-design-jagdkarte-symbol-1`).
  Protokoll `marke/SYMBOL.md`. 24 erledigte Zeilen in anfrage.txt markiert (Lauf nimmt jetzt 24 je Lauf).
- 15.12. ~00:00 Wien (Konto 2): **Symbol-Einigung:** Astra (blind, `frage-design-jagdkarte-symbol-1.md`) wählt wie der Prüfer Nr. 4 = Claude „Hochsitz“ (20/25);
  Astras Verbesserung `marke/astra/symbol-4b-kanzel-witterungsfahne.svg`, unsere `marke/claude/symbol-3b-…`. **Neuer Vorrang-Auftrag 23:25/23:35 Projektstandard
  Design** (`koordination/DESIGN_STANDARD.md`): weiß/kühl-hell, feine Karten R 20, SF Pro, EIN Akzent je App ohne Doppelung. Orange war schon vergeben (Zutatenklar,
  Estimaro) → **VentoMap-Akzent Gelb #FFC700 „Warnlicht“** im Stilregister reserviert (Gelb nur als Fläche, Schrift darauf schwarz; Hauptknopf schwarz).
  App umgestellt (nicht kompiliert): `Recipe.swift` (signal=Gelb, ink=Schwarz/Weiß, onInk, hairline, cardRadius 20; Theme accent=ink, Knopf capsule/solid,
  Ecken 20), `Fonts.swift` auf SF Pro/SF Pro Rounded + `.jkCard()`, Anton/Public Sans aus dem Bundle genommen (liegen in `entwuerfe/v3/schriften/`, UIAppFonts entfernt),
  Hinweis/Plus-Menü/Ansitz ohne dicke Rahmen und Großbuchstaben, Kontraste (Punkte, Plan, Schilder) angepasst.
- 15.12. ~02:30 Wien (Konto 2; Wecker 23:49–01:28 wegen Neustarts verpasst): **App-Symbol eingebaut** (Hochsitz mit Witterungskeil, Gelb #FFC700/Schwarz, ohne
  Verlauf; `icon_motif.py`, `make_icon.py … "#FFC700" "#FFC700"`, Kopie `marke/app-symbol-endfassung.png`). **Sichtbarer Name = VentoMap** (CFBundleDisplayName,
  `Recipe.displayName`, Standort-Text, alle Texte in 8 Sprachen, privacy/support.html). Unverändert intern: Ordner `Apps/JagdKarte`, appID `jagdkarte`,
  Bundle `com.nielspiter.jagdkarte` (App-Store-Eintrag noch nicht angelegt → Bundle könnte vorher noch auf `…ventomap` geändert werden, Frage an Inhaber/Steuerung offen).
  STORE.md/APP.md noch mit altem Namen (beim Store-Text-Schritt).
- 15.12. ~03:00 Wien (Konto 2): **Karte nach Platz 1 „Daumen-Karte“ im hellen Stil** (nicht kompiliert): `windHead` (feine Karte: gelber Windkreis, „SW 2 · Sitze passend: n“,
  „Büchsenlicht bis …“, Tippen = Wind wählen) ersetzt Wind-Kapsel und Grün-Hinweis; `seatStrip` (Sitz-Ampel-Reihe, waagerecht, nach Wind sortiert) unten, solange kein Sitz
  gewählt ist; Sitz-Karte mit `.jkCard()`. Neuer Text `map.fitShort` in 8 Sprachen. Offen im Design-Standard: Abschuss, Strecke, Ich, Blindtest, Entwurfs-Frage v2.
- 15.12. ~03:30 Wien (Konto 2): **Strecke nach Platz 1 „Große Zahlen“ im hellen Stil** (nicht kompiliert): Stückzahl groß und leicht (SF Rounded 56), je Wildart
  feiner gelber Balken auf grauer Spur und darunter die Aufschlüsselung „männl. Jährling 2 · weibl. Kitz 1“ (Verbesserung des Zweitbewerters). Offen: Abschuss, Ich.
- 15.12. ~04:00 Wien (Konto 2): **Ich nach Platz 1 „Große Felder“ + Revierumriss** (nicht kompiliert): Zahlen-Reihe oben entfernt (Kachel-Muster), Reviere als Zeilen mit
  kleinem Umriss des Reviers (`RevierOutline`, Fläche in gelber Tönung), Name, Einrichtungen, Hektar groß rechts. Damit sind alle 6 Bildschirme im hellen Stil umgestellt
  (Karte, Plus, Abschuss-Formular nur über Theme/Schrift – eigener Umbau zur „Daumen-Seite“ steht noch aus –, Strecke, Ansitz, Ich).
  Nächstes: Entwurfs-Frage v2 mit Bildern (HTML-Nachbau der neuen Bildschirme) + Blindtest Standard §4 (Unter-Agent + Astra), dann Abschuss-Daumen-Seite.
- 15.12. ~04:45 Wien (Konto 2): **Entwürfe v4** (Nachbau der gebauten Bildschirme im hellen Stil, `entwuerfe/v4/`), **Blindtest Runde 1 nicht bestanden** (6/10, „KI“;
  `entwuerfe/v4/blindtest.md` mit Plan Runde 2: Wind-Kompass je Sitz als durchgehendes Markenzeichen, Plus/Abschuss/Karte/Ich verfeinern). Astra-Blindtest
  `frage-design-jagdkarte-v4-1` eingereiht (Lauf angestoßen). Astras 12 Entwürfe (alte Regeln) gesichert und im neuen Stil gerendert: `entwuerfe/astra/`.
  Entwurfs-Frage `fragen/jagdkarte-entwuerfe-v2.json` (cznay1) angelegt, Status „offen“ bis der Blindtest besteht.
- 15.12. ~07:40 Wien (Konto 2; Wecker 04:49–07:28 wegen Neustarts verpasst): **Astra erneut ohne Guthaben** (Läufe seit ~04:30 Wien scheitern, z. B. 49479263314;
  „fernbedienung: Astra-Guthaben leer“) → unser `frage-design-jagdkarte-v4-1` (Platz 26 von 30 offen) wartet. Runde 2 ohne Astra begonnen: **`WindCompass`** (Support.swift,
  Sektoren der guten Windrichtungen + Witterungspfeil) ersetzt auf „Ansitz“ Randstreifen + Etikett (nur noch farbiges Wort) und den Ampelpunkt in der Sitz-Reihe der Karte.

- 16.12. ~12:45 Wien (Konto 1, **Besitzer ab 16.12. 11:00**): Prüflauf 49482561789 (Stand b0deb287) hatte **gebaut**; nur `testBackupRoundTrip`
  stürzte ab (ModelContainer wurde freigegeben, nur `.mainContext` gehalten) → behoben (361c5ceb), **Prüflauf 49788520189 vollständig grün** (Bau, 8 Tests, Kern-Tests).
  Astra weiter ohne Guthaben (Lauf 49783731176 heute 11:15: HTTP 429 insufficient_quota) → Blindtest Runde 2 vorerst nur mit Claude-Prüfer.

- 16.12. ~16:45 Wien (Konto 1): Plan Runde 2 umgesetzt (nicht kompiliert): Wahlfelder leicht (Nr. 3), Ich-Jahresbilanz (Nr. 5), Sitz-Reihe weich (Nr. 4).
  Prüflauf 49836043692 (d0f0da92) ohne Ergebnis: 52 Min. kein macOS-Rechner (kein App-Fehler) → neu gestartet: **Prüflauf 49849391261 (c737444f) vollständig grün**. Offen aus dem Plan: Höhenlinien/
  eigene Kanzel-Symbole (Nr. 4), Plus-Hintergrund unscharf (Nr. 2), Nachzeichnung (Nr. 6), dann v5-Bilder + Blindtest Runde 2 (Claude; Astra ohne Guthaben).

- 16.12. ~20:00 Wien (Konto 1): Plus-Menü auf Material (Nr. 2); Entwürfe **v5** (Nachbau des aktuellen Codes, `entwuerfe/v5/`); **Blindtest Runde 2
  nicht bestanden (7/10, „KI“ knapp)**, Plan Runde 3 in `entwuerfe/v5/blindtest.md`. Strecke: Altersklasse nicht doppelt, Teilen-Leiste frei vom Plus.

- 16.12. ~22:30 Wien (Konto 1): Runde 3 Nr. 5 (Texte) und Nr. 3 (Strecke-Zählfelder) umgesetzt, nicht kompiliert; Prüflauf 49900013121 (f983a5c3):
  App-Bau abgebrochen (kein macOS-Rechner), Kern-Tests grün → neu gestartet 17.12.: **Prüflauf 49934081926 (9c24681d) vollständig grün** (inkl. Nr. 2 Abschuss-Kopf, Nr. 4 Ich). Offen aus Runde 3: Nr. 1 Wind-Scheibe groß, Nr. 6 Kleinfehler; danach v6-Bilder + Blindtest Runde 3.

- 17.12. ~07:00 Wien (Konto 1): Runde 3 umgesetzt (Wind-Scheibe groß, Abschuss-Kopf, Strecke-Zählfelder, Ich aufgeräumt, Texte, Kleinfehler); Prüflauf
  49961444403 grün; danach Fehler aus dem v6-Nachbau behoben (nicht kompiliert). **Blindtest Runde 3 nicht bestanden (7/10, „KI“)** – Plan Runde 4 in
  `entwuerfe/v6/blindtest.md` (Abschuss und Ich im Aufbau neu, Plus leiser, Windscheibe mit Himmelsrichtungen).

- 17.12. ~07:30 Wien (Konto 1): Runde 4 begonnen – Wind-Scheibe mit N/O/S/W (Nr. 4), Abschuss: Stück in einem Schritt (`GameName.choices`, Nr. 1 Teil);
  **Prüflauf 49985763717 (89a36884) vollständig grün**. Offen Runde 4: Abschuss-Zusammenfassung Zeit/Sitz/Jagdart, Ich neu (Revier-Minikarte), Plus leiser, Kleinfehler.

- 17.12. ~13:00 Wien (Konto 1): Runde 4 umgesetzt (Abschuss: Stück in einem Schritt + Zusammenfassung; Plus leiser; Ich Minikarte; Windscheibe N/O/S/W; „Heute ▾“),
  v7-Nachbau, Nachbau-Fehler behoben (nicht kompiliert; heute 3 Läufe erreicht → Prüflauf morgen). **Blindtest Runde 4: 6/10, nicht bestanden**; Plan Runde 5
  und Kern-Befund (Mittel-Plus, Großbuchstaben-Köpfe) in `entwuerfe/v7/blindtest.md`.

- 18.12. ~01:30 Wien (Konto 1): Runde 5 umgesetzt (Karte hell/gedämpft + freie Sitz-Namen, Plus als Liste, Strecke-Teilen in Toolbar, Ansitz „heute“ einmal,
  Abschnittsköpfe ohne Großbuchstaben); **Prüflauf 50185477510 (38fea19f) vollständig grün** (enthält auch Runde 4). Nächster Schritt: v8-Bilder + Blindtest Runde 5.

- 18.12. ~03:00 Wien (Konto 1): **Blindtest Runde 5 BESTANDEN** (7/10, „menschlich“; `entwuerfe/v8/blindtest.md`). Entwurfs-Frage v2 auf „erledigt – vorab
  freigegeben“ mit v8-Bildern. Danach: Windrosen-Sektoren immer grün; Reviergrenze/Ringe auf heller Karte in Tinte – **Prüflauf 50203302370 (94421991) grün**. Stand ist bereit für TestFlight (wartet auf App-Eintrag).

- 18.12. ~05:45 Wien (Konto 1): App-Eintrag in App Store Connect fehlt weiter (apple-setup 18.12.). **WeatherKit ist an der App-ID com.nielspiter.jagdkarte bereits aktiv**
  (asc-faehigkeiten: „hat jetzt IN_APP_PURCHASE, WEATHERKIT“; Typ über die API nicht setzbar → Eintrag in scripts/asc_faehigkeiten.json wieder entfernt).
  Nächster Bau-Schritt Aufgabe 30: Wind-Vorhersage mit WeatherKit (Berechtigung `com.apple.developer.weatherkit` in project.yml/Entitlements).

- 18.12. ~08:00 Wien (Konto 1): **Aufgabe 30 Wind aus Apple Wetter** gebaut (opt-in, `WindStore.refresh`, Berechtigung in project.yml, Attribution, Test) –
  **Prüflauf 50234335782 (b68ae0a8) grün**. Datenblatt (APP.md) ergänzt: bei App Store Connect „Standort (ungefähr), nicht verknüpft, App-Funktion“ angeben.

- 18.12. ~08:45 Wien (Konto 1): Aufgabe 31 (geprüfte Jagdzeiten) **blockiert**: Netz der Sitzung sperrt www.gesetze-im-internet.de und
  www.rv.hessenrecht.hessen.de. Frage `jagdkarte-netz-jagdzeiten` (cznay1) und Meldung an Steuerung; keine Werte aus dem Gedächtnis.

- 20.12. ~03:00 Wien (Konto 1): Aufträge 18.12. (ENTSCHEIDUNGSWEG 8–17) nachgeholt: `BEGRUENDUNG.md`, `VORSTELLUNG.md`, `STORE.md` auf VentoMap,
  Abschnitt „jagdkarte“ + Apple-Eintrag in `koordination/FUER_NIELS_AM_ENDE.md`, Skills übernommen, Bildschirmfotos (`docs/screenshots/JagdKarte-*`) angestoßen.
  apple-setup 50566396185: App-Eintrag fehlt weiter → TestFlight bei jedem Wecken erneut prüfen (apple-setup, dann testflight.yml app=JagdKarte).

- 20.12. ~03:25 Wien (Konto 1): Bildschirmfotos ausgewertet und 5 Mängel behoben (Standortfrage im Fotomodus aus, Beispielpreis 22,99 €, Sitz-Karte einzeilig,
  Ringe-Symbol, Beispiel-Einträge versetzt). CI 50567630297 grün (Stand 240ad692b; danach nur Symbol/Beispieldaten, im Fotolauf 50568928088 fehlerfrei gebaut).
  Kartenfoto 3-karte zeigte einmal ungeladene Kartenkacheln (Simulator) → vor Store-Fotos neu aufnehmen.

## Nächster Schritt (Reihenfolge, jede Runde: fetch cznay1, `koordination/auftraege.md` lesen, dann hier weiter)
0. **Solange Astra blockiert ist: Aufgabe 40 bauen** (Platz 1 aus `entwuerfe/bewertung.md`, Kein-KI-Look-Befunde SOLL 6a, Schriften 36) –
   der Name bleibt bis zur Abstimmung „Jagd-Karte“ (zentral tauschbar). Jede Runde prüfen, ob Astra wieder läuft (`gh api …/workflows/gegenlesen.yml/runs`).
0. Design-Abnahme (DESIGN_STANDARD §4) erreicht. Als Nächstes: Prüflauf für die letzten Korrekturen, Astra-Blindtest nachholen sobald Guthaben, dann **TestFlight** sobald der App-Eintrag da ist; Restkritik aus `entwuerfe/v8/blindtest.md` als Verfeinerung; danach Wind-Vorhersage (30), Jagdzeiten (31), Bildschirmfotos je Sprache (26). (Alt: Plan in `entwuerfe/v4/blindtest.md` umsetzen (v5-Bilder + App), Astra-Ergebnis `frage-design-jagdkarte-v4-1.md` einarbeiten, erneut blind prüfen.
0a. **Design-Standard 23:25 fertig umsetzen:** Karte (Wind-Kopf + Sitz-Ampel-Reihe als feine Karten), Abschuss, Strecke, Ich; App-Symbol = Hochsitz
   (Einigung) in Gelb/Schwarz (`icon_motif.py`); Entwurfs-Frage `fragen/jagdkarte-entwuerfe-v2.json` (vorab freigegeben) mit Bildern; Blindtest Standard §4
   (Unter-Agent + Astra); Abstand Aufbau-Variante (`capsule, solid`) mit `docs/VARIANTEN.md` prüfen; Umbenennen auf VentoMap.
0b. ~~Symbol~~ entschieden (Hochsitz). Alte Notiz: **Symbol (Stufe c):** ≥ 3 eigene Claude-Symbole für VentoMap (SVG, 60 px erkennbar, hell/dunkel, kein KI-Look), blind gemeinsam mit
   Astras A/B/C bewerten (Unter-Agent + Astra-Runde), dann App-Symbol (`icon_motif.py`/Assets) und Umbenennen auf VentoMap.
1. **Astra-Entwürfe abholen** (Aufgabe 38, SOLL 18:35): Lauf prüfen; `frage-design-jagdkarte-entwurf-1.md` lesen, HTML-Blöcke + Astra-Grundstil nach
   `entwuerfe/astra/` (Variablen wie `v3/VERTRAG.md`), mit `v3/render.js`-Art zu Bildern rendern (Marke „Entwurf Astra“). Kosten-Zeile prüfen (`docs/qualitaet/kosten.md`).
2. **Gemeinsame blinde Wahl** über alle Entwürfe (unsere 4 je Bildschirm + 2 Astra, ohne Marktführer): Claude + Unter-Agent ohne Vorwissen + Astra
   (Auftrag `design-jagdkarte-auftrag.md`, ≤ 16 Bilder je Teil, Zeile in anfrage.txt, Commit OHNE [skip ci], sonst startet der Lauf nicht). Bis 3 Runden; Ergebnis
   `entwuerfe/abstimmung.md`, Felder `einigung` in der Entwurfs-Frage. Ergebnis ist vorab freigegeben (18:15 A / 18:35 Nr. 4): sofort bauen.
3. **Aufgabe 40 – bauen:** Platz 1 in die App (nur über `Recipe.swift`/Theme), dabei Kein-KI-Look-Befunde aus SOLL 6a (StateNotice-Leer-Zustände, Plus-Menü,
   Ich mit Revierkarte, Strecke als Striche); Aufgabe 36 Schriften Anton/Public Sans bündeln (OFL in `Resources/Fonts/LIZENZEN.md`). Ein Prüflauf je Testversion.
4. **TestFlight** (Aufgabe 24): wartet auf den App-Eintrag in App Store Connect (Frage `jagdkarte-appstore-eintrag`); danach `testflight.yml` mit app=JagdKarte.
5. Danach: Wind-Vorhersage (30), geprüfte Jagdzeiten (31), Store-Texte/Bildschirmfotos (26), Video-Auswertung lesen (6, `docs/leitbild/videos/JagdKarte/` auf cznay1).

Regeln: verboten send_message, send_later, ArtifactData, Workflow; kein Push während ein Bau läuft; nichts unter `scripts/` ändern (Ausnahme laut
Vorgänger: `scripts/aktive_apps.txt` nennt auf diesem Zweig nur JagdKarte); Kern nicht ändern; Commits mit `[skip ci]` und Mitautor-Zeile
(Ausnahme: Astra-Anfrage auf cznay1 ohne [skip ci]).

## Offene Fragen
- Keine an den Inhaber offen außer der Wahl je Bildschirm. Preis-Vorschlag 22,99 €/Jahr, 2,99 €/Monat steht als „schon erledigt“
  (Einspruch möglich). Name „Jagd-Karte“ ist Arbeitsname (Marke prüfen, Inhaber).
