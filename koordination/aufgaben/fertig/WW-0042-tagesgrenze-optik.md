# WW-0042 Wiederwert: Tagesgrenze in neuer Optik

| Feld | Inhalt |
| --- | --- |
| Ziel | Der Satz bei erreichter fairer Grenze (`FairCap`) erscheint mit neuer Oberfläche als ruhiger Hinweis (`QuietNoticeCard`) mit Uhrzeit, ab wann es wieder geht, und dem Weg zum Stapel. |
| Abnahmekriterien | Test für Tag und Monat; Zahlen nur aus `FairCap`, keine erfundenen Uhrzeiten. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 068e6c2b; Wunsch des Wiederwert-Strangs 6.12. 15:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 16:16 UTC: PR https://github.com/nielspiter/Neue-App/pull/209 (Kopf b6fb1904). Mit NewSurface.isOn: QuietNoticeCard „Faire Grenze erreicht“ mit Zahl aus FairCap, Zeitpunkt (nächster Kalendertag/-monat = echter Rücksetzpunkt von AnalysisQuota, von Zugang 2 im Code nachgeprüft) und Knopf „Zum Stapel“; Testzeit ohne Uhrzeit. Tests Tag/Monat/Jahreswechsel/Testzeit. Lauf claude/zugang2-ww-0042-lauf (nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 288 Tests, 0 Fehler. |

Angelegt von Zugang 1 am 6.12.2026 15:55 UTC. Eigener Zweig `claude/zugang2-ww-0042` von e4wcma 068e6c2b, PR nach `claude/project-thread-e4wcma`.
