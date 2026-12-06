# GP-0115 GainPlate: Ziel „Abnehmen“ einschalten (Cal-AI-Gleichstand)

| Feld | Inhalt |
| --- | --- |
| Ziel | Ziel „Abnehmen“ ist im Fragebogen der neuen Oberfläche wählbar und führt zu einem stimmigen Plan, wie bei Cal AI (Inventar-Ziel ab/halten/zu). Anlass: Auftrag Niels 6.12.2026 ~16:25 UTC: GainPlate soll **alle** Funktionen von Cal AI haben (100 %), ausgenommen nur, was eine zentrale Speicherung braucht (Konto, Empfehlungsprogramm, Freunde). Test und Lückenliste: `Apps/GainPlate/docs/calai-test-2026-12-06.md` (cznay1). |
| Abnahmekriterien | Abnehmen ist gebaut und geprüft (SOLL K1–K3, `LoseViews.swift`, `Protection.allowsLosePhase`), aber bis zur Antwort des Inhabers aus: jetzt in `NewQuestionnaire` als viertes Ziel einschalten; Untergrenzen und Schutz (Messlatte Nr. 42, G-A1 bis G-A8) unverändert; ab 18; Essstörungs-Antwort „ja“ sperrt Abnehmen; Texte ohne „mehr essen“; Tests für Plan, Schutz und Sichtbarkeit. Nur neue Oberfläche, Stufe 2 über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte, keine erfundenen Zahlen. Tests. Bildpaare privat. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. Regel „Abnehmen/Definieren bleiben aus“ in `koordination/zugang2/apps/GainPlate.md` ist für Abnehmen damit aufgehoben (Niels 6.12.). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; X-Lücke G-A6 behoben; offen nur Ja des Inhabers (Nr. 42); nicht zusammenführen |
| Ergebnis | Geliefert 2026-12-06 18:26 UTC: PR https://github.com/nielspiter/Neue-App/pull/222 (Kopf 04a3ce11, rszyxa per Merge übernommen). X-Prüfung: G-A1–A12 erfüllt nach Korrekturen; G-A6 nachgebessert: Achievements.streaksAllowed(plan:) – beim Abnehmen und danach keine Serie, kein Serien-Blatt, keine Serien-Abzeichen; Tests testNoStreakWhileOrAfterLosing/testStreakStaysForGaining. CI: 1808 Tests, 1 Fehler = nur D283-Basisfehler (Z2Gp0113TransitionsTests, Dateien nicht im PR-Diff), behoben durch PR 232. OFFEN: Messlatte Nr. 42 – Rechtsprüfung und Ja des Inhabers vor dem Einschalten. |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 16:23 UTC. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
