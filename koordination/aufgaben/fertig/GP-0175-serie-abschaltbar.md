# GP-0175 GainPlate: Serie in Stufe 2 abschaltbar

| Feld | Inhalt |
| --- | --- |
| Ziel | SOLL „Serie und Abzeichen: Serie abschaltbar, zeigt nie einen Verlust, wird nie verkauft (… Ausschalten fehlt)“. Der Serien-Zähler auf „Heute“ (GP-0117) stand in Stufe 2 immer da. Schalter „Serie auf ‚Heute‘ zeigen“ (ab Werk an) im Serien-Blatt und unter Profil › Einstellungen › „Heute anpassen“. |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2`; ab Werk wie bisher; Schutzfall/Pause bleiben aus, Schalter kann das nie aufheben; Einträge und Abzeichen unberührt; DE+EN; Tests. |
| Eingaben | `Sources/Views/NewTodayView.swift` (`headerWithStreak`), `Sources/Views/Z2StreakViews.swift`, `Sources/Views/TodayCustomizeSheet.swift`, rszyxa |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 07.12.2026 23:20 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 08.12. 00:18 UTC; PR https://github.com/nielspiter/Neue-App/pull/322 (Zweig `claude/gp-0175-serie-aus`), 4 Tests `Z2Gp0175StreakSwitchTests`; CI grün (PR-Lauf 2086 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 07.12.2026 aus SOLL.md (Abschnitt „Serie und Abzeichen“). Zweig `claude/gp-0175-serie-aus`.
