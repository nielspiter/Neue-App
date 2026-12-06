# ZK-4 Zutatenklar: Ladebild und Bezahlseite am Foto prüfen (SOLL P10, P11, nur Befund)

| Feld | Inhalt |
| --- | --- |
| Ziel | Es gibt einen belegten Befund, ob Ladebild und Bezahlseite ehrlich und stimmig sind; Preise und Bezahlmodell werden nicht geändert. |
| Abnahmekriterien | Private Fotos (nicht in `screenshots.txt`) von Ladebild, Bezahlseite und Profil; Tabelle Soll gegen Ist: Testzeit 7 Tage (`trialDays: 7`), Gratis-Zahl 10 (`freeScans`), Vorteile nur echte Abo-Vorteile, Kündigen sichtbar, vier Ladeschritte ehrlich (`scan.step.4` „Mit deinem Profil abgleichen“: geschieht auf dem Gerät, nicht beim Dienst); jede Abweichung als Frage an Niels formuliert; kein Code geändert. |
| Eingaben | `Apps/Zutatenklar/Sources/Recipe.swift`, `Sources/Views/PlanView.swift`, Texte `paywall.*`, `plan.price.*`, `scan.step.*`; Kern `PaywallView`, `ScanFlowView` (nur lesen); SOLL P10, P11 (PR 24); Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (Fotos brauchen CI-Lauf mit Bildern); vor ZK-6. |
| Bearbeiter und Prüfer | geliefert und von Zugang 2 in `claude/zugang2-zutatenklar-nah` zusammengeführt (Doku-PR). Zugang 2, 6.12.2026 08:30 UTC |
| Ergebnis | PR 115 (zusammengeführt in zutatenklar-nah): `Apps/Zutatenklar/docs/befund-ladebild-bezahlseite.md`, kein Code geändert. Soll/Ist: Gratis 10 stimmt (eine Quelle); Profil bleibt auf dem Gerät, belegt (`context: { [:] }`, Urteil lokal in `Rules.status`); Kündigen im Code sichtbar (Bezahlseite + Profil). Abweichungen: (1) App `trialDays: 7`, aber `docs/EINRICHTUNG.md:68` sagt Jahresabo 3 Tage; Bezahlseite zeigt, was bei Apple steht. (2) Vorteil „Ohne Abo frei: …“ (`paywall.b.free`) ist kein Abo-Vorteil. (3) Ladeschritte laufen nach der Uhr (Kern, alle Apps). Fragen an Niels (5, Wortlaut in der Datei): Testzeit 7 oder 3 Tage? Zeile „Ohne Abo frei“ weg oder als Hinweis? Ladeschritte nach Uhr recht? Ladebild-Foto braucht Kern-Haltezeichen – beantragen oder iPhone-Prüfung reicht? Kündigen-Knopf im Profil nach Scrollen gut genug? Foto-Lauf 191 grün (privat, Artefakt „screenshots-Zutatenklar-1“, 1 Tag), Wegwerf-Zweig `claude/zugang2-zk-0007-lauf`; Fotos von Zugang 2 nicht angesehen (kein Zugriff), Ladebild nicht fotografierbar ohne Kern-Änderung. |

Vorgeschlagen von Zugang 2 am 6.12.2026. Bezahlseite und Preise nur als Frage an den Inhaber; passt für beide Leitbilder.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC (Zutatenklar vorgezogen, Inhaber 5.12. 16:25). PRs bis Mi 9.12. 11:00 Wien auf den Sammelzweig `claude/zugang2-zutatenklar-nah` (Zugang 2 legt ihn von `hebc7k` an und führt dort selbst zusammen); danach führt Zugang 1 gesammelt nach `hebc7k`. Reihenfolge: nach den offenen WW-Paketen.
