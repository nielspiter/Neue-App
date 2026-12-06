# GP-0033 GainPlate: Fotolauf Hilfe-Suche „Foto“ vorbereiten (D177)

| Feld | Inhalt |
| --- | --- |
| Ziel | Ein privater Fotolauf-Fall zeigt die Hilfe-Suche mit dem Wort „Foto“ auf der neuen Oberfläche (Stufe 2), damit die Reihenfolge der Treffer (D176) geprüft werden kann. |
| Abnahmekriterien | Neue Zeilen in `Apps/GainPlate/screenshots.txt` nur mit Präfix `privat-` (wie GP-0017), hell und dunkel, mit `-newSurface YES -surfaceStage2 YES`; falls ein Startargument für „Hilfe mit Suchwort“ fehlt, dieses in der App ergänzen (nur Test-Startargument, ab Werk wirkungslos) mit Test; im PR die erwartete Trefferreihenfolge aus dem Code (D176) als Liste, damit der GainPlate-Strang das Bild dagegen prüfen kann. Keine Bilder ins Repo. |
| Eingaben | Aufgabe D177 und D176 in `Apps/GainPlate/AUFGABEN.md` (rszyxa); GP-0017 (PR 84) als Vorbild. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 07:50 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 07:32 UTC. Eigener Zweig `claude/zugang2-gp-0033`, PR nach `claude/project-thread-rszyxa`; den Lauf startet und wertet der GainPlate-Strang aus.
