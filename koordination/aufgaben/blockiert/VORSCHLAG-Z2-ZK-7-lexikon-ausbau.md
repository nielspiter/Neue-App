# ZK-7 Zutatenklar: Lexikon ausbauen (später)

| Feld | Inhalt |
| --- | --- |
| Ziel | Das Lexikon deckt deutlich mehr E-Nummern und häufige Zutaten ab als die heutigen 96 Einträge, fachkundig gegengelesen. |
| Abnahmekriterien | Neue Einträge über `tools/make_lexicon.py` in `Resources/Lexicon.json`, jede mit Quelle und Stand; Liste der häufigsten „laut KI vermutet“-Zutaten aus den Testfotos als Grundlage; bestehende Tests grün (`testExpiredTableGivesNoAllClear`, `testSameTextSameResult`); neue Tests für mindestens 10 neue Einträge; Gegenlese-Vermerk je Profil (halal, koscher) im SOLL Abschnitt 8. |
| Eingaben | `Apps/Zutatenklar/tools/make_lexicon.py`, `Resources/Lexicon.json`, `Sources/Lexicon.swift`; `qa/testfotos/zutatenklar-zutaten.json` (PR 17); Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | ZK-0001 fertig; Niels’ Ja zum fachkundigen Gegenlesen (Frage 5 im Plan). |
| Bearbeiter und Prüfer | |
| Ergebnis | |

Vorgeschlagen von Zugang 2 am 6.12.2026. Später. Leitbild-Nr. 14 („über 500“ nur bei TagHalal belegt); Umfang auch bei CodeCheck als Leitbild sinnvoll.

Zugang 1, 6.12. 01:20 UTC: laut Bauplan „später“, darum vorerst blockiert.
