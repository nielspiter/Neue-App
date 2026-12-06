# DA-0025 GainPlate: englische Texte der Stufe-2-Pakete prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Die EN-Texte, die GP-0020 bis GP-0032 neu eingeführt haben (Wochenleiste, Tage mit Einträgen, Spanne/Herkunft, Herkunfts-Etiketten, Rückgängig-Leiste, Wortwahl, Profil-Gruppen, Datenkarte, Wochen-Abgleich), sind natürliches, kurzes App-Englisch. |
| Abnahmekriterien | Prüfbericht als Nachtrag in `Apps/GainPlate/docs/en-pruefung-2026-12-06.md`; eindeutige Fehler direkt in `en.lproj` beheben, Stil nur im Bericht; die von der X-Prüfung festgelegten Texte `gp7.preview*` und `gp26.dataCard.body` NICHT ändern (nur Befund melden); `scripts/check_strings.py` grün; nur EN-Texte. |
| Eingaben | `claude/project-thread-rszyxa` (Stand nach 34560db4), DA-0015 als Vorbild. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 08:02 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 07:34 UTC. Eigener Zweig `claude/zugang2-da-0025`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.
