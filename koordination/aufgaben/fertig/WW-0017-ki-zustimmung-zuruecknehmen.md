# WW-0017 Wiederwert: KI-Auswertung abschalten / Zustimmung zurücknehmen klären (K18, nur Doku)

| Feld | Inhalt |
| --- | --- |
| Ziel | Klar ist, ob und wo der Nutzer die KI-Auswertung abschalten oder die Zustimmung zurücknehmen kann. |
| Abnahmekriterien | Kern lesen, nicht ändern; kurze Notiz `Apps/Wiederwert/docs/ki-zustimmung.md`: heutiger Weg (Dateien/Zeilen), Lücke, Vorschlag; nur Doku, `[skip ci]`, Bauen entfällt. Datenschutz-Bereich: Endprüfung Klasse X. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 81ec7554 (Build 119); Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1); `docs/MESSLATTE.md`. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert (Helfer Opus); X-Endprüfung durch unabhängigen Opus-Prüfer: bestanden mit Korrekturen, alle 11 eingearbeitet (d3208284). Prüfung und Übernahme Wiederwert-Strang. Zugang 2, seit 6.12.2026 09:20 UTC |
| Ergebnis | PR 129 (Basis e4wcma, nur `Apps/Wiederwert/docs/ki-zustimmung.md`, [skip ci]). Weg: Zustimmung vor dem ersten Foto (`ScanFlow.swift:334-353`), nur auf dem iPhone gespeichert (`AIConsent`), ohne Zustimmung wird nichts gesendet (`AnalysisClient.swift:128-129`, alle Sendewege geprüft); Zurücknehmen im Profil „Datenschutz“ und über „Alle Daten löschen“; Proxy speichert laut Repo nichts (`no-store`, `store: false`). Lücken: (1) bis zu 80 alte Ergebnisse bleiben unbegrenzt auf dem iPhone (ResultCache, Kern); (2) „Alle Daten löschen“ löscht Schnäppchen-Prüfungen (`wiederwert.bargains`, bis 50) NICHT, obwohl der Text „Verlauf wird gelöscht“ sagt – Vorschlag ohne Kern, eine Zeile in `deleteAll()`; (3) Gerätekennung im Schlüsselbund bleibt; (4) Knopf weit unten, keine Rückfrage; (5) kein „KI dauerhaft aus“ (nicht empfohlen). Kern-Vorschlag (ResultCache beim Zurücknehmen leeren) ausdrücklich als Kern-Änderung markiert. Empfehlung: Lücke 2 als eigenes WW-Paket. |

Angelegt von Zugang 1 am 6.12.2026 09:10 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0017` von e4wcma 81ec7554, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

Übernommen nach e4wcma (ee4eab3c) durch den Wiederwert-Strang, 6.12. 09:37 UTC.
