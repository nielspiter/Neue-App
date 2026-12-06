# DA-Z2-0007 Zutatenklar: Lexikon-Skript gleichziehen und DE-Herstellerfragen der Fettsäure-Gruppe

| Feld | Inhalt |
| --- | --- |
| Ziel | Befunde aus DA-0016: (1) `tools/make_lexicon.py` erzeugt 96 statt 97 Einträge und weicht von der eingecheckten `Lexicon.json` ab – beim nächsten Lauf ginge ein Eintrag verloren; (2) die DE-Herstellerfragen `ask_de` der Fettsäure-Gruppe (E470a … E570) sind grammatisch falsch („Stammt Salze von …“). |
| Abnahmekriterien | Skript erzeugt genau die eingecheckte `Lexicon.json` (Vergleich im PR belegt); `ask_de` der betroffenen Einträge grammatisch richtig („Stammt der Zutat-Name „…“ (E…) …“ o. ä.), Sinn unverändert, in Skript und JSON gleich; `scripts/check_strings.py` grün; nur `Apps/Zutatenklar/`. |
| Eingaben | Sammelzweig `claude/zugang2-zutatenklar-nah` (nach PR 79). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | DA-0016 (PR 79 zusammengeführt) |
| Bearbeiter und Prüfer | Zugang 2, seit 6.12.2026 05:03 UTC |
| Ergebnis | |

Angelegt von Zugang 2 am 6.12.2026 04:52 UTC (Befund aus DA-0016). Eigener Zweig `claude/zugang2-da-z2-0007`, PR in den Sammelzweig `claude/zugang2-zutatenklar-nah`.
