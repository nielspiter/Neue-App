# Heimtunnel (Homevia) – Ergebnis Runde 8, Funktion
- Zweig `claude/vpn-leitbild`, App-Stand `58e1414d6`; Kern unverändert; `check_strings.py`: Übersetzungen OK (8 Sprachen)
- Bau und Tests: Lauf 51732700704 grün, 177 Tests, 0 Fehler (vorher 153), Prüfstand `a48f057de` (Zweig `claude/pruef-heimtunnel8`, macos-26-intel)
- **Keine eigenen Fotos dieses Stands, kommen mit dem Umbau** (`claude/pruef-heimtunnel9` enthält `58e1414d6`); Foto-Lauf 51733079342 dafür abgebrochen. Kein geänderter Zustand wurde bisher im Bild gesehen.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| I1 Anmeldeseite | umgesetzt | `AnmeldeAusnahme.swift`, `AutoSchutzRegeln.waehrendAnmeldung`; 12 Tests, auch „Erneut prüfen“ und Rückkehr bei laufender Prüfung | am Gerät ungeprüft |
| I2 Netz messen | umgesetzt | `NetzArt.swift` (NWPath), `StartLage.swift`; Test vom Anschluss bis zum Satz | – |
| I3 Falscher Fehler | umgesetzt | Merker `anmeldung` in `Versuchspause`; gelöscht erst bei freiem WLAN | – |
| I4 Grenzen der Mitteilung | umgesetzt | `profile.auto.nonotice`, `lost.row.sub`, eigene Texte bei nur Heimnetz | – |
| I5 Mitternacht | umgesetzt | `TagebuchEintrag.jeTag`: Balken, Summe, Liste, Tipp und Uhrzeiten nutzen dieselben Stücke; 23/25 Stunden | Rest unter 1 Minute nach Mitternacht entfällt |
| I6 Texte | umgesetzt | „spätestens nach 2 Minuten“, „prüft von selbst neu“, Notbremse ruht per Knopf statt Ausschalten | – |

**So wirkt die Anmeldung jetzt**
- WireGuard ohne Notbremse: Regeln bleiben an, die Erweiterung wartet hier 2 Minuten.
- iOS-eigenes VPN: Vor die Regeln kommt „in diesem WLAN nichts tun“ (`ssidMatch`). Alle anderen WLANs bleiben geschützt.
- Davor steht „in diesem WLAN verbinden, wenn Apples Prüfseite antwortet“ (`probeURL`, https). Laut Apple gilt die erste passende Regel, geprüft beim Netzwechsel. Ein gleichnamiges Hotel ist also nicht dauerhaft ausgenommen, auch ohne die App.
- Ohne WLAN-Namen: dasselbe für jedes nicht vertraute WLAN; der Satz sagt das.
- Notbremse: iOS kennt sie nur ganz oder gar nicht. Sie ruht darum überall, auf beiden Wegen.
- Rückkehr: bei jeder fertigen Prüfung mit freiem Netz, anderem oder keinem WLAN; spätestens nach 15 Minuten bei offener App oder beim nächsten Öffnen. Im Hintergrund prüft die App noch rund 20 Sekunden.
- **Grenze:** Bleibt die App zu, bleibt die Notbremse aus. Nur eine Mitteilung nach 15 Minuten erinnert, wenn man sie erlaubt; gefragt wird einmal vor dem Öffnen.

**Tabelle der Kombinationen** (Titel · Schutz-Zeile · Satz · Auto-Schutz; „–“ = nichts). Der Test `KombinationenTests` rechnet über 1.152 Fälle durch und prüft jeden Satz gegen das, was wirklich gilt; 29 Zeilen stehen einzeln fest.

| Weg | Auto | Bremse | Netz | Zustand | Was dasteht | wahr |
|---|---|---|---|---|---|---|
| WireGuard | an | aus | offen | aus | Ungeschütztes WLAN · – · – · startet gleich | ja |
| WireGuard | an | aus | offen | Fehlversuch | Zuhause antwortet nicht · ungeschützt · Router an? · versucht es weiter | ja |
| WireGuard | an | aus | Anmeldeseite | aus | Zuerst anmelden · – · danach startet der Tunnel | ja |
| WireGuard | an | aus | vertraut | aus | WLAN mit Kennwort · – · kein Tunnel nötig | ja |
| WireGuard | an | aus | Mobilfunk | aus | Mobilfunk · – · – · gilt nur im WLAN | ja |
| WireGuard | an | aus | Kabel | aus | Kabel · – · – · greift nicht am Kabel | ja |
| WireGuard | an | aus | kein Netz | aus | Kein Netz | ja |
| WireGuard | an | aus | kein Netz | unterbrochen | Unterbrochen · kein Netz · geht weiter, sobald Netz da ist | ja |
| WireGuard | an | an | offen | aus | Ungeschütztes WLAN · angehalten · – · startet gleich | ja |
| WireGuard | an | an | offen | Fehlversuch | Zuhause antwortet nicht · angehalten · Im Hotel? … | ja |
| WireGuard | an | an | Anmeldeseite | Ausnahme läuft | Zuerst anmelden · – · Auto-Schutz ruht hier, Notbremse überall | ja |
| WireGuard | an | an | Mobilfunk | Fehlversuch | Zuhause antwortet nicht · kein Tunnel, direkt über Mobilfunk · Router an? · gilt nur im WLAN | ja, war I2 |
| WireGuard | an | an | Mobilfunk | unterbrochen | Unterbrochen · steht still · wird gleich freigegeben | ja, war I2 |
| WireGuard | an + mobil | an | Mobilfunk | Fehlversuch | Zuhause antwortet nicht · angehalten · Router an? · versucht es weiter | ja |
| WireGuard | an | an | vertraut | Fehlversuch | Zuhause antwortet nicht · kein Tunnel, vertrautes WLAN | ja |
| WireGuard | Pause | an | offen | Fehlversuch | Zuhause antwortet nicht · ungeschützt | ja |
| iOS-VPN | an | aus | Anmeldeseite | aus | Zuerst anmelden · – · ruht nur in diesem WLAN | ja |
| iOS-VPN | an | aus | Anmeldeseite, Name fehlt | aus | Zuerst anmelden · – · ruht in jedem WLAN | ja |
| iOS-VPN | aus | aus | Anmeldeseite | aus | Zuerst anmelden · – · danach „Ich bin angemeldet“ | ja |
| iOS-VPN | an | aus | offen | verbunden | Verbunden · – · Tunnel steht (kein „geschützt“) | ja |
| iOS-VPN | an | an | offen | verbunden | Verbunden · – · Verkehr läuft über … | ja |
| nur Heimnetz | an | an | offen | unterbrochen | Unterbrochen · läuft direkt · antwortet nicht | ja |

„Wahr“ heißt: gegen die Regeln, wie Apple sie beschreibt, nicht am Gerät gemessen.

**Geänderte Tests:** `testWegZurAnmeldeseite` (es ruht nicht mehr alles) und `testAnmeldePauseEndetMitJederAnderen`, jetzt `testAnmeldungUndPauseSindZweiDinge` (die Anmeldung ist keine Pause mehr). Beides folgt aus I1. `testTabelle` hat zwei Zeilen mehr.
**Selbst gefunden:** Unter der Röhre stand im Mobilfunk „WLAN“. Nach einem Netzwechsel blieb bis zur neuen Prüfung der alte Ort stehen. Ohne Internet hieß es „startet gleich von selbst“. Alle drei behoben.
**Nur am Gerät:** ob iOS `probeURL` und `ssidMatch` so auswertet und Apples Prüfseite über https antwortet (von hier gesperrt; schlägt sie fehl, ruht nur dieses WLAN weiter), Notbremse aus und wieder an, Erinnerung, Netzgeräte bei gesperrtem Internet. Übersetzungen nicht von Muttersprachlern gelesen.
