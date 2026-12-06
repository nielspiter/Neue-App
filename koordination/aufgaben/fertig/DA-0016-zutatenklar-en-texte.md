# DA-0016 Zutatenklar: englische Texte prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle EN-Texte von Zutatenklar sind natürliches, kurzes App-Englisch; Gesundheitsaussagen nicht stärker als im Deutschen. |
| Abnahmekriterien | Prüfbericht `Apps/Zutatenklar/docs/en-pruefung-2026-12-06.md`; eindeutige Fehler direkt beheben, Stil nur im Bericht; `scripts/check_strings.py` grün; nur EN-Texte. Kern nicht ändern. |
| Eingaben | Sammelzweig `claude/zugang2-zutatenklar-nah`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:52 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/79 (in Sammelzweig `claude/zugang2-zutatenklar-nah`; Übersetzungen-Prüfung grün, App nicht kompiliert). Geprüft: 321 EN-Schlüssel Localizable, 2 InfoPlist, EN-Felder der 97 Lexikon-Einträge. Behoben: `q.strict.sub` „at anytime“ → „at any time“; 15 Hersteller-Fragen `ask_en` (E470a/b, E471, E472a/b/c/e, E473, E475, E477, E481, E482, E491, E492, E570) grammatisch neu („Is the ingredient “…” (E…) in your product made from …“), gleiche Korrektur in `tools/make_strings.py`/`make_lexicon.py`. Bericht `Apps/Zutatenklar/docs/en-pruefung-2026-12-06.md` (Stil nur dort: Lexikon britisch, App amerikanisch). Keine EN-Gesundheitsaussage stärker als DE. **Befunde:** `tools/make_lexicon.py` erzeugt 96 statt 97 Einträge (weicht von eingecheckter Lexicon.json ab – beim nächsten Lauf ginge ein Eintrag verloren); DE `ask_de` der Fettsäure-Gruppe hat denselben Grammatikfehler („Stammt Salze von …“). Beides als eigenes Paket DA-Z2-0007 vorgeschlagen. |

Angelegt von Zugang 1 am 6.12.2026 04:45 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0016`, PR in den Sammelzweig `claude/zugang2-zutatenklar-nah`. Zusammenführen macht Zugang 1.

Zusammengeführt von Zugang 1 in den Sammelzweig (PR 79), 6.12. 05:06 UTC.
