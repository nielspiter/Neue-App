# Übergabe KI-Chat / Nachgefragt (vorläufig „Klarilo“) – Konto 2

Zweig: `claude/kichat-leitbild` (von hebc7k). Regeln: koordination/start/kichat.md, koordination/auftraege.md (jede Runde), koordination/SOLL.md (alle Nachträge 14.12., zuletzt 19:40, 19:50, 20:20, 23:40).
Projektseite: koordination/projektseite/projekte/kichat.json · Entscheidungen: koordination/entscheidungen/kichat.md · Hürden: koordination/HUERDEN.md (Zeilen kichat).
Wecker „Wecker › KI-Chat (stündlich)“: trig_01JWT7gEjyxLCBGfCQ9FD3Bv (zeigt nach der Übergabe auf „KI-Chat (Teil 2)“).

## Teil 4 – Konto 1 (besitzer), Stand 18.12.2026 ~10:00 Wien
- Kein Wecker (auftraege.md 18.12. 09:00). Name **Klarilo** entschieden (Anzeigename, Texte 8 Sprachen, Store, Datenschutzseite; Ordner/Bundle-ID bleiben Nachgefragt).
- Akzent-Alternativen Orchidee/Pflaume per `-accentVariant` umschaltbar (Style.swift), Vergleichsfotos `9-alt-*` in screenshots.txt.
- BEGRUENDUNG.md + VORSTELLUNG.md fertig. Entscheidungsweg, Projektseite, Stilregister, FUER_NIELS_AM_ENDE.md (cznay1) nachgezogen.
- CI-Lauf 50254179771 (mit [fotos]) und TestFlight-Lauf 50254475336 angestoßen. Scheitert der Upload mit „Error Downloading App Information“,
  fehlt der App-Eintrag in App Store Connect (steht bei Niels); dann nach seinem Anlegen TestFlight erneut starten.

## Teil 3 – Stand 15.12.2026 ~04:00 Wien
- Schritt 1 ERLEDIGT: Design v2 nach DESIGN_STANDARD. 3 Grundstile (entwuerfe/v2/bauen.py, bilder/, bewertung.md), Claude-Blindtest Platz 1
  „Smaragd leicht“ (#0E7C53 nur Akzent, Weiß, Radius 20, SF Pro) eingebaut: Style.swift (Look), Parts.swift (Stamp = Punkt + Wort,
  StampScale = feine Ampel-Leiste, PaperNote = Karte, PunchedEdge leer), AskView runder Sprech-Knopf, Menü mit Linien-Symbolen.
  Arvo/Inclusive Sans entfernt (project.yml, Resources/Fonts), Test testDesignStandardColors. v1 → entwuerfe/alt/v1.
- Prüflauf 49443619605 (Merge b6c1573d) gestartet – Ergebnis prüfen; Risiken: Font.system(_:design:weight:), cardFrame-Clip.
- cznay1: Astra frage-prio-design-nachgefragt-2 (Bilder X/Y/Z), Stilregister-Zeile, fragen/kichat-entwuerfe-v2.json, kichat.json, Meldung.
- Name Runde 2: Claude blind → Klarilo (marke/NAMEN.md), Astra frage-name-nachgefragt-2 offen. App-Symbol v2 (marke/logo_v2.py) eingebaut, vorläufig.
- Offen: Astra-Ergebnis docs/qualitaet/gegenlesen/frage-prio-design-nachgefragt-2.md einarbeiten; Logo neu (ohne Stempel); Name Runde 2; TestFlight.

## Teil 3 – zuerst lesen (Stand 15.12.2026 ~03:00 Wien, Teil 2 endet)
Prüflauf 49345791463 (Commit bb0d8c9f, Rätselheft) GRÜN. Spätere Commits (MicIntroSheet, Abo-Hinweis) sind noch nicht kompiliert.
NEU und VORRANGIG: koordination/DESIGN_STANDARD.md (14.12. 23:25, Vorrang vor allem) + koordination/WUENSCHE_INHABER.md (jede Runde lesen).
Unser Grundstil „Rätselheft“ (Arvo-Serife, 3-px-Rahmen, Stempel, Lochrand-Zettel) ist danach VERBOTEN (Stempel, Papier, dicke Rahmen, Serifen-Titel).
Nächste Schritte:
1. Neu-Gestaltung nach DESIGN_STANDARD: Weiß/kühles Grau, feine Karten (Radius 16–24), SF Pro, EINE eigene Akzentfarbe (Stilregister prüfen,
   keine Doppelung; Vorschlag Kobaltblau #1F44D6 behalten, falls frei, sonst Himmelblau), große Schrift für Ältere bleibt. Betrugs-Check-Ampel ohne „Stempel“
   (z. B. feiner Farbbalken/Ampel-Punkt mit Wort). Claude ≥ 3 + Astra ≥ 3 Grundstile, Blindtest (Abschnitt 4), bis 3 Runden, Platz 1 sofort einbauen.
   Nur Style.swift/Parts.swift zentral ändern (Look-Werte, PaperNote, Stamp, PunchedEdge, SideBarBox); Schriften Arvo/Inclusive Sans entfernen (project.yml, Resources/Fonts).
   Ergebnis als koordination/projektseite/fragen/kichat-entwuerfe-v2.json. Altes Logo „Stempel“ ebenfalls neu.
2. Name: Astra-Ergebnis docs/qualitaet/gegenlesen/frage-marke-nachgefragt-1.md (Favorit „Foluma“, dann Lampio, Rivelo; rät von Sicherheits-Namen ab).
   Claude-Favorit „Klarilo“. Runde 2: blinde gemeinsame Bewertung (anfrage.txt-Zeile), dann übernehmen, App umbenennen, in WUENSCHE_INHABER.md eintragen.
   Astra-Design-Ergebnis: docs/qualitaet/gegenlesen/frage-design-nachgefragt-entwurf-1.md (nach altem Stil – nur Aufbau-Ideen verwerten).
3. Danach Prüflauf (ohne [skip ci]), bei Grün TestFlight (testflight.yml).
4. Astra Store-Texte: frage-store-nachgefragt-1 → Ergebnis einarbeiten in Apps/Nachgefragt/STORE.md (PL: Anrede angleichen).
Videos: Bremse 250 $ – keine weiteren (Nachbestellung zurückgezogen). Wecker Teil 3: trig_01FPpoC3F1G5sdtKMs5DzGu3. Alte Wecker trig_013eog… (Teil 2) und trig_01JWT7… (Teil 1) noch aktiv (Löschen verweigert) – Steuerung informiert.

## Teil 2 (ab 14.12.2026 ~22:00 Wien)
- 22:15: 45 Video-Auswertungen gegen das Soll geprüft (SOLL.md Abschnitt 15). Neu: MicIntroSheet.swift (Erklärseite vor Apples Mikrofon-Abfrage,
  SpeechBridge.needsAsking), Abo-Hinweis im Profil (profile.sub.*). Texte 192 Schlüssel. Noch nicht kompiliert (Prüflauf 49345791463 hängt in der Warteschlange).
- 22:35: STORE.md (8 Sprachen, Längen geprüft) + Astra-Zeile frage-store-nachgefragt-1 (cznay1). docs/nachgefragt/privacy.html + support.html (Sie-Form;
  Verantwortlicher/E-Mail als Platzhalter → Hürde). Videos 46–75 nachbestellt (docs/leitbild/videos/auftraege.md, Nachtrag 22:20).

## Stand 14.12.2026 ~22:00 Wien (Teil 1 endet)
Erledigt:
- LEITBILD.md (ChatGPT, Zahlen + Quellen), SOLL.md (Nische Ältere 60+, Betrugs-Check, Zettel-Antworten, ohne Konto; Abschnitt 14 „Marke und Gestaltung“).
- Proxy-Rezept proxy/src/recipes/askhelper.ts + proxy/test/askhelper.test.ts (5 Tests grün).
- Entwürfe v1 (entwuerfe/v1/: stile.json, bildschirme.json, bauen.py, render.py, auswahl.html, bewertung.md, bilder/): Platz 1 überall V2, Grundstil „Rätselheft“
  (Inclusive Sans/Arvo, #1F44D6/#FFD23F, 0-px-Ecken, 3-px-Linien); Claude + blinder Zweitprüfer einig, Graustufen- und KI-Look-Gegenprobe bestanden. Stilregister eingetragen.
- Marke (marke/): 13 Namen per Websuche geprüft (App Store/Markenämter von hier gesperrt), vorläufig „Klarilo“, Markenidee, Symbol D „Stempel“. Code/Bundle heißen noch Nachgefragt.
- App: Sources (Style.swift zentral, Parts.swift, Asker, Speech on-device, Storage, L10n mit Sprachwahl), 8 Sprachen (texte/texte.py → 182 Schlüssel), Schriften in Resources/Fonts (OFL), 19+ Tests.
  Prüflauf 49335268189 (Gerüst) GRÜN. Prüflauf 49345791463 (mit Rätselheft, Commit bb0d8c9f) „App bauen“ nach 80 min ohne Schritt abgebrochen (vermutlich kein Mac-Runner frei) → um ~21:57 Wien „rerun-failed-jobs“ angestoßen: Ergebnis prüfen.
- Astra-Zeilen in docs/qualitaet/gegenlesen/anfrage.txt (cznay1): frage-design-nachgefragt-entwurf-1, frage-marke-nachgefragt-1 – Ergebnisse unter docs/qualitaet/gegenlesen/<name>.md abholen, Runde 2/3 (blinde gemeinsame Bewertung) anstoßen.

Nächste Schritte (Reihenfolge):
1. Prüflauf-Ergebnis (Rerun 49345791463) prüfen; bei Kompilierfehlern beheben (Risiken: @Observable @MainActor-Klassen, Group bei >10 Views, Schrift-Test, dynamicTypeSize im Menü).
2. auftraege.md ab 19:50/23:40 umsetzen: Videos (docs/leitbild/videos/Nachgefragt/, Auftrag in docs/leitbild/videos/auftraege.md, Ziel 45+15+15), Bildschirm-Katalog lesen, Nachbesserung Entwürfe/Name/Logo mit Astra bis 3 Runden.
3. Astra-Ergebnisse (Design, Name/Logo) einarbeiten → endgültiger Name → App umbenennen (Anzeigename, Bundle-ID, Texte), Logo als App-Symbol.
4. Kern-Bausteine Profil unten (Abo/Datenschutz) passen optisch nicht zum Rätselheft; Kern-Texte nur DE/EN, Du-Form (Wunsch an den Kern in APP.md).
5. TestFlight (testflight.yml) nach grünem Lauf; Bildschirmfotos (screenshots.txt), App-Store-Texte 8 Sprachen.
6. Datenschutz-/Hilfe-Seite docs/nachgefragt/: Verantwortlicher (Name/E-Mail des Inhabers) offen → Hürde.
Hinweis: scripts/aktive_apps.txt enthält Nachgefragt (angehängt, andere Einträge bleiben).

## Meilensteine (Schätzung)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwürfe Platz 1 (Claude-intern) | 14.12.2026 (erledigt) |
| Astra-Abstimmung Design + Name/Logo | 16.12.2026 |
| Erste Testversion (TestFlight) | 21.12.2026 |
| 8 Sprachen + Store-Texte + Bildschirmfotos | 23.12.2026 |
| Hürden erledigt, Einreichen (nach Ja des Inhabers) | 10.01.2027 |
| Veröffentlichung im App Store (Endziel) | 20.01.2027 |
