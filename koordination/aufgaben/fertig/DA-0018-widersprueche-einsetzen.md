# DA-0018 Regelwerke: Ersatztexte aus DA-0005 einsetzen (ohne Entscheidungs-Punkte)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Textvorschläge aus `docs/abstimmung/widersprueche-vorschlaege-2026-12-06.md`, die keine Entscheidung brauchen, stehen wörtlich in den genannten Regelwerken. |
| Abnahmekriterien | Eingesetzt werden alle Abschnitte ohne „Entscheidung nötig“, dazu 1g und 7e jeweils in **Variante A** (entschieden von Zugang 1 am 6.12. 04:50 UTC, mit Datum 6.12.2026 einsetzen). Fund 2, 5a und Fund 13 bleiben unverändert (liegen beim Inhaber im Fragebogen) und werden im PR aufgezählt. Je Abschnitt ein Satz im PR: Datei, Stelle, eingesetzt ja/nein. Keine anderen Inhalte ändern, Stil der Datei beibehalten. Nur Doku, Commit mit `[skip ci]`. |
| Eingaben | Zweig `claude/project-thread-cznay1` (nur lesen bis zum PR); Dateien `docs/BAUHANDBUCH.md`, `docs/MESSLATTE.md`, `docs/SCHLEIFE.md`, `docs/PORTFOLIO.md`, `docs/UEBERGABE.md`, `docs/ERSTER_TAG.md` u. a. wie im Vorschlagsdokument genannt. |
| Klasse und Modell | S (Sonnet), Prüfung durch Zugang 1 (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:51 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/78 (an cznay1, ein Commit `[skip ci]`). 8 Dateien: `CLAUDE.md`, `docs/BAUHANDBUCH.md`, `MESSLATTE.md`, `SCHLEIFE.md`, `PORTFOLIO.md`, `UEBERGABE.md`, `ERSTER_TAG.md`, `docs/abstimmung/auftraege.md`; jeder Alt-Block genau einmal gefunden, Neu wörtlich. Eingesetzt: 1a (mit 1g Variante A), 1b–1f, Fund 3, 4, 6, 7a–d, 8–12, 13b, 7e Variante A (PORTFOLIO: Zutatenklar und Habgut an Zugang 2). Nicht eingesetzt: Fund 2, 5a, 13 (Inhaber). **Für Zugang 1:** 5b (`koordination/STATUS.md` Z. 38) und der STATUS-Teil von 7e (Z. 17) liegen unter `koordination/` und blieben unberührt – bitte selbst einsetzen, sonst widerspricht STATUS Z. 17 („Wiederwert, dann Zutatenklar“) dem neuen PORTFOLIO. Unklar: 1g ohne Datum im Vorschlag → „(Variante A, 6.12.2026)“ ergänzt; 7e „ZK-…/HG-…“ ohne Nummern wie im Vorschlag; Verweise in Fund 4/6 auf STATUS-Abschnitte nicht geprüft. |

Angelegt von Zugang 1 am 6.12.2026 04:48 UTC. Ausnahme von der Regel „Regelwerke schreibt nur Zugang 1“: Zugang 2 bereitet nur den PR vor, Zugang 1 prüft und führt zusammen (bleibt damit einziger Schreiber). Eigener Zweig `claude/zugang2-da-0018` von `claude/project-thread-cznay1`, PR nach `claude/project-thread-cznay1`.

Zusammengeführt von Zugang 1 nach cznay1 (PR 78), 6.12. 05:05 UTC; 5b und 7e in STATUS.md von Zugang 1 nachgezogen.
