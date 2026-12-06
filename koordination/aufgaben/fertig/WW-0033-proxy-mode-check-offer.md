# WW-0033 Wiederwert: Vermittler gibt `mode` (check_offer) an den KI-Dienst weiter

| Feld | Inhalt |
| --- | --- |
| Ziel | „Angebot prüfen“ wird vom KI-Dienst als Angebotsprüfung bewertet, nicht wie ein eigenes Teil. Befund aus PR 184 (WW-0031): der Vermittler gibt `mode` = `check_offer` nicht weiter, obwohl die Anweisung im Rezept `proxy/src/recipes/resale.ts` darauf reagiert. |
| Abnahmekriterien | `mode` im Nutzertext des Rezepts `resale` mitgeben; **nur** `proxy/src/recipes/resale.ts` und seine Proxy-Tests ändern, kein anderer Proxy-Code, keine App-Dateien. Test: mit `mode=check_offer` enthält der Nutzertext den Modus, ohne `mode` bleibt er wie bisher. Proxy-Tests grün (CI „Übersetzungen und Proxy“). **Nicht veröffentlichen/ausrollen** (proxy.yml nicht anstoßen); das macht der Wiederwert-Strang selbst. |
| Eingaben | `claude/project-thread-e4wcma` @ ffef5929; PR 184 (Befund). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) – Vorrang |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 14:59 UTC: PR https://github.com/nielspiter/Neue-App/pull/191 (Kopf d3ca3493). Nur resale.ts (+2) und resale.test.ts (+10); nur der feste Wert check_offer kommt in den Nutzertext, ohne mode unverändert. Proxy-Tests lokal 93/93, CI „Übersetzungen und Proxy“ grün (von Zugang 2 nachgeprüft). Nicht ausgerollt; Rezept-Version nicht hochgezählt (Entscheidung Strang). |

Angelegt von Zugang 1 am 6.12.2026 14:48 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0033` von e4wcma ffef5929, PR nach `claude/project-thread-e4wcma`.
