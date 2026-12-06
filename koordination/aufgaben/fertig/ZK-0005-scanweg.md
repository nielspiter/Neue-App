# ZK-2 Zutatenklar: ein Scan-Weg, nichts verdeckt (SOLL P8)

| Feld | Inhalt |
| --- | --- |
| Ziel | Hinter dem Schalter führt ein Kamera-Knopf in der Mitte der Menüleiste zur Prüfung; kein schwebender Knopf verdeckt Lexikon, Regal oder Profil. |
| Abnahmekriterien | Bei `NewSurface.isOn` nutzt die App die Kern-Variante `.dock` (oder `.quiet`) statt `.classic`; Test, dass der Schalter die Variante wählt; private Fotos aller vier Reiter hell/dunkel und große Schrift ohne verdeckten Inhalt; „Zutaten prüfen“ in höchstens 2 Tippern vom Start; ohne Schalter unverändert; CI grün. |
| Eingaben | `Apps/Zutatenklar/Sources/Views/RootView.swift` (heute `hidesScanButtonOn: ["check", "shelf"]`), `Sources/Recipe.swift` (`shell: .classic`), Kern-Varianten in `Packages/PhotoCore/Sources/PhotoCore/Design/Theme.swift` (nur lesen); Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | ZK-1 |
| Bearbeiter und Prüfer | geliefert und von Zugang 2 in `claude/zugang2-zutatenklar-nah` zusammengeführt. Zugang 2 (Sonnet-Helfer), geprüft von Zugang 2 (Opus), 6.12.2026 11:20 UTC |
| Ergebnis | PR 157 (zusammengeführt in zutatenklar-nah). Ohne Kern-Änderung: `AppRecipe.shell(defaults:)` wählt bei `NewSurface.isOn` die Kern-Variante `.dock` (Kamera-Knopf Mitte, kein schwebender Knopf), sonst `.classic` unverändert; `makeTheme(shell:)` baut das Rezept, gelesen beim Start (Umschalten wirkt nach Neustart). „Zutaten prüfen“ 1 Tipp vom Start. Test `ShellChoiceTests` (3). Lauf `claude/zugang2-zk-0005-lauf` (Eltern genau 82d00915): https://github.com/nielspiter/Neue-App/actions/runs/47641613584 grün, 160 Tests, 0 Fehler. OFFEN: private Fotos der vier Reiter hell/dunkel und große Schrift noch nicht gemacht (Startargumente im PR-Text: `-newSurface YES -shotStage 2 -seedDemo YES -startTab …`) – gehört in den privaten Fotolauf von ZK-0009; Leistentexte bleiben bei großer Schrift klein (Kern, TabShell 10,5 pt). |

Vorgeschlagen von Zugang 2 am 6.12.2026. Leitbild-Nr. 1; passt für beide Leitbilder, weil Pflicht P8 im SOLL. Kern nicht ändern.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC (Zutatenklar vorgezogen, Inhaber 5.12. 16:25). PRs bis Mi 9.12. 11:00 Wien auf den Sammelzweig `claude/zugang2-zutatenklar-nah` (Zugang 2 legt ihn von `hebc7k` an und führt dort selbst zusammen); danach führt Zugang 1 gesammelt nach `hebc7k`. Reihenfolge: nach den offenen WW-Paketen.
