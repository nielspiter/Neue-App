# WW-0100 Wiederwert: Bei eBay veröffentlichen (Fotos, Anlegen, Angebot, Veröffentlichen) – ungeprüft bis Sandbox

| Feld | Inhalt |
| --- | --- |
| Ziel | Mit verbundenem eBay-Konto (WW-0081) ein Tipp „Bei eBay veröffentlichen“: Zeichen bei Bedarf erneuern, Fotos des Teils hochladen (eBay Media API), dann Anlegen → Angebot → Veröffentlichen (`EbaySell`, WW-0093); Ergebnis als Anzeige (`BoerseListing`, WW-0085) mit eBay-Nummer und Link, Häkchen „eingestellt“. Alles gegen Attrappen getestet, gekennzeichnet „ungeprüft bis Sandbox“, ohne Schlüssel unsichtbar. |
| Abnahmekriterien | Tests mit Attrappen (fester Zeitpunkt); nur `Apps/Wiederwert`; Netzweg nur zu eBay mit Nutzer-Zeichen, im Datenblatt genannt, in `DataSheetTests` zugelassen; Veröffentlichen nur auf Tipp; Texte DE + EN; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | Zweige `claude/konto1-ww-0081` und `claude/konto1-ww-0085`; Vereinbarung Koordinator 8.12. 01:20 UTC. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | WW-0081, WW-0085 (PR erst nach deren Zusammenführen); Echtbetrieb erst mit eBay-Schlüsseln |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~01:25 UTC); Wiederwert-Strang |
| Ergebnis | PR 349 (https://github.com/nielspiter/Neue-App/pull/349), Zweig claude/konto1-ww-0100, Opus. Lauf 47976418555 grün, 624 Tests (`EbayPublisherTests` mit Attrappen). Echtbetrieb ungeprüft bis eBay-Schlüssel/Sandbox; ohne Schlüssel unsichtbar. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~01:25 UTC (vereinbart mit dem Koordinator).
