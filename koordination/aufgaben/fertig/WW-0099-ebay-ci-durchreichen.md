# WW-0099 Wiederwert: eBay-Einstellungen im TestFlight-Bau durchreichen (Teil (3) der Sperre WW-0081)

| Feld | Inhalt |
| --- | --- |
| Ziel | `EBAY_CLIENT_ID` und `EBAY_RUNAME` (keine Geheimnisse; Cert-ID bleibt nur im Vermittler) in `.github/workflows/testflight.yml` genau wie `PROXY_BASE_URL` als Bau-Einstellungen in die App reichen; fehlen sie, baut die App wie bisher (eBay-Karte unsichtbar). |
| Abnahmekriterien | Ohne gesetzte Variablen ändert sich nichts am Bau (Wegwerf-Lauf grün); mit Platzhalter-Werten landet der Wert in der Info.plist der Testfassung; keine anderen Apps betroffen. |
| Eingaben | `claude/project-thread-e4wcma`; `.github/workflows/testflight.yml` (Muster `PROXY_BASE_URL`, Zeile ~59); WW-0081. |
| Klasse und Modell | S (Sonnet oder Opus) |
| Abhängigkeiten | WW-0081 (Namen der Bau-Einstellungen) |
| Bearbeiter und Prüfer | Koordinator Zugang 1 (Dauerlauf darf Proxy/CI laut Auftrag nicht ändern); Prüfer CI |
| Ergebnis | PR 323 (https://github.com/nielspiter/Neue-App/pull/323), Zweig claude/konto1-ww-0098, beide Pakete zusammen. proxy npm test 100/100 grün, tsc sauber. Proxy NICHT veröffentlicht. Eingemischt 08.12. 00:12 UTC (Proxy-Prüfung grün). |

Angelegt von Koordinator Zugang 1 am 08.12.2026 00:20 UTC.
