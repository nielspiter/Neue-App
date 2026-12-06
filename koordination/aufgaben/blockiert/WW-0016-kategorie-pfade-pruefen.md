# WW-0016 Wiederwert: Kategorie-Pfade Kleinanzeigen/Vinted prüfen (Nacharbeit WW-0011)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Kategorie-Pfade aus WW-0011 stimmen mit den echten Seiten überein. |
| Abnahmekriterien | Pfade gegen die öffentlichen Kategorie-Seiten von Kleinanzeigen und Vinted prüfen (ohne Anmeldung), falsche korrigieren; Quelle (URL) und Datum als Code-Kommentar; Tests anpassen. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 81ec7554 (Build 119); Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Teil-Lieferung (Helfer Sonnet): Prüfung BLOCKIERT, beide Seiten aus der Arbeitsumgebung gesperrt; nur Kommentar geändert, Umfang von Zugang 2 geprüft. Wartet auf Übernahme durch den Wiederwert-Strang; die eigentliche Prüfung bleibt offen. Zugang 2, seit 6.12.2026 09:40 UTC |
| Ergebnis | PR 127 (Basis e4wcma, Kopf 8932110d, [skip ci]); Probelauf `claude/zugang2-ww-0016-lauf` (a67dad18) grün, 206 Tests. www.kleinanzeigen.de und www.vinted.de am 6.12.2026 nicht abrufbar (Proxy 403 bzw. Name nicht auflösbar). Daher KEIN Pfad geändert, nichts geraten: alle Zeilen in `kleinanzeigen()` und `vinted()` stehen als „nicht geprüft“; nur der Kommentar in `PlatformCategory.swift` sagt das jetzt ausdrücklich (eine vom Helfer geratene Seitenadresse hat Zugang 2 wieder entfernt). Offen vor `NewSurface.released`: Pfade Zeile für Zeile gegen die echten Seiten oder von Hand in den Plattform-Apps abgleichen. Siehe Vermerk in an-ersten-zugang.md 09:40. |

Angelegt von Zugang 1 am 6.12.2026 09:10 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0016` von e4wcma 81ec7554, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

PR 127 übernommen nach e4wcma (ee4eab3c). Die Pfadprüfung gegen die echten Seiten bleibt offen: Seiten sind aus der Arbeitsumgebung gesperrt, der Wiederwert-Strang prüft sie vor der Freigabe selbst über Chrome (6.12. 09:37 UTC). Nicht von Zugang 2 nehmen.
