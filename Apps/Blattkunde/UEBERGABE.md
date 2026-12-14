# Übergabe Blattkunde (Pflanzen bestimmen, Projekt-id „pflanzen“)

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
