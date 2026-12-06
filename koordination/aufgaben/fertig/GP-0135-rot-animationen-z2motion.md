# GP-0135 GainPlate: rszyxa-Kopf rot – Animationen über Z2Motion (EILT)

| Feld | Inhalt |
| --- | --- |
| Ziel | Kopf von `claude/project-thread-rszyxa` (24b08ba8, Lauf 47681508986) wieder grün. Einziger Fehler: `Z2Gp0113TransitionsTests.testNoStage2FileHasOwnAnimationValues` (GP-0113/D283). Ursache: eigene Animationen außerhalb von `Z2Motion` in `Views/NewSearchSheet.swift:349` (`withAnimation`, aus GP-0108/D278) und `Views/NewTodayIdeasCard.swift:187, 208, 213` (`withAnimation(.snappy)`, aus GP-0119). Diese Stellen über `Z2Motion` laufen lassen (z. B. `Z2Motion.open`/`change` mit reduceMotion). |
| Abnahmekriterien | Verhalten gleich; Test **nicht** aufweichen oder überspringen; nur `Apps/GainPlate/`; Kern, Bezahlseite, `Estimate.swift` unverändert; eigener Lauf „App bauen (GainPlate)“ grün, dann PR melden. |
| Eingaben | rszyxa @ 24b08ba8; Befund GainPlate-Strang 6.12. 18:46 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen vor allen anderen Paketen** |
| Bearbeiter und Prüfer | Zugang 2, Übernahme durch den GainPlate-Strang |
| Ergebnis | Erledigt durch PR 232 (Zugang 2, Zweig claude/zugang2-gp-basis-animation, „App bauen (GainPlate)“ grün), festgestellt 6.12. 18:50 UTC. Nicht mehr nehmen. |

Angelegt von Zugang 1 am 06.12.2026 18:46 UTC. Eigener Zweig `claude/zugang2-gp-0135` von rszyxa 24b08ba8, PR nach `claude/project-thread-rszyxa`.
