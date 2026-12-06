# ZK-4 Zutatenklar: Ladebild und Bezahlseite am Foto prüfen (SOLL P10, P11, nur Befund)

| Feld | Inhalt |
| --- | --- |
| Ziel | Es gibt einen belegten Befund, ob Ladebild und Bezahlseite ehrlich und stimmig sind; Preise und Bezahlmodell werden nicht geändert. |
| Abnahmekriterien | Private Fotos (nicht in `screenshots.txt`) von Ladebild, Bezahlseite und Profil; Tabelle Soll gegen Ist: Testzeit 7 Tage (`trialDays: 7`), Gratis-Zahl 10 (`freeScans`), Vorteile nur echte Abo-Vorteile, Kündigen sichtbar, vier Ladeschritte ehrlich (`scan.step.4` „Mit deinem Profil abgleichen“: geschieht auf dem Gerät, nicht beim Dienst); jede Abweichung als Frage an Niels formuliert; kein Code geändert. |
| Eingaben | `Apps/Zutatenklar/Sources/Recipe.swift`, `Sources/Views/PlanView.swift`, Texte `paywall.*`, `plan.price.*`, `scan.step.*`; Kern `PaywallView`, `ScanFlowView` (nur lesen); SOLL P10, P11 (PR 24); Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (Fotos brauchen CI-Lauf mit Bildern); vor ZK-6. |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 08:16 UTC |
| Ergebnis | |

Vorgeschlagen von Zugang 2 am 6.12.2026. Bezahlseite und Preise nur als Frage an den Inhaber; passt für beide Leitbilder.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC (Zutatenklar vorgezogen, Inhaber 5.12. 16:25). PRs bis Mi 9.12. 11:00 Wien auf den Sammelzweig `claude/zugang2-zutatenklar-nah` (Zugang 2 legt ihn von `hebc7k` an und führt dort selbst zusammen); danach führt Zugang 1 gesammelt nach `hebc7k`. Reihenfolge: nach den offenen WW-Paketen.
