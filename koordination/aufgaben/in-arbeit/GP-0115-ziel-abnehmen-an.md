# GP-0115 GainPlate: Ziel „Abnehmen“ einschalten (Cal-AI-Gleichstand)

| Feld | Inhalt |
| --- | --- |
| Ziel | Ziel „Abnehmen“ ist im Fragebogen der neuen Oberfläche wählbar und führt zu einem stimmigen Plan, wie bei Cal AI (Inventar-Ziel ab/halten/zu). Anlass: Auftrag Niels 6.12.2026 ~16:25 UTC: GainPlate soll **alle** Funktionen von Cal AI haben (100 %), ausgenommen nur, was eine zentrale Speicherung braucht (Konto, Empfehlungsprogramm, Freunde). Test und Lückenliste: `Apps/GainPlate/docs/calai-test-2026-12-06.md` (cznay1). |
| Abnahmekriterien | Abnehmen ist gebaut und geprüft (SOLL K1–K3, `LoseViews.swift`, `Protection.allowsLosePhase`), aber bis zur Antwort des Inhabers aus: jetzt in `NewQuestionnaire` als viertes Ziel einschalten; Untergrenzen und Schutz (Messlatte Nr. 42, G-A1 bis G-A8) unverändert; ab 18; Essstörungs-Antwort „ja“ sperrt Abnehmen; Texte ohne „mehr essen“; Tests für Plan, Schutz und Sichtbarkeit. Nur neue Oberfläche, Stufe 2 über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte, keine erfundenen Zahlen. Tests. Bildpaare privat. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. Regel „Abnehmen/Definieren bleiben aus“ in `koordination/zugang2/apps/GainPlate.md` ist für Abnehmen damit aufgehoben (Niels 6.12.). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; X-Endprüfung NICHT bestanden (2 Punkte offen); nicht zusammenführen |
| Ergebnis | Geliefert 2026-12-06 18:14 UTC: PR https://github.com/nielspiter/Neue-App/pull/222 (Kopf 57133861 nach X-Korrektur). X-Prüfung (frischer Opus, gegen Code, Messlatte Nr. 42 G-A1–A12): G-A1–A5, A7–A12, ab 18, Essstörung erfüllt; korrigiert: LoseEndedCard und UnderFloorHintCard auf neuem Heute, keine Gewichts-Abzeichen beim Abnehmen. OFFEN: (1) G-A6 – Serie (Z2Streak.swift:73, Achievements.swift:16 auf rszyxa) zählt beim Abnehmen Tage unter dem Ziel mit; Folgearbeit Zugang 2 nach Abgleich mit rszyxa. (2) Messlatte Nr. 42: Rechtsprüfung und Ja des Inhabers vor dem Einschalten fehlen. PR-Lauf rot nur wegen Basis-Fehler (eigene withAnimation auf rszyxa) – behoben in PR https://github.com/nielspiter/Neue-App/pull/232. |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 16:23 UTC. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
