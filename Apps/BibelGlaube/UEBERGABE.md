# Übergabe Bibel & Glaube (Bau-Chat, Zugang 2) · Stand 14.12.2026

## Stand 22.12.2026, Lauf 2 (gilt vor allem, was unten steht)
- Bibeltexte neu aus den Quelldateien, Beweis und Prüfsummen in `LIZENZ.md`, Werkzeuge in `tools/bibel/`.
- Eigene Begrüßung, Bezahlseite, Einstellungen; Umrechnung alter Markierungen; Serie nach Kalendertagen. Gründe und Startargumente: `APP.md`.
- Offen: Name und Anschrift auf den Webseiten `docs/bibelglaube/` (Inhaber); alles, was nur am echten iPhone zu prüfen ist (Kauf, Anruf beim Vorlesen, Mitteilungen).

Auftrag: Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md` auf `claude/project-thread-cznay1`, Tabelle Nr. 7, Rang 12).
Arbeitszweig `claude/bibel-leitbild`, abgezweigt vom Sammelzweig `claude/project-thread-hebc7k`. Commits nur mit `[skip ci]`.
Rahmen: Leitbild YouVersion (gratis), günstiger Versuch; nur gemeinfreie oder frei lizenzierte Bibeltexte (Lizenz in
LEITBILD.md belegen, sonst FRAGE); Lesepläne, Tagesvers, Notizen; kein Teilen über iCloud (Inhaber 13.12.: Nein).
Keine Foto-KI nötig (Rangliste: `foto_ki: false`).

## Stand
- Regeln gelesen; Vorlage fürs Vorgehen: Zweig `claude/fangbuch-leitbild`.
- Pause der Steuerung (14.12.) ist aufgehoben („Weiter“, 6. Bau-Chat).
- Netz: App Store, youversion.com, bible.com, ebible.org, YouTube gesperrt; auch Abrufe über Hilfswerkzeuge abgelehnt → nur Websuche.
  Hochladen auf `claude/project-thread-cznay1` (Meldungsdatei, Video-Auftrag) wurde vom Freigabe-Filter abgelehnt → Meldungen
  per Nachricht an die Steuerung; der Video-Auftrag steht als Text unten, bitte von der Steuerung eintragen lassen.
- Erledigt: `LEITBILD.md` (YouVersion, Menü Home·Bible·Plans·Discover·More, Abläufe, nie-ähnlich), `LIZENZ.md` (Luther 1912 und
  Berean Standard Bible gemeinfrei, mit Prüfsummen; Schlachter 1951 und KJV ausgeschlossen), Texte als `Resources/Bibel/*.tsv`
  (Werkzeug damals `werkzeuge/bibel_umwandeln.py`, ersetzt durch `tools/bibel/`), `SOLL.md`, `APP.md` (Preis 24,99 €/Jahr, 3,99 €/Monat, 7 Tage Test).
- Entwürfe: Auftrag `entwuerfe/AUFTRAG.md`; Satz A (dieser Chat, `werkzeuge/gen_a.py`) fertig in `entwuerfe/quellen/a/`;
  Satz B (zweites Modell, Generator `werkzeuge/gen_b.py`) fertig in `entwuerfe/quellen/b/`.
- **Entwurfsseite veröffentlicht: https://claude.ai/artifact/4RxgZeZDv8WHeQZ2EpJUVJ** (Quelle `entwuerfe/auswahl.html`,
  Erzeuger `werkzeuge/gen_auswahl.py`, Rangliste und Gründe in `entwuerfe/README.md`). Wahl des Inhabers steht aus.
  Platz 1 je Bildschirm: Start-B1, Lesen-B1, Leiste-B1, Plaene-B1, Geschafft-A1, Profil-B1, Gesamtbild-B1 („Papier & Tinte“:
  Cremepapier, Tannengrün, Gold für Serie/Rückstand, Serifenschrift zum Lesen).

- **Erste Fassung gebaut (14.12., ungeprüft durch Compiler, kein Mac/CI-Lauf ohne Ja):**
  `project.yml` (Bundle `com.nielspiter.bibelglaube`, keine Kamera), `Sources/` (Bible, Plans, DailyVerse, Models, Recipe,
  BibelGlaubeApp, Views: Root mit eigener Leiste, Today, Reader, PickerViews, Plans, Discover, Profile, Components),
  `Resources/Bibel/luther1912.txt|bsb.txt`, Texte DE/EN (`werkzeuge/texte.py` erzeugt beide Dateien – dort ändern, nicht
  in den .strings), App-Symbol (`icon_motif.py`; seit 17.12. ersetzt durch das Lucevia-Logo aus `marke/`), `Tests/BibelGlaubeTests.swift` (Verszahlen, Pläne, Aufholen, Suche,
  Tagesvers), `screenshots.txt`. Offline geprüft: `scripts/check_strings.py` OK ohne Warnung; kernimport (cznay1
  `koordination/zugang1/kernimport.py`) 1 Meldung „State“ = SwiftUI, Fehlalarm; quellwaechter 2 Treffer wie bei allen Apps.
- Platz 1 umgesetzt: Heute = Start-B1, Lesen = Lesen-B1 (Vers-Leiste unten), Stellenwahl = Leiste-B1, Pläne = Plaene-B1,
  Tag geschafft = Geschafft-A1, Ich = Profil-B1 (über `CoreSettingsView` mit eigenem Abschnitt), Farben „Papier & Tinte“
  (`Palette` in `Recipe.swift`, hell + dunkel).
- Gratis/Plus: Bibel, Suche, Tagesvers, Markieren, Lesezeichen, 1 Plan, 5 Notizen, 1 Gebet gratis; Plus = mehr Pläne,
  Notizen, Gebete, Notizen teilen. Abos `bibelglaube.premium.yearly|monthly` (24,99 € / 3,99 €, 7 Tage Test).
- Projektseite (ArtifactData PY2xeB2Wor974HWYvf41ii) ist von Konto 2 aus nicht erreichbar („no such artifact“) → Stand per
  Nachricht an die Steuerung.

## Stand 14.12.2026 ~14:30 Wien (Konto 1, Chat „1 App-Programmierung › Bibel & Glaube“)
- Sprachauswahl fertig: `Sources/L10n.swift` (`AppLang`, Schlüssel `app.language`; leer = wie das iPhone), Profil → Einstellungen → „Sprache“,
  Wurzel mit `.id(language)` + `.environment(\.locale, …)`; Bezahlseite und Abzeichen werden beim Wechsel neu erzeugt. Kern-Bildschirme folgen
  der Wahl erst, wenn der Kern-Auftrag 04:40 umgesetzt ist.
- 8 Sprachen: `werkzeuge/texte.py` erzeugt alle `.lproj` aus DE/EN-Liste + `werkzeuge/sprachen/<fr|es|it|pt|nl|pl>.json`
  (neue Schlüssel: in texte.py ergänzen, dann in allen 6 JSON-Dateien, sonst bricht das Werkzeug ab). Buchnamen als `book.<Kürzel>`.
  Übersetzt von einem Modell, gegengelesen von einem zweiten (6 Korrekturen).
- Bibeltexte: DE Luther 1912, EN BSB, FR Segond 1910, ES Reina-Valera 1909, IT Riveduta 1927, PT Almeida 1911 (seit 22.12., LIZENZ.md); NL und PL noch BSB (Aufgabe 30). Prüflauf 2 grün: 49294202424.
- Leseprüfung des Codes durch zweites Modell: keine sicheren Fehler. Prüflauf: Wegwerf-Zweig `claude/bibel-lauf` (nur `aktive_apps.txt`
  = BibelGlaube, nie einmischen), Handstart CI, Lauf 49290702600.
- Projektseite: `koordination/projektseite/projekte/bibel.json` (cznay1), Frage `fragen/bibel-appstore-eintrag.json` (App-Eintrag für TestFlight).

## Stand 14.12.2026 abends · Grundstil Laudes (ungeprüft durch Compiler, CI-Lauf steht aus)
Umgesetzt nach `entwuerfe/frage-entwuerfe.json`, je Bildschirm die Variante mit `marke: empfehlung` (gilt bis zur Wahl des Inhabers):
- Stil „Laudes – Morgenlicht“: `Palette` in `Sources/Recipe.swift` (hell = Entwurfswerte, dunkel = Nachtindigo #0E1220,
  Schrift #E6EAF4, Indigo #8E9BFF, Gold #E9B45A; Fließtext 15,5:1, Nebentext 8,9:1), Markierfarben neu, `AccentColor` Indigo,
  Theme `cornerRadius: 2` (übrige Theme-Felder wie zuvor, damit die angefragte VARIANTEN-Zeile gleich bleibt).
- Schriften: `Resources/Fonts/Literata-Variable.ttf`, `FamiljenGrotesk-Variable.ttf` (Google Fonts, OFL 1.1, Lizenz daneben
  als `OFL-*.txt`), `UIAppFonts` in `project.yml`, Zugriff über `AppFont` (`Views/Components.swift`, PostScript-Namen
  `Literata-Regular`, `FamiljenGrotesk-Regular`). Lesetext im Leser weiter über die Schriftgröße (Standard jetzt 18).
- Menüleiste „Lesebändchen“ + Zeile „Weiterlesen“ (`RootView`); im Leser ausgeblendet, Zurück-Knopf führt zum vorigen Reiter (`AppNav.returnTab`).
- Heute „Kalenderblatt“ (`TodayView`): Datum groß, Serie, Tagesvers mit Indigo-Strich, Kapitel des Plan-Tags einzeln abhakbar
  (neu: `PlanEnrollment.doneParts`, `PlanParts`; letzter Haken → „Tag geschafft“).
- Lesen „Leiste im Text“ (`ReaderView`): Werkzeuge unter dem gewählten Vers, unten Kapitel vor/zurück, Übersetzung als Zeile über dem Text.
- Stelle wählen „Zwei Spalten“ (`PickerViews`), Pläne „Heute fällig“ (`PlansView`, neu `PlanProgress.isDue`, `PlanLength`),
  Tag geschafft „Abgehaktes Kalenderblatt“ (`DayDoneView`), Ich „Suchen und nach Buch“ (`ProfileView`; Einstellungen samt
  Kern-Blöcken jetzt auf eigener Seite `SettingsPage`).
- 27 neue Texte in 8 Sprachen (`werkzeuge/texte.py` + `sprachen/*.json`), `check_strings.py` OK. 3 neue Tests (fällig, Teile, Längen).
Offen: erster CI-Lauf (Kompilierung); ob `.weight(...)` bei den variablen Schriften greift (sonst nur Normalgewicht);
Kern-Bildschirme (Fragebogen, Bezahlseite, Profil-Blöcke) nutzen Systemschrift und `backdrop: .plain` (Weiß statt #F2F5FA);
„ca. N Min.“ und Plan-Bilder aus den Entwürfen bewusst weggelassen (keine belastbaren Zahlen).

## Stand 14.12.2026 ~16:30 Wien · Konto 2 übernimmt (Startauftrag koordination/start-konto2/bibel.md, bis Mi 16.12. 9:00 Wien)
- Übernahme gemeldet (VERLAUF.md, koordination/meldungen/an-steuerung.md). Wecker „Wecker › Bibel & Glaube (stündlich)“ weckt diesen Chat.
  Verboten: send_message, send_later, ArtifactData, Workflow → Rückmeldungen nur als Dateien. Push nach cznay1 klappt jetzt.
- Design-Abstimmung Runde 1 (SOLL.md 17:00–18:15): Vergleichsbilder `entwuerfe/abstimmung/bibel-1..7.jpg` (M + A–D blind gemischt,
  Schlüssel `schluessel.json`), `bibel-grau-1/2.jpg` (Graustufen-Gegenprobe), Auftrag `design-bibel-auftrag.md`, Erzeuger
  `werkzeuge/gen_abstimmung_bilder.py`. Astra: Zeile `frage-design-bibel-1` in docs/qualitaet/gegenlesen/anfrage.txt (cznay1),
  Ergebnis kommt als docs/qualitaet/gegenlesen/frage-design-bibel-1.md; danach die Zeile mit „# erledigt:“ auskommentieren.
  Zweiter Bewerter Claude-Unter-Agent ohne Vorwissen → `entwuerfe/abstimmung.md`.
- Stilregister (cznay1) um Startaufbau und Diagrammart ergänzt; SOLL.md Punkt 9 „Kein KI-Look“.
- CI-Lauf 49318433968 (Laudes-Fassung, Zweig claude/bibel-lauf, von Konto 1 gestartet) wartet in der Schlange.
~17:00: **Einigung Claude ⇄ Astra in Runde 2** (entwuerfe/abstimmung.md mit Ergebnistabelle und Bedingungen). Gebaut: Tag geschafft = Stiller Abschluss
  (`DayDoneView`, Gedanke als Notiz am 1. Vers, Gratis-Grenze), „Heute lesen“, Ausgabe am Tagesvers. Astra-Runde-1-Zeile auf „# erledigt“, neuer Auftrag
  `frage-design-bibel-entwurf-1` (Astra entwirft selbst, 18:35) eingereicht → HTML aus docs/qualitaet/gegenlesen/frage-design-bibel-entwurf-1.md
  rendern (Apps/BibelGlaube/entwuerfe/astra/), dann Runde 3 über alle Entwürfe.
Nächste Schritte: offene Bedingungen aus abstimmung.md bauen (Lesen-Liste bei großer Schrift, Eingabefeld Stelle, Ich-Zugänge, Gebete kompakt auf Heute),
neuer CI-Lauf nach Lauf 49318433968; früher: Urteile beider Prüfer → abstimmung.md + `bewertung`/`abstand`/`einigung` in frage-entwuerfe.json; bei Abweichung
Runde 2 (Stellungnahme + Astra-Erwiderung, höchstens 3); Ergebnis bauen; CI-Ergebnis prüfen; NL/PL-Bibeltext (Aufgabe 30).

## Stand 14.12.2026 ~17:55 UTC · Übergabe Teil 2 → Teil 3 (Konto 2)
- Prüflauf 49318433968 (Konto 1) abgebrochen (Mac-Warteschlange, kein Codefehler). Neu: Zweig claude/bibel-lauf = aktueller Stand + aktive_apps
  „BibelGlaube“, CI-Lauf **49340321451** gestartet (enthält Stiller Abschluss, Heute lesen). Ergebnis prüfen; bei Fehler beheben, neuer Lauf.
- Astra: `frage-design-bibel-entwurf-1` (eigene Entwürfe, 18:35) steht offen in anfrage.txt; Gegenlesen-Lauf lief/stand an. Nie parallel
  starten (auftraege 20:20): nur dispatchen, wenn kein „Konzept-Gegenlesen“-Lauf läuft. Ergebnis docs/qualitaet/gegenlesen/frage-design-bibel-entwurf-1.md:
  HTML-Varianten nach Apps/BibelGlaube/entwuerfe/astra/ rendern (Stil-Variablen aus Astras Grundstil; Erzeuger-Muster werkzeuge/gen_abstimmung_bilder.py),
  dann Runde 3 blind über ALLE Entwürfe (Claude-Unter-Agent + Astra), Ergebnis ohne Rückfrage bauen. Zeile danach mit „# erledigt“ markieren.
- Offen aus Abstimmung (entwuerfe/abstimmung.md, Tabelle „Ergebnis“): Lesen-Aktionen als Liste bei großer Schrift, Eingabefeld „Joh 3,16“ in der
  Stellenwahl, Ich: Lesezeichen/Gebete als feste Zugänge + Datenschutzsatz „Ohne Konto. Deine Einträge werden lokal gespeichert.“, Heute: nächste Zeile
  „Psalm 24 lesen →“, Gebete nur als „Gebetsliste · n Anliegen“; Pläne: Rückstand ruhig statt Gold. Neue Texte FR–PL nicht gegengelesen.
- Neue Aufträge (koordination/auftraege.md, noch NICHT begonnen): 19:15 Hürden in koordination/HUERDEN.md; 19:30 Recherche-Mindestumfang
  (≥15 Videos, App Store DE/US, ≥40 Bewertungen …; Netz für youversion/App Store/YouTube hier gesperrt → als Hürde führen); 19:40/19:50 Name + Logo +
  Markenidee mit Astra (≥8 Namen, ≥3 Symbole, internationaler Name, Abschnitt „Marke und Gestaltung“ in SOLL.md, Ablage Apps/BibelGlaube/marke/), Astra-Rahmen 80 $.
- Wecker: „Wecker › Bibel & Glaube (stündlich)“ trig_01F3sG9uUiLXkb4ez3TL6KBQ weckt weiter Teil 2. Nachfolger Teil 3 (session_017o49zBkevqAAKyPokwWPyR) wurde wegen einer Sitzungsgrenze nicht gestartet und archiviert; Teil 2 arbeitet weiter (Verlauf wird automatisch zusammengefasst).

## Stand 14.12.2026 ~21:55 UTC
- CI-Lauf 49340321451: Bau-Schritt nach 90 Min ohne Mac-Runner abgebrochen (zweimal so) → Mac-Warteschlange voll, kein Codefehler. Später neu
  dispatchen (Zweig claude/bibel-lauf aus aktuellem Stand neu aufsetzen, nur aktive_apps.txt = BibelGlaube).
- Neu gebaut: Stellenwahl mit Eingabefeld (`RefParser` in Bible.swift, Abkürzungen Mt/Mk/Lk/Apg/Offb/1Mo…, Test `RefParserTests`), „Zuletzt
  gelesen“ als sichtbare Überschrift; Profil-Satz „Ohne Konto. Deine Einträge werden nur auf diesem Gerät gespeichert, nicht bei uns.“
- Astra-Zeile `frage-design-bibel-entwurf-1` steht noch offen (91 offene Zeilen in anfrage.txt, Läufe nacheinander).
- Neue Aufträge 19:50/23:40 (Videos bis 75, Bildschirm-Katalog, Name/Logo mit Astra) noch nicht begonnen.

1. Wahl des Inhabers zur Entwurfsseite abwarten und einarbeiten (bis dahin gilt Platz 1).
2. Ersten Bau nur mit Ja der Steuerung: die App steht nicht in `scripts/aktive_apps.txt` (darf von hier nicht geändert
   werden) → Steuerung muss entscheiden, wie gebaut wird. Bekannte Bau-Risiken zum Prüfen: Tupel in `BibleText`,
   `ForEach` über Indizes, `CoreSettingsView` mit eigener Liste, `.tsv` → `.txt` als Ressource.
3. Erledigt 14.12.: `docs/bibelglaube/privacy.html` und `support.html` (Vorlage Fangbuch; keine Übertragung, keine KI,
   Erinnerungen lokal, Teilen nur durch Nutzer). Offen nur die gelben Platzhalter (Name/Anschrift/E-Mail) wie bei allen Apps.
4. Angefragt 14.12. (per Nachricht an die Steuerung, Weitergabe an den Kern-Strang): VARIANTEN-Zeile
   `| Bibel & Glaube (Bibel, Lesepläne; keine Kamera, eigene 5er-Leiste) | classic | segments | rows | links | planThenMain | calm | calm | none | timeline | outlined | rounded, solid | plain | serif, semibold |`
   – Kombination mit keiner anderen Zeile gleich (geprüft gegen cznay1). Wartet auf Eintrag.
5. Leitbild am echten iPhone abgleichen (Video-Auftrag unten).

## Stand 16.12.2026 (Konto 1)
- Drei Bildschirme vorläufig nach dem Claude-Blindtest v2 umgebaut (Astra nicht erreichbar: OpenAI-Guthaben leer, Lauf 49783731176;
  nach Astra-Urteil Runde 2). Funktionen und Abläufe unverändert, nicht durch Compiler geprüft (CI steht aus).
  - Heute (`TodayView`) → „Das offene Tagesblatt“: große Tageszahl, Serie nur leise als Text, Tagesvers links in Literata mit
    Stellen-Link, Leseplan mit Buchrücken-Fortschritt (`BookSpines`), Kapitel weiter abhakbar, Hauptknopf „Psalm 24 lesen →“
    für das nächste offene Kapitel, Gebete nur als Zeile „Gebetsliste · n Anliegen“.
  - Pläne (`PlansView`) → „Kalender je Plan“: Plan-Auswahl oben (Indigo), Tagesraster (lange Pläne als 30-Tage-Ausschnitt,
    `PlanCalendar`), Karte „Heute lesen“ mit „Tag n lesen“, ruhiger Rückstand (Plan verschieben / Nachlesen), weitere fällige
    Pläne, neue Pläne nach Länge.
  - Tag geschafft (`DayDoneView` in PlansView.swift) → „Die fünfte Pfeife“: Schlagzeile, große Buchrücken mit Haken am
    geschafften Tag, „n von m Tagen gelesen · Noch k Tage“, Vers in Literata, Serie klein mit „seit dem …“, „Für morgen“,
    Erinnerung, Notiz freiwillig hinter „Gedanken notieren“, Hauptknopf „Fertig“.
- Neue Logik `Spines` und `PlanCalendar` (Plans.swift) mit Tests; 17 neue Texte in allen 8 Sprachen.

## Video-Auftrag (für docs/leitbild/videos/auftraege.md auf cznay1, Ablage docs/leitbild/videos/BibelGlaube/)
Bitte je Video: Menüleiste (deutsche Namen), Startseite, Lesen (Tipps), Vers-Leiste, Leseplan starten/abhaken/aufholen, Suche, Profil.
1. YouVersion Bible App Walkthrough – https://www.youtube.com/watch?v=DuCuAUQS6MU
2. How to Navigate Within the YouVersion Bible App – https://www.youtube.com/watch?v=eK0EhsJhYLQ
3. Start a Bible Reading Plan in the YouVersion Bible App – https://www.youtube.com/watch?v=z-z2YWYYLS4
4. YouVersion Bible App Basics – https://www.youtube.com/watch?v=FfXdZlanOAo
5. The expert guide to how to use the youversion Bible app easily – https://www.youtube.com/watch?v=MItGSvfGAbY

- Nachfolger gestartet 14.12. ~00:55 UTC: „1 App-Programmierung › Bibel & Glaube (Teil 2)“, session_017o49zCqviE2DxRt32i94BC.

## Offene Fragen
- keine
