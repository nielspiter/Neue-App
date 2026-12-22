# Hausrunde (Lapio) – Ergebnis
Zweig `claude/laufen-leitbild`, Commit 30ac136268344870f16f2e144ab7145e3750ca59 · Mac-Läufe CI 50926613820 und 50939148732 **grün** (35 Tests) · Bilder 50926858062, 50939305734

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 Auto-Pause | umgesetzt | Recorder.swift `onTick`, `autoPause`; Tests testAmpelstopp…, testStillstand… | Feldtest |
| P2 Apple Health | umgesetzt | testflight.yml, Config/archiv_berechtigungen.txt, Hinweistext | Wirkung erst nach einem TestFlight-Lauf und Gerätetest sichtbar |
| P3 Datenverlust | umgesetzt | Track/RunDraft.swift, RootView-Abfrage; Test testAbgebrocheneEinheitIstNochDa | – |
| P4 Standort-Freigabe | umgesetzt | `Recorder.access`, LocationHint; Test testOhneFreigabeLaeuftKeineUhr | – |
| P5 Zeitzone | umgesetzt | RouteMath.swift; Test testWocheInNewYork | – |
| P6 Datenschutzsatz | umgesetzt | me.privacy.body, 8 Sprachen | – |
| P7 späte Uhr-Läufe | umgesetzt | HealthLink `importStart`, `ignore` (Gelöschtes kommt nicht wieder); Test | – |
| P8 Feldtest | offen | – | Inhaber |
| D1 Rennen auf der Runde | umgesetzt | Graphics.swift `RouteRace`; Bild 5-aufzeichnen | – |
| D2 Zahl und Wort | umgesetzt | Bild 5-aufzeichnen | „hinter deiner Bestzeit“ statt „hinter dir“ (eindeutiger) |
| D3 eine Hauptkarte | umgesetzt | TodayView `mainCard`; Bild 4-heute | – |
| D4 Säulen | umgesetzt | WeekBandView; Bilder 4, 8 | Text „bis Sonntag“, weil die Woche Mo–So läuft |
| D5 Beispielwerte | umgesetzt | Demo.swift; Test testBeispielStreckeHatIhreLaenge; Bilder 7, 8 (11,2 km) | – |

Zusätzlich behoben: gebündelte GPS-Punkte behalten ihre Zeit; vorgewählte Runde fällt weg, wenn man woanders läuft. Offen aus der Tabelle: einfache Trainingspläne (SOLL 2).
