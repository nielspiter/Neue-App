# DA-0024 Zutatenklar: Kandidatenliste für den Lexikon-Ausbau (ZK-7 vorbereiten)

| Feld | Inhalt |
| --- | --- |
| Ziel | Eine geprüfte Liste von mindestens 60 Zutaten/Zusatzstoffen, die im Lexikon fehlen (heute 97 Einträge), damit ZK-7 nach Niels' Ja sofort gebaut werden kann. |
| Abnahmekriterien | Datei `Apps/Zutatenklar/docs/lexikon-kandidaten.md`: je Eintrag Name DE/EN, E-Nummer falls vorhanden, Kategorie, Quelle (öffentliche Behörde oder EU-Verordnung, mit Link und Stand), Häufigkeit in Zutatenlisten (Schätzung, als solche markiert); keine Gesundheitsurteile, nur sachliche Beschreibung wie im bestehenden Lexikon; Lexicon.json NICHT ändern. Nur Doku, Commit mit `[skip ci]`. |
| Eingaben | `Apps/Zutatenklar/Resources/Lexicon.json`, `tools/make_lexicon.py`, Bauplan ZK-7 (`docs/branche/zugang2/Zutatenklar-bauplan.md`). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 07:32 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/97 in `claude/zugang2-zutatenklar-nah`, nur neue Datei `Apps/Zutatenklar/docs/lexikon-kandidaten.md`, `Lexicon.json` unberührt. 142 Kandidaten (123 mit E-Nummer, 19 ohne, z. B. Enzyme, Fischsauce, Hefeextrakt), je Name DE/EN, E-Nummer, Kategorie, sachliche Beschreibung, Häufigkeit (Schätzung), Quelle, Gegenlesen ja/nein, Suchbegriffe. Dubletten per Skript gegen alle 97 Einträge (E-Nummern, Namen, `keys`; ein Treffer „tocopherol“ entfernt) plus Handprüfung der Sammel-Einträge. **Einschränkung:** eur-lex und food.ec.europa.eu waren gesperrt (403) – Quellen (meist VO 1333/2008 Anhang II) nicht online geprüft, vor ZK-7 jede Zeile gegen die Unionsliste prüfen (besonders E171, E181, E474, E425, E1521); 7 Zeilen ohne amtliche Quelle (Q6). 23 Einträge pflanzlich/tierisch möglich: bewusst keine halal/koscher/vegan-Einstufung. Auswahl für ZK-7 offen (ohne rein technische Stoffe ca. 30). |

Angelegt von Zugang 1 am 6.12.2026 06:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0024`, PR in den Sammelzweig `claude/zugang2-zutatenklar-nah`. Zusammenführen macht Zugang 1.

6.12. 07:52 UTC Zugang 1: PR 97 ist reine Doku in den eigenen Sammelzweig, Zugang 2 führt ihn selbst zusammen (STATUS.md).

6.12.2026 07:55 UTC Zugang 2: PR 97 (reine Doku) selbst in `claude/zugang2-zutatenklar-nah` zusammengeführt (16c60c7a), nach STATUS-Regel 07:51.
