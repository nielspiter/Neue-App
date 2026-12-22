# Heimtunnel (Homevia) – Ergebnis
Zweig `claude/vpn-leitbild`, Commit ab1dd560bf4b99e46428368b8ede091dfdc596d0 · Mac-Lauf CI 50927553811 **grün** (Commit davor), LAUF_H · Bilder 50927704349

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 echter Router | offen | – | Inhaber: iPhone + FRITZ!Box |
| P2 Tagebuch-Zeiten | umgesetzt | VerbindungsProtokoll.swift (Erweiterung schreibt Beginn/Ende in den gemeinsamen Schlüsselbund, keine App-Gruppe nötig), VerbindungsUhr.swift; Tests VerbindungsZeitenTests | am Gerät prüfen: Eintrag bei beendeter App |
| P3 falsches WLAN | umgesetzt | NetzWaechter.swift, RootView `neuPruefen` | Netzwechsel am Gerät prüfen (kein Test) |
| P4 nur Heimnetz | umgesetzt | HomeTunnel.nurHeimnetz, start.sentence.homeonly; Test testNurHeimnetzWirdGemerkt | – |
| P5 Auto-Schutz-Ziel | umgesetzt | TunnelBedienung.zielWaehlen; Test | bei laufender Verbindung oder Pause Hinweis statt Umschalten |
| P6 andere VPN-App | umgesetzt | TunnelController.verbinden | nur am Gerät prüfbar |
| P7 Bearbeiten | umgesetzt | EinrichtenAnsicht(bearbeiten:), AppDaten.aendern; Test testBearbeitenBehaeltDieKennung | – |
| D1 Röhre | umgesetzt | StreckeAnsicht.swift; Bilder 1-start, 1b-verbunden | – |
| D2 Start gekürzt | umgesetzt | Bild 1-start | – |
| D3 Zuhause | teilweise | Bild 3-zuhause | Löschen im Bearbeiten-Blatt und per langem Druck, nicht per Wischen |
| D4 Schrift ab 13 pt | umgesetzt | HTStyle.swift; Bilder 2, 5, 6 | – |
| D5 Datentext | umgesetzt | VPNDatenHinweis.swift; Bild 4-aufklaerung | – |

Offen aus der Tabelle: Datenmenge im Tagebuch, Widget.
