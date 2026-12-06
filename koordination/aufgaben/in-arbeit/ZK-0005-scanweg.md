# ZK-2 Zutatenklar: ein Scan-Weg, nichts verdeckt (SOLL P8)

| Feld | Inhalt |
| --- | --- |
| Ziel | Hinter dem Schalter führt ein Kamera-Knopf in der Mitte der Menüleiste zur Prüfung; kein schwebender Knopf verdeckt Lexikon, Regal oder Profil. |
| Abnahmekriterien | Bei `NewSurface.isOn` nutzt die App die Kern-Variante `.dock` (oder `.quiet`) statt `.classic`; Test, dass der Schalter die Variante wählt; private Fotos aller vier Reiter hell/dunkel und große Schrift ohne verdeckten Inhalt; „Zutaten prüfen“ in höchstens 2 Tippern vom Start; ohne Schalter unverändert; CI grün. |
| Eingaben | `Apps/Zutatenklar/Sources/Views/RootView.swift` (heute `hidesScanButtonOn: ["check", "shelf"]`), `Sources/Recipe.swift` (`shell: .classic`), Kern-Varianten in `Packages/PhotoCore/Sources/PhotoCore/Design/Theme.swift` (nur lesen); Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | ZK-1 |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, 6.12. 11:06 UTC), Prüfung und Zusammenführen in zutatenklar-nah durch Zugang 2 (Opus) |
| Ergebnis | |

Vorgeschlagen von Zugang 2 am 6.12.2026. Leitbild-Nr. 1; passt für beide Leitbilder, weil Pflicht P8 im SOLL. Kern nicht ändern.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC (Zutatenklar vorgezogen, Inhaber 5.12. 16:25). PRs bis Mi 9.12. 11:00 Wien auf den Sammelzweig `claude/zugang2-zutatenklar-nah` (Zugang 2 legt ihn von `hebc7k` an und führt dort selbst zusammen); danach führt Zugang 1 gesammelt nach `hebc7k`. Reihenfolge: nach den offenen WW-Paketen.
