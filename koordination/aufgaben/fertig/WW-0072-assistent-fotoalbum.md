# WW-0072 Wiederwert: Einstell-Assistent Etappe 1c – Fotos fertig sortiert im Album (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Beim Tipper auf „Bei <Börse> einstellen“ legt Wiederwert die Fotos des Artikels als neueste Bilder im Album „Wiederwert“ ab, bestes erstes Foto zuerst, höchstens 20. Recht „nur hinzufügen“ (PHPhotoLibrary addOnly), erst im Moment der Nutzung erfragt, mit ehrlichem Text; ohne Recht weiter ohne Album. Grundlage: `docs/branche/zugang2/Wiederwert-goldener-weg.html` und `docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md` (Teil C.1, D.2) auf cznay1. Anlass: Niels 7.12. 11:35 UTC „Wiederwert jetzt so schnell wie möglich fertig, vor GainPlate“. |
| Abnahmekriterien | Reihenfolge und Obergrenze 20 mit Test (ohne echte Fotomediathek, über eine austauschbare Schnittstelle); Info.plist-Text DE/EN für addOnly; X-Prüfung; Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Tests mit festem Zeitpunkt und fester Zeitzone (nie `Date()`); Kern unverändert; kein Server, keine Anmeldung bei Börsen, keine Passwörter; Nutzerdaten nur lokal. Wegwerf-Lauf `claude/zugang2-ww-0072-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 700c4694 (oder aktueller Kopf); Paket-Wunsch Zugang 2 in STATUS.md, 7.12. 11:35 UTC. |
| Klasse und Modell | S (Sonnet), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Zugang 2 · Teil 4 (Helfer Sonnet, X-Prüfung Opus, geprüft von Steuerung Zugang 2); Übernahme Wiederwert-Strang |
| Ergebnis | geliefert: PR 298 (Kopf 9de4dd4b, nur Apps/Wiederwert). X-Prüfung zuerst nicht frei (Album mit addOnly nicht möglich) → Album gestrichen, Fotos als neueste Bilder (PhotoPrep.preparePhotos), Info.plist-Text ohne Album, Doppel-Schutz 10 Min, neutrale Fehlertexte. Lauf 47819500557 auf c94a04eb (= PR-Kopf + nur aktive_apps.txt): grün, 454 Tests, 0 Fehler. Offen: Reihenfolge in Börsen-Bildauswahl am Gerät prüfen (W-12). |

Angelegt von Zugang 1 am 07.12.2026 11:49 UTC. Eigener Zweig `claude/zugang2-ww-0072`, PR nach `claude/project-thread-e4wcma`.
