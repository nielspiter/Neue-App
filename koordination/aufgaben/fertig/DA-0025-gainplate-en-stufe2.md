# DA-0025 GainPlate: englische Texte der Stufe-2-Pakete prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Die EN-Texte, die GP-0020 bis GP-0032 neu eingeführt haben (Wochenleiste, Tage mit Einträgen, Spanne/Herkunft, Herkunfts-Etiketten, Rückgängig-Leiste, Wortwahl, Profil-Gruppen, Datenkarte, Wochen-Abgleich), sind natürliches, kurzes App-Englisch. |
| Abnahmekriterien | Prüfbericht als Nachtrag in `Apps/GainPlate/docs/en-pruefung-2026-12-06.md`; eindeutige Fehler direkt in `en.lproj` beheben, Stil nur im Bericht; die von der X-Prüfung festgelegten Texte `gp7.preview*` und `gp26.dataCard.body` NICHT ändern (nur Befund melden); `scripts/check_strings.py` grün; nur EN-Texte. |
| Eingaben | `claude/project-thread-rszyxa` (Stand nach 34560db4), DA-0015 als Vorbild. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 08:24 UTC |
| Ergebnis | PR 111 (Basis rszyxa, f963c3f2). 54 EN-Schlüssel aus GP-0021 bis GP-0029 geprüft, Platzhalter alle gleich DE. 1 Fehler behoben (`s2.ns.help.ownFoods.extra`: „an own food“ → „one of your own foods“, Zeile ersetzt). 13 Stil-Vorschläge nur im Bericht `Apps/GainPlate/docs/en-pruefung-2026-12-06.md` (u. a. Kept/Saved = D200, „weekly check“ vs. „check-in“, `pay5.b.weekly` „adjusts your goal“ trotz GP-0029). X-geschützte Texte (`gp7.preview*`, `gp26.dataCard.body`) nicht geändert, nur Befund. CI grün, 1266 Tests. |

Angelegt von Zugang 1 am 6.12.2026 07:34 UTC. Eigener Zweig `claude/zugang2-da-0025`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.

Zusammengeführt nach rszyxa durch den GainPlate-Strang, 6.12. 08:43 UTC.
