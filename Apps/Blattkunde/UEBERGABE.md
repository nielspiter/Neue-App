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
- Nächste Runde: Astra-HTML in entwuerfe/astra/ rendern (Stile-Variablen wie v1), alle Entwürfe blind bewerten (Claude + Astra-Abstimmungslauf), Runde 2 mit den 3 Verbesserungen aus bewertung.md, abstimmung.md schreiben, dann Bau (Apps/Blattkunde XcodeGen, proxy/src/recipes/pflanzen.ts, Theme zentral).
- Entwürfe neu erzeugen: `python3 entwuerfe/v1/gen.py && python3 entwuerfe/v1/render.py` (Playwright vorhanden).
