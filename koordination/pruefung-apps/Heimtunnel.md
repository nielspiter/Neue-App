# Heimtunnel (Homevia) · claude/vpn-leitbild · b2e479365
**Urteil:** Der Tunnel ist echt gebaut (iOS-IPsec/IKEv2 + eigene WireGuard-Erweiterung mit WireGuardKit), aber nie an einem echten Router belegt; das bezahlte Tagebuch zeichnet nur bei laufender App auf und schreibt falsche Dauern.
Nur Quelltext gelesen, nichts ausgeführt. Pfade relativ zu Apps/Heimtunnel/.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| WireGuard-Tunnel (Erweiterung, Bibliothek, Berechtigung) | SOLL Technik Phase 2 | geht im Code, Gerät unbelegt | project.yml:79-115; Tunnel/PacketTunnelProvider.swift (adapter.start); beide .entitlements packet-tunnel-provider + gemeinsame Schlüsselbund-Gruppe; .github/workflows/testflight.yml:88-108 trägt sie ein |
| IPsec (FRITZ!Box) / IKEv2 | SOLL Technik Phase 1 | geht im Code, Gerät unbelegt | Dienste/TunnelController.swift:130-154, 188-206 |
| WireGuard-Einrichtung per QR/Datei | SOLL Nutzen 1 | geht | Ansichten/WireGuardImport.swift:89-98; EinrichtenAnsicht.swift:471; Modell/AppDaten.swift:62 |
| Auto-Schutz in fremden WLANs | SOLL Nutzen 2 | halb | Regeln echt: Logik/AutoSchutzRegeln.swift:57-81; bei Zielwechsel bleibt altes Ziel (RootView.swift:101) |
| Notbremse | VORSTELLUNG | geht im Code, Gerät unbelegt | AutoSchutzRegeln.swift:93-101 (includeAllNetworks); hängt nur an Plus, wirkt auch ohne Auto-Schutz |
| Pause mit Zeitwahl | VORSTELLUNG | geht | TunnelController.swift:223-252; Text sagt ehrlich „sobald du sie öffnest“ |
| WLAN-Prüfung | SOLL Nutzen 3 | halb | Messung echt (Dienste/WLANPruefung.swift), läuft aber nur beim ersten Anzeigen und auf Tipp (StartAnsicht.swift:60-62) |
| Mehrere Zuhause | SOLL Bezahlung | geht | ZuhauseAnsicht.swift:238-250 |
| Zuhause bearbeiten (Kennwort falsch) | Fehlertext „Bitte das Zuhause prüfen“ | fehlt | ZuhauseAnsicht hat nur Löschen; error.config.invalid / error.connection.failed schicken dorthin |
| Tagebuch wann/wo/wie lange | SOLL Nutzen 5, STORE.md | halb | RootView.swift:51-59; TunnelController.swift:270-276 |
| Tagebuch Datenmenge | SOLL Nutzen 5 | fehlt | WireGuardVerwaltung.swift:71 laufzeitWerte nirgends aufgerufen |
| Widget | SOLL Bezahlung (Plus) | fehlt | kein Widget-Ziel in project.yml; Bezahlseite verspricht es auch nicht |
| Einmalkauf / Wiederherstellen | SOLL Bezahlung | geht im Code | Dienste/PlusStore.swift:118-154; echtes Produkt nicht geprüft |
| DNS-/Werbesperre | SOLL Tabelle („später“) | fehlt, bewusst | – |

**Zählung:** geht 7 (davon 3 am Gerät unbelegt) · halb 3 · Schein 0 · fehlt 4

**Tests:** 62 laut App-Papier. Sie prüfen reine Logik (Regeln, Konfig-Leser, Texte, Farben). Keiner prüft WireGuardUebersetzung, PacketTunnelProvider, Statuswechsel → Tagebuch. Die Erweiterung ist nur durch „baut“ belegt.

## Aufgaben
**Heimtunnel-P1 Tunnel am echten Router belegen** · Problem: kein Papier nennt eine gelungene Verbindung; Simulator kann kein VPN. · Änderung: keine; Prüfprotokoll in PRUEFNOTIZ.md (WireGuard-QR, IPsec, je WLAN + Mobilfunk, 30 Min. gesperrt). · Abnahme: Status „Verbunden“, öffentliche IP = Heimanschluss, Gerät im Heimnetz erreichbar, Auto-Schutz verbindet bei geschlossener App. · Inhaber: **ja** (iPhone + FRITZ!Box)

**Heimtunnel-P2 Tagebuch schreibt falsche und fehlende Einträge** · Problem: Ende = Zeitpunkt des Wieder-Öffnens (`Date().timeIntervalSince(seit)`, TunnelController.swift:274). Tunnel endet 10:05, App öffnet 18:00 → 8 h „geschützt“. Verbindet iOS zwischendurch neu, überschreibt :271 den alten Beginn. Verbindungen bei beendeter App fehlen ganz, gerade die des Auto-Schutzes. · Änderung: WireGuard: PacketTunnelProvider start/stopTunnel schreibt Beginn/Ende in eine App-Gruppe, App liest beim Öffnen. IPsec/IKEv2: Ende nur eintragen, wenn die App den Wechsel live sah, sonst „Dauer unbekannt“. Text diary.plus/Store entsprechend einschränken. · Abnahme: Test mit eingespeisten Zeiten (Ende 10:05, Öffnen 18:00 → nicht 8 h); am Gerät Tunnel bei beendeter App → Eintrag da. · Inhaber: ja (App-Gruppe, Gerät)

**Heimtunnel-P3 Falsches WLAN im Tagebuch und auf Start** · Problem: wlanName kommt aus der letzten Prüfung (RootView.swift:57), die beim Netzwechsel nicht neu läuft. · Änderung: bei scenePhase .active und per NWPathMonitor neu prüfen (RootView.swift:78); WLAN-Name bei Verbindungsbeginn merken. · Abnahme: Netz wechseln, App öffnen → neuer Name und neue „geprüft um“-Zeit. · nein

**Heimtunnel-P4 „Dein Verkehr geht durch den Tunnel“ auch wenn nur das Heimnetz geht** · Problem: allesUeberZuhause wird nur beim Einlesen gezeigt (WireGuardImport.swift:123), nicht gespeichert; Start sagt immer start.sentence.on, Strecke zeigt Schutz. · Änderung: Feld in Modell/HomeTunnel.swift; Start/Strecke/Tagebuch bei „nur Heimnetz“ mit eigenem Satz. · Abnahme: Test mit AllowedIPs 192.168.178.0/24 → Satz „nur Heimnetz, Internet läuft direkt“. · nein

**Heimtunnel-P5 Auto-Schutz führt nach Zielwechsel zum alten Zuhause** · Problem: Tipp auf anderes Zuhause ändert nur aktiveID (ZuhauseAnsicht.swift:168); iOS-Regeln bleiben beim alten, Start zeigt neues Ziel + „Auto-Schutz an“. · Änderung: bei Auto-Schutz an und eingerichteteID != aktiveID uebernehmen() aufrufen oder klar „gilt noch für …“ anzeigen. · Abnahme: Zuhause B wählen → iOS-Einstellungen › VPN zeigt B gewählt. · nein

**Heimtunnel-P6 Nach anderer VPN-App verbindet der Knopf nicht (IPsec/IKEv2)** · Problem: verbinden() setzt isEnabled nicht; ist Homevia abgewählt, folgt error.config.disabled (TunnelController.swift:188-206). · Änderung: vor startVPNTunnel bei !isEnabled → isEnabled = true, speichern, laden. · Abnahme: andere VPN-App wählen, Homevia-Knopf → verbindet ohne Umweg. · nein (Gerät nötig)

**Heimtunnel-P7 Zuhause nicht bearbeitbar** · Änderung: „Bearbeiten“ in ZuhauseAnsicht öffnet EinrichtenAnsicht vorbelegt; AppDaten.aendern ersetzt Schlüsselbund-Einträge, danach uebernehmen(). · Abnahme: Kennwort ändern ohne Neuanlage. · nein
