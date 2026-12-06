# DA-Z2-0007 Zutatenklar: Lexikon-Skript gleichziehen und DE-Herstellerfragen der Fettsäure-Gruppe

| Feld | Inhalt |
| --- | --- |
| Ziel | Befunde aus DA-0016: (1) `tools/make_lexicon.py` erzeugt 96 statt 97 Einträge und weicht von der eingecheckten `Lexicon.json` ab – beim nächsten Lauf ginge ein Eintrag verloren; (2) die DE-Herstellerfragen `ask_de` der Fettsäure-Gruppe (E470a … E570) sind grammatisch falsch („Stammt Salze von …“). |
| Abnahmekriterien | Skript erzeugt genau die eingecheckte `Lexicon.json` (Vergleich im PR belegt); `ask_de` der betroffenen Einträge grammatisch richtig („Stammt der Zutat-Name „…“ (E…) …“ o. ä.), Sinn unverändert, in Skript und JSON gleich; `scripts/check_strings.py` grün; nur `Apps/Zutatenklar/`. |
| Eingaben | Sammelzweig `claude/zugang2-zutatenklar-nah` (nach PR 79). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | DA-0016 (PR 79 zusammengeführt) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 05:05 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/83 in `claude/zugang2-zutatenklar-nah` (nicht kompiliert, Zutatenklar pausiert). Der 97. Eintrag war E492 (Sorbitantristearat, in ZK-0001 nur von Hand in die JSON); außerdem fehlten im Skript die Suchwörter „… von mono- und diglycerid“ (E472a/b/c, aus DA-Z2-0001) und „weingeistessig“ (Weinessig). Jetzt erzeugt `tools/make_lexicon.py` die eingecheckte `Lexicon.json` byte-identisch (`cmp`, 97 Einträge). 15 `ask_de` der Fettsäure-Gruppe (E470a/b, E471, E472a/b/c/e, E473, E475, E477, E481, E482, E491, E492, E570) grammatisch neu („Stammt die Zutat „…“ (E…) in Ihrem Produkt aus …?“), Sinn gleich; sonst keine Feldänderung (per Skript geprüft). Swift-Tests prüfen nur IDs/Suchwörter (gelesen). |

Angelegt von Zugang 2 am 6.12.2026 04:52 UTC (Befund aus DA-0016). Eigener Zweig `claude/zugang2-da-z2-0007`, PR in den Sammelzweig `claude/zugang2-zutatenklar-nah`.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
