# Übergabe Notenpult (Projekt instrument)

## Stand 18.12.2026 ~09:45 Wien (Konto 1, Besitzer; ohne Wecker, durchgehend)
- Platz 1 v2 gebaut (Commit c937ed03): `NotenpultStyle.kammerton` = current (Readex Pro statisch in Resources/Fonts, OFL), Volta als Alternative (`-stil volta`).
  Abschnitts-Streifen als runde Balken + Legende (`Stil.stripPills`), Pult „Heute dran“ + große Tempo-Ziffer, Fahrplan in Wochen (`WeekPlan`, ab 14 Tagen;
  `-plan days` = Tag für Tag), Profil-Sprach-Blatt (`LanguageSheet`, `-shotOpen language`), Versal-Etiketten weg, App-Symbol `marke/logo-kammerton.svg`.
- Doku: BEGRUENDUNG.md, STORE.md (8 Sprachen, Längen geprüft), APPREVIEW.md (Name), docs/notenpult/privacy.html + support.html.
- Apple: App-ID angelegt (apple-setup 50254804708); App-Eintrag in App Store Connect FEHLT → TestFlight-Upload scheitert, bis Niels ihn anlegt (FUER_NIELS_AM_ENDE.md).
- Proxy-Rezept sheetmusic noch nicht im Sammelzweig → Steuerung gebeten (meldungen/an-steuerung.md). Bis dahin wertet die Testversion keine echten Noten aus.
- Offen: CI 50254038580 Ergebnis, Bildschirmfotos (screenshots.yml, apps=Notenpult), Blindprüfung der echten Fotos, TestFlight-Versuch, VORSTELLUNG.md.


Zweig: claude/instrument-leitbild (von claude/project-thread-hebc7k). Chat: „1 App-Programmierung › Instrument lernen“ (Konto 2).

## Stand 14.12.2026 ~21:30 Wien
- Leitbild Simply Piano (LEITBILD.md), Soll Fassung 1 (SOLL.md), Proxy-Rezept proxy/src/recipes/sheetmusic.ts (Tests grün).
- Entwürfe v1: 5 Grundstile, 7 Bildschirme × 5 Varianten (entwuerfe/v1, Bilder, HTML), Bewertung zwei Claude-Bewerter (entwuerfe/bewertung.md),
  Wahl entwuerfe/v1/wahl.json: Stil Stichplatte; 1 V2, 2 V4, 3 V5 (+Tempo-Treppe aus 3-2), 4–7 V2. Frage auf cznay1: koordination/projektseite/fragen/instrument-entwuerfe.json
  (neu bauen: python3 entwuerfe/baue_frage.py <ziel>).
- Astra: Entwurfsauftrag in anfrage.txt (cznay1) – scheiterte am leeren OpenAI-Guthaben (Hürde gemeldet). Sobald Guthaben da: Lauf erneut anstoßen,
  Astras HTML nach entwuerfe/v1/astra.json ({bildschirme:[{nr,varianten:[{v,name,text,html}]}]}), dann Astra-Bewertung aller Entwürfe, bis 3 Runden.
- App geschrieben (Sources, 8 Sprachen, 44 Tests), Grundstil Stichplatte in NotenpultStyle.swift (Schriften in Resources/Fonts, OFL).
- Prüflauf CI gestartet mit Commit 9cb2d7ec.

## Stand 15.12.2026 ~08:00 Wien (Teil 2 vertretungsweise)
- **Einigung Claude + Astra nach Runde 2:** Stil **Kammerton**; Bildschirme 1-2, 2-2, 3-3, 4-2, 5-2, 6-3, 7-4 (v2/wahl.json, abstimmung.md).
- NÄCHSTER SCHRITT (Teil 3): NotenpultStyle.kammerton bauen (Readex Pro, Farben v2/stile.json), current umstellen, Bildschirm 6 (Fahrplan V3) und 7 (Einstellungsliste V4)
  angleichen, Ehrlichkeits-Auflagen (Tempo/schwere Stellen als Schätzung), Prüflauf, Logo-Farbe an Kammerton anpassen, Frage instrument-entwuerfe-v2.json mit Ergebnis.

## Stand 15.12.2026 ~03:50 Wien (Teil 2 vertretungsweise, Teil 3 hatte keinen Wecker)
- CI 49405560420 (Stil Volta + Entwürfe v2) GRÜN.
- Alle Astra-Antworten da, Kopie in entwuerfe/v2/astra-antworten/; Astra-Entwürfe mit lies_astra.py eingelesen (noch nicht gerendert).
- Abstimmung v2 Runde 1 (abstimmung.md): einig 1-2, 3-3, 4-2, 5-2; uneinig Bildschirm 2, 6, 7 und Grundstil (Astra Kammerton, Claude Volta).
- Nächstes: rendern, Runde 2 blind (Claude bewertet Astra-Argumente + Astra-Varianten neu; Astra Erwiderung per anfrage.txt), dann Platz 1 in Swift, Logo-Runde 2 auswerten.

## Stand Teil 3 (14.12.2026 ~23:30 Wien)
- Claude-Seite fertig: blinde Bewertung v2/bewertung-claude-blind.json → Volta; 1-2, 2-4, 3-3, 4-2, 5-2, 6-2, 7-3 (v2/wahl.json, abstimmung.md). Querfehler behoben.
- Prüflauf CI 49405560420 (Commit 1caecc53: Stil Volta + Entwürfe) gestartet; alter Lauf 49401753881 (f15eafd8) abgebrochen (überholt).
- Frage koordination/projektseite/fragen/instrument-entwuerfe-v2.json angelegt (28 Varianten, 3 Stile); alte instrument-entwuerfe.json auf erledigt.
- Offen: Astra-Antworten (entwurf-2, abstimmung-v2-1, logo-2) abholen → lies_astra.py, rendern, Runde 2 blind (Claude-Platz-1 gegen Astra-Varianten,
  Stile inkl. Astra), dann Platz-1-Feinschliff in den Swift-Ansichten, Frage neu bauen.

## Stand Teil 3 (14.12.2026 ~23:10 Wien)
- Großauftrag 23:05 in Arbeit: alte Entwürfe in entwuerfe/alt/ (v1, bewertung-v1.md, abstimmung-v1.md). Neu: entwuerfe/v2/ mit stile.json (Claude: Volta,
  Kammerton, Pianissimo), html/<nr>-1 (Marktführer) und <nr>-2..4 (Claude), teil-<nr>.json (Namen/Texte/eigene Empfehlung), Bilder v2/bilder/ (Volta) und
  v2/bilder/<Stil>/. Werkzeuge: entwuerfe/rendere.js (node, Beige-Prüfung), lies_astra.py (Astra-Antwort → v2), baue_frage.py (→ instrument-entwuerfe-v2.json).
- Astra (cznay1 anfrage.txt): frage-prio-design-instrument-entwurf-2 (3 Stile + 14 Varianten; ersetzt entwurf-1), frage-prio-abstimmung-instrument-v2-1
  (blind P/Q/R, Schlüssel v2/blind-schluessel-astra.json), frage-logo-instrument-2. Claude-Blindprüfer: v2/bewertung-claude-blind.json.
- Swift: Stil `volta` vorläufig als `NotenpultStyle.current` (Mona Sans statisch in Resources/Fonts, Pillen-Knöpfe, filledFrames, Haarlinie statt Pult-Kante),
  noch NICHT per CI geprüft (letzte Pushes [skip ci]); nächster Push ohne [skip ci] nach Platz 1.
- Ablauf danach: Astra-Entwürfe einlesen (python3 entwuerfe/lies_astra.py <antwort.md>; node entwuerfe/rendere.js alle), Runde 2 blind über Claude-Platz-1
  + Astra-Varianten, Platz 1 in Swift, Frage v2 (python3 entwuerfe/baue_frage.py <cznay1>/koordination/projektseite/fragen/instrument-entwuerfe-v2.json),
  alte Frage instrument-entwuerfe auf status erledigt/ersetzt. Logo mit neuem Stil abgleichen (Zinnober → Akzent des Platz-1-Stils).

## Übergabe an Teil 3 (14.12.2026 ~23:00 Wien)
- **Name NotaVolta** entschieden (Claude + Astra einig, entwuerfe/abstimmung.md) und eingebaut: CFBundleDisplayName, InfoPlist/Localizable 8 Sprachen,
  Recipe displayName, App-Symbol = marke/logo-gemeinsam-1 (Wiederholungszeichen + Tempo-Treppe, vorläufig). Ordner, Bundle-ID (com.nielspiter.notenpult),
  Swift-Modul und Datenordner heißen weiter Notenpult (absichtlich).
- Prüflauf für Commit f15eafd8 (Umbenennung) gestartet – Ergebnis prüfen: gh api "repos/nielspiter/Neue-App/actions/runs?branch=claude/instrument-leitbild&per_page=1".
- Astra: Name-Antwort erledigt (marke/astra-name-1.md). Offen in anfrage.txt (cznay1): frage-design-instrument-entwurf-1 (Zeile 146) und
  frage-logo-instrument-2 (Logo Runde 2, Bilder in docs/qualitaet/gegenlesen/eingabe/logo-instrument/). Läufe nie selbst parallel starten.
- **NEUER GROSSAUFTRAG 23:05 (auftraege.md):** ALLE Grundstile + ALLE Bildschirm-Varianten neu nach SOLL.md 22:55 (leicht, modern, Vorbild Cal AI) und
  23:00 (kein Beige/Papyrus/Claude-Look). Unser Stil „Stichplatte“ hat Papier #F4F1EA → muss weg. Ablauf: alte Entwürfe nach entwuerfe/alt/,
  Claude ≥ 3 + Astra ≥ 3 Grundstile (Astra per anfrage.txt-Zeile), dann Bildschirme, Abstimmung ≤ 3 Runden, Platz 1 in NotenpultStyle.swift
  (`NotenpultStyle.current`, alles zentral) einbauen, Frage koordination/projektseite/fragen/instrument-entwuerfe-v2.json mit Bildern.
  Werkzeug: entwuerfe/baue_frage.py (Teil 1), Bilder per Playwright. Logo danach mit neuem Stil abgleichen.
- TestFlight blockiert: App-Eintrag in App Store Connect durch Inhaber (HUERDEN.md). Markenprüfung NotaVolta = Hürde.
- Videos: 35 ausgewertet, 40 weitere beim Video-Chat bestellt (docs/leitbild/videos/auftraege.md).
- Proxy-Rezept sheetmusic (page/y_top/y_bottom) wartet auf Veröffentlichung durch die Steuerung (an-steuerung.md).

## Stand Teil 2, Runde 2 (14.12.2026 ~21:50 Wien)
- CI 49341410118 GRÜN (Bau + Tests, Commit 76a77a52).
- Astra: Läufe 49385352801 (läuft) und 49389332431 (wartet) arbeiten anfrage.txt ab; unsere Zeilen 146 (Entwürfe) und 193 (Name/Logo) noch offen. Nicht selbst starten.
- Videos: 35 ausgewertet (docs/leitbild/videos/Notenpult/ZUSAMMENFASSUNG.md auf cznay1); 40 weitere für Variante C beim Video-Chat bestellt.
  Befund: Simply Piano „Teach Me“ teilt Stücke ebenfalls in Abschnitte (Phrase/Chorus, Hände getrennt) und bietet Tempo 0.6x–1.2x – unser Unterschied:
  eigene Noten per Foto, Tempo-Treppe mit „sauber“-Regel, jedes Instrument.
- TestFlight: blockiert, bis der Inhaber den App-Eintrag in App Store Connect anlegt (HUERDEN.md, Name zuerst festlegen).

## Stand Teil 2 (14.12.2026, später Abend)
- Platz 1 eingebaut (Commit 76a77a52): Auswertung = Abschnitte als Rahmen auf dem eigenen Notenfoto (`Views/SheetMarks.swift`, gestrichelt = schwer),
  Kästchen Tonart/Takt/Tempo/Takte, Satz „Wir schlagen N Abschnitte vor“; Üben = Foto-Ausschnitt des Abschnitts, große Tempo-Ziffer, Protokoll der
  Durchgänge, große Knöpfe unten (`PracticeView`). Fotos verkleinert nur auf dem iPhone (`PagePhotos.swift`, Ordner Pages, mit dem Stück gelöscht).
- Proxy-Rezept `sheetmusic` liefert je Abschnitt `page`, `y_top`, `y_bottom` (Prozent). Noch NICHT veröffentlicht (proxy.yml); bis dahin zeigt die App
  die Notenlinien-Leiste statt der Rahmen (kein Fehler).
- Verbesserungen Zweitprüfer: Countdown-Ziffer auf dem Pult, Zustände mit Zeichen (Haken/Welle/Kreis). Rückfrage bei unsicheren Werten: über „Angaben korrigieren“.
- Prüflauf CI 49341410118 (Commit 76a77a52) gestartet; alter Lauf 49336762261 abgebrochen (veralteter Stand).
- Name: Websuche – Ripeto hat Verwechslungsgefahr mit Sprachlern-App „Repeto“; Takto frei gefunden. Beide gleichauf, Entscheidung nach Astra
  (frage-name-instrument-1 im laufenden Astra-Lauf 49337277988, Zeile 193 von ~208). Claude-Logos marke/logo-claude-1..3 (Empfehlung 1).

## Stand 14.12.2026 ~22:00 Wien (Übergabe an Teil 2)
- Astra wieder da (SOLL 20:20, 200 € aufgeladen). Offene Astra-Zeilen von uns in anfrage.txt (cznay1): frage-design-instrument-entwurf-1 und frage-name-instrument-1.
  Ergebnisse erscheinen als docs/qualitaet/gegenlesen/<name>.md auf cznay1. Läufe nie parallel; nur per dispatch starten, wenn keiner läuft und Zeilen offen sind.
- Name: Notenpult ist deutsch → international nötig (SOLL 19:40/19:50). Claude-Vorschläge marke/namen-claude.md (Platz 1 Ripeto). Nach Astras Antwort: blind
  gemeinsam bewerten, bis 3 Runden, Name übernehmen (CFBundleDisplayName, Texte, Store), dann Logo (Claude ≥3 SVG + Astra), Stil auf Namen prüfen.
- Prüflauf CI 49336762261 (Commit 9cb2d7ec) stand um 22:00 noch in der Warteschlange (macOS). Ergebnis prüfen: gh api repos/nielspiter/Neue-App/actions/runs/49336762261.
- Koordinations-Worktree: git worktree add <pfad> origin/claude/project-thread-cznay1; bei Push-Konflikten in Anhänge-Dateien beide Seiten behalten.

## Nächste Schritte
1. CI 49341410118 prüfen, Fehler beheben (Korrektur-Läufe sparsam).
2. Astra-Ergebnisse abholen (docs/qualitaet/gegenlesen/frage-design-instrument-entwurf-1.md, frage-name-instrument-1.md auf cznay1), blind
   gemeinsam bewerten, Name + Logo festlegen und übernehmen (CFBundleDisplayName, Texte mit „Notenpult“, AppIcon aus SVG), abstimmung.md.
3. Proxy-Rezept veröffentlichen (proxy.yml, Rahmen auf dem Foto).
4. VARIANTEN.md-Zeile für Notenpult (Vorschlag in APP.md) an Steuerung melden; Kern-Wünsche (Sprachwahl für Kern-Texte, Bezahlseite aus Blättern) in APP.md.
5. TestFlight (testflight.yml), App-Store-Texte 8 Sprachen, Impressum in docs/notenpult/*.html.

## Meilensteine (Schätzung)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwürfe + Abstimmung (Claude-Seite) | 14.12.2026 (erledigt; Astra offen, Guthaben) |
| Bau bis Testversion (8 Sprachen) | 17.12.2026 |
| TestFlight | 18.12.2026 |
| Freigabe Messlatte + Ja Inhaber | 08.01.2027 |
| Veröffentlichung im App Store | 15.01.2027 |
