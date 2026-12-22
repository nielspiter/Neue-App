# Heimtunnel (Homevia) – Ergebnis
Zweig `claude/vpn-leitbild`, Commit f244577aa83e82455c4c6003fbbe61ca1973f32c · Mac-Läufe CI 50927553811, 50947328226 und 50956022027 (Endstand) **grün** · Bilder 50927704349, 50947507462, 50963802435

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 echter Router | offen | – | Inhaber: iPhone + FRITZ!Box |
| P2 Tagebuch-Zeiten | umgesetzt | VerbindungsProtokoll.swift (Erweiterung schreibt Beginn/Ende in den gemeinsamen Schlüsselbund, keine App-Gruppe nötig), VerbindungsUhr.swift; Tests VerbindungsZeitenTests | am Gerät prüfen: Eintrag bei beendeter App |
| P3 falsches WLAN | umgesetzt | NetzWaechter.swift, RootView `neuPruefen` | Netzwechsel am Gerät prüfen (kein Test) |
| P4 nur Heimnetz | umgesetzt | HomeTunnel.nurHeimnetz, start.sentence.homeonly; Test testNurHeimnetzWirdGemerkt | – |
| P5 Auto-Schutz-Ziel | umgesetzt | TunnelBedienung.zielWaehlen; Test | bei laufender Verbindung oder Pause Hinweis statt Umschalten |
| P6 andere VPN-App | umgesetzt | TunnelController.verbinden | nur am Gerät prüfbar |
| P7 Bearbeiten | umgesetzt | EinrichtenAnsicht(bearbeiten:), AppDaten.aendern; Test testBearbeitenBehaeltDieKennung | – |
| D1 Röhre | umgesetzt | StreckeAnsicht.swift; Bilder 1-start, 1b-verbunden, 7-bezahlseite | – |
| D2 Start gekürzt | umgesetzt | Bild 1-start | – |
| D3 Zuhause | teilweise | Bild 3-zuhause | Löschen im Bearbeiten-Blatt und per langem Druck, nicht per Wischen |
| D4 Schrift ab 13 pt | umgesetzt | HTStyle.swift; Bilder 2, 5, 6 | – |
| D5 Datentext | umgesetzt | VPNDatenHinweis.swift; Bild 4-aufklaerung | – |

Offen aus der Tabelle: Datenmenge im Tagebuch, Widget.
