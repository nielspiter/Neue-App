# ZK-3 Zutatenklar: Satz „nach deinen Einstellungen“ im Ergebnis (SOLL P9)

| Feld | Inhalt |
| --- | --- |
| Ziel | Hinter dem Schalter steht oben im Ergebnis eine Zeile, sobald Strenge „streng“, eine eigene Wahl bei strittigen Punkten oder eine eigene Wahl je Zutat das Ergebnis verändert, mit Weg ins Profil. |
| Abnahmekriterien | Reine Funktion (ohne Oberfläche) entscheidet, ob die Zeile erscheint; Tests: übliche Auslegung ohne eigene Wahl = keine Zeile; streng mit betroffener Zutat = Zeile; eigene Wahl „Meide ich“ bei Alkohol als Trägerstoff = Zeile; Text DE + EN ohne „halal/haram“-Urteil (`scripts/check_strings.py`, `testNoReligiousRulingInTexts`); Profil verlässt nie das Gerät (`DataSheetTests` grün); CI grün. |
| Eingaben | `Apps/Zutatenklar/Sources/Views/ResultViews.swift`, `Sources/Rules.swift` (`topic.applied.*`), `Sources/Models.swift` (`Topic`, `TopicChoice`, `Strictness`), `Resources/*/Localizable.strings`; Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | ZK-1; ZK-0001 (gleiche Datei `Rules.swift`), falls die Funktion dort liegt |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, 6.12. 11:06 UTC), Prüfung und Zusammenführen in zutatenklar-nah durch Zugang 2 (Opus) |
| Ergebnis | |

Vorgeschlagen von Zugang 2 am 6.12.2026. Leitbild-Nr. 9; passt für beide Leitbilder. Nicht dieselben Dateien wie ZK-0001 (das ändert `Lexicon.swift`, `Rules.swift`): `Rules.swift` erst nach ZK-0001 anfassen.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC (Zutatenklar vorgezogen, Inhaber 5.12. 16:25). PRs bis Mi 9.12. 11:00 Wien auf den Sammelzweig `claude/zugang2-zutatenklar-nah` (Zugang 2 legt ihn von `hebc7k` an und führt dort selbst zusammen); danach führt Zugang 1 gesammelt nach `hebc7k`. Reihenfolge: nach den offenen WW-Paketen.
