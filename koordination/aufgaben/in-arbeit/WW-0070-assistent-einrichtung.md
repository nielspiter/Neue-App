# WW-0070 Wiederwert: Einstell-Assistent Etappe 1a – Börsen wählen und einmalige Einrichtung (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Beim ersten „Weitergeben“ (nicht beim App-Start): Börsen wählen (Häkchen, nach Land vorausgewählt: DE Kleinanzeigen, Vinted, eBay; AT willhaben, Vinted, eBay; CH Ricardo, tutti, Vinted), einmal PLZ, Versand ja/nein, VB ja/nein fragen (nur lokal, später änderbar im Profil). Gemeinsames Datenmodell „Börse“ (Name, Land, Feld-Reihenfolge, Wörter der Börse für Zustand/Versand/VB, App-Link und Web-Link) als Grundlage für Etappe 1b. eBay hier nur als Börse wie die anderen (Weg 1), keine eBay-Verbindung. Grundlage: `docs/branche/zugang2/Wiederwert-goldener-weg.html` und `docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md` (Teil C.1, D.2) auf cznay1. Anlass: Niels 7.12. 11:35 UTC „Wiederwert jetzt so schnell wie möglich fertig, vor GainPlate“. |
| Abnahmekriterien | Einrichtung in höchstens ca. 5 Tippern; Auswahl und Angaben bleiben nach Neustart erhalten; Tests für Vorauswahl je Land und Speichern; Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Tests mit festem Zeitpunkt und fester Zeitzone (nie `Date()`); Kern unverändert; kein Server, keine Anmeldung bei Börsen, keine Passwörter; Nutzerdaten nur lokal. Wegwerf-Lauf `claude/zugang2-ww-0070-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 700c4694 (oder aktueller Kopf); Paket-Wunsch Zugang 2 in STATUS.md, 7.12. 11:35 UTC. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Zugang 2 · Teil 4 (Helfer Opus, geprüft von Steuerung Zugang 2); Übernahme Wiederwert-Strang |
| Ergebnis | geliefert: PR 297 (Kopf f4b1e384, nur Apps/Wiederwert, 10 Dateien). Lauf 47816694744 auf 760503b4 (= PR-Kopf + nur aktive_apps.txt): App bauen (Wiederwert) grün, 458 Tests, 0 Fehler, 1 übersprungen. Datenmodell Börse in Sources/Boerse.swift; unbelegte Börsen-Wörter markiert, vor Start am Gerät prüfen (W-12). |

Angelegt von Zugang 1 am 07.12.2026 11:49 UTC. Eigener Zweig `claude/zugang2-ww-0070`, PR nach `claude/project-thread-e4wcma`.
