# Homevia (Heimtunnel): neue Oberfläche H2 gebaut (25.12.2026)

## Stand und Läufe
Ausgang `58e1414d6` (Funktions-Runde 8). Drei App-Commits plus Fotos auf `claude/vpn-leitbild`: `98ddd8c5a` (App-Code `cdf93bffe`, 141 Fotos: normales und kleines iPhone).
| Durchgang | Prüfstand | Bau + Tests | Fotos |
|---|---|---|---|
| 1 | `0a932a901` | CI 51740587472 grün | 51741131838: 375 und 320 breit da, normale Größe beim Hochladen verloren (GitHub-Zeitüberschreitung) |
| 2 | `e983005d3` | CI 51770585568 grün | 51770712550 grün, voller Satz: 197 Bilder (73 normal, 68 in 375, 56 in 320 Breite) |
| 3 | `a6f21688f` | CI 51797018855 grün | 51797146609, nur 9 Motive der letzten Änderung: normal und 320 da, 375 von mir abgebrochen (kein freier Mac); abgelegt mit 51823965840 |
Von vier erlaubten Durchgängen drei gebraucht. Kern, Proxy, Skripte unverändert. `check_strings.py`: „Übersetzungen OK“ (88 neue, 31 geänderte, rund 70 tote Schlüssel, je 8 Sprachen).

## Bildschirme: Entwurf neben Foto
„gleich“ = Aufbau, Größen, Abstände, Farben stimmen auf 1–2 pt. iOS setzt San Francisco statt Inter, darum brechen einzelne Zeilen anders; die Blattecken und die Rückfrage zeichnet iOS selbst.
| Bild | Ergebnis | Bewusste Abweichung |
|---|---|---|
| 1, 1b, 1c, 1d, 1e, 1f, 1f2, 1i, 1l | gleich | keine |
| 1g / 1g2 Notbremse | gleich | Rückfrage: „Nur zum Anmelden im WLAN …“, weil sie nur dort aussetzbar ist; iOS stellt den roten Knopf oben hin |
| 1h Anmeldeseite | gleich | Kopf „Auto-Schutz pausiert“ (Urteil Nr. 2), Satz „ruht … **hier**“: nur dieses WLAN |
| 1j Hotel | gleich | „**Nach dem Freigeben bist du ungeschützt.** Bist du angemeldet und zurück, greift die Notbremse wieder.“ (Urteil Nr. 1); in Deutsch drei statt zwei Zeilen |
| 1k ausgesetzt | gleich | keine |
| 1m kein Netz | gleich | Mitte „Kein Netz“ statt „WLAN“ |
| 2 WLAN-Prüfung, 3, 3b Zuhause | gleich | polnisch „Domy“ (Urteil Nr. 4), Zustand immer groß geschrieben |
| 4 bis 4h Einrichten | gleich | 4c/4e/4g ohne blinkende Schreibmarke (Feld wird erst beim Tippen aktiv) |
| 5, 5b Tagebuch | gleich | keine |
| 5c leer | gleich | darunter bleiben „Nur auf diesem iPhone gespeichert“ und „Was fehlt hier?“, sonst ginge die Erklärung verloren |
| 6, 6a Ich | gleich | „Wie das iPhone (Deutsch)“, solange keine Sprache gewählt ist |
| 6b Wann nicht | gleich | „Er ruht **dort**, bis du …“ |
| 7 Bezahlseite | gleich | keine; Niederländisch auf 320 bricht nicht mehr im Wort |
| 8 dunkel, 9 en, 10 größte Schrift, 11 pl, 12 lange Namen, 13 fr, 14 nl | gleich | „42 min“ (fr), Kopf „Autobeveiliging aan“ (nl, Urteil Nr. 3) |
Nach dem ersten Vergleich behoben: Ziffern der Anleitung zu hoch, Uhrzeit „07:40“ statt „7:40“, Zahl „3:1 1“, Namensfeld lag unter dem Auslauf über der Tastatur, WLAN-Name auf 320 verblasst, kurze statt ganze Schutz-Zeile auf 320, Sucherrahmen, Abstände (Zuhause, leeres Tagebuch, iOS-Hinweis), rollender Text unter der Uhrzeit.

## Funktionen vorher und jetzt (33 Punkte, `bau/ht9/funktionen-vorher.md`)
Zeile für Zeile am Code verglichen: Es fehlt nichts. Umgezogen ist:
| Vorher | Jetzt |
|---|---|
| „Ändern ›“ unter dem Haus | Name des Ziels mit Pfeil; bei größter Schrift Zeile „Zuhause“ |
| Prüf-Zeile im Hotel-Fall | dort steht der Kosten-Satz; Tipp auf das Bild oder VoiceOver-Aktion öffnet die Prüfung |
| Trennen bei „Internet angehalten“ | über den Reiter Zuhause („Tunnel beenden“ bleibt bei allen anderen Unterbrechungen) |
| Anmeldeseite öffnen im Hotel-Fall | „Internet freigeben und anmelden“, dieselbe Aktion |
| Zurückwischen der Prüfung (iOS) | eigene Wischgeste vom linken Rand und VoiceOver „Zurück“ |
| Lange Hilfetexte bei Notbremse und Bescheid | „Datenschutz & Hilfe“; Grenzen im neuen Blatt „Wann greift er nicht?“ |
| Umfang und Speicherort im Tagebuch | Blatt „Was fehlt hier?“ |
Neu: „Jetzt neu verbinden“, „Notbremse aussetzen …“ mit Rückfrage. Dafür kam eine Methode dazu (`neuVerbinden` = trennen und wie bisher starten); Regeln und bestehende Tunnel-Logik sind unberührt.

## Wahrheit vor Entwurfstext
- „Schutz“ und „angehalten“ kommen weiter nur aus `Schutzlage`; der Kombinationen-Test prüft zusätzlich das Bild: Grün nur verbunden, Deckel nur wenn wirklich angehalten, „Auto-Schutz an“ nie neben „ruht“.
- Ehrlich dazu: Bei 1h steht „pausiert“, wie im Urteil verlangt. Vor dem Tipp auf „Anmeldeseite öffnen“ sind die Regeln bei iOS technisch noch an; der Satz darunter sagt, was ab dem Anmelden gilt.

## Geänderte Tests
Neu: `Runde9Tests` (Tagessumme, Mitternacht, Achse, Uhrzeit, Bilder der Notbremse, Kopf vor der Anmeldeseite, Namen unter der Röhre, Schritte, Grenzen, feste Wörter). Angepasst nur, wo H2 das Verhalten vorgibt, jeweils mit Kommentar:
| Test | Grund |
|---|---|
| Ortszeile, Start-Satz | „kein Kennwort“ steht jetzt in der Prüf-Zeile |
| Größen der Röhre (Runde 5 bis 7) | feste Größen aus dem Entwurf statt Höhen; Luft am kleinen Haus 3 statt 6 pt, Tür 10 statt 20 pt neben der Öffnung |
| Röhre bei größter Schrift | 138 statt 84 pt auf dem normalen iPhone |
| Tagebuch ohne Tunnel | roter Strich 3 pt statt 40 pt Riss; Tipp trifft bis 22 statt 16 pt daneben |
| Kombinationen-Tabelle | ein Satz statt zwei nach einem Fehlversuch, „Internet angehalten“ im Titel, Schutz-Zeile auch vor der Anmeldeseite |
| Mobilfunk | Kopf nennt „nur im WLAN“ statt „an“ |
Verschärft: Die Röhre darf jetzt auch auf 320 Breite in keinem Zustand springen.

## Nicht geprüft
- Kein echtes iPhone: Tunnel, Notbremse, Anmeldeseite, iOS-Abfragen, Kamera, Teilen, Kauf und VoiceOver liefen nur im Simulator oder gar nicht; Bewegungen sind auf Fotos stillgestellt.
- Letzte Änderung (Deckfläche unter der Uhrzeit, Abstand des iOS-Hinweises) auf 375 Breite nicht noch einmal fotografiert. In 320 kamen zwei der neun Bilder zu früh (Blatt noch nicht offen); laut Protokoll wartete die App im Leerlauf, dasselbe Blatt ist auf dem Tastaturfoto richtig.
- 320 Breite ist ein verkleinertes Fenster auf dem iPhone SE, kein echter Anzeigezoom. Diese 56 Bilder liegen nur auf dem Prüf-Zweig.
- Größte Schrift bei 320 Breite sowie es, it, pt nicht fotografiert (Texte geprüft, Entwurf hatte sie).
- Auf dem Tastaturfoto liegt Apples Einführungsbild über den Tasten; Feld und Linie sind darüber frei zu sehen.
- Vertraute WLANs, Tagebuch & Speicher, Datenschutz & Hilfe haben keinen Entwurf: nur Schrift und Titel angeglichen.
