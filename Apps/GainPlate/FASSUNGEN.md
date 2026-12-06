# GainPlate – gesicherte Fassungen (Backup, nichts wird gelöscht)

Inhaber 5.12.2026: „Sichert die anderen Elemente als Back-up.“ Beim Eins-zu-eins-Nachbau nach Cal AI wird nichts entfernt:
Eigenes wird abgeschaltet (Schalter oder eigene Fassung), der Code bleibt. Jede Fassung ist über ihren Stand im Verlauf
von `claude/project-thread-rszyxa` jederzeit zurückholbar (`git checkout <Stand> -- Apps/GainPlate`).

| Fassung | Stand | Was es ist | Wie erreichbar |
|---|---|---|---|
| 1 „bisherige Oberfläche“ | 454eb830 (rszyxa) / ba12e584 (hebc7k) | Vier Reiter (Heute, Tagebuch, Fortschritt, Plan), alle eigenen Bereiche | Weiter im Code, in der Test-Fassung über den Schalter „Neue Oberfläche (Test)“ auf Profil |
| 2 „nahe Fassung, Stand vor 1:1-Nachbau“ | 2cbfbed7 (rszyxa) | Neue Oberfläche Stufe 1 mit eigenen Ergänzungen (Tagesziele mit Ringen, Merken, Sicherung, Ziel-Fortschritt, langes Drücken) | Dieser Stand; Ergänzungen, die beim Nachbau ersetzt werden, bekommen einen eigenen Schalter statt gelöscht zu werden |
| 3 „nahe Fassung Stufe 1, vor eigenem Aussehen“ | 0499b496 (rszyxa) | Neue Oberfläche Stufe 1 nach dem 1:1-Nachbau (D1–D189) | Dieser Stand; danach bleibt sie über `SurfaceStyle.stage1` erreichbar (Test-Schalter „Eigenes Aussehen (Test)“ aus) |

Regel für den Nachbau: Wird ein eigenes Element durch das Cal-AI-Vorbild ersetzt, steht es hier mit Datei und Stand,
und es bleibt hinter einem Schalter oder in der alten Fassung erreichbar.

## Änderungen der nahen Fassung 5.12. (D103–D161, nur hinter dem Schalter „Neue Oberfläche“)

Alle folgenden Änderungen greifen nur bei `NewSurface.isOn`; die alte Oberfläche (Fassung 1) zeigt weiter das Bisherige.
Nichts wurde gelöscht.

| Bereich | Was neu ist | Aufgaben |
|---|---|---|
| Löschen | 5 Sekunden „Rückgängig“ bei Mahlzeit, Training, Wiegung, eigenem Lebensmittel und Gericht | D108, D110–D112, D142 |
| Bedienbarkeit | Wochenleiste 44 pt mit Vorlesetext; Wischkarten wachsen mit der Schrift; Makro-Kacheln bei größter Schrift untereinander; Schnellwahl-Knöpfe 44 pt mit „ausgewählt“ | D103–D105, D113, D145, D146, D158 |
| Farben | Hauptknöpfe schwarz statt Kern-Orange (Bezahlseite ausgenommen bis 12.12.); Grautexte mit besserem Kontrast; Blätter ohne orangen Akzent | D117–D119, D122–D127, D159 |
| Suche | Leerer Treffer bietet „Eigenes Lebensmittel anlegen“ mit Suchwort | D106 |
| Hilfe | Artikel Wochenleiste und Rückgängig; Karte „So hängt GainPlate zusammen“ nennt Heute, Foto, Fortschritt, Profil | D142–D144, D160 |
| Fotoliste | Private Bilder n20–n31 (Wiegungen, Lebensmittel, Erinnerungen, Health, Einstellungen, Hilfe, Detail, Portion, Gewicht, Training, dunkel) | D128–D140, D161 |

## Übernahmen von Zugang 2 (nachgetragen, GP-0013)

Jede Übernahme ist mit dem Zusammenführen nach `claude/project-thread-rszyxa` am angegebenen Datum (UTC) im Verlauf enthalten. Nichts wurde gelöscht.

| Datum | Übernahme | PR |
|---|---|---|
| 6.12.2026 00:22 | GP-0003: Kontrast-Grau an zwei Stellen angehoben (Delta-Kapsel, Tagesziele) | 20 |
| 6.12.2026 00:22 | GP-0004: größte Schrift bei Fortschritt-Diagrammen und Foto-Schnellblättern | 21 |
| 6.12.2026 00:22 | GP-0008: Grundlebensmittel-Liste für die Suche (387 Einträge, nur Namen und Synonyme) | 23 |
| 6.12.2026 00:33 | D72 (A-2026-12-05-19): Wochen-Umschalter und Energie-Karte im Fotolauf | 11 |
| 6.12.2026 02:00 | D179/D180: Hilfe-Wege auf der neuen Oberfläche | 38 |
| 6.12.2026 02:00 | D183: Suche-Prüfsatz als Test | 39 |
| 6.12.2026 03:35 | DA-0001: Tests für Logik ohne Oberfläche | 46 |
| 6.12.2026 03:58 | DA-Z2-0003: weitere Tests für Logik ohne Oberfläche (53 Tests, kein App-Code geändert) | 57 |
