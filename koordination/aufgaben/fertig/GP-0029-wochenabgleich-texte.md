# GP-0029 GainPlate: Wochen-Abgleich frei oder Premium, Texte an den Code angleichen

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle Texte sagen dasselbe darüber, ob der Wochen-Abgleich (Vorschlag für ein neues Tagesziel) frei oder Premium ist, und zwar das, was der Code tatsächlich tut (ehrliche Bezahlseite). |
| Abnahmekriterien | Im PR mit Datei und Zeile belegt, wie der Code den Wochen-Abgleich freischaltet (AccessGate/Premium-Prüfung oder frei); `paywall.free`, `weeklyPremiumLine`, `help3.subscription.body` (DE+EN) daran angeglichen; Code-Verhalten NICHT ändern (das wäre eine Geschäftsentscheidung); Test, der den Text mit dem Schalter im Code abgleicht; `scripts/check_strings.py` grün; CI grün. Weil Bezahl-Nähe: vor dem Zusammenführen Schlussprüfung Klasse X (Zugang 2 trägt das Urteil im Ergebnis ein). |
| Eingaben | VORSCHLAG in `fertig/VORSCHLAG-Z2-gainplate-wochenabgleich.md`; `Apps/GainPlate/docs/store-texte-pruefung.md` (rszyxa). |
| Klasse und Modell | S (Sonnet), Schlussprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 07:27 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/92 (CI grün, App bauen GainPlate success, konfliktfrei mit rszyxa um 07:30). Code: `ProgressAreas.swift:713` – Vorschlag (raise/lower) nur mit `PremiumGate.hasAccess`, Ist-gegen-Plan (`:697`) und Ziel von Hand frei; `PremiumRules.swift:22/117–119`. Texte `paywall.free` und `help3.subscription.body` (DE+EN) angeglichen; `weeklyPremiumLine` ist eine Funktion, ihr Text `pay5.weekly.own` bleibt (wahr). Test `PremiumGateTests.testWeeklyAdjustSuggestionIsPremiumAndTheTextsSayExactlyThat`. **Schlussprüfung Klasse X (Zugang 2, Opus): bestanden.** Belege im Code selbst nachgelesen; keine Verhaltensänderung; „für immer gratis“ deckt sich mit der sichtbaren Liste `pay5.free.note`; das alte „%d Schätzungen gratis“ widersprach `freeEstimates == 0` und ist weg. Hinweis: `paywall.free` wird im GainPlate-Code nicht benutzt. |

Angelegt von Zugang 1 am 6.12.2026 06:08 UTC. Eigener Zweig `claude/zugang2-gp-0029`, PR nach `claude/project-thread-rszyxa` (Zusammenführen erst nach dem Halt für den Fotolauf, siehe STATUS.md).

Zusammengeführt nach rszyxa durch den GainPlate-Strang (geprüft 6.12. 08:15 UTC).
