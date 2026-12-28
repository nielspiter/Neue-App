# Übergabe Blattkunde (Pflanzen bestimmen, Projekt-id „pflanzen“)

## Stand 28.12.2026 – Mängel M1–M6, K1–K9 der Nachprüfung (Bauer Lauf 1)
- `PlantText.swift`: feste Prüfung der KI-Sätze in allen acht Sprachen nach THEMA, nicht nach Wortlaut: unsicher bestimmt = kein freier KI-Satz zu Gift, Kindern, Tieren, Essen, Heilen, nur der feste Satz der App; Tipp und Gift-Satz zeigen nur Pflege bzw. Warnungen.
  Seiten zeigen immer `PlantID.shown` / `Diagnosis.shown`, gespeichert bleibt die Antwort der KI.
- `ReminderCenter.swift`: Mitteilungszentrale austauschbar (Tests mit Ersatz), Wunsch `pflanzen.reminders.wanted`; `Watering.refresh` plant bei jedem Öffnen alles nach.
- Winter: Vorschlag der KI = Sommerwert, im Winter anderthalbfach, nur in `coldWinterRegions` (eigene vorsichtige Annahme, keine amtliche Zahl); eigener Abstand bleibt.
- `PoisonHelp.swift`: Nummern je Land mit Fundstelle, bisher nur aus Such-Auszügen. Vor der Veröffentlichung jede Seite öffnen; erst dann darf die App ein Prüfdatum zeigen.
- Beispiel-Antwort nur noch mit `-shotScan YES`; ohne Adresse des Dienstes kommt eine ehrliche Meldung.
- Wochenstreifen `WeekStrip.swift` wieder im Garten, unter der Fotowand. Neue Bilder: z2c, z5, z5b, gross-woche, gross-vergiftung, dunkel-woche.

## Stand 24.12.2026 – Abschlussprüfung (nicht gebaut, keine Fotos: kein Mac in der Arbeitsumgebung)
- Lauf-3-Rest: D13 (Mitteilung zum Gratis-Test ehrlich), P2, P6, D3, D9, D10 über den neuen Kern (Einzelheiten APP.md). D15 bis D17 waren schon erledigt.
- Neu gefunden und behoben: „ungiftig“ nur bei sicherer Bestimmung; „In meinen Garten“ trägt kein Gießen mehr ein; eine Sammel-Mitteilung am Tag
  (Kennungen `pflanzen.day.0–39`); Tageswechsel (`herbToday`); Rückgängig und Einträge entfernen; Winterpause beim Düngen; alle Kontrollfotos bleiben;
  Fälle löschen und wieder öffnen; Einstellungen beim Löschen; Schrift wächst mit (`HerbFont.scaled`, bis `accessibility3`); Einzahl/Mehrzahl (`TN`).
- Zu prüfen: Profil-Foto (war seit Lauf 3 weiß, letzter Umbau nie fotografiert), Begrüßung mit Herbarblatt, größte Schrift.

## Stand 22.12.2026 (Zugang 2) – Prüfung nach koordination/pruefung-apps/ABLAUF.md (Zeile 23)
- Funktionsbericht (frischer Unter-Agent): koordination/pruefung-apps/Blattkunde.md, Design: design/Blattkunde.md (cznay1).
- Umgesetzt in Commit ea2b3a68: P1 Gift-Hinweis (Raster immer, Haushalt zuerst, „unbekannt“ zählt als Vorsicht), P2 ehrlicher Text „Neu aufnehmen“ (Kern-Wunsch in APP.md),
  P3 „Gegossen“ auf Start wirkt, P4 Erinnerungen (Erlaubnis beim ersten Garten-Speichern, überfällig → nächster Morgen, 2 Nachfragen, Stepper plant neu, „seit 3 Tagen fällig“),
  P5 Kontrollfoto vorher/nachher, „geplant“ nur bei erlaubten Mitteilungen, Löschen storniert Nachkontrollen, P6 Kern 8 Sprachen (Cherry-Pick 4e7bac5b8, nur Packages/) + Hinweis Neustart,
  P7 Düngen + Pflegeverlauf (careLogData), P8 eigener Name/Standort, Lichtbedarf je Pflanze (Proxy care.light_level, care.fertilize_every_days).
  D1 Herbarblatt (SpecimenSheet), D2 Jadegrün #12805C, eine Knopffarbe, D3 Start: Frage + ein Knopf, kein Mittelknopf, D4 echte Fotos + ein Hauptknopf, D5 Garten ohne Doppelung, D6 Diagnose kurz + Abhakliste.
- Beispielfotos: Resources/DemoPhotos (gemeinfrei, QUELLEN.md); Weihnachtsstern aus dem Beispielgarten entfernt (kein freies Foto).
- Lauf 1 Nachprüfung (cznay1 koordination/pruefung-apps/nachpruefung/Blattkunde.md): CI 50934408059 grün (18 Tests), Fotos f083b166; bestanden P1 P5 P8 D2 D4 D5 D6,
  teilweise P2 P3 P4 P6 P7 D1 D3; Noten 8/7/7,5/7,5/6,5 → Lauf 2 mit D7–D12 + Rest P3/P4/P6/P7/D1 (Builder-Unteragent, Arbeitsbaum /tmp/claude-0/s/820204480767/scratchpad/wt-blatt).
- Lauf 2 (Builder): P7 „kein Dünger nötig“ statt „fällig“, Düngetag im Wochenstreifen; P4 Hinweis „Mitteilungen ausgeschaltet“ mit Knopf „Einstellungen öffnen“ (Garten nach dem Speichern, Profil am Schalter), Einschalten fragt neu; P3/P6/P8 Bilder (3-start mit fälliger Pflanze, 7-bezahlseite-polnisch, 5-detail-eigener-name) + Einheitstests; D1/D10 Papierstreifen, Begrüßung mit Beispielfoto, Abzeichen als Mini-Blätter; D7 Punkt/Tropfen/Blatt + Heute-Spalte; D8 Profil-Abstand unten, weicher Übergang am Knopfblock, Zustimmung kürzer und in „Sie“; D9 Profil #F5F9F8 (Kern-Seiten: Kern-Wunsch); D11 Gift-Kopf als eine Fläche, Foto 16:10 mit „Beispiel“-Marke, Name höher; D12 Bezahlseite ohne Untertitel; Fingerprobe nur einmal. Commit 7cfa53d12: CI 50963553975 grün (23 Tests), Fotos 50963786114 (562e495bd). Nachbesserung danach: „1 Aufgabe“ (Einzahl), Papierstreifen deutlicher, Gift-Hinweis ohne Saft-Text beginnt groß (bfb0edac9: CI 50974448084 grün, 23 Tests; Fotos 50974579520 → 155a5b035). Papierstreifen #E4ECE7 auf Weiß nur schwach sichtbar. Weiter: Nachprüfer Lauf 2.
  Offen (Kern): Grund #F5F9F8 auf Begrüßung/Fragebogen/Zustimmung/Bezahlseite und unter der Menüleiste, Schild-Kachel der Zustimmung, Herbarblatt in der Begrüßung (Wünsche in APP.md). Profil: Abzeichen-Reihe liegt beim Öffnen unter der Menüleiste (scrollbar, Rand unten 110 pt).
- (alt) Weiter: CI 50934408059 + Fotos abwarten, Fotos ansehen, Nachprüfer (frischer Unter-Agent, _AUFTRAG_FUNKTION + design/_AUFTRAG.md), Ergebnis nach koordination/pruefung-apps/nachpruefung/Blattkunde.md.

## Stand 19.12.2026 (Zugang 2 = Konto 2, besitzer seit 9:00 Wien) – neueste oben
- Übernahme nach auftraege.md 18.12. 10:40 (projekte/pflanzen.json `besitzer: Zugang 2`). Konto 1 arbeitet hier nicht mehr.
- TestFlight: Uploads 50265594227 (18.12.) , 50466173104 (19.12. 09:38), 50557341040 (20.12. 01:08) und 50698542689 (21.12. 01:07) scheiterten an „Error Downloading App Information“ (App-Eintrag fehlt, steht in FUER_NIELS_AM_ENDE.md).
  Andere Apps scheitern am 19.12. früh genauso → erneut starten, sobald dort ein Upload klappt: `gh api -X POST …/workflows/testflight.yml/dispatches -f ref=claude/pflanzen-leitbild -f inputs[app]=Blattkunde`.
- iCloud (P11) zurückgestellt bis Niels' Ja (gemeinsame Linie „nur lokal“, entscheidungen/pflanzen.md 19.12.).
- Bildschirmfotos vollständig (Lauf 50463624291, 16 Fotos in docs/screenshots/Blattkunde-*). Danach Ergebnis-Bildschirm verbessert (Commit „Beispiel-Marke lesbar …“, CI 50464957179 grün, Fotos 50465037275): „Beispiel“ jetzt im Akzent lesbar, Gift-Hinweis „… Rachen. Im Zweifel …“.

## Stand 18.12.2026 (Konto 1, besitzer) – neueste oben
- Grundstil „Lichtblatt“ nach Blindprüfung (7,5 vor Haarlinie 6,5, Kühlbogen 6), Schalter `HerbStyle` (`-grundstil haarlinie|kuehlbogen`).
- Start neu nach Entwurf: vier Foto-Plätze, Heute, letzter Beleg, Doktor, Lichtmesser. 11 neue Texte in 8 Sprachen.
- BEGRUENDUNG.md + VORSTELLUNG.md geschrieben; Entscheidungen auf cznay1 (`koordination/entscheidungen/pflanzen.md`).
- Nächste Schritte: CI grün abwarten (Fotos-Lauf legt `docs/screenshots/Blattkunde-*.jpg` ab), dann TestFlight (`testflight.yml`, app=Blattkunde).
  Scheitert der Upload mit „Error Downloading App Information“: App-Eintrag fehlt → steht in FUER_NIELS_AM_ENDE.md.


Stand 14.12.2026 abends: Konto 2 hat übernommen (Entwürfe v1, Astra-Auftrag). Konto 1: bitte still enden (auftraege.md 18:05).
Zweig: claude/pflanzen-leitbild (von claude/project-thread-hebc7k, .claude/settings.json schon enthalten).

Erledigt: LEITBILD.md (PictureThis, nur Websuche – App Store/Hilfe-Seiten aus der Cloud gesperrt), SOLL.md Fassung 1, Videoauftrag 6 Links
(docs/leitbild/videos/auftraege.md auf cznay1), Hürden + Entscheidungen auf cznay1, Projektseite pflanzen.json mit Meilensteinen.

Nächste Schritte (Reihenfolge):
1. 9 weitere Videos suchen (Ziel 15, auch Planta/PlantIn), Video-Auswertung lesen, Funktionsliste vollständig (haben wir/besser/bewusst nicht).
2. Aufbau-Variante aus docs/VARIANTEN.md zuteilen, Stilregister lesen.
3. Entwürfe: v1 erledigt (entwuerfe/v1, bewertung.md). Astra-Entwürfe + Abstimmung beauftragt (docs/qualitaet/gegenlesen/anfrage.txt, frage-design-pflanzen-entwurf-1). Danach Runde 2 mit den 3 Verbesserungen, dann Bau.
4. Name + Logo mit Astra (Nachtrag 19:40), danach Ordner ggf. umbenennen.
5. Bau: Apps/<Name> (XcodeGen), proxy/src/recipes/pflanzen.ts, 8 Sprachen.

## Stand Konto 2 (14.12.2026 ~21:20 Wien)
- Astra-Entwurfslauf `frage-design-pflanzen-entwurf-1` gestartet (Workflow „Konzept-Gegenlesen“ per workflow_dispatch, da [skip ci] den Push-Auslöser unterdrückt). Ergebnis auf cznay1 unter docs/qualitaet/gegenlesen/ (Datei mit „pflanzen-entwurf-1“ im Namen).
- Nächste Runde: Astra-Ergebnisse abholen (frage-design-pflanzen-entwurf-1, frage-name-pflanzen-1; Warteschlange lang), Astra-HTML rendern, gemeinsame Bewertung Name/Symbol/Design (bis 3 Runden), abstimmung.md; dann Bau mit Platz 1 (entwuerfe/v2, Stil Herbarbeleg) und Gewinner-Name.
- Entwürfe neu erzeugen: `python3 entwuerfe/v1/gen.py && python3 entwuerfe/v1/render.py` (Playwright vorhanden).

## Übergabe an „1 App-Programmierung › Pflanzen bestimmen (Teil 2)“ (14.12.2026 22:10 Wien, Konto 2)
Teil 1 ist voll (Tokens). Stand: Leitbild, Soll (inkl. „Marke und Gestaltung“), Entwürfe v1 + v2 (Platz 1 je Bildschirm = Empfehlung, Stil Herbarbeleg,
entwuerfe/v2/tafeln/empfehlung-herbar.png), Bewertung (bewertung.md), Namen Claude (marke/namen-claude.md: Specimo, Folivo, Herbaro), 3 Symbole (marke/).
Astra-Aufträge offen in docs/qualitaet/gegenlesen/anfrage.txt (cznay1): frage-design-pflanzen-entwurf-1 (Zeile ~144), frage-name-pflanzen-1 (Zeile ~221); noch kein Ergebnis.
Nach auftraege.md 22:00: bis zur Astra-Antwort mit dem vorläufigen Claude-Ergebnis weiterarbeiten → **vorläufiger Name Specimo**, Symbol „merkmal“.
Nächster Schritt = BAU: Ordner (Apps/Specimo oder Blattkunde behalten, bis der Name feststeht – Ordnername nur einmal ändern), XcodeGen project.yml, Recipe.swift,
Theme zentral (Werte aus entwuerfe/v2/stile.json „herbar“), Bildschirme nach Platz 1, proxy/src/recipes/pflanzen.ts, 8 Sprachen + Sprachwahl,
check_strings, Kern nicht ändern; Vorlage: docs/NEUE_APP_HINZUFUEGEN.md und eine fortgeschrittene Konto-2-App (z. B. claude/fundwert-leitbild).
Astra-Ergebnisse, sobald da: rendern (entwuerfe/astra/), gemeinsame Bewertung, abstimmung.md, Platz 1 ggf. tauschen (Theme zentral).
Wecker: „Wecker › Pflanzen bestimmen (stündlich)“ zeigt jetzt auf Teil 2.

## Stand Teil 2 (14.12.2026 ~23:15 Wien, Konto 2)
- Testversion gebaut (Commit b05e6d40): `Sources/` (Recipe, Models, Garden, L10n, Views: Herbar-Stil zentral, Start, Ergebnis, Doktor, Garten/Herbar, Profil),
  `Resources/` (Schriften OFL, DemoPlant.json für Bestimmen + Doktor, Symbol „merkmal“), `Tests/`, `screenshots.txt`, `APP.md`, `docs/pflanzen/`.
- Proxy: `proxy/src/recipes/pflanzen.ts`, `pflanzen-doktor.ts`, `proxy/test/pflanzen.test.ts` (95 Tests grün).
- Texte: Quelle `texte/de_en.py` + `texte/<sprache>.json`, erzeugen `python3 Apps/Blattkunde/texte/build.py`, dann `python3 scripts/check_strings.py`.
- `scripts/aktive_apps.txt` nur auf diesem Zweig um „Blattkunde“ ergänzt (sonst baut die CI die App nicht). Beim Einmischen in den Sammelzweig weglassen.
- Prüflauf: Commit OHNE [skip ci] auf diesem Zweig baut nur Blattkunde (workflow_dispatch würde auch GainPlate/Wiederwert bauen).
- Offen: Prüflauf-Ergebnis, Lichtmesser (P7), iCloud (P11), Astra-Ergebnisse, Videos 15+, Store-Texte 8 Sprachen, TestFlight.

## Übergabe Teil 2 → Teil 3 (14.12.2026 ~23:55 Wien, Konto 2)
- Testversion vollständig: Recipe, Models, Garden, L10n, Views; Tests; DemoPlant.json (Bestimmen + Doktor); 8 Sprachen über `texte/de_en.py` + `texte/<sprache>.json`
  → `python3 Apps/Blattkunde/texte/build.py`; check_strings grün. Proxy `pflanzen.ts` + `pflanzen-doktor.ts`, `proxy/test/pflanzen.test.ts` (95 Tests grün).
- Auftrag 23:25 umgesetzt: Stil „Herbarbeleg“ verworfen; Projektstandard Design zentral in `Sources/Views/Herbar.swift` (Namen aus Fassung 1: `violet` = Akzent,
  `ochre` = Tönung, `night` = Hauptknopf). Schriften entfernt (SF Pro). Neues App-Symbol (Linien-Blatt auf Weiß).
- Aufbau-Variante: dock|segments|tiles|links|straightToScan|calm|checklist|corners|stepper|filled|capsule,solid|grouped|default,semibold (Abstand 7).
- Prüflauf CI 49405366420 (Commit 90ba0597) gestartet; nicht auf den Zweig pushen, solange er läuft.

## Stand Teil 3 (14.12.2026 ~23:40 Wien, Konto 2)
- **Name Sepalio** gewählt (blinde gemeinsame Bewertung Claude + Astra, `marke/abstimmung-name.md`), eingebaut: CFBundleDisplayName, AppRecipe.displayName,
  Kamera-Text 8 Sprachen, Erinnerungs-Titel. Ordner/Ziel heißen noch „Blattkunde“ → einmalig umbenennen NACH grünem Prüflauf (project.yml, aktive_apps.txt, Pfade).
- **Akzent Veilchen-Violett #6A4BE0** (Tönung #F0ECFD, dunkel #A48BFF/#241B45) statt Petrol-Türkis: Fangbuch hatte Petrol 22 s früher reserviert. Symbol umgefärbt,
  AccentColor angepasst, Stilregister auf cznay1 geändert.
- Astra-Entwürfe Fassung 2 eingereiht: `frage-prio-design-pflanzen-entwurf-2` (anfrage.txt auf cznay1). Ergebnis rendern (entwuerfe/astra/), blind bewerten
  (Blindtest „menschlich, leicht“), bis 3 Runden, Platz 1 einbauen, Entwurfs-Frage `fragen/pflanzen-entwuerfe-v2.json` mit Bildschirmen.
- Commit 1aea8390 (Name + Farbe) liegt lokal bzw. wird nach Ende des Prüflaufs gepusht.
