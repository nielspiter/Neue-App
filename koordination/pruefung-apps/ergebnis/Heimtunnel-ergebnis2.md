# Heimtunnel (Homevia) – Ergebnis Lauf 2
Zweig `claude/vpn-leitbild`, Commit cc4de90fa578bc5c4a3506b8716f8bd28fb0b910 · Bau und Tests: Lauf 51191783500 **grün** (82 Tests) · Bilder: voller Satz 51086966141, danach die geänderte Bezahlseite 51191796383, beide auf `claude/pruef-heimtunnel` (Vorrunde 50993424933) · Kern unverändert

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
Beim Ansehen gefunden und behoben: Die Bezahlseite blieb bei der größten Schrift leer (App lief, Bildschirm weiß, Bild 10c im vollen Satz). Vermutliche Ursache: schrumpfender Preis in `ViewThatFits`, das ist entfernt. Danach steht die Seite (neues Bild 10c), dazu `GroessteSchriftTests`. In einer früheren Runde war dasselbe Bild da, der Fehler trat also nicht jedes Mal auf; einmal am Gerät mit größter Schrift öffnen.
Offen beim Inhaber: P1 echter Router, P6 nach anderer VPN-App.
