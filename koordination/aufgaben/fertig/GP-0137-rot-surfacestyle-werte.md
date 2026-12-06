# GP-0137 GainPlate: rszyxa-Kopf rot – feste Werte auf SurfaceStyle (EILT)

| Feld | Inhalt |
| --- | --- |
| Ziel | Kopf `claude/project-thread-rszyxa` (73f765a7, Lauf 47687611809) wieder grün. Einziger Fehler: `Z2Gp0106UniformityTests.testZ2AndNewFilesUseOnlySurfaceStyleValues` (GP-0106/D276). Ursache: feste Werte in Z2*/New*-Dateien aus parallel übernommenen PRs (vermutlich GP-0114–0121, z. B. NewTodayIdeasCard). Liste der Stellen aus dem Testlauf nehmen, Werte aus `SurfaceStyle` holen (nahe Fassung, Cal AI 100 %), nur begründete Ausnahmen in der Ausnahmeliste des Tests mit Grund. |
| Abnahmekriterien | Test **nicht** aufweichen oder überspringen; Aussehen gleich; nur `Apps/GainPlate/`; Kern, Bezahlseite, `Estimate.swift` unverändert; eigener Lauf „App bauen (GainPlate)“ grün, dann PR melden. Im PR-Text die Datei-übergreifenden Prüftests nennen (D237, D283 Z2Motion, D276 SurfaceStyle). |
| Eingaben | rszyxa @ 73f765a7; Befund GainPlate-Strang 6.12. 19:45 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen vor allen anderen Paketen** |
| Bearbeiter und Prüfer | Zugang 2, Übernahme durch den GainPlate-Strang |
| Ergebnis | Erledigt durch PR 237 (claude/zugang2-gp-basis-einheit, grün), festgestellt 6.12. 19:50 UTC. |

Angelegt von Zugang 1 am 06.12.2026 19:46 UTC. Eigener Zweig `claude/zugang2-gp-0137` von rszyxa 73f765a7, PR nach `claude/project-thread-rszyxa`.
