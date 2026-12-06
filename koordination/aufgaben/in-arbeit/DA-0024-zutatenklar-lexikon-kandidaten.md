# DA-0024 Zutatenklar: Kandidatenliste für den Lexikon-Ausbau (ZK-7 vorbereiten)

| Feld | Inhalt |
| --- | --- |
| Ziel | Eine geprüfte Liste von mindestens 60 Zutaten/Zusatzstoffen, die im Lexikon fehlen (heute 97 Einträge), damit ZK-7 nach Niels' Ja sofort gebaut werden kann. |
| Abnahmekriterien | Datei `Apps/Zutatenklar/docs/lexikon-kandidaten.md`: je Eintrag Name DE/EN, E-Nummer falls vorhanden, Kategorie, Quelle (öffentliche Behörde oder EU-Verordnung, mit Link und Stand), Häufigkeit in Zutatenlisten (Schätzung, als solche markiert); keine Gesundheitsurteile, nur sachliche Beschreibung wie im bestehenden Lexikon; Lexicon.json NICHT ändern. Nur Doku, Commit mit `[skip ci]`. |
| Eingaben | `Apps/Zutatenklar/Resources/Lexicon.json`, `tools/make_lexicon.py`, Bauplan ZK-7 (`docs/branche/zugang2/Zutatenklar-bauplan.md`). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 07:27 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 06:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0024`, PR in den Sammelzweig `claude/zugang2-zutatenklar-nah`. Zusammenführen macht Zugang 1.
