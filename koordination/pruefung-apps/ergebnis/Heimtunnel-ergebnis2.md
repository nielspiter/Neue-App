# Heimtunnel (Homevia) – Ergebnis Lauf 2
Zweig `claude/vpn-leitbild`, Commit @HEAD@ · Bau und Tests: Lauf @CI@ (Vorrunde 50993270614 grün) · Bilder: Lauf @FOTO@ auf `claude/pruef-heimtunnel` (Vorrunde 50993424933) · Kern unverändert

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| N1 falsches Ziel genannt | umgesetzt | `TunnelBedienung.laufendesZiel`; NachpruefungTests | – |
| N2 „Auto-Schutz an“ ohne iOS-Regel | umgesetzt | `TunnelController.regelnAktiv`, `TunnelBedienung.autoStand` und `loeschen(plus:)`: „an“ nur, wenn iOS die Regel wirklich hat; Test | am Gerät bestätigen |
| N3 zwei kurze Verbindungen | umgesetzt | `Tagebuch.istDieselbe`; Test 20 s und 1 Std. → zwei Einträge | – |
| N4 WLAN-Wechsel während Prüfung | umgesetzt | `AppDaten.messen`/`nochEinmal`; Test: das zweite Netz gewinnt | Doppelmeldung am Gerät prüfen |
| N5 Notbremse bei „nur Heimnetz“ | umgesetzt | `TunnelVerkehr.aus(_, nurHeimnetz:)`: dort immer aus, mit Satz; Test | am Gerät bestätigen |
| D1 Tunnel | umgesetzt | StreckeAnsicht.swift; Bilder 1, 1b, 1c, 8, 8b | – |
| D2 Start | umgesetzt | Bilder 1-start, 9-en-start, 11-pl-start | – |
| D3 Bezahlseite | umgesetzt | Bilder 7, 9c, 10c, 11c | bei größter Schrift steht der Preis im Knopf, die Liste folgt beim Scrollen |
| D4 WLAN-Prüfung | umgesetzt | Bilder 2, 10b, 11b | – |
| D5 Verbunden | umgesetzt | Bild 1b: eine Zeitangabe, klarer Knopf „Trennen“ | – |
| D6 Tagebuch, Aufklärung | umgesetzt | Bilder 5, 4 | – |

Zusätzlich: Schrift wuchs bisher gar nicht mit, jetzt überall; Menüleiste, Kopf und Tagebuch bei größter Schrift ohne Abschneiden; polnischer Titel der Bezahlseite sagte „es passiert dasselbe“, jetzt richtig.
Offen beim Inhaber: P1 echter Router, P6 nach anderer VPN-App.
