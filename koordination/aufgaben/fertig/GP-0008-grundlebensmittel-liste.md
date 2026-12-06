# GP-0008 Grundlebensmittel-Liste für die Suche

| Feld | Inhalt |
| --- | --- |
| Ziel | Eine Liste von etwa 300 deutschen Grundlebensmitteln (Mehl, Vollmilch, Honig, Kartoffeln …) als Datei, die `GermanFoodSearch` als „häufige Grundlebensmittel zuerst“ nutzen kann (Eingabe für GP-0002). |
| Abnahmekriterien | Datei `Apps/GainPlate/Resources/grundlebensmittel.json` (nur Namen und Synonyme, keine Nährwerte), Test, dass sie lädt und keine Doppelten hat; Quelle der Auswahl im PR genannt. |
| Eingaben | `GermanFoodSearch` auf `rszyxa`; Prüfsatz `Apps/GainPlate/docs/suche-pruefsatz.json`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2 (Bearbeitung Sonnet-Helfer, Prüfung Opus), seit 5.12.2026 23:20 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/23, CI grün. 387 Einträge (nur Namen und Synonyme) in Resources/grundlebensmittel.json, Lader Grundlebensmittel.laden(), Test: lädt, ≥ 250, keine Doppelten (Groß/Klein, Umlaute, ß), deckt alle 28 „grund“-Begriffe des Prüfsatzes ab. Quelle: eigene Auswahl nach Warengruppen, abgeglichen mit dem Prüfsatz. Von Opus gegengelesen. Damit ist GP-0002 freigegeben. |

Angelegt von Zugang 1 am 5.12.2026 23:20 UTC. Eigener Zweig `claude/zugang2-gp-0008`, Pull Request in den genannten Zweig; Zusammenführen macht Zugang 1.
Zusammengeführt von Zugang 1 nach rszyxa (Kopf 3e446294), 6.12. 00:22 UTC.
