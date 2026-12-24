# Heimtunnel (Homevia) – Ergebnis Runde 5
- Zweig `claude/vpn-leitbild`, Commit `0a3358035` (Kern unverändert, keine Prüfnote)
- Bau und Tests des letzten Stands: Lauf 51471923191 grün, 117 Tests, 0 Fehler (Prüfstand `2f754f0fd`, macos-26-intel)
- Frühere grüne Läufe: 51352354850 (Stand `185c5f3c6`) und 51414918369 (`c45c8246b`), je 116 Tests, macos-26
- Fotos: volle Serie 51358512807 (`185c5f3c6`), kleines iPhone 51434068288 (`c45c8246b`), geänderte Ansichten auf beiden Größen 51472143542 (letzter Stand). Alle Ansichten mindestens einmal angesehen, die geänderten auf dem letzten Stand neu
- `k1-start` ist im letzten Foto-Lauf leer: Die App ruhte, der Simulator zeichnete beim ersten Start nicht. Im Lauf davor ist dasselbe Bild vollständig

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 WireGuard „Verbunden“ ohne Antwort | umgesetzt, am Gerät ungeprüft | `Sources/Logik/HandschlagWaechter.swift`, `Tunnel/PacketTunnelProvider.swift`. 13 Tests in `Tests/Runde5Tests.swift` (`HandschlagTests`), Bild 1f | Echter Router, siehe unten |
| P2 Alter Fehler bleibt stehen | umgesetzt | `TunnelController.zustandSetzen`, `fehlerMelden`, `netzGewechselt`; `StartAnsicht.roteZeile`. 3 Tests | – |
| P3 Bearbeiten beendet die Pause | umgesetzt | `TunnelBedienung.aenderungSchreiben`. Test `testBearbeitenBeendetDiePauseNicht` | – |
| P4 Mitternacht im Tagebuch | umgesetzt | `TagWechsel` in `RootView.swift`, `TagebuchAnsicht.tagTitel`. Test `testTagebuchKenntDenNeuenTag` | Der Test prüft die Regel, nicht das Warten bis Mitternacht |
| D1 Tunnel sauber zeichnen | umgesetzt | `TunnelMasse` in `StreckeAnsicht.swift`. Test `testRoehreBeruehrtNichts` für 320 bis 440 pt Breite, groß und klein | In der kleinen Ausführung (Bezahlseite) sind es 6 statt 10 pt Luft; bei 36 pt Öffnung und 18 pt Zeichen geht nicht mehr |
| D2 Licht im Haus | umgesetzt | `HausForm`, `TunnelBild.stand`, `HausBild`. Test `testLichtGehtZuletztAn`; Bilder 1b, 3b | Die Bewegung selbst habe ich nicht gesehen, nur Anfang und Ende |
| D3 Einmal sagen, dann handeln | umgesetzt | Bilder 1, 1c, 8, 9, 11. Test `testStartSagtAllesEinmal` | Abweichungen unten |
| D4 Größte Schrift | umgesetzt | Bilder 10, 10b (alle vier Ergebnisse), 10c (alle vier Leistungen), 10e, 10f; kleines iPhone k1d, k10, k10b, k10c, k10e, k10f. Test `testRoehreMachtPlatzAufDemKleinenIPhone` | Auf dem kleinen iPhone zeigt 10b drei der vier Ergebnisse ganz. Beim Rollen läuft Text weich unter den Knopf aus |
| D5 Knöpfe als Knöpfe | umgesetzt | Bilder 2, 3 | „Als vertraut merken“ steht bei offenem WLAN unter „So prüft Homevia“; bei WLAN mit Kennwort weiter darunter, jetzt mit Pluszeichen |
| D6 Tagebuch | umgesetzt | Bilder 5, 8c. Test `testTagebuchNenntDasZielNurBeiMehreren` | Lief nur das Heimnetz durch den Tunnel, steht über der Zahl „Durch den Tunnel verbunden“, nicht „geschützt“ |

**P1, so gilt es jetzt**
- **Aufbau:** iOS erfährt „verbunden“ erst nach einem belegten Handschlag. Bis dahin steht „Verbindet …“. Kommt in 15 s keiner, steht „Zuhause antwortet nicht“ mit einem eigenen Satz für WireGuard. Eine nicht gefundene Adresse bekommt ihren eigenen Text.
- **Ruhende Leitung:** Das Alter des letzten Handschlags zählt nie allein. Nachgestellt: 10 Stunden ganz ohne Verkehr, 2 Stunden nur mit Lebenszeichen, Aufwachen nach 8 Stunden, 15 s Aussetzer alle zwei Minuten; nie ein falscher Alarm.
- **Abriss:** Mehr als 750 Byte gesendet und 25 s nichts empfangen, oder kein Netz. Dann zeigen App und iOS „Unterbrochen“ bzw. „Verbindet“, das Grün und das Licht sind weg. Kommt wieder etwas zurück, steht der Tunnel wieder.
- **Dauer bis zur Anzeige (gerechnet, nicht am Gerät gemessen):** mit Verkehr rund 30 s, bei ruhender Leitung bis rund 3 Minuten.
- **Wo es wirkt:** Startbild, Zuhause, Prüfzeile und iOS-Einstellungen lesen denselben Zustand. Widget und Kurzbefehl gibt es nicht; die einzige Mitteilung betrifft die Pause.
- **Nebenwirkung:** Fehlt in der Konfiguration ein Lebenszeichen, sendet Homevia jetzt alle 25 s eines. Das kostet etwas Akku.

**Bewusste Abweichungen bei D3**
- Oben rechts steht „an“, „aus“ oder „pausiert“. Zwei Fälle bleiben ausführlich, weil dort ein Tipp nötig ist: „nicht eingerichtet“ und „in iOS noch an“.
- „an“ heißt jetzt: Die Regeln sind bei iOS eingeschaltet. Warum gerade kein Tunnel steht, sagt der Satz unter dem Titel.
- Der Tunnel steht 48 pt unter dem Text und damit nicht mehr in jedem Zustand an derselben Stelle (verbunden rund 50 pt tiefer).
- Auf dem kleinen iPhone (iPhone SE) wird die Röhre im Fehlerfall und bei größter Schrift klein, damit der Hinweis ohne Rollen lesbar ist. Auf der Bezahlseite muss man dort für die letzten Leistungen rollen.

**Geänderte Tests:** keine. Tests vorher 93, jetzt 117.
**Nicht geprüft:** kein Gerät, kein Router, keine Akku-Messung. VoiceOver, Bewegung und „Bewegung reduzieren“ nur im Quelltext. Die Sprachen fr, es, it, pt, nl nicht als Bild, neue Texte nicht von Muttersprachlern gelesen.
**Offen beim Inhaber:** WireGuard mit ausgeschaltetem Router und mit falschem Schlüssel, Wechsel WLAN zu Mobilfunk, iPhone über Nacht verbunden lassen; echte FRITZ!Box; zweite VPN-App daneben; Ja zum Einreichen.
