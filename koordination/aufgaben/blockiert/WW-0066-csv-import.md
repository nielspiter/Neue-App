# WW-0066 Wiederwert: Viele Teile aus einer Tabelle (CSV) anlegen (L8)

| Feld | Inhalt |
| --- | --- |
| Ziel | Gegenstück zum vorhandenen CSV-Export (Inventar PR 264, Niels 6.12. „alle Funktionen“). |
| Abnahmekriterien | Import liest den eigenen Export verlustfrei zurück; fehlerhafte Zeilen werden gemeldet statt still verworfen; Test Export→Import. Nur `Apps/Wiederwert` (bei willhaben ggf. eigenes Rezept); alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ f8b5b8a0 (oder aktueller Kopf); Paket-Wunsch Zugang 2 in STATUS.md, 6.12. 23:13 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | ZURÜCKGESTELLT (Wiederwert-Strang 6.12. 23:51 UTC: für den Start ohne klaren Nutzen) – nicht nehmen |
| Bearbeiter und Prüfer | Zugang 2; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 23:52 UTC. Eigener Zweig `claude/zugang2-ww-0066`, PR nach `claude/project-thread-e4wcma`.
