# WW-0071 Wiederwert: Einstell-Assistent Etappe 1b – Kopier-Knöpfe, Börse öffnen, Häkchen eingestellt (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Je gewählter Börse eine Seite mit Kopier-Knöpfen in der Reihenfolge des Börsen-Formulars, Felder in den Wörtern der Börse (Zustand, Kategorie-Pfad, Paketgröße, VB/Festpreis). Ein Tipper kopiert und öffnet zugleich: „Titel kopieren und <Börse> öffnen“ (Börsen-App, sonst Safari, fehlende App: Hinweis auf App Store). Nach Rückkehr steht das nächste Feld als großer Knopf bereit. Bei Kleinanzeigen nur Beschreibung (mit Zustand und Maßen) kopieren, weil die Börsen-KI den Titel setzt. Häkchen „eingestellt“ je Börse am Artikel. Zwischenablage nur auf diesem Gerät mit Ablaufzeit. Grundlage: `docs/branche/zugang2/Wiederwert-goldener-weg.html` und `docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md` (Teil C.1, D.2) auf cznay1. Anlass: Niels 7.12. 11:35 UTC „Wiederwert jetzt so schnell wie möglich fertig, vor GainPlate“. |
| Abnahmekriterien | Für Vinted, Kleinanzeigen, willhaben, eBay mindestens: Reihenfolge und Wörter als Daten mit Test; Häkchen „eingestellt“ bleibt nach Neustart; Zwischenablage `localOnly` und mit Ablauf; X-Prüfung (Datenschutz: nur Zwischenablage, nichts übertragen); Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Tests mit festem Zeitpunkt und fester Zeitzone (nie `Date()`); Kern unverändert; kein Server, keine Anmeldung bei Börsen, keine Passwörter; Nutzerdaten nur lokal. Wegwerf-Lauf `claude/zugang2-ww-0071-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 700c4694 (oder aktueller Kopf); Paket-Wunsch Zugang 2 in STATUS.md, 7.12. 11:35 UTC. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | nach WW-0070 (nutzt dessen Datenmodell Börse); bis dahin WARTEN – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Zugang 2 · Teil 4 (Helfer Opus), genommen 12:20 UTC; gestapelt auf PR 297 (Basis claude/zugang2-ww-0070, nach Merge von 297 auf e4wcma umstellen) |
| Ergebnis |  |

Angelegt von Zugang 1 am 07.12.2026 11:49 UTC. Eigener Zweig `claude/zugang2-ww-0071`, PR nach `claude/project-thread-e4wcma`.
