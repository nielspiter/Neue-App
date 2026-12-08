# WW-0098 Wiederwert: Vermittler-Route „eBay-Code gegen Zeichen tauschen und erneuern“ (Teil (1) der Sperre WW-0081)

| Feld | Inhalt |
| --- | --- |
| Ziel | Im Proxy (`proxy/src`) eine eigene, abgeschottete Route für den eBay-Anmeldetausch: App schickt den Anmelde-Code (bzw. das Erneuerungs-Zeichen), der Vermittler tauscht ihn bei eBay mit App-ID + Cert-ID (Geheimnis `EBAY_CERT_ID`, Variable `EBAY_CLIENT_ID`, `EBAY_RUNAME`) und gibt das Zeichen unverändert zurück. Speichert nichts, protokolliert keine Zeichen. Ohne gesetztes Geheimnis antwortet die Route ehrlich „nicht eingerichtet“ (503) – nichts bricht. Freigabe Koordinator Zugang 1 (8.12.2026): diese eine Route darf außerhalb des eigenen Rezepts liegen; sonst Kern unverändert. |
| Abnahmekriterien | Proxy-Tests mit Attrappe der eBay-Antwort (Erfolg, falscher Code, fehlendes Geheimnis, Erneuern); keine Speicherung; nur erlaubte Herkunft/App-Kennung wie bei den übrigen Routen; `proxy`-CI grün. Kein Veröffentlichen des Proxys (proxy.yml) ohne Niels' Ja. |
| Eingaben | `claude/project-thread-e4wcma`; `docs/abstimmung/an-ersten-zugang.md` Eintrag 08.12. 00:15 (WW-0081); `koordination/aufgaben/in-arbeit/WW-0081-ebay-schnittstelle.md`; `docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md` C.2/D.2. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine für den Bau; Echtbetrieb braucht eBay-Schlüssel von Niels (Fragebogen-Karte e-ebay, Block 9.–13.12.) |
| Bearbeiter und Prüfer | Koordinator Zugang 1 (Dauerlauf darf Proxy/CI laut Auftrag nicht ändern); Prüfer CI |
| Ergebnis | PR 323 (https://github.com/nielspiter/Neue-App/pull/323), Zweig claude/konto1-ww-0098, beide Pakete zusammen. proxy npm test 100/100 grün, tsc sauber. Proxy NICHT veröffentlicht. Eingemischt 08.12. 00:12 UTC (Proxy-Prüfung grün). |

Angelegt von Koordinator Zugang 1 am 08.12.2026 00:20 UTC.
