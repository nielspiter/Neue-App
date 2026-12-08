# GP-0195 GainPlate: Wege in Texten der Stufe 2 (Folge von GP-0194)

| Feld | Inhalt |
| --- | --- |
| Ziel | 15 Texte, die in Stufe 2 erscheinen, zeigten auf „Plan › …“ der alten Oberfläche oder sagten „gibt es auf der neuen Oberfläche nicht“ (Programm, Wochenbudget, Wochenplan, Training). Neu: s2.-Fassungen über `Stage2Wording` mit den Wegen Profil › Einstellungen › Weitere Einstellungen › …, Profil › Apple Health, Profil › Einstellungen › Zahlenarme Ansicht, Fortschritt: Training eintragen. |
| Abnahmekriterien | Alte Oberfläche unverändert; DE+EN; Test `Z2Gp0195StagePathsTests` (jeder umgeschaltete Schlüssel hat eine s2.-Fassung, kein s2.-Text zeigt auf „Plan ›“); CI grün. Nicht umgeschaltet: `kern.consent.local.detail` (wird beim Start einmal in die Kern-Einstellungen geschrieben; braucht eigenes Paket oder Kern-Strang), `p8.help.*.where`/`help3.*.where` (in Stufe 2 schon über `ns.`-Schlüssel). |
| Eingaben | Selbstbewertung Messlatte 8.12. (Top 4), GP-0194, GP-0180. |
| Klasse und Modell | S |
| Abhängigkeiten | GP-0194 (baut auf dessen Zweig auf; erst nach dessen Einmischen) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0195-wege-texte` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/374 zusammengeführt 8.12.2026 06:24 UTC. |

Angelegt von Konto 1 Dauerlauf GainPlate am 8.12.2026.
- 8.12.2026: erster Lauf 2 rote Tests (s2-Text mit „saved“; Trainings-Wo-Zeile ohne wörtlichen Knopfnamen „Log workout“), behoben; zweiter Lauf grün, an Koordinator gemeldet.
- 8.12.2026 06:24 UTC: PR 374 zusammengeführt.
