# Übergabe Zyklusbuch (Chat „1 App-Programmierung › Zyklus & Baby“, Konto 1) · Stand 14.12.2026

Auftrag: `koordination/start/zyklus.md` (cznay1). Projekt-id „zyklus“, Projektseite https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-zyklus.
Grenze (fest): Gesundheitsdaten nur auf dem iPhone, keine Diagnose, nicht zur Verhütung, kein Schwangerschafts-Modus
(Geschwister-App „Schwangerschaft“). Arbeitszweig `claude/zyklus-leitbild` (von `claude/project-thread-hebc7k`).
Commits nur `[skip ci]`; nichts unter `scripts/` ändern; Kern nicht ändern; Regeln nur lesen (`git show origin/claude/project-thread-cznay1:<Pfad>`).

## Stand
- 28.12. (Zweig `claude/funktion-zyklus`, noch nicht übersetzt): Perioden aus Apple Health übernehmen (nur lesen), im Einstieg bei „letzte Periode“ und unter Ich → Daten. Braucht HealthKit an der App-ID.
- 28.12.: Mängel N1–N4, K1–K10 (Lauf 2) M1, M2, K11–K15 und (Lauf 3) M3, K16, K17, (Lauf 4) K18, K19 und Design E1–E5 der Nachprüfung bearbeitet (Regeln in `APP.md`, Abschnitt „Regeln seit der Nachprüfung“). Offen: Bau und Tests mit Xcode, Fotos, Prüfung am Gerät (Sperre, Abdeckung, Dateischutz), Ja des Inhabers zu den fruchtbaren Tagen, Marke, Anschrift.
- 14.12.: `LEITBILD.md` (Flo, Abgleich Clue; Funktionsliste F1–F19 mit jetzt/später/nie), `SOLL.md` (Menü Heute · Kalender ·
  [+ Eintragen] · Verlauf · Ich; Variante; Preis 35,99/6,99 vorläufig). Video-Auftrag (10 Links) in `docs/leitbild/videos/auftraege.md`;
  Auswertung landet in `docs/leitbild/videos/Zyklus/`.
- 14.12. (Nachfolge-Chat): Entwürfe fertig: `entwuerfe/` (Satz A `gen_a.py`, Satz B `quellen/b/` von einem zweiten Modell,
  Rangliste `rank.py` → `README.md`, `auswahl.html`). **Entwurfsseite (privates Artifact): https://claude.ai/artifact/M9YGakzTddWWj4ZoempDmc**
  Platz 1: Start-A1, Eintragen-A1, Leiste-A2, Kalender-A1, Verlauf-A1, Profil-B1, Gesamtbild-A1 (Leinen #F7F3EE, Pflaume #2B2233,
  Granat #A33A4A Periode, Salbei #3E8A80 fruchtbar). Leiste-A2 = Kern-`floating` (Pille + Eintragen-Knopf rechts), darum Platz 1.
  Wahl des Inhabers steht aus → bis dahin Platz 1.
- 14.12.: Bau begonnen: `Sources/CycleMath.swift` (Perioden aus Tagen, Zykluslängen ohne Ausreißer, Vorausschau Mittel der letzten
  6 Zyklen, Spanne bei Schwankung > 7 Tage, Eisprung −14, fruchtbar −5…+1, Verspätung, Phasen, Kalender-Projektion),
  `Sources/Models.swift` (SwiftData `DayLog`, `Flow`, 38 Merkmale in 8 Gruppen, `CycleSettings`, Schalter `FertileWindow.enabled`),
  `Tests/ZyklusTests.swift` (13 Fälle). Noch nie übersetzt (kein Mac, kein Swift hier).
- 14.12.: **Erste Fassung (Platz 1) geschrieben, nur offline geprüft:** `Recipe.swift` (Variante, Farben `Palette`, Abos 35,99/6,99,
  Fragebogen Begrüßung · Ziel · Zykluslänge · Periodenlänge · Geburtsjahr ab 16), `L10n.swift` (Sprachwahl „Wie das iPhone“ + 8 Sprachen,
  sofort über `.id(language)`), `ZyklusApp.swift`, `Diary.swift` (SwiftData-Zugriff, Periode beginnt/endet, Kalender-Übernahme,
  Demo-Daten), `ReminderPlan.swift`, `Report.swift` (PDF über Kern-`ReportPDF`, CSV), Ansichten `RootView` (Kern-`floating`,
  Eintragen rechts), `TodayView` (Wochenleiste, Tages-Ring, Kacheln, erste Periode nachtragen, Pause nach positivem Test),
  `EntryView` (Chips, Entwurf bleibt, „Speichern (n)“, Tag wählbar, Temperatur), `CalendarView` (Legende, bearbeiten, Tageskarte),
  `HistoryView` (Kennzahlen, Zyklus-Balken, Muster = Premium, Bericht-Blatt 3 Zyklen gratis / alle Premium), `MeView`, `PlanView`.
  Texte: `texte/de_en.py` + `texte/uebersetzt.json` → `texte/gen_strings.py` schreibt alle 8 `.lproj`. `project.yml`, `APP.md`,
  `PrivacyInfo.xcprivacy` (nichts erhoben), Symbol (`icon_motif.py`), `screenshots.txt`, `docs/zyklus/privacy.html` + `support.html`
  (Name, Anschrift, E-Mail trägt der Inhaber ein). Zyklus steht nicht in `scripts/aktive_apps.txt` (nichts unter `scripts/` ändern).

## Meilensteine bis zur Veröffentlichung (Schätzungen „ca.“)
| Meilenstein | Datum | Status |
|---|---|---|
| Leitbild + Soll | 14.12.2026 | erledigt |
| Video-Auswertung eingearbeitet | ca. 16.12.2026 | wartet auf Video-Chat |
| Entwurfsseite Platz 1–4 | 14.12.2026 | erledigt |
| Erste Fassung gebaut (Platz 1), offline geprüft | 14.12.2026 | erledigt (nie übersetzt) |
| Prüflauf GitHub + Testversion TestFlight | ca. 21.12.2026 | offen |
| Rückmeldung des Inhabers eingearbeitet | ca. 8.1.2027 | offen |
| App-Store-Texte, Bilder, Datenschutz | ca. 15.1.2027 | offen |
| Freigabe nach Messlatte + Ja des Inhabers | ca. 22.1.2027 | offen |
| Veröffentlichung im App Store | ca. 31.1.2027 | offen |

## Offene Fragen an den Inhaber (bis zur Antwort gilt die Empfehlung)
- Fruchtbare Tage anzeigen (geschätzt, nicht zur Verhütung)? Empfehlung: ja (Frage `zyklus-fruchtbar` auf der Projektseite).

## Konto 2 übernimmt (14.12.2026 ca. 19:00 Wien)
Chat „1 App-Programmierung › Zyklus & Baby“ in Konto 2 (Startauftrag `koordination/start-konto2/zyklus.md` auf cznay1), Wecker
„Wecker › Zyklus & Baby (stündlich)“ (trig_01FiqX5qcWSukwSRaH6TFwRn) bis Mi 16.12. 9:00 Wien. Diese Datei war seit Commit 59dbd50e durch einen
Ersetzungsfehler auf 3,6 MB aufgebläht (Block „Nächster Schritt“ zwischen jedem Zeichen); Inhalt am 14.12. wiederhergestellt.

Stand bei Übernahme (aus VERLAUF.md und Commits): Video-Auswertung eingearbeitet (e9cc112f); Entwurfsseite noch im alten Format (Satz A/B, Platz 1–4);
noch nicht umgesetzt: SOLL.md Nachträge 15:40–18:15 (5 eigene Grundstile, je Bildschirm 5 Varianten mit Marktführer, Bewertung A–F, Abstand,
Astra-Abstimmung, kein KI-Look). Zyklus steht nicht in der Bau-Liste der CI → noch nie übersetzt.

## Stand Konto 2 (14.12. abends)
- Entwürfe v2 fertig: `entwuerfe/v2/` (5 Stile, 5×5 Varianten, Bilder, Graustufen-Bogen). Platz 1: Stil Taschenkalender, jeweils Variante 2
  (`entwuerfe/bewertung.md`, zwei Bewerter; Graustufen: klar andere App). Stilregister + Frage `fragen/zyklus-entwuerfe.json` (erledigt, vorab freigegeben) auf cznay1.
- Astra Runde 1 angemeldet: `frage-design-zyklus-1` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1), Bilder unter `eingabe/zyklus/`.
  Ergebnis kommt nach `docs/qualitaet/gegenlesen/frage-design-zyklus-1.md` (Lauf nimmt je 8 Aufträge; Warteschlange lang). Dann Runde 2/3 → `entwuerfe/abstimmung.md`.
- Erster Prüflauf: Zweig `claude/zyklus-lauf` (nur Bau-Liste, NIE einmischen), Lauf 49319633276. Für neue Läufe: App-Zweig in zyklus-lauf übernehmen
  (`git merge`/reset auf zyklus-leitbild + Bau-Liste-Commit), pushen, kein zweiter Push während ein Bau läuft.
- Umbau der App auf Taschenkalender läuft (Palette, eigene Schriften Schibsted Grotesk / Sofia Sans Extra Condensed, 5 Bildschirme).

## Stand 14.12. ca. 17:20 Wien (Konto 2)
- Umbau auf Taschenkalender committet (a4ea981be): Palette, Typo-Stufen, eigene Schriften in Resources/Fonts (UIAppFonts), neue Datei Views/Taschenkalender.swift,
  5 Bildschirme neu, 34 neue Texte in 8 Sprachen. Unsicher für den Bau: eigenes Layout `LabelColumn`, `Text + Text`, `GraphicsContext.drawLayer`, accessibilityRepresentation.
- Prüflauf 2: Lauf 49327815107 auf claude/zyklus-lauf (4377247f7). Lauf 1 (49319633276, alter Stand) abgebrochen.
- Astra (cznay1 anfrage.txt): frage-design-zyklus-1 (Bewertung blind), frage-design-zyklus-entwurf-1 (Astra entwirft selbst), frage-name-zyklus-1 (Name + Symbol).
  Ergebnisse unter docs/qualitaet/gegenlesen/<name>.md; Astra-HTML zu Bildern rendern nach entwuerfe/astra/ (Vorlage v2/render.py), dann gemeinsame Bewertung.
- Recherche-Nachholung (SOLL 19:30) und eigene Namens-/Symbolvorschläge (SOLL 19:40) laufen über Helfer → Apps/Zyklus/recherche/ und Apps/Zyklus/marke/.
  Neue Video-Links aus recherche/VIDEOS-NEU.md in docs/leitbild/videos/auftraege.md (cznay1) eintragen.
- Hürden in koordination/HUERDEN.md (fruchtbare Tage, Marke, Datenschutz-Angaben).
- Inhaber-Auftrag 14.12.: 23 neue App-Chats + Wecker gestartet, 10 Wecker umgestellt (koordination/konto2-chats.md).

## Stand 14.12. ca. 23:15 Wien (Konto 2)
- Design-Abstimmung mit Astra: Einigung 2–2–2–4–3 (entwuerfe/abstimmung.md), eingebaut (d62d4213b), Prüflauf 3 läuft (Lauf 49396126317, claude/zyklus-lauf d5dd2f803).
- NEU bindend: koordination/DESIGN_STANDARD.md (23:25) – hell wie Cal AI, SF Pro, feine Karten, eine Akzentfarbe. Taschenkalender (Papier/Stempel/Rot) ist damit verboten.
  Akzent Koralle #F2655A im Stilregister reserviert. Entwürfe v3 laufen (Helfer → entwuerfe/v3/), danach App-Umbau (Palette/Typo in Recipe.swift + Taschenkalender.swift ersetzen,
  eigene Schriften Schibsted/Sofia aus Resources/Fonts + UIAppFonts entfernen, SF Pro nutzen), Astra bewertet v3 + entwirft mit (frage-design-zyklus-3 anlegen).
- Name: Astra Runde 1 = Ritmera, Kaleno, Orbinota; Claude = Calendula, Prevista, Ciclara. Runde 2 blind gemeinsam angemeldet (frage-name-zyklus-2, cznay1).
  Danach Symbol im neuen Standard (Koralle auf Weiß), Namen in AppConfig.displayName + Texte, Hürde Marke.

## Stand 15.12. ca. 03:45 Wien (Konto 2) – App heißt jetzt „Calendula“
- Name Calendula (Einigung mit Astra), Design v3/v3.1 nach DESIGN_STANDARD (hell, Koralle #F2655A nur Flächen, Text dunkle Koralle #B8392F/#F47A70,
  Markenzeichen Zykluslineal; Platz 1 Heute a, Eintragen a, Kalender a, Verlauf b, Ich a). Alles in entwuerfe/abstimmung.md.
- Code: ff76a5212 (Sources/Ruler.swift neu, Leicht.swift statt Taschenkalender, Symbol icon_motif.py → AppIcon/icon.png). Bundle-ID bleibt com.nielspiter.zyklus, Ordner bleibt Apps/Zyklus.
- Prüflauf 5 auf claude/zyklus-lauf gestartet (Läufe 3 und 4 abgebrochen, weil durch neuere Stände überholt). Letzter grüner Lauf: 49327815107 (Taschenkalender-Stand).
- Offen bei Astra: frage-design-zyklus-entwurf-1 (Astras eigene Entwürfe, alter Standard → nur noch Ideen).

## Stand 16.12. ca. 13:00 Wien (Konto 1 wieder Besitzer, Auftrag 16.12. 11:00)
- Prüflauf 5 war grün (49450015359), Bildschirmfotos 49452986564. Blindtest (entwuerfe/app-fotos/blindtest.md): „eher KI-Standard“.
- Blindtest-Korrekturen eingebaut (7fb881501): Zyklus-Bogen auf Heute (CycleArc in Leicht.swift), Eintragen mit Symbolen/Tönen, Kalender fruchtbar türkis,
  Verlauf-Balken = Zykluslänge, Ich-Kopfkarte, Name auf Begrüßung (.showcase), Texte gekürzt, Bezahlseite ehrlich („Kinderwunsch-Auswertung“ gestrichen,
  „Muster rund um die Periode“). Durchsicht zweites Modell: keine Baufehler. Prüflauf 6: Lauf 49788435814 auf claude/zyklus-lauf (9d84a301d).

## Stand 17.12. ca. 03:30 Wien (Konto 1)
- Prüflauf 7 grün (49819906814). Fotos nach drei Abbrüchen ohne Mac nachts geglückt (49950766775) → entwuerfe/app-fotos-v4/ + Blindtest v4
  (teilweise leicht, eher KI-Standard, nicht Flo-ähnlich). Korrekturen eingebaut (Bogen-Beschriftung, Doppelangaben, Speichern-Abstand, Hedging).
- Prüflauf 8 mit Fotos: Lauf 49960286517 (claude/zyklus-lauf 61cfd12e0, Commit-Nachricht „[fotos]“).
- Astra nicht verfügbar (OpenAI-Guthaben erschöpft) → Blindtests nur Claude-Unter-Agent.
- Kern-Themen (nicht änderbar): Zeile „Beispielpreise, nur für Bildschirmfotos“ auf der Bezahlseite in Store-Fotos; Begrüßung ist Kern-Vorlage.

## Stand 17.12. ca. 10:30 Wien (Konto 1)
- Begrüßung mit Zyklus-Bogen-Bild (Prüflauf 9 grün). Übersetzungen gegengelesen (texte/gegenlesen-2026-12-17.md, 63 Korrekturen), Einzahl „1 Tag später“.
- Prüflauf 10 grün (50010309629). Aufgabe an Inhaber: fragen/zyklus-appstore-eintrag.json (App-Eintrag com.nielspiter.zyklus).

## Stand 18.12. ca. 11:30 Wien (Konto 1)
- Regel „nie Niels fragen“: Apple-Eintrag in koordination/FUER_NIELS_AM_ENDE.md (Calendula · com.nielspiter.zyklus · zyklus · Deutsch), Frage geschlossen.
- BEGRUENDUNG.md (je Bildschirm, Alternativen, vorbereitet) und VORSTELLUNG.md geschrieben. Werkzeuge Taste + verification übernommen.
- Fruchtbare Tage Himmelblau statt Türkis (Abstand zu Flo), Bezahlseite Symbol chart.bar.doc.horizontal, Erinnerungstext klarer (b4976c535 ff.) – noch nicht gebaut.
- TestFlight-Versuch: Lauf 50266432458 (queued; scheitert vermutlich am fehlenden App-Eintrag → später erneut).

## Stand 18.12. nachmittags (Konto 1)
- Fotos v6 (Himmelblau) gemacht, Blindtest v6: teilweise / eher KI-Standard / nein (entwuerfe/app-fotos-v6/blindtest.md).
- Korrekturen 70c2918d6: eine Vorhersage-Quelle (NextPeriod), Dauer überall gleich, Abstand unten, Eintragen-Toolbar, Koralle einzige Handlungsfarbe (hell #C9463C), Orange weg, Bogen nur Zahl + eine Zeile, getönte Symbolkreise weg, neuer Test.
- Prüflauf 13 (50362507898) mit Fotos gestartet.

## Stand 18.12. ca. 21:00 Wien (Konto 1)
- Prüflauf 13 grün, Fotos v7, Blindtest v7 (teilweise / eher KI-Standard / teilweise ähnlich; Zahlen alle richtig).
- Korrekturen v7 3e8726b1a (Serifen-Titel, Bogen = ein Zyklus, Verlauf-Achse ab 20, Legende nur Vorkommendes, Ausfluss-Etikett, Eintragen-Speichern, Bezahlseite-Texte). Prüflauf 14 grün, Fotos v8 in entwuerfe/app-fotos-v8 – aber „Ich“ blieb leer (Log: „App läuft, Ansicht bleibt leer“).
- Verdacht: ChoiceChip singleLine mit minimumScaleFactor (Layout-Schleife) → entfernt 613e05226. Prüflauf 15 (50377304055) zweimal an GitHub-Störung gescheitert (git fetch abgebrochen), nicht weiter wiederholt.
- Versehentlich Zweig `x` angelegt, Löschen hier 403 → an Steuerung gemeldet.

## Stand 19.12. ca. 02:30 Wien (Konto 1)
- Blindtests v9–v16 mit je einer Korrekturrunde (Ringelblumen-Orange, eigene Blüte, Menüleiste classic ohne Mittelknopf, Tropfen-Stufen,
  Heute-Punkt einheitlich, Kalender-Bänder je Woche, Bericht-Text wahrheitsgemäß). Prüfläufe 17–25 grün (19 einmal Build-Fehler, sofort behoben).
- **Gestaltungsziel erreicht (Blindtest v16): hochwertig ja (knapp) / überwiegend menschlich / keine Verwechslung.** Letzte Fehler danach behoben (3f5427390), Fotos v17.
- VORSTELLUNG.md auf Stand 19.12. Bewusst beibehalten (Hin-und-her der Blindtests): Eintragen-Knopf getönt, Verlauf-Achse ab 20.
- TestFlight erneut versucht (Lauf 50424105044): Archiv gebaut, Upload scheitert weiter an „Error Downloading App Information“ (Apple-Eintrag fehlt).

## Stand 19.12. ca. 13:30 Wien (Konto 1)
- Prüfung Zugang 2 übernommen: Koralle laut Stilregister (Orange war vergeben), Titel ohne Serifen (Design-Standard), Kern-Texte in 8 Sprachen,
  FileTimestamp im Datenschutz-Manifest, Store-Texte an die Vorausschau angepasst, Abgrenzung zu Apple Health.
- Blindtests v19–v24; **v24: hochwertig ja / menschlich / keine Verwechslung** (Ziel innerhalb der Regeln erreicht), Feinschliff danach.
- Viermal leere Seite im Fotolauf (Ich, Verlauf, FR-Heute, Eintragen) = Layout-Schleifen (minimumScaleFactor in ViewThatFits, ViewThatFits
  bei wechselnder Breite, Canvas-Ausweichrechnung). Regel: so etwas nicht mehr verwenden; Fotos immer selbst ansehen. An Steuerung gemeldet.
- Prüflauf 34 grün, Fotos v25 (alle 12 vollständig). Kern-Befund BarHeightKey (72 pt) an Steuerung gemeldet.
- TestFlight 50484684645 (19.12. 13:00): Archiv gebaut, Upload wieder „Error Downloading App Information“ – Apple-Eintrag fehlt weiter.

## Stand 24.12. (Überarbeitung, noch nicht gebaut)
- Kern gehoben. Heute = Blüte (`FlowerModel`, `CycleFlower`), Bogen, Band und Lineal-Ansicht entfernt. `CycleStore` hält Einstellungen, Erinnerungen und den
  heutigen Tag an einer Stelle. Einträge überstehen einen Wechsel der Zeitzone (`DayLog.dayKey`, `Diary.realign`).
- Vorausschau erfindet bei Verspätung keinen neuen Zyklus; keine fruchtbaren Tage mit Pille. Neue Tests in `Tests/TagebuchTests.swift`.
- Zyklus steht jetzt in `scripts/aktive_apps.txt`. Zuerst prüfen: Bau, Tests, Fotos in größter Schrift.

## Nächster Schritt
1. TestFlight-Ergebnis prüfen. Scheitert der Upload wieder an „Error Downloading App Information“: Apple-Eintrag fehlt noch (FUER_NIELS_AM_ENDE, Abschnitt Apple-Einträge) → später erneut (testflight.yml, app=Zyklus, ref claude/zyklus-lauf).
2. Offen nur im Kern: Serifenschrift und Blüte auf Begrüßung/Bezahlseite, Leerraum Begrüßung, Fußfläche Bezahlseite.
3. Offen bei Niels: Apple-Eintrag, Marke, Ja zu fruchtbaren Tagen, Anschrift in der Datenschutzerklärung.
