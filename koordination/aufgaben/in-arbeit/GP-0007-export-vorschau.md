# GP-0007 Export zeigt vorab, was in der Datei steht

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Profil-Zeile „Daten exportieren“ zeigt vor dem Export, was die Datei enthält: Mahlzeiten, Gewicht, Einstellungen (D107). |
| Abnahmekriterien | Vorschau-Text DE/EN, Test ohne Oberfläche, der die Liste aus den tatsächlich exportierten Feldern ableitet (nicht fest geschrieben); `check_strings.py` grün; CI grün. Datenschutz: keine Übertragung, nur lokale Datei. |
| Eingaben | `NewProfileView.swift` und Export-Logik in `Apps/GainPlate/Sources/`, Zweig `rszyxa`. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine; Datenschutz-Bereich: Schlussprüfung Klasse X durch Zugang 1 vor dem Zusammenführen |
| Bearbeiter und Prüfer | Zugang 2 (Opus), seit 5.12.2026 23:40 UTC; Schlussprüfung Klasse X durch Zugang 1 |
| Ergebnis | |

Angelegt von Zugang 1 am 5.12.2026 23:20 UTC. Eigener Zweig `claude/zugang2-gp-0007`, Pull Request in den genannten Zweig; Zusammenführen macht Zugang 1.
