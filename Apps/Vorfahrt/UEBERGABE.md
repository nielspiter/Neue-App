# Übergabe Vorfahrt (Führerschein-Theorie) · Konto 2

Zweig: `claude/fuehrerschein-leitbild` (von `claude/project-thread-hebc7k`). Projektdatei: koordination/projektseite/projekte/fuehrerschein.json (cznay1).
Entscheidungen: koordination/entscheidungen/fuehrerschein.md (cznay1). Wecker: trig_01GPbU4CDXrnG5R61dxJXxLE (Teil 5); alter trig_01WP5AwnHEW2Ky8FtkrHsfb2 (Teil 4) noch aktiv, Löschen war blockiert – Steuerung gebeten.

## Stand 28.12.2026 (Funktionsprüfung, FM1 bis FM3)
- FM3 gebaut: je Thema eine Seite zum Nachlesen (47 Punkte, jeder mit Paragraf). Quelle `tools/themen.py`. Aus jeder Frage nach dem Prüfen
  mit einem Antippen („Thema nachlesen“), dazu unter „Themen“ → „Kurz nachlesen“. Vor dem Prüfen bewusst nicht: Sonst stünde die Antwort schon da
  und die Prüfungsreife wäre zu gut.
- FM2 begonnen, nicht fertig: 13 neue eigene Fragen in den zwei dünnsten Themen (Umweltschutz 19 → 24, Eignung 22 → 30), jede mit Paragraf in der
  Erklärung; zusammen 266. Ziel 40 je Thema, es fehlen noch: Umweltschutz 16, Technik 12, Verkehrszeichen 11, Eignung 10, Betrieb 7,
  Gefahrenlehre 5, Vorfahrt 5. Verhalten hat 52. Neue Fragen ab den Nummern in `NEU_AB` (tools/fragen.py) brauchen eine Fundstelle.
- Für Umweltschutz gibt die StVO wenig her; für 40 Fragen braucht es auch StVZO, 35. BImSchV, Altöl- und Altfahrzeugrecht mit Beleg.
- Ältere Fragen mit gleichem Fragesatz und Schild, aber anderen Antworten: s02/s23 (Zeichen 267) und s03/s24 (Zeichen 250). Zusammenlegen oder umformulieren.
- Rechtsstand prüfen: Das StVG wurde am 12.05.2026 geändert (in Kraft ab 01.07.2026, Teile zum digitalen Führerschein ab 14.10.2026). Betroffen sein
  können Fragen und Seiten zum Mitführen des Führerscheins (b01, b15, Seite „Betrieb der Fahrzeuge“) sowie zu StVG §§ 4, 24a, 24c.
- FM1 (amtlicher Katalog) braucht den Inhaber.
- Offen: Der Volltext auf gesetze-im-internet.de war in der Sitzung gesperrt. Fundstellen sind nur teilweise über Suchauszüge belegt;
  vor der Veröffentlichung einmal gegen den amtlichen Text lesen, zuerst StVO §§ 15a, 17, 20, 39 Abs. 5, 40 Abs. 2 und 3.
- Offen: am Gerät ungeprüft (nicht übersetzt, Tests nicht gelaufen).

## Stand 22.12.2026 (Funktionsprüfung und Umbau, gilt vor allem darunter)
- Gebaut: echte Gratis-Grenze (15 Übungsantworten am Tag), Prüfungsreife aus eigenen Treffern je Lernstufe, Übungsprüfung mit Zurück, Markieren,
  Übersicht, Fortsetzen nach Neustart und Nachlesen, Prüfungsart Erweiterung, 58 Schilder mit Bedeutung, gezeichnete Kreuzungen, Erinnerung,
  Sprache der Fragen, dunkles Aussehen, eigene Ich-Seite, Straße als Markenzeichen (Themen, Heute, Plan, nach der Etappe).
- `scripts/aktive_apps.txt` auf diesem Zweig enthält „Vorfahrt“, sonst baut die CI die App nicht. Der alte Zweig `-lauf` wird nicht mehr gebraucht.
- Nach dem nächsten Zusammenführen muss der Vermittlungsdienst neu veröffentlicht werden (Rezept `fuehrerschein` Fassung 2: Antwort in der App-Sprache).
- Braucht den Inhaber: amtlicher Fragenkatalog samt Videos (Lizenz), Name und Anschrift auf der Datenschutzseite, App-Eintrag und Kaufartikel.

## Stand 14.12.2026 ~21:30 Wien
- Erledigt: Leitbild v1, Soll v1, Entwürfe v1 (entwuerfe/: stile.json, auswahl.html, 30 Bilder, bewertung.md, quelle/build.py erzeugt alles neu),
  Abstimmung Runde 1 (entwuerfe/abstimmung.md: Claude + Claude blind; Frage V2 fiel als „Kopie“ durch → V3).
- Gebaut (Fassung 1, Platz 1, Stil „Leitlinie“ zentral in Sources/Views/Style.swift): Heute, Frage (V3), Ergebnis, Themen, Schild-Kamera, Ich;
  Lernkern Sources/Logic (Questions, Leitner, Exam = Prüfungsregeln/Prüfungsreife/Tagesetappe, Store = Lernstand als JSON auf dem Gerät).
  Fragen: tools/fragen.py → Resources/Fragen/fragen-de/en.json (46 eigene Übungsfragen). Texte: tools/texte.py → 8 Sprachen (174 Schlüssel).
  Proxy-Rezept proxy/src/recipes/fuehrerschein.ts (+ Test) – muss beim nächsten Proxy-Veröffentlichen mit.
- Prüflauf: Wegwerf-Zweig `claude/fuehrerschein-leitbild-lauf` (scripts/aktive_apps.txt = Vorfahrt; nie zusammenführen). Bei Fehlern: auf
  claude/fuehrerschein-leitbild beheben, dann Lauf-Zweig neu darauf setzen (git checkout -B …-lauf; aktive_apps.txt wieder setzen; push -f).
- Offen: Astra-Entwürfe (anfrage.txt Zeile frage-design-fuehrerschein-entwurf-1) → Runde 2–3; Fragen auf ≥ 120 (tools/fragen.py);
  TestFlight nach grünem Lauf (testflight.yml); helle Fassung für Sonnenlicht prüfen; App-Store-Texte; Videos (Gemini-Auftrag gestellt).

## Stand Teil 2 (14.12. ~22:30 Wien)
- Erledigt: marke/ Claude-Seite (namen-claude.md: Platz 1 Zebro 16, Semaro 16, Kurso 15; 3 Symbole, Empfehlung Symbol 2 „Etappe“; render.js).
  Fragen 71 → 120 (tools/fragen.py; Einheit darf (de,en)-Paar sein). Astra-Ergebnisse (Name, Design) noch nicht da.
- Prüflauf 49336526094: GRÜN (Bau + Tests, Stand 71 Fragen). TestFlight-Lauf 49390486075 angestoßen (14.12. ~22:00 Wien, Stand vor den Filtern); Ergebnis prüfen,
  bei Fehler Log lesen (gh api …/actions/runs/49390486075/jobs). Astra-Name/Design: Ergebnisse noch nicht in docs/qualitaet/gegenlesen/.

- Neu: Video-Abgleich (SOLL.md 9c), Filter „Zahlenfragen“/„noch nie gesehen“ in TopicsView (+2 Texte, 176 Schlüssel).
  Neuer Prüflauf 49390977284 (Lauf-Zweig neu gesetzt) prüft das. Nächste Runde laut SOLL 9c: Freitextsuche, Abgabe-Sperre, Kurz-Tipp.
- Astra: kein Ergebnis für frage-name-fuehrerschein-1 / frage-design-fuehrerschein-entwurf-1 bisher; nur dispatchen, wenn kein Konzept-Gegenlesen läuft.

## Stand Teil 5 (15.12. ~05:00 Wien)
- Design v2 **gebaut** (Commit 63d134ae): TodayView = V4 (Satz „Noch **N Fragen**, dann ist die Etappe geschafft“, gegliederte Leiste LegBar,
  Abschnitte Wiederholen/Neu: Thema, Prüfungsreife erst nach 1. Übungsprüfung = Leerzustand, Knopf unten fest „Weiter mit Frage N“);
  Store merkt den Tagesfortschritt (legDay/legTotal/legDone, optional = alte Lernstände laden weiter; nur Etappen-Runden zählen, Test testLegProgress).
  TopicsView = Astra-a (TrackStations: gewundene Strecke neu/unsicher/fast/sicher + Fahne, Antippen = Station üben; „Nach Thema“-Chips;
  „Alle Themen“ klappt Suche, Themen-Fahrbahnen, Filter auf). SignsView-Ergebnis = Astra-a („Schild erkannt“, Neu scannen, gezeichnetes Zeichen
  neben Nummer/Name/Erkennung, Bedeutung, eigenes Foto „wird nicht gespeichert“, passende Fragen, „Falsches Schild erkannt?“ mit Hinweis).
  Frage: „Mehrere Antworten möglich – tippe alle richtigen an“. +23 Texte (8 Sprachen, 205 Schlüssel). Kein Violett (Tinte + Leuchtstift).
- Fragen 210 → **251** (Abstand, Lkw-Überholen/Abbiegen, Wildunfall, Splitt, Linksabbieger voreinander, Ampel aus, Wenden, rechts überholen,
  Fahrradstraße, Tempo-30-Zone, 100er-Anhänger, Baustelle, Zeichen 267/250/209/310/314, „bei Nässe“, 8 Sitzplätze, Auto verleihen, Umzug,
  Führerschein verloren, Reifenschaden, Bremsflüssigkeit, Ladekontrolle, Wischer, Tagfahrlicht, Erkältungsmittel, Restalkohol, Sehen, laute Musik, Umwelt).
- **Fehler behoben**: App erzwang dunkles Erscheinungsbild (.preferredColorScheme(.dark)) → Statusleiste weiß auf Weiß; jetzt .light (App, RootView, Profil).
- **Store-Fotos vorbereitet**: Apps/Vorfahrt/screenshots.txt (8 deutsche + je 3 in 7 Sprachen über `-app.language xx`); Startschalter
  `-seedDemo YES` (LearningStore.seedDemo: Etappe 12, 3 Übungsprüfungen, Prüfung in 38 Tagen, 7 Fragen der Etappe beantwortet),
  `-startTab topics|exam|signs|me`, `-shotSign YES` (Ergebnis „Vorfahrt gewähren“ ohne Netz).
- Prüflauf **49452891376** (Lauf-Zweig neu gesetzt; 49451452794 und 49452379369 abgebrochen, weil noch nicht begonnen). Texte nach Gegenlesen (Claude-Unteragent, 5 Stellen) verbessert. Grün → Fotos:
  `gh api -X POST repos/nielspiter/neue-app/actions/workflows/screenshots.yml/dispatches -f ref=claude/fuehrerschein-leitbild -f inputs[apps]=Vorfahrt`
  (Ergebnis in docs/screenshots/ auf dem App-Zweig; ansehen und Fehler beheben). Rot → Log lesen, beheben, Lauf-Zweig neu setzen.

## Für den Nachfolger „… (Teil 5)“ (Stand 15.12. ~04:10 Wien = 03:10 UTC)
Prüflauf 49443440400 **GRÜN** (Ergebnis-Regel). Name: Astra Runde 3 bestätigt **Etavo + Etappen-E** → Namenssuche abgeschlossen (nur noch Markenprüfung = Hürde).
Design v2 entschieden (entwuerfe/abstimmung-v2.md, letzter Abschnitt): **Heute → V4**, **Themen → Astra-a „Lernstrecke“**, **Kamera → Astra-a „Schild verstanden“**;
Frage, Ergebnis, Ich bleiben V2. Bilder: entwuerfe/bilder/heute-V4.jpg, entwuerfe/astra/themen-a.jpg, entwuerfe/astra/kamera-a.jpg (HTML in astra/html/).
1. Diese drei Bildschirme in SwiftUI bauen (TodayView, TopicsView, SignView), Grundstil Etappe (Style.swift) – keine violetten Knöpfe. Nur vorhandene T()-Schlüssel
   oder neue in tools/texte.py (8 Sprachen, dann python3 tools/texte.py + scripts/check_strings.py). Kein Prognose-Wert, solange < 1 Übungsprüfung (Leerzustand).
2. Frage: Hinweis „Mehrere Antworten möglich“ ergänzen. Danach Prüflauf (Lauf-Zweig neu setzen wie oben), dann Store-Bildschirmfotos (8 Sprachen).
3. TestFlight: weiter warten auf Antwort koordination/projektseite/antworten/fuehrerschein-appstore-eintrag* (cznay1). Fragen 210 → 250 (tools/fragen.py).

## Stand Teil 4 (15.12. ~04:15 Wien)
- Punkt 4 erledigt: Store-Texte **Fassung 2** (store/texte.md; alt: store/texte-fassung1.md) nach Astra-Gegenlesen: „in Deutschland“ + Klasse B im Namen,
  kein Preis im Text, keine Bestehens-Versprechen, Kauf-Zeile (Einmalkauf hebt Tageslimits auf), Stichwörter < 100 Bytes, NL-Hinweis Prüfungssprache.
- In der App: „Bestehens-Chance“ → „Prüfungsreife (Schätzung)“ in 8 Sprachen (Astra 3.4: unvalidierte Bestehens-Wahrscheinlichkeit nicht versprechen).
- Ergebnis-Bildschirm: volle Prüfungsregel (zweimal 5 Punkte) immer sichtbar, teuerste Fehler zuerst. Prüflauf **49443440400** (Lauf-Zweig neu gesetzt) prüft das.
- Fragen 160 → 210 (ESP, Lichthupe, Sperrfläche, Zickzacklinie, Blaulicht bei Grün, abknickende Vorfahrt; Markierungen, Bahnschranke, Kuppe, Rückwärtsfahren, Unfall, Warnweste; Parken/Halten, Einmündung, Kreuzung bei Stau, Schulbus, Abschleppen, Gurt, BF17, HU, Restalkohol, Drogen).
- Offen wie unten: 1 TestFlight (wartet auf App-Eintrag), 2 Design v2 (wartet auf Astra), 3 Name Runde 3 (wartet auf Astra).

## Für den Nachfolger „… (Teil 4)“ (Stand 15.12. ~03:45 Wien)
Lies zuerst diesen Abschnitt und „Stand Teil 3“ darunter. Arbeitsbaum für cznay1: eigener git worktree (fetch + rebase, [skip ci]); Konflikte in
anfrage.txt/an-steuerung.md: beide Seiten behalten. Commits auf dem App-Zweig immer mit Pfadangabe (git commit -- Apps/Vorfahrt), weil Helfer parallel arbeiten.
1. **TestFlight**: wartet auf den App-Eintrag des Inhabers (fragen/fuehrerschein-appstore-eintrag.json). Antwort in koordination/projektseite/antworten/
   prüfen; bei „Erledigt“ testflight.yml mit App „Vorfahrt“ anstoßen (gh api …/workflows/testflight.yml/dispatches). Prüflauf 49405825338 ist grün.
2. **Design-Abstimmung v2**: entwuerfe/abstimmung-v2.md. Claude-Blind: Frage + Ergebnis = unser V2 (bleibt); Heute = V4, Ich = V4, Themen = Astra-a,
   Kamera = Astra-b. Astra-Blindbewertung derselben Tafeln: frage-design-fuehrerschein-v2-1 (Ergebnis docs/qualitaet/gegenlesen/…). Gleicher Platz 1 → einbauen
   (Bilder bilder/<screen>-V4.jpg bzw. astra/<screen>-a/b.jpg, HTML in astra/html/), sonst Runde 2 (bis 3). Ideen ohne Streit (abstimmung-v2.md oben):
   Regel „zwei 5-Punkte-Fehler = nicht bestanden“ im Ergebnis zeigen, Fehler nach Thema mit „zuerst üben“, leerer Zustand für Bestehens-Chance,
   Kamera „Falsches Schild erkannt?“, gleiche 4 Lernkasten-Namen überall. Danach Prüflauf (Lauf-Zweig neu setzen, siehe oben).
3. **Name Runde 3**: frage-name-fuehrerschein-3 (Zebro kollidiert mit „ZeBro“-Lern-App). Bei Zustimmung oder Patt: Etavo bleibt (Entscheidung notiert).
4. **Store-Gegenlesen**: frage-store-fuehrerschein-1 → Verbesserungen in store/texte.md übernehmen.
5. Danach: Bildschirmfotos für den Store (8 Sprachen) nach dem Bau der Abstimmungs-Sieger; Themen-Netzdiagramm prüfen; Fragen weiter ausbauen (160 → 250).

## Stand Teil 3 (15.12. ~03:20 Wien)
- Erledigt: Name **Etavo** + App-Symbol „Etappen-E“ (marke/logo-platz1-etappen-e*.svg, render_appicon.js, AppIcon hell/dunkel/getönt).
  SOLL 9c: Fragensuche, Abgabe-Bestätigung, „Kurz gesagt“-Tipp (+ Tests). 160 Übungsfragen (Sie-Form wie die Prüfung). Store-Texte 8 Sprachen (store/texte.md).
- Grundstil Fassung 2 (Auftrag 23:05): Entwürfe in entwuerfe/ (quelle/build.py erzeugt alles; alt/ = dunkle Fassung 1). Platz 1 Stil **„Etappe“**
  (Weiß, Tinte #121417, Leuchtstift #FFD23F nur Markierung, Haarlinien #E6E8EB, Pillen-Knöpfe, Nata Sans 300/400/600) **eingebaut** in Style.swift
  (Palette/Radius/AppFont), Recipe-Theme (Radius 16, Kapsel-Knöpfe). Frage koordination/projektseite/fragen/fuehrerschein-entwuerfe-v2.json.
- Astra (anfrage.txt auf cznay1): frage-prio-design-fuehrerschein-entwurf-2 (3 Stile + 12 Bildschirme), frage-store-fuehrerschein-1, frage-name-fuehrerschein-2 (Bestätigung).
  Ergebnisse in docs/qualitaet/gegenlesen/<id>.md abholen; Design: Astra-HTML rendern, blind gegen unsere V2 abstimmen (bis 3 Runden), ggf. Platz 1 tauschen.
- Läufe: Prüflauf **49405825338 GRÜN** (heller Stil, Etavo, 160 Fragen). TestFlight 49390486075 scheiterte: „Error Downloading App Information“ =
  App-Eintrag bei Apple fehlt → Aufgabe an Inhaber koordination/projektseite/fragen/fuehrerschein-appstore-eintrag.json (Bundle com.nielspiter.vorfahrt,
  SKU etavo). Erst nach „Erledigt“ in koordination/projektseite/antworten/ TestFlight neu anstoßen (testflight.yml, App „Vorfahrt“).
- Name Runde 3: Astra Runde 2 wollte Zebro + S2; Zebro kollidiert mit Lern-App „ZeBro“ → Etavo bleibt; Erwiderung frage-name-fuehrerschein-3 eingereiht.
  Bei Patt nach Runde 3 gilt Etavo (entscheidungen). Astra-Design v2 ist da (gegenlesen/frage-prio-design-fuehrerschein-entwurf-2.md, Favorit Stil A
  „Spurversatz“): wird nach entwuerfe/astra/ gerendert, Blindvergleich → entwuerfe/abstimmung-v2.md; danach ggf. Ideen in die App, Astra-Bewertungsrunde
  (frage-design-fuehrerschein-v2-1 mit den Tafeln entwuerfe/abstimmung-v2/*.jpg) einreihen.
- Hürde Marke: „Letavo“ UK-Anmeldung Kl. 9 (marke/LIESMICH.md).
- Nächste Schritte: Prüflauf auswerten/beheben; Astra-Ergebnisse; Bildschirmfotos für den Store (nach grünem Lauf); Themen-Netzdiagramm prüfen (SOLL 9c).

## Für den Nachfolger „… (Teil 3)“ (Stand 14.12. ~23:15 Wien)
1. NAME + LOGO ÜBERNEHMEN: Claude-Blindbewertung (marke/bewertung-blind.md) = **Etavo** (17/20) + Symbol S4 = logo-astra-1 „Etappen-E“ (17/20);
   Astra nannte in Runde 1 unabhängig dasselbe Paar → Übereinstimmung, gilt (Annahme, entscheidungen/fuehrerschein.md). Astra-Runde 2
   (frage-name-fuehrerschein-2) nur noch als Bestätigung abholen. Umsetzen: Feinschliff Symbol (2 längere/breitere Lücken statt 3, senkrechter
   Strich breiter, eigene 29-px-Prüfung), als App-Icon (Assets.xcassets, Vorbild render_appicon.js auf origin/claude/fahrtenbuch-leitbild:Apps/Wegbuch/marke/),
   Anzeigename „Etavo“ (project.yml/InfoPlist CFBundleDisplayName, Texte mit App-Namen in tools/texte.py, 8 Sprachen), Store-Titel „Etavo: Führerschein Theorie“,
   Untertitel „Täglich üben für Klasse B“. Ordner/Zweig bleiben „Vorfahrt“. Hürde: Marke/Domain Etavo (DPMA/EUIPO/WIPO, Kl. 9/41).
2. Läufe: TestFlight 49390486075 (Stand vor Filtern) und Prüflauf 49390977284 (Filter) – Ergebnis prüfen, bei Rot Log lesen und beheben.
3. Danach: SOLL 9c (Freitextsuche, Abgabe-Sperre, Kurz-Tipp), Astra-Design-Entwürfe (frage-design-fuehrerschein-entwurf-1) abholen, App-Store-Texte 8 Sprachen.

## Für den Nachfolger „… (Teil 2)“ (Stand 14.12. ~22:00 Wien)
1. Prüflauf: Lauf 49336526094 (Zweig claude/fuehrerschein-leitbild-lauf) auswerten. Grün → TestFlight anstoßen (.github/workflows/testflight.yml,
   Eingabe App „Vorfahrt“; ein Lauf je Testversion ist freigegeben). Rot → Fehler im Log (gh api …/jobs/<id>/logs) auf claude/fuehrerschein-leitbild beheben,
   Lauf-Zweig neu aufsetzen (siehe oben). Hinweis: 25 neue Fragen kamen nach dem Lauf dazu (nur Daten).
2. Name + Logo (SOLL.md 19:40/19:50): Claude-Seite in Apps/Vorfahrt/marke/ (≥ 8 Namen, Prüfung per Websuche – App Store/DNS/Markenregister sind gesperrt,
   Vorbild origin/claude/fahrtenbuch-leitbild:Apps/Wegbuch/marke/LIESMICH.md; ≥ 3 SVG-Symbole, 60-px-Probe, Startbildschirm-Probe). Astra-Auftrag liegt
   (frage-name-fuehrerschein-1). Danach blinde Abstimmung, Ergebnis übernehmen (Name in project.yml, InfoPlist, Texte; Symbol als icon.png).
3. Astra-Design-Entwürfe (frage-design-fuehrerschein-entwurf-1) abholen: docs/qualitaet/gegenlesen/ auf cznay1; HTML rendern nach entwuerfe/astra/,
   Runde 2–3 nach SOLL.md 18:35, Platz 1 bauen. Läufe nur starten, wenn kein „Konzept-Gegenlesen“ läuft (gh api … gegenlesen.yml/dispatches).
4. Fragen weiter ausbauen (tools/fragen.py, Ziel ≥ 120; nur sicher richtige Inhalte mit Paragraf), App-Store-Texte in 8 Sprachen.

## Meilensteine (Schätzungen)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwürfe + Astra-Abstimmung | 16.12.2026 |
| Bau Fassung 1 (Platz 1, 8 Sprachen) | 21.12.2026 |
| Prüflauf + TestFlight | 23.12.2026 |
| Rückmeldung eingearbeitet | 08.01.2027 |
| Store-Texte, Hürden erledigt (Fragenkatalog-Lizenz) | 22.01.2027 |
| Veröffentlichung im App Store (nach Ihrem Ja) | 05.02.2027 |
