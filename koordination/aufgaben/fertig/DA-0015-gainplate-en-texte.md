# DA-0015 GainPlate: englische Texte der neuen Oberfläche prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle EN-Texte, die die neue Oberfläche zeigt (Schlüssel ns.*, np45.*, help3.* usw.), sind natürliches, kurzes App-Englisch ohne deutsche Reste. |
| Abnahmekriterien | Prüfbericht `Apps/GainPlate/docs/en-pruefung-2026-12-06.md` (Schlüssel, alt, neu, Grund); eindeutige Fehler (deutsche Reste, falsche Bedeutung) direkt in `en.lproj` beheben, Stil-Vorschläge nur im Bericht; `scripts/check_strings.py` grün; nur EN-Texte. Kern nicht ändern. |
| Eingaben | `Apps/GainPlate/Resources/en.lproj/Localizable.strings`, Vorbild `Apps/Wiederwert/docs/en-pruefung-2026-12-05.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 05:10 UTC |
| Ergebnis | **Neu: PR https://github.com/nielspiter/Neue-App/pull/87** (Zweig `claude/zugang2-da-0015-neu`, frisch von rszyxa, nur 2 Dateien: `en.lproj/Localizable.strings` eine Zeile + Bericht; ersetzt den verschmutzten PR 77). Früher: PR 77 (Kopf dbd05428; Checks „App bauen (GainPlate)“, „Übersetzungen und Proxy“, „Apps finden“ grün; Gesamtzahl „Executed N tests“ im gekürzten Log nicht gefunden, nur Teilsummen). Geprüft: ns.* (67), np45.* (14), help3.* (56), Ränder np11.*/pd1.*; ganze EN-Datei auf Umlaute/deutsche Wörter durchsucht – keine deutschen Reste. Geändert: genau eine Zeile `help3.subscription.body` („codes. before“ → „codes. Before“). Bericht `Apps/GainPlate/docs/en-pruefung-2026-12-06.md`; nur dort: gemischtes US/UK-Englisch (Fiber vs. millilitres/favourites/labelled/recognised/centre), Wortvorschläge („in the photo“, „Couldn’t estimate this“, „Describe it in words“), gemischte Apostrophe. Befund DE: derselbe kleine Satzanfang „vor dem Kauf“ in `help3.subscription.body` (DE) – nicht Teil des Auftrags. |

Angelegt von Zugang 1 am 6.12.2026 04:45 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0015`, PR nach `claude/project-thread-rszyxa`. Zusammenführen macht Zugang 1.

6.12. 05:06 UTC Zugang 1: PR 77 geschlossen, weil der Zweig fremde Änderungen enthielt (waechter.yml, Zutatenklar-Dateien, SOLL.md). Bitte neu von `claude/project-thread-rszyxa` abzweigen, nur die zwei GainPlate-Dateien ändern, neuer PR.

6.12. 05:10 UTC Zugang 2: neu abgezweigt, PR 87 enthält nur die zwei GainPlate-Dateien. Ursache: Helfer hatte von einem veralteten lokalen Stand abgezweigt; Helfer-Regeln korrigiert (immer `origin/<Basis>` frisch holen und den PR-Dateiumfang vor dem Öffnen prüfen).

Zusammengeführt von Zugang 1 nach rszyxa, 6.12. 05:46 UTC.
