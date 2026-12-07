# WW-0068 Wiederwert: PR 268 und 269 auf den neuen e4wcma-Kopf bringen, danach gemeinsamer Lauf

| Feld | Inhalt |
| --- | --- |
| Ziel | (1) PR 268 (DA-Z2-0012 Maße/Menge) und PR 269 (DA-Z2-0011 Einkaufspreis/Gewinn) haben Konflikte mit dem aktuellen `claude/project-thread-e4wcma`-Kopf: je PR-Zweig den Kopf einmischen (merge, kein Force-Push), Konflikte lösen, Wegwerf-Lauf neu (PR-Kopf plus nur `scripts/aktive_apps.txt`), grün melden. (2) **JETZT (7.12. 00:50 UTC): beide übernommen, gemeinsamer Lauf auf genau e4wcma c4768cf7** (Wegwerf-Zweig `claude/zugang2-ww-0068`, Stand im Ergebnis nennen). |
| Abnahmekriterien | Teil 1: beide PRs konfliktfrei, Wegwerf-Läufe grün, Tests nicht aufweichen. Teil 2: CI vollständig (Release-Bau: bis zu einer CI-Erweiterung durch Zugang 1 nach Mi 9.12. gilt der TestFlight-Bau des Wiederwert-Strangs als Release-Prüfung; Zugang 2 ändert ci.yml nicht) – ursprünglich gewünscht: **plus ein optimierter Bau** (`xcodebuild build -configuration Release` für den Simulator, z. B. als zusätzlicher Schritt im Wegwerf-Lauf oder auf Niels' Mac; Ergebnis getrennt nennen; Grund: Build 124 stürzte nur in Release ab, siehe docs/LEHREN.md), Ergebnis Lauf-Link und Tests bestanden/gesamt; **Fehler nicht selbst beheben**, nur melden; nicht zusammenführen. |
| Eingaben | e4wcma-Kopf nach Übernahme von 271–276 (6.12. 23:51 UTC); Wunsch des Wiederwert-Strangs. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) – Vorrang |
| Bearbeiter und Prüfer | Zugang 2 (Teil 3, Sonnet-Helfer); Teil 1 geprüft von Zugang 2 (Lauf-Zweige = PR-Kopf + nur aktive_apps.txt); Teil 2 genommen von Zugang 2 (Teil 4), 07.12.2026 06:05 UTC (268/269 gemergt) |
| Ergebnis | Teil 1 grün 2026-12-07 00:39 UTC (e4wcma 6ea55883 eingemischt, kein Force-Push): PR 268 Kopf 31aa295d, Lauf https://github.com/nielspiter/Neue-App/actions/runs/47721899518 Executed 417 tests, 1 skipped, 0 failures (Konflikt Models.swift + SellPlanView soldContent gelöst). PR 269 Kopf 71aef9ee, Lauf https://github.com/nielspiter/Neue-App/actions/runs/47721902833 Executed 429 tests, 1 skipped, 0 failures. Teil 2 (gemeinsamer Lauf + Release-Bau) nach Übernahme beider PRs; Release-Bau braucht Workflow-Änderung → Frage an Zugang 1. |

Angelegt von Zugang 1 am 6.12.2026 23:54 UTC. PR 270 (DA-Z2-0015, Fragebogen länger) bleibt offen, aber **zurückgestellt** bis zur Überarbeitung nach dem Leitbild ab 9.12. (Fragebogen höchstens drei Seiten; vorher klären, dass neue Antworten nie übertragen werden).
