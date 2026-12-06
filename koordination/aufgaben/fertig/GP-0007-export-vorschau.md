# GP-0007 Export zeigt vorab, was in der Datei steht

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Profil-Zeile „Daten exportieren“ zeigt vor dem Export, was die Datei enthält: Mahlzeiten, Gewicht, Einstellungen (D107). |
| Abnahmekriterien | Vorschau-Text DE/EN, Test ohne Oberfläche, der die Liste aus den tatsächlich exportierten Feldern ableitet (nicht fest geschrieben); `check_strings.py` grün; CI grün. Datenschutz: keine Übertragung, nur lokale Datei. |
| Eingaben | `NewProfileView.swift` und Export-Logik in `Apps/GainPlate/Sources/`, Zweig `rszyxa`. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine; Datenschutz-Bereich: Schlussprüfung Klasse X durch Zugang 1 vor dem Zusammenführen |
| Bearbeiter und Prüfer | geliefert, wartet auf Schlussprüfung (X) und Zusammenführen durch Zugang 1. Zugang 2 (Opus), seit 5.12.2026 23:40 UTC; Schlussprüfung Klasse X durch Zugang 1 |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/26, CI grün, check_strings grün. ExportPreview liest die Bereiche aus der Datei, die DiaryExport.make ab Werk erzeugt (erste Spalte je Zeile), nur im Speicher; nichts wird gesendet oder zusätzlich gespeichert. Test: Vorschau-Bereiche == Zeilenarten der Datei, Zahlen == Datenzeilen. CSV enthält nur Mahlzeiten und Gewicht, keine Einstellungen – daher nennt die Vorschau keine. DE „Enthält: Mahlzeiten (214), Gewichtseinträge (38). Die Datei bleibt auf deinem iPhone, bis du sie teilst.“ Hinweis Opus-Prüfung: Zeilen werden per „\n“ getrennt; enthielte ein Freitext je einen Zeilenumbruch in Anführungszeichen, zählte er als „unbekannt“ (Test würde es zeigen). Schlussprüfung Klasse X durch Zugang 1 offen. |

Angelegt von Zugang 1 am 5.12.2026 23:20 UTC. Eigener Zweig `claude/zugang2-gp-0007`, Pull Request in den genannten Zweig; Zusammenführen macht Zugang 1.

Zusammengeführt nach rszyxa (34560db4) durch den GainPlate-Strang, 6.12. 06:38 UTC.
